-- The Dry Ledger: repair a book restored through an open door,
-- then build the Ledger entire.
local Boss = {
    id = "d10boss",
    domain = 10,
    title = "The Dry Ledger",
    master = "The Registrar",
    loot = "The Dry Ledger",
    brief = {
        "The rain has been at the road's books. One keeper",
        "restores them through a door that was never shut,",
        "and believes whatever the page declares. Repair the",
        "restoring, then build the Ledger: the road's whole",
        "persistence craft, as one library with one surface.",
    },
    demo = {
        {
            title = "The door does not change",
            lines = { "The room was a different room; the door is the same door. Fence, schema, version." },
            boxes = { { text = "fenced", sub = "every load" }, { text = "refused", sub = "by name" } },
        },
        {
            title = "Last good state",
            lines = { "A torn page is weather. The book beneath it is the state, and it opens dry." },
            boxes = { { text = "staged", sub = "then renamed" }, { text = "migrated", sub = "one step" } },
        },
    },
    codex = {
        title = "Keep it dry.",
        lines = {
            "A table becomes text by a stated grammar, keys sorted.",
            "Input is believed only after the schema has walked it.",
            "Writes are staged and renamed; versions migrate one step.",
        },
    },
    acts = {},
}
Boss.acts[1] = {
    id = "d10boss-act1",
    title = "The Book in the Rain",
    contract = [[
restore(text) -> doc | nil, err

Repair the draft. The draft restores a guest-night book from
data-as-code text through one shared room, and returns
whatever the chunk declares: no schema, no nature check, no
version law, and yesterday's chunk still living in the room
today. The repaired restore:
  * loads through load_bounded into a FRESH empty room on
    every call, chunkname "restore", step budget 10000;
  * validates the book against the pantry schema's law, one
    document shape for every version: the fields of its own
    version only (version 1: guest, nights; version 2 adds
    toll; version 3: guest, days, toll, paid), natures exact
    (integers are integers), ranges as in the commissions;
  * migrates older books one named step at a time to the
    current version 3 and returns the current book;
  * refuses a version outside 1..3 with nil, "version", and
    every other failure as nil, err with err a string.
]],
    starter = [[
local room = {}
function restore(text)
    local ok, doc = load_bounded(text, "restore", room, 10000)
    if not ok or type(doc) ~= "table" then return nil, "unreadable" end
    return doc
end
]],
    provides = { "restore" },
    tests = {
        {
            id = "v1",
            run = function(s)
                local doc = s.restore('return { version = 3, guest = "Ama", days = 3, toll = 2, paid = true }')
                return type(doc) == "table"
                    and doc.version == 3
                    and doc.guest == "Ama"
                    and doc.days == 3
                    and doc.paid == true
            end,
        },
        {
            id = "v2",
            run = function(s)
                local doc = s.restore('return { version = 1, guest = "Ama", nights = 3 }')
                return type(doc) == "table"
                    and doc.version == 3
                    and doc.days == 3
                    and doc.toll == 0
                    and doc.paid == false
                    and doc.nights == nil
            end,
        },
        {
            id = "v3",
            run = function(s)
                local doc = s.restore('return { version = 2, guest = "Bryn", nights = 2, toll = 5 }')
                return type(doc) == "table"
                    and doc.version == 3
                    and doc.days == 2
                    and doc.toll == 5
                    and doc.paid == false
            end,
        },
        {
            id = "v4",
            run = function(s)
                local doc, err = s.restore('return { version = 3, guest = "Cy", days = 0, toll = 0, paid = false }')
                return type(doc) == "table" and doc.days == 0 and err == nil
            end,
        },
        {
            id = "a1",
            run = function(s)
                local v, e =
                    s.restore('return { version = 3, guest = os.getenv("HOME"), days = 1, toll = 1, paid = false }')
                return v == nil and type(e) == "string"
            end,
        },
        {
            id = "a2",
            run = function(s)
                local v1, e1 = s.restore('return { version = 3, guest = "Ama", days = 1.5, toll = 1, paid = false }')
                local v2, e2 = s.restore('return { version = 3, guest = "Ama", days = 1, toll = 1, paid = "yes" }')
                return v1 == nil and e1:find("days", 1, true) ~= nil and v2 == nil and e2:find("paid", 1, true) ~= nil
            end,
        },
        {
            id = "a3",
            run = function(s)
                local v, e = s.restore('return { version = 9, guest = "Cy", days = 1, toll = 0, paid = false }')
                return v == nil and e == "version"
            end,
        },
        {
            id = "a4",
            run = function(s)
                -- Yesterday's chunk must not live in today's room.
                local first =
                    s.restore('stash = { version = 3, guest = "Eve", days = 9, toll = 9, paid = true } return stash')
                if type(first) ~= "table" then
                    return false
                end
                local v, e = s.restore("return stash")
                return v == nil and type(e) == "string"
            end,
        },
    },
    hints = {
        "A fresh empty room on every call — a room kept between calls is a door kept open.",
        "Validate the fields of the book's own version, then migrate one named step at a time.",
        "A version from the future is refused with its own word: version.",
    },
}
Boss.acts[2] = {
    id = "d10boss-act2",
    title = "The Dry Ledger",
    contract = [[
Ledger -> a table with four functions:
  Ledger.write(value) -> text | nil, err
  Ledger.read(text) -> value | nil, err
  Ledger.save(fs, name, doc) -> true | nil, err
  Ledger.load(fs, name) -> doc | nil, err

Build the road's persistence library entire, under the laws
of the three commissions, as one surface:
  * write/read are The Written Guest's grammar (sorted keys,
    counted pairs recounted, refusals by name, cycles and
    unwritable natures refused, depth and size bounded);
  * save/load are The Dry Store's discipline over the given
    fs (fs.read / fs.write / fs.rename, each -> value or
    nil, err): the page is "DRYLEDGER" then the grammar; a
    page past 4096 bytes is refused; writes are staged to
    name .. ".stage" and renamed over name, a failure at
    either step leaving the old book untouched; load parses,
    validates, and migrates 1 -> 2 -> 3 by named steps,
    refusing versions outside 1..3 with nil, "version";
  * a document is the guest-night book of the commissions:
    version 3 { guest, days, toll, paid }, version 2
    { guest, nights, toll }, version 1 { guest, nights },
    natures exact and ranges kept, no field beyond its
    version's own.
Nothing persists except through this surface's discipline.
]],
    starter = [[
Ledger = {}
function Ledger.write(value) return nil, "unwritten" end
function Ledger.read(text) return nil, "unreadable" end
function Ledger.save(fs, name, doc) return nil, "unkept" end
function Ledger.load(fs, name) return nil, "unkept" end
]],
    provides = { "Ledger" },
    tests = {},
    hints = {
        "One library, one surface: the commissions' three crafts, sharing one grammar and one schema walk.",
        "The store's fs is the whole world — no member, no service: refuse it as fs.",
        "Migrations are named steps in a table, applied in order; the future is a refusal.",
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

Boss.acts[2].tests = {
    {
        id = "v1",
        run = function(s)
            local L = s.Ledger
            if type(L) ~= "table" then
                return false
            end
            local rec = { name = "Ama", days = 3, paid = true, tags = { "rain", "road" } }
            local back = L.read(L.write(rec))
            return type(back) == "table" and back.name == "Ama" and back.tags[2] == "road" and back.paid == true
        end,
    },
    {
        id = "v2",
        run = function(s)
            local fs = memory_fs()
            local doc = { version = 3, guest = "Ama", days = 3, toll = 2, paid = true }
            if s.Ledger.save(fs, "book", doc) ~= true then
                return false
            end
            local back = s.Ledger.load(fs, "book")
            return type(back) == "table" and back.guest == "Ama" and back.days == 3 and back.paid == true
        end,
    },
    {
        id = "v3",
        run = function(s)
            local fs = memory_fs({
                old = "DRYLEDGER\nm3:s5:guests3:Amas6:nightsi3;s7:versioni1;",
                mid = "DRYLEDGER\nm4:s4:tolli5;s5:guests4:Bryns6:nightsi2;s7:versioni2;",
            })
            local a = s.Ledger.load(fs, "old")
            local b = s.Ledger.load(fs, "mid")
            return type(a) == "table"
                and a.version == 3
                and a.days == 3
                and a.toll == 0
                and type(b) == "table"
                and b.version == 3
                and b.days == 2
                and b.toll == 5
                and b.paid == false
        end,
    },
    {
        id = "v4",
        run = function(s)
            local a = {}
            a.zeta = 1
            a.alpha = "x"
            local b = {}
            b.alpha = "x"
            b.zeta = 1
            local fs = memory_fs()
            local doc = { version = 3, guest = "Ama", days = 3, toll = 2, paid = false }
            return s.Ledger.write(a) == s.Ledger.write(b) and s.Ledger.save(fs, "book", doc) == true
        end,
    },
    {
        id = "a1",
        run = function(s)
            local fs = memory_fs()
            local good = { version = 3, guest = "Ama", days = 3, toll = 2, paid = true }
            s.Ledger.save(fs, "book", good)
            local real_write = fs.write
            fs.write = function(name, text)
                fs.files[name] = text:sub(1, 8)
                return nil, "pen died"
            end
            local ok, err = s.Ledger.save(fs, "book", { version = 3, guest = "Cy", days = 1, toll = 1, paid = false })
            fs.write = real_write
            if ok ~= nil or type(err) ~= "string" then
                return false
            end
            fs.rename = function()
                return nil, "stuck"
            end
            local ok2 = s.Ledger.save(fs, "book", { version = 3, guest = "Cy", days = 1, toll = 1, paid = false })
            if ok2 ~= nil then
                return false
            end
            local back = s.Ledger.load(fs, "book")
            return type(back) == "table" and back.guest == "Ama"
        end,
    },
    {
        id = "a2",
        run = function(s)
            local fs = memory_fs({
                future = "DRYLEDGER\nm5:s4:daysi1;s4:paidFs4:tolli0;s5:guests2:Cys7:versioni9;",
                torn = "DRYLEDGER\nm5:s4:daysi2;s4:paidT",
            })
            local v1, e1 = s.Ledger.load(fs, "future")
            local v2, e2 = s.Ledger.load(fs, "torn")
            return v1 == nil and e1 == "version" and v2 == nil and type(e2) == "string"
        end,
    },
    {
        id = "a3",
        run = function(s)
            local cyc = {}
            cyc.self = cyc
            local v1, e1 = s.Ledger.write(cyc)
            local v2, e2 = s.Ledger.write({ f = print })
            local v3, e3 = s.Ledger.read("m9:s1:ai1;")
            return v1 == nil
                and e1:find("cycle", 1, true) ~= nil
                and v2 == nil
                and e2:find("function", 1, true) ~= nil
                and v3 == nil
                and type(e3) == "string"
        end,
    },
    {
        id = "a4",
        run = function(s)
            local fs = memory_fs()
            local float = { version = 3, guest = "Ama", days = 1.5, toll = 1, paid = false }
            local ok1, e1 = s.Ledger.save(fs, "book", float)
            local ok2, e2 = s.Ledger.save(fs, "book", { version = 2, guest = "Ama", nights = 1, toll = 1 })
            local ok3, e3 = s.Ledger.save(nil, "book", { version = 3, guest = "A", days = 1, toll = 1, paid = false })
            return ok1 == nil
                and type(e1) == "string"
                and ok2 == nil
                and type(e2) == "string"
                and ok3 == nil
                and e3 == "fs"
                and fs.files["book"] == nil
        end,
    },
}

for _, act in ipairs(Boss.acts) do
    for _, test in ipairs(act.tests) do
        test.kind = test.id:sub(1, 1) == "v" and "validation" or "adversarial"
        test.say = "The Registrar asks for the page, the count, and the seal: " .. test.id
    end
end
return Boss
