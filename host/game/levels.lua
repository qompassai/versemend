-- Domain 1 — Values & the two truths. Kept by the Keeper of Lamps.
-- Levels are data: brief, demonstration cards, contract, starter code,
-- the gate suite (half validation, half adversarial), a hint ladder,
-- and for every test the plain words the Keeper speaks when it is the
-- first to fail. Reference solutions live in tests/fixtures.lua, never
-- in the game.
local Levels = {}

Levels[#Levels + 1] = {
    id = "d1l1",
    domain = 1,
    number = 1,
    title = "The Census",
    mechanism = "The eight kinds",
    verb = "Receive",
    brief = {
        "The great table is laid by inscription each morning, and some",
        "mornings a place is simply not there. Before the hall can be",
        "served, someone must say what IS on the table — every thing by",
        "its kind, no thing by its name.",
        "",
        "Take the census of the table, Apprentice. Count each entry by",
        "the kind of its value. An entry whose value is absent is not",
        "an error in the world: absence is a value, and it is counted",
        "under its own kind like any other.",
    },
    demo = {
        {
            title = "The table at morning",
            lines = {
                "Three places are laid. Look at what each holds —",
                "not at the name card in front of it.",
            },
            boxes = {
                { text = "3", sub = "?" },
                { text = '"lamp"', sub = "?" },
                { text = "true", sub = "?" },
            },
        },
        {
            title = "Kinds, not names",
            lines = {
                "The tongue names eight kinds of value. Ask a value",
                "its kind with type() — it answers honestly, whatever",
                "the name card says.",
            },
            boxes = {
                { text = "3", sub = "number" },
                { text = '"lamp"', sub = "string" },
                { text = "true", sub = "boolean" },
            },
        },
        {
            title = "The empty place",
            lines = {
                "A fourth place is laid, and nothing is on it. The",
                "nothing has a kind too, and its kind is a word the",
                "tongue says plainly: nil.",
            },
            boxes = {
                { text = "3", sub = "number" },
                { text = '"lamp"', sub = "string" },
                { text = "true", sub = "boolean" },
                { text = "—", sub = "nil" },
            },
        },
    },
    contract = "census(entries) -> string\n"
        .. "  entries: an array of entry tables, { name = ..., value = ... }.\n"
        .. "  An entry's value may be absent; count it under its kind.\n"
        .. '  Return one line per kind present: "<kind> <count>", kinds\n'
        .. '  in alphabetical order, lines joined with "\\n".',
    starter = [=[
-- The Census (Domain 1, Level 1)
-- Contract: census(entries) -> string
--   entries: an array of entry tables { name = ..., value = ... }.
--   An entry's value may be absent; absence is a value too —
--   count it under its own kind.
--   Return one line per kind present: "<kind> <count>", kinds in
--   alphabetical order, lines joined with "\n".
function census(entries)
    -- the seam is here: this draft counts places, not kinds
    return "places " .. #entries
end
]=],
    provides = { "census" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "The plain table was miscounted: three things, three kinds, one each.",
            run = function(env)
                local e = {
                    { name = "Ada", value = 3 },
                    { name = "Bo", value = "lamp" },
                    { name = "Cy", value = true },
                }
                return env.census(e) == "boolean 1\nnumber 1\nstring 1"
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "An empty table has an empty census — no lines at all.",
            run = function(env)
                return env.census({}) == ""
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "Three and three-and-a-half are one kind: number. The census counts kinds.",
            run = function(env)
                local e = {
                    { name = "A", value = 3 },
                    { name = "B", value = 3.5 },
                    { name = "C", value = {} },
                    { name = "D", value = function() end },
                }
                return env.census(e) == "function 1\nnumber 2\ntable 1"
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "A place holding false is a place holding something. false is a value.",
            run = function(env)
                local e = { { name = "Ada", value = false } }
                return env.census(e) == "boolean 1"
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "The empty place was not counted. Absence is a value: receive it.",
            run = function(env)
                local e = {
                    { name = "Ada", value = 1 },
                    { name = "The Hollow Place" },
                }
                return env.census(e) == "nil 1\nnumber 1"
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "A thing was counted by its name card. A function's kind is not its name.",
            run = function(env)
                local e = {
                    { name = "greeting", value = function() end },
                    { name = "sum", value = "a string" },
                }
                return env.census(e) == "function 1\nstring 1"
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "The thread was missed, or the strings were split apart. Kinds gather.",
            run = function(env)
                local e = {
                    { name = "A", value = "x" },
                    { name = "B", value = coroutine.create(function() end) },
                    { name = "C", value = "y" },
                }
                return env.census(e) == "string 2\nthread 1"
            end,
        },
    },
    hints = {
        "Walk every entry. For each one, ask its value for its kind: type(entry.value).",
        "Keep a count per kind in a table of your own. A kind you have not seen yet counts from zero — (counts[kind] or 0) + 1.",
        'Collect the kinds, table.sort them, and build one line per kind: kind .. " " .. count. Join the lines with "\\n".',
    },
}

Levels[#Levels + 1] = {
    id = "d1l2",
    domain = 1,
    number = 2,
    title = "The Two Truths",
    mechanism = "Truthiness",
    verb = "Receive",
    brief = {
        "The hall door is kept by an old inscription, written by a",
        "traveller from a stricter country — a place where zero means",
        "no and every question is answered yes or no. Here, the tongue",
        "knows only two false things: nil, and false itself. Everything",
        "else is true, even when it looks like nothing.",
        "",
        "The inscription refuses guests it should admit, and admits",
        "one guest it should refuse: a member whose rite was suspended",
        "by a chosen word. Repair the door-keeping. A value the user",
        "chose — even false, even nothing-looking — must survive your",
        "keeping exactly as chosen.",
    },
    demo = {
        {
            title = "Two false things",
            lines = {
                "In the old tongue, only nil and false are false.",
                "Zero is true. The empty string is true. A carved",
                "token in the hand is true.",
            },
            boxes = {
                { text = "nil", sub = "false" },
                { text = "false", sub = "false" },
                { text = "0", sub = "true" },
                { text = '""', sub = "true" },
            },
        },
        {
            title = "The clobbering word",
            lines = {
                "Write `options.enabled or true` and a guest who",
                "chose false is overruled — the `or` cannot tell",
                '"absent" from "chosen false". Only one test can:',
                "enabled == nil.",
            },
            boxes = {
                { text = "absent", sub = "nil" },
                { text = "suspended", sub = "false" },
                { text = "in force", sub = "true" },
            },
        },
    },
    contract = 'admit(guest, options) -> "admit" | "refuse"\n'
        .. "  The rite in force admits a guest who holds standing while\n"
        .. "  a place remains. Absent `enabled` means the rite has not\n"
        .. "  been suspended; only a chosen false suspends it. Standing\n"
        .. "  is any truthy value. places == 0 means the hall is full.\n"
        .. "fee(options) -> number\n"
        .. "  The door fee in coppers. Absent fee: the standard 2.\n"
        .. "  A fee of false means the guild waived it: the fee owed is 0.",
    starter = [=[
-- The Two Truths (Domain 1, Level 2) — repair
-- Contract: admit(guest, options) -> "admit" | "refuse"
--   The rite in force admits a guest who holds standing while a
--   place remains. Absent `enabled` means the rite has not been
--   suspended; only a chosen false suspends it. Standing is any
--   truthy value. places == 0 means the hall is full.
-- fee(options) -> number
--   The door fee in coppers. Absent fee: the standard 2.
--   A fee of false means the guild waived it: the fee owed is 0.
function admit(guest, options)
    local enabled = options.enabled or true
    if enabled == false then return "refuse" end
    if guest.member == true and options.places ~= 0 then
        return "admit"
    end
    return "refuse"
end

function fee(options)
    return options.fee or 2
end
]=],
    provides = { "admit", "fee" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "A plain member, rite in force, places free — the door refused them.",
            run = function(env)
                return env.admit({ name = "Ada", member = true }, { enabled = true, places = 2 }) == "admit"
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "A guest with no standing was admitted. Absent standing refuses.",
            run = function(env)
                return env.admit({ name = "Bo" }, { enabled = true, places = 2 }) == "refuse"
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "A chosen suspension was overruled. false is a value the user chose.",
            run = function(env)
                return env.admit({ member = true }, { enabled = false, places = 2 }) == "refuse"
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "A full hall admitted one more. Zero places is a fact, not an absence.",
            run = function(env)
                return env.admit({ member = true }, { enabled = true, places = 0 }) == "refuse"
            end,
        },
        {
            id = "v5",
            kind = "validation",
            say = "The fee is wrong on a plain day: absent fee is 2, a stated fee is itself.",
            run = function(env)
                return env.fee({}) == 2 and env.fee({ fee = 5 }) == 5
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "Standing written in words was refused. Truth is not spelled `true`.",
            run = function(env)
                return env.admit({ member = "of the guild" }, { enabled = true, places = 1 }) == "admit"
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "An unspoken rite was treated as suspended. Absence is tested with == nil, never by spelling.",
            run = function(env)
                return env.admit({ member = true }, { places = 1 }) == "admit"
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "A waived fee was charged anyway. false was chosen; it must survive.",
            run = function(env)
                return env.fee({ fee = false }) == 0
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "A guest holding the carved token was refused. A table in the hand is true.",
            run = function(env)
                return env.admit({ member = {} }, { enabled = true, places = 1 }) == "admit"
            end,
        },
    },
    hints = {
        "Two seams, both spelled with comparisons from a stricter country. Find every place the draft tests a value against a spelling of truth.",
        "`x or default` cannot tell absent from chosen-false. The absence test is x == nil; the suspension test is x == false.",
        "Standing is a truthiness question: `if not guest.member` refuses exactly the two false things. Nothing else needs spelling.",
    },
}

Levels[#Levels + 1] = {
    id = "d1l3",
    domain = 1,
    number = 3,
    title = "The Assayer's Scales",
    mechanism = "Numbers with two natures",
    verb = "Receive",
    brief = {
        "The guild's assayer weighs every tithe on two scales, and",
        "both scales are honest. A number in the old tongue wears one",
        "of two natures — integer or float — and the seam shows in",
        "division, in remainders, in how a weight is written down.",
        "",
        "Build the assayer's small library. Every operation must",
        "state which nature its result carries, and prove it: a",
        "halving that owes whole pieces, a sharing that owes exact",
        "parts, a remainder that follows its divisor's sign, and a",
        "weighing written so it can be read back to the same weight.",
    },
    demo = {
        {
            title = "Two scales, both honest",
            lines = {
                "Seven coppers, split two ways. The whole-piece",
                "scale says 3, and one copper remains. The exact",
                "scale says 3.5. Neither scale is lying; they are",
                "answering different questions.",
            },
            boxes = {
                { text = "7 // 2", sub = "3, integer" },
                { text = "7 / 2", sub = "3.5, float" },
            },
        },
        {
            title = "Equal, and not the same",
            lines = {
                "1 and 1.0 weigh the same — the comparison says so.",
                "But lay them on the nature scale and they differ.",
                "A contract names which scale a result answers to.",
            },
            boxes = {
                { text = "1 == 1.0", sub = "true" },
                { text = "math.type(1)", sub = "integer" },
                { text = "math.type(1.0)", sub = "float" },
            },
        },
    },
    contract = "assay — a table of the assayer's operations:\n"
        .. "  assay.halve(n, d)  -> n // d: whole pieces; integer nature.\n"
        .. "  assay.share(n, d)  -> n / d: exact parts; float nature.\n"
        .. "  assay.rest(n, d)   -> n % d: the remainder; its sign follows\n"
        .. "    the divisor, its nature follows the operands.\n"
        .. '  assay.nature(v)    -> "integer" | "float" for numbers,\n'
        .. "    otherwise the value's kind.\n"
        .. "  assay.weigh(v)     -> the written weight: integers plainly,\n"
        .. "    floats so they read back to the identical value.\n"
        .. "  assay.same(a, b)   -> true when a == b, across the seam.",
    starter = [=[
-- The Assayer's Scales (Domain 1, Level 3)
-- Contract: assay — a table of operations. Each result carries a
-- nature, and the nature is part of the contract:
--   assay.halve(n, d) -> n // d   (integer nature)
--   assay.share(n, d) -> n / d    (float nature)
--   assay.rest(n, d)  -> n % d    (sign follows the divisor)
--   assay.nature(v)   -> "integer" | "float" | the value's kind
--   assay.weigh(v)    -> the written weight, readable back exactly
--   assay.same(a, b)  -> a == b, across the seam
assay = {}

function assay.halve(n, d)
    -- the seam is here
    return 0
end

function assay.share(n, d)
    return 0
end

function assay.rest(n, d)
    return 0
end

function assay.nature(v)
    return ""
end

function assay.weigh(v)
    return ""
end

function assay.same(a, b)
    return false
end
]=],
    provides = { "assay" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "The halving is wrong: seven halved owes three whole pieces, of integer nature.",
            run = function(env)
                local h = env.assay.halve(7, 2)
                return h == 3 and env.assay.nature(h) == "integer"
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "The sharing is wrong: seven shared by two is three and a half, a float.",
            run = function(env)
                local s = env.assay.share(7, 2)
                return s == 3.5 and env.assay.nature(s) == "float"
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "One and one-point-nought are equal but not the same nature. Both halves must hold.",
            run = function(env)
                return env.assay.same(1, 1.0) == true
                    and env.assay.nature(1) == "integer"
                    and env.assay.nature(1.0) == "float"
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "The written weights are wrong: the integer prints plainly, the float keeps its mark.",
            run = function(env)
                return env.assay.weigh(3) == "3" and env.assay.weigh(3.0) == "3.0"
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "A debt halved was rounded toward the debtor. Halving floors: -7 // 2 is -4, whole and integer.",
            run = function(env)
                local h = env.assay.halve(-7, 2)
                return h == -4 and env.assay.nature(h) == "integer"
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "The remainder took the wrong sign. A remainder follows its divisor: -7 % 3 is 2.",
            run = function(env)
                return env.assay.rest(-7, 3) == 2
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "A written weight could not be read back. Floats are written to round-trip, exactly.",
            run = function(env)
                local third = 1 / 3
                return tonumber(env.assay.weigh(third)) == third and env.assay.nature(env.assay.share(1, 3)) == "float"
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "A float remainder was forced into integer dress. The nature follows the operands.",
            run = function(env)
                local r = env.assay.rest(7.5, 2)
                return r == 1.5 and env.assay.nature(r) == "float"
            end,
        },
    },
    hints = {
        "The tongue has two divisions because it has two questions: // owes whole pieces, / owes exact parts. The operators state the nature for you.",
        "math.type(v) names a number's nature and returns nil for anything else — for those, fall back to type(v).",
        "tostring already writes a float so it reads back to the identical value. Do not format a weight into a shorter lie.",
    },
}

-- Domain 2 — Tables, the one structure. Kept by the Registrar.
-- Appended to the same Levels table: the hub boards one domain at
-- a time, and the proof script's unit loop walks every level here.

Levels[#Levels + 1] = {
    id = "d2l1",
    domain = 2,
    number = 1,
    title = "The One House",
    mechanism = "Constructors and keys",
    verb = "Count",
    master = "The Registrar",
    brief = {
        "The guild keeps one structure for everything, Apprentice,",
        "and it is the table. A house is built in a single breath —",
        "the constructor — and what it holds is told by its keys:",
        "places in a row, or names on the doors.",
        "",
        "Build me the Registrar's three houses: the sequence, the",
        "record, and the mixture, where keyed entries stand among",
        "the places without taking one. Then tell me the shape of",
        "any house by counting what is actually in it.",
    },
    demo = {
        {
            title = "One house, two shapes",
            lines = {
                "A constructor writes both shapes in one breath:",
                "entries in a row take places; entries with a key",
                "take the name they are given — and no place.",
            },
            boxes = {
                { text = '"Ada"', sub = "place 1" },
                { text = 'name = "Bo"', sub = "a key" },
                { text = '"Cy"', sub = "place 2" },
            },
        },
        {
            title = "Counting what stands",
            lines = {
                "The shape of a house is counted by walking it and",
                "asking each key its kind — never by asking where",
                "the house ends. A missing place is skipped by the",
                "walk and counted by nobody; it was never there.",
            },
            boxes = {
                { text = '[1] = "x"', sub = "counted" },
                { text = '[3] = "z"', sub = "counted" },
                { text = "[2]", sub = "not there" },
            },
        },
    },
    contract = "house(kind) -> table | nil, err\n"
        .. '  kind is "sequence", "record", or "mixture"; any\n'
        .. "  other word is a discourtesy, answered nil, err.\n"
        .. '  "sequence": the roll of the first watch, in order —\n'
        .. "    Ada, Bo, Cy; places only, no keys.\n"
        .. '  "record": the Registrar\'s own entry, keys only —\n'
        .. '    name = "The Registrar", office = "The Roll Room",\n'
        .. "    lamps = 3.\n"
        .. '  "mixture": the interleaved house — Ada at place 1,\n'
        .. '    Cy at place 2, and the keyed entries name = "Bo",\n'
        .. "    watch = 2 standing among them.\n"
        .. "shape(t) -> string\n"
        .. '  "<a> array, <r> record": a counts the integer keys\n'
        .. "  of t, 1 and upward, that are present — counted by\n"
        .. "  walking, never by a border; r counts every other key.\n"
        .. "  A value of false or 0 is present, and is counted.",
    starter = [=[
-- The One House (Domain 2, Level 1)
-- Contract: house(kind) -> table | nil, err  (see panel)
--           shape(t) -> "<a> array, <r> record"
function house(kind)
    if kind == "sequence" then
        return { "Ada", "Bo", "Cy" }
    elseif kind == "record" then
        return { name = "The Registrar", office = "The Roll Room", lamps = 3 }
    elseif kind == "mixture" then
        return { "Ada", "Cy", name = "Bo", watch = 2 }
    end
    return nil, "the house knows no such kind: " .. tostring(kind)
end

function shape(t)
    -- the seam is here: this draft takes the array's measure
    -- from its border — and a border is weather, not a count
    local a = #t
    local r = 0
    for k in pairs(t) do
        if not (type(k) == "number" and k % 1 == 0 and k >= 1) then
            r = r + 1
        end
    end
    return a .. " array, " .. r .. " record"
end
]=],
    provides = { "house", "shape" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "The sequence house is wrong: Ada, Bo, Cy at places 1, 2, 3, and nothing keyed.",
            run = function(env)
                local t, err = env.house("sequence")
                if t == nil then
                    return false
                end
                return t[1] == "Ada" and t[2] == "Bo" and t[3] == "Cy" and env.shape(t) == "3 array, 0 record"
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "The record house is wrong: three keyed entries, and no places at all.",
            run = function(env)
                local t, err = env.house("record")
                if t == nil then
                    return false
                end
                return t.name == "The Registrar"
                    and t.office == "The Roll Room"
                    and t.lamps == 3
                    and env.shape(t) == "0 array, 3 record"
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "The mixture is the lesson: keyed entries take no place, so Cy stands at place 2, not 3.",
            run = function(env)
                local t, err = env.house("mixture")
                if t == nil then
                    return false
                end
                return t[1] == "Ada"
                    and t[2] == "Cy"
                    and t.name == "Bo"
                    and t.watch == 2
                    and env.shape(t) == "2 array, 2 record"
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "A holed house still has a shape: two places stand, one key is hung. Count what is there.",
            run = function(env)
                local t = { [1] = "x", [3] = "z", mark = true }
                return env.shape(t) == "2 array, 1 record"
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "A kind the house does not know is a discourtesy: answer nil with the reason named.",
            run = function(env)
                local t, err = env.house("attic")
                return t == nil and type(err) == "string"
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = '"Sequence" is not "sequence". The roll is case-true; a near word is no word.',
            run = function(env)
                local t, err = env.house("Sequence")
                return t == nil and type(err) == "string"
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "Zero is present. false is present. Absence is the only absence — count what stands.",
            run = function(env)
                local t = { [1] = 0, flag = false }
                return env.shape(t) == "1 array, 1 record"
            end,
        },
    },
    hints = {
        "A constructor reads its entries in order: the unkeyed ones take the next place, the keyed ones take their name and no place at all.",
        "shape walks the table with pairs and sorts each key it meets: an integer, 1 or greater, is a place; anything else is a key hung on the house.",
        'for k in pairs(t) do if type(k) == "number" and k % 1 == 0 and k >= 1 then a = a + 1 else r = r + 1 end end — never #t: the border is not a count.',
    },
}

Levels[#Levels + 1] = {
    id = "d2l2",
    domain = 2,
    number = 2,
    title = "The Missing Plank",
    mechanism = "The border",
    verb = "Count",
    master = "The Registrar",
    brief = {
        "The parish roll is written on the planks of the mill",
        "bridge, one name to a plank. A plank may be lifted for",
        "repair — the bridge keeps its length, the name is gone,",
        "and the crossing goes on around the gap.",
        "",
        "The old roll counted the parish by the bridge's far end,",
        "and buried two travellers in the arithmetic. Keep the",
        "roll yourself, Apprentice: every laying and lifting",
        "entered, and the count kept in the roll's own ledger —",
        "never taken from where the bridge happens to end.",
    },
    demo = {
        {
            title = "The bridge and its gap",
            lines = {
                "Three planks are laid, then the middle one is",
                "lifted. The bridge is still three places long.",
                "How many names does it carry? Two — and the far",
                "end will not tell you so.",
            },
            boxes = {
                { text = "1: Ada", sub = "standing" },
                { text = "2: —", sub = "lifted" },
                { text = "3: Cy", sub = "standing" },
            },
        },
        {
            title = "The count in the roll",
            lines = {
                "The roll carries its count in its own ledger",
                "line, written at every laying and every lifting.",
                "A length you depend on is state you own: the",
                "border is weather; the count is a kept thing.",
            },
            boxes = {
                { text = "kept = 2", sub = "the ledger line" },
                { text = "#bridge", sub = "weather" },
            },
        },
    },
    contract = "Roll — a ledgered list.\n"
        .. "  Roll.new() -> roll\n"
        .. "  roll:push(value) -> true | nil, err\n"
        .. "    Lays the next plank at the bridge's end — past\n"
        .. "    every place the bridge has ever had. A plank of\n"
        .. "    nothing is refused: nil, err.\n"
        .. "  roll:remove_at(place) -> value | nil, err\n"
        .. "    Lifts the plank at a place; the bridge keeps its\n"
        .. "    length and the count falls by one. A place that\n"
        .. "    stands empty, or lies beyond the bridge, is\n"
        .. "    answered nil, err.\n"
        .. "  roll:get(place) -> value | nil, err\n"
        .. "  roll:count() -> the roll's own count. The same\n"
        .. "    number is kept in the roll's ledger field,\n"
        .. "    roll.kept, written at every change — the field\n"
        .. "    is part of the contract.\n"
        .. "  roll:span() -> the bridge's length in places.\n"
        .. '  roll:walk() -> one line per place, "<place>: <name>",\n'
        .. '    a lifted plank shown as "<place>: —", lines joined\n'
        .. '    with "\\n"; an empty bridge answers "".',
    starter = [=[
-- The Missing Plank (Domain 2, Level 2)
-- Contract: Roll.new() -> roll, with push / remove_at / get /
--   count / span / walk, and the ledger field roll.kept.
--   (See the panel for the full contract.)
Roll = {}

function Roll.new()
    local items = {}
    local roll = { kept = 0 }

    function roll:push(value)
        if value == nil then
            return nil, "a plank of nothing is refused"
        end
        items[#items + 1] = value
        roll.kept = #items
        return true
    end

    function roll:remove_at(place)
        local value = items[place]
        if value == nil then
            return nil, "no plank stands at that place"
        end
        items[place] = nil
        roll.kept = #items
        return value
    end

    function roll:get(place)
        local value = items[place]
        if value == nil then
            return nil, "no plank stands at that place"
        end
        return value
    end

    function roll:count()
        -- the seam is here: the draft asks the bridge where it
        -- ends and calls the answer the count — a border is
        -- weather, and a holed bridge ends where it pleases
        return #items
    end

    function roll:span()
        return #items
    end

    function roll:walk()
        local lines = {}
        for i = 1, #items do
            lines[#lines + 1] = i .. ": " .. (items[i] ~= nil and tostring(items[i]) or "—")
        end
        return table.concat(lines, "\n")
    end

    return roll
end
]=],
    provides = { "Roll" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "Three planks laid: the count is three, the ledger field says three, the bridge spans three.",
            run = function(env)
                local roll = env.Roll.new()
                roll:push("Ada")
                roll:push("Bo")
                roll:push("Cy")
                return roll:count() == 3
                    and roll.kept == 3
                    and roll:span() == 3
                    and roll:walk() == "1: Ada\n2: Bo\n3: Cy"
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "A lifted plank leaves the bridge its length: span three, count two, a gap at place 2.",
            run = function(env)
                local roll = env.Roll.new()
                roll:push("Ada")
                roll:push("Bo")
                roll:push("Cy")
                local lifted = roll:remove_at(2)
                return lifted == "Bo"
                    and roll:count() == 2
                    and roll.kept == 2
                    and roll:span() == 3
                    and roll:get(2) == nil
                    and roll:walk() == "1: Ada\n2: —\n3: Cy"
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "A new plank is laid past the bridge's end, not in the gap: places are history, not vacancies.",
            run = function(env)
                local roll = env.Roll.new()
                roll:push("Ada")
                roll:push("Bo")
                roll:push("Cy")
                roll:remove_at(2)
                roll:push("Di")
                return roll:span() == 4
                    and roll:count() == 3
                    and roll.kept == 3
                    and roll:get(4) == "Di"
                    and roll:walk() == "1: Ada\n2: —\n3: Cy\n4: Di"
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "The roll diverged from its model somewhere in the script. Keep the count at every single change.",
            run = function(env)
                local roll = env.Roll.new()
                local m_items, m_span, m_kept = {}, 0, 0
                local pool = { "Ada", "Bo", "Cy", "Di", "Eli" }
                local s = 20261109
                local function rnd(n)
                    s = (s * 1103515245 + 12345) % 2147483648
                    return s % n + 1
                end
                local function m_walk()
                    local lines = {}
                    for i = 1, m_span do
                        lines[#lines + 1] = i .. ": " .. (m_items[i] ~= nil and tostring(m_items[i]) or "—")
                    end
                    return table.concat(lines, "\n")
                end
                for step = 1, 60 do
                    local op = rnd(3)
                    if op == 1 or m_span == 0 then
                        local v = pool[rnd(#pool)]
                        local ok = roll:push(v)
                        if ok ~= true then
                            return false
                        end
                        m_span = m_span + 1
                        m_items[m_span] = v
                        m_kept = m_kept + 1
                    elseif op == 2 then
                        local place = rnd(m_span + 1)
                        local got, err = roll:remove_at(place)
                        if m_items[place] ~= nil then
                            if got ~= m_items[place] then
                                return false
                            end
                            m_items[place] = nil
                            m_kept = m_kept - 1
                        else
                            if got ~= nil or type(err) ~= "string" then
                                return false
                            end
                        end
                    else
                        local place = rnd(m_span + 1)
                        local got, err = roll:get(place)
                        if m_items[place] ~= nil then
                            if got ~= m_items[place] then
                                return false
                            end
                        else
                            if got ~= nil or type(err) ~= "string" then
                                return false
                            end
                        end
                    end
                    if
                        roll:count() ~= m_kept
                        or roll.kept ~= m_kept
                        or roll:span() ~= m_span
                        or roll:walk() ~= m_walk()
                    then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "A plank already lifted cannot be lifted again: the place stands empty, and the count must not fall twice.",
            run = function(env)
                local roll = env.Roll.new()
                roll:push("Ada")
                roll:push("Bo")
                roll:push("Cy")
                roll:remove_at(2)
                local gone, err = roll:remove_at(2)
                return gone == nil and type(err) == "string" and roll:count() == 2 and roll.kept == 2
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "Places beyond the bridge, and place zero, are not places: answer nil with the reason named.",
            run = function(env)
                local roll = env.Roll.new()
                roll:push("Ada")
                local g0, e0 = roll:get(0)
                local g9, e9 = roll:get(99)
                local r9, e8 = roll:remove_at(99)
                return g0 == nil
                    and type(e0) == "string"
                    and g9 == nil
                    and type(e9) == "string"
                    and r9 == nil
                    and type(e8) == "string"
                    and roll:count() == 1
                    and roll.kept == 1
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "A plank of nothing is refused. nil is not a name, and the count must not move for it.",
            run = function(env)
                local roll = env.Roll.new()
                roll:push("Ada")
                local ok, err = roll:push(nil)
                return ok == nil and type(err) == "string" and roll:count() == 1 and roll.kept == 1 and roll:span() == 1
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "Here is the border lie, named: the bridge ends at 1 or 3 by the border's weather, and the count is two. Keep it yourself.",
            run = function(env)
                local roll = env.Roll.new()
                roll:push("Ada")
                roll:push("Bo")
                roll:push("Cy")
                roll:remove_at(2)
                return roll:count() == 2 and roll.kept == 2 and roll:walk() == "1: Ada\n2: —\n3: Cy"
            end,
        },
    },
    hints = {
        "Keep three numbers' worth of truth: the planks, the bridge's span, and the count — the count written up and written down at every change, never recomputed.",
        "roll.kept is the ledger field: push writes kept = kept + 1, remove_at writes kept = kept - 1, and count() reads the field. It cannot drift, because nothing else writes it.",
        "span is its own kept number too: push lays at span + 1. If span ever came from #items, a lifted plank would shorten the bridge — and the next push would fill the gap.",
    },
}

Levels[#Levels + 1] = {
    id = "d2l3",
    domain = 2,
    number = 3,
    title = "Three Walks",
    mechanism = "Iteration with intent",
    verb = "Count",
    master = "The Registrar",
    brief = {
        "The feast roll is written fresh each night, and no two",
        "nights agree — not because the feast changes, but",
        "because the scribe walks the table as it comes to hand,",
        "and a table makes no promise about the order it keeps.",
        "",
        "There are three walks, Apprentice, and each promises",
        "something different. Learn what each one swears to, and",
        "then walk the canonical walk: gather the keys, sort",
        "them by a stated rule, and walk in that order — so the",
        "same table, written twice, reads the same twice.",
    },
    demo = {
        {
            title = "Three promises",
            lines = {
                "pairs promises every entry once — and no order.",
                "ipairs promises the places in order — and stops",
                "at the first place that is not there. next is the",
                "step beneath both: from a key, the next key.",
            },
            boxes = {
                { text = "pairs", sub = "all, unordered" },
                { text = "ipairs", sub = "places, to the gap" },
                { text = "next", sub = "the step itself" },
            },
        },
        {
            title = "The canonical walk",
            lines = {
                "Gather the keys. Sort them by the stated rule:",
                "integer keys ascending first, then string keys",
                "alphabetical. Walk in that order, and the roll",
                "is the same roll however the table was built.",
            },
            boxes = {
                { text = "1", sub = "places first" },
                { text = "2", sub = "ascending" },
                { text = "name", sub = "then names" },
            },
        },
    },
    contract = "walks — the three walks and the canonical one.\n"
        .. "  walks.by_pairs(t) -> string\n"
        .. '    Every entry of t, one line "<key>=<value>"; the\n'
        .. "    walk promises each entry once and no order at all.\n"
        .. "  walks.by_ipairs(t) -> string\n"
        .. "    The values at places 1, 2, 3, ..., one per line,\n"
        .. "    in order, ending at the first missing place.\n"
        .. "  walks.by_next(t) -> string\n"
        .. '    Every entry of t, one line "<key>=<value>", walked\n'
        .. "    by next from key to key; no order promised.\n"
        .. "  walks.canonical(t) -> string\n"
        .. '    Every entry, one line "<key>=<value>": integer keys\n'
        .. "    first, ascending; then string keys, alphabetical.\n"
        .. "    The same table always walks to the same string.\n"
        .. "  Values are written with tostring. The keys on this\n"
        .. "  roll are integers and strings; no other kind is\n"
        .. "  entered, and none need be answered.",
    starter = [=[
-- Three Walks (Domain 2, Level 3)
-- Contract: walks.by_pairs / by_ipairs / by_next / canonical
--   (see the panel for what each walk promises)
walks = {}

local function render(list)
    return table.concat(list, "\n")
end

function walks.by_pairs(t)
    local out = {}
    for k, v in pairs(t) do
        out[#out + 1] = tostring(k) .. "=" .. tostring(v)
    end
    return render(out)
end

function walks.by_ipairs(t)
    local out = {}
    for _, v in ipairs(t) do
        out[#out + 1] = tostring(v)
    end
    return render(out)
end

function walks.by_next(t)
    local out = {}
    local k, v = next(t)
    while k ~= nil do
        out[#out + 1] = tostring(k) .. "=" .. tostring(v)
        k, v = next(t, k)
    end
    return render(out)
end

function walks.canonical(t)
    -- the seam is here: the draft walks the table as it comes
    -- to hand and calls the result canonical — it is a walk,
    -- but nothing about it is chosen, so nothing is canonical
    return walks.by_pairs(t)
end
]=],
    provides = { "walks" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "The canonical walk is ordered: places ascending — 1, 2, 10 — then the names alphabetical.",
            run = function(env)
                local t = { [1] = "Ada", [2] = "Bo", [10] = "Di", name = "Cy", seat = 4 }
                return env.walks.canonical(t) == "1=Ada\n2=Bo\n10=Di\nname=Cy\nseat=4"
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "ipairs stops at the first missing place: place 4's guest is not reached from place 1.",
            run = function(env)
                local t = { [1] = "Ada", [2] = "Bo", [4] = "Di" }
                return env.walks.by_ipairs(t) == "Ada\nBo"
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "by_pairs owes every entry exactly once. Count the lines and sort them: the set is the promise.",
            run = function(env)
                local t = { [1] = "Ada", [2] = "Bo", [10] = "Di", name = "Cy", seat = 4 }
                local got = {}
                for line in (env.walks.by_pairs(t) .. "\n"):gmatch("(.-)\n") do
                    got[#got + 1] = line
                end
                table.sort(got)
                return table.concat(got, "\n") == "10=Di\n1=Ada\n2=Bo\nname=Cy\nseat=4"
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "by_next walks the same whole table as pairs — every entry, once — and ipairs walks a clean row fully.",
            run = function(env)
                local t = { [1] = "Ada", [2] = "Bo", [10] = "Di", name = "Cy", seat = 4 }
                local got = {}
                for line in (env.walks.by_next(t) .. "\n"):gmatch("(.-)\n") do
                    got[#got + 1] = line
                end
                table.sort(got)
                local seq = { [1] = "a", [2] = "b", [3] = "c" }
                return table.concat(got, "\n") == "10=Di\n1=Ada\n2=Bo\nname=Cy\nseat=4"
                    and env.walks.by_ipairs(seq) == "a\nb\nc"
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "The same feast, seated in a different order as it was built, read differently. Determinism is a walk you choose.",
            run = function(env)
                local t1 = { [1] = "Ada", [2] = "Bo", [10] = "Di", name = "Cy", seat = 4 }
                local t2 = {}
                t2.seat = 4
                t2.name = "Cy"
                t2[10] = "Di"
                t2[2] = "Bo"
                t2[1] = "Ada"
                local want = "1=Ada\n2=Bo\n10=Di\nname=Cy\nseat=4"
                return env.walks.canonical(t1) == want and env.walks.canonical(t2) == want
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "A walk of places that begins with a gap ends at once: nothing stands at place 1.",
            run = function(env)
                local t = { [2] = "Bo" }
                return env.walks.by_ipairs(t) == ""
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "A negative place is still a place: integer keys ascend through it, ahead of every name.",
            run = function(env)
                local t = { [-1] = "west", [1] = "Ada", name = "Cy" }
                return env.walks.canonical(t) == "-1=west\n1=Ada\nname=Cy"
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "An empty table walks to an empty roll — every walk, no lines, no complaint.",
            run = function(env)
                return env.walks.canonical({}) == ""
                    and env.walks.by_pairs({}) == ""
                    and env.walks.by_next({}) == ""
                    and env.walks.by_ipairs({}) == ""
            end,
        },
    },
    hints = {
        "canonical is a walk you choose: collect the keys into a list of your own first — a list has an order because you give it one.",
        "Sort the collected keys in two companies: the integers among themselves ascending, the strings among themselves alphabetical; then walk your list, not the table.",
        'table.sort(ints); table.sort(strs) — then read t[k] in list order. Never sort keys by their spellings: "10" walks before "2" as a word, and after it as a place.',
    },
}

-- Domain 3 — Functions & closures. Kept by the Keeper of Lamps.
-- Appended to the same Levels table: the hub boards one domain at
-- a time, and the proof script's unit loop walks every level here.

Levels[#Levels + 1] = {
    id = "d3l1",
    domain = 3,
    number = 1,
    title = "The Lamp Stall",
    mechanism = "Functions are values",
    verb = "Tend",
    master = "The Keeper of Lamps",
    brief = {
        "The Keeper of Lamps keeps a stall at the hall door, and the",
        "stall's stock is not oil or wicks. It is services: small",
        "works, each one a function, kept under a name and handed",
        "to whoever names it. A service the stall does not keep is",
        "refused at the door — by name, with the reason spoken.",
        "",
        "Stock the stall, Apprentice. And because the stall also",
        "carries messages down the road, learn its second craft:",
        "a message relayed is a message kept whole — every value",
        "it was given, silences included.",
    },
    demo = {
        {
            title = "Services are things",
            lines = {
                "A function is a value like any other: it can be kept in",
                "a table under a name, and handed over when the name is",
                "spoken. The stall is a table; the services are its",
                "holdings; the name is the key.",
            },
            boxes = {
                { text = '"double"', sub = "a function, kept" },
                { text = '"kind"', sub = "a function, kept" },
                { text = '"greet"', sub = "a function, kept" },
            },
        },
        {
            title = "The whole message",
            lines = {
                "A traveller hands the stall three things: a word, a",
                "silence, and a word. A careless relay lays three places",
                "and fills them as it pleases — the silence is where",
                "careless relays go wrong. Count what you were given,",
                "and give back exactly that.",
            },
            boxes = {
                { text = '"Ada"', sub = "given" },
                { text = "—", sub = "a silence, given" },
                { text = '"Bo"', sub = "given" },
            },
        },
    },
    contract = "make_stall() -> stall\n"
        .. "  A stall keeps services: functions stored under names.\n"
        .. "  stall:register(name, fn) -> true, or nil, err when the\n"
        .. "    name is already kept or fn is not a function.\n"
        .. "  stall:call(name, ...) -> the service's own results, or\n"
        .. "    nil, err when the stall keeps no service of that name.\n"
        .. '  A new stall keeps three services: "double" (a number,\n'
        .. '  doubled), "kind" (any value, its kind named), "greet"\n'
        .. '  (a name, answered "The lamp is lit, <name>.").\n'
        .. "relay(...) -> function\n"
        .. "  Returns a function that, called with no arguments,\n"
        .. "  returns exactly the values relay was given — all of\n"
        .. "  them, in order, silences included.",
    starter = [=[
-- The Lamp Stall (Domain 3, Level 1)
-- Contract: make_stall() -> stall; relay(...) -> function
function make_stall()
    local stall = {}
    function stall:register(name, fn)
        -- the seam is here: the stall chalks the name on a
        -- card and keeps nothing; call never reads the card
        return true
    end
    function stall:call(name, ...)
        if name == "double" then
            local n = ...
            return n * 2
        elseif name == "kind" then
            local v = ...
            return type(v)
        elseif name == "greet" then
            local who = ...
            return "The lamp is lit, " .. who .. "."
        end
        return nil, "the stall keeps no service named " .. name
    end
    return stall
end

function relay(...)
    -- the seam is here: three places are laid whatever the
    -- message held — more is dropped, less is padded with air
    local a, b, c = ...
    return function() return a, b, c end
end
]=],
    provides = { "make_stall", "relay" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = 'The service "double" is wrong: 21 doubled is 42, and the stall keeps it.',
            run = function(env)
                local stall = env.make_stall()
                return stall:call("double", 21) == 42
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = 'The service "kind" is wrong: "lamp" is a string, nil is nil, true is boolean.',
            run = function(env)
                local stall = env.make_stall()
                return stall:call("kind", "lamp") == "string"
                    and stall:call("kind", nil) == "nil"
                    and stall:call("kind", true) == "boolean"
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = 'The service "greet" is wrong: Ada is greeted with the lamp lit.',
            run = function(env)
                local stall = env.make_stall()
                return stall:call("greet", "Ada") == "The lamp is lit, Ada."
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "A service the stall does not keep is refused: morse is not there.",
            run = function(env)
                local stall = env.make_stall()
                local v, err = stall:call("morse", 1)
                return v == nil and type(err) == "string"
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "A new service can be registered at runtime: triple is kept and called.",
            run = function(env)
                local stall = env.make_stall()
                stall:register("triple", function(n)
                    return n * 3
                end)
                return stall:call("triple", 7) == 21
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "A service cannot be overwritten: double remains doubled.",
            run = function(env)
                local stall = env.make_stall()
                stall:register("double", function(n)
                    return 0
                end)
                return stall:call("double", 3) == 6
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "Two stalls keep their own services: s2's triple is not s1's.",
            run = function(env)
                local s1 = env.make_stall()
                local s2 = env.make_stall()
                s2:register("triple", function(n)
                    return n * 3
                end)
                local v, err = s1:call("triple", 1)
                return v == nil and type(err) == "string"
            end,
        },
        {
            id = "v5",
            kind = "validation",
            say = "The relay keeps the whole message: three values are returned in order.",
            run = function(env)
                local f = env.relay(1, 2, 3)
                local a, b, c = f()
                return a == 1 and b == 2 and c == 3
            end,
        },
        {
            id = "v6",
            kind = "validation",
            say = "The relay keeps an empty message: nothing is returned.",
            run = function(env)
                local f = env.relay()
                return select("#", f()) == 0
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "The relay keeps silences: nil is counted and returned.",
            run = function(env)
                local f = env.relay(nil, "x", nil)
                local n = select("#", f())
                local _, second = f()
                return n == 3 and second == "x"
            end,
        },
        {
            id = "a5",
            kind = "adversarial",
            say = "The relay keeps functions: g is returned as g.",
            run = function(env)
                local g = function()
                    return 1
                end
                local f = env.relay(g)
                return f() == g
            end,
        },
    },
    hints = {
        "Keep the services in a table inside make_stall, one table per stall: services[name] = fn. Call looks the name up; a missing name is the refusal.",
        "register refuses a name already kept: if services[name] ~= nil then return nil, err end. What is kept is the function itself, called with the caller's own arguments.",
        "For relay, count what you were given: local pack = table.pack(...); the returned function answers table.unpack(pack, 1, pack.n). The count rides along, so silences survive.",
    },
}

Levels[#Levels + 1] = {
    id = "d3l2",
    domain = 3,
    number = 2,
    title = "The Lamp Factory",
    mechanism = "Closures and upvalues",
    verb = "Mint",
    master = "The Keeper of Lamps",
    brief = {
        "Past the stall stands the factory, where lamps are minted",
        "to order. A lamp is a small closure: it is born holding",
        "its own oil — a count that no other lamp can drink from,",
        "carried in the locals of its birthplace.",
        "",
        "Mint counters for the road, Apprentice, and learn the",
        "factory's one disease by sight: a row of lamps all wired",
        "to a single flame, every one of them showing the same",
        "count. Then climb the long stair the way the tongue",
        "allows — a hundred thousand steps, bounded, in tail form.",
    },
    demo = {
        {
            title = "Born holding",
            lines = {
                "A counter minted at the factory answers with a count",
                "that lives in the locals of its making. Strike the",
                "first lamp twice and the second once: the first says",
                "two, the second says one. Each keeps what it was",
                "born holding.",
            },
            boxes = {
                { text = "lamp A: 2", sub = "its own oil" },
                { text = "lamp B: 1", sub = "its own oil" },
            },
        },
        {
            title = "The row wired to one flame",
            lines = {
                "Here is a row minted carelessly: one tally, declared",
                "before the row was built, and every counter in the",
                "row closes over that same tally. Strike any lamp and",
                "every lamp's count climbs. The disease has a name:",
                "a shared upvalue.",
            },
            boxes = {
                { text = "lamp 1: 3", sub = "one flame" },
                { text = "lamp 2: 3", sub = "one flame" },
                { text = "lamp 3: 3", sub = "one flame" },
            },
        },
        {
            title = "The long stair",
            lines = {
                "A walk of a hundred thousand steps is a loop wearing",
                "a function's name — when the call stands in tail",
                "position, each step costs no stack. The stair keeps",
                "a named bound, STEP_MAX, proclaimed at the door; past",
                "the bound, the walker refuses, and says so.",
            },
            boxes = {
                { text = "STEP_MAX", sub = "100000, proclaimed" },
                { text = "walk(100001)", sub = "nil, err — refused" },
            },
        },
    },
    contract = "make_counter(start, step) -> function\n"
        .. "  Each call of the returned function adds step to its\n"
        .. "  own count and returns the new count. The first call\n"
        .. "  answers start + step. Counters minted apart count\n"
        .. "  apart.\n"
        .. "make_row(n) -> array of functions\n"
        .. "  n counters in a row; the i-th counter answers its\n"
        .. "  own call count, from 1. Called in any order, each\n"
        .. "  keeps its own tally.\n"
        .. "row_diagnosis() -> string\n"
        .. "  The diagnosis of the shared row, in writing: it\n"
        .. "  names the shared upvalue as the disease.\n"
        .. "STEP_MAX = 100000\n"
        .. "walk(steps) -> steps, or nil, err\n"
        .. "  Walks exactly steps steps in tail form and answers\n"
        .. "  steps. Refuses, with nil, err, a count past STEP_MAX\n"
        .. "  or below 0 — the refusal is spoken before any\n"
        .. "  walking is done.",
    starter = [=[
-- The Lamp Factory (Domain 3, Level 2)
-- Contract: make_counter / make_row / row_diagnosis /
--           STEP_MAX / walk
function make_counter(start, step)
    local count = start
    return function()
        count = count + step
        return count
    end
end

function make_row(n)
    local row = {}
    local tally = 0
    -- the seam is here: one tally, born before the row —
    -- every counter in the row closes over the same flame
    for i = 1, n do
        row[i] = function()
            tally = tally + 1
            return tally
        end
    end
    return row
end

function row_diagnosis()
    -- the seam is here: the diagnosis has not been made
    return "The row is wired as it should be."
end

STEP_MAX = 100000

function walk(steps)
    -- the seam is here: the climb is not in tail form and
    -- no bound is kept — the stack pays for every step,
    -- and any count is climbed, however far it reaches
    if steps == 0 then return 0 end
    return 1 + walk(steps - 1)
end

]=],
    provides = { "make_counter", "make_row", "row_diagnosis", "STEP_MAX", "walk" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "The counter is wrong: the first call answers 1, the second 2, the third 3.",
            run = function(env)
                local c = env.make_counter(0, 1)
                return c() == 1 and c() == 2 and c() == 3
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "Two counters count apart: a starts at 10, b at 0, and the calls are interleaved.",
            run = function(env)
                local a = env.make_counter(10, 5)
                local b = env.make_counter(0, 2)
                a()
                a()
                local bb = b()
                return a() == 25 and bb == 2
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "A counter in the row answers its own tally: the second counter, struck three times, says 1, 2, 3.",
            run = function(env)
                local row = env.make_row(3)
                return row[2]() == 1 and row[2]() == 2 and row[2]() == 3
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "The row is wired to one flame: the first lamp is struck twice, then the second and third once each, and all three answer 1.",
            run = function(env)
                local row = env.make_row(3)
                row[1]()
                row[1]()
                local other = row[2]()
                local third = row[3]()
                return other == 1 and third == 1
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "The diagnosis names the shared upvalue: the tally was born outside the loop.",
            run = function(env)
                local d = env.row_diagnosis():lower()
                return d:find("shared", 1, true) ~= nil and d:find("upvalue", 1, true) ~= nil
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "The stair walks the steps: 0 steps is 0, 5000 steps is 5000.",
            run = function(env)
                return env.walk(0) == 0 and env.walk(5000) == 5000
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "STEP_MAX is proclaimed at the door: 100000 steps.",
            run = function(env)
                return env.STEP_MAX == 100000
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "The stair refuses a count past STEP_MAX: 100001 steps is refused before walking.",
            run = function(env)
                local v, err = env.walk(env.STEP_MAX + 1)
                return v == nil and type(err) == "string"
            end,
        },
        {
            id = "a5",
            kind = "adversarial",
            say = "The stair refuses a negative count: -5 steps is refused before walking.",
            run = function(env)
                local v, err = env.walk(-5)
                return v == nil and type(err) == "string"
            end,
        },
    },
    hints = {
        "Each counter is born in make_counter's own call: the count is a local of that call, and the returned function is its only keeper.",
        "Mint the tally inside the loop, one per lamp: for i = 1, n do local tally = 0; row[i] = function() ... end end. A local born in the loop body is born again each round.",
        "walk descends by a helper whose recursive call is the last thing it does — return descend(n - 1, acc + 1) — and refuses before descending when steps > STEP_MAX.",
    },
}

Levels[#Levels + 1] = {
    id = "d3l3",
    domain = 3,
    number = 3,
    title = "The Sealed House",
    mechanism = "Scope discipline",
    verb = "Seal",
    master = "The Keeper of Lamps",
    brief = {
        "At the lane's end stands a house whose lamps are struck",
        "from a book kept inside it — three lamps: door, hearth,",
        "and stair. The house's first keeper wrote the book in",
        "haste, and names slipped out of it: a leftover table",
        "proclaimed to the whole parish, a count that any later",
        "hand can move, a note struck in a stranger's margin.",
        "",
        "Seal the house, Apprentice. Every name a program speaks",
        "lives somewhere stated: proclaimed on purpose, or kept",
        "local. What leaks cannot be reviewed, and what cannot",
        "be reviewed cannot be trusted.",
    },
    demo = {
        {
            title = "The name spoken aloud",
            lines = {
                "A name written without its local is not kept — it is",
                "proclaimed. It stands in the environment where every",
                "later program can read it, move it, and lean on it",
                "without ever saying so. Three such names slipped out",
                "of this house's first draft.",
            },
            boxes = {
                { text = "lit = {}", sub = "proclaimed, unmeant" },
                { text = "counts", sub = "proclaimed at the building" },
                { text = "last_struck", sub = "proclaimed at the striking" },
            },
        },
        {
            title = "The sealed house",
            lines = {
                "Sealed, the house keeps its counts in the locals of",
                "its making. The house itself shows only its methods;",
                "its state rides in upvalues, where no other hand can",
                "reach it and no audit finds a name out of place.",
            },
            boxes = {
                { text = "house:strike", sub = "a method" },
                { text = "house:count", sub = "a method" },
                { text = "the counts", sub = "upvalues, unshown" },
            },
        },
    },
    contract = "SealedHouse.new() -> house\n"
        .. '  A house keeps three lamps: "door", "hearth",\n'
        .. '  "stair".\n'
        .. "  house:strike(lamp) -> that lamp's new count, or\n"
        .. "    nil, err for a lamp the house does not keep.\n"
        .. "  house:count(lamp) -> that lamp's count, or nil, err.\n"
        .. "  A house proclaims nothing: no name escapes its\n"
        .. "  making — not at its building, not at its striking.",
    starter = [=[
-- The Sealed House (Domain 3, Level 3)
-- Contract: SealedHouse.new() -> house
lit = {}

SealedHouse = {}

function SealedHouse.new()
    local house = {}
    counts = { door = 0, hearth = 0, stair = 0 }
    function house:strike(lamp)
        if counts[lamp] == nil then
            return nil, "the house keeps no lamp named " .. tostring(lamp)
        end
        counts[lamp] = counts[lamp] + 1
        last_struck = lamp
        return counts[lamp]
    end
    function house:count(lamp)
        if counts[lamp] == nil then
            return nil, "the house keeps no lamp named " .. tostring(lamp)
        end
        return counts[lamp]
    end
    return house
end

provides = { "SealedHouse" }
]=],
    provides = { "SealedHouse" },
    tests = {
        {
            id = "a2",
            kind = "adversarial",
            say = "The diagnosis names the shared upvalue: the tally was born outside the loop.",
            run = function(env)
                local snap = {}
                for k in pairs(env) do
                    snap[k] = true
                end
                local h = env.SealedHouse.new()
                h:strike("door")
                h:count("door")
                h:strike("hearth")
                h:count("hearth")
                h:strike("stair")
                h:count("stair")
                for k in pairs(env) do
                    if not snap[k] then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "v1",
            kind = "validation",
            say = "The counter is wrong: the first call answers 1, the second 2, the third 3.",
            run = function(env)
                local h = env.SealedHouse.new()
                return h:strike("door") == 1
                    and h:strike("door") == 2
                    and h:count("door") == 2
                    and h:count("hearth") == 0
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "Two counters count apart: a starts at 10, b at 0, and the calls are interleaved.",
            run = function(env)
                local h = env.SealedHouse.new()
                local v, err = h:strike("roof")
                local v2, err2 = h:count("roof")
                return v == nil and type(err) == "string" and v2 == nil and type(err2) == "string"
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "The row is wired to one flame: the first lamp is struck twice, then the second and third once each, and all three answer 1.",
            run = function(env)
                local h = env.SealedHouse.new()
                h:strike("stair")
                for _, value in pairs(h) do
                    if type(value) ~= "function" then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "STEP_MAX is proclaimed at the door: 100000 steps.",
            run = function(env)
                local h1 = env.SealedHouse.new()
                local h2 = env.SealedHouse.new()
                h1:strike("door")
                h1:strike("door")
                return h2:count("door") == 0 and h1:count("door") == 2
            end,
        },
    },
    hints = {
        "A name assigned without local is proclaimed to the whole environment. The gate's audit reads the environment after your program loads — and this suite reads it again after the house is used.",
        "Keep the counts in a local table born inside new(): each house closes over its own counts, and nothing outside new() can reach them.",
        "A house shows only its methods. If a value rides in the house table it is a field any hand can read or move; state belongs in upvalues.",
    },
}

-- Domain 4 — Metatables & metamethods. Kept by the Keeper
-- of Mirrors. Appended to the same Levels table, on the
-- Domain 3 pattern.

-- Domain 4 entry d4l1: First Reflection
-- Master: The Keeper of Mirrors
-- Mechanism: Metatables & metamethods
-- Verb: Reflect

Levels[#Levels + 1] = {
    id = "d4l1",
    domain = 4,
    number = 1,
    title = "First Reflection",
    mechanism = "Metatables & metamethods",
    verb = "Reflect",
    master = "The Keeper of Mirrors",
    brief = {
        "The hall has a new master: the Keeper of Mirrors, whose",
        "mirrors answer for the things set before them. A point",
        "on the surveyor's chart gains its arithmetic and its",
        "honest name through one shared mirror — and learns what",
        "it means to be read past the mirror, raw.",
        "",
        "Below the hall, three houses stand in a line: base,",
        "child, and grandchild. What the child does not hold, it",
        "borrows from its parent — by looking up the chain.",
    },
    demo = {
        {
            title = "The mirror answers",
            lines = {
                "Every value may carry a mirror — a metatable — and an",
                "operation that would fail consults it first. The point's",
                "mirror gives it arithmetic, equality, and its name.",
            },
            boxes = {
                { text = "point(3, -2)", sub = "its honest name" },
                { text = "__add", sub = "the mirror speaks" },
                { text = "rawget", sub = "past the mirror" },
            },
        },
        {
            title = "One mirror, every point",
            lines = {
                "A point is a plain table holding x and y, nothing more.",
                "One shared mirror answers for every point — and a field",
                "the table does not hold is the mirror's to supply.",
            },
            boxes = {
                { text = "kind", sub = '"point", by the mirror' },
                { text = "the table itself", sub = "holds only x and y" },
            },
        },
        {
            title = "The family of houses",
            lines = {
                "The child's mirror points at the base house; the",
                "grandchild's at the child. A lookup walks the chain.",
                "A field written on the child hides the parent's —",
                "until it is removed, and the parent's shows again.",
            },
            boxes = {
                { text = "Ashford", sub = "the base house" },
                { text = "thatch", sub = "the child's own roof" },
                { text = "roses", sub = "the grandchild's garden" },
            },
        },
    },
    contract = [[
make_point(x, y) -> point
  A plain table holding x and y, under one shared
  metatable. The mirror provides: __add and __sub
  (point with point only — anything else raises an
  error naming the refusal: a point combines only
  with a point), __unm, __eq (equal when both
  coordinates are equal), __tostring ("point(x, y)"),
  and __index supplying kind = "point" and the
  method length2 (x*x + y*y). Adding never moves
  its operands.

raw_kind(point) -> the point's own kind, read raw
  Reads the kind field with rawget, deliberately
  bypassing the mirror: for a true point it answers
  nil, because the mirror, not the table, holds it.

make_family() -> base, child, grandchild
  Three tables chained by __index: the child's
  mirror points at the base, the grandchild's at
  the child. The base holds house_name = "Ashford",
  roof = "slate", floors = 1, and the method
  introduce(self) -> "<house_name> house, <roof> roof".
  The child holds only roof = "thatch" (its
  one override). The grandchild holds only
  garden = "roses".
  ]],
    starter = [[
function make_point(x, y)
  local p = {x = x, y = y}
  -- the seam is here: no metatable
  return p
end

function raw_kind(p)
  -- the seam is here: reads p.kind in the ordinary way
  return p.kind
end

function make_family()
  local base = {house_name = "Ashford", roof = "slate", floors = 1}
  function base:introduce()
    return string.format("%s house, %s roof", self.house_name, self.roof)
  end
  
  -- the seam is here: the child is a copy of the base,
  -- not a link in a chain — nothing is borrowed, and
  -- removing a field reveals nothing beneath it
  local child = {}
  for k, v in pairs(base) do
    child[k] = v
  end
  child.roof = "thatch"

  local grandchild = {}
  for k, v in pairs(child) do
    grandchild[k] = v
  end
  grandchild.garden = "roses"
  
  return base, child, grandchild
end
  ]],
    provides = { "make_point", "raw_kind", "make_family" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "A point holds its coordinates and nothing more.",
            run = function(env)
                local p = env.make_point(3, -2)
                return p.x == 3 and p.y == -2 and rawget(p, "x") == 3
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "Points add and subtract coordinate-wise.",
            run = function(env)
                local a = env.make_point(1, 2)
                local b = env.make_point(3, 4)
                local s = a + b
                return s.x == 4 and s.y == 6 and a.x == 1 and a.y == 2
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "Subtraction and negation work as expected.",
            run = function(env)
                local d = env.make_point(5, 5) - env.make_point(2, 3)
                local n = -env.make_point(2, -3)
                return d.x == 3 and d.y == 2 and n.x == -2 and n.y == 3
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "A point prints its coordinates and knows its length.",
            run = function(env)
                local p = env.make_point(3, -2)
                return tostring(p) == "point(3, -2)" and p:length2() == 13
            end,
        },
        {
            id = "v5",
            kind = "validation",
            say = "Points are equal when both coordinates match.",
            run = function(env)
                return env.make_point(1, 2) == env.make_point(1, 2) and env.make_point(1, 2) ~= env.make_point(1, 3)
            end,
        },
        {
            id = "v6",
            kind = "validation",
            say = "The family of houses shares fields up the chain.",
            run = function(env)
                local base, child, grandchild = env.make_family()
                return base.house_name == "Ashford"
                    and child.roof == "thatch"
                    and base.roof == "slate"
                    and grandchild.garden == "roses"
                    and grandchild:introduce() == "Ashford house, thatch roof"
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "A point's kind is held by the mirror, not the table.",
            run = function(env)
                local p = env.make_point(1, 1)
                return p.kind == "point" and rawget(p, "kind") == nil
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "Raw_kind reads past the mirror.",
            run = function(env)
                local p = env.make_point(1, 1)
                return env.raw_kind(p) == nil
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "Every point shares one metatable.",
            run = function(env)
                return getmetatable(env.make_point(1, 1)) == getmetatable(env.make_point(2, 2))
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "A point refuses to combine with a stranger.",
            run = function(env)
                local p = env.make_point(1, 2)
                local ok1, err1 = pcall(function()
                    return p + 5
                end)
                local ok2 = pcall(function()
                    return p + {}
                end)
                return ok1 == false and tostring(err1):find("point", 1, true) ~= nil and ok2 == false
            end,
        },
        {
            id = "a5",
            kind = "adversarial",
            say = "The family chain lets fields rise and fall.",
            run = function(env)
                local base, child, grandchild = env.make_family()
                return child.house_name == "Ashford"
                    and rawget(child, "house_name") == nil
                    and grandchild.house_name == "Ashford"
                    and grandchild.roof == "thatch"
            end,
        },
        {
            id = "a6",
            kind = "adversarial",
            say = "A write on the child hides the parent's field until it is removed.",
            run = function(env)
                local base, child = env.make_family()
                child.floors = 3
                local shadowed = child.floors == 3 and base.floors == 1
                child.floors = nil
                return shadowed and child.floors == 1
            end,
        },
    },
    hints = {
        "one local metatable, set on every point in make_point; __index is a table holding kind and length2.",
        "a metamethod that receives a stranger must refuse: check getmetatable(other) against the shared mirror before combining.",
        "the family is chained, not copied: setmetatable(child, { __index = base }); a write lands on the child itself, and setting it to nil lets the parent's field show through again.",
    },
}

-- Domain 4 entry: d4l2 - The Doorkeeper
-- Mechanism: Proxies and read-only tables
-- Master: The Keeper of Mirrors

Levels[#Levels + 1] = {
    id = "d4l2",
    domain = 4,
    number = 2,
    title = "The Doorkeeper",
    mechanism = "Proxies and read-only tables",
    verb = "Guard",
    master = "The Keeper of Mirrors",
    brief = {
        "The Keeper's doorkeeper admits only declared guests:",
        "a record with three declared fields, each with its type,",
        "kept in a hidden store no caller can reach;",
        "and the road's own constants are published in a",
        "sealed ledger whose mirror is itself locked.",
        "",
        "Keep the door, Apprentice. What the doorkeeper",
        "refuses, he refuses by name — and what the ledger",
        "holds, it holds for every later hand on the road.",
    },
    demo = {
        {
            lines = {
                "The proxy at the door: the record the world",
                "touches is empty; the store lives in an",
                "upvalue of its making; every read and write",
                "passes the doorkeeper.",
            },
            title = "The proxy at the door",
            boxes = {
                { text = "the proxy", sub = "empty, on show" },
                { text = "the store", sub = "an upvalue, unshown" },
            },
        },
        {
            lines = {
                "Refusals with names: an undeclared field,",
                "or a declared field given the wrong kind of",
                "value, is refused by an error object that",
                "names the field and the rule.",
            },
            title = "Refusals with names",
            boxes = {
                { text = "err.field", sub = "who was refused" },
                { text = "err.rule", sub = "the rule spoken" },
            },
        },
        {
            lines = {
                "The sealed ledger: the road's constants sit",
                "under a mirror that refuses every write,",
                "and the mirror itself is locked: getmetatable",
                "answers a seal, not the table.",
            },
            title = "The sealed ledger",
            boxes = {
                { text = "CHAIN_MAX", sub = "8, unmoved" },
                { text = "__metatable", sub = "the seal itself" },
            },
        },
    },
    contract = [[
make_record() -> record (a proxy)
  Declared fields: name (a string), seat (an
  integer), lamp (a boolean). Reading a declared
  field answers the stored value, or nil while
  unset; reading anything else answers nil.
  Writing a declared field with a value of its
  kind keeps it. Writing an undeclared field, or
  a declared field with the wrong kind, raises an
  error object (error with level 2): a table with
  field = the field's name and rule = the rule
  broken ("undeclared field", or "<field> must
  be a string" / "an integer" / "a boolean"). A
  refused write changes nothing. The store is an
  upvalue: the proxy itself stays empty.
Constants -> the road's ledger, read-only
  CHAIN_MAX = 8, HANDLER_MAX = 8, STEP_MAX =
  200000, DOMAIN_COUNT = 14, ROAD_NAME = "The Old
  Tongue", TYPE_CENSUS = "nil, boolean, number,
  string, function, table, userdata, thread".
  Every write is refused; the mirror is locked:
  getmetatable(Constants) answers "the ledger is
  sealed", and setmetatable on it fails.
]],
    starter = [[
-- The Doorkeeper (Domain 4, Level 2)
-- Contract: make_record() -> record; Constants
-- the seam is here: there is no doorkeeper at all —
-- the record is a plain prefilled table, any field
-- may be written with any kind of value, the store
-- lies open to rawget, and the ledger is a plain
-- mutable table any hand may rewrite
function make_record()
    return { name = "", seat = 0, lamp = false }
end

Constants = {
    CHAIN_MAX = 8,
    HANDLER_MAX = 8,
    STEP_MAX = 200000,
    DOMAIN_COUNT = 14,
    ROAD_NAME = "The Old Tongue",
    TYPE_CENSUS = "nil, boolean, number, string, function, table, userdata, thread"
}
]],
    provides = { "make_record", "Constants" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "The three declared fields keep what they are given: a name, a seat, a dark lamp.",
            run = function(env)
                local r = env.make_record()
                r.name = "Ada"
                r.seat = 4
                r.lamp = false
                return r.name == "Ada" and r.seat == 4 and r.lamp == false
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "An unset declared field reads as nil, and so does a name the door does not know.",
            run = function(env)
                local r = env.make_record()
                return r.name == nil and r.seat == nil and r.secret == nil
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "A declared field may be written twice: the second writing stands.",
            run = function(env)
                local r = env.make_record()
                r.seat = 4
                r.seat = 7
                return r.seat == 7
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "The ledger's bounds read as published: CHAIN_MAX 8, HANDLER_MAX 8, STEP_MAX 200000, DOMAIN_COUNT 14.",
            run = function(env)
                return env.Constants.CHAIN_MAX == 8
                    and env.Constants.HANDLER_MAX == 8
                    and env.Constants.STEP_MAX == 200000
                    and env.Constants.DOMAIN_COUNT == 14
            end,
        },
        {
            id = "v5",
            kind = "validation",
            say = "The ledger's names read as published: the road's name and the census of types.",
            run = function(env)
                return env.Constants.ROAD_NAME == "The Old Tongue"
                    and env.Constants.TYPE_CENSUS
                        == "nil, boolean, number, string, function, table, userdata, thread"
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "An undeclared field is refused by an error object naming the field and the rule.",
            run = function(env)
                local r = env.make_record()
                local ok, err = pcall(function()
                    r.secret = 1
                end)
                return ok == false and type(err) == "table" and err.field == "secret" and err.rule == "undeclared field"
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "A declared field given the wrong kind of value is refused, naming the field and the kind it keeps.",
            run = function(env)
                local r = env.make_record()
                local ok1, e1 = pcall(function()
                    r.seat = "four"
                end)
                local ok2, e2 = pcall(function()
                    r.name = 5
                end)
                local ok3, e3 = pcall(function()
                    r.lamp = 1
                end)
                return ok1 == false
                    and e1.field == "seat"
                    and e1.rule:find("integer", 1, true) ~= nil
                    and ok2 == false
                    and e2.field == "name"
                    and e2.rule:find("string", 1, true) ~= nil
                    and ok3 == false
                    and e3.field == "lamp"
                    and e3.rule:find("boolean", 1, true) ~= nil
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "The store is unreachable: the proxy is empty to rawget and to next, though the seat is kept.",
            run = function(env)
                local r = env.make_record()
                r.seat = 4
                return rawget(r, "seat") == nil and next(r) == nil
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "A refused write changes nothing: the kept seat stands, and the refused name stays absent.",
            run = function(env)
                local r = env.make_record()
                r.seat = 4
                pcall(function()
                    r.seat = "x"
                end)
                return r.seat == 4 and r.secret == nil
            end,
        },
        {
            id = "a5",
            kind = "adversarial",
            say = "Two records keep apart: one's name is not the other's.",
            run = function(env)
                local a = env.make_record()
                local b = env.make_record()
                a.name = "Ada"
                return b.name == nil and a.name == "Ada"
            end,
        },
        {
            id = "a6",
            kind = "adversarial",
            say = "The ledger refuses every write and every new mirror, and its seal answers for its metatable.",
            run = function(env)
                local ok1 = pcall(function()
                    env.Constants.CHAIN_MAX = 9
                end)
                local ok2 = pcall(function()
                    env.Constants.NEW = 1
                end)
                local ok3 = pcall(setmetatable, env.Constants, {})
                return ok1 == false
                    and ok2 == false
                    and ok3 == false
                    and env.Constants.CHAIN_MAX == 8
                    and getmetatable(env.Constants) == "the ledger is sealed"
            end,
        },
    },
    hints = {
        "The proxy is an empty table; its __index and __newindex are functions closing over a local store and a local declared-fields table.",
        "Refuse by raising: error({ field = name, rule = ... }, 2) — level 2 blames the caller's line, and the object carries the field and the rule.",
        'A read-only table is a proxy too, or a table whose metatable\'s __newindex always errors; __metatable = "the ledger is sealed" locks the mirror itself.',
    },
}

-- Domain 4 entry: The Class Foundry
-- id=d4l3, domain=4, number=3
Levels[#Levels + 1] = {
    id = "d4l3",
    domain = 4,
    number = 3,
    title = "The Class Foundry",
    mechanism = "Objects, honestly",
    verb = "Found",
    master = "The Keeper of Mirrors",
    brief = {
        "At the foundry the road casts its classes:",
        "construction, single inheritance, an is_a",
        "walk up the chain; the foundry keeps its",
        "chain bound in a sealed ledger of its own",
        "— the road eats its own cooking — and its",
        "first lesson is the classic trap: state",
        "cast onto the class is shared by every",
        "instance it ever makes.",
    },
    demo = {
        {
            title = "Classes are a pattern",
            lines = {
                "A class is a table; an instance is a",
                "table whose mirror is its class; a",
                "class's mirror is its parent; method",
                "lookup walks the chain, and : is",
                "sugar over an explicit first",
                "argument.",
            },
            boxes = {
                { text = "define_class", sub = "the casting" },
                { text = "is_a", sub = "the walk up" },
            },
        },
        {
            title = "The trap, named",
            lines = {
                "State defined on the class table is",
                "one state for every instance; state",
                "belongs on instances, minted per",
                "instance at construction.",
            },
            boxes = {
                { text = "on the class", sub = "shared by all" },
                { text = "on the instance", sub = "its own" },
            },
        },
    },
    contract = [[Constants -> a sealed ledger (as the Doorkeeper
  keeps it) holding CHAIN_MAX = 8: the deepest
  class chain the foundry will cast.
define_class(name, parent) -> class, or nil, err
  name must be a string; parent must be nil or a
  class this foundry cast. The class is a table
  with class_name = name and parent = parent; its
  mirror's __index is the parent, so methods are
  inherited. Casting a class whose chain would
  run deeper than Constants.CHAIN_MAX is refused.
class:new(init) -> an instance
  The instance's mirror's __index is the class.
  init, when given, is a table whose fields are
  copied onto the instance — onto the instance,
  never the class.
is_a(obj, class) -> boolean
  Walks the object's class chain: true when class
  is the object's class or any ancestor of it.
House, TallHouse, GrandHouse -> three classes
  cast by define_class in a line. House:label()
  answers "house"; House:greet() answers
  "greetings from the " .. the instance's own
  label; House:visit() counts the instance's own
  visits, from 1. TallHouse overrides label to
  "tall house". GrandHouse overrides nothing.]],
    starter = [[
-- The Class Foundry (Domain 4, Level 3)
-- Contract: Constants / define_class / is_a /
--           House / TallHouse / GrandHouse
Constants = { CHAIN_MAX = 8 }

function define_class(name, parent)
    local class = { class_name = name, parent = parent }
    -- the seam is here: the parent's fields are copied
    -- down into the child, and no walk ever happens —
    -- what the child holds, it holds as a copy
    if parent ~= nil then
        for k, v in pairs(parent) do
            if class[k] == nil then class[k] = v end
        end
    end
    setmetatable(class, { __index = parent })
    -- the seam is here: any name casts, any parent
    -- passes, and no chain is ever measured
    function class.new(self, init)
        local inst = setmetatable({}, { __index = self })
        if init ~= nil then
            for k, v in pairs(init) do inst[k] = v end
        end
        return inst
    end
    return class
end

function is_a(obj, class)
    -- the seam is here: only the direct class is
    -- asked — the walk up the chain is never walked
    if type(obj) ~= "table" then return false end
    local mt = getmetatable(obj)
    return mt ~= nil and mt.__index == class
end

House = define_class("House")
House.label = function(self) return "house" end
House.greet = function(self)
    return "greetings from the " .. self:label()
end
House.visit = function(self)
    -- the seam is here: the tally lives on the class
    -- table, so every house in the parish shares it
    House.visits = (House.visits or 0) + 1
    return House.visits
end

TallHouse = define_class("TallHouse", House)
TallHouse.label = function(self) return "tall house" end

GrandHouse = define_class("GrandHouse", TallHouse)
]],
    provides = { "Constants", "define_class", "is_a", "House", "TallHouse", "GrandHouse" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "A house built with two rooms keeps them, and labels itself a house.",
            run = function(env)
                local h = env.House:new({ rooms = 2 })
                return h.rooms == 2 and h:label() == "house"
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "A tall house labels itself tall, and greets by its own label.",
            run = function(env)
                local h = env.TallHouse:new({})
                return h:label() == "tall house" and h:greet() == "greetings from the tall house"
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "A grand house inherits the tall label, and is_a walks all three generations.",
            run = function(env)
                local g = env.GrandHouse:new({})
                return g:label() == "tall house"
                    and env.is_a(g, env.House)
                    and env.is_a(g, env.TallHouse)
                    and env.is_a(g, env.GrandHouse)
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "A method defined on a parent answers for a child class's instance.",
            run = function(env)
                local C = env.define_class("Box")
                C.count = function(self)
                    return self.n or 0
                end
                local D = env.define_class("BigBox", C)
                return C:new({ n = 7 }):count() == 7 and D:new({ n = 1 }):count() == 1
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "Two houses visited apart keep apart counts, and the class table stays clean.",
            run = function(env)
                local a = env.House:new({})
                local b = env.House:new({})
                a:visit()
                a:visit()
                b:visit()
                return a.visits == 2 and b.visits == 1 and env.House.visits == nil
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "is_a refuses what is not there: a parent is not its child, and strangers are not houses.",
            run = function(env)
                return env.is_a(env.House:new({}), env.TallHouse) == false
                    and env.is_a({}, env.House) == false
                    and env.is_a("x", env.House) == false
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "Eight castings stand; the ninth, past CHAIN_MAX, is refused.",
            run = function(env)
                local parent = nil
                local ok = true
                for i = 1, 8 do
                    parent = env.define_class("Chain" .. i, parent)
                    if parent == nil then
                        ok = false
                    end
                end
                local too_deep, err = env.define_class("Chain9", parent)
                return ok and too_deep == nil and type(err) == "string"
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "The foundry refuses a nameless casting and a parent it did not cast.",
            run = function(env)
                local c1, e1 = env.define_class(5)
                local c2, e2 = env.define_class("X", {})
                local c3, e3 = env.define_class("Y", "House")
                return c1 == nil
                    and type(e1) == "string"
                    and c2 == nil
                    and type(e2) == "string"
                    and c3 == nil
                    and type(e3) == "string"
            end,
        },
        {
            id = "a5",
            kind = "adversarial",
            say = "A field written on one instance moves neither its sibling nor its class.",
            run = function(env)
                local a = env.House:new({ rooms = 2 })
                local b = env.House:new({ rooms = 3 })
                a.rooms = 9
                return b.rooms == 3 and env.House.rooms == nil
            end,
        },
        {
            id = "a6",
            kind = "adversarial",
            say = "The foundry's ledger is sealed: CHAIN_MAX reads 8 and no write moves it.",
            run = function(env)
                local ok = pcall(function()
                    env.Constants.CHAIN_MAX = 9
                end)
                return env.Constants.CHAIN_MAX == 8
                    and ok == false
                    and getmetatable(env.Constants) == "the ledger is sealed"
            end,
        },
    },
    hints = {
        "a class is a table whose metatable's __index is its parent; an instance is a table whose metatable's __index is its class; is_a walks the parent fields, bounded by CHAIN_MAX.",
        "new copies init onto the fresh instance table and nowhere else; a method that counts must count on self, never on the class it was found on.",
        "keep a local registry of the classes this foundry cast, so a stranger table cannot pass itself off as a parent.",
    },
}

-- Domain 5 — Iterators & the generic for. Kept by the
-- Ferryman. Appended to the same Levels table, on the
-- Domain 4 pattern.

-- Domain 5 entry d5l1: By Hand (with the Ferryman's Ledger)
-- Master: The Ferryman
-- Mechanism: The protocol & stateless iterators
-- Verb: Walk

Levels[#Levels + 1] = {
    id = "d5l1",
    domain = 5,
    number = 1,
    title = "By Hand",
    mechanism = "The protocol & stateless iterators",
    verb = "Walk",
    master = "The Ferryman",
    brief = {
        "I am the Ferryman, and my craft is the journey itself:",
        "one step at a time, each step answering the last. Every",
        "crossing this river makes is a contract among three",
        "values — the step, the state it walks, and the place it",
        "has reached — and the contract holds only while all",
        "three keep their parts.",
        "",
        "Take up the Guest Ledger — the first loot of this road —",
        "and learn its walks: forward, backward, and by lamplight,",
        "each written by hand before it is trusted to the loop.",
    },
    demo = {
        {
            title = "Three values, one journey",
            lines = {
                "Every generic for is three values keeping a contract:",
                "the iterator function, the invariant state, and the",
                "control variable. On this road the control is lent,",
                "never owned — a body that needs a cursor of its own",
                "declares a local inside the loop.",
            },
            boxes = {
                { text = "walk_step", sub = "iterator function" },
                { text = "ledger", sub = "invariant state" },
                { text = "control", sub = "lent value" },
            },
        },
        {
            title = "By hand",
            lines = {
                "Written out by hand — a while-true loop holding the",
                "iterator, the state, and the control in plain sight —",
                "the walk agrees with the generic for step for step.",
                "A step-tracer records both, and the traces are one.",
            },
            boxes = {
                { text = "while true do", sub = "loop" },
                { text = "local state, control", sub = "explicit state" },
                { text = "step(state, control)", sub = "protocol step" },
            },
        },
        {
            title = "The Ferryman's Ledger",
            lines = {
                "A stateless step carries everything in its state and",
                "allocates nothing per journey: one shared function,",
                "the ledger itself as the state. Its walks run",
                "forward, in reverse, and filtered to lamplit guests.",
            },
            boxes = {
                { text = "ledger_forward", sub = "forward walk" },
                { text = "ledger_reverse", sub = "reverse walk" },
                { text = "ledger_lit", sub = "filtered walk" },
            },
        },
    },
    contract = [[
A ledger is an array of entries { name = <string>, seat = <number>, lamp = <boolean> }.

walk_step(state, control) -> next_control, entry | nil
  The protocol's step, stateless: state is the ledger, control is
  the index of the last entry yielded (0 before the first).
  Returns control + 1 and that entry, or nil when the journey
  is done — and nil again on every later call. A control at or
  past the ledger's end answers nil.

trace_for(ledger, record) -> trace string
  Walks the ledger with the generic for over the triple
  (walk_step, ledger, 0). The trace is "1:Ada,2:Wren,3:Cy" —
  index, colon, name, joined by commas; an empty ledger traces "".
  If record is given it is called at each step as record(index, name).

trace_hand(ledger, record) -> trace string
  The same walk written by hand: a while-true loop holding the
  iterator, the state, and the control in locals, ending when the
  step answers nil. The control is a lent value: it changes only
  by the step's own answer, never by the body's hand; a body that
  needs a cursor of its own declares a local inside the loop.
  Trace and record calls identical to trace_for, step for step.

ledger_forward(ledger) -> walk_step, ledger, 0
  The factory allocates nothing: the step it returns is the one
  shared walk_step, and the state is the ledger itself.

ledger_reverse(ledger) -> step, ledger, #ledger + 1
  Walks the ledger from its last entry to its first.

ledger_lit(ledger) -> step, ledger, 0
  Walks only the entries whose lamp is true (lit), in order.
]],
    starter = [[
-- By Hand (Domain 5, Level 1) — repair
-- Contract: walk_step / trace_for / trace_hand /
-- ledger_forward / ledger_reverse / ledger_lit
function walk_step(state, control)
  local next_control = control + 1
  local entry = state[next_control]
  if entry == nil then return nil end
  return next_control, entry
end

function trace_for(ledger, record)
  local parts = {}
  for index, entry in walk_step, ledger, 0 do
    parts[#parts + 1] = index .. ":" .. entry.name
    if record ~= nil then record(index, entry.name) end
  end
  return table.concat(parts, ",")
end

function trace_hand(ledger, record)
  -- the seam is here: the hand form does not hold the
  -- triple at all — it reads the ledger by its own
  -- index, so what it traces is its own reading, not
  -- the protocol's walk, and the two forms can drift
  local parts = {}
  local index = 0
  while true do
    index = index + 1
    local entry = ledger[index]
    if entry == nil then break end
    parts[#parts + 1] = index .. ":" .. entry.name
    if record ~= nil then record(index, entry.name) end
  end
  return table.concat(parts, ",")
end

function ledger_forward(ledger)
  return walk_step, ledger, 0
end

local function reverse_step(state, control)
  local next_control = control - 1
  if next_control < 1 then return nil end
  local entry = state[next_control]
  if entry == nil then return nil end
  return next_control, entry
end

function ledger_reverse(ledger)
  -- the seam is here: the reverse factory hands back
  -- the forward walk — the ledger is walked from its
  -- first entry, not from its last
  return walk_step, ledger, 0
end

local function lit_step(state, control)
  local next_control = control
  while true do
    next_control = next_control + 1
    local entry = state[next_control]
    if entry == nil then return nil end
    if entry.lamp then return next_control, entry end
  end
end

function ledger_lit(ledger)
  return lit_step, ledger, 0
end
]],

    provides = {
        "walk_step",
        "trace_for",
        "trace_hand",
        "ledger_forward",
        "ledger_reverse",
        "ledger_lit",
    },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "The generic for traces the ledger forward, step for step: Ada, Wren, Cy.",
            run = function(env)
                local ledger = {
                    { name = "Ada", seat = 4, lamp = true },
                    { name = "Wren", seat = 7, lamp = true },
                    { name = "Cy", seat = 2, lamp = false },
                }
                return env.trace_for(ledger) == "1:Ada,2:Wren,3:Cy"
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "The hand-written walk and the generic for agree exactly, and the step-tracer records one trace for both.",
            run = function(env)
                local ledger = {
                    { name = "Ada", seat = 4, lamp = true },
                    { name = "Wren", seat = 7, lamp = true },
                    { name = "Cy", seat = 2, lamp = false },
                }
                local rec1, rec2 = {}, {}
                local function record1(idx, name)
                    table.insert(rec1, idx .. ":" .. name)
                end
                local function record2(idx, name)
                    table.insert(rec2, idx .. ":" .. name)
                end
                local t1 = env.trace_for(ledger, record1)
                local t2 = env.trace_hand(ledger, record2)
                local expected = { "1:Ada", "2:Wren", "3:Cy" }
                return t1 == t2
                    and t1 == "1:Ada,2:Wren,3:Cy"
                    and table.concat(rec1, ",") == table.concat(expected, ",")
                    and table.concat(rec2, ",") == table.concat(expected, ",")
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "Walked by the forward triple, the ledger gives up its guests in their order.",
            run = function(env)
                local ledger = {
                    { name = "Ada", seat = 4, lamp = true },
                    { name = "Wren", seat = 7, lamp = true },
                    { name = "Cy", seat = 2, lamp = false },
                }
                local names = {}
                for control, entry in env.ledger_forward(ledger) do
                    table.insert(names, entry.name)
                end
                return table.concat(names, ",") == "Ada,Wren,Cy"
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "Walked by the reverse triple, the ledger gives up its guests last-to-first.",
            run = function(env)
                local ledger = {
                    { name = "Ada", seat = 4, lamp = true },
                    { name = "Wren", seat = 7, lamp = true },
                    { name = "Cy", seat = 2, lamp = false },
                }
                local names = {}
                for control, entry in env.ledger_reverse(ledger) do
                    table.insert(names, entry.name)
                end
                return table.concat(names, ",") == "Cy,Wren,Ada"
            end,
        },
        {
            id = "v5",
            kind = "validation",
            say = "Walked by lamplight, the ledger yields only the guests whose lamps are lit.",
            run = function(env)
                local ledger = {
                    { name = "Ada", seat = 4, lamp = true },
                    { name = "Wren", seat = 7, lamp = true },
                    { name = "Cy", seat = 2, lamp = false },
                }
                local names = {}
                for control, entry in env.ledger_lit(ledger) do
                    table.insert(names, entry.name)
                end
                return table.concat(names, ",") == "Ada,Wren"
            end,
        },
        {
            id = "v6",
            kind = "validation",
            say = "The step itself, called by hand, advances the control and yields the entry it lands on.",
            run = function(env)
                local ledger = {
                    { name = "Ada", seat = 4, lamp = true },
                    { name = "Wren", seat = 7, lamp = true },
                    { name = "Cy", seat = 2, lamp = false },
                }
                local next_control, entry = env.walk_step(ledger, 0)
                local next_control2, entry2 = env.walk_step(ledger, 1)
                return next_control == 1 and entry.name == "Ada" and next_control2 == 2 and entry2.name == "Wren"
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "An empty ledger traces empty in both forms, and its forward walk yields nothing at all.",
            run = function(env)
                local ledger = {}
                return env.trace_for(ledger) == ""
                    and env.trace_hand(ledger) == ""
                    and (function()
                        local count = 0
                        for control, entry in env.ledger_forward(ledger) do
                            count = count + 1
                        end
                        return count == 0
                    end)()
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "Past the ledger's end the step answers nil — and nil again when it is asked again.",
            run = function(env)
                local ledger = {
                    { name = "Ada", seat = 4, lamp = true },
                    { name = "Wren", seat = 7, lamp = true },
                    { name = "Cy", seat = 2, lamp = false },
                }
                local next_control, entry = env.walk_step(ledger, 10)
                local next_control2, entry2 = env.walk_step(ledger, 10)
                return next_control == nil and entry == nil and next_control2 == nil and entry2 == nil
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "The factories allocate once: forward returns one shared step and the ledger itself as state, and reverse likewise shares its step.",
            run = function(env)
                local ledger_a = { { name = "A", seat = 1, lamp = true } }
                local ledger_b = { { name = "B", seat = 2, lamp = true } }
                local step_a, state_a, _ = env.ledger_forward(ledger_a)
                local step_b, state_b, _ = env.ledger_forward(ledger_b)
                local step_rev_a, state_rev, _ = env.ledger_reverse(ledger_a)
                local step_rev_b = env.ledger_reverse(ledger_b)
                return step_a == step_b
                    and step_rev_a == step_rev_b
                    and state_a == ledger_a
                    and state_b == ledger_b
                    and state_rev == ledger_a
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "Neither walk writes on the ledger: every name, seat, and lamp stands as it stood.",
            run = function(env)
                local ledger = {
                    { name = "Ada", seat = 4, lamp = true },
                    { name = "Wren", seat = 7, lamp = true },
                    { name = "Cy", seat = 2, lamp = false },
                }
                local original = {
                    name = { ledger[1].name, ledger[2].name, ledger[3].name },
                    seat = { ledger[1].seat, ledger[2].seat, ledger[3].seat },
                    lamp = { ledger[1].lamp, ledger[2].lamp, ledger[3].lamp },
                    count = #ledger,
                }
                env.trace_for(ledger)
                env.trace_hand(ledger)
                return ledger[1].name == original.name[1]
                    and ledger[1].seat == original.seat[1]
                    and ledger[1].lamp == original.lamp[1]
                    and ledger[2].name == original.name[2]
                    and ledger[2].seat == original.seat[2]
                    and ledger[2].lamp == original.lamp[2]
                    and ledger[3].name == original.name[3]
                    and ledger[3].seat == original.seat[3]
                    and ledger[3].lamp == original.lamp[3]
                    and #ledger == original.count
            end,
        },
        {
            id = "a5",
            kind = "adversarial",
            say = "A control flung past the end of the ledger is answered calmly, with nil.",
            run = function(env)
                local ledger = {
                    { name = "Ada", seat = 4, lamp = true },
                    { name = "Wren", seat = 7, lamp = true },
                    { name = "Cy", seat = 2, lamp = false },
                }
                local next_control, entry = env.walk_step(ledger, 99)
                return next_control == nil and entry == nil
            end,
        },
        {
            id = "a6",
            kind = "adversarial",
            say = "The lamplight walk steps over the dark places at both ends and yields the one lit guest between them.",
            run = function(env)
                local ledger = {
                    { name = "Dark1", seat = 1, lamp = false },
                    { name = "Lit", seat = 2, lamp = true },
                    { name = "Dark2", seat = 3, lamp = false },
                }
                local names = {}
                for control, entry in env.ledger_lit(ledger) do
                    table.insert(names, entry.name)
                end
                return table.concat(names, ",") == "Lit"
            end,
        },
    },
    hints = {
        "trace_hand holds the triple in three locals — iterator, state, control — and lets the step's own answer move the control; it never reads the ledger itself.",
        "the reverse step counts down from #ledger + 1: each call answers control - 1 and that entry, and answers nil below 1.",
        "one local step function per walk, defined once at the program's top: the factories return that same function every time, with the ledger itself as the state.",
    },
}

-- Domain 5 entry d5l2: Windows and Chunks / The Deep Walk
-- Master: The Ferryman
-- Mechanism: Closure iterators and their cost; coroutine iterators (first sight)
-- Verb: Carry

Levels[#Levels + 1] = {
    id = "d5l2",
    domain = 5,
    number = 2,
    title = "Windows and Chunks",
    mechanism = "Closure & coroutine iterators",
    verb = "Carry",
    master = "The Ferryman",
    brief = {
        "A stateless step is a fine oar, but some journeys carry",
        "their state with them. A closure iterator is a boat: its",
        "upvalues are the cargo, and a fresh boat is minted for",
        "every journey — what one journey abandons, no other",
        "journey inherits.",
        "",
        "And below the river, the Ferryman walks the drowned",
        "orchard: a traversal written as straight-line code inside",
        "a coroutine, pulled one value at a time by a plain for.",
        "Every journey here states its length: YIELD_MAX, and no",
        "walk yields past it.",
    },
    demo = {
        {
            title = "Windows that slide",
            lines = {
                "A closure holds the sequence, the window's size, and",
                "the place the next window opens. Each yield is a",
                "fresh table — a window the traveller may keep.",
            },
            boxes = {
                { text = "{1, 2, 3}", sub = "the first window" },
                { text = "{2, 3, 4}", sub = "slid by one" },
                { text = "YIELD_MAX", sub = "the stated length" },
            },
        },
        {
            title = "Chunks that march",
            lines = {
                "A chunk walk does not slide: each chunk begins where",
                "the last one ended. The final chunk may be short —",
                "the journey ends after it, honestly.",
            },
            boxes = {
                { text = "{1, 2}", sub = "the first chunk" },
                { text = "{3, 4}", sub = "the second" },
                { text = "{5}", sub = "the short final chunk" },
            },
        },
        {
            title = "The deep walk",
            lines = {
                "Inside a coroutine the traversal reads top-down, as",
                "it was written: visit the node, then walk each child.",
                "Outside, a plain for pulls the values out one by one.",
            },
            boxes = {
                { text = "root", sub = "yielded first" },
                { text = "children", sub = "in their order" },
                { text = "coroutine", sub = "the walking thread" },
            },
        },
    },
    contract = [[
YIELD_MAX -> 128, the stated length of every journey in
  this commission. No iterator here yields more than
  YIELD_MAX values; asked for more, it ends the journey
  (answers nil) — a refusal, not a drowning.

windows(seq, size) -> iterator | nil, err
  size is a whole number of at least 1; anything else is
  answered nil, err. Returns a closure iterator yielding
  successive sliding windows over the sequence seq (an
  array): each yield is a fresh table holding size
  consecutive values, advancing by one, while a whole
  window remains. A sequence shorter than the window
  yields one short window — the whole sequence — and
  the journey ends. A fresh iterator is minted
  per journey: abandoning one journey leaks no state
  into the next.

chunks(seq, size) -> iterator | nil, err
  As windows, but the windows do not overlap: each chunk
  begins where the last ended, and the final chunk may
  be short.

deep_walk(tree) -> iterator | nil, err
  tree is a node { value = <any>, children = <array of
  nodes, or nil> }; anything else is answered nil, err.
  Returns an iterator (a coroutine, consumed by a plain
  for) yielding each node's value in the walk's order:
  a node before its children, children in their order.
  The yield count is bounded by YIELD_MAX.
  ]],
    starter = [[
YIELD_MAX = 128

local function check_size(size)
  if type(size) ~= "number" or size % 1 ~= 0 or size < 1 then
    return nil, "a walk needs a whole size of at least one"
  end
  return true
end

function windows(seq, size)
  local ok, err = check_size(size)
  if not ok then return nil, err end
  local index = 1
  local yields = 0
  return function()
    if yields >= YIELD_MAX or index > #seq then return nil end
    local window = {}
    -- the seam is here: the window never stops at the
    -- sequence's end — past it, it pads with the last
    -- value, so a short final window never arrives
    for j = 0, size - 1 do
      window[j + 1] = seq[math.min(index + j, #seq)]
    end
    yields = yields + 1
    index = index + 1
    return window
  end
end

function chunks(seq, size)
  local ok, err = check_size(size)
  if not ok then return nil, err end
  local index = 1
  local yields = 0
  return function()
    if yields >= YIELD_MAX or index > #seq then return nil end
    local chunk = {}
    -- the seam is here: the chunk slides by one, like a
    -- window — chunks overlap, and the march is lost
    for j = 0, size - 1 do
      if seq[index + j] == nil then break end
      chunk[j + 1] = seq[index + j]
    end
    yields = yields + 1
    index = index + 1
    return chunk
  end
end

function deep_walk(tree)
  if type(tree) ~= "table" then
    return nil, "the deep walk needs a tree"
  end
  -- the seam is here: the walk is a plain recursive
  -- collection, not a coroutine — every value is
  -- gathered before the first is yielded, and a
  -- traveller who stops early has paid for the whole road
  local values = {}
  local function gather(node)
    values[#values + 1] = node.value
    for _, child in ipairs(node.children or {}) do
      gather(child)
    end
  end
  gather(tree)
  local index = 0
  return function()
    index = index + 1
    if index > #values then return nil end
    return values[index]
  end
end
  ]],
    provides = { "YIELD_MAX", "windows", "chunks", "deep_walk" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "Windows slide by one: over five values, size three yields {1,2,3}, {2,3,4}, {3,4,5}.",
            run = function(env)
                local got = {}
                for w in env.windows({ 1, 2, 3, 4, 5 }, 3) do
                    got[#got + 1] = table.concat(w, ",")
                end
                return table.concat(got, ";") == "1,2,3;2,3,4;3,4,5"
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "A window the size of the whole sequence yields once, entire.",
            run = function(env)
                local got = {}
                for w in env.windows({ 7, 8 }, 2) do
                    got[#got + 1] = table.concat(w, ",")
                end
                return #got == 1 and got[1] == "7,8"
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "Chunks march without overlap: size two over five values yields {1,2}, {3,4}, and the short final {5}.",
            run = function(env)
                local got = {}
                for c in env.chunks({ 1, 2, 3, 4, 5 }, 2) do
                    got[#got + 1] = table.concat(c, ",")
                end
                return table.concat(got, ";") == "1,2;3,4;5"
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "The deep walk visits a node before its children, and children in their order.",
            run = function(env)
                local tree = {
                    value = "root",
                    children = {
                        { value = "ash", children = { { value = "ash-leaf" } } },
                        { value = "birch" },
                    },
                }
                local got = {}
                for v in env.deep_walk(tree) do
                    got[#got + 1] = v
                end
                return table.concat(got, ",") == "root,ash,ash-leaf,birch"
            end,
        },
        {
            id = "v5",
            kind = "validation",
            say = "The deep walk descends a skewed tree in order, forty deep.",
            run = function(env)
                local node = { value = 40 }
                for i = 39, 1, -1 do
                    node = { value = i, children = { node } }
                end
                local got = {}
                for v in env.deep_walk(node) do
                    got[#got + 1] = v
                end
                if #got ~= 40 then
                    return false
                end
                for i = 1, 40 do
                    if got[i] ~= i then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "v6",
            kind = "validation",
            say = "Every window and chunk yielded is a fresh table: keeping one never rewrites another.",
            run = function(env)
                local it = env.windows({ 1, 2, 3 }, 2)
                local first = it()
                local second = it()
                first[1] = 99
                return second[1] == 2 and second[2] == 3
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "A window larger than the sequence yields one short window, then the journey ends.",
            run = function(env)
                local got = {}
                for w in env.windows({ 1, 2 }, 5) do
                    got[#got + 1] = table.concat(w, ",")
                end
                return #got == 1 and got[1] == "1,2"
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "A journey consumed halfway and abandoned leaks nothing: a fresh iterator walks the whole road.",
            run = function(env)
                local it = env.chunks({ 1, 2, 3, 4, 5, 6 }, 2)
                local first = it()
                if first == nil or first[1] ~= 1 then
                    return false
                end
                local got = {}
                for c in env.chunks({ 1, 2, 3, 4, 5, 6 }, 2) do
                    got[#got + 1] = table.concat(c, ",")
                end
                return table.concat(got, ";") == "1,2;3,4;5,6"
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "Asked to run past YIELD_MAX, a walk refuses: it yields exactly the stated length, then ends.",
            run = function(env)
                local seq = {}
                for i = 1, 200 do
                    seq[i] = i
                end
                local n = 0
                for _ in env.windows(seq, 1) do
                    n = n + 1
                end
                local m = 0
                for _ in env.chunks(seq, 1) do
                    m = m + 1
                end
                return n == env.YIELD_MAX and m == env.YIELD_MAX and env.YIELD_MAX == 128
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "Empty sources end at once: no window, no chunk, and a lone tree yields only itself.",
            run = function(env)
                if env.windows({}, 2)() ~= nil then
                    return false
                end
                if env.chunks({}, 2)() ~= nil then
                    return false
                end
                local got = {}
                for v in env.deep_walk({ value = "alone" }) do
                    got[#got + 1] = v
                end
                return #got == 1 and got[1] == "alone"
            end,
        },
        {
            id = "a5",
            kind = "adversarial",
            say = "A consumer who errors mid-journey ruins nothing: the next journey walks clean.",
            run = function(env)
                local ok = pcall(function()
                    for _ in env.chunks({ 1, 2, 3, 4 }, 2) do
                        error("the traveller falls")
                    end
                end)
                if ok then
                    return false
                end
                local got = {}
                for c in env.chunks({ 1, 2, 3, 4 }, 2) do
                    got[#got + 1] = table.concat(c, ",")
                end
                return table.concat(got, ";") == "1,2;3,4"
            end,
        },
        {
            id = "a6",
            kind = "adversarial",
            say = "Nonsense is answered, not obeyed: a size of nothing and a tree of nothing both return nil and a reason.",
            run = function(env)
                local w, werr = env.windows({ 1 }, 0)
                local t, terr = env.deep_walk(nil)
                return w == nil and type(werr) == "string" and t == nil and type(terr) == "string"
            end,
        },
    },
    hints = {
        "a window ends at the sequence's edge: build it from index to the smaller of index + size - 1 and #seq, and when the window you yielded was short, the journey is over.",
        "chunks advance by size, not by one: after yielding a chunk, index = index + size.",
        "deep_walk is coroutine.wrap over a recursive local that coroutine.yield's each value: the consumer's for pulls, the walk resumes, and nothing is gathered ahead of the pull.",
    },
}

-- Domain 5 entry d5l3: The Iterable Inn
-- Master: The Ferryman
-- Mechanism: Iterable by design
-- Verb: Lodge

Levels[#Levels + 1] = {
    id = "d5l3",
    domain = 5,
    number = 3,
    title = "The Iterable Inn",
    mechanism = "Iterable by design",
    verb = "Lodge",
    master = "The Ferryman",
    brief = {
        "The Borderless Inn keeps its house well — but a library",
        "is not finished when it can count. It must also say",
        "what walking it means: which order, whose view, and",
        "what a walk sees when the house changes mid-journey.",
        "",
        "Give the allocation library its iteration contract:",
        "the canonical order for reports, the allocation order",
        "for operations, each as an iterator method, and the",
        "contract written where a reader of the library meets",
        "it first — its header.",
    },
    demo = {
        {
            title = "Two orders, two purposes",
            lines = {
                "Reports walk the house by room, ascending — the",
                "canonical order, the same however the house was",
                "filled. Operations walk it by arrival — the order",
                "the guests were let in, which is history.",
            },
            boxes = {
                { text = "by room", sub = "for reports" },
                { text = "by arrival", sub = "for operations" },
            },
        },
        {
            title = "A walk sees a standing house",
            lines = {
                "A minted walk sees the house as it stood when the",
                "walk was minted — a snapshot. A letting or a",
                "freeing after the minting belongs to the next",
                "walk, never rewrites this one.",
            },
            boxes = {
                { text = "snapshot", sub = "taken at the mint" },
                { text = "next walk", sub = "sees the new house" },
            },
        },
    },
    contract = [[
Iterable — the allocation library with its iteration
contract. THE CONTRACT, stated in the module's header:
  * Reports walk in canonical order: room ascending.
    The report is a function of the house alone — two
    houses holding the same guests in the same rooms
    report identically, however they were filled.
  * Operations walk in allocation order: the order the
    guests were let in (an adopted house's order is its
    rooms ascending, the order it was taken over).
  * A walk is a snapshot: it sees the house as it stood
    when the walk was minted.

Iterable.new(capacity) -> inn | nil, err
  capacity is a whole number of rooms, at least 1.
Iterable.adopt(capacity, plan) -> inn | nil, err
  Takes over a house as its plan presents it (room ->
  guest name; the plan may have holes and is copied at
  ingest). A plan seating one guest twice, or naming a
  room the inn does not have, is refused.
inn:allocate(guest) -> room | nil, err
  The lowest free room. A guest with no name, a guest
  already keeping a room, and a full house are answered
  nil, err.
inn:release(room) -> true | nil, err
  A room standing empty or beyond the house is
  answered nil, err.
inn:count() -> the house's own count, kept at every
  letting and freeing.
inn:room_of(guest) -> room | nil, err
inn:report() -> string
  One line "room <i>: <name>" per standing guest, rooms
  ascending (the canonical walk), then "occupied <n>
  of <capacity>". An empty house reports the summary
  line alone.
inn:each_sorted() -> iterator
  A plain iterator function for the generic for,
  yielding room, name in canonical (room ascending)
  order, over a snapshot of the house.
inn:each_alloc() -> iterator
  The same, in allocation order.
  ]],
    starter = [[
-- Iterable — the allocation library, awaiting its iteration contract.
-- (The contract this library keeps is stated in the commission's contract.)
Iterable = {}
local IterableMT = { __index = Iterable }

function Iterable.new(capacity)
  if type(capacity) ~= "number" or capacity % 1 ~= 0 or capacity < 1 then
    return nil, "an inn needs a whole number of rooms, at least one"
  end
  local inn = setmetatable({}, IterableMT)
  inn.capacity = capacity
  inn.rooms = {}
  inn.order = {}
  inn.kept = 0
  return inn
end

function Iterable.adopt(capacity, plan)
  local inn, err = Iterable.new(capacity)
  if inn == nil then return nil, err end
  if type(plan) ~= "table" then
    return nil, "a plan is a table from room numbers to guest names"
  end
  local seen = {}
  local rooms = {}
  for room in pairs(plan) do rooms[#rooms + 1] = room end
  table.sort(rooms)
  for _, room in ipairs(rooms) do
    local guest = plan[room]
    if type(room) ~= "number" or room % 1 ~= 0
        or room < 1 or room > capacity then
      return nil, "the plan names a room the inn does not have"
    end
    if seen[guest] then
      return nil, "the plan seats one guest twice"
    end
    seen[guest] = true
    inn.rooms[room] = guest
    inn.order[#inn.order + 1] = guest
    inn.kept = inn.kept + 1
  end
  return inn
end

function Iterable:allocate(guest)
  if type(guest) ~= "string" or guest == "" then
    return nil, "a guest needs a name"
  end
  if self:room_of(guest) ~= nil then
    return nil, "that guest already keeps a room"
  end
  if self.kept >= self.capacity then
    return nil, "the house is full"
  end
  for room = 1, self.capacity do
    if self.rooms[room] == nil then
      self.rooms[room] = guest
      self.order[#self.order + 1] = guest
      self.kept = self.kept + 1
      return room
    end
  end
  return nil, "the house is full"
end

function Iterable:release(room)
  if type(room) ~= "number" or self.rooms[room] == nil then
    return nil, "that room stands empty"
  end
  local guest = self.rooms[room]
  self.rooms[room] = nil
  for i, name in ipairs(self.order) do
    if name == guest then
      table.remove(self.order, i)
      break
    end
  end
  self.kept = self.kept - 1
  return true
end

function Iterable:count()
  return self.kept
end

function Iterable:room_of(guest)
  for room = 1, self.capacity do
    if self.rooms[room] == guest then return room end
  end
  return nil, "no such guest keeps a room"
end

function Iterable:report()
  local lines = {}
  for room = 1, self.capacity do
    if self.rooms[room] ~= nil then
      lines[#lines + 1] = "room " .. room .. ": " .. self.rooms[room]
    end
  end
  lines[#lines + 1] = "occupied " .. self.kept .. " of " .. self.capacity
  return table.concat(lines, "\n")
end

function Iterable:each_sorted()
  -- the seam is here: the "canonical" walk yields the
  -- allocation order — a report built on it would tell
  -- the house's history, not the house
  return self:each_alloc()
end

function Iterable:each_alloc()
  -- the seam is here: the walk reads the live house —
  -- a letting mid-walk walks into the walk, and a
  -- freeing makes it skip a standing guest
  local index = 0
  return function()
    index = index + 1
    local guest = self.order[index]
    if guest == nil then return nil end
    return self:room_of(guest), guest
  end
end
  ]],
    provides = { "Iterable" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "Rooms are let from the door and the report walks them in order, with the count kept.",
            run = function(env)
                local inn = env.Iterable.new(3)
                if inn == nil then
                    return false
                end
                local r1 = inn:allocate("Ada")
                local r2 = inn:allocate("Wren")
                local r3 = inn:allocate("Cy")
                return r1 == 1
                    and r2 == 2
                    and r3 == 3
                    and inn:count() == 3
                    and inn:room_of("Wren") == 2
                    and inn:report() == "room 1: Ada\nroom 2: Wren\nroom 3: Cy\noccupied 3 of 3"
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "The two orders are distinct on the same house: by room, the report's order; by arrival, the house's history.",
            run = function(env)
                local inn = env.Iterable.adopt(3, { [1] = "Ada", [3] = "Cy" })
                if inn == nil then
                    return false
                end
                inn:allocate("Wren")
                local sorted, alloc = {}, {}
                for _, name in inn:each_sorted() do
                    sorted[#sorted + 1] = name
                end
                for _, name in inn:each_alloc() do
                    alloc[#alloc + 1] = name
                end
                return table.concat(sorted, ",") == "Ada,Wren,Cy" and table.concat(alloc, ",") == "Ada,Cy,Wren"
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "The report is a function of the house alone: two houses filled in different orders report identically.",
            run = function(env)
                local a = env.Iterable.adopt(4, { [1] = "Ada", [2] = "Wren", [4] = "Di" })
                local plan = {}
                plan[4] = "Di"
                plan[2] = "Wren"
                plan[1] = "Ada"
                local b = env.Iterable.adopt(4, plan)
                if a == nil or b == nil then
                    return false
                end
                local wa, wb = {}, {}
                for _, name in a:each_sorted() do
                    wa[#wa + 1] = name
                end
                for _, name in b:each_sorted() do
                    wb[#wb + 1] = name
                end
                return a:report() == b:report() and table.concat(wa, ",") == table.concat(wb, ",")
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "The allocation walk follows history through a freeing and a new letting.",
            run = function(env)
                local inn = env.Iterable.new(4)
                inn:allocate("Ada")
                inn:allocate("Wren")
                inn:allocate("Cy")
                inn:release(2)
                inn:allocate("Di")
                local alloc, sorted = {}, {}
                for _, name in inn:each_alloc() do
                    alloc[#alloc + 1] = name
                end
                for room, name in inn:each_sorted() do
                    sorted[#sorted + 1] = room .. ":" .. name
                end
                return table.concat(alloc, ",") == "Ada,Cy,Di" and table.concat(sorted, ",") == "1:Ada,2:Di,3:Cy"
            end,
        },
        {
            id = "v5",
            kind = "validation",
            say = "A walk yields room and name together, the room its own: the sorted walk over a holed house names rooms 1 and 3.",
            run = function(env)
                local inn = env.Iterable.adopt(3, { [1] = "Ada", [3] = "Cy" })
                local got = {}
                for room, name in inn:each_sorted() do
                    got[#got + 1] = room .. ":" .. name
                end
                return table.concat(got, ",") == "1:Ada,3:Cy"
            end,
        },
        {
            id = "v6",
            kind = "validation",
            say = "An adopted house keeps its count and answers room_of for its standing guests.",
            run = function(env)
                local inn = env.Iterable.adopt(5, { [2] = "Bo", [5] = "Eli" })
                return inn ~= nil and inn:count() == 2 and inn:room_of("Eli") == 5 and inn:room_of("Bo") == 2
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "A minted walk is a snapshot: a letting after the minting does not walk into it, and the next walk sees the new house.",
            run = function(env)
                local inn = env.Iterable.new(3)
                inn:allocate("Ada")
                local walk = inn:each_sorted()
                inn:allocate("Wren")
                local got = {}
                for _, name in walk do
                    got[#got + 1] = name
                end
                local fresh = {}
                for _, name in inn:each_sorted() do
                    fresh[#fresh + 1] = name
                end
                return table.concat(got, ",") == "Ada" and table.concat(fresh, ",") == "Ada,Wren"
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "A snapshot survives a freeing: a walk minted before a room is freed still walks the house that stood.",
            run = function(env)
                local inn = env.Iterable.new(3)
                inn:allocate("Ada")
                inn:allocate("Wren")
                local walk = inn:each_alloc()
                inn:release(1)
                local got = {}
                for _, name in walk do
                    got[#got + 1] = name
                end
                return table.concat(got, ",") == "Ada,Wren" and inn:count() == 1
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "A plan that seats one guest twice, or names a room the inn does not have, is refused with a reason.",
            run = function(env)
                local a, aerr = env.Iterable.adopt(3, { [1] = "Ada", [2] = "Ada" })
                local b, berr = env.Iterable.adopt(3, { [9] = "Ada" })
                return a == nil and type(aerr) == "string" and b == nil and type(berr) == "string"
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "The house refuses discourtesies in the old words: a guest twice, a full house, an empty room's freeing.",
            run = function(env)
                local inn = env.Iterable.new(1)
                inn:allocate("Ada")
                local dup = inn:allocate("Ada")
                local full = inn:allocate("Wren")
                local empty = inn:release(1)
                local gone = inn:release(1)
                return dup == nil and full == nil and empty == true and gone == nil and inn:count() == 0
            end,
        },
        {
            id = "a5",
            kind = "adversarial",
            say = "The caller's plan is copied at ingest: what the caller does to it afterwards is the caller's business.",
            run = function(env)
                local plan = { [1] = "Ada", [2] = "Wren" }
                local inn = env.Iterable.adopt(3, plan)
                plan[1] = "Mallory"
                plan[3] = "Extra"
                return inn:report() == "room 1: Ada\nroom 2: Wren\noccupied 2 of 3"
            end,
        },
        {
            id = "a6",
            kind = "adversarial",
            say = "An empty house walks empty both ways, and reports its summary line alone.",
            run = function(env)
                local inn = env.Iterable.new(2)
                local n, m = 0, 0
                for _ in inn:each_sorted() do
                    n = n + 1
                end
                for _ in inn:each_alloc() do
                    m = m + 1
                end
                return n == 0 and m == 0 and inn:report() == "occupied 0 of 2"
            end,
        },
    },
    hints = {
        "each_sorted walks a snapshot of rooms: copy the standing (room, name) pairs in ascending room order at the mint, then yield from the copy.",
        "each_alloc walks a snapshot of the order array: copy it at the mint, with each guest's room as it stood then.",
        "the report is the canonical walk written out: build it from each_sorted and the kept count, so the report can never drift from the contract.",
    },
}

-- Domain 6 entry d6l1: First Crossing / The Ferry Queue
-- Master: The Ferryman
-- Mechanism: The crossing; producer-consumer, bounded
-- Verb: Carry

Levels[#Levels + 1] = {
    id = "d6l1",
    domain = 6,
    number = 1,
    title = "First Crossing",
    mechanism = "The crossing & the bounded queue",
    verb = "Carry",
    master = "The Ferryman",
    brief = {
        "My second craft, Apprentice: carrying a thought",
        "across. A coroutine is a thread of control that",
        "can stop mid-sentence and be resumed where it",
        "left off — and its four states are honest ones:",
        "suspended, running, normal, dead.",
        "",
        "First, a single crossing, reported transition by",
        "transition. Then the river's daily work: a queue",
        "of loads between the bank and the boat, bounded,",
        "with a producer who waits by yielding — never",
        "by spinning in place.",
    },
    demo = {
        {
            title = "A thought, carried across",
            lines = {
                "The producer yields its counted sequence, one",
                "value per resume. The consumer resumes it to",
                "exhaustion — and makes one last resume, the",
                "one that finds the coroutine dead, and says so.",
            },
            boxes = {
                { text = "create", sub = "a thread of control" },
                { text = "yield", sub = "the hand-off" },
                { text = "dead", sub = "the last report" },
            },
        },
        {
            title = "The bounded queue",
            lines = {
                "Source, transform, sink: three coroutines and",
                "one queue between them, bounded by QUEUE_MAX.",
                "When the queue is full the producer waits by",
                "yielding a named signal — the step counter",
                "proves no one spun.",
            },
            boxes = {
                { text = "source", sub = "yields the loads" },
                { text = "queue", sub = "bounded, kept" },
                { text = "sink", sub = "receives in order" },
            },
        },
    },
    contract = [[
QUEUE_MAX is 4.

crossing_trace(count) -> trace string
  A producer coroutine yields 1, 2, ..., count. The
  consumer resumes it to exhaustion and reports every
  transition: for each resume that yields a value v,
  "yield:<v>:suspended"; the resume on which the
  producer returns is reported "finished"; and the
  consumer then resumes once more — the resume that
  finds the producer already dead — reported "dead".
  Entries joined by ",". count 3 traces
  "yield:1:suspended,yield:2:suspended,yield:3:suspended,finished,dead";
  count 0 traces "finished,dead".

pipeline_run(items, queue_max) -> result, steps
    | nil, err
  A three-stage pipeline over coroutines — source,
  transform, sink — with the queue between source and
  transform bounded by queue_max (a whole number from
  1 to QUEUE_MAX; anything else is answered nil, err).
  The transform doubles each value. result joins the
  sink's received values by ",", in the order the
  items were given. steps counts the pipeline's
  resumes: the no-busy-wait law states steps is at
  most 6 * #items + 6, at any legal queue size. When
  the queue is full the producer is not resumed until
  the queue has room — it waits, it never spins.
]],
    starter = [[
-- First Crossing / The Ferry Queue (Domain 6, Level 1) — repair
-- Contract: crossing_trace / pipeline_run / QUEUE_MAX
QUEUE_MAX = 4

function crossing_trace(count)
  local producer = coroutine.create(function()
    for i = 1, count do coroutine.yield(i) end
  end)
  local parts = {}
  while coroutine.status(producer) ~= "dead" do
    local ok, value = coroutine.resume(producer)
    if not ok then break end
    if coroutine.status(producer) == "dead" then
      parts[#parts + 1] = "finished"
    else
      parts[#parts + 1] = "yield:" .. value .. ":suspended"
    end
  end
  -- the seam is here: the loop stops the moment the
  -- producer finishes, so the trace never carries the
  -- consumer's own last resume — the one that finds
  -- the coroutine already dead and must say so. As
  -- written, the finish is reported but the finding
  -- is not: the two are different transitions.
  return table.concat(parts, ",")
end

function pipeline_run(items, queue_max)
  if type(queue_max) ~= "number" or queue_max % 1 ~= 0
      or queue_max < 1 or queue_max > QUEUE_MAX then
    return nil, "the queue size is a whole number from one to QUEUE_MAX"
  end
  local steps = 0
  local received = {}
  local transform = coroutine.create(function()
    local value = coroutine.yield()
    while value ~= nil do
      -- the seam is here: the transform adds one
      -- instead of doubling — the sink receives a
      -- different river than the source sent
      value = coroutine.yield(value + 1)
    end
  end)
  local sink = coroutine.create(function()
    while true do
      local value = coroutine.yield()
      if value == nil then return end
      received[#received + 1] = value
    end
  end)
  steps = steps + 1
  coroutine.resume(transform)
  steps = steps + 1
  coroutine.resume(sink)
  local source = coroutine.create(function()
    for _, item in ipairs(items) do coroutine.yield(item) end
  end)
  local queue = {}
  while true do
    if #queue < queue_max
        and coroutine.status(source) ~= "dead" then
      steps = steps + 1
      local ok, item = coroutine.resume(source)
      if ok and coroutine.status(source) ~= "dead" then
        queue[#queue + 1] = item
      end
    end
    if #queue == 0
        and coroutine.status(source) == "dead" then
      break
    end
    if #queue > 0 then
      local item = table.remove(queue, 1)
      steps = steps + 1
      local _, doubled = coroutine.resume(transform, item)
      steps = steps + 1
      coroutine.resume(sink, doubled)
    end
  end
  steps = steps + 1
  coroutine.resume(sink, nil)
  return table.concat(received, ","), steps
end
]],
    provides = { "crossing_trace", "pipeline_run", "QUEUE_MAX" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "The crossing of three is reported transition by transition, ending with the resume that finds it dead.",
            run = function(env)
                return env.crossing_trace(3) == "yield:1:suspended,yield:2:suspended,yield:3:suspended,finished,dead"
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "A crossing of one yields its single value, suspended, and then is found dead.",
            run = function(env)
                return env.crossing_trace(1) == "yield:1:suspended,finished,dead"
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "The pipeline at queue size 1 delivers the doubled loads in order, inside the step bound.",
            run = function(env)
                local result, steps = env.pipeline_run({ 1, 2, 3 }, 1)
                return result == "2,4,6" and steps <= 6 * 3 + 6
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "A single load crosses the pipeline whole.",
            run = function(env)
                local result = env.pipeline_run({ 5 }, 4)
                return result == "10"
            end,
        },
        {
            id = "v5",
            kind = "validation",
            say = "An empty river delivers an empty result, at a small and stated cost.",
            run = function(env)
                local result, steps = env.pipeline_run({}, 2)
                return result == "" and steps <= 6
            end,
        },
        {
            id = "v6",
            kind = "validation",
            say = "At QUEUE_MAX itself the pipeline runs five loads through, doubled and in order.",
            run = function(env)
                if env.QUEUE_MAX ~= 4 then
                    return false
                end
                local result = env.pipeline_run({ 1, 2, 3, 4, 5 }, env.QUEUE_MAX)
                return result == "2,4,6,8,10"
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "A crossing of none is two reports only: finished, and then found dead, honestly and immediately.",
            run = function(env)
                return env.crossing_trace(0) == "finished,dead"
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "Five yields stand suspended in the trace before the dead report — none is merged, none is lost.",
            run = function(env)
                return env.crossing_trace(5)
                    == "yield:1:suspended,yield:2:suspended,"
                        .. "yield:3:suspended,yield:4:suspended,"
                        .. "yield:5:suspended,finished,dead"
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "No busy-wait: at queue size 1, eight loads cost no more than the stated linear bound in steps.",
            run = function(env)
                local _, steps = env.pipeline_run({ 1, 2, 3, 4, 5, 6, 7, 8 }, 1)
                return steps <= 6 * 8 + 6
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "Queue sizes outside the law — none, and one past QUEUE_MAX — are answered nil with the reason.",
            run = function(env)
                local r1, e1 = env.pipeline_run({ 1 }, 0)
                local r2, e2 = env.pipeline_run({ 1 }, env.QUEUE_MAX + 1)
                return r1 == nil and type(e1) == "string" and r2 == nil and type(e2) == "string"
            end,
        },
        {
            id = "a5",
            kind = "adversarial",
            say = "The pipeline keeps the river's order under a mixed load: nothing is sorted, nothing is dropped.",
            run = function(env)
                local result = env.pipeline_run({ 3, 1, 4 }, 2)
                return result == "6,2,8"
            end,
        },
        {
            id = "a6",
            kind = "adversarial",
            say = "Every load is doubled, including the ones whose doubling crosses a digit: the transform is arithmetic, not echo.",
            run = function(env)
                local result = env.pipeline_run({ 7, 25 }, 3)
                return result == "14,50"
            end,
        },
    },
    hints = {
        "The last transition is the consumer's, not the producer's: after the producer's final return, resume once more — resume itself reports the dead coroutine, and the trace names it.",
        "The transform's law is one line: what the sink receives is twice what the source sent. Read the seam's comment and set the arithmetic right.",
        "The queue's bound is kept by the driver: the source is resumed only while the queue has room, so waiting costs no steps at all.",
    },
}

-- Domain 6 entry d6l2: The Timetable / The Narrow Bridge
-- Master: The Ferryman
-- Mechanism: A cooperative scheduler; yielding across boundaries
-- Verb: Schedule

Levels[#Levels + 1] = {
    id = "d6l2",
    domain = 6,
    number = 2,
    title = "The Timetable",
    mechanism = "A cooperative scheduler & the narrow bridge",
    verb = "Schedule",
    master = "The Ferryman",
    brief = {
        "One river, many crossings, one Ferryman: that is",
        "a scheduler. Tasks are registered, and the road",
        "resumes them round-robin — each task's work sliced",
        "by a stated budget, each task's state reported",
        "honestly, and a task that fails fails in the",
        "report, never as a crash of the road.",
        "",
        "And one bridge on this river is narrow: a yield",
        "may cross some boundaries and not others. You",
        "will map exactly which, on this runtime, and",
        "fence the rest behind collect-then-yield.",
    },
    demo = {
        {
            title = "Fairness by rotation",
            lines = {
                "Registered tasks run round-robin: one resume",
                "each per round, in registration order, until",
                "every task has finished or failed. The",
                "interleaving trace is the fairness proof.",
            },
            boxes = {
                { text = "register", sub = "name and body" },
                { text = "rotate", sub = "one resume each" },
                { text = "report", sub = "honest states" },
            },
        },
        {
            title = "Failure is a report, not a crash",
            lines = {
                "A failed task's error is captured from",
                "resume's own return and recorded with its",
                "object intact. The road does not fall",
                "because one traveller did.",
            },
            boxes = {
                { text = "resume", sub = "returns the error" },
                { text = "failed", sub = "a state, recorded" },
                { text = "others", sub = "complete regardless" },
            },
        },
        {
            title = "The narrow bridge",
            lines = {
                "On this runtime a yield inside pcall and",
                "inside an iterator is legal; a yield inside",
                "a metamethod-driven loop is fenced — the",
                "values are collected first, then yielded",
                "from open ground.",
            },
            boxes = {
                { text = "pcall", sub = "legal" },
                { text = "iterator", sub = "legal" },
                { text = "metamethod", sub = "fenced: collect first" },
            },
        },
    },
    contract = [[
SLICE_MAX is 32: no task is resumed more than
SLICE_MAX times in one run; a task past its budget is
failed with "slice budget exceeded".

Scheduler.new() -> scheduler
Scheduler:add(name, fn) -> true | nil, err
  Registers a task body (a function that yields its
  values). A name already registered is refused.
Scheduler:run() -> trace string
  Round-robin in registration order, one resume per
  live task per round. Each yielded value is recorded
  "name:value"; entries joined by ",". A task that
  errors is marked failed, its error captured from
  resume's return and recorded — never propagated.
Scheduler:status(name) -> "suspended" | "dead" |
  "failed" | nil, err (an unknown name is answered
  nil, err, by name's absence)
Scheduler:error_of(name) -> the recorded error | nil
Scheduler:report() -> "name:status" entries in
  registration order, joined by ",".

bridge_report() -> the yield-boundary map for this
  runtime, exactly: "iterator:legal,metamethod:fenced,pcall:legal"
  (sites sorted by name; legal = the yield crosses,
  fenced = collect-then-yield is the road's pattern).

collect_then_yield(source_fn) -> iterator | nil, err
  The fenced pattern, as a tool: source_fn is called
  first (in whatever boundary it lives in) and returns
  an array; only then is a coroutine minted to yield
  the collected values, one per call of the returned
  iterator function. If source_fn errors or returns no
  array, the answer is nil, err — before any yield.
]],
    starter = [[
-- The Timetable / The Narrow Bridge (Domain 6, Level 2) — repair
-- Contract: Scheduler / SLICE_MAX / bridge_report /
-- collect_then_yield
SLICE_MAX = 32

Scheduler = {}
local SchedulerMT = { __index = Scheduler }

function Scheduler.new()
  local s = setmetatable({}, SchedulerMT)
  s.tasks = {}
  s.order = {}
  return s
end

function Scheduler:add(name, fn)
  if type(name) ~= "string" or name == "" then
    return nil, "a task needs a name"
  end
  if type(fn) ~= "function" then
    return nil, "a task needs a function"
  end
  if self.tasks[name] ~= nil then
    return nil, "that task is already registered"
  end
  self.order[#self.order + 1] = name
  self.tasks[name] = {
    co = coroutine.create(fn), state = "suspended",
    resumes = 0, err = nil,
  }
  return true
end

function Scheduler:run()
  local trace = {}
  while true do
    local any = false
    for _, name in ipairs(self.order) do
      local task = self.tasks[name]
      if task.state == "suspended" then
        any = true
        if task.resumes >= SLICE_MAX then
          task.state = "failed"
          task.err = "slice budget exceeded"
        else
          task.resumes = task.resumes + 1
          local ok, value = coroutine.resume(task.co)
          if not ok then
            -- the seam is here: the task's error is
            -- raised onward as the road's own crash —
            -- one poisoned task ends every crossing
            error(value)
          end
          if coroutine.status(task.co) == "dead" then
            task.state = "dead"
          elseif value ~= nil then
            trace[#trace + 1] = name .. ":" .. tostring(value)
          end
        end
      end
    end
    if not any then break end
  end
  return table.concat(trace, ",")
end

function Scheduler:status(name)
  local task = self.tasks[name]
  if task == nil then return nil, "no such task" end
  return task.state
end

function Scheduler:error_of(name)
  local task = self.tasks[name]
  if task == nil then return nil end
  return task.err
end

function Scheduler:report()
  local parts = {}
  for _, name in ipairs(self.order) do
    parts[#parts + 1] = name .. ":" .. self.tasks[name].state
  end
  return table.concat(parts, ",")
end

function bridge_report()
  -- the seam is here: the map calls the metamethod
  -- site legal, which this runtime does not allow —
  -- the bridge is fenced, and the map must say so
  return "iterator:legal,metamethod:legal,pcall:legal"
end

function collect_then_yield(source_fn)
  if type(source_fn) ~= "function" then
    return nil, "the collection needs a function"
  end
  local ok, values = pcall(source_fn)
  if not ok then return nil, tostring(values) end
  if type(values) ~= "table" then
    return nil, "the collection did not return an array"
  end
  return coroutine.wrap(function()
    for _, value in ipairs(values) do
      coroutine.yield(value)
    end
  end)
end
]],
    provides = {
        "Scheduler",
        "SLICE_MAX",
        "bridge_report",
        "collect_then_yield",
    },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "The rotation interleaves fairly: A, B, A — one resume each per round, in registration order.",
            run = function(env)
                local s = env.Scheduler.new()
                s:add("a", function()
                    coroutine.yield("a1")
                    coroutine.yield("a2")
                end)
                s:add("b", function()
                    coroutine.yield("b1")
                end)
                return s:run() == "a:a1,b:b1,a:a2"
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "Three tasks keep the stated rotation through two full rounds.",
            run = function(env)
                local s = env.Scheduler.new()
                for _, name in ipairs({ "a", "b", "c" }) do
                    s:add(name, function()
                        coroutine.yield(name .. "1")
                        coroutine.yield(name .. "2")
                    end)
                end
                return s:run() == "a:a1,b:b1,c:c1,a:a2,b:b2,c:c2"
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "After the run the report is honest: both tasks dead, in registration order.",
            run = function(env)
                local s = env.Scheduler.new()
                s:add("a", function()
                    coroutine.yield("x")
                end)
                s:add("b", function()
                    coroutine.yield("y")
                end)
                s:run()
                return s:report() == "a:dead,b:dead" and s:status("a") == "dead"
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "One poisoned task fails in the report, its error object intact, and the others complete.",
            run = function(env)
                local s = env.Scheduler.new()
                s:add("bad", function()
                    error("the rope snaps")
                end)
                s:add("good", function()
                    coroutine.yield("g1")
                    coroutine.yield("g2")
                end)
                local trace = s:run()
                local err = s:error_of("bad")
                return trace == "good:g1,good:g2"
                    and s:status("bad") == "failed"
                    and tostring(err):find("the rope snaps", 1, true) ~= nil
            end,
        },
        {
            id = "v5",
            kind = "validation",
            say = "The bridge map exists, exact and sorted: iterator and pcall legal, the metamethod site fenced.",
            run = function(env)
                return env.bridge_report() == "iterator:legal,metamethod:fenced,pcall:legal"
            end,
        },
        {
            id = "v6",
            kind = "validation",
            say = "Collect-then-yield delivers the collected values in order, one per call.",
            run = function(env)
                local it, err = env.collect_then_yield(function()
                    return { 10, 20, 30 }
                end)
                if it == nil then
                    return false
                end
                local got = {}
                for value in it do
                    got[#got + 1] = value
                end
                return table.concat(got, ",") == "10,20,30"
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "A name registered twice is refused, nil with the reason — the road keeps one task per name.",
            run = function(env)
                local s = env.Scheduler.new()
                s:add("a", function()
                    coroutine.yield("x")
                end)
                local ok, err = s:add("a", function()
                    coroutine.yield("y")
                end)
                return ok == nil and type(err) == "string"
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "An unknown name's status is answered nil, err — absence received calmly, by the house law.",
            run = function(env)
                local s = env.Scheduler.new()
                local status, err = s:status("ghost")
                return status == nil and type(err) == "string"
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "A task that yields past SLICE_MAX is failed by name — slice budget exceeded — while its neighbour completes.",
            run = function(env)
                local s = env.Scheduler.new()
                s:add("greedy", function()
                    for i = 1, 100 do
                        coroutine.yield(i)
                    end
                end)
                s:add("calm", function()
                    coroutine.yield("c1")
                end)
                s:run()
                return env.SLICE_MAX == 32
                    and s:status("greedy") == "failed"
                    and s:error_of("greedy") == "slice budget exceeded"
                    and s:status("calm") == "dead"
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "An empty scheduler runs to an empty trace and an empty report — nothing invented.",
            run = function(env)
                local s = env.Scheduler.new()
                return s:run() == "" and s:report() == ""
            end,
        },
        {
            id = "a5",
            kind = "adversarial",
            say = "A task that never yields is dead after its one resume, with no trace entry — the schedule does not fabricate its values.",
            run = function(env)
                local s = env.Scheduler.new()
                s:add("stone", function()
                    return 9
                end)
                return s:run() == "" and s:status("stone") == "dead"
            end,
        },
        {
            id = "a6",
            kind = "adversarial",
            say = "A collection that errors is answered nil, err before any yield — the fence refuses at design time, with the reason named.",
            run = function(env)
                local it, err = env.collect_then_yield(function()
                    error("the basket tears")
                end)
                return it == nil and tostring(err):find("the basket tears", 1, true) ~= nil
            end,
        },
    },
    hints = {
        "resume returns the task's error as a value: capture it, record it against the task, and walk on — the road's crash is the one thing the failure must never become.",
        "The bridge map is a statement about this runtime, not a wish: the metamethod site is fenced, and its entry in the map says so.",
        "The slice budget is checked before the resume, not after: a task at SLICE_MAX resumes is failed without another crossing.",
    },
}

-- Domain 6 entry d6l3: The Ferryman's Ledger, Closed
-- Master: The Ferryman
-- Mechanism: Death and cleanup — cancellation and teardown
-- Verb: Close

Levels[#Levels + 1] = {
    id = "d6l3",
    domain = 6,
    number = 3,
    title = "The Ledger, Closed",
    mechanism = "Death & cleanup",
    verb = "Close",
    master = "The Ferryman",
    brief = {
        "A coroutine that is never resumed again is",
        "garbage with a pulse: whatever it holds belongs",
        "to someone, and the someone is its creator. This",
        "last work of the domain gives the scheduler the",
        "ledger's closing entries — cancellation, with",
        "cleanup that runs exactly once, by explicit",
        "close and never by the collector's mercy.",
        "",
        "Cancel mid-yield. Cancel twice. Tear the whole",
        "book down with tasks in every state. The",
        "counters must be exact, or the ledger is fiction.",
    },
    demo = {
        {
            title = "Cleanup, exactly once",
            lines = {
                "A cancelled task's cleanup runs exactly",
                "once — an explicit close, proven by",
                "counters, with no __gc in the design. A",
                "second cancel is refused, and changes",
                "nothing.",
            },
            boxes = {
                { text = "cancel", sub = "the explicit close" },
                { text = "cleanup", sub = "runs once" },
                { text = "counter", sub = "the proof" },
            },
        },
        {
            title = "Teardown, in a stated order",
            lines = {
                "The scheduler's own teardown cancels all",
                "that remain, in registration order — tasks",
                "that already left, in any state, are not",
                "touched again.",
            },
            boxes = {
                { text = "every state", sub = "the adversarial book" },
                { text = "registration", sub = "the stated order" },
                { text = "closed", sub = "the ledger balances" },
            },
        },
    },
    contract = [[
FerryLedger.new() -> ledger
FerryLedger:add(name, fn, cleanup?) -> true | nil, err
  Registers a task. cleanup, when given, is a function
  that runs exactly once when the task leaves the
  ledger — by finishing, failing, cancellation, or
  teardown, whichever comes first. No cleanup is ever
  run by a metatable: the design is __gc-free, and the
  counters are the proof. A duplicate name is refused.
FerryLedger:step() -> true while any task is live
  Resumes each live task once, in registration order.
FerryLedger:run() -> trace string
  Steps to the end; each yielded value is recorded
  "name:value", entries joined by ",".
FerryLedger:cancel(name) -> true | nil, err
  Cancels a live task now: its cleanup runs, once.
  A task that has already left — finished, failed, or
  cancelled — is refused with nil, err, and its
  cleanup does not run again. An unknown name is
  refused the same way.
FerryLedger:teardown() -> names string
  Cancels every task still live, in registration
  order, and answers their names joined by "," (""
  when none remain). Idempotent: a second teardown
  cancels nothing and changes no counter.
FerryLedger:status(name) -> "suspended" | "dead" |
  "failed" | "cancelled" | nil, err
FerryLedger:cleanups(name) -> the task's cleanup
  count (0 when it named none, or is unknown).
]],
    starter = [[
-- The Ferryman's Ledger, Closed (Domain 6, Level 3) — repair
-- Contract: FerryLedger (see the level's contract)
FerryLedger = {}
local FerryLedgerMT = { __index = FerryLedger }

function FerryLedger.new()
  local l = setmetatable({}, FerryLedgerMT)
  l.tasks = {}
  l.order = {}
  return l
end

function FerryLedger:add(name, fn, cleanup)
  if type(name) ~= "string" or name == "" then
    return nil, "a task needs a name"
  end
  if type(fn) ~= "function" then
    return nil, "a task needs a function"
  end
  if self.tasks[name] ~= nil then
    return nil, "that task is already registered"
  end
  self.order[#self.order + 1] = name
  self.tasks[name] = {
    co = coroutine.create(fn), state = "suspended",
    cleanup = cleanup, cleanups = 0,
  }
  return true
end

function FerryLedger:_leave(task, state)
  task.state = state
  if task.cleanup then
    -- the seam is here: the cleanup runs on every
    -- leaving, with no guard — a task cancelled after
    -- it finished is cleaned twice, and the counter,
    -- which should be the proof, becomes the lie
    task.cleanups = task.cleanups + 1
    task.cleanup()
  end
end

function FerryLedger:step()
  local any = false
  local trace = {}
  for _, name in ipairs(self.order) do
    local task = self.tasks[name]
    if task.state == "suspended" then
      any = true
      local ok, value = coroutine.resume(task.co)
      if not ok then
        self:_leave(task, "failed")
        task.err = tostring(value)
      elseif coroutine.status(task.co) == "dead" then
        self:_leave(task, "dead")
      elseif value ~= nil then
        trace[#trace + 1] = name .. ":" .. tostring(value)
      end
    end
  end
  self._last_trace = trace
  return any
end

function FerryLedger:run()
  local parts = {}
  while true do
    local any = self:step()
    for _, entry in ipairs(self._last_trace) do
      parts[#parts + 1] = entry
    end
    if not any then break end
  end
  return table.concat(parts, ",")
end

function FerryLedger:cancel(name)
  local task = self.tasks[name]
  if task == nil then return nil, "no such task" end
  -- the seam is here: a task that already left can be
  -- cancelled again — its state rewritten, its
  -- cleanup run a second time by the unguarded door
  self:_leave(task, "cancelled")
  return true
end

function FerryLedger:teardown()
  local gone = {}
  for _, name in ipairs(self.order) do
    local task = self.tasks[name]
    if task.state == "suspended" then
      self:_leave(task, "cancelled")
      gone[#gone + 1] = name
    end
  end
  return table.concat(gone, ",")
end

function FerryLedger:status(name)
  local task = self.tasks[name]
  if task == nil then return nil, "no such task" end
  return task.state
end

function FerryLedger:cleanups(name)
  local task = self.tasks[name]
  if task == nil then return 0 end
  return task.cleanups
end
]],
    provides = { "FerryLedger" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "A run to completion cleans each finished task exactly once — the close is part of finishing.",
            run = function(env)
                local l = env.FerryLedger.new()
                local count = 0
                l:add("a", function()
                    coroutine.yield("x")
                end, function()
                    count = count + 1
                end)
                l:run()
                return count == 1 and l:cleanups("a") == 1 and l:status("a") == "dead"
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "A task cancelled before the run never crosses, and its cleanup stands at exactly one.",
            run = function(env)
                local l = env.FerryLedger.new()
                l:add("a", function()
                    coroutine.yield("x")
                end, function() end)
                l:add("b", function()
                    coroutine.yield("y")
                end)
                if l:cancel("a") ~= true then
                    return false
                end
                return l:run() == "b:y" and l:cleanups("a") == 1 and l:status("a") == "cancelled"
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "Teardown cancels what remains in registration order, and names them in that order.",
            run = function(env)
                local l = env.FerryLedger.new()
                for _, name in ipairs({ "a", "b", "c" }) do
                    l:add(name, function()
                        coroutine.yield("x")
                        coroutine.yield("y")
                    end, function() end)
                end
                return l:teardown() == "a,b,c" and l:cleanups("b") == 1
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "Cancel mid-yield: one step taken, then the close — the task yields nothing more, ever.",
            run = function(env)
                local l = env.FerryLedger.new()
                l:add("a", function()
                    coroutine.yield("first")
                    coroutine.yield("second")
                end, function() end)
                l:step()
                if l:cancel("a") ~= true then
                    return false
                end
                return l:run() == "" and l:cleanups("a") == 1
            end,
        },
        {
            id = "v5",
            kind = "validation",
            say = "The ledger's states are kept apart: dead, cancelled, and suspended stand side by side, each true.",
            run = function(env)
                local l = env.FerryLedger.new()
                l:add("done", function()
                    coroutine.yield("x")
                end)
                l:add("cut", function()
                    coroutine.yield("x")
                    coroutine.yield("y")
                end)
                l:add("waiting", function()
                    coroutine.yield("x")
                    coroutine.yield("y")
                end)
                l:cancel("cut")
                l:run()
                return l:status("done") == "dead" and l:status("cut") == "cancelled" and l:status("waiting") == "dead"
            end,
        },
        {
            id = "v6",
            kind = "validation",
            say = "Teardown with tasks in every state cancels only the living, and every cleanup counter is exact.",
            run = function(env)
                local l = env.FerryLedger.new()
                local noop = function() end
                l:add("done", function()
                    coroutine.yield("x")
                end, noop)
                l:add("bad", function()
                    error("boom")
                end, noop)
                l:add("cut", function()
                    coroutine.yield("x")
                    coroutine.yield("y")
                end, noop)
                l:add("live", function()
                    coroutine.yield("x")
                    coroutine.yield("y")
                end, noop)
                l:cancel("cut")
                l:step()
                local gone = l:teardown()
                return gone == "done,live"
                    and l:cleanups("done") == 1
                    and l:cleanups("bad") == 1
                    and l:cleanups("cut") == 1
                    and l:cleanups("live") == 1
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "Cancel twice: the second is refused by name, and the cleanup counter does not move.",
            run = function(env)
                local l = env.FerryLedger.new()
                l:add("a", function()
                    coroutine.yield("x")
                end, function() end)
                l:cancel("a")
                local ok, err = l:cancel("a")
                return ok == nil and type(err) == "string" and l:cleanups("a") == 1
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "Cancelling a name the ledger does not hold is refused calmly, nil with the reason.",
            run = function(env)
                local l = env.FerryLedger.new()
                local ok, err = l:cancel("ghost")
                return ok == nil and type(err) == "string" and l:cleanups("ghost") == 0
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "Teardown is idempotent: the second call cancels nothing, names nothing, and moves no counter.",
            run = function(env)
                local l = env.FerryLedger.new()
                l:add("a", function()
                    coroutine.yield("x")
                    coroutine.yield("y")
                end, function() end)
                l:teardown()
                return l:teardown() == "" and l:cleanups("a") == 1
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "A finished task cannot be cancelled after the fact: refused, and its one cleanup stands alone.",
            run = function(env)
                local l = env.FerryLedger.new()
                l:add("a", function()
                    coroutine.yield("x")
                end, function() end)
                l:run()
                local ok = l:cancel("a")
                return ok == nil and l:cleanups("a") == 1 and l:status("a") == "dead"
            end,
        },
        {
            id = "a5",
            kind = "adversarial",
            say = "A failed task's cleanup runs exactly once: failure is a leaving, and the ledger closes it like any other.",
            run = function(env)
                local l = env.FerryLedger.new()
                l:add("bad", function()
                    error("boom")
                end, function() end)
                l:run()
                return l:status("bad") == "failed" and l:cleanups("bad") == 1
            end,
        },
        {
            id = "a6",
            kind = "adversarial",
            say = "A duplicate registration is refused, and the first task's book is untouched by the attempt.",
            run = function(env)
                local l = env.FerryLedger.new()
                l:add("a", function()
                    coroutine.yield("x")
                end, function() end)
                local ok = l:add("a", function()
                    coroutine.yield("z")
                end)
                return ok == nil and l:run() == "a:x" and l:cleanups("a") == 1
            end,
        },
    },
    hints = {
        "One door, one guard: every leaving walks through a single close that checks a cleaned flag before it runs the cleanup — the counter can then only ever reach one.",
        "Cancel is a state question first: a task not suspended has already left, and the honest answer is a refusal, not a second closing.",
        "Teardown touches only the suspended: finished, failed, and cancelled tasks are already closed entries, and the stated order is the registration order.",
    },
}

-- ================= Domain 7 =================

Levels[#Levels + 1] = {
    id = "d7l1",
    domain = 7,
    number = 1,
    title = "Reading the Loom",
    mechanism = "Patterns & anchors",
    verb = "Read",
    master = "The Weaver",
    brief = {
        "The Weaver does not teach. She chalks patterns on",
        "the Customs House wall and lets the gorge's",
        "apprentices argue about what each one catches.",
        "Most arguments end when someone claims a pattern",
        "says what it does not — a pattern that is mostly",
        "anchored, a class that is almost a set.",
        "",
        "Settle the wall. Judge every reading by",
        "measurement, then write the house's validator:",
        "the first law every waybill on the road must",
        "answer to.",
    },
    demo = {
        {
            title = "A pattern is a claim",
            lines = {
                "A pattern claims a set of strings. The only",
                "honest test is measurement: feed it words it",
                "must take and words it must refuse, and",
                "watch what it actually does.",
            },
            boxes = {
                { text = "claim", sub = "the pattern" },
                { text = "measure", sub = "accept / refuse" },
                { text = "verdict", sub = "the span" },
            },
        },
        {
            title = "Anchor it, or it floats",
            lines = {
                "An unanchored pattern finds its match",
                "anywhere in the string and calls the string",
                "valid. A reading is judged on the WHOLE",
                "word: the match must start at the first",
                "byte and end at the last.",
            },
            boxes = {
                { text = "^", sub = "the front post" },
                { text = "$", sub = "the back post" },
                { text = "span", sub = "the whole word" },
            },
        },
    },
    contract = [[
Level 1 — Reading the Loom

Proclaim READINGS: a table of twelve readings. A reading
is { pattern = <a Lua pattern>, accept = <words the
pattern must take, whole>, refuse = <words it must NOT
take, whole> }. The wall's twelve, in this order:

   1  ^gate$            takes "gate"; refuses "gates",
                        "agate"
   2  %d+               takes "9", "42"; refuses
                        "gate 9", "gate", "" (unanchored,
                        it still does not take a word it
                        only appears inside)
   3  ^%d+$             takes "42"; refuses "42 crates",
                        "crates 42"
   4  ^[aeiou]+$        takes "aeiou", "oo"; refuses
                        "echo", ""
   5  ^[^0-9]+$         takes "gate road"; refuses
                        "gate 9", "42"
   6  a|b               takes "a|b"; refuses "a", "b"
                        (the bar is a letter here: this
                        tongue has no alternation, and the
                        reading is judged as written)
   7  ^%a+ %a+$         takes "Mill Town"; refuses
                        "Mill Town Road", "Mill"
   8  ^(%a+) %1$        takes "gate gate"; refuses
                        "gate road"
   9  ^%d%d%d%d$        takes "0042"; refuses "42",
                        "00420"
  10  ^WB/1/[OS]$       takes "WB/1/S"; refuses "WB/2/S",
                        "WB/1/X"
  11  ^[A-Za-z-]+$      takes "Far-Ford"; refuses
                        "Far Ford", "Far_Ford"
  12  ^"[^"|]*"$        takes "\"glass lamps\""; refuses
                        "\"a|b\"", "\"unclosed"

Write TWO functions:

  judge(readings) -> true | false, index
    A word is taken when the pattern's match covers the
    WHOLE word — the span starts at the first byte and
    ends at the last, whatever the pattern claims. (Judge
    by span, not by capture: a pattern with captures
    still answers by where its match begins and ends.)
    Returns true when every reading tells the truth, or
    false and the index of the first reading that lies.
    A pattern that cannot even be run is a lie, named the
    same way — judge never throws.

  validate_waybill(line) -> boolean
    The house's validator, the waybill's first law. A
    line is valid exactly when ALL of it holds:
    - at most 4096 bytes, and no NUL;
    - the header is WB/1/S or WB/1/O, at the very start;
    - then " | ", a number of exactly four digits,
      " | ", a from place, " | ", a to place, " | ";
    - a load: a count written with no leading zeros,
      1..999, then " @ ", then a weight written as plain
      decimal digits with at most one point, worth at
      least 0.0001 and under 10000;
    - then " | " and the note: double-quoted, 0..200
      characters, holding anything except a double
      quote, a bar, a NUL, or a newline — and the line
      ENDS at its closing quote.
    A place is a bare token (a letter, then letters and
    hyphens, hyphens internal, 1..16 characters) or a
    quoted name (letters — UTF-8 welcome — spaces, and
    hyphens, 1..40 characters, in double quotes).
    Nothing before the header, nothing after the note:
    the validator is anchored at both ends.
]],
    starter = [=[
-- The wall, as the last apprentice left it.
-- judge trusts a match anywhere; the validator only
-- ever looks at the front of the line.

READINGS = {
    { pattern = "^gate$", accept = { "gate" }, refuse = { "gates", "agate" } },
    { pattern = "%d+", accept = { "9", "42" }, refuse = { "gate 9", "gate", "" } },
    { pattern = "^%d+$", accept = { "42" }, refuse = { "42 crates", "crates 42" } },
    { pattern = "^[aeiou]+$", accept = { "aeiou", "oo" }, refuse = { "echo", "" } },
    { pattern = "^[^0-9]+$", accept = { "gate road" }, refuse = { "gate 9", "42" } },
    { pattern = "a|b", accept = { "a|b" }, refuse = { "a", "b" } },
    { pattern = "^%a+ %a+$", accept = { "Mill Town" }, refuse = { "Mill Town Road", "Mill" } },
    { pattern = "^(%a+) %1$", accept = { "gate gate" }, refuse = { "gate road" } },
    { pattern = "^%d%d%d%d$", accept = { "0042" }, refuse = { "42", "00420" } },
    { pattern = "^WB/1/[OS]$", accept = { "WB/1/S" }, refuse = { "WB/2/S", "WB/1/X" } },
    { pattern = "^[A-Za-z-]+$", accept = { "Far-Ford" }, refuse = { "Far Ford", "Far_Ford" } },
    { pattern = "^\"[^\"|]*\"$", accept = { "\"glass lamps\"" }, refuse = { "\"a|b\"", "\"unclosed" } },
}

function judge(readings)
    for _, r in ipairs(readings) do
        for _, w in ipairs(r.accept) do
            if not w:match(r.pattern) then
                return false
            end
        end
    end
    return true
end

function validate_waybill(line)
    if type(line) ~= "string" then
        return false
    end
    if not line:find("WB/1/[OS] | %d%d%d%d | ") then
        return false
    end
    local note = line:match("| \"(.*)\"")
    if not note then
        return false
    end
    if note:find("|", 1, true) then
        return false
    end
    return true
end
]=],
    provides = { "READINGS", "judge", "validate_waybill" },
    tests = {
        {
            id = "v1",
            run = function(s)
                return s.judge(s.READINGS) == true
            end,
        },
        {
            id = "v2",
            run = function(s)
                local copy = {}
                for i, r in ipairs(s.READINGS) do
                    copy[i] = { pattern = r.pattern, accept = r.accept, refuse = r.refuse }
                end
                copy[3] = { pattern = copy[3].pattern, accept = copy[3].accept, refuse = { "42" } }
                local ok, idx = s.judge(copy)
                return ok == false and idx == 3
            end,
        },
        {
            id = "v3",
            run = function(s)
                return s.validate_waybill(
                    'WB/1/S | 0042 | "Mill Town" | "Far Ford" | 3 @ 12.5 | "glass lamps, packed in straw"'
                ) and s.validate_waybill('WB/1/O | 0007 | Ashford | Mill | 12 @ 100 | ""') and s.validate_waybill(
                    'WB/1/S | 0512 | Far-Ford | Mill | 999 @ 9999.5 | "a"'
                )
            end,
        },
        {
            id = "v4",
            run = function(s)
                return s.validate_waybill('WB/1/S | 0017 | "São Miguel" | Ashford | 12 @ 0.75 | ""')
            end,
        },
        {
            id = "v5",
            run = function(s)
                local readings = {
                    { pattern = "a|b", accept = { "a|b" }, refuse = { "a", "b" } },
                    { pattern = "^(%a+) %1$", accept = { "gate gate" }, refuse = { "gate road" } },
                }
                return s.judge(readings) == true
            end,
        },
        {
            id = "v6",
            run = function(s)
                return s.validate_waybill('WB/1/O | 1000 | A | B | 1 @ 0.0001 | "edge"')
            end,
        },
        {
            id = "a1",
            run = function(s)
                local line = 'WB/1/S | 0042 | Ashford | Mill | 3 @ 12.5 | "x"'
                return not s.validate_waybill("Manifest: " .. line)
            end,
        },
        {
            id = "a2",
            run = function(s)
                local line = 'WB/1/S | 0042 | Ashford | Mill | 3 @ 12.5 | "x"'
                return not s.validate_waybill(line .. " (copy)")
            end,
        },
        {
            id = "a3",
            run = function(s)
                return not s.validate_waybill('WB/1/S | 0023 | Ashford | Mill | 3 @ 12.5 | "a "quoted" note"')
                    and not s.validate_waybill('WB/1/S | 0023 | "Mill "Town"" | Mill | 3 @ 12.5 | "x"')
            end,
        },
        {
            id = "a4",
            run = function(s)
                return not s.validate_waybill('WB/1/S | 0023 | Ashford | Mill | 007 @ 12.5 | "x"')
                    and not s.validate_waybill('WB/1/S | 0023 | Ashford | Mill | 1000 @ 12.5 | "x"')
            end,
        },
        {
            id = "a5",
            run = function(s)
                local readings = {
                    { pattern = "^gate$", accept = { "gate" }, refuse = { "gates" } },
                    { pattern = "[", accept = { "x" }, refuse = {} },
                }
                local ok, idx = s.judge(readings)
                return ok == false and idx == 2
            end,
        },
        {
            id = "a6",
            run = function(s)
                return not s.validate_waybill('WB/1/S | 0023 | Ashford | Mill | 3 @ 12.7.5 | "x"')
                    and not s.validate_waybill('WB/9/S | 0023 | Ashford | Mill | 3 @ 12.5 | "x"')
                    and not s.validate_waybill('WB/1/S | 0023 | Ashford | Mill | 3 @ 0 | "x"')
            end,
        },
    },
    hints = {
        "Judge by span: string.find answers where a match begins and ends, and a word is taken only when the span is the whole word — pattern anchors then become the reading's own business.",
        "A pattern that errors is a reading that lies: run every measurement under pcall and let the failure name its reading instead of escaping.",
        "Validate by walking: read the header, the delimiter, and each field off the front of what remains, and let the note's closing quote be the line's last byte.",
    },
}

Levels[#Levels + 1] = {
    id = "d7l2",
    domain = 7,
    number = 2,
    title = "The Two Looms",
    mechanism = "Captures & classes",
    verb = "Strike",
    master = "The Weaver",
    brief = {
        "Two looms stand in the Customs House. The first",
        "was built to pull the quoted fields out of a",
        "waybill, and it pulls — one long span from the",
        "first quote to the last, swallowing the whole",
        "line between. It is kept, oiled and labelled, as",
        "the house's permanent lesson in greed.",
        "",
        "Weave the second loom: extraction that takes each",
        "quoted span in its turn. Then take up the",
        "Redaction Office's stamp: the sealed words come",
        "out of a note, whole words only, in one pass.",
    },
    demo = {
        {
            title = "Greedy, kept on purpose",
            lines = {
                "The greedy loom is not hidden or fixed: it",
                "stands beside the right one, and the gate",
                "runs both. Knowing exactly how a capture",
                "fails is worth more than never seeing it.",
            },
            boxes = {
                { text = "(.*)", sub = "the swallow" },
                { text = "([^...]*)", sub = "the fence" },
                { text = "both", sub = "kept & run" },
            },
        },
        {
            title = "Whole words, one pass",
            lines = {
                "The office strikes whole words only: a word",
                "is a run of letters, and 'unlisted' inside",
                "'unlistedford' is no word at all. And it",
                "strikes once — what it writes is never",
                "read again by its own stamp.",
            },
            boxes = {
                { text = "%a+", sub = "a word" },
                { text = "lower", sub = "the judgement" },
                { text = "once", sub = "the pass" },
            },
        },
    },
    contract = [[
Level 2 — The Two Looms

Proclaim SEALED_WORDS: the Redaction Office's list,
Domain 4's loot, in this order:
  bribe, contraband, forged, midnight, smuggler,
  stowaway, untaxed, unlisted, unsealed, unweighed
The table is READ-ONLY: any write to it raises an error,
and its metatable answers to getmetatable as the string
"[sealed]" — Domain 4's discipline: the list is handed
over sealed, and it stays sealed.

Write THREE functions:

  extract_quoted_greedy(line) -> { spans }
    The kept-wrong loom, exactly as the house keeps it:
    ONE capture from the first double quote in the line
    to the last, returned as a one-element table — or
    the empty table when the line holds no quotes. This
    function is SUPPOSED to swallow; the gate runs it to
    keep the failure measured.

  extract_quoted(line) -> { spans } | nil, err
    The right loom: the contents of every quoted span in
    the line, in order — a span is a double quote, then
    anything except a double quote, a bar, or a newline,
    then a double quote. A line whose quotes do not
    close (an odd count of them) returns nil and
    "unclosed quote". A line with no quotes returns the
    empty table.

  redact_note(note) -> struck note, strike count
    Strike the note's sealed words. A word is a maximal
    run of letters (%a+); a hyphen parts two words. A
    word is struck when its LOWER-CASE form stands on
    SEALED_WORDS; the whole word is replaced by the
    marker "[sealed]", exactly, whatever its case was.
    A sealed word inside a longer word is NOT struck —
    the run is the word. The pass runs ONCE over the
    note: the marker is never re-scanned, already-struck
    text is left exactly as it stands, and the count is
    the number of words struck.
]],
    starter = [=[
-- The office's first day: the second loom was woven
-- with the first loom's shuttle, and the stamp strikes
-- at any letters that merely contain a sealed word.

local BACKING = {
    "bribe",
    "contraband",
    "forged",
    "midnight",
    "smuggler",
    "stowaway",
    "untaxed",
    "unlisted",
    "unsealed",
    "unweighed",
}

SEALED_WORDS = setmetatable({}, {
    __index = BACKING,
    __newindex = function()
        error("the sealed list is read-only", 2)
    end,
    __len = function()
        return #BACKING
    end,
    __metatable = "[sealed]",
})

function extract_quoted_greedy(line)
    local span = line:match("\"(.*)\"")
    if span == nil then
        return {}
    end
    return { span }
end

function extract_quoted(line)
    local span = line:match("\"(.*)\"")
    if span == nil then
        return {}
    end
    return { span }
end

function redact_note(note)
    local out, count = note, 0
    for _, w in ipairs(SEALED_WORDS) do
        local n
        out, n = out:gsub(w, "[sealed]")
        count = count + n
    end
    return out, count
end
]=],
    provides = { "SEALED_WORDS", "extract_quoted_greedy", "extract_quoted", "redact_note" },
    tests = {
        {
            id = "v1",
            run = function(s)
                local spans = s.extract_quoted(
                    'WB/1/S | 0042 | "Mill Town" | "Far Ford" | 3 @ 12.5 | "glass lamps, packed in straw"'
                )
                return spans
                    and #spans == 3
                    and spans[1] == "Mill Town"
                    and spans[2] == "Far Ford"
                    and spans[3] == "glass lamps, packed in straw"
            end,
        },
        {
            id = "v2",
            run = function(s)
                local spans = s.extract_quoted_greedy(
                    'WB/1/S | 0042 | "Mill Town" | "Far Ford" | 3 @ 12.5 | "glass lamps, packed in straw"'
                )
                return spans
                    and #spans == 1
                    and spans[1] == 'Mill Town" | "Far Ford" | 3 @ 12.5 | "glass lamps, packed in straw'
            end,
        },
        {
            id = "v3",
            run = function(s)
                local out, n = s.redact_note("crates of unlisted silk")
                return out == "crates of [sealed] silk" and n == 1
            end,
        },
        {
            id = "v4",
            run = function(s)
                local out, n = s.redact_note("Unlisted goods, UNLISTED twice unlisted")
                return out == "[sealed] goods, [sealed] twice [sealed]" and n == 3
            end,
        },
        {
            id = "v5",
            run = function(s)
                local none = s.extract_quoted("WB/1/O | 0007 | Ashford | Mill | 12 @ 100")
                local one = s.extract_quoted('the note reads "salt, dried" today')
                return none and #none == 0 and one and #one == 1 and one[1] == "salt, dried"
            end,
        },
        {
            id = "v6",
            run = function(s)
                local words = s.SEALED_WORDS
                if #words ~= 10 or getmetatable(words) ~= "[sealed]" then
                    return false
                end
                local proclaimed = {
                    "bribe",
                    "contraband",
                    "forged",
                    "midnight",
                    "smuggler",
                    "stowaway",
                    "untaxed",
                    "unlisted",
                    "unsealed",
                    "unweighed",
                }
                for i, w in ipairs(proclaimed) do
                    if words[i] ~= w then
                        return false
                    end
                end
                local ok = pcall(function()
                    words[1] = "x"
                end)
                return not ok and words[1] == "bribe"
            end,
        },
        {
            id = "a1",
            run = function(s)
                local out, n = s.redact_note("the unlistedford road and a contrabandist")
                return out == "the unlistedford road and a contrabandist" and n == 0
            end,
        },
        {
            id = "a2",
            run = function(s)
                local out, n = s.redact_note("silk,unlisted;contraband!")
                return out == "silk,[sealed];[sealed]!" and n == 2
            end,
        },
        {
            id = "a3",
            run = function(s)
                local spans, err = s.extract_quoted('the note reads "salt, dried today')
                return spans == nil and err == "unclosed quote"
            end,
        },
        {
            id = "a4",
            run = function(s)
                local out1, n1 = s.redact_note("[sealed] goods")
                local out2, n2 = s.redact_note("unsealed unsealed")
                return out1 == "[sealed] goods" and n1 == 0 and out2 == "[sealed] [sealed]" and n2 == 2
            end,
        },
        {
            id = "a5",
            run = function(s)
                local out, n = s.redact_note("the unlisted-goods wagon")
                return out == "the [sealed]-goods wagon" and n == 1
            end,
        },
        {
            id = "a6",
            run = function(s)
                local spans = s.extract_quoted('from "São Miguel" to "A" with "salt, dried fish"')
                local greedy = s.extract_quoted_greedy("no quotes at all")
                return spans
                    and #spans == 3
                    and spans[1] == "São Miguel"
                    and spans[2] == "A"
                    and spans[3] == "salt, dried fish"
                    and greedy
                    and #greedy == 0
            end,
        },
    },
    hints = {
        "The fence is a negated class: a span is a quote, a run of anything except a quote (or a bar, or a newline), and a quote — gmatch walks them in order.",
        "Count the quotes before you trust them: an odd count means one never closed, and that is an answer, not a span.",
        "One gsub, one function: judge each maximal letter-run by its lower-case form and return the marker or the word — the pass never reads its own writing.",
    },
}

Levels[#Levels + 1] = {
    id = "d7l3",
    domain = 7,
    number = 3,
    title = "The Printed Ledger",
    mechanism = "Formatted printing",
    verb = "Print",
    master = "The Weaver",
    brief = {
        "At the end of the day the Customs House prints",
        "its ledger: one line per waybill, columns ruled",
        "straight enough to read at a glance. The gorge's",
        "names are not all written in the road's letters —",
        "São Miguel signs her own way — and the column",
        "must fit the name as it is counted in characters,",
        "not as it happens to lie in bytes.",
        "",
        "Print it: widths measured in characters, counts",
        "and weights ruled right, and the weight written",
        "as the number itself — never a tidier fiction.",
    },
    demo = {
        {
            title = "Width is characters",
            lines = {
                "A name's width is its characters, and a",
                "character states both its ends: where it",
                "starts and where it finishes. Count bytes",
                "and the column bends around every name",
                "the road did not write.",
            },
            boxes = {
                { text = "offset", sub = "both ends" },
                { text = "chars", sub = "the width" },
                { text = "bytes", sub = "the trap" },
            },
        },
        {
            title = "The number itself",
            lines = {
                "A fixed-decimal verb writes 12.5 as 12.50:",
                "tidier, and a lie — the ledger would swear",
                "to a weight the waybill never carried. The",
                "tongue prints a float so it reads back",
                "identically; the ledger uses that print.",
            },
            boxes = {
                { text = "%.2f", sub = "the fiction" },
                { text = "print", sub = "read-back true" },
                { text = "ruled", sub = "right-aligned" },
            },
        },
    },
    contract = [[
Level 3 — The Printed Ledger

Write TWO functions:

  utf8_width(s) -> integer
    The width of s in CHARACTERS. Walk the string with
    utf8.offset, stating both ends of each character —
    the start it reports and the final byte it reports
    alongside it (the declared runtime's offset answers
    both) — and step from each character's end to the
    next character's start. Never the byte count: a
    multi-byte letter is one character.

  print_ledger(rows) -> string
    rows is an array of field tables, as the boss's
    parse returns them: { number, from, to, count,
    weight, ... } (other fields may be present and are
    not printed). Print one line per row:
      <number>  <from>  <to>  <count>  <weight>
    - columns separated by exactly two spaces;
    - from and to padded on the RIGHT with spaces to
      the widest entry in their column, width counted
      in characters by utf8_width;
    - count RIGHT-aligned in its column, as an integer;
    - weight RIGHT-aligned in its column, written as
      the number's own print — integers plainly,
      fractions exactly as the tongue prints them
      (12.5, never 12.50);
    - lines joined by "\n"; no trailing newline; no
      trailing spaces on any line; no rows prints the
      empty string.
]],
    starter = [=[
-- The ledger's first ruling: widths by character, but
-- the padding and the weight are written with the
-- formatting verbs — and the verbs count bytes and
-- invent decimals.

function utf8_width(s)
    local width = 0
    local i = 1
    while i <= #s do
        local _, final = utf8.offset(s, 0, i)
        width = width + 1
        i = (final or i) + 1
    end
    return width
end

function print_ledger(rows)
    local fw, tw, cw = 0, 0, 0
    for _, r in ipairs(rows) do
        fw = math.max(fw, utf8_width(r.from))
        tw = math.max(tw, utf8_width(r.to))
        cw = math.max(cw, #string.format("%d", r.count))
    end
    local lines = {}
    for i, r in ipairs(rows) do
        lines[i] = string.format(
            "%s  %-" .. fw .. "s  %-" .. tw .. "s  %" .. cw .. "d  %.2f",
            r.number,
            r.from,
            r.to,
            r.count,
            r.weight
        )
    end
    return table.concat(lines, "\n")
end
]=],
    provides = { "utf8_width", "print_ledger" },
    tests = {
        {
            id = "v1",
            run = function(s)
                return s.utf8_width("Far Ford") == 8 and s.utf8_width("") == 0
            end,
        },
        {
            id = "v2",
            run = function(s)
                return s.utf8_width("São Miguel") == 10 and s.utf8_width("São") == 3
            end,
        },
        {
            id = "v3",
            run = function(s)
                local rows = {
                    { number = "0042", from = "Mill Town", to = "Far Ford", count = 3, weight = 12.5 },
                    { number = "0007", from = "Ashford", to = "Mill", count = 12, weight = 100 },
                }
                return s.print_ledger(rows)
                    == "0042  Mill Town  Far Ford   3  12.5\n0007  Ashford    Mill      12   100"
            end,
        },
        {
            id = "v4",
            run = function(s)
                local rows = {
                    { number = "0042", from = "Mill Town", to = "Far Ford", count = 3, weight = 12.5 },
                    { number = "0017", from = "São Miguel", to = "Ashford", count = 12, weight = 0.75 },
                }
                return s.print_ledger(rows)
                    == "0042  Mill Town   Far Ford   3  12.5\n0017  São Miguel  Ashford   12  0.75"
            end,
        },
        {
            id = "v5",
            run = function(s)
                local rows = {
                    { number = "0007", from = "Ashford", to = "Mill", count = 12, weight = 100 },
                }
                return s.print_ledger(rows) == "0007  Ashford  Mill  12  100"
            end,
        },
        {
            id = "v6",
            run = function(s)
                return s.print_ledger({}) == ""
            end,
        },
        {
            id = "a1",
            run = function(s)
                local rows = {
                    { number = "0017", from = "São Miguel", to = "Ashford", count = 12, weight = 0.75 },
                    { number = "0042", from = "Mill Town", to = "Far Ford", count = 3, weight = 12.5 },
                }
                return s.print_ledger(rows)
                    == "0017  São Miguel  Ashford   12  0.75\n0042  Mill Town   Far Ford   3  12.5"
            end,
        },
        {
            id = "a2",
            run = function(s)
                return s.utf8_width("⚖") == 1 and s.utf8_width("Nº 9") == 4
            end,
        },
        {
            id = "a3",
            run = function(s)
                local rows = {
                    { number = "0001", from = "A", to = "B", count = 3, weight = 0.75 },
                    { number = "0002", from = "A", to = "B", count = 12, weight = 12.5 },
                }
                return s.print_ledger(rows) == "0001  A  B   3  0.75\n0002  A  B  12  12.5"
            end,
        },
        {
            id = "a4",
            run = function(s)
                local bare = {
                    { number = "0007", from = "Ashford", to = "Mill", count = 12, weight = 100 },
                }
                local dressed = {
                    {
                        number = "0007",
                        from = "Ashford",
                        to = "Mill",
                        count = 12,
                        weight = 100,
                        sealed = false,
                        note = "not printed",
                    },
                }
                return s.print_ledger(bare) == s.print_ledger(dressed)
            end,
        },
        {
            id = "a5",
            run = function(s)
                return s.utf8_width("    ") == 4 and s.utf8_width("a b") == 3
            end,
        },
        {
            id = "a6",
            run = function(s)
                local rows = {
                    { number = "0042", from = "Mill Town", to = "Far Ford", count = 3, weight = 12.5 },
                    { number = "0007", from = "Ashford", to = "Mill", count = 12, weight = 100 },
                }
                local out = s.print_ledger(rows)
                return out:sub(-1) == "0" and not out:find(" \n") and not out:find(" $")
            end,
        },
    },
    hints = {
        "utf8.offset answers twice over: the character's start and its final byte. Step from the final byte plus one and you have walked characters, not bytes.",
        "Pad by hand: a name plus enough spaces to reach the column's character width — the formatting verbs pad by bytes and will bend the column.",
        "The weight is the number's own print: tostring writes an integer plainly and a float so it reads back identically. Anything tidier is invented.",
    },
}

-- ================= Domain 8 =================

Levels[#Levels + 1] = {
    id = "d8l1",
    domain = 8,
    number = 1,
    title = "Rooms of the House",
    mechanism = "Modules & the run-once cache",
    verb = "Shelve",
    master = "The Registrar",
    brief = {
        "The Registrar keeps the guildhall, and the hall",
        "is a house of rooms: every craft keeps its tools",
        "in a module — a chunk that builds a table in",
        "private and hands the table over its own door.",
        "Nothing else crosses the threshold.",
        "",
        "Build the house's first two fittings: the",
        "keyring every door in the hall will borrow, and",
        "the shelving itself — the loader that runs a",
        "module's chunk once and only once, however",
        "many crafts come asking for it.",
    },
    demo = {
        {
            title = "A module is a table, handed over",
            lines = {
                "A module chunk keeps its working state in",
                "locals no other chunk can name, builds one",
                "table of the functions it offers, and",
                "returns the table. What is not on the table",
                "is not offered — the census is the proof.",
            },
            boxes = {
                { text = "local", sub = "the state" },
                { text = "return M", sub = "the surface" },
                { text = "census", sub = "the proof" },
            },
        },
        {
            title = "Run once, then the cache answers",
            lines = {
                "The first shelving of a name runs its",
                "chunk. Every later shelving answers from",
                "the cache — the same table, the chunk",
                "never run again, even if different text",
                "is offered under the same name.",
            },
            boxes = {
                { text = "once", sub = "the chunk runs" },
                { text = "cache", sub = "later answers" },
                { text = "same", sub = "the table itself" },
            },
        },
    },
    contract = [[
Level 1 — Rooms of the House

Proclaim TWO things: KEYRING (a module table) and
shelve (a function).

  KEYRING — the keyring module, exactly five
  functions and nothing else on its table:
    add(key)    -> boolean: hang a key. A key is a
      string of 1..24 bytes. False when the key is
      not a key, is already hung, or the ring
      already holds 64 keys.
    has(key)    -> boolean: is this key on the ring?
    count()     -> the number of keys hung.
    names()     -> a NEW array of the keys, sorted.
      The array is a copy: writing on it changes
      nothing on the ring.
    clear()     -> take every key down.
  The keys themselves live in chunk locals — the
  table carries the five functions and NO data. (The
  debug library can pick any lock in this tongue;
  privacy here is a contract kept honestly, not a
  vault — the census is what the gate judges.)

  shelve(name, source) -> module | nil, err
    The house's loader, require's own law:
    - name is a string, source is module text.
    - The chunk runs in a FRESH ROOM: the base
      names (assert, error, ipairs, next, pairs,
      pcall, select, tonumber, tostring, type,
      xpcall, getmetatable, setmetatable, rawget,
      rawset, rawequal, rawlen), fresh copies of the
      string, table, math, utf8 and coroutine
      libraries, and shelve itself, so a module may
      shelve the modules it needs. Nothing else is
      in the room — no load, no os, no io.
    - The chunk must return a table; anything else
      is refused: nil and a reason.
    - A name is shelved ONCE: later shelvings of
      the same name return the cached table without
      running any chunk, whatever text is offered.
    - A chunk that fails — syntax or a run error —
      is refused, nil and the error, and the name
      is NOT cached: a mended text may be shelved
      after it.
    - A shelving that reaches its own name again,
      directly or through other modules, is a
      cycle: refuse it, nil and an error that NAMES
      the cycle in order, "a -> b -> a".
    - A global a chunk writes lands in its own
      room. It is never seen in this chunk's room,
      nor in any other module's.
]],
    starter = [=[
-- The guildhall's first fittings, as the last
-- tenant left them: the keyring keeps its keys in
-- the open, on the table itself, and the shelving
-- runs a chunk in the house's own room, every
-- time it is asked.

KEYRING = { keys = {} }

function KEYRING.add(key)
    if type(key) ~= "string" then
        return false
    end
    KEYRING.keys[key] = true
    return true
end

function KEYRING.has(key)
    return KEYRING.keys[key] == true
end

function KEYRING.count()
    local n = 0
    for _ in pairs(KEYRING.keys) do
        n = n + 1
    end
    return n
end

function KEYRING.names()
    local out = {}
    for k in pairs(KEYRING.keys) do
        out[#out + 1] = k
    end
    return out
end

function KEYRING.clear()
    KEYRING.keys = {}
end

function shelve(name, source)
    local chunk, err = load(source, name, "t", _ENV)
    if not chunk then
        return nil, err
    end
    local ok, result = pcall(chunk)
    if not ok then
        return nil, result
    end
    return result
end
]=],
    provides = { "KEYRING", "shelve" },
    tests = {
        {
            id = "v1",
            run = function(s)
                local k = s.KEYRING
                if k.count() ~= 0 or k.has("ash") then
                    return false
                end
                if not k.add("ash") or not k.add("birch") then
                    return false
                end
                return k.count() == 2 and k.has("ash") and k.has("birch") and not k.has("cedar")
            end,
        },
        {
            id = "v2",
            run = function(s)
                local k = s.KEYRING
                k.clear()
                k.add("willow")
                k.add("ash")
                k.add("elm")
                local names = k.names()
                if #names ~= 3 or names[1] ~= "ash" or names[2] ~= "elm" or names[3] ~= "willow" then
                    return false
                end
                names[1] = "forged"
                local again = k.names()
                return again[1] == "ash" and not k.has("forged")
            end,
        },
        {
            id = "v3",
            run = function(s)
                local first = s.shelve("tally", "runs = (runs or 0) + 1 return { runs = runs }")
                if type(first) ~= "table" or first.runs ~= 1 then
                    return false
                end
                local second = s.shelve("tally", "return { runs = 99 }")
                return second == first and second.runs == 1
            end,
        },
        {
            id = "v4",
            run = function(s)
                local outer = s.shelve(
                    "outer",
                    'local inner = shelve("inner", "return { wood = \\"oak\\" }") return { inner = inner }'
                )
                return type(outer) == "table" and type(outer.inner) == "table" and outer.inner.wood == "oak"
            end,
        },
        {
            id = "v5",
            run = function(s)
                local bee = 'local _, err = shelve("ay", "return {}") return { err = err }'
                local ay = 'local b = shelve("bee", [==[' .. bee .. "]==]) return { b = b }"
                local m = s.shelve("ay", ay)
                return type(m) == "table"
                    and type(m.b) == "table"
                    and type(m.b.err) == "string"
                    and m.b.err:find("ay %-> bee %-> ay", 1, false) ~= nil
            end,
        },
        {
            id = "v6",
            run = function(s)
                local k = s.KEYRING
                k.clear()
                if k.count() ~= 0 or #k.names() ~= 0 then
                    return false
                end
                return k.add("ash") and k.count() == 1 and k.has("ash")
            end,
        },
        {
            id = "a1",
            run = function(s)
                local want = { add = true, clear = true, count = true, has = true, names = true }
                local n = 0
                for key, value in pairs(s.KEYRING) do
                    n = n + 1
                    if not want[key] or type(value) ~= "function" then
                        return false
                    end
                end
                return n == 5
            end,
        },
        {
            id = "a2",
            run = function(s)
                local k = s.KEYRING
                k.clear()
                if k.add(5) or k.add("") or k.add(("x"):rep(25)) then
                    return false
                end
                if k.count() ~= 0 then
                    return false
                end
                for i = 1, 64 do
                    if not k.add("key" .. i) then
                        return false
                    end
                end
                if k.add("key65") or k.count() ~= 64 then
                    return false
                end
                if k.add("key1") then
                    return false
                end
                k.clear()
                return k.count() == 0
            end,
        },
        {
            id = "a3",
            run = function(s)
                local m = s.shelve("selfish", 'local _, err = shelve("selfish", "return {}") return { err = err }')
                return type(m) == "table"
                    and type(m.err) == "string"
                    and m.err:find("selfish %-> selfish", 1, false) ~= nil
            end,
        },
        {
            id = "a4",
            run = function(s)
                local bad, err = s.shelve("fragile", 'error("boom")')
                if bad ~= nil or type(err) ~= "string" or not err:find("boom", 1, true) then
                    return false
                end
                local good = s.shelve("fragile", "return { mended = true }")
                if type(good) ~= "table" or good.mended ~= true then
                    return false
                end
                local five, ferr = s.shelve("five", "return 5")
                return five == nil and type(ferr) == "string"
            end,
        },
        {
            id = "a5",
            run = function(s)
                local m1 = s.shelve("leaky", "stray = 1 return {}")
                if type(m1) ~= "table" or s.stray ~= nil then
                    return false
                end
                local m2 = s.shelve("peeking", "return { seen = stray }")
                return type(m2) == "table" and m2.seen == nil
            end,
        },
        {
            id = "a6",
            run = function(s)
                local m, err = s.shelve("broken", "retur {}")
                return m == nil and type(err) == "string" and err:find("broken", 1, true) ~= nil
            end,
        },
    },
    hints = {
        "Build the module the dialect's way: state and helpers in chunk locals, the five functions on one local table, and the table proclaimed at the end — the census then has nothing extra to find.",
        "The cache is a table of its own, name to module, consulted before any load: a name already answered never runs a chunk again, whatever text arrives with it.",
        "Keep a stack of the names being shelved: when a name arrives that is already on the stack, the cycle is the stack from that name down, with the name repeated at the end.",
    },
}

Levels[#Levels + 1] = {
    id = "d8l2",
    domain = 8,
    number = 2,
    title = "Borrowed Rooms",
    mechanism = "Environments & the whitelist",
    verb = "Lend",
    master = "The Registrar",
    brief = {
        "A guest in the guildhall works in a borrowed",
        "room: an environment built for it, holding",
        "exactly the keys the house chose to lend — and",
        "nothing the house did not. What is not in the",
        "room cannot be reached from inside it, by any",
        "path, direct or crooked.",
        "",
        "Build the lending itself: the shelf of what",
        "may be lent, the room built from a list of",
        "grants, the census that proves a room's",
        "contents, and the door a guest chunk runs",
        "through — bounded, so a guest that will not",
        "stop is stopped.",
    },
    demo = {
        {
            title = "Absence is the lock",
            lines = {
                "A borrowed room does not hide os behind a",
                "refusal: os is simply not there. The guest",
                "that reaches for it closes its hand on",
                "nothing, and every indirect path — a",
                "library's field, a metatable — ends the",
                "same way, because there is nothing to find.",
            },
            boxes = {
                { text = "grant", sub = "the keys lent" },
                { text = "absence", sub = "the lock" },
                { text = "census", sub = "the proof" },
            },
        },
        {
            title = "The shelf is the whole law",
            lines = {
                "A grant can only name what stands on the",
                "house's shelf. Ask for a key the shelf does",
                "not hold — the loader itself, the outer",
                "libraries — and the lending is refused by",
                "name before any room is built.",
            },
            boxes = {
                { text = "shelf", sub = "what may be lent" },
                { text = "refuse", sub = "by name" },
                { text = "copy", sub = "libraries lent whole-cloth" },
            },
        },
    },
    contract = [[
Level 2 — Borrowed Rooms

Proclaim FOUR things: SHELF, make_room, census,
run_guest.

  SHELF — the shelf of lendable names, an array,
  exactly these sixteen, in this order:
    assert, coroutine, error, ipairs, math, next,
    pairs, pcall, select, string, table, tonumber,
    tostring, type, utf8, xpcall
  Nothing else may be lent. In particular the shelf
  holds no load, no load_bounded and no shelve: a
  borrowed room is for working in, not for loading
  further rooms of its own.

  make_room(grants) -> room | nil, err
    grants is an array of names. Every name must
    stand on the shelf; the first that does not
    refuses the whole lending: nil and an error
    naming it. The room is a FRESH table holding
    exactly the granted names: base names as they
    are, libraries as fresh copies — a guest that
    writes on its copy of a library has written on
    its own copy, and the house's shelf is unmarked
    for the next room. Repeated grants lend once.

  census(room) -> { names }
    The room's keys as strings, sorted — the proof
    of what a room holds, before and after a guest
    has worked in it.

  run_guest(source, room) -> true, value | false, err
    The door: run the guest text as a chunk named
    "guest", in text mode, IN THE ROOM GIVEN —
    under a step budget of the loader's own,
    GUEST_STEP_MAX = 50000 counted steps. Success
    returns true and the chunk's first return.
    Failure returns false and the reason: a syntax
    error naming the chunk and its line, a run
    error carried whole, or the budget's own word
    when the guest would not stop — and after any
    failure the door still works for the next
    guest. A global the guest writes lands in its
    room and nowhere else.
]],
    starter = [=[
-- The lending office, as the last clerk left it:
-- every guest is handed the house's own room, the
-- shelf is whatever a guest asks for, and the
-- door has no bound on it at all.

SHELF = { "assert", "error", "os", "io", "load" }

function make_room(grants)
    return _ENV
end

function census(room)
    local out = {}
    for k in pairs(room) do
        out[#out + 1] = tostring(k)
    end
    return out
end

function run_guest(source, room)
    local chunk, err = load(source, "guest", "t", room)
    if not chunk then
        return false, err
    end
    local ok, value = pcall(chunk)
    if not ok then
        return false, value
    end
    return true, value
end
]=],
    provides = { "SHELF", "make_room", "census", "run_guest" },
    tests = {
        {
            id = "v1",
            run = function(s)
                local room, err = s.make_room({ "string", "math" })
                if type(room) ~= "table" then
                    return false
                end
                local c = s.census(room)
                if #c ~= 2 or c[1] ~= "math" or c[2] ~= "string" then
                    return false
                end
                local empty = s.make_room({})
                local ce = s.census(empty)
                return type(empty) == "table" and #ce == 0
            end,
        },
        {
            id = "v2",
            run = function(s)
                local room = s.make_room({ "string" })
                local ok, value = s.run_guest('return string.upper("ash")', room)
                return ok == true and value == "ASH"
            end,
        },
        {
            id = "v3",
            run = function(s)
                local room = s.make_room({ "tostring" })
                local ok, value = s.run_guest("tally = 41 return tally + 1", room)
                if ok ~= true or value ~= 42 then
                    return false
                end
                if s.tally ~= nil then
                    return false
                end
                local c = s.census(room)
                return #c == 2 and c[1] == "tally" and c[2] == "tostring"
            end,
        },
        {
            id = "v4",
            run = function(s)
                local room1 = s.make_room({ "string" })
                local ok1 = s.run_guest('string.upper = function() return "forged" end return true', room1)
                if not ok1 then
                    return false
                end
                local room2 = s.make_room({ "string" })
                local ok2, value = s.run_guest('return string.upper("ash")', room2)
                return ok2 == true and value == "ASH"
            end,
        },
        {
            id = "v5",
            run = function(s)
                local room = s.make_room({ "utf8", "assert", "math", "math" })
                local c = s.census(room)
                return #c == 3 and c[1] == "assert" and c[2] == "math" and c[3] == "utf8"
            end,
        },
        {
            id = "v6",
            run = function(s)
                local want = {
                    "assert",
                    "coroutine",
                    "error",
                    "ipairs",
                    "math",
                    "next",
                    "pairs",
                    "pcall",
                    "select",
                    "string",
                    "table",
                    "tonumber",
                    "tostring",
                    "type",
                    "utf8",
                    "xpcall",
                }
                if #s.SHELF ~= #want then
                    return false
                end
                for i, name in ipairs(want) do
                    if s.SHELF[i] ~= name then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "a1",
            run = function(s)
                local room, err = s.make_room({ "os" })
                if room ~= nil or type(err) ~= "string" or not err:find("os", 1, true) then
                    return false
                end
                local room2, err2 = s.make_room({ "load" })
                if room2 ~= nil or type(err2) ~= "string" then
                    return false
                end
                local room3, err3 = s.make_room({ "string", 5 })
                return room3 == nil and type(err3) == "string"
            end,
        },
        {
            id = "a2",
            run = function(s)
                local room = s.make_room({
                    "assert",
                    "coroutine",
                    "error",
                    "ipairs",
                    "math",
                    "next",
                    "pairs",
                    "pcall",
                    "select",
                    "string",
                    "table",
                    "tonumber",
                    "tostring",
                    "type",
                    "utf8",
                    "xpcall",
                })
                local ok1, v1 = s.run_guest("return os", room)
                local ok2, v2 = s.run_guest("return load", room)
                local ok3, v3 = s.run_guest("return io", room)
                return ok1 == true and v1 == nil and ok2 == true and v2 == nil and ok3 == true and v3 == nil
            end,
        },
        {
            id = "a3",
            run = function(s)
                local room = s.make_room({ "pcall", "tostring" })
                local ok, err = s.run_guest('os.execute("echo borrowed")', room)
                return ok == false and type(err) == "string" and err:find("os", 1, true) ~= nil
            end,
        },
        {
            id = "a4",
            run = function(s)
                local room = s.make_room({ "string" })
                local heavy = "local n = 0 for i = 1, 60000 do n = n + i end return n"
                local ok, err = s.run_guest(heavy, room)
                if ok ~= false or type(err) ~= "string" or not err:find("STEP_BUDGET", 1, true) then
                    return false
                end
                local ok2, value = s.run_guest('return string.lower("ASH")', room)
                if ok2 ~= true or value ~= "ash" then
                    return false
                end
                local ok3, err3 = s.run_guest("while true do end", room)
                return ok3 == false and type(err3) == "string" and err3:find("STEP_BUDGET", 1, true) ~= nil
            end,
        },
        {
            id = "a5",
            run = function(s)
                local room = s.make_room({})
                local ok, err = s.run_guest("retur 1", room)
                return ok == false and type(err) == "string" and err:find("guest", 1, true) ~= nil
            end,
        },
        {
            id = "a6",
            run = function(s)
                local room = s.make_room({ "getmetatable" })
                if room ~= nil then
                    return false
                end
                local room2 = s.make_room({ "pairs" })
                local ok, err = s.run_guest("return getmetatable(print)", room2)
                if ok ~= false or type(err) ~= "string" or not err:find("getmetatable", 1, true) then
                    return false
                end
                local ok2 = s.run_guest("kept = true return true", room2)
                local room3 = s.make_room({ "pairs" })
                local ok3, seen = s.run_guest("return kept", room3)
                return ok2 == true and ok3 == true and seen == nil
            end,
        },
    },
    hints = {
        "Build the room from the shelf and nothing else: walk the grants, refuse the first name the shelf does not hold, and copy each library before it is lent — a copy lent is a copy the guest may mark.",
        "The census is a sort, not a search: gather the room's keys as strings and sort them, and the room's contents are proved at a glance, before and after.",
        "Run the guest through the house's bounded load, never the raw one: the budget is the loader's own, so a guest that would not stop is refused at this door and spends nothing of the gate's.",
    },
}

Levels[#Levels + 1] = {
    id = "d8l3",
    domain = 8,
    number = 3,
    title = "The Customs of Loading",
    mechanism = "Loading discipline & the crossing",
    verb = "Declare",
    master = "The Registrar",
    brief = {
        "Every load in the hall now declares itself:",
        "the mode, the room, and the name it will be",
        "judged under — at the call site, where a",
        "reader can see all three. The house's",
        "manifests are loaded by that law, into a room",
        "with nothing in it at all, and judged against",
        "their schema before a word is believed.",
        "",
        "Then the crossing: the Old Tongue is changing",
        "under the road, and in its next age a chunk",
        "must proclaim every global it uses. Write the",
        "audit that reads a manifest and declares its",
        "globals for it — the new age's first entry.",
    },
    demo = {
        {
            title = "Mode, room, name — declared",
            lines = {
                "A privileged verb is not hidden; it is",
                "declared. Text mode, so no binary chunk",
                "rides in unexamined. A room chosen for",
                "this load and no other. A chunkname, so",
                "an error names the text that made it.",
            },
            boxes = {
                { text = '"t"', sub = "the mode" },
                { text = "room", sub = "chosen per load" },
                { text = "name", sub = "errors answer to it" },
            },
        },
        {
            title = "The empty room judges best",
            lines = {
                "A manifest needs no tools: it declares",
                "fields, and that is all. Load it into a",
                "room holding nothing, and a manifest that",
                "reaches for more has confessed itself",
                "before the schema is even read.",
            },
            boxes = {
                { text = "{}", sub = "the room" },
                { text = "schema", sub = "the judgement" },
                { text = "refuse", sub = "by field's name" },
            },
        },
    },
    contract = [[
Level 3 — The Customs of Loading

Proclaim TWO functions: load_config, declare_globals.

  load_config(text) -> manifest | nil, err
    Load the manifest text by the customs' law:
    the house's bounded load, chunkname "config",
    text mode, a room that holds NOTHING, and a
    budget of CONFIG_STEP_MAX = 50000 steps.
    - The chunk declares fields and returns
      nothing; a chunk that returns a value is
      refused.
    - The schema is exactly three fields:
        name — a string of 1..40 bytes
        days — an integer of 1..31 (a float that
               merely holds a whole value is not
               an integer: the crossing's lesson,
               learned early)
        toll — a number of 0..1000
      A field of the wrong shape refuses the
      manifest, naming the field. Any FURTHER
      field refuses it too, naming that field:
      the schema is the whole of the law.
    - Syntax and run errors refuse the manifest
      with the error carried whole — the syntax
      error names "config" and its line.
    Success returns a fresh table holding exactly
    { name = ..., days = ..., toll = ... }.

  declare_globals(source) -> { names }
    The crossing's audit. Read the chunk under the
    house's line discipline — one statement to a
    line, comments standing on their own lines —
    and return the sorted names of the globals the
    chunk's own top level ASSIGNS: a name written
    at a line's start, followed by "=". Counted:
    a plain assignment, and a function declared
    without "local". Not counted: a name declared
    with "local" anywhere in the chunk (its later
    assignments are the local's own business), a
    field write (a name followed by "."), a
    comparison ("==" is not an assignment), and
    anything on a comment line. Each name once,
    sorted — the proclamation the next age asks
    for, made mechanically.
]],
    starter = [=[
-- The customs desk, as the last clerk left it:
-- manifests are loaded into the house's own room
-- with the raw verb and believed as they stand,
-- and the audit counts every name a line carries,
-- locals, fields and all.

function load_config(text)
    local chunk, err = load(text, "config", "t", _ENV)
    if not chunk then
        return nil, err
    end
    local ok, rerr = pcall(chunk)
    if not ok then
        return nil, rerr
    end
    return { name = name, days = days, toll = toll }
end

function declare_globals(source)
    local found = {}
    for name in source:gmatch("([%a_][%w_]*)%s*=") do
        found[name] = true
    end
    local out = {}
    for k in pairs(found) do
        out[#out + 1] = k
    end
    table.sort(out)
    return out
end
]=],
    provides = { "load_config", "declare_globals" },
    tests = {
        {
            id = "v1",
            run = function(s)
                local m = s.load_config('name = "Ashford"\ndays = 7\ntoll = 12.5')
                return type(m) == "table" and m.name == "Ashford" and m.days == 7 and m.toll == 12.5
            end,
        },
        {
            id = "v2",
            run = function(s)
                local m1 = s.load_config('name = "A"\ndays = 1\ntoll = 0')
                local m2 = s.load_config('name = "Mill Town"\ndays = 31\ntoll = 1000')
                return type(m1) == "table"
                    and m1.days == 1
                    and m1.toll == 0
                    and type(m2) == "table"
                    and m2.days == 31
                    and m2.toll == 1000
            end,
        },
        {
            id = "v3",
            run = function(s)
                local got = s.declare_globals("cart = {}\ndays = 7\ncart = nil\napple = 1")
                return #got == 3 and got[1] == "apple" and got[2] == "cart" and got[3] == "days"
            end,
        },
        {
            id = "v4",
            run = function(s)
                local got = s.declare_globals("zebra = 1\nzebra = 2\nmango = 3")
                return #got == 2 and got[1] == "mango" and got[2] == "zebra"
            end,
        },
        {
            id = "v5",
            run = function(s)
                local got = s.declare_globals("local function helper() end\nfunction greet() end\nlocal stamp = 1")
                return #got == 1 and got[1] == "greet"
            end,
        },
        {
            id = "v6",
            run = function(s)
                local m = s.load_config('name = "Ashford"\ndays = 7\ntoll = 12.5')
                if type(m) ~= "table" then
                    return false
                end
                local n = 0
                for _ in pairs(m) do
                    n = n + 1
                end
                return n == 3
            end,
        },
        {
            id = "a1",
            run = function(s)
                local m, err = s.load_config('os.execute("echo borrowed")\nname = "A"\ndays = 1\ntoll = 1')
                return m == nil and type(err) == "string" and err:find("os", 1, true) ~= nil
            end,
        },
        {
            id = "a2",
            run = function(s)
                local m, err = s.load_config('name = "A"\ndays = 1\ntoll = 1\nreturn function() end')
                return m == nil and type(err) == "string" and err:find("returns", 1, true) ~= nil
            end,
        },
        {
            id = "a3",
            run = function(s)
                local m, err = s.load_config('name = "A"\ndays = = 7\ntoll = 1')
                return m == nil
                    and type(err) == "string"
                    and err:find("config", 1, true) ~= nil
                    and err:find(":2:", 1, true) ~= nil
            end,
        },
        {
            id = "a4",
            run = function(s)
                local m1, e1 = s.load_config('name = "A"\ndays = 32\ntoll = 1')
                local m2, e2 = s.load_config('name = "A"\ndays = 7.5\ntoll = 1')
                local m3, e3 = s.load_config("name = 42\ndays = 7\ntoll = 1")
                local m4, e4 = s.load_config('name = "A"\ndays = 7\ntoll = -1')
                return m1 == nil
                    and type(e1) == "string"
                    and e1:find("days", 1, true) ~= nil
                    and m2 == nil
                    and type(e2) == "string"
                    and e2:find("days", 1, true) ~= nil
                    and m3 == nil
                    and type(e3) == "string"
                    and e3:find("name", 1, true) ~= nil
                    and m4 == nil
                    and type(e4) == "string"
                    and e4:find("toll", 1, true) ~= nil
            end,
        },
        {
            id = "a5",
            run = function(s)
                local src =
                    'local total = 0\ntotal = 5\ncart.total = 9\n-- manifest = "x"\nstamp = 1\nif total == 5 then end'
                local got = s.declare_globals(src)
                return #got == 1 and got[1] == "stamp"
            end,
        },
        {
            id = "a6",
            run = function(s)
                local m1, e1 = s.load_config('name = "A"\ndays = 7\ntoll = 1\ncrew = 2')
                if m1 ~= nil or type(e1) ~= "string" or not e1:find("crew", 1, true) then
                    return false
                end
                local m2, e2 = s.load_config("while true do end")
                return m2 == nil and type(e2) == "string" and e2:find("STEP_BUDGET", 1, true) ~= nil
            end,
        },
    },
    hints = {
        "Load the manifest into a room that holds nothing at all, through the bounded load with the chunkname declared: an empty room makes a reaching manifest confess before the schema is read.",
        "Judge the schema field by field and refuse by the field's name — and walk the room afterwards for any field the schema does not list, for the schema is the whole of the law.",
        "Audit line by line, not pattern by pattern: remember the chunk's locals as you walk, and let a line offer a global only when its first name is followed by a single '='.",
    },
}

for _, level in ipairs(require("domain9")) do
    Levels[#Levels + 1] = level
end

for _, level in ipairs(require("domain10")) do
    Levels[#Levels + 1] = level
end

for _, level in ipairs(require("domain11")) do
    Levels[#Levels + 1] = level
end

for _, level in ipairs(require("trackg1")) do
    Levels[#Levels + 1] = level
end

return Levels
