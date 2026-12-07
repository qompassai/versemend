-- Versemend gate harness (generalized from the engine spike's proven
-- shape: whitelist environment, instruction budget by count hook,
-- global-leak audit, canonical result record).
--
-- Contract: Gate.run(level, source) -> record (string), passed (boolean)
--   level = {
--     id = "d1l1",
--     provides = { "census" },          -- names the program may proclaim
--     tests = { { id = "v1", kind = "validation",
--                 run = function(env) return <boolean> end }, ... },
--   }
-- A boss level instead carries acts = { act, act } where each act is a
-- level-shaped table with its own source field set by Gate.run_boss.
--
-- The record is deterministic: no times, no addresses, sorted key walks
-- only. Player code runs in a whitelist environment; the coroutine
-- library it receives installs the same count hook in every thread it
-- creates, so a runaway cannot escape the budget by changing threads.
local STEP_MAX = 200000
local HOOK_EVERY = 1000
local BUDGET_ERR = "STEP_BUDGET_EXCEEDED"

local BASE_NAMES = {
    "assert",
    "error",
    "ipairs",
    "next",
    "pairs",
    "pcall",
    "select",
    "tonumber",
    "tostring",
    "type",
    "xpcall",
    -- The mirror functions (Domain 4's subject): a program that
    -- teaches metatables must be able to hold them. The budget and
    -- the leak audit are unchanged; these names are part of the
    -- environment from birth, so the audit's baseline includes them.
    "getmetatable",
    "setmetatable",
    "rawget",
    "rawset",
    "rawequal",
    "rawlen",
    -- The loader (Domain 8's subject): a program that teaches
    -- loading must be able to load. What it loads runs in the
    -- room it is handed and nowhere else — the confinement is
    -- the environment discipline itself, proved by Domain 8's
    -- escape suite; the budget and the leak audit are unchanged,
    -- and this name is part of the environment from birth, so
    -- the audit's baseline includes it.
    "load",
    -- The collector (Domain 11's subject): a program that
    -- teaches garbage collection must be able to run the
    -- collector and read its panel. Reading is not steering:
    -- the budget and the leak audit are unchanged, and this
    -- name is part of the environment from birth, so the
    -- audit's baseline includes it.
    "collectgarbage",
}
local LIB_NAMES = { "string", "table", "math", "utf8" }

local function fnv1a(s)
    local h = 2166136261
    for i = 1, #s do
        h = h ~ s:byte(i)
        h = (h * 16777619) & 0xFFFFFFFF
    end
    return string.format("%08x", h)
end

local function sorted_keys(t)
    local ks = {}
    for k in pairs(t) do
        ks[#ks + 1] = k
    end
    table.sort(ks, function(a, b)
        return tostring(a) < tostring(b)
    end)
    return ks
end

local function normalize(msg)
    local s = tostring(msg):gsub("0x%x+", "0xADDR")
    s = s:gsub("\n", " ")
    return s
end

-- A bounded load, the house's own furniture (Domain 8): loads
-- one chunk of text in text mode into the room it is handed and
-- runs it under a step budget of its own, counted by a hook
-- installed for the call. The caller's hook is restored after,
-- so a guest that exhausts its budget is refused by the loader
-- that admitted it — it does not spend the gate's budget, and
-- the host that loaded it survives to refuse the next one.
-- Returns true and the chunk's returns, or false and the reason.
local function load_bounded(source, chunkname, env, max_steps)
    if type(source) ~= "string" or type(env) ~= "table" then
        return false, "a bounded load wants text and a room"
    end
    local limit = STEP_MAX
    if type(max_steps) == "number" and max_steps > 0 then
        limit = math.floor(max_steps)
    end
    local chunk, cerr = load(source, chunkname, "t", env)
    if not chunk then
        return false, normalize(cerr)
    end
    local count = 0
    local blown = false
    local function hook()
        count = count + HOOK_EVERY
        if count > limit then
            blown = true
            error(BUDGET_ERR, 0)
        end
    end
    local prev_hook, prev_mask, prev_count = debug.gethook()
    debug.sethook(hook, "", HOOK_EVERY)
    local results = { pcall(chunk) }
    if prev_hook then
        debug.sethook(prev_hook, prev_mask, prev_count)
    else
        debug.sethook()
    end
    if not results[1] then
        if blown or results[2] == BUDGET_ERR then
            return false, BUDGET_ERR
        end
        return false, normalize(results[2])
    end
    return true, table.unpack(results, 2)
end

-- The whitelist environment, shared by the gate and the field:
-- the same names, the same copies, the same budget hook in every
-- thread the program creates.
local function make_env(hook)
    local env = {}
    for _, k in ipairs(BASE_NAMES) do
        env[k] = _G[k]
    end
    for _, k in ipairs(LIB_NAMES) do
        local lib = {}
        for lk, lv in pairs(_G[k]) do
            lib[lk] = lv
        end
        env[k] = lib
    end
    -- Coroutine library with the budget hook installed per thread.
    local colib = {}
    for lk, lv in pairs(coroutine) do
        colib[lk] = lv
    end
    colib.create = function(f)
        return coroutine.create(function(...)
            debug.sethook(hook, "", HOOK_EVERY)
            return f(...)
        end)
    end
    colib.wrap = function(f)
        return coroutine.wrap(function(...)
            debug.sethook(hook, "", HOOK_EVERY)
            return f(...)
        end)
    end
    env.coroutine = colib
    env.load_bounded = load_bounded
    return env
end

-- Runs one act (one source against one suite) and appends its lines.
local function run_act(act, source, emit, state)
    local count = 0
    local function hook()
        count = count + HOOK_EVERY
        if count > STEP_MAX then
            state.budget_blown = true
            error(BUDGET_ERR, 0)
        end
    end

    local env = make_env(hook)
    if act.diagnostic then
        env.watch_bounded = require("watch9").run
    end
    if act.hosted then
        local stub = require("lovestub")
        env.love_stub = stub.stub
        env.pump_bounded = stub.pump
    end

    local before = {}
    for _, k in ipairs(sorted_keys(env)) do
        before[k] = true
    end
    local provided = {}
    for _, name in ipairs(act.provides) do
        provided[name] = true
    end

    local chunk, cerr = load(source, "player", "t", env)
    if not chunk then
        emit("load FAIL " .. normalize(cerr))
        return false
    end
    count = 0
    debug.sethook(hook, "", HOOK_EVERY)
    local ok, lerr = pcall(chunk)
    debug.sethook()
    if not ok then
        if lerr == BUDGET_ERR then
            state.budget_blown = true
        end
        emit("load FAIL " .. normalize(lerr))
        return false
    end
    emit("load PASS")

    local leaked = {}
    for _, k in ipairs(sorted_keys(env)) do
        if not before[k] and not provided[k] then
            leaked[#leaked + 1] = tostring(k)
        end
    end
    local act_pass = true
    if #leaked > 0 then
        emit("leak FAIL " .. table.concat(leaked, ","))
        act_pass = false
    else
        emit("leak PASS")
    end

    for _, name in ipairs(act.provides) do
        if env[name] == nil then
            emit("tests FAIL " .. name .. "-missing")
            act_pass = false
        end
    end
    for _, t in ipairs(act.tests) do
        count = 0
        debug.sethook(hook, "", HOOK_EVERY)
        local tok, terr = pcall(t.run, env)
        debug.sethook()
        if terr == BUDGET_ERR then
            state.budget_blown = true
        end
        if tok and terr == true then
            emit("test " .. t.id .. " PASS")
        else
            emit("test " .. t.id .. " FAIL")
            act_pass = false
        end
    end
    return act_pass
end

-- Loads one act's program into a fresh whitelist environment,
-- under the same instruction budget as the gate, and returns the
-- environment. This is the field route: a program proved at the
-- gate goes on working in the world, in the same confinement.
-- Returns nil and the reason when the inscription does not run
-- or does not proclaim what the act's contract names.
local function load_program(act, source)
    local count = 0
    local blown = false
    local function hook()
        count = count + HOOK_EVERY
        if count > STEP_MAX then
            blown = true
            error(BUDGET_ERR, 0)
        end
    end
    local env = make_env(hook)
    if act.diagnostic then
        env.watch_bounded = require("watch9").run
    end
    if act.hosted then
        local stub = require("lovestub")
        env.love_stub = stub.stub
        env.pump_bounded = stub.pump
    end
    local chunk, cerr = load(source, "player", "t", env)
    if not chunk then
        return nil, normalize(cerr)
    end
    count = 0
    debug.sethook(hook, "", HOOK_EVERY)
    local ok, lerr = pcall(chunk)
    debug.sethook()
    if not ok then
        if blown or lerr == BUDGET_ERR then
            return nil, "the work did not end"
        end
        return nil, normalize(lerr)
    end
    for _, name in ipairs(act.provides) do
        if env[name] == nil then
            return nil, name .. " is not proclaimed"
        end
    end
    return env
end

local function run(level, source)
    local lines = {}
    local function emit(s)
        lines[#lines + 1] = s
    end
    local state = { budget_blown = false }
    emit("VERSEMEND-GATE 1")
    emit("level " .. level.id)
    emit("runtime " .. _VERSION)
    local passed
    if level.acts then
        passed = true
        for i, act in ipairs(level.acts) do
            emit("act " .. i)
            local act_source = (type(source) == "table") and source[i] or source
            if not run_act(act, act_source, emit, state) then
                passed = false
            end
        end
    else
        passed = run_act(level, source, emit, state)
    end
    emit("budget " .. (state.budget_blown and "FAIL" or "PASS"))
    if state.budget_blown then
        passed = false
    end
    emit("verdict " .. (passed and "PASS" or "FAIL"))
    return table.concat(lines, "\n") .. "\n", passed
end

local M = {
    run = run,
    load_program = load_program,
    checksum = fnv1a,
    STEP_MAX = STEP_MAX,
}
return M
