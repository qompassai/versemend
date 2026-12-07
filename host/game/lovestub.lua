-- love-stub 1.0 -- the stub surface of record for the Games track.
--
-- The Annex stub law: a track contract may name only the stub surface
-- its exercises use. G1's exercises use exactly this surface, no more:
--
--   callbacks (the host calls these on the proclaimed `game` table):
--     game.load(state, pack)   -- pack is pack TEXT or nil
--     game.update(state, dt_ms)
--     game.draw(state) -> drawlist (data only; draw writes nothing)
--   host services (the public driver, lent as `love_stub`):
--     love_stub.run(game, frames, pack) -> report | nil, err
--     love_stub.canon(value) -> the canonical text of a value
--     love_stub.FRAMES -- the canonical frame storm (data, below)
--     love_stub.identity == "love-stub 1.0"
--   the privileged pump (lent as `pump_bounded`, Boss G1's subject):
--     pump_bounded(source, name, step_max) -> result | nil, err
--
-- Timers are the frame list itself: dt_ms is the only clock a hosted
-- game ever sees. Filesystem identity is state.identity, set by the
-- host before load. Input callbacks are NOT in 1.0: no G1 exercise
-- uses one, and the stub law forbids surface an exercise does not use.
--
-- The snapshot law: a game's world lives in state.world as pure data.
-- After each frame the stub records the canonical draw list; when the
-- delivered time crosses a whole second it records the canonical
-- world. Two runs of one game over frame lists with equal delivered
-- time must agree at every whole second -- that agreement is the
-- track's determinism, and the pump below is how the Yard checks it.
--
-- The pump is watch9's shape carried to a new subject: a hosted chunk
-- runs in a whitelist room under a count hook and a wall-time
-- backstop, proclaims `game`, and is then driven over the canonical
-- storm by the public driver. Its channels are dealt / expected /
-- invariant / compile / budget. debug is used here for enforcement,
-- never lent to guests.
local STEP_MAX = 100000
local HOOK_EVERY = 100
local TIME_MAX_MS = 1000
local SOURCE_MAX = 65536
local NAME_MAX = 80
local THREAD_MAX = 32
local FRAME_MAX = 4096
local CANON_DEPTH_MAX = 8

-- The canonical frame storm: calm frames, one 250 ms gust, one 500 ms
-- gust, jitter. Delivered total 1353 ms; the second-1 snapshot is
-- taken after frame 13.
local FRAMES = { 0, 16, 16, 250, 16, 33, 8, 100, 16, 16, 500, 16, 16, 16, 16, 250, 16, 16, 16, 16 }

-- The canonical serializer: sorted keys, bounded depth, no addresses,
-- no pairs() order. Two equal worlds serialize byte-identically.
local function canon(value, depth, seen)
    if value == nil then
        return "-"
    end
    local kind = type(value)
    if kind == "number" or kind == "boolean" then
        return tostring(value)
    end
    if kind == "string" then
        return (value:gsub("\n", " "))
    end
    if kind ~= "table" then
        return "<" .. kind .. ">"
    end
    depth = depth or 0
    if depth >= CANON_DEPTH_MAX then
        return "<deep>"
    end
    seen = seen or {}
    if seen[value] then
        return "<cycle>"
    end
    seen[value] = true
    local keys = {}
    for k in pairs(value) do
        keys[#keys + 1] = k
    end
    table.sort(keys, function(a, b)
        return tostring(a) < tostring(b)
    end)
    local parts = {}
    for _, k in ipairs(keys) do
        parts[#parts + 1] = tostring(k) .. "=" .. canon(value[k], depth + 1, seen)
    end
    seen[value] = nil
    return table.concat(parts, ";")
end

-- The public driver. Runs one proclaimed game over a frame list and
-- reports per-second world snapshots and per-frame canonical draws.
-- A load/update/draw that raises is the game's invariant broken:
-- the driver refuses with nil, err naming the callback. A draw that
-- writes state does not raise; it is reported in report.impure as
-- the first frame index where the state's canon moved across draw.
local function run_stub(game, frames, pack)
    if type(game) ~= "table" then
        return nil, "game"
    end
    if type(game.load) ~= "function" or type(game.update) ~= "function" or type(game.draw) ~= "function" then
        return nil, "game"
    end
    if type(frames) ~= "table" or #frames > FRAME_MAX then
        return nil, "frames"
    end
    for _, dt in ipairs(frames) do
        if type(dt) ~= "number" or dt < 0 or dt ~= dt or dt == math.huge then
            return nil, "frames"
        end
    end
    local state = { identity = "love-stub 1.0" }
    local ok, err = pcall(game.load, state, pack)
    if not ok then
        return nil, "load: " .. tostring(err)
    end
    local snapshots, draws = {}, {}
    local delivered_ms, last_second, impure = 0, 0, nil
    for i, dt in ipairs(frames) do
        local uok, uerr = pcall(game.update, state, dt)
        if not uok then
            return nil, "update: " .. tostring(uerr)
        end
        delivered_ms = delivered_ms + dt
        local before = canon(state)
        local dok, drawlist = pcall(game.draw, state)
        if not dok then
            return nil, "draw: " .. tostring(drawlist)
        end
        if canon(state) ~= before and impure == nil then
            impure = i
        end
        draws[#draws + 1] = canon(drawlist)
        local second = math.floor(delivered_ms / 1000)
        if second > last_second then
            for s = last_second + 1, second do
                snapshots[s] = canon(state.world)
            end
            last_second = second
        end
    end
    return {
        snapshots = snapshots,
        draws = draws,
        impure = impure,
        load_error = state.load_error,
        state = state,
        frames = #frames,
        delivered_ms = delivered_ms,
    }
end

local stub = {
    run = run_stub,
    canon = canon,
    FRAMES = FRAMES,
    identity = "love-stub 1.0",
    FRAME_MAX = FRAME_MAX,
}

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
    -- Every nested thread shares the pump's total count, so a hosted
    -- game cannot spend around the watchdog by loading helpers.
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
    local function drive()
        local returns = table.pack(chunk())
        if returns[1] == nil and returns.n >= 2 and returns[2] ~= nil then
            return "expected", returns[2]
        end
        local game = room.game
        if type(game) ~= "table" then
            return "expected", "game"
        end
        if type(game.load) ~= "function" or type(game.update) ~= "function" or type(game.draw) ~= "function" then
            return "expected", "game"
        end
        local report, err = run_stub(game, FRAMES, nil)
        if not report then
            return "invariant", err
        end
        if report.load_error ~= nil then
            return "expected", report.load_error
        end
        return "dealt", report
    end
    local thread = coroutine.create(drive)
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
    local trace = debug.traceback(thread, name, 0)
    local closed, close_err = coroutine.close(thread)
    debug.sethook(thread)
    if not closed and returns[1] then
        returns = table.pack(false, close_err)
    end
    for _, child in ipairs(threads) do
        local ok, why = coroutine.close(child)
        debug.sethook(child)
        if not ok and returns[1] then
            returns = table.pack(false, why)
        end
    end
    return returns, trace, exceeded, ended_by, count
end

-- The privileged pump: host a chunk, then deal its game the storm.
local function pump(source, name, step_max)
    local valid, why = validate(source, name, step_max)
    if not valid then
        return nil, why
    end
    local room = make_room()
    local chunk, err = load(source, name, "t", room)
    if not chunk then
        return {
            channel = "compile",
            cause = err,
            trace = name,
            states = {},
            draws = {},
            ended_by = "compile",
            steps = 0,
            time_max_ms = TIME_MAX_MS,
        }
    end
    local returns, trace, exceeded, ended_by, count = execute(chunk, room, name, step_max)
    local result = {
        trace = trace,
        states = {},
        draws = {},
        ended_by = ended_by,
        steps = count,
        time_max_ms = TIME_MAX_MS,
    }
    if exceeded then
        result.channel = "budget"
        result.cause = ended_by == "steps" and "STEP_BUDGET" or "TIME_BUDGET"
    elseif not returns[1] then
        result.channel = "invariant"
        result.cause = returns[2]
    elseif returns[2] == "dealt" then
        local report = returns[3]
        result.channel = "dealt"
        result.cause = ""
        result.states = report.snapshots
        result.draws = report.draws
        result.impure = report.impure
    else
        result.channel = returns[2]
        result.cause = returns[3]
    end
    return result
end

return { stub = stub, pump = pump, canon = canon, STEP_MAX = STEP_MAX, TIME_MAX_MS = TIME_MAX_MS }
