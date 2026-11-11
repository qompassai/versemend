-- Versemend — Domain 8 boss: The House of Borrowed Rooms.
-- Act 1 is a repair: the guildhall's hostel loads its
-- guests into the hostel's own room, keeps its ledger
-- proclaimed in the open, watches for no cycle, loads
-- unbounded, and never strikes a departed guest's room —
-- the domain's woven failure classes: a load with the
-- wrong environment first, and the leaked global behind
-- it.
-- Act 2 is the build: the Host, a plugin host kept by
-- the Key Room — guests admitted under whitelist rooms
-- with declared grants, registered on a ledger, called,
-- and unloaded whole, the registry keeping nothing of
-- a guest that has departed.
local Boss = {
    id = "d8boss",
    domain = 8,
    title = "The House of Borrowed Rooms",
    master = "The Registrar",
    brief = {
        "At the guildhall's far end stands the house of",
        "borrowed rooms, where travelling crafts lodge",
        "their modules for a night or a season. Its",
        "hostel has 'always worked'. Its guests have",
        "begun to find each other's tools in their",
        "rooms, and one guest's lamp, left burning, is",
        "still burning in a room the book says is empty.",
        "",
        "Take the House in two acts: repair the hostel",
        "into the law — then build the Host itself, the",
        "keeper the Key Room will hold you to.",
    },
    demo = {
        {
            title = "The wrong room",
            lines = {
                "A guest loaded into the host's own room",
                "works — until it writes. Its globals land",
                "on the host's own table, its reaches end",
                "at the host's own shelves, and the next",
                "guest inherits the mess. The environment",
                "is not a detail of the load. It is the load.",
            },
            boxes = {
                { text = "wrong room", sub = "works, then writes" },
                { text = "own room", sub = "the law" },
                { text = "census", sub = "what remains" },
            },
        },
        {
            title = "A departed guest leaves nothing",
            lines = {
                "Unloading is a striking, not a forgetting:",
                "the name leaves the ledger, the room is",
                "struck with it, and the next guest under",
                "that name opens a clean door. A registry",
                "that keeps a departed guest's state keeps",
                "the guest, whatever the book says.",
            },
            boxes = {
                { text = "admit", sub = "register" },
                { text = "unload", sub = "strike both" },
                { text = "nothing", sub = "remains" },
            },
        },
    },
    loot = "The Ring of Room Keys",
    codex = {
        title = "Every load declares its room.",
        lines = {
            "A chunk runs in the environment it is handed",
            "and no other: state the room at every load —",
            "mode, room, and name — lend only what stands",
            "on the shelf, and strike a departed guest's",
            "room with its name. From here on, an implicit",
            "environment is a defect in the reading.",
        },
    },
    acts = {
        {
            id = "d8boss-act1",
            title = "The Leaking Hostel",
            contract = [[
The House, Act 1 — The Leaking Hostel

Repair ONE module table, Hostel, the guildhall's
guest-keeper:

  Hostel.admit(name, source, grants)  -> true | nil, err
  Hostel.call(name, fname, ...)       -> returns | nil, err
  Hostel.unload(name)                 -> true | nil, err
  Hostel.guests()                     -> { names, sorted }
  Hostel.room_of(name)                -> room | nil

THE LAW OF THE HOUSE:

  Rooms. Every guest is loaded into a room of its
  own, built from its grants under Level 2's law —
  the sixteen-name shelf, and beside it the mirror
  tools, lent knowingly: getmetatable, setmetatable,
  rawget, rawset, rawequal, rawlen. A grant the
  shelf does not hold refuses the admit, naming
  it. Libraries are lent as copies. The room also
  carries borrow (below). Nothing else is in the
  room — and a guest is NEVER loaded into the
  hostel's own room, nor into another guest's.

  Loading. A guest is loaded by the house's
  bounded load — chunkname the guest's name, text
  mode, its own room — under LOAD_STEP_MAX =
  100000 counted steps. A guest that exhausts the
  budget at the door is refused with the budget's
  word, and the hostel stands. The chunk must
  return a table — the guest's offered functions;
  anything else is refused.

  Borrowing. The room's borrow(name, source,
  grants) admits a further guest and returns its
  module table, or nil and the reason. A chain of
  borrows that reaches a name already being
  admitted is a cycle: refuse it, naming the
  cycle in order, "a -> b -> a".

  Calling. call runs the named guest's named
  function with the arguments given and returns
  its returns. An unknown guest, or a name the
  guest does not offer as a function, refuses —
  nil and a reason, never a crash. A function that
  errors is carried: nil and the error, and the
  guest stays admitted.

  Leaving. unload strikes the name from the book
  AND strikes its room: guests() no longer lists
  it, room_of answers nil, call refuses, and a
  later guest under the same name opens a clean
  room — nothing of the departed one's state
  anywhere in the house.

The hostel's draft is on the desk. It loads every
guest into the hostel's own working room; its
ledger and its borrow stand proclaimed in the
open, where the census will find them; it keeps
no watch for the cycle; it loads with the raw
verb, unbounded; and its unload strikes the name
but keeps the room. Repair all of it.
]],
            starter = [=[
-- The hostel's draft: it has always worked.
-- Its guests would like a word about the rooms.

GUESTS = {}
ROOMS = {}

local function admit_impl(name, source, grants)
    local chunk, err = load(source, name, "t", _ENV)
    if not chunk then
        return nil, err
    end
    local ok, result = pcall(chunk)
    if not ok then
        return nil, result
    end
    if type(result) ~= "table" then
        return nil, "a guest returns a table"
    end
    GUESTS[name] = result
    ROOMS[name] = _ENV
    return result
end

function borrow(name, source, grants)
    return admit_impl(name, source, grants)
end

Hostel = {}

function Hostel.admit(name, source, grants)
    local module = admit_impl(name, source, grants)
    if module == nil then
        return nil, "the door refused"
    end
    return true
end

function Hostel.call(name, fname, ...)
    local module = GUESTS[name]
    if not module then
        return nil, "no guest under that name"
    end
    local f = module[fname]
    if type(f) ~= "function" then
        return nil, "no such function"
    end
    return f(...)
end

function Hostel.unload(name)
    if not GUESTS[name] then
        return nil, "no guest under that name"
    end
    GUESTS[name] = nil
    return true
end

function Hostel.guests()
    local out = {}
    for k in pairs(GUESTS) do
        out[#out + 1] = k
    end
    table.sort(out)
    return out
end

function Hostel.room_of(name)
    return ROOMS[name]
end
]=],
            provides = { "Hostel" },
            tests = {
                {
                    id = "v1",
                    run = function(s)
                        local ok = s.Hostel.admit(
                            "marlowe",
                            'return { greet = function() return "well met" end }',
                            { "tostring" }
                        )
                        if ok ~= true then
                            return false
                        end
                        local g = s.Hostel.guests()
                        if #g ~= 1 or g[1] ~= "marlowe" then
                            return false
                        end
                        local value = s.Hostel.call("marlowe", "greet")
                        return value == "well met"
                    end,
                },
                {
                    id = "v2",
                    run = function(s)
                        local src = "return { bump = function() count = (count or 0) + 1 return count end }"
                        if not s.Hostel.admit("one", src, {}) then
                            return false
                        end
                        if not s.Hostel.admit("two", src, {}) then
                            return false
                        end
                        s.Hostel.call("one", "bump")
                        s.Hostel.call("one", "bump")
                        local a = s.Hostel.call("one", "bump")
                        local b = s.Hostel.call("two", "bump")
                        return a == 3 and b == 1
                    end,
                },
                {
                    id = "v3",
                    run = function(s)
                        local ok = s.Hostel.admit(
                            "loud",
                            'return { shout = function() return string.upper("ash") end }',
                            { "string" }
                        )
                        if not ok or s.Hostel.call("loud", "shout") ~= "ASH" then
                            return false
                        end
                        local bad, err = s.Hostel.admit("sneak", "return {}", { "os" })
                        if bad ~= nil or type(err) ~= "string" or not err:find("os", 1, true) then
                            return false
                        end
                        if
                            not s.Hostel.admit(
                                "quiet",
                                'return { shout = function() return string.upper("ash") end }',
                                { "tostring" }
                            )
                        then
                            return false
                        end
                        local value, cerr = s.Hostel.call("quiet", "shout")
                        return value == nil and type(cerr) == "string" and cerr:find("string", 1, true) ~= nil
                    end,
                },
                {
                    id = "v4",
                    run = function(s)
                        if not s.Hostel.admit("guest", "return { x = function() return 1 end }", {}) then
                            return false
                        end
                        if s.Hostel.unload("guest") ~= true then
                            return false
                        end
                        for _, n in ipairs(s.Hostel.guests()) do
                            if n == "guest" then
                                return false
                            end
                        end
                        if s.Hostel.room_of("guest") ~= nil then
                            return false
                        end
                        local value, err = s.Hostel.call("guest", "x")
                        return value == nil and type(err) == "string"
                    end,
                },
                {
                    id = "v5",
                    run = function(s)
                        local ay = 'local b = borrow("bee", "return { greet = function() return \\"from bee\\" end }", {})'
                            .. " return { ask = function() return b.greet() end }"
                        if not s.Hostel.admit("ay", ay, {}) then
                            return false
                        end
                        local seen_ay, seen_bee = false, false
                        for _, n in ipairs(s.Hostel.guests()) do
                            if n == "ay" then
                                seen_ay = true
                            end
                            if n == "bee" then
                                seen_bee = true
                            end
                        end
                        if not seen_ay or not seen_bee then
                            return false
                        end
                        return s.Hostel.call("ay", "ask") == "from bee"
                    end,
                },
                {
                    id = "v6",
                    run = function(s)
                        if not s.Hostel.admit("marked", "mark = 7 return {}", { "string", "tostring" }) then
                            return false
                        end
                        local room = s.Hostel.room_of("marked")
                        return type(room) == "table"
                            and room.mark == 7
                            and type(room.string) == "table"
                            and type(room.tostring) == "function"
                            and room.os == nil
                    end,
                },
                {
                    id = "a1",
                    run = function(s)
                        if not s.Hostel.admit("leaky", "stray = 1 return {}", {}) then
                            return false
                        end
                        if s.stray ~= nil then
                            return false
                        end
                        if not s.Hostel.admit("peeking", "return { seen = function() return stray end }", {}) then
                            return false
                        end
                        return s.Hostel.call("peeking", "seen") == nil
                    end,
                },
                {
                    id = "a2",
                    run = function(s)
                        local src = "return setmetatable({}, { __index = function(_, k) return os end })"
                        if not s.Hostel.admit("veiled", src, { "setmetatable" }) then
                            return false
                        end
                        local value, err = s.Hostel.call("veiled", "dance")
                        if value ~= nil or type(err) ~= "string" then
                            return false
                        end
                        local src2 = "return { spy = function() return getmetatable(_ENV) ~= nil end,"
                            .. " reach = function() return os end }"
                        if not s.Hostel.admit("spy", src2, { "getmetatable" }) then
                            return false
                        end
                        return s.Hostel.call("spy", "spy") == false and s.Hostel.call("spy", "reach") == nil
                    end,
                },
                {
                    id = "a3",
                    run = function(s)
                        local m1, e1 = s.Hostel.admit("rock", "return 5", {})
                        if m1 ~= nil or type(e1) ~= "string" then
                            return false
                        end
                        local m2, e2 = s.Hostel.admit("rock2", "retur {}", {})
                        return m2 == nil and type(e2) == "string" and e2:find("rock2", 1, true) ~= nil
                    end,
                },
                {
                    id = "a4",
                    run = function(s)
                        local bee =
                            'local _, err = borrow("ay", "return {}", {}) return { cycle = function() return err end }'
                        local ay = 'local b = borrow("bee", [==['
                            .. bee
                            .. "]==], {})"
                            .. " return { cycle = function() return b.cycle() end }"
                        if not s.Hostel.admit("ay", ay, {}) then
                            return false
                        end
                        local value = s.Hostel.call("ay", "cycle")
                        return type(value) == "string" and value:find("ay %-> bee %-> ay", 1, false) ~= nil
                    end,
                },
                {
                    id = "a5",
                    run = function(s)
                        local ok, err = s.Hostel.admit("statue", "while true do end", {})
                        if ok ~= nil or type(err) ~= "string" or not err:find("STEP_BUDGET", 1, true) then
                            return false
                        end
                        if not s.Hostel.admit("alive", 'return { ping = function() return "pong" end }', {}) then
                            return false
                        end
                        return s.Hostel.call("alive", "ping") == "pong"
                    end,
                },
                {
                    id = "a6",
                    run = function(s)
                        if not s.Hostel.admit("gone", "mark = 99 return {}", {}) then
                            return false
                        end
                        if s.Hostel.unload("gone") ~= true then
                            return false
                        end
                        if s.Hostel.room_of("gone") ~= nil then
                            return false
                        end
                        if not s.Hostel.admit("gone", "return { seen = function() return mark end }", {}) then
                            return false
                        end
                        return s.Hostel.call("gone", "seen") == nil
                    end,
                },
            },
            hints = {
                "Load every guest into a room built for it alone — grants on the shelf, libraries copied, borrow laid in — and never the hostel's own room: the environment is the load.",
                "Keep the book and the rooms in chunk locals, and the watch with them: a stack of names being admitted names the cycle the moment a borrow reaches back.",
                "Unload strikes twice — the name from the book and the room from the house — or the departed guest is still in residence, whatever the book says.",
            },
        },
    },
}

Boss.acts[2] = {
    id = "d8boss-act2",
    title = "The Host at the Key Room",
    contract = [[
The House, Act 2 — The Host at the Key Room

Build ONE module table, Host — the plugin host the
Key Room will keep:

  Host.new()                          -> a host
  host:admit(name, source, grants)    -> true | nil, err
  host:call(name, fname, ...)         -> returns | nil, err
  host:unload(name)                   -> true | nil, err
  host:guests()                       -> { names, sorted }
  host:room_of(name)                  -> room | nil

Every host keeps its OWN house: two hosts share
nothing — not guests, not rooms, not the book.

THE LEDGER. A host registers each guest on its
ledger at the door: the name, the grants it was
admitted under. A name stands on the ledger once:
admitting a name already in the house refuses,
naming it. guests() reads the ledger, sorted.
unload strikes the ledger entry AND the room
together: afterwards the name is free again, the
room is gone, and nothing of the guest remains.

ROOMS AND LOADING obey Act 1's law, whole: a
fresh room per guest, built from the grants (the
sixteen-name shelf and the mirror tools beside
it), libraries as copies, borrow laid in
(borrow returns the borrowed guest's module
table, or nil and the reason); the bounded load
with the guest's name as chunkname under
LOAD_STEP_MAX = 100000; the cycle refused and
named in order; a chunk that does not return a
table refused. A failed admit registers nothing.

CALLING obeys Act 1's law: arguments pass through,
returns come back whole, an unknown guest or an
unoffered name refuses without a crash, and a
guest's error is carried, not fatal — the guest
stays admitted, and the host stands.

The starter on the desk runs — mostly. All of a
host's guests share the one room built when the
host was made, and its unload strikes the room
but leaves the ledger entry standing. Repair
both.
]],
    starter = [=[
-- The Host, first keeping. It runs — mostly.

Host = {}

local SHELF = {
    "assert", "coroutine", "error", "ipairs", "math", "next",
    "pairs", "pcall", "select", "string", "table", "tonumber",
    "tostring", "type", "utf8", "xpcall",
    "getmetatable", "setmetatable", "rawget", "rawset",
    "rawequal", "rawlen",
}
local ON_SHELF = {}
for _, n in ipairs(SHELF) do
    ON_SHELF[n] = true
end
local LIBS = { coroutine = true, math = true, string = true, table = true, utf8 = true }
local LOAD_STEP_MAX = 100000

function Host.new()
    local ledger = {}
    local rooms = {}
    local shared_room = {}
    local host = {}

    local function admit_impl(name, source, grants)
        if ledger[name] then
            return nil, "already in the house: " .. name
        end
        local ok, result = load_bounded(source, name, shared_room, LOAD_STEP_MAX)
        if not ok then
            return nil, result
        end
        if type(result) ~= "table" then
            return nil, "a guest returns a table"
        end
        ledger[name] = { module = result, grants = grants }
        rooms[name] = shared_room
        return result
    end

    function host:admit(name, source, grants)
        local module, err = admit_impl(name, source, grants)
        if module == nil then
            return nil, err
        end
        return true
    end

    function host:call(name, fname, ...)
        local rec = ledger[name]
        if not rec then
            return nil, "no guest under that name: " .. tostring(name)
        end
        local f = rec.module[fname]
        if type(f) ~= "function" then
            return nil, "the guest has no such function: " .. tostring(fname)
        end
        local results = { pcall(f, ...) }
        if not results[1] then
            return nil, results[2]
        end
        return table.unpack(results, 2)
    end

    function host:unload(name)
        if not ledger[name] then
            return nil, "no guest under that name: " .. tostring(name)
        end
        rooms[name] = nil
        return true
    end

    function host:guests()
        local out = {}
        for k in pairs(ledger) do
            out[#out + 1] = k
        end
        table.sort(out)
        return out
    end

    function host:room_of(name)
        return rooms[name]
    end

    shared_room.borrow = function(name, source, grants)
        return admit_impl(name, source, grants)
    end
    for _, n in ipairs(SHELF) do
        if LIBS[n] then
            local lib = {}
            for k, v in pairs(_ENV[n]) do
                lib[k] = v
            end
            shared_room[n] = lib
        else
            shared_room[n] = _ENV[n]
        end
    end

    return host
end
]=],
    provides = { "Host" },
    tests = {
        {
            id = "v1",
            run = function(s)
                local host = s.Host.new()
                if not host:admit("marlowe", 'return { greet = function() return "well met" end }', { "tostring" }) then
                    return false
                end
                local g = host:guests()
                if #g ~= 1 or g[1] ~= "marlowe" then
                    return false
                end
                return host:call("marlowe", "greet") == "well met"
            end,
        },
        {
            id = "v2",
            run = function(s)
                local src = "return { bump = function() count = (count or 0) + 1 return count end }"
                local h1 = s.Host.new()
                local h2 = s.Host.new()
                if not h1:admit("guest", src, {}) or not h2:admit("guest", src, {}) then
                    return false
                end
                h1:call("guest", "bump")
                h1:call("guest", "bump")
                local a = h1:call("guest", "bump")
                local b = h2:call("guest", "bump")
                if a ~= 3 or b ~= 1 then
                    return false
                end
                if h2:unload("guest") ~= true then
                    return false
                end
                return #h1:guests() == 1 and #h2:guests() == 0
            end,
        },
        {
            id = "v3",
            run = function(s)
                local host = s.Host.new()
                local src = "return { calc = function(a, b) return a + b, a * b end }"
                if not host:admit("reckoner", src, {}) then
                    return false
                end
                local sum, product = host:call("reckoner", "calc", 2, 3)
                return sum == 5 and product == 6
            end,
        },
        {
            id = "v4",
            run = function(s)
                local host = s.Host.new()
                host:admit("willow", "return {}", {})
                host:admit("ash", "return {}", {})
                host:admit("elm", "return {}", {})
                local g = host:guests()
                if #g ~= 3 or g[1] ~= "ash" or g[2] ~= "elm" or g[3] ~= "willow" then
                    return false
                end
                local again, err = host:admit("ash", "return {}", {})
                return again == nil and type(err) == "string" and err:find("ash", 1, true) ~= nil
            end,
        },
        {
            id = "v5",
            run = function(s)
                local host = s.Host.new()
                if not host:admit("guest", "mark = 99 return { x = function() return 1 end }", {}) then
                    return false
                end
                if host:unload("guest") ~= true then
                    return false
                end
                if #host:guests() ~= 0 or host:room_of("guest") ~= nil then
                    return false
                end
                local value, err = host:call("guest", "x")
                if value ~= nil or type(err) ~= "string" then
                    return false
                end
                if not host:admit("guest", "return { seen = function() return mark end }", {}) then
                    return false
                end
                return host:call("guest", "seen") == nil
            end,
        },
        {
            id = "v6",
            run = function(s)
                local host = s.Host.new()
                local ay = 'local b = borrow("bee", "return { greet = function() return \\"from bee\\" end }", {})'
                    .. " return { ask = function() return b.greet() end }"
                if not host:admit("ay", ay, {}) then
                    return false
                end
                local g = host:guests()
                if #g ~= 2 or g[1] ~= "ay" or g[2] ~= "bee" then
                    return false
                end
                return host:call("ay", "ask") == "from bee"
            end,
        },
        {
            id = "a1",
            run = function(s)
                local host = s.Host.new()
                if not host:admit("leaky", "stray = 1 return {}", {}) then
                    return false
                end
                if s.stray ~= nil then
                    return false
                end
                if not host:admit("peeking", "return { seen = function() return stray end }", {}) then
                    return false
                end
                return host:call("peeking", "seen") == nil
            end,
        },
        {
            id = "a2",
            run = function(s)
                local host = s.Host.new()
                local src = "return setmetatable({}, { __index = function(_, k) return os end })"
                if not host:admit("veiled", src, { "setmetatable" }) then
                    return false
                end
                local value, err = host:call("veiled", "dance")
                if value ~= nil or type(err) ~= "string" then
                    return false
                end
                local src2 = "return { spy = function() return getmetatable(_ENV) ~= nil end,"
                    .. " reach = function() return os end }"
                if not host:admit("spy", src2, { "getmetatable" }) then
                    return false
                end
                return host:call("spy", "spy") == false and host:call("spy", "reach") == nil
            end,
        },
        {
            id = "a3",
            run = function(s)
                local host = s.Host.new()
                local m1, e1 = host:admit("rock", "return 5", {})
                if m1 ~= nil or type(e1) ~= "string" then
                    return false
                end
                local m2, e2 = host:admit("rock2", "retur {}", {})
                if m2 ~= nil or type(e2) ~= "string" or not e2:find("rock2", 1, true) then
                    return false
                end
                local m3, e3 = host:admit("sneak", "return {}", { "io" })
                if m3 ~= nil or type(e3) ~= "string" or not e3:find("io", 1, true) then
                    return false
                end
                local g = host:guests()
                return #g == 0
            end,
        },
        {
            id = "a4",
            run = function(s)
                local host = s.Host.new()
                local bee = 'local _, err = borrow("ay", "return {}", {}) return { cycle = function() return err end }'
                local ay = 'local b = borrow("bee", [==['
                    .. bee
                    .. "]==], {})"
                    .. " return { cycle = function() return b.cycle() end }"
                if not host:admit("ay", ay, {}) then
                    return false
                end
                local value = host:call("ay", "cycle")
                return type(value) == "string" and value:find("ay %-> bee %-> ay", 1, false) ~= nil
            end,
        },
        {
            id = "a5",
            run = function(s)
                local host = s.Host.new()
                local ok, err = host:admit("statue", "while true do end", {})
                if ok ~= nil or type(err) ~= "string" or not err:find("STEP_BUDGET", 1, true) then
                    return false
                end
                if not host:admit("alive", 'return { ping = function() return "pong" end }', {}) then
                    return false
                end
                local other = s.Host.new()
                if not other:admit("alive", 'return { ping = function() return "pong" end }', {}) then
                    return false
                end
                return host:call("alive", "ping") == "pong" and other:call("alive", "ping") == "pong"
            end,
        },
        {
            id = "a6",
            run = function(s)
                local host = s.Host.new()
                local src = 'return { ring = function() error("the bell is broken") end,'
                    .. ' ping = function() return "pong" end }'
                if not host:admit("faulty", src, { "error" }) then
                    return false
                end
                local value, err = host:call("faulty", "ring")
                if value ~= nil or type(err) ~= "string" or not err:find("bell", 1, true) then
                    return false
                end
                if #host:guests() ~= 1 then
                    return false
                end
                return host:call("faulty", "ping") == "pong"
            end,
        },
    },
    hints = {
        "One ledger per host, struck whole: the entry and the room are one record, and unload removes the record — a name freed, a room gone, a guest departed entire.",
        "Build the room per guest from its grants, never at the host's making: a room built once for all guests is every guest's room, and their globals mingle in it.",
        "A failed admit registers nothing: judge the load, the return, and the grants before the ledger is written, and let the cycle watch run from the host's own stack.",
    },
}

return Boss
