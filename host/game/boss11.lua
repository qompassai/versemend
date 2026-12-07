-- The eleventh boss — The Feast That Eats the House, kept by
-- the Gardener. Two acts: a repair (the night clerk who kept
-- everything, lodged his departed in stone, and let a
-- finalizer close his book — the GC ambush, designed against
-- in the open) and the loot itself, the Gardener's Measure:
-- the instrumentation and budget harness the rest of the
-- road is measured with, carrying the domain's three crafts
-- whole and the night clerk under stated budgets.
local Boss = {
    id = "d11boss",
    domain = 11,
    title = "The Feast That Eats the House",
    master = "The Gardener",
    loot = "The Gardener's Measure",
    brief = {
        "A long-running service in miniature: the guildhall's",
        "night clerk, an event-driven record keeper who must",
        "run a seeded ten-thousand-stick night inside stated",
        "budgets — a memory ceiling, a per-watch door bound,",
        "and no structure that grows without a named bound.",
        "",
        "Act 1 is the clerk as he was found: he files every",
        "stick forever, his departed guests never depart, and",
        "his book is closed by a net. Repair him. Act 2 builds",
        "the Measure whole: budgets join the gate as first-",
        "class evidence from here down the road.",
    },
    demo = {
        {
            title = "The ambush, in the open",
            lines = {
                "Two surprises eat services like this one: the",
                "finalizer that fires late, early, or never — and",
                "the weak reference that vanishes mid-use. Both",
                "are designed against here, in the open, or the",
                "feast eats the house.",
            },
            boxes = {
                { text = "close is the contract", sub = "the net is a smoke alarm" },
                { text = "hold what you find", sub = "the vanishing guest, refused" },
            },
        },
    },
    codex = {
        title = "Keep the garden.",
        lines = {
            "Reachability is life; the census reads it.",
            "Weakness is a promise about who decides.",
            "A budget is evidence, or it is an impression.",
        },
    },
    acts = {},
}

Boss.acts[1] = {
    id = "d11boss-act1",
    title = "The Clerk Who Trusted the Net",
    contract = [[
run_watch(sticks) -> report | nil, err

A stick is an integer 0..255: its guest is stick % 64 + 1,
its kind is (stick // 64) % 4 — kinds 0, 1, 2 are tallies,
kind 3 is a departure. sticks is an array of at most 8192
sticks; a longer watch, a stick outside 0..255, or a member
that is not an integer is refused: nil, "sticks".

One watch of the night clerk. The door admits at most
4096 sticks; the rest are turned away and counted, and
the report names the bound that fired. Admitted sticks
are tallied per guest in the ledger; a departure moves
the guest's tally to the grounds and out of the ledger.
The watch is closed explicitly — the report is read from
the closed book, never from a net — and before the
report, the grounds are settled: a departed guest whom
nobody holds is gone, and the report counts what the
grounds still keep. run_watch retains nothing: the next
watch starts from an empty desk.

report = { admitted = n, turned = n, bound = nil | "queue",
  present = n, tally_total = n, grounds_kept = n,
  tallies = { { guest = g, count = n }, ... } (guests
  ascending), closed = true, netted = 0 }
]],
    starter = [[
-- The night clerk as he was found. He files every stick
-- in the archive and never lets one go. His departed
-- guests rest in grounds of stone: they never depart.
-- And his book is closed by the net — he knocks the desk
-- at the watch's end and lets the fall of a token shut
-- the book for him. Repair all three: bound the desk,
-- weaken the grounds, close by hand.
local archive = {}

function run_watch(sticks)
    if type(sticks) ~= "table" or #sticks > 8192 then
        return nil, "sticks"
    end
    local report = {
        admitted = 0, turned = 0, bound = nil, present = 0,
        tally_total = 0, tallies = {}, grounds_kept = 0,
        closed = false, netted = 0,
    }
    local token = setmetatable({}, {
        __gc = function()
            report.closed = true
            report.netted = report.netted + 1
        end,
    })
    local ledger, grounds = {}, {}
    for i = 1, #sticks do
        local stick = sticks[i]
        if math.type(stick) ~= "integer" or stick < 0 or stick > 255 then
            return nil, "sticks"
        end
        archive[#archive + 1] = { stick = stick }
        report.admitted = report.admitted + 1
        local guest = stick % 64 + 1
        local kind = (stick // 64) % 4
        if kind == 3 then
            if ledger[guest] ~= nil then
                grounds[guest] = ledger[guest]
                ledger[guest] = nil
            end
        else
            ledger[guest] = (ledger[guest] or 0) + 1
        end
    end
    for guest = 1, 64 do
        local count = ledger[guest]
        if count ~= nil then
            report.tallies[#report.tallies + 1] = { guest = guest, count = count }
            report.tally_total = report.tally_total + count
            report.present = report.present + 1
        end
    end
    for _ in pairs(grounds) do
        report.grounds_kept = report.grounds_kept + 1
    end
    token = nil
    collectgarbage("collect")
    return report
end
]],
    provides = { "run_watch" },
    tests = {},
    hints = {
        "The door bound is per watch: count admissions as you serve them, and a stick past 4096 is turned away — counted, named in the report, never tallied.",
        "The grounds are weak in their values; settle (two full collections) before you count what they keep, or you will count the merely-dead as the departed.",
        "Close by hand and count the net's firings as defects: the report of a repaired watch reads netted = 0, and the archive is the first thing to burn.",
    },
}

local function stick(guest, kind)
    return kind * 64 + (guest - 1)
end

local function make_sticks(seed, count)
    local sticks = {}
    local x = seed
    for i = 1, count do
        x = (x * 1103515245 + 12345) % 2147483648
        sticks[i] = x % 256
    end
    return sticks
end

local function model(sticks, admitted_cap)
    local counts, tally_total, admitted = {}, 0, 0
    for i = 1, #sticks do
        if admitted >= admitted_cap then
            break
        end
        admitted = admitted + 1
        local one = sticks[i]
        local guest = one % 64 + 1
        local kind = (one // 64) % 4
        if kind == 3 then
            if counts[guest] ~= nil then
                tally_total = tally_total - counts[guest]
                counts[guest] = nil
            end
        else
            counts[guest] = (counts[guest] or 0) + 1
            tally_total = tally_total + 1
        end
    end
    local present = 0
    for _ in pairs(counts) do
        present = present + 1
    end
    return counts, tally_total, present, admitted
end

Boss.acts[1].tests = {
    {
        id = "v1",
        run = function(s)
            local sticks = { stick(5, 0), stick(5, 1), stick(9, 2), stick(5, 0) }
            local report = s.run_watch(sticks)
            return type(report) == "table"
                and report.admitted == 4
                and report.turned == 0
                and report.bound == nil
                and report.present == 2
                and report.tally_total == 4
                and report.tallies[1].guest == 5
                and report.tallies[1].count == 3
                and report.tallies[2].guest == 9
                and report.tallies[2].count == 1
        end,
    },
    {
        id = "v2",
        run = function(s)
            local sticks = { stick(5, 0), stick(5, 1), stick(5, 3), stick(9, 2) }
            local report = s.run_watch(sticks)
            return type(report) == "table"
                and report.present == 1
                and report.tally_total == 1
                and report.grounds_kept == 0
        end,
    },
    {
        id = "v3",
        run = function(s)
            local sticks = { stick(5, 0), stick(5, 3) }
            local report = s.run_watch(sticks)
            return type(report) == "table" and report.closed == true and report.netted == 0
        end,
    },
    {
        id = "v4",
        run = function(s)
            local sticks = make_sticks(13579, 4096)
            local _, tally_total, present, admitted = model(sticks, 4096)
            local report = s.run_watch(sticks)
            return type(report) == "table"
                and report.admitted == admitted
                and report.turned == 0
                and report.bound == nil
                and report.present == present
                and report.tally_total == tally_total
        end,
    },
    {
        id = "a1",
        run = function(s)
            -- The flood: 5,000 sticks in one watch. The tally
            -- law under flood is v4's (at the cap, modelled in
            -- full); here the bound itself is on trial — the
            -- count turned away and the name it fires under.
            local sticks = {}
            for i = 1, 5000 do
                sticks[i] = (i * 37 + 11) % 256
            end
            local report = s.run_watch(sticks)
            return type(report) == "table"
                and report.admitted == 4096
                and report.turned == 904
                and report.bound == "queue"
        end,
    },
    {
        id = "a2",
        run = function(s)
            collectgarbage("collect")
            collectgarbage("collect")
            local base = collectgarbage("count")
            local sticks = make_sticks(97531, 4000)
            local report = s.run_watch(sticks)
            report = nil
            collectgarbage("collect")
            collectgarbage("collect")
            return collectgarbage("count") - base < 160
        end,
    },
    {
        id = "a3",
        run = function(s)
            local _, e1 = s.run_watch("not sticks")
            local _, e2 = s.run_watch({ 300 })
            local _, e3 = s.run_watch({ 1.5 })
            local too_many = {}
            for i = 1, 8193 do
                too_many[i] = 0
            end
            local _, e4 = s.run_watch(too_many)
            return e1 == "sticks" and e2 == "sticks" and e3 == "sticks" and e4 == "sticks"
        end,
    },
    {
        id = "a4",
        run = function(s)
            local sticks = { stick(7, 3), stick(7, 0), stick(7, 3), stick(7, 3), stick(8, 1) }
            local report = s.run_watch(sticks)
            return type(report) == "table"
                and report.present == 1
                and report.tally_total == 1
                and report.grounds_kept == 0
        end,
    },
}

Boss.acts[2] = {
    id = "d11boss-act2",
    title = "The Gardener's Measure",
    contract = [[
Measure = {
  census = ..., garden_new = ..., garden_keep = ...,
  garden_lodge = ..., garden_bench = ..., garden_find = ...,
  garden_bench_find = ..., serve = ...,
  clerk = ..., night_clerk = ..., netted = ...,
}

The Measure keeps the domain's three crafts whole —
their contracts, stated in Domain 11's three works,
bind here unchanged — and adds the night clerk:

Measure.clerk() -> clerk: a fresh clerk.
Measure.night_clerk() -> the night's one clerk: the
  same clerk until it is closed; the first call after
  a close begins a new night.
clerk:watch(sticks) -> admitted, turned | nil, err
  (the Act 1 watch, under the Act 1 stick law and the
  4096 door bound; a closed clerk refuses: nil, "closed")
clerk:tally_total() -> n; clerk:present() -> n
clerk:close() -> report (the Act 1 report; closing
  twice returns the same report)
Measure.netted() -> n: the nets that have fired for
  clerks of this Measure. A clerk closed explicitly
  never nets; a clerk abandoned lets the net catch it,
  and the firing is counted as the defect it indicates.

The night budget: a seeded ten-thousand-stick night,
run in watches, closed and settled, leaves the panel
within 512 KB of where the night began. A closed night
retains nothing the panel can find but its report.
]],
    starter = [[
-- The Measure, as a shelf of labelled jars, all empty:
-- every instrument is present and every one refuses.
-- Build it whole: the three crafts of the domain, and
-- the night clerk under his bounds.
local function unkept()
    return nil, "not kept"
end

Measure = {
    census = unkept,
    garden_new = unkept,
    garden_keep = unkept,
    garden_lodge = unkept,
    garden_bench = unkept,
    garden_find = unkept,
    garden_bench_find = unkept,
    serve = unkept,
    clerk = unkept,
    night_clerk = unkept,
    netted = unkept,
}
]],
    provides = { "Measure" },
    tests = {},
    hints = {
        "The crafts are the commissions' own: the Measure keeps them whole, it does not reinvent them — census, garden, and serve stand as they were sealed.",
        "One night, one clerk: night_clerk keeps the night's clerk in the Measure's own keeping and mints a new one only after a close.",
        "The net counter lives with the Measure, not the clerk: every clerk it mints reports its abandonment to the same count.",
    },
}

local NIGHT_SEED = 987654321

local function night_batch(watch)
    local sticks = {}
    local x = NIGHT_SEED
    for _ = 1, (watch - 1) * 2500 do
        x = (x * 1103515245 + 12345) % 2147483648
    end
    for i = 1, 2500 do
        x = (x * 1103515245 + 12345) % 2147483648
        sticks[i] = x % 256
    end
    return sticks
end

local night_counts = {}
local night_total = 0

local function night_model(watch)
    if watch == 1 then
        night_counts = {}
        night_total = 0
    end
    local sticks = night_batch(watch)
    for i = 1, #sticks do
        local one = sticks[i]
        local guest = one % 64 + 1
        local kind = (one // 64) % 4
        if kind == 3 then
            if night_counts[guest] ~= nil then
                night_total = night_total - night_counts[guest]
                night_counts[guest] = nil
            end
        else
            night_counts[guest] = (night_counts[guest] or 0) + 1
            night_total = night_total + 1
        end
    end
    local present = 0
    for _ in pairs(night_counts) do
        present = present + 1
    end
    return sticks, night_total, present
end

Boss.acts[2].tests = {
    {
        id = "v1",
        run = function(s)
            local clerk = s.Measure.night_clerk()
            if s.__night_base == nil then
                collectgarbage("collect")
                collectgarbage("collect")
                s.__night_base = collectgarbage("count")
            end
            local sticks, total, present = night_model(1)
            local admitted, turned = clerk:watch(sticks)
            return admitted == 2500
                and turned == 0
                and clerk:tally_total() == total
                and clerk:present() == present
                and s.Measure.night_clerk() == clerk
        end,
    },
    {
        id = "v2",
        run = function(s)
            local clerk = s.Measure.night_clerk()
            local sticks, total, present = night_model(2)
            local admitted, turned = clerk:watch(sticks)
            return admitted == 2500 and turned == 0 and clerk:tally_total() == total and clerk:present() == present
        end,
    },
    {
        id = "v3",
        run = function(s)
            local clerk = s.Measure.night_clerk()
            local sticks, total, present = night_model(3)
            local admitted, turned = clerk:watch(sticks)
            return admitted == 2500 and turned == 0 and clerk:tally_total() == total and clerk:present() == present
        end,
    },
    {
        id = "v4",
        run = function(s)
            local clerk = s.Measure.night_clerk()
            local sticks, total, present = night_model(4)
            local admitted, turned = clerk:watch(sticks)
            if admitted ~= 2500 or turned ~= 0 then
                return false
            end
            local report = clerk:close()
            if type(report) ~= "table" then
                return false
            end
            local tallies_ok = report.present == present and report.tally_total == total
            if tallies_ok then
                local idx = 0
                for guest = 1, 64 do
                    local count = night_counts[guest]
                    if count ~= nil then
                        idx = idx + 1
                        local entry = report.tallies[idx]
                        if entry == nil or entry.guest ~= guest or entry.count ~= count then
                            tallies_ok = false
                            break
                        end
                    end
                end
                tallies_ok = tallies_ok and idx == #report.tallies
            end
            collectgarbage("collect")
            collectgarbage("collect")
            local growth = collectgarbage("count") - (s.__night_base or 0)
            return tallies_ok
                and report.admitted == 10000
                and report.turned == 0
                and report.grounds_kept == 0
                and report.closed == true
                and report.netted == 0
                and s.Measure.netted() == 0
                and growth < 512
        end,
    },
    {
        id = "a1",
        run = function(s)
            local clerk = s.Measure.clerk()
            local sticks = make_sticks(555111, 5000)
            local admitted, turned = clerk:watch(sticks)
            local report = clerk:close()
            return admitted == 4096
                and turned == 904
                and report.bound == "queue"
                and report.admitted == 4096
                and report.turned == 904
        end,
    },
    {
        id = "a2",
        run = function(s)
            local before = s.Measure.netted()
            local stray = s.Measure.clerk()
            stray:watch({ stick(3, 0), stick(3, 1) })
            stray = nil
            collectgarbage("collect")
            collectgarbage("collect")
            collectgarbage("collect")
            local after_stray = s.Measure.netted()
            local tidy = s.Measure.clerk()
            tidy:watch({ stick(4, 0) })
            tidy:close()
            tidy = nil
            collectgarbage("collect")
            collectgarbage("collect")
            collectgarbage("collect")
            return after_stray == before + 1 and s.Measure.netted() == after_stray
        end,
    },
    {
        id = "a3",
        run = function(s)
            local clerk = s.Measure.clerk()
            clerk:watch({ stick(5, 0), stick(5, 1), stick(5, 2), stick(5, 3), stick(9, 0) })
            local report = clerk:close()
            return report.present == 1 and report.tally_total == 1 and report.grounds_kept == 0
        end,
    },
    {
        id = "a4",
        run = function(s)
            local census_report = s.Measure.census({
                function()
                    return nil
                end,
            })
            local g = s.Measure.garden_new()
            local guest = { name = "Ama" }
            s.Measure.garden_keep(g, "ama", guest)
            local text = s.Measure.serve({ { name = "Ama", items = 2 } })
            return type(census_report) == "table"
                and #census_report.marks == 1
                and s.Measure.garden_find(g, "ama") == guest
                and text == "Ama 2\ntotal 2"
        end,
    },
}

for _, act in ipairs(Boss.acts) do
    for _, test in ipairs(act.tests) do
        test.kind = test.id:sub(1, 1) == "v" and "validation" or "adversarial"
        test.say = "The Gardener asks for the count, the garden, and the feast: " .. test.id
    end
end

return Boss
