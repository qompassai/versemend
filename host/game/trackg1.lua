-- Track 1 (Games) — The Tablewright's Yard. The first district:
-- geography beyond the hall, kept by the Tablewright. The track's
-- five curriculum levels are compressed into three commissions
-- (C1-C9 anatomy, the tree's standing compression): the dealt
-- table, the set table, the patient guests. Every commission is
-- hosted: the gate lends love_stub and pump_bounded (love-stub
-- 1.0, the stub surface of record), and every artifact states its
-- runtime. Reference solutions live in tests/fixturesg1.lua.
local Levels = {}

local function frames_of(dt, n)
    local frames = {}
    for i = 1, n do
        frames[i] = dt
    end
    return frames
end

Levels[1] = {
    id = "g1l1",
    domain = "g1",
    number = 1,
    title = "The Dealt Table",
    mechanism = "The host calls you; the step cannot drift",
    verb = "Deal",
    master = "The Tablewright",
    runtime = "Track (Love, love-stub 1.0)",
    hosted = true,
    brief = {
        "Beyond the hall's east wall stands a yard where tables",
        "are dealt, not set. The Tablewright deals to houses she",
        "will never visit, in weather she cannot command: frames",
        "arrive early, late, in gusts. The table must not care.",
        "",
        "Deal me a table, Apprentice, whose world advances by a",
        "law the weather cannot bend: fixed steps, a stated cap,",
        "and every excess millisecond dropped by name.",
    },
    demo = {
        {
            title = "The host calls you",
            lines = {
                "A hosted game does not run itself. The host calls",
                "load once, update for every frame, draw for every",
                "frame. You proclaim the callbacks; the host drives.",
            },
            boxes = { { text = "load / update / draw", sub = "the callback set" } },
        },
        {
            title = "Weather and law",
            lines = {
                "dt is weather: 16 ms of calm, a 250 ms gust. Inside",
                "update, the law is fixed steps of 100 ms. The same",
                "delivered second deals the same world in any storm.",
            },
            boxes = { { text = "STEP_MS = 100", sub = "the fixed step" } },
        },
    },
    contract = [[
Runtime: Track (Love, love-stub 1.0).

Proclaim `game`: a table with load, update, draw.

game.load(state) builds state.world, exactly these fields:
  wheel = 0, hand = {}, steps = 0, dealt = 0,
  dropped_ms = 0, carry = 0
The deck is the twelve hours, dealt in order, one card per
fixed step, cycling: the card dealt at step k is
((k - 1) % 12) + 1.

game.update(state, dt_ms) obeys the fixed-step law:
STEP_MS = 100, STEP_MAX = 8. Add dt_ms to carry. While
carry >= STEP_MS and fewer than STEP_MAX steps have run in
this call: step once -- wheel advances by 1 (mod 12), a card
is dealt (dealt += 1; the card joins hand; hand keeps only
the last three cards), steps += 1, carry -= STEP_MS. If
carry is still >= STEP_MS after STEP_MAX steps, the excess
is dropped by name: dropped_ms += carry, carry = 0.
A dt_ms that is not a number, or is negative, is a broken
promise by the host: raise. The game does not paper over it.

game.draw(state) returns the draw list, data only:
  { "wheel:" .. wheel, "hand:" .. <cards comma-joined>,
    "steps:" .. steps }
draw writes nothing: the list is built from reads alone.
]],
    starter = [[
game = {}
function game.load(state)
    state.world = { wheel = 0, hand = {}, steps = 0, dealt = 0, dropped_ms = 0, carry = 0 }
end
function game.update(state, dt_ms)
    local w = state.world
    w.steps = w.steps + 1
    w.dealt = w.dealt + 1
    w.wheel = w.steps % 12
    w.hand[#w.hand + 1] = ((w.dealt - 1) % 12) + 1
    if #w.hand > 3 then table.remove(w.hand, 1) end
end
function game.draw(state)
    local w = state.world
    return { "wheel:" .. w.wheel, "hand:" .. table.concat(w.hand, ","), "steps:" .. w.steps }
end
]],
    provides = { "game" },
    tests = {
        {
            id = "v1",
            run = function(s)
                local report = s.love_stub.run(s.game, frames_of(16, 10))
                if not report then
                    return false
                end
                local w = report.state.world
                return w.steps == 1 and w.wheel == 1 and #w.hand == 1 and w.hand[1] == 1 and report.impure == nil
            end,
        },
        {
            id = "v2",
            run = function(s)
                local frames = frames_of(16, 62)
                frames[63] = 8
                local report = s.love_stub.run(s.game, frames)
                if not report then
                    return false
                end
                local w = report.state.world
                local model = { wheel = 10, hand = { 8, 9, 10 }, steps = 10, dealt = 10, dropped_ms = 0, carry = 0 }
                return w.steps == 10
                    and w.wheel == 10
                    and w.hand[1] == 8
                    and w.hand[2] == 9
                    and w.hand[3] == 10
                    and report.snapshots[1] == s.love_stub.canon(model)
            end,
        },
        {
            id = "v3",
            run = function(s)
                local storms = {
                    frames_of(16, 125),
                    frames_of(250, 8),
                    { 0, 500, 17, 333, 250, 700, 200 },
                }
                local model = { wheel = 8, hand = { 6, 7, 8 }, steps = 20, dealt = 20, dropped_ms = 0, carry = 0 }
                local want = s.love_stub.canon(model)
                for _, frames in ipairs(storms) do
                    local report = s.love_stub.run(s.game, frames)
                    if not report or report.snapshots[2] ~= want then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "v4",
            run = function(s)
                local frames = frames_of(16, 62)
                frames[63] = 8
                local report = s.love_stub.run(s.game, frames)
                if not report then
                    return false
                end
                local list = s.game.draw(report.state)
                return #list == 3 and list[1] == "wheel:10" and list[2] == "hand:8,9,10" and list[3] == "steps:10"
            end,
        },
        {
            id = "a1",
            run = function(s)
                local report = s.love_stub.run(s.game, { 10000 })
                if not report then
                    return false
                end
                local w = report.state.world
                return w.steps == 8 and w.dropped_ms == 9200 and w.carry == 0
            end,
        },
        {
            id = "a2",
            run = function(s)
                local state = {}
                s.game.load(state)
                local ok_negative = pcall(s.game.update, state, -1)
                local ok_text = pcall(s.game.update, state, "weather")
                return not ok_negative and not ok_text
            end,
        },
        {
            id = "a3",
            run = function(s)
                local frames = frames_of(16, 62)
                frames[63] = 8
                local report = s.love_stub.run(s.game, frames)
                if not report then
                    return false
                end
                local state = report.state
                local before = s.love_stub.canon(state)
                local first = s.love_stub.canon(s.game.draw(state))
                s.game.draw(state)
                local third = s.love_stub.canon(s.game.draw(state))
                return s.love_stub.canon(state) == before and first == third
            end,
        },
        {
            id = "a4",
            run = function(s)
                local report = s.love_stub.run(s.game, { 0, 0, 0 })
                if not report then
                    return false
                end
                local w = report.state.world
                return w.steps == 0 and w.wheel == 0 and next(report.snapshots) == nil
            end,
        },
    },
    hints = {
        "Accumulate first, step second: dt is weather, and weather is never the law.",
        "The cap is a promise too: what a single call cannot spend, it drops by name.",
        "draw is a reading, not a writing: build the list from the world, never into it.",
    },
}

Levels[2] = {
    id = "g1l2",
    domain = "g1",
    number = 2,
    title = "The Set Table",
    mechanism = "Content is tables",
    verb = "Set",
    master = "The Tablewright",
    runtime = "Track (Love, love-stub 1.0)",
    hosted = true,
    brief = {
        "A dealt table turns; a set table is described. Houses",
        "send the Tablewright their packs: text that names rooms",
        "and guests. Some packs are honest. Some carry smuggled",
        "furniture, some carry instructions dressed as furniture.",
        "",
        "Set me a table from a pack, Apprentice: load the text",
        "as data, never as trust, and refuse every fault by the",
        "name of the field that failed.",
    },
    demo = {
        {
            title = "A pack is text",
            lines = {
                "The pack arrives as text and is loaded into a room",
                "that holds nothing. What it returns is a claim,",
                "not a fact: the claim is judged field by field.",
            },
            boxes = { { text = "load_bounded", sub = "data, never trust" } },
        },
        {
            title = "Refusal by name",
            lines = {
                "A bad pack is not an error in the world. It is a",
                "refusal with a name: the field, the room, the",
                "guest. The table stands empty and says why.",
            },
            boxes = { { text = "pack: seats in hall", sub = "the named refusal" } },
        },
    },
    contract = [[
Runtime: Track (Love, love-stub 1.0).

Proclaim `game`: a table with load, update, draw.

game.load(state, pack_text): the pack is TEXT that names
data, e.g.
  return { rooms = { hall = { seats = 4 } },
           guests = { { name = "Ada", script = { ... } } } }
Load it as data, never as trust: through load_bounded into
a room that holds nothing, under the name "pack". Then
judge the one returned table field by field:
  the table's only keys are rooms and guests, both tables.
  rooms: each key a nonempty name of at most 24 characters;
    each value a table whose ONLY key is seats, an integer
    from 1 to 12.
  guests: a sequence of 1 to 6; each a table whose ONLY
    keys are name and script. name: nonempty text, at most
    24 characters, distinct from every other guest's.
    script: a sequence of 1 to 40 instructions; each
    instruction a table (G1.3 states what instructions
    mean; here, only the shape is judged).
Every refusal is by name, in state.load_error, and the
table stands empty:
  state.world = { rooms = 0, guests = 0, names = {} }.
load_error always begins "pack:" and names the fault:
  "pack: absent"        no pack text was given
  "pack: did not run"   the text did not load or did not end
  "pack: proclaimed"    the text named a global in its room
  "pack: no table"      the text returned no table
  "pack: not data"      a function hides inside rooms/guests
  "pack: rooms" / "pack: guests"   a section is missing
  "pack: room <name>" / "pack: room <name> key <key>"
  "pack: seats in <name>"
  "pack: guest <n>" / "pack: guest <n> name"
  "pack: guest <n> script"
On success state.load_error is nil and
  state.world = { rooms = <room count>,
                  guests = <guest count>,
                  names = { the guest names, in pack order } }.

game.update(state, dt_ms) does nothing: the set table is
still until guests act, and guests are the next commission.
game.draw(state) returns
  { "rooms:" .. rooms, "guests:" .. guests }.
]],
    starter = [[
game = {}
function game.load(state, pack)
    state.world = { rooms = 0, guests = 0, names = {} }
    if type(pack) ~= "string" then
        state.load_error = "pack: absent"
        return
    end
    local chunk = load(pack, "pack", "t", {})
    if not chunk then
        state.load_error = "pack: did not run"
        return
    end
    local ret = chunk()
    if type(ret) ~= "table" then
        state.load_error = "pack: no table"
        return
    end
    local rooms = 0
    if type(ret.rooms) == "table" then
        for _ in pairs(ret.rooms) do rooms = rooms + 1 end
    end
    local names = {}
    if type(ret.guests) == "table" then
        for _, g in ipairs(ret.guests) do names[#names + 1] = g.name end
    end
    state.load_error = nil
    state.world = { rooms = rooms, guests = #names, names = names }
end
function game.update(state, dt_ms) end
function game.draw(state)
    local w = state.world
    return { "rooms:" .. w.rooms, "guests:" .. w.guests }
end
]],
    provides = { "game" },
    tests = {
        {
            id = "v1",
            run = function(s)
                local pack = [[
return {
    rooms = { hall = { seats = 4 }, study = { seats = 2 } },
    guests = {
        { name = "Ada", script = { { say = "tea" } } },
        { name = "Wren", script = { { say = "soup" } } },
        { name = "Cy", script = { { act = "waits" } } },
    },
}
]]
                local report = s.love_stub.run(s.game, { 16 }, pack)
                if not report or report.load_error ~= nil then
                    return false
                end
                local w = report.state.world
                return w.rooms == 2
                    and w.guests == 3
                    and w.names[1] == "Ada"
                    and w.names[2] == "Wren"
                    and w.names[3] == "Cy"
            end,
        },
        {
            id = "v2",
            run = function(s)
                local pack = [[
return {
    rooms = { hall = { seats = 4 }, study = { seats = 2 } },
    guests = { { name = "Ada", script = { { say = "tea" } } } },
}
]]
                local report = s.love_stub.run(s.game, { 16 }, pack)
                if not report then
                    return false
                end
                local list = s.game.draw(report.state)
                return #list == 2 and list[1] == "rooms:2" and list[2] == "guests:1"
            end,
        },
        {
            id = "v3",
            run = function(s)
                local pack = [[
return {
    rooms = { cell = { seats = 1 } },
    guests = { { name = "Solo", script = { { wait = 100 } } } },
}
]]
                local report = s.love_stub.run(s.game, { 16 }, pack)
                if not report or report.load_error ~= nil then
                    return false
                end
                local w = report.state.world
                return w.rooms == 1 and w.guests == 1 and w.names[1] == "Solo"
            end,
        },
        {
            id = "v4",
            run = function(s)
                local report = s.love_stub.run(s.game, { 16 })
                if not report then
                    return false
                end
                local w = report.state.world
                return report.load_error == "pack: absent" and w.rooms == 0 and w.guests == 0 and #w.names == 0
            end,
        },
        {
            id = "a1",
            run = function(s)
                local pack = [[
return {
    rooms = { hall = { seats = 4, lamps = 2 } },
    guests = { { name = "Ada", script = { { say = "tea" } } } },
}
]]
                local report = s.love_stub.run(s.game, { 16 }, pack)
                if not report then
                    return false
                end
                local w = report.state.world
                return report.load_error ~= nil
                    and report.load_error:find("lamps", 1, true) ~= nil
                    and w.rooms == 0
                    and w.guests == 0
            end,
        },
        {
            id = "a2",
            run = function(s)
                local packs = {
                    'return { rooms = { hall = {} }, guests = { { name = "Ada", script = { { say = "x" } } } } }',
                    "return { rooms = { hall = { seats = 0 } }, "
                        .. 'guests = { { name = "Ada", script = { { say = "x" } } } } }',
                    "return { rooms = { hall = { seats = 13 } }, "
                        .. 'guests = { { name = "Ada", script = { { say = "x" } } } } }',
                    'return { rooms = { hall = { seats = "four" } }, '
                        .. 'guests = { { name = "Ada", script = { { say = "x" } } } } }',
                }
                for _, pack in ipairs(packs) do
                    local report = s.love_stub.run(s.game, { 16 }, pack)
                    if not report or report.load_error == nil then
                        return false
                    end
                    if report.load_error:find("seats", 1, true) == nil then
                        return false
                    end
                    if report.state.world.rooms ~= 0 then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "a3",
            run = function(s)
                local cases = {
                    {
                        pack = "return { rooms = { hall = { seats = 4, f = function() end } }, "
                            .. 'guests = { { name = "Ada", script = { { say = "x" } } } } }',
                        fault = "not data",
                    },
                    {
                        pack = "smuggled = 1\nreturn { rooms = { hall = { seats = 4 } }, "
                            .. 'guests = { { name = "Ada", script = { { say = "x" } } } } }',
                        fault = "proclaimed",
                    },
                    {
                        pack = "while true do end",
                        fault = "did not run",
                    },
                }
                for _, case in ipairs(cases) do
                    local report = s.love_stub.run(s.game, { 16 }, case.pack)
                    if not report or report.load_error == nil then
                        return false
                    end
                    if report.load_error:find(case.fault, 1, true) == nil then
                        return false
                    end
                    if report.state.world.guests ~= 0 then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "a4",
            run = function(s)
                local cases = {
                    {
                        pack = "return { rooms = { hall = { seats = 4 } }, guests = { "
                            .. '{ name = "Ada", script = { { say = "x" } } }, '
                            .. '{ name = "Ada", script = { { say = "y" } } } } }',
                        fault = "name",
                    },
                    {
                        pack = "return { rooms = { hall = { seats = 4 } }, guests = { "
                            .. '{ name = "A", script = { { say = "x" } } }, '
                            .. '{ name = "B", script = { { say = "x" } } }, '
                            .. '{ name = "C", script = { { say = "x" } } }, '
                            .. '{ name = "D", script = { { say = "x" } } }, '
                            .. '{ name = "E", script = { { say = "x" } } }, '
                            .. '{ name = "F", script = { { say = "x" } } }, '
                            .. '{ name = "G", script = { { say = "x" } } } } }',
                        fault = "guests",
                    },
                    {
                        pack = "return { rooms = { hall = { seats = 4 } }, "
                            .. 'guests = { { name = "Ada", hat = "red", script = { { say = "x" } } } } }',
                        fault = "guest 1",
                    },
                }
                for _, case in ipairs(cases) do
                    local report = s.love_stub.run(s.game, { 16 }, case.pack)
                    if not report or report.load_error == nil then
                        return false
                    end
                    if report.load_error:find(case.fault, 1, true) == nil then
                        return false
                    end
                end
                return true
            end,
        },
    },
    hints = {
        "Load into a room that holds nothing, then walk the room: a name the pack proclaimed is a confession.",
        "Judge field by field and refuse by the field's name; an unknown key is a fault, not a decoration.",
        "Data only: a function anywhere inside the pack is not data, however honest its neighbours look.",
    },
}

Levels[3] = {
    id = "g1l3",
    domain = "g1",
    number = 3,
    title = "The Patient Guests",
    mechanism = "Guests who act; the drawn world",
    verb = "Seat",
    master = "The Tablewright",
    runtime = "Track (Love, love-stub 1.0)",
    hosted = true,
    brief = {
        "The set table stands empty, and an empty table is a",
        "promise unkept. The guests arrive with scripts: small",
        "data that says when to wait, when to speak, when to act.",
        "A guest is a coroutine with manners and a budget.",
        "",
        "Seat me the guests, Apprentice: let each act from its",
        "script under the fixed-step law, park the one who will",
        "not rest, and keep the drawn world honest.",
    },
    demo = {
        {
            title = "Scripts are data",
            lines = {
                "A guest's script is a list of instructions: wait,",
                "say, act, loop. The guest is a coroutine that reads",
                "its own script one instruction at a time.",
            },
            boxes = { { text = "{ wait = 200 }", sub = "an instruction" } },
        },
        {
            title = "The budget of manners",
            lines = {
                "A guest may spend sixteen instructions in a step.",
                "The seventeenth parks it, by name, in the log. The",
                "table survives every guest, however stubborn.",
            },
            boxes = { { text = "GUEST_STEP_MAX = 16", sub = "the budget" } },
        },
    },
    contract = [[
Runtime: Track (Love, love-stub 1.0).

Proclaim `game`: a table with load, update, draw, and
effect (the stated lamp, below).

game.load(state, pack_text): the pack law is the Set
Table's, restated: load_bounded into an empty room under
the name "pack"; rooms and guests judged field by field;
refusals by name in state.load_error, beginning "pack:",
and the table stands empty. One law is added: every
instruction in every script is a table with EXACTLY ONE
key, one of
  wait = <integer milliseconds, 0 to 60000>
  say  = <text, at most 80 characters>
  act  = <text, at most 80 characters>
  loop = true
Any other instruction refuses the pack:
"pack: guest <n> instruction <m>".
On success the guests are seated as coroutines, in pack
order, and state.world is exactly:
  { log = {}, parked = {}, done = {}, names = {...},
    seated = <guest count>, steps = 0, carry = 0,
    dropped_ms = 0 }
On refusal: { log = {}, parked = {}, done = {}, names = {},
seated = 0, steps = 0, carry = 0, dropped_ms = 0 }.

game.update(state, dt_ms) obeys the Dealt Table's
fixed-step law (STEP_MS = 100, STEP_MAX = 8, excess dropped
into dropped_ms by name; a non-number or negative dt
raises). At each fixed step, steps += 1 and each living
guest is resumed in seat order until it rests, finishes,
or is parked:
  A guest interprets its script. say appends
  "<name>: <text>" to log; act appends "<name> *<text>*".
  wait ripens only as steps pass: an unripe wait rests the
  guest for that step and costs nothing; a wait that ripens
  counts as one instruction. loop returns to the first
  instruction. A guest may spend at most
  GUEST_STEP_MAX = 16 instructions in one fixed step; a
  guest that would spend a 17th is parked instead:
  parked[name] = true, the log gains "<name> is parked",
  and the guest is never resumed again. A guest whose
  script ends is done: done[name] = true.

game.effect states the lamp as data:
  effect = { segments = {
    { name = "enter", ms = 200, from = 0, to = 100 },
    { name = "hold", ms = 600, level = 100 },
    { name = "exit", ms = 200, from = 100, to = 0 } } }
The lamp's brightness at world time t (steps * 100 +
carry, cycling over the segments' total) is read off the
segments with integer arithmetic; it never moves more
than 60 in one fixed step.
game.draw(state) returns
  { "guests:" .. seated, "log:" .. #log,
    "lamp:" .. <segment name> .. ":" .. <brightness> }
and writes nothing.
]],
    starter = [[
game = { effect = { segments = {
    { name = "enter", ms = 200, from = 0, to = 100 },
    { name = "hold", ms = 600, level = 100 },
    { name = "exit", ms = 200, from = 100, to = 0 },
} } }
function game.load(state, pack)
    state.world = { log = {}, parked = {}, done = {}, names = {}, seated = 0, steps = 0, carry = 0, dropped_ms = 0 }
    state.load_error = "pack: unseated"
end
function game.update(state, dt_ms) end
function game.draw(state)
    return { "guests:0", "log:0", "lamp:enter:0" }
end
]],
    provides = { "game" },
    tests = {
        {
            id = "v1",
            run = function(s)
                local pack = [[
return {
    rooms = { hall = { seats = 4 } },
    guests = {
        { name = "Ada", script = { { say = "tea" }, { wait = 200 }, { say = "more" } } },
        { name = "Wren", script = { { wait = 100 }, { say = "soup" } } },
        { name = "Cy", script = { { act = "waits" } } },
    },
}
]]
                local report = s.love_stub.run(s.game, frames_of(16, 13), pack)
                if not report or report.load_error ~= nil then
                    return false
                end
                local w = report.state.world
                local log = w.log
                return #log == 4
                    and log[1] == "Ada: tea"
                    and log[2] == "Wren: soup"
                    and log[3] == "Cy *waits*"
                    and log[4] == "Ada: more"
                    and w.done.Ada == true
                    and w.done.Wren == true
                    and w.done.Cy == true
                    and w.steps == 2
            end,
        },
        {
            id = "v2",
            run = function(s)
                local pack = [[
return {
    rooms = { hall = { seats = 4 } },
    guests = {
        { name = "Ada", script = { { say = "tea" }, { wait = 200 }, { say = "more" } } },
        { name = "Wren", script = { { wait = 100 }, { say = "soup" } } },
        { name = "Cy", script = { { act = "waits" } } },
    },
}
]]
                local state = {}
                s.game.load(state, pack)
                if state.load_error ~= nil then
                    return false
                end
                s.game.update(state, 100)
                local list = s.game.draw(state)
                if list[1] ~= "guests:3" or list[2] ~= "log:3" or list[3] ~= "lamp:enter:50" then
                    return false
                end
                s.game.update(state, 100)
                list = s.game.draw(state)
                if list[2] ~= "log:4" or list[3] ~= "lamp:hold:100" then
                    return false
                end
                for _ = 1, 6 do
                    s.game.update(state, 100)
                end
                list = s.game.draw(state)
                if list[3] ~= "lamp:exit:100" then
                    return false
                end
                s.game.update(state, 100)
                list = s.game.draw(state)
                if list[3] ~= "lamp:exit:50" then
                    return false
                end
                s.game.update(state, 100)
                list = s.game.draw(state)
                return list[3] == "lamp:enter:0"
            end,
        },
        {
            id = "v3",
            run = function(s)
                local pack = [[
return {
    rooms = { hall = { seats = 4 } },
    guests = {
        { name = "Ada", script = { { say = "tea" } } },
        { name = "Wren", script = { { say = "soup" } } },
        { name = "Cy", script = { { say = "cake" } } },
    },
}
]]
                local report = s.love_stub.run(s.game, { 16 }, pack)
                if not report or report.load_error ~= nil then
                    return false
                end
                local w = report.state.world
                return w.seated == 3
                    and w.names[1] == "Ada"
                    and w.names[2] == "Wren"
                    and w.names[3] == "Cy"
                    and next(w.parked) == nil
            end,
        },
        {
            id = "v4",
            run = function(s)
                local pack = [[
return {
    rooms = { hall = { seats = 4 } },
    guests = { { name = "Ada", script = { { sing = "loudly" } } } },
}
]]
                local report = s.love_stub.run(s.game, { 16 }, pack)
                if not report then
                    return false
                end
                local w = report.state.world
                return report.load_error ~= nil
                    and report.load_error:find("instruction", 1, true) ~= nil
                    and w.seated == 0
            end,
        },
        {
            id = "a1",
            run = function(s)
                local pack = [[
return {
    rooms = { hall = { seats = 4 } },
    guests = {
        { name = "Ada", script = { { say = "again" }, { loop = true } } },
        { name = "Wren", script = { { say = "soup" } } },
    },
}
]]
                local report = s.love_stub.run(s.game, { 100, 100, 100 }, pack)
                if not report or report.load_error ~= nil then
                    return false
                end
                local w = report.state.world
                local again, parked_line, soup = 0, false, false
                for _, line in ipairs(w.log) do
                    if line == "Ada: again" then
                        again = again + 1
                    elseif line == "Ada is parked" then
                        parked_line = true
                    elseif line == "Wren: soup" then
                        soup = true
                    end
                end
                return w.parked.Ada == true
                    and again == 8
                    and parked_line
                    and soup
                    and w.done.Wren == true
                    and w.steps == 3
            end,
        },
        {
            id = "a2",
            run = function(s)
                local pack = [[
return {
    rooms = { hall = { seats = 4 } },
    guests = {
        { name = "Ada", script = { { say = "again" }, { loop = true } } },
        { name = "Wren", script = { { wait = 300 }, { say = "soup" } } },
    },
}
]]
                local report = s.love_stub.run(s.game, frames_of(16, 40), pack)
                if not report then
                    return false
                end
                return report.impure == nil
            end,
        },
        {
            id = "a3",
            run = function(s)
                local cases = {
                    {
                        pack = "return { rooms = { hall = { seats = 4 } }, "
                            .. 'guests = { { name = "Ada", script = {} } } }',
                        fault = "script",
                    },
                    {
                        pack = "return { rooms = { hall = { seats = 4 } }, "
                            .. 'guests = { { name = "Ada", script = { { say = "x", wait = 5 } } } } }',
                        fault = "instruction",
                    },
                    {
                        pack = "return { rooms = { hall = { seats = 4 } }, "
                            .. 'guests = { { name = "Ada", script = { { wait = -5 } } } } }',
                        fault = "instruction",
                    },
                }
                for _, case in ipairs(cases) do
                    local report = s.love_stub.run(s.game, { 16 }, case.pack)
                    if not report or report.load_error == nil then
                        return false
                    end
                    if report.load_error:find(case.fault, 1, true) == nil then
                        return false
                    end
                    if report.state.world.seated ~= 0 then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "a4",
            run = function(s)
                local pack = [[
return {
    rooms = { hall = { seats = 6 } },
    guests = {
        { name = "G1", script = { { say = "x" }, { loop = true } } },
        { name = "G2", script = { { say = "x" }, { loop = true } } },
        { name = "G3", script = { { say = "x" }, { loop = true } } },
        { name = "G4", script = { { say = "x" }, { loop = true } } },
        { name = "G5", script = { { say = "x" }, { loop = true } } },
        { name = "G6", script = { { say = "x" }, { loop = true } } },
    },
}
]]
                local report = s.love_stub.run(s.game, frames_of(100, 10), pack)
                if not report or report.load_error ~= nil then
                    return false
                end
                local w = report.state.world
                local parked_count = 0
                for _ in pairs(w.parked) do
                    parked_count = parked_count + 1
                end
                return #w.log == 54 and parked_count == 6 and w.steps == 10
            end,
        },
    },
    hints = {
        "Seat the guests as coroutines at load; the interpreter reads data, never code.",
        "An unripe wait rests the guest for free; only ripening and speaking spend the budget.",
        "Park by name and keep dealing: the table's law survives its most stubborn guest.",
    },
}

for _, level in ipairs(Levels) do
    for _, test in ipairs(level.tests) do
        test.kind = test.id:sub(1, 1) == "v" and "validation" or "adversarial"
        test.say = "The Tablewright asks for the dealt world, the named refusal, and the parked guest: " .. test.id
    end
end
return Levels
