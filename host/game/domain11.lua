-- Domain 11 — Garbage collection & performance, kept by the
-- Gardener. Three commissions: the census of the living
-- (reachability, read off the collector's own panel), the
-- garden of departing guests (weak tables, and the ephemeron
-- subtlety), and the lean kitchen (allocation discipline,
-- measured by the counting harness). The finalizers' lesson
-- — nets under the wire — is carried by the boss, where it
-- belongs: a repair, not a reading.
local Levels = {}

local function big_table()
    local t = {}
    for i = 1, 3000 do
        t["key" .. i] = "value" .. i
    end
    return t
end

local function settled_count()
    collectgarbage("collect")
    collectgarbage("collect")
    return collectgarbage("count")
end

Levels[#Levels + 1] = {
    id = "d11l1",
    domain = 11,
    number = 1,
    title = "The Census of the Living",
    mechanism = "Reachability",
    verb = "Count",
    brief = {
        "The Gardener's first lesson is a walk through the guildhall",
        "with a tally stick. Everything in the hall is alive exactly",
        "as long as something that matters can still reach it; the",
        "moment nothing can, it is the collector's, whether or not",
        "the collector has come by yet. Reachability is life.",
        "",
        "collectgarbage is an instrument panel, not a steering",
        "wheel. This commission builds the panel's proper reader:",
        "a census that settles the hall, reads the count, lets",
        "one phase of work happen, settles, and reads again —",
        "so the curve it reports is the work's, not the weather's.",
    },
    demo = {
        {
            title = "The panel, read twice",
            lines = {
                "A count read once is weather. The same count read",
                "after a settle, on both sides of one phase of work,",
                "is a measurement: the difference belongs to the",
                "phase, and to nothing else.",
            },
            boxes = {
                { text = "count → 812.4 KB", sub = "before the settle: weather" },
                { text = "count → 204.1 KB", sub = "after: the hall, as it stands" },
            },
        },
        {
            title = "What a phase kept",
            lines = {
                "The census holds each phase's return until the last",
                "reading. What a phase kept is what the panel shows;",
                "what it merely touched is gone by the second settle,",
                "and the curve says so.",
            },
            boxes = {
                { text = "kept = last − base", sub = "in KB, named as such" },
            },
        },
    },
    contract = [[
census(phases) -> report | nil, err

phases is an array of 1 to 16 phase functions; anything
else is refused: nil, "phases". The census settles the
panel — two full collections — reads the base in KB,
then runs each phase in order, settling and reading
after each. A phase's return value is kept by the census
until the last reading: what the phases kept is what the
panel shows. If a phase raises, the census settles and
returns nil, "phase": the error is a value, never raised.

report = { base = kb, marks = { kb, ... }, kept = kb }
with one mark per phase and kept = marks[#marks] - base.
A curve names its runtime in the writing that cites it:
a curve read on one Lua does not describe another.
]],
    starter = [[
-- The Gardener's apprentice draft: it runs the phases and
-- reads the panel once, at the end. One reading is weather:
-- it cannot say what any phase kept, because the hall it
-- reads still holds everything the phases dropped.
function census(phases)
    if type(phases) ~= "table" or #phases < 1 or #phases > 16 then
        return nil, "phases"
    end
    for i = 1, #phases do
        if type(phases[i]) ~= "function" then
            return nil, "phases"
        end
    end
    for i = 1, #phases do
        phases[i]()
    end
    local now = collectgarbage("count")
    return { base = now, marks = { now }, kept = 0 }
end
]],
    provides = { "census" },
    tests = {},
    hints = {
        'Settle before you read: collectgarbage("collect"), twice, so the panel shows the hall as it stands and not as it was left.',
        "Keep each phase's return in a table of your own until the last reading — the census measures what the phases kept, so the census must keep it.",
        'A phase that raises is a value, not a crash: pcall it, settle, and answer nil, "phase".',
    },
}

Levels[#Levels].tests = {
    {
        id = "v1",
        run = function(s)
            local report = s.census({
                function()
                    return big_table()
                end,
            })
            return type(report) == "table" and #report.marks == 1 and report.kept > 100
        end,
    },
    {
        id = "v2",
        run = function(s)
            local report = s.census({
                function()
                    local dropped = big_table()
                    return nil
                end,
            })
            return type(report) == "table" and report.kept < 40
        end,
    },
    {
        id = "v3",
        run = function(s)
            local report = s.census({
                function()
                    return big_table()
                end,
                function()
                    return nil
                end,
            })
            return type(report) == "table"
                and #report.marks == 2
                and report.marks[1] > report.base + 100
                and report.marks[2] >= report.marks[1] - 2
        end,
    },
    {
        id = "v4",
        run = function(s)
            local report, err = s.census({})
            return report == nil and err == "phases"
        end,
    },
    {
        id = "a1",
        run = function(s)
            local r1, e1 = s.census("not phases")
            local r2, e2 = s.census({ 42 })
            return r1 == nil and e1 == "phases" and r2 == nil and e2 == "phases"
        end,
    },
    {
        id = "a2",
        run = function(s)
            local report, err = s.census({
                function()
                    error("the phase falls")
                end,
            })
            return report == nil and err == "phase"
        end,
    },
    {
        id = "a3",
        run = function(s)
            local phases = {}
            for i = 1, 17 do
                phases[i] = function() end
            end
            local report, err = s.census(phases)
            return report == nil and err == "phases"
        end,
    },
    {
        id = "a4",
        run = function(s)
            local first = s.census({
                function()
                    return big_table()
                end,
            })
            local second = s.census({
                function()
                    return nil
                end,
            })
            return first ~= second and first.marks ~= second.marks and first.kept > 100 and second.kept < 40
        end,
    },
}

Levels[#Levels + 1] = {
    id = "d11l2",
    domain = 11,
    number = 2,
    title = "The Garden of Departing Guests",
    mechanism = "Weak tables",
    verb = "Tend",
    brief = {
        "The Gardener keeps three grounds. The registry, where a",
        "guest's name is written in ink: a kept guest never",
        "departs. The grounds, where a lodged guest stays exactly",
        "as long as someone outside the grounds still holds them",
        "— and not one collection longer. And the bench, where a",
        "guest sits under a token: he lives exactly as long as",
        "the token is held elsewhere.",
        "",
        "The bench is the subtle ground. A guest who clutches his",
        "own token does not keep himself alive: the bench is an",
        "ephemeron, and a value kept alive only by its own key",
        "dies with the key. And the garden's oldest accident is",
        "the guest who vanishes mid-use because the only hand",
        "holding him was the cache's — hold what you find.",
    },
    demo = {
        {
            title = "Three grounds",
            lines = {
                "The registry holds strongly, the grounds weakly by",
                "value, the bench weakly by key. Same garden, three",
                "different promises about who decides a departure.",
            },
            boxes = {
                { text = "keep → never departs", sub = "the registry" },
                { text = "lodge → departs unheld", sub = "the grounds" },
                { text = "bench → departs with its token", sub = "the ephemeron" },
            },
        },
        {
            title = "Hold what you find",
            lines = {
                "garden_find hands you the guest. From that moment",
                "he is yours to hold: keep the reference for the",
                "whole of the use, or the next collection may take",
                "him mid-sentence.",
            },
            boxes = {
                { text = "local guest = garden_find(g, name)", sub = "held for the duration of use" },
            },
        },
    },
    contract = [[
garden_new() -> garden

garden_keep(garden, name, guest)   -> true | nil, err
garden_lodge(garden, name, guest)  -> true | nil, err
garden_bench(garden, token, guest) -> true | nil, err
garden_find(garden, name)          -> guest | nil
garden_bench_find(garden, token)   -> guest | nil

name is a string of 1 to 40 bytes; a guest is a table;
a token is a table. A wrong nature is refused by its
field: nil, "garden" / "name" / "guest" / "token".
A kept guest never departs. A lodged guest stays while
anything outside the grounds holds it, and departs when
the collector passes and nothing does. A benched guest
lives exactly as long as its token is held elsewhere:
the bench is an ephemeron — a guest who holds only his
own token does not keep himself alive. garden_find
looks in the registry first, then the grounds. Keeping
or lodging a name again replaces the earlier guest.
]],
    starter = [[
-- The Gardener's apprentice draft: one strong room for
-- everyone. Nothing can depart from it — which is the
-- whole defect: a garden that never lets go is a hoard
-- with better manners, and its bench keeps a guest alive
-- by his own token, which no ephemeron permits.
function garden_new()
    return { registry = {}, grounds = {}, bench = {} }
end

local function admit(garden, where, key, guest)
    if type(garden) ~= "table" or type(garden[where]) ~= "table" then
        return nil, "garden"
    end
    garden[where][key] = guest
    return true
end

function garden_keep(garden, name, guest)
    return admit(garden, "registry", name, guest)
end

function garden_lodge(garden, name, guest)
    return admit(garden, "grounds", name, guest)
end

function garden_bench(garden, token, guest)
    return admit(garden, "bench", token, guest)
end

function garden_find(garden, name)
    return garden.registry[name] or garden.grounds[name]
end

function garden_bench_find(garden, token)
    return garden.bench[token]
end
]],
    provides = { "garden_new", "garden_keep", "garden_lodge", "garden_bench", "garden_find", "garden_bench_find" },
    tests = {},
    hints = {
        'The grounds are a table with weak values (setmetatable({}, { __mode = "v" })); the bench is weak in its keys ({ __mode = "k" }) — Lua\'s weak-key tables are ephemerons, which is the subtlety entire.',
        "Validate in the contract's order: garden, then name or token, then guest — and refuse by the field's own name.",
        "garden_find looks in the registry first: a kept guest shadows a lodged one of the same name, and never departs.",
    },
}

Levels[#Levels].tests = {
    {
        id = "v1",
        run = function(s)
            local g = s.garden_new()
            local guest = { name = "Ama" }
            return s.garden_keep(g, "ama", guest) == true and s.garden_find(g, "ama") == guest
        end,
    },
    {
        id = "v2",
        run = function(s)
            local g = s.garden_new()
            local guest = { name = "Bryn" }
            if s.garden_lodge(g, "bryn", guest) ~= true then
                return false
            end
            collectgarbage("collect")
            collectgarbage("collect")
            return s.garden_find(g, "bryn") == guest
        end,
    },
    {
        id = "v3",
        run = function(s)
            local g = s.garden_new()
            local kept = { name = "Ama" }
            s.garden_keep(g, "ama", kept)
            local lodged = { name = "Cy" }
            s.garden_lodge(g, "cy", lodged)
            lodged = nil
            collectgarbage("collect")
            collectgarbage("collect")
            return s.garden_find(g, "cy") == nil and s.garden_find(g, "ama") == kept
        end,
    },
    {
        id = "v4",
        run = function(s)
            local g = s.garden_new()
            local token = {}
            local guest = { name = "Dee" }
            guest.token = token
            if s.garden_bench(g, token, guest) ~= true then
                return false
            end
            if s.garden_bench_find(g, token) ~= guest then
                return false
            end
            local spy = setmetatable({}, { __mode = "v" })
            local token2, guest2 = {}, { name = "Eve" }
            guest2.token = token2
            spy[1] = guest2
            s.garden_bench(g, token2, guest2)
            token2, guest2 = nil, nil
            collectgarbage("collect")
            collectgarbage("collect")
            return spy[1] == nil
        end,
    },
    {
        id = "a1",
        run = function(s)
            local g = s.garden_new()
            return s.garden_find(g, "nobody") == nil and s.garden_bench_find(g, {}) == nil
        end,
    },
    {
        id = "a2",
        run = function(s)
            local g = s.garden_new()
            local guest = {}
            local _, e1 = s.garden_keep(g, "", guest)
            local _, e2 = s.garden_keep(g, string.rep("n", 41), guest)
            local _, e3 = s.garden_keep(g, 7, guest)
            local _, e4 = s.garden_keep(g, "ok", 7)
            local _, e5 = s.garden_keep({}, "ok", guest)
            return e1 == "name" and e2 == "name" and e3 == "name" and e4 == "guest" and e5 == "garden"
        end,
    },
    {
        id = "a3",
        run = function(s)
            local g = s.garden_new()
            local first, second = { name = "First" }, { name = "Second" }
            s.garden_keep(g, "ama", first)
            s.garden_keep(g, "ama", second)
            local lodged1, lodged2 = { name = "L1" }, { name = "L2" }
            s.garden_lodge(g, "cy", lodged1)
            s.garden_lodge(g, "cy", lodged2)
            return s.garden_find(g, "ama") == second and s.garden_find(g, "cy") == lodged2
        end,
    },
    {
        id = "a4",
        run = function(s)
            local g = s.garden_new()
            local _, e1 = s.garden_bench(g, "not a token", {})
            local token = {}
            local first, second = { name = "One" }, { name = "Two" }
            s.garden_bench(g, token, first)
            s.garden_bench(g, token, second)
            return e1 == "token" and s.garden_bench_find(g, token) == second
        end,
    },
}

Levels[#Levels + 1] = {
    id = "d11l3",
    domain = 11,
    number = 3,
    title = "The Lean Kitchen",
    mechanism = "Allocation",
    verb = "Serve",
    brief = {
        "The letter office, after a bad year. Every order that",
        "came in was written out longhand — name, count, a fresh",
        "line — and the lines were grown into one long string,",
        "and the tally was read back off the string. The text",
        "was always right. The kitchen drowned in its own",
        "peelings: in a hot loop, garbage is a decision.",
        "",
        "Bring the same tally inside a stated budget without",
        "changing its output by one byte. Every move is one the",
        "performance chapters name: tally first, in a table;",
        "build the parts in an array — table.create states its",
        "capacity on this runtime — and join them once.",
    },
    demo = {
        {
            title = "The longhand way",
            lines = {
                "Eight hundred orders, eight hundred lines, one",
                "string grown a line at a time: every growth copies",
                "the whole of what came before. The text is right.",
                "The panel rises by megabytes to say so.",
            },
            boxes = {
                { text = "raw = raw .. line", sub = "the bad year, in one line of code" },
            },
        },
        {
            title = "The lean way",
            lines = {
                "Tally into a table (forty names, not eight hundred",
                "lines), sort the names, build forty-one parts in a",
                "created array, and table.concat them once. Same",
                "text, byte for byte. The panel barely stirs.",
            },
            boxes = {
                { text = "table.create(#names + 1, 0)", sub = "capacity stated, on this runtime" },
                { text = 'table.concat(parts, "\\n")', sub = "joined once" },
            },
        },
    },
    contract = [[
serve(orders) -> text | nil, err

orders is an array of { name = ..., items = ... }:
name a string of 1 to 40 bytes, items an integer
0..100000. A wrong nature is refused by its field:
nil, "orders" / "name" / "items" — a member that is
not a table is refused as "orders".

The tally: one line per distinct name — "name total" —
the names in ascending order, then one last line
"total N", joined with "\n", no trailing newline.
Empty orders serve "total 0".

The budget is the exercise: across one call the panel
may rise by at most 512 KB before any collection (the
gate measures at 800 orders). The longhand way — every
order written out as a line, the lines grown into one
string — produces the same text and still fails: its
garbage is the meal. serve also retains nothing: what
it built, it served; after the call, only the text
remains, and when the text is dropped, nothing remains.
]],
    starter = [[
-- The letter office's own draft, from the bad year: every
-- order written out longhand, the lines grown into one
-- string, the tally read back off the string. Its text is
-- right. Its garbage is the meal — the gate's budget is
-- where this draft is refused, not its tally.
function serve(orders)
    if type(orders) ~= "table" then
        return nil, "orders"
    end
    local raw = ""
    for i = 1, #orders do
        local o = orders[i]
        if type(o) ~= "table" then
            return nil, "orders"
        end
        if type(o.name) ~= "string" or #o.name < 1 or #o.name > 40 then
            return nil, "name"
        end
        if math.type(o.items) ~= "integer" or o.items < 0 or o.items > 100000 then
            return nil, "items"
        end
        raw = raw .. o.name .. ":" .. o.items .. ";"
    end
    local totals = {}
    for name, items in raw:gmatch("([^:;]+):(%d+);") do
        totals[name] = (totals[name] or 0) + tonumber(items)
    end
    local names = {}
    for name in pairs(totals) do
        names[#names + 1] = name
    end
    table.sort(names)
    local text, total = "", 0
    for _, name in ipairs(names) do
        text = text .. name .. " " .. totals[name] .. "\n"
        total = total + totals[name]
    end
    return text .. "total " .. total
end
]],
    provides = { "serve" },
    tests = {},
    hints = {
        "Tally first, format last: one pass over the orders into a totals table, and no per-order strings at all.",
        "table.create states the parts array's capacity up front on this runtime; table.concat joins it once. Both are named moves, not tricks.",
        "Sort the distinct names, never the orders: forty names sort for almost nothing beside eight hundred orders.",
    },
}

local ORDER_NAMES = {}
for i = 1, 40 do
    ORDER_NAMES[i] = "guest" .. (i < 10 and "0" .. i or i)
end

local function make_orders(seed, count)
    local orders = {}
    local x = seed
    for i = 1, count do
        x = (x * 1103515245 + 12345) % 2147483648
        orders[i] = { name = ORDER_NAMES[x % 40 + 1], items = (x // 256) % 20 }
    end
    return orders
end

local function golden_text(orders)
    local totals = {}
    for _, o in ipairs(orders) do
        totals[o.name] = (totals[o.name] or 0) + o.items
    end
    local names = {}
    for name in pairs(totals) do
        names[#names + 1] = name
    end
    table.sort(names)
    local parts, total = {}, 0
    for i, name in ipairs(names) do
        parts[i] = name .. " " .. totals[name]
        total = total + totals[name]
    end
    parts[#names + 1] = "total " .. total
    return table.concat(parts, "\n")
end

Levels[#Levels].tests = {
    {
        id = "v1",
        run = function(s)
            local text = s.serve({
                { name = "Ama", items = 2 },
                { name = "Bryn", items = 3 },
                { name = "Ama", items = 1 },
            })
            return text == "Ama 3\nBryn 3\ntotal 6"
        end,
    },
    {
        id = "v2",
        run = function(s)
            local orders = make_orders(424242, 800)
            return s.serve(orders) == golden_text(orders)
        end,
    },
    {
        id = "v3",
        run = function(s)
            local orders = make_orders(424242, 800)
            local want = golden_text(orders)
            settled_count()
            local base = collectgarbage("count")
            local text = s.serve(orders)
            local rise = collectgarbage("count") - base
            return text == want and rise < 512
        end,
    },
    {
        id = "v4",
        run = function(s)
            return s.serve({}) == "total 0" and s.serve({ { name = "Ama", items = 2 } }) == "Ama 2\ntotal 2"
        end,
    },
    {
        id = "a1",
        run = function(s)
            local _, e1 = s.serve("not orders")
            local _, e2 = s.serve({ { name = 5, items = 1 } })
            local _, e3 = s.serve({ { name = "Ama", items = 1.5 } })
            local _, e4 = s.serve({ { name = "Ama", items = -1 } })
            local _, e5 = s.serve({ "a stray member" })
            return e1 == "orders" and e2 == "name" and e3 == "items" and e4 == "items" and e5 == "orders"
        end,
    },
    {
        id = "a2",
        run = function(s)
            local text = s.serve({
                { name = "bryn", items = 1 },
                { name = "Ama", items = 2 },
                { name = "bryn", items = 4 },
                { name = "Ama", items = 1 },
            })
            return text == "Ama 3\nbryn 5\ntotal 8"
        end,
    },
    {
        id = "a3",
        run = function(s)
            settled_count()
            local base = collectgarbage("count")
            local orders = make_orders(777, 4000)
            local text = s.serve(orders)
            orders, text = nil, nil
            settled_count()
            return collectgarbage("count") - base < 256
        end,
    },
    {
        id = "a4",
        run = function(s)
            local _, e1 = s.serve(nil)
            local _, e2 = s.serve({ { name = "Ama", items = 100001 } })
            local _, e3 = s.serve({ { name = string.rep("n", 41), items = 1 } })
            return e1 == "orders" and e2 == "items" and e3 == "name"
        end,
    },
}

for _, level in ipairs(Levels) do
    for _, test in ipairs(level.tests) do
        test.kind = test.id:sub(1, 1) == "v" and "validation" or "adversarial"
        test.say = "The Gardener asks for the count, the garden, and the service: " .. test.id
    end
end

return Levels
