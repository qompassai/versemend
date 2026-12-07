-- The Registrar's three commissions. The five curriculum levels are
-- grouped as channels: the written grammar and its reader; the fenced
-- pantry; the dry store with its migrations. The Dry Ledger is
-- exercised in both acts of the boss.
local Levels = {}

Levels[1] = {
    id = "d10l1",
    domain = 10,
    number = 1,
    title = "The Written Guest",
    mechanism = "Serialization with a contract",
    verb = "Write",
    brief = {
        "The Guest Ledger's records must survive the road:",
        "a table becomes text by a stated grammar, or the",
        "rain reads it instead. Write the grammar's writer",
        "and its reader. Keys are sorted before emission,",
        "or the output is weather.",
    },
    demo = {
        {
            title = "Sorted keys",
            lines = { "The same table, built in any order, writes the same text." },
            boxes = { { text = "m2:...", sub = "one text" } },
        },
        {
            title = "Refused by name",
            lines = { "A function in a record is refused by its nature, never dropped in silence." },
            boxes = { { text = "nil, err", sub = "named refusal" } },
        },
    },
    contract = [[
write(value) -> text | nil, err
read(text) -> value | nil, err

The grammar (no whitespace anywhere):
  nil -> "n"          true -> "T"          false -> "F"
  integer -> "i" digits ";"
  float -> "r" tostring(value) ";"   (nan and inf are refused)
  string -> "s" bytecount ":" bytes
  table -> "m" paircount ":" (written-key written-value) x count
Table keys are written as values and sorted by their written
form before emission, so insertion order never shows. A table
key itself is refused. Functions, threads, and userdata are
refused by name: nil, "unwritable: <type>". A cycle is refused:
nil, "unwritable: cycle". Depth past 32 is refused likewise.
read is the grammar's strict reader: it recounts a table's
pairs (the count is evidence, not truth), refuses truncated
text, trailing bytes, unknown letters, and depth past 32, each
as nil, "unreadable: <reason>". Input past 65536 bytes refused.
]],
    starter = [[
function write(value)
    return tostring(value)
end
function read(text)
    return nil, "unreadable: not written"
end
]],
    provides = { "write", "read" },
    tests = {},
    hints = {
        "Write the grammar as a walk: one function for a value, calling itself for a table's pairs.",
        "Sort a table's pairs by the written form of their keys — write keys first, then order pairs by that text.",
        "The reader carries an index and a depth. Every refusal names its reason; a count is recounted, not believed.",
    },
}
Levels[1].tests = {
    {
        id = "v1",
        run = function(s)
            local rec = { name = "Ama", days = 3, paid = true, note = "late; rain: heavy" }
            local text, err = s.write(rec)
            if type(text) ~= "string" then
                return false
            end
            local back = s.read(text)
            return type(back) == "table"
                and back.name == "Ama"
                and back.days == 3
                and back.paid == true
                and back.note == "late; rain: heavy"
                and err == nil
        end,
    },
    {
        id = "v2",
        run = function(s)
            local a = {}
            a.zeta = 1
            a.alpha = "x"
            a.mid = { 10, 20 }
            local b = {}
            b.mid = { 10, 20 }
            b.alpha = "x"
            b.zeta = 1
            local ta, tb = s.write(a), s.write(b)
            return ta ~= nil and ta == tb
        end,
    },
    {
        id = "v3",
        run = function(s)
            local values = { 0, -17, 4096, 2.5, -0.75, "", "a;b:c", true, false }
            for _, v in ipairs(values) do
                local text = s.write(v)
                if type(text) ~= "string" then
                    return false
                end
                local back = s.read(text)
                if back ~= v then
                    return false
                end
            end
            local nested = { outer = { inner = { 1, 2, 3 } }, flag = false }
            local back = s.read(s.write(nested))
            return type(back) == "table" and back.outer.inner[3] == 3 and back.flag == false
        end,
    },
    {
        id = "v4",
        run = function(s)
            local text = s.write({ [2] = "two", [10] = "ten", [1] = "one" })
            local back = type(text) == "string" and s.read(text)
            return type(back) == "table" and back[1] == "one" and back[2] == "two" and back[10] == "ten"
        end,
    },
    {
        id = "a1",
        run = function(s)
            local v1, e1 = s.write({ f = print })
            local v2, e2 = s.write({ t = coroutine.create(function() end) })
            return v1 == nil
                and type(e1) == "string"
                and e1:find("function", 1, true) ~= nil
                and v2 == nil
                and type(e2) == "string"
                and e2:find("thread", 1, true) ~= nil
        end,
    },
    {
        id = "a2",
        run = function(s)
            local cyc = { name = "loop" }
            cyc.self = cyc
            local v, e = s.write(cyc)
            return v == nil and type(e) == "string" and e:find("cycle", 1, true) ~= nil
        end,
    },
    {
        id = "a3",
        run = function(s)
            local good = s.write({ name = "Ama", days = 3 })
            if type(good) ~= "string" then
                return false
            end
            local cut = good:sub(1, #good - 2)
            local v1, e1 = s.read(cut)
            local v2, e2 = s.read(good .. "junk")
            local v3, e3 = s.read("q7;")
            return v1 == nil
                and type(e1) == "string"
                and v2 == nil
                and type(e2) == "string"
                and v3 == nil
                and type(e3) == "string"
        end,
    },
    {
        id = "a4",
        run = function(s)
            -- The written count lies: three pairs promised, two delivered.
            local v, e = s.read("m3:s1:ai1;s1:bi2;")
            if v ~= nil or type(e) ~= "string" then
                return false
            end
            -- A float wearing an integer's letter.
            local v2, e2 = s.read("i2.5;")
            return v2 == nil and type(e2) == "string"
        end,
    },
}

Levels[2] = {
    id = "d10l2",
    domain = 10,
    number = 2,
    title = "The Sealed Pantry",
    mechanism = "Data as code, fenced",
    verb = "Seal",
    brief = {
        "The road's pantry book is kept as Lua tables in Lua",
        "syntax — a legitimate format, when the loading is",
        "fenced. Load the manifest in an empty room, then let",
        "the schema do the believing. A loaded config is a",
        "program until the schema says otherwise.",
    },
    demo = {
        {
            title = "The empty room",
            lines = { "The chunk runs holding nothing at all; what it returns is all it can say." },
            boxes = { { text = "load_bounded", sub = "the fence" } },
        },
        {
            title = "Nature at the door",
            lines = { "Seven is a count. Seven and a half is weather wearing a count's coat." },
            boxes = { { text = "integer", sub = "the nature check" } },
        },
    },
    contract = [[
load_ledger(text) -> table | nil, err

The pantry manifest is a Lua chunk returning one table:
  return { name = "Ama", days = 7, toll = 2 }
Load it through load_bounded into a room that holds nothing,
with the chunkname "ledger" declared and a step budget of
10000. Then walk this schema, which is the whole of the law:
  name: string, required, 1..40 bytes
  days: integer, required, 0..365
  toll: integer, required, 0..1000
  note: string, optional, at most 200 bytes
Any other field is refused by its name. A value of the wrong
nature — a float where an integer is contracted, a string
where a count belongs — is refused by the field's name. A
chunk that does not return a table, does not load, or does
not end is refused. Every refusal is nil, err; err is a
string naming the field or the failure.
]],
    starter = [[
function load_ledger(text)
    local ok, doc = load_bounded(text, "ledger", {}, 10000)
    if not ok then return nil, doc end
    return doc
end
]],
    provides = { "load_ledger" },
    tests = {},
    hints = {
        "The room holds nothing: pass a fresh empty table to the bounded load, every call.",
        "Judge the schema field by field, refuse by the field's name — then walk for fields the schema does not list.",
        "Nature is checked with math.type: an integer is not a number that happens to be whole.",
    },
}
Levels[2].tests = {
    {
        id = "v1",
        run = function(s)
            local doc, err = s.load_ledger('return { name = "Ama", days = 7, toll = 2 }')
            return type(doc) == "table" and doc.name == "Ama" and doc.days == 7 and doc.toll == 2 and err == nil
        end,
    },
    {
        id = "v2",
        run = function(s)
            local doc = s.load_ledger('return { name = "Bryn", days = 0, toll = 0, note = "paid in advance" }')
            return type(doc) == "table" and doc.note == "paid in advance" and doc.days == 0
        end,
    },
    {
        id = "v3",
        run = function(s)
            local v1, e1 = s.load_ledger('return { name = "Ama", days = 7.5, toll = 2 }')
            local v2, e2 = s.load_ledger('return { name = "Ama", days = "7", toll = 2 }')
            local v3, e3 = s.load_ledger("return { name = 42, days = 7, toll = 2 }")
            return v1 == nil
                and e1:find("days", 1, true) ~= nil
                and v2 == nil
                and e2:find("days", 1, true) ~= nil
                and v3 == nil
                and e3:find("name", 1, true) ~= nil
        end,
    },
    {
        id = "v4",
        run = function(s)
            local v1, e1 = s.load_ledger('return { name = "Ama", days = 7 }')
            local v2, e2 = s.load_ledger('return { name = "Ama", days = 7, toll = -1 }')
            local v3, e3 = s.load_ledger('return { name = "Ama", days = 7, toll = 2, crew = 3 }')
            return v1 == nil
                and e1:find("toll", 1, true) ~= nil
                and v2 == nil
                and e2:find("toll", 1, true) ~= nil
                and v3 == nil
                and e3:find("crew", 1, true) ~= nil
        end,
    },
    {
        id = "a1",
        run = function(s)
            local v, e = s.load_ledger('return { name = os.getenv("HOME"), days = 7, toll = 2 }')
            return v == nil and type(e) == "string"
        end,
    },
    {
        id = "a2",
        run = function(s)
            local v, e = s.load_ledger("while true do end return { name = 'A', days = 1, toll = 1 }")
            return v == nil and type(e) == "string" and e:find("STEP_BUDGET", 1, true) ~= nil
        end,
    },
    {
        id = "a3",
        run = function(s)
            local v1, e1 = s.load_ledger("return 42")
            local v2, e2 = s.load_ledger("this is not lua")
            local v3 = s.load_ledger('leak = 1 return { name = "A", days = 1, toll = 1 }')
            -- A chunk may write its own room; what matters is that
            -- the NEXT call's room is fresh and holds nothing.
            local doc = s.load_ledger("return { name = leak, days = 1, toll = 1 }")
            return v1 == nil
                and type(e1) == "string"
                and v2 == nil
                and type(e2) == "string"
                and v3 ~= nil
                and doc == nil
        end,
    },
    {
        id = "a4",
        run = function(s)
            local v1, e1 = s.load_ledger('return { name = "Ama", days = 7, toll = 2, note = 9 }')
            local v2, e2 = s.load_ledger('return { name = "", days = 7, toll = 2 }')
            return v1 == nil and e1:find("note", 1, true) ~= nil and v2 == nil and e2:find("name", 1, true) ~= nil
        end,
    },
}

Levels[3] = {
    id = "d10l3",
    domain = 10,
    number = 3,
    title = "The Dry Store",
    mechanism = "Staged writes and migrations",
    verb = "Keep",
    brief = {
        "A guest-night book, kept dry: writes that must not",
        "tear are staged — written to a sibling, then renamed",
        "over the old. Old books are migrated one named step",
        "at a time. A book from the future is refused, with",
        "dignity. The store speaks to a filesystem it is given.",
    },
    demo = {
        {
            title = "The sibling page",
            lines = { "The new page is written beside the old; the rename is the one honest moment." },
            boxes = { { text = ".stage", sub = "then rename" } },
        },
        {
            title = "One named step",
            lines = { "Version one becomes two by one migration, two becomes three by another. No leaps." },
            boxes = { { text = "1 -> 2 -> 3", sub = "migrations" } },
        },
    },
    contract = [[
store_save(fs, name, doc) -> true | nil, err
store_load(fs, name) -> doc | nil, err

fs is a table of three functions, the store's whole world:
  fs.read(name) -> text | nil, err
  fs.write(name, text) -> true | nil, err
  fs.rename(old, new) -> true | nil, err
Any missing or non-function member refuses: nil, "fs".

A document is a guest-night book:
  current (version 3): { version = 3, guest = string 1..40,
    days = integer 0..365, toll = integer 0..1000,
    paid = boolean }
  version 2: { version = 2, guest, nights, toll }
  version 1: { version = 1, guest, nights }
On the page a book is the line "DRYLEDGER" then the written
grammar of The Written Guest (Domain 10's first commission:
sorted keys, counted pairs). A page past 4096 bytes is
refused: nil, "too large".

store_save accepts only a current-version book, whole and
valid. It writes the page to name .. ".stage" first; only a
written stage is renamed over name. If either step fails,
the error is returned and the book at name is untouched.
store_load reads name (a staging page is never a book),
parses and validates the page, then migrates older books
one named step at a time — 1 -> 2 adds toll = 0; 2 -> 3
renames nights to days and adds paid = false — and returns
the current book. A version outside 1..3 is refused:
nil, "version". A torn or lying page is refused, never
mended in silence.
]],
    starter = [[
function store_save(fs, name, doc)
    return fs.write(name, "DRYLEDGER\n")
end
function store_load(fs, name)
    return nil, "no book"
end
]],
    provides = { "store_save", "store_load" },
    tests = {},
    hints = {
        "Validate the book before any page is written; a refused book must leave the store exactly as it stood.",
        "Write to the sibling, rename over the name — and let a failure at either step speak for itself, untouched.",
        "Migrations are named one-step functions, applied in order; a future version is a refusal, not a puzzle.",
    },
}

local function memory_fs(files)
    local fs = { files = files or {} }
    function fs.read(name)
        local text = fs.files[name]
        if text == nil then
            return nil, "no file"
        end
        return text
    end
    function fs.write(name, text)
        fs.files[name] = text
        return true
    end
    function fs.rename(old, new)
        if fs.files[old] == nil then
            return nil, "no stage"
        end
        fs.files[new] = fs.files[old]
        fs.files[old] = nil
        return true
    end
    return fs
end

Levels[3].tests = {
    {
        id = "v1",
        run = function(s)
            local fs = memory_fs()
            local doc = { version = 3, guest = "Ama", days = 3, toll = 2, paid = true }
            if s.store_save(fs, "book", doc) ~= true then
                return false
            end
            local back = s.store_load(fs, "book")
            return type(back) == "table"
                and back.version == 3
                and back.guest == "Ama"
                and back.days == 3
                and back.toll == 2
                and back.paid == true
        end,
    },
    {
        id = "v2",
        run = function(s)
            local fs = memory_fs()
            local first = { version = 3, guest = "Ama", days = 3, toll = 2, paid = false }
            local second = { version = 3, guest = "Bryn", days = 1, toll = 9, paid = true }
            s.store_save(fs, "book", first)
            s.store_save(fs, "book", second)
            local back = s.store_load(fs, "book")
            return type(back) == "table" and back.guest == "Bryn" and back.days == 1 and fs.files["book.stage"] == nil
        end,
    },
    {
        id = "v3",
        run = function(s)
            local fs = memory_fs({
                old = "DRYLEDGER\nm3:s5:guests3:Amas6:nightsi3;s7:versioni1;",
            })
            local back = s.store_load(fs, "old")
            return type(back) == "table"
                and back.version == 3
                and back.guest == "Ama"
                and back.days == 3
                and back.toll == 0
                and back.paid == false
                and back.nights == nil
        end,
    },
    {
        id = "v4",
        run = function(s)
            local fs = memory_fs({
                mid = "DRYLEDGER\nm4:s4:tolli5;s5:guests4:Bryns6:nightsi2;s7:versioni2;",
            })
            local back = s.store_load(fs, "mid")
            return type(back) == "table"
                and back.version == 3
                and back.days == 2
                and back.toll == 5
                and back.paid == false
        end,
    },
    {
        id = "a1",
        run = function(s)
            local fs = memory_fs()
            local good = { version = 3, guest = "Ama", days = 3, toll = 2, paid = true }
            s.store_save(fs, "book", good)
            -- A torn write: the pen dies halfway across the page.
            local real_write = fs.write
            fs.write = function(name, text)
                fs.files[name] = text:sub(1, 10)
                return nil, "pen died"
            end
            local ok, err = s.store_save(fs, "book", { version = 3, guest = "Cy", days = 1, toll = 1, paid = false })
            fs.write = real_write
            if ok ~= nil or type(err) ~= "string" then
                return false
            end
            local back = s.store_load(fs, "book")
            return type(back) == "table" and back.guest == "Ama"
        end,
    },
    {
        id = "a2",
        run = function(s)
            local fs = memory_fs()
            local good = { version = 3, guest = "Ama", days = 3, toll = 2, paid = true }
            s.store_save(fs, "book", good)
            fs.rename = function()
                return nil, "the shelf is stuck"
            end
            local ok, err = s.store_save(fs, "book", { version = 3, guest = "Cy", days = 1, toll = 1, paid = false })
            if ok ~= nil or type(err) ~= "string" then
                return false
            end
            local back = s.store_load(fs, "book")
            return type(back) == "table" and back.guest == "Ama" and back.days == 3
        end,
    },
    {
        id = "a3",
        run = function(s)
            local fs = memory_fs({
                future = "DRYLEDGER\nm5:s4:daysi1;s4:paidFs4:tolli0;s5:guests2:Cys7:versioni9;",
                torn = "DRYLEDGER\nm5:s4:daysi2;s4:paidT",
                lying = "DRYLEDGER\nm9:s4:daysi2;s4:paidTs4:tolli5;s5:guests4:Bryns7:versioni3;",
            })
            local v1, e1 = s.store_load(fs, "future")
            local v2, e2 = s.store_load(fs, "torn")
            local v3, e3 = s.store_load(fs, "lying")
            local v4, e4 = s.store_load(fs, "absent")
            return v1 == nil
                and e1:find("version", 1, true) ~= nil
                and v2 == nil
                and type(e2) == "string"
                and v3 == nil
                and type(e3) == "string"
                and v4 == nil
                and type(e4) == "string"
        end,
    },
    {
        id = "a4",
        run = function(s)
            local fs = memory_fs()
            local big = { version = 3, guest = string.rep("A", 41), days = 1, toll = 1, paid = false }
            local ok1, e1 = s.store_save(fs, "book", big)
            local float = { version = 3, guest = "Ama", days = 1.5, toll = 1, paid = false }
            local ok2, e2 = s.store_save(fs, "book", float)
            local ok3, e3 = s.store_save({}, "book", { version = 3, guest = "A", days = 1, toll = 1, paid = false })
            local huge = {
                version = 3,
                guest = string.rep("B", 40),
                days = 1,
                toll = 1,
                paid = false,
                note = string.rep("x", 5000),
            }
            local ok4 = s.store_save(fs, "book", huge)
            return ok1 == nil
                and type(e1) == "string"
                and ok2 == nil
                and type(e2) == "string"
                and ok3 == nil
                and e3 == "fs"
                and ok4 == nil
                and fs.files["book"] == nil
        end,
    },
}

for _, level in ipairs(Levels) do
    for _, test in ipairs(level.tests) do
        test.kind = test.id:sub(1, 1) == "v" and "validation" or "adversarial"
        test.say = "The Registrar asks for the page, the count, and the seal: " .. test.id
    end
end
return Levels
