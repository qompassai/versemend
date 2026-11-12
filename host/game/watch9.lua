-- Privileged diagnostic adapter, lent only to Domain 9. debug is used
-- here for diagnosis and count-hook enforcement, never lent to guests.
-- A fresh coroutine prevents a guest from replacing the enclosing gate's
-- hook. Time is a coarse wall-time backstop; steps enforce termination.
local STEP_MAX = 100000
local HOOK_EVERY = 100
local TIME_MAX_MS = 1000
local SOURCE_MAX = 65536
local NAME_MAX = 80
local THREAD_MAX = 32

local function make_room()
    ---@type table<string, any>
    local room = {
        assert = assert,
        error = error,
        ipairs = ipairs,
        pairs = pairs,
        pcall = pcall,
        select = select,
        tonumber = tonumber,
        tostring = tostring,
        type = type,
        xpcall = xpcall,
        getmetatable = getmetatable,
        setmetatable = setmetatable,
        rawget = rawget,
        rawset = rawset,
        rawequal = rawequal,
        rawlen = rawlen,
        next = next,
    }
    for _, name_lib in ipairs({ "math", "string", "table" }) do
        room[name_lib] = {}
        for k, v in pairs(_G[name_lib]) do
            room[name_lib][k] = v
        end
    end
    return room
end

local function lend_threads(room, hook, threads)
    local function create(fn)
        if #threads >= THREAD_MAX then
            error("THREAD_BUDGET", 0)
        end
        local thread = coroutine.create(fn)
        debug.sethook(thread, hook, "", HOOK_EVERY)
        threads[#threads + 1] = thread
        return thread
    end
    -- Privileged nested load: text, declared name, caller-owned room.
    -- Every nested thread shares the Watchman's total count, so the road's
    -- earlier module loader cannot replace or spend around this watchdog.
    room.load_bounded = function(source, name, env, step_max)
        if type(source) ~= "string" or #source > SOURCE_MAX or type(env) ~= "table" then
            return false, "source or room"
        end
        if type(name) ~= "string" or #name == 0 or #name > NAME_MAX then
            return false, "name"
        end
        if type(step_max) ~= "number" or step_max % 1 ~= 0 or step_max < 1 or step_max > STEP_MAX then
            return false, "steps"
        end
        local chunk, err = load(source, name, "t", env)
        if not chunk then
            return false, err
        end
        local thread, count = create(chunk), 0
        debug.sethook(thread, function()
            hook()
            count = count + HOOK_EVERY
            if count > step_max then
                error("STEP_BUDGET_EXCEEDED", 0)
            end
        end, "", HOOK_EVERY)
        local result = table.pack(coroutine.resume(thread))
        return table.unpack(result, 1, result.n)
    end
    room.coroutine = {
        create = create,
        resume = coroutine.resume,
        yield = coroutine.yield,
        status = coroutine.status,
        running = coroutine.running,
        close = coroutine.close,
        isyieldable = coroutine.isyieldable,
        wrap = function(fn)
            local thread = create(fn)
            return function(...)
                local result = table.pack(coroutine.resume(thread, ...))
                if not result[1] then
                    error(result[2], 0)
                end
                return table.unpack(result, 2, result.n)
            end
        end,
    }
end

local function validate(source, name, step_max)
    if type(source) ~= "string" or #source > SOURCE_MAX then
        return nil, "source"
    end
    if type(name) ~= "string" or #name == 0 or #name > NAME_MAX then
        return nil, "name"
    end
    if type(step_max) ~= "number" or step_max % 1 ~= 0 or step_max < HOOK_EVERY or step_max > STEP_MAX then
        return nil, "steps"
    end
    return true
end

local function execute(chunk, room, name, step_max)
    local count = 0
    local exceeded = false
    local started_s = os.time()
    local ended_by = "complete"
    local thread = coroutine.create(chunk)
    local function hook()
        count = count + HOOK_EVERY
        if count > step_max then
            exceeded = true
            ended_by = "steps"
            error("STEP_BUDGET", 0)
        end
        if (os.time() - started_s) * 1000 >= TIME_MAX_MS then
            exceeded = true
            ended_by = "time"
            error("TIME_BUDGET", 0)
        end
    end
    local threads = {}
    lend_threads(room, hook, threads)
    debug.sethook(thread, hook, "", HOOK_EVERY)
    local returns = table.pack(coroutine.resume(thread))
    -- Capture on the suspended failed thread, before closing it. Do not
    -- pass the guest's object to traceback/tostring or call its handlers.
    local trace = debug.traceback(thread, name, 0)
    local closed, close_err = coroutine.close(thread)
    debug.sethook(thread)
    if not closed and returns[1] then
        returns = table.pack(false, close_err)
    end
    for _, child in ipairs(threads) do
        -- Close with the watchdog still installed: a close handler is
        -- guest work too. Teardown then removes the hook unconditionally.
        local ok, why = coroutine.close(child)
        debug.sethook(child)
        if not ok and returns[1] then
            returns = table.pack(false, why)
        end
    end
    return returns, trace, exceeded, ended_by, count
end

local function run(source, name, step_max)
    local valid, why = validate(source, name, step_max)
    if not valid then
        return nil, why
    end
    local room = make_room()
    -- Privileged load: declared name, text only, isolated capabilities.
    local chunk, err = load(source, name, "t", room)
    if not chunk then
        return {
            channel = "compile",
            cause = err,
            trace = name,
            ended_by = "compile",
            steps = 0,
            time_max_ms = TIME_MAX_MS,
        }
    end
    local returns, trace, exceeded, ended_by, count = execute(chunk, room, name, step_max)
    local channel, cause = "clean", nil
    if exceeded then
        channel, cause = "budget", ended_by == "steps" and "STEP_BUDGET" or "TIME_BUDGET"
    elseif not returns[1] then
        channel, cause = "invariant", returns[2]
    elseif returns[2] == nil and returns.n >= 3 and returns[3] ~= nil then
        channel, cause = "expected", returns[3]
    end
    return {
        channel = channel,
        cause = cause,
        trace = trace,
        ended_by = ended_by,
        steps = count,
        time_max_ms = TIME_MAX_MS,
    }
end

return { run = run, STEP_MAX = STEP_MAX, TIME_MAX_MS = TIME_MAX_MS }
