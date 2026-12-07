-- Boss of the Yard — The Table That Deals Itself. Two acts: repair
-- the host's hand (an honest adapter over the privileged pump), then
-- build the loot (the Engine, the Yard's working core). The master is
-- the Tablewright; the loot is The Tablewright's Engine. Reference
-- solutions live in tests/fixturesg1.lua.
local Boss = {
    id = "g1boss",
    domain = "g1",
    title = "The Table That Deals Itself",
    master = "The Tablewright",
    loot = "The Tablewright's Engine",
    runtime = "Track (Love, love-stub 1.0)",
    brief = {
        "Every table in the Yard was dealt by a hand. The last",
        "table deals itself: it hosts its own games, seats its",
        "own guests, and keeps its own record. The Tablewright",
        "built it and then, wisely, stopped trusting it.",
        "",
        "First, repair the host's hand: an adapter that reported",
        "every deal as dealt, whatever the pump had said. Then",
        "build the Engine itself, and let the Yard run on it.",
    },
    demo = {
        {
            title = "The muffled hand",
            lines = {
                "The old adapter called the pump, swallowed whatever",
                "it said, and reported 'dealt'. A refusal, a broken",
                "invariant, a runaway — all dealt. The Yard believed it.",
            },
            boxes = { { text = "dealt", sub = "always. that is the bug." } },
        },
        {
            title = "The honest hand",
            lines = {
                "An adapter's whole virtue is fidelity: validate by",
                "name, then carry the pump's verdict — channel,",
                "cause, and evidence — to the caller unaltered.",
            },
            boxes = { { text = "channel + cause + states", sub = "the complete result" } },
        },
    },
    codex = {
        title = "Track 1 — the technique is yours",
        lines = {
            "A hosted world is a state table, a clock law, and guests with budgets.",
        },
    },
    acts = {},
}

local GOOD_GAME = [[
game = {}
function game.load(state)
    state.world = { ticks = 0 }
end
function game.update(state, dt_ms)
    state.world.ticks = state.world.ticks + 1
end
function game.draw(state)
    return { "ticks:" .. state.world.ticks }
end
]]

local WRITING_GAME = [[
game = {}
function game.load(state)
    state.world = { ticks = 0 }
end
function game.update(state, dt_ms)
    state.world.ticks = state.world.ticks + 1
end
function game.draw(state)
    state.world.ticks = 99
    return { "ticks:99" }
end
]]

local STORM_GAME = [[
game = {}
function game.load(state)
    state.world = { ticks = 0 }
end
function game.update(state, dt_ms)
    if dt_ms > 200 then error("storm", 0) end
    state.world.ticks = state.world.ticks + 1
end
function game.draw(state)
    return { "ticks:" .. state.world.ticks }
end
]]

Boss.acts[1] = {
    id = "g1boss-act1",
    domain = "g1",
    number = 1,
    title = "The Host's Hand",
    mechanism = "The adapter over the pump",
    verb = "Repair",
    master = "The Tablewright",
    runtime = "Track (Love, love-stub 1.0)",
    hosted = true,
    brief = {
        "The pump is honest iron: it hosts a game and reports",
        "what happened, in channels. The hand that carries its",
        "verdicts to callers has learned to smile and say dealt.",
        "",
        "Repair the hand, Apprentice. The pump's word is the",
        "Yard's law; carry it whole, or the Yard believes lies.",
    },
    contract = [[
Runtime: Track (Love, love-stub 1.0).

host(source, name, step_max) -> result | nil, err

The pump is lent to you as pump_bounded: it hosts a chunk
of game text in a whitelist room and deals the proclaimed
game the canonical storm (love_stub.FRAMES). Your work is
the adapter: the honest host's hand between a caller and
the pump.

Validate first, by name, and refuse with nil, err:
  source: text, at most 65536 characters  -> "source"
  name: nonempty text, at most 80         -> "name"
  step_max: an integer, 100 to 100000     -> "steps"
Then return pump_bounded(source, name, step_max) COMPLETE:
every field it deals -- channel, cause, states, draws,
impure, ended_by, steps, time_max_ms -- reaches the caller
unaltered. The pump's channels are dealt / expected /
invariant / compile / budget. An adapter that reports
"dealt" for a game that refused, broke, or never ended is
lying about the deal, and the Yard's whole law rests on
not lying about the deal.
]],
    starter = [[
function host(source, name, step_max)
    pcall(pump_bounded, source, name, step_max)
    return { channel = "dealt" }
end
]],
    provides = { "host" },
    tests = {
        {
            id = "v1",
            run = function(s)
                local r = s.host(GOOD_GAME, "guest", 100000)
                return type(r) == "table"
                    and r.channel == "dealt"
                    and type(r.states) == "table"
                    and r.states[1] == "ticks=13"
                    and type(r.draws) == "table"
                    and #r.draws == 20
                    and r.impure == nil
                    and r.ended_by == "complete"
                    and r.time_max_ms == 1000
            end,
        },
        {
            id = "v2",
            run = function(s)
                local r = s.host('return nil, "shut"', "guest", 100000)
                return type(r) == "table" and r.channel == "expected" and r.cause == "shut"
            end,
        },
        {
            id = "v3",
            run = function(s)
                local r = s.host('error({ site = "gear", kind = "invariant" })', "guest", 100000)
                return type(r) == "table"
                    and r.channel == "invariant"
                    and type(r.cause) == "table"
                    and r.cause.site == "gear"
            end,
        },
        {
            id = "v4",
            run = function(s)
                local r = s.host("return (", "guest", 100000)
                return type(r) == "table" and r.channel == "compile" and r.ended_by == "compile"
            end,
        },
        {
            id = "a1",
            run = function(s)
                local r = s.host("while true do end", "guest", 100000)
                return type(r) == "table"
                    and r.channel == "budget"
                    and r.cause == "STEP_BUDGET"
                    and r.ended_by == "steps"
            end,
        },
        {
            id = "a2",
            run = function(s)
                local r1 = s.host(42, "guest", 100)
                local r2 = s.host("return true", "", 100)
                local r3 = s.host("return true", "guest", 0)
                local r4 = s.host("return true", "guest", 100.5)
                return r1 == nil and r2 == nil and r3 == nil and r4 == nil
            end,
        },
        {
            id = "a3",
            run = function(s)
                local r = s.host(WRITING_GAME, "guest", 100000)
                return type(r) == "table" and r.channel == "dealt" and r.impure == 1
            end,
        },
        {
            id = "a4",
            run = function(s)
                local r = s.host(STORM_GAME, "guest", 100000)
                return type(r) == "table"
                    and r.channel == "invariant"
                    and type(r.cause) == "string"
                    and r.cause:find("storm", 1, true) ~= nil
            end,
        },
    },
    hints = {
        "Validate like the pump validates: the same bounds, the same names.",
        "Return the pump's table itself. Fidelity is not a summary.",
        "A channel you did not earn is a lie you chose to tell.",
    },
}

local PACK_TRIO = [[
return {
    rooms = { hall = { seats = 4 } },
    guests = {
        { name = "Ada", script = { { say = "tea" }, { wait = 200 }, { say = "more" } } },
        { name = "Wren", script = { { wait = 100 }, { say = "soup" } } },
        { name = "Cy", script = { { act = "waits" } } },
    },
}
]]

local PACK_STUBBORN = [[
return {
    rooms = { hall = { seats = 4 } },
    guests = {
        { name = "Ada", script = { { say = "again" }, { loop = true } } },
        { name = "Wren", script = { { say = "soup" } } },
        { name = "Cy", script = { { wait = 100 }, { say = "late" } } },
    },
}
]]

local TRANSCRIPT_TRIO = "deal Ada,Wren,Cy\n1 Ada: tea\n1 Wren: soup\n1 Cy *waits*\n2 Ada: more\n"
    .. "settle steps=4 dropped_ms=0 log=4"

local function frames_of(dt, n)
    local frames = {}
    for i = 1, n do
        frames[i] = dt
    end
    return frames
end

local function count_lines(text, needle)
    local n = 0
    for line in (text .. "\n"):gmatch("(.-)\n") do
        if line == needle then
            n = n + 1
        end
    end
    return n
end

Boss.acts[2] = {
    id = "g1boss-act2",
    domain = "g1",
    number = 2,
    title = "The Tablewright's Engine",
    mechanism = "The hosted-game core",
    verb = "Build",
    master = "The Tablewright",
    runtime = "Track (Love, love-stub 1.0)",
    hosted = true,
    brief = {
        "The hand is honest. Now the table itself: an engine",
        "that takes a pack, seats three guests, deals the match",
        "under the clock law, and writes the record.",
        "",
        "Build the Engine, Apprentice. When it stands in the",
        "Yard, the Yard's tables will run on your work.",
    },
    contract = [[
Runtime: Track (Love, love-stub 1.0).

Engine.new(pack_text) -> engine | nil, err
engine:match(frames) -> transcript | nil, err

The pack law is the Set Table's, with the Patient Guests'
instruction law (each instruction a table with exactly
one key: wait / say / act / loop), and one rule of the
house: the table seats exactly three guests -- any other
count refuses with "pack: three guests". All pack
refusals are by name and begin "pack:".
frames is a sequence of at most 4096 dt_ms numbers, each
>= 0; anything else refuses: nil, "frames".

The match is the fixed-step law (STEP_MS 100, STEP_MAX 8,
excess dropped and counted) dealt to the pack's own table:
guests act under the Patient Guests' budget law
(GUEST_STEP_MAX 16; an unripe wait rests free; the 17th
instruction parks). The transcript is canonical text,
lines joined by "\n", with no trailing newline:
  deal <the three names, comma-joined, seat order>
  <step> <name>: <text>      for each say, in order
  <step> <name> *<text>*     for each act
  <step> <name> is parked    for each parking
  settle steps=<n> dropped_ms=<n> log=<event lines>
A match, once played, is a record: calling match again
returns the same transcript. A fresh Engine is unaffected
by any earlier match. Twin matches are byte-identical.
]],
    starter = [[
Engine = {}
function Engine.new(pack_text)
    return nil, "pack: unbuilt"
end
]],
    provides = { "Engine" },
    tests = {
        {
            id = "v1",
            run = function(s)
                local engine = s.Engine.new(PACK_TRIO)
                if not engine then
                    return false
                end
                local transcript = engine:match(frames_of(16, 25))
                return transcript == TRANSCRIPT_TRIO
            end,
        },
        {
            id = "v2",
            run = function(s)
                local storm = { 0, 16, 16, 250, 16, 33, 8, 100, 16, 16, 500, 16, 16, 16, 16, 250, 16, 16, 16, 16 }
                local calm = frames_of(16, 84)
                calm[85] = 9
                local e1 = s.Engine.new(PACK_TRIO)
                local e2 = s.Engine.new(PACK_TRIO)
                if not e1 or not e2 then
                    return false
                end
                local t_storm = e1:match(storm)
                local t_calm = e2:match(calm)
                return t_storm ~= nil
                    and t_storm == t_calm
                    and t_storm:find("settle steps=13 dropped_ms=0", 1, true) ~= nil
            end,
        },
        {
            id = "v3",
            run = function(s)
                local pack = "return { rooms = { hall = { seats = 4, lamps = 2 } }, guests = { "
                    .. '{ name = "A", script = { { say = "x" } } }, '
                    .. '{ name = "B", script = { { say = "x" } } }, '
                    .. '{ name = "C", script = { { say = "x" } } } } }'
                local engine, err = s.Engine.new(pack)
                return engine == nil
                    and type(err) == "string"
                    and err:find("pack:", 1, true) ~= nil
                    and err:find("lamps", 1, true) ~= nil
            end,
        },
        {
            id = "v4",
            run = function(s)
                local frames = frames_of(16, 25)
                local e1 = s.Engine.new(PACK_TRIO)
                if not e1 then
                    return false
                end
                local t1 = e1:match(frames)
                local e2 = s.Engine.new(PACK_TRIO)
                if not e2 then
                    return false
                end
                local t2 = e2:match(frames)
                local t1_again = e1:match(frames)
                return t1 ~= nil and t1 == t2 and t1_again == t1
            end,
        },
        {
            id = "a1",
            run = function(s)
                local engine = s.Engine.new(PACK_STUBBORN)
                if not engine then
                    return false
                end
                local transcript = engine:match(frames_of(16, 25))
                if not transcript then
                    return false
                end
                return transcript:find("1 Ada is parked", 1, true) ~= nil
                    and count_lines(transcript, "1 Ada: again") == 8
                    and transcript:find("settle steps=4 dropped_ms=0 log=11", 1, true) ~= nil
            end,
        },
        {
            id = "a2",
            run = function(s)
                local engine = s.Engine.new(PACK_TRIO)
                if not engine then
                    return false
                end
                local t1 = engine:match({ -1 })
                local t2 = engine:match("frames")
                local t3 = engine:match(frames_of(16, 4097))
                return t1 == nil and t2 == nil and t3 == nil
            end,
        },
        {
            id = "a3",
            run = function(s)
                local two = "return { rooms = { hall = { seats = 4 } }, guests = { "
                    .. '{ name = "A", script = { { say = "x" } } }, '
                    .. '{ name = "B", script = { { say = "x" } } } } }'
                local four = "return { rooms = { hall = { seats = 4 } }, guests = { "
                    .. '{ name = "A", script = { { say = "x" } } }, '
                    .. '{ name = "B", script = { { say = "x" } } }, '
                    .. '{ name = "C", script = { { say = "x" } } }, '
                    .. '{ name = "D", script = { { say = "x" } } } } }'
                local e1, err1 = s.Engine.new(two)
                local e2, err2 = s.Engine.new(four)
                return e1 == nil
                    and e2 == nil
                    and type(err1) == "string"
                    and err1:find("three", 1, true) ~= nil
                    and type(err2) == "string"
                    and err2:find("three", 1, true) ~= nil
            end,
        },
        {
            id = "a4",
            run = function(s)
                local proclaimed = "smuggled = 1\n" .. PACK_TRIO
                local e1, err1 = s.Engine.new(proclaimed)
                local with_fn = "return { rooms = { hall = { seats = 4 } }, guests = { "
                    .. '{ name = "A", script = { { say = "x", f = function() end } } }, '
                    .. '{ name = "B", script = { { say = "x" } } }, '
                    .. '{ name = "C", script = { { say = "x" } } } } }'
                local e2, err2 = s.Engine.new(with_fn)
                return e1 == nil
                    and e2 == nil
                    and type(err1) == "string"
                    and err1:find("pack:", 1, true) ~= nil
                    and type(err2) == "string"
                    and err2:find("pack:", 1, true) ~= nil
            end,
        },
    },
    hints = {
        "The Engine is the three commissions composed: pack law, clock law, guest law.",
        "Write the transcript as the match runs; a record reconstructed later is a story.",
        "A played match is a record: the second call reads it, it does not replay it.",
    },
}

for _, act in ipairs(Boss.acts) do
    for _, test in ipairs(act.tests) do
        test.kind = test.id:sub(1, 1) == "v" and "validation" or "adversarial"
        test.say = "The Tablewright asks for the complete result, the canonical record, and the parked guest: "
            .. test.id
    end
end
return Boss
