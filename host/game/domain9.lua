-- The Clockmaker's three commissions. The five curriculum levels are
-- grouped as channels; atomic repairs; named errors and evidence. The
-- Night Watchman is exercised in both acts of the Silent Bell.
local Levels = {}

Levels[1] = {
    id = "d9l1",
    domain = 9,
    number = 1,
    title = "Sorting the Mail",
    mechanism = "The two channels",
    verb = "Distinguish",
    brief = {
        "The Clockmaker receives twenty notices from the road.",
        "Some are refusals a traveller can meet. Some say the",
        "clock itself has broken a promise. Sort them, then make",
        "each ring in its own channel. Absence is never false.",
    },
    demo = {
        {
            title = "A closed door",
            lines = { "Bad input returns nil and a reason. The caller can recover." },
            boxes = { { text = "nil, err", sub = "expected failure" } },
        },
        {
            title = "A broken gear",
            lines = { "A broken invariant raises. It must never pass quietly." },
            boxes = { { text = "assert", sub = "programmer error" } },
        },
    },
    contract = [[
mail(site, holds) -> true | nil, err; invariant failure raises.
classify(site) -> "expected" | "invariant" | nil, err.

The twenty failure sites, classified in writing:
EXPECTED: absent_guest, bad_name, duplicate_guest, full_inn,
missing_room, unknown_action, bad_pattern, bad_config,
unknown_module, missing_file.
INVARIANT: count_drift, shared_owner, lost_return, leaked_global,
queue_cycle, stale_task, unordered_report, implicit_room,
negative_steps, double_commit.

A true holds returns true. A false holds returns nil and the
site for expected failures; assert(false, site) for invariants.
An unknown site or non-boolean holds is external bad input:
nil, err. Nil means failure here; false is a condition, not absence.
]],
    starter = [[
function classify(site)
    return "expected"
end
function mail(site, holds)
    if holds then return true end
    return nil, site
end
]],
    provides = { "classify", "mail" },
    tests = {},
    hints = {
        "Write the classification as data: ten external refusals, ten broken promises.",
        "Validate the site and the boolean before selecting a channel.",
        "An invariant asserts once, with its own name. Never convert it to a quiet return.",
    },
}
local expected = {
    "absent_guest",
    "bad_name",
    "duplicate_guest",
    "full_inn",
    "missing_room",
    "unknown_action",
    "bad_pattern",
    "bad_config",
    "unknown_module",
    "missing_file",
}
local invariants = {
    "count_drift",
    "shared_owner",
    "lost_return",
    "leaked_global",
    "queue_cycle",
    "stale_task",
    "unordered_report",
    "implicit_room",
    "negative_steps",
    "double_commit",
}
Levels[1].tests = {
    {
        id = "v1",
        run = function(s)
            for _, site in ipairs(expected) do
                if s.classify(site) ~= "expected" then
                    return false
                end
            end
            return true
        end,
    },
    {
        id = "v2",
        run = function(s)
            for _, site in ipairs(invariants) do
                if s.classify(site) ~= "invariant" then
                    return false
                end
            end
            return true
        end,
    },
    {
        id = "v3",
        run = function(s)
            for _, site in ipairs(expected) do
                if s.mail(site, true) ~= true then
                    return false
                end
            end
            return true
        end,
    },
    {
        id = "v4",
        run = function(s)
            for _, site in ipairs(invariants) do
                if s.mail(site, true) ~= true then
                    return false
                end
            end
            return true
        end,
    },
    {
        id = "a1",
        run = function(s)
            for _, site in ipairs(expected) do
                local ok, value, err = pcall(s.mail, site, false)
                if not ok or value ~= nil or type(err) ~= "string" or not err:find(site, 1, true) then
                    return false
                end
            end
            return true
        end,
    },
    {
        id = "a2",
        run = function(s)
            for _, site in ipairs(invariants) do
                local ok, err = pcall(s.mail, site, false)
                if ok or type(err) ~= "string" or not err:find(site, 1, true) then
                    return false
                end
            end
            return true
        end,
    },
    {
        id = "a3",
        run = function(s)
            local value, err = s.mail("stranger", true)
            local kind, why = s.classify({})
            return value == nil and type(err) == "string" and kind == nil and type(why) == "string"
        end,
    },
    {
        id = "a4",
        run = function(s)
            local value, err = s.mail("absent_guest", nil)
            return value == nil and type(err) == "string" and s.mail("absent_guest", false) == nil
        end,
    },
}

Levels[2] = {
    id = "d9l2",
    domain = 9,
    number = 2,
    title = "The Bell Must Ring",
    mechanism = "Never swallow; commit once",
    verb = "Propagate",
    brief = {
        "The tower's repair book says nothing went wrong.",
        "Its gears disagree: three unchecked calls hide a",
        "half-written total. Prepare without touching the book,",
        "carry every refusal with context, and commit once.",
    },
    demo = {
        {
            title = "The muffled bell",
            lines = { "An unchecked pcall eats evidence. The world moves; the book lies." },
            boxes = { { text = "pcall", sub = "capture AND check" } },
        },
        {
            title = "One commit",
            lines = { "Validate, prepare three pure steps, then write the new total once." },
            boxes = { { text = "prepare", sub = "no state" }, { text = "commit", sub = "one write" } },
        },
    },
    contract = [[
repair(book, steps) -> true | nil, err.
book.total is an integer 0..1000. steps is exactly three pure
functions. Each receives the candidate total and returns its
replacement (integer 0..1000), or nil, reason, or raises.
Do not pass book to a step. Capture and check each pcall.
On refusal return nil, "step N: <cause>"; on invalid replacement
return nil, "step N: total". On any failure book is untouched,
including unrelated fields. After all three succeed, commit once.
Bad external arguments return nil, err. Work is bounded to 3 steps.
]],
    starter = [[
function repair(book, steps)
    for i = 1, 3 do
        pcall(function() book.total = steps[i](book.total) end)
    end
    return true
end
]],
    provides = { "repair" },
    tests = {
        {
            id = "v1",
            run = function(s)
                local b = { total = 1, mark = false }
                local ok = s.repair(b, {
                    function(n)
                        return n + 1
                    end,
                    function(n)
                        return n * 2
                    end,
                    function(n)
                        return n + 3
                    end,
                })
                return ok == true and b.total == 7 and b.mark == false
            end,
        },
        {
            id = "v2",
            run = function(s)
                local b = { total = 0 }
                return s.repair(b, {
                    function()
                        return 0
                    end,
                    function(n)
                        return n
                    end,
                    function()
                        return 1000
                    end,
                }) == true and b.total == 1000
            end,
        },
        {
            id = "v3",
            run = function(s)
                local b, seen = { total = 5 }, {}
                local function step(n)
                    seen[#seen + 1] = b.total
                    return n + 1
                end
                return s.repair(b, { step, step, step }) == true and table.concat(seen, ",") == "5,5,5" and b.total == 8
            end,
        },
        {
            id = "v4",
            run = function(s)
                local a, b = { total = 1 }, { total = 9 }
                local function same(n)
                    return n
                end
                return s.repair(a, { same, same, same }) == true and b.total == 9
            end,
        },
        {
            id = "a1",
            run = function(s)
                for failed = 1, 3 do
                    local b, steps = { total = 5, mark = "kept" }, {}
                    for i = 1, 3 do
                        steps[i] = function(n)
                            return n + 1
                        end
                    end
                    steps[failed] = function()
                        error("broken gear", 0)
                    end
                    local ok, err = s.repair(b, steps)
                    if
                        ok ~= nil
                        or type(err) ~= "string"
                        or not err:find("step " .. failed .. ": broken gear", 1, true)
                        or b.total ~= 5
                        or b.mark ~= "kept"
                    then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "a2",
            run = function(s)
                for failed = 1, 3 do
                    local b, steps = { total = 5 }, {}
                    for i = 1, 3 do
                        steps[i] = function(n)
                            return n + 1
                        end
                    end
                    steps[failed] = function()
                        return nil, "closed door"
                    end
                    local ok, err = s.repair(b, steps)
                    if
                        ok ~= nil
                        or type(err) ~= "string"
                        or not err:find("step " .. failed .. ": closed door", 1, true)
                        or b.total ~= 5
                    then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "a3",
            run = function(s)
                local b = { total = 5 }
                local ok, err = s.repair(b, {
                    function()
                        return 6
                    end,
                    function()
                        return false
                    end,
                    function()
                        error("unreachable")
                    end,
                })
                return ok == nil
                    and type(err) == "string"
                    and err:find("step 2: total", 1, true) ~= nil
                    and b.total == 5
            end,
        },
        {
            id = "a4",
            run = function(s)
                local a, e = s.repair({}, {})
                local b, f = s.repair({ total = 1 }, { false, false, false })
                return a == nil and type(e) == "string" and b == nil and type(f) == "string"
            end,
        },
    },
    hints = {
        "Do not pass the book to the steps. Carry a local candidate through all three.",
        "pcall has two channels: check its flag, then check the function's nil, err pair.",
        "No write before the last validation. Prefix every cause with the step number.",
    },
}

Levels[3] = {
    id = "d9l3",
    domain = 9,
    number = 3,
    title = "Errors With Names; Reading the Ashes",
    mechanism = "Objects, blame, evidence",
    verb = "Diagnose",
    brief = {
        "The scheduler's ledger used to keep strings. Give each",
        "failure a kind, a site, and a cause, without losing its",
        "object at the protected border. Read the three ashes:",
        "a trace is evidence, not permission to guess.",
    },
    demo = {
        {
            title = "A named error",
            lines = { "A table crosses pcall intact. Nil is absence, never an error object." },
            boxes = {
                { text = "kind", sub = "channel" },
                { text = "site", sub = "where" },
                { text = "cause", sub = "why" },
            },
        },
        {
            title = "The evidence line",
            lines = { "Name the failing mechanism and the trace line, then run the smallest repair." },
            boxes = { { text = "trace", sub = "proof" }, { text = "repair", sub = "run it" } },
        },
    },
    contract = [[
Errors.new(kind, site, cause) -> object | nil, err.
kind is "expected" or "invariant"; site is nonempty text;
cause is non-nil (false survives). Object has kind/site/cause.
Errors.raise(object) raises that object with level 2 (caller blame).
Errors.record(ledger, object) appends the OBJECT to a scheduler's
failure ledger (sequence, max 32), not a formatted string.
Errors.capture(scheduler, name, ledger) -> object | nil, err.
Retrofit a Domain 6 Timetable's failure into the diagnostic ledger:
read scheduler:error_of(name), wrap its cause as invariant@name,
and record the object. An absent failure returns nil, "no failure".
The original Timetable API remains available; the Clockmaker's ledger
keeps objects instead of replacing its saved Domain 6 inscription.
Errors.format(object) -> deterministic text, max 8 cause links:
"kind@site: cause" recursively. Strings unchanged, booleans and
numbers rendered, other kinds "<type>" without invoking functions
or metamethods; cycles or a ninth link become "<limit>".

The three corpses and their evidence:
  guest:1 local guests={}
  guest:2 return guests.missing.name
    trace: attempt to index a nil value (field 'missing')
  task:1 local function f(...) return ... end
  task:2 local function forward(...) local first=f(...) return first end
  task:3 return table.pack(forward(1,nil,3)).n -- observed 1, wanted 3
  bell:1 pcall(function() error("broken",0) end)
  bell:2 return "clean" -- observed clean despite broken

Errors.diagnose(name) -> mechanism, evidence, repaired_source.
Three supplied corpses; repairs return the stated result:
  guest: "nil-index"; "guest:2"; missing lookup -> "absent"
  task: "lost-return"; "task:3"; forward 1,nil,3 -> n == 3
  bell: "swallowed-pcall"; "bell:1"; failed pcall -> "broken"
Return nil, err for unknown names. Each diagnosis must name both
mechanism and evidence; its repair is run, not trusted as text.
]],
    starter = [[
Errors = {}
function Errors.new(kind, site, cause) return { kind = kind, site = site, cause = tostring(cause) } end
function Errors.raise(object) error(object, 1) end
function Errors.record(ledger, object) ledger[#ledger + 1] = tostring(object) return true end
function Errors.format(object) return tostring(object) end
function Errors.diagnose(name) return "unknown", "?", "return false" end
]],
    provides = { "Errors" },
    tests = {
        {
            id = "v1",
            run = function(s)
                local e = s.Errors.new("expected", "ferry", false)
                local ok, got = pcall(s.Errors.raise, e)
                return not ok and got == e and got.cause == false
            end,
        },
        {
            id = "v2",
            run = function(s)
                local e = s.Errors.new("invariant", "clock", s.Errors.new("expected", "door", "shut"))
                local ledger = {}
                if s.Errors.record(ledger, e) ~= true or ledger[1] ~= e then
                    return false
                end
                local gate, fixtures = require("gate"), require("fixtures")
                local env = gate.load_program(require("boss6").acts[2], fixtures.boss6_act2.solution)
                if not env then
                    return false
                end
                local timetable = env.Timetable.new()
                timetable:add("winder", 1, function()
                    error("spring", 0)
                end, function() end)
                timetable:run()
                local captured = s.Errors.capture(timetable, "winder", ledger)
                return s.Errors.format(e) == "invariant@clock: expected@door: shut"
                    and type(captured) == "table"
                    and captured.kind == "invariant"
                    and captured.site == "winder"
                    and ledger[2] == captured
                    and type(captured.cause) == "string"
                    and captured.cause:find("spring", 1, true) ~= nil
            end,
        },
        {
            id = "v3",
            run = function(s)
                local a, b, src = s.Errors.diagnose("guest")
                local ok, result = s.load_bounded(src or "", "guest-repaired", {})
                return a == "nil-index" and b == "guest:2" and ok and result == "absent"
            end,
        },
        {
            id = "v4",
            run = function(s)
                local a, b, src = s.Errors.diagnose("task")
                local ok, result = s.load_bounded(src or "", "task-repaired", { table = table })
                local c, d, fix = s.Errors.diagnose("bell")
                local good, answer = s.load_bounded(fix or "", "bell-repaired", { pcall = pcall, error = error })
                return a == "lost-return"
                    and b == "task:3"
                    and ok
                    and result == 3
                    and c == "swallowed-pcall"
                    and d == "bell:1"
                    and good
                    and answer == "broken"
            end,
        },
        {
            id = "a1",
            run = function(s)
                local a, e = s.Errors.new("weather", "site", "x")
                local b, f = s.Errors.new("expected", "", "x")
                local c, g = s.Errors.new("expected", "site", nil)
                return a == nil
                    and type(e) == "string"
                    and b == nil
                    and type(f) == "string"
                    and c == nil
                    and type(g) == "string"
            end,
        },
        {
            id = "a2",
            run = function(s)
                local called = false
                local e = s.Errors.new("invariant", "handler", function()
                    called = true
                end)
                if s.Errors.format(e) ~= "invariant@handler: <function>" or called then
                    return false
                end
                local cycle = s.Errors.new("invariant", "cycle", "x")
                cycle.cause = cycle
                return s.Errors.format(cycle):find("<limit>", 1, true) ~= nil
            end,
        },
        {
            id = "a3",
            run = function(s)
                local caller_line
                local ok, err = pcall(function()
                    caller_line = debug.getinfo(1, "l").currentline + 1
                    s.Errors.raise("blame")
                end)
                -- Table objects preserve identity without a prefix. A string
                -- probe proves level 2 names this caller's exact source line.
                return not ok
                    and type(err) == "string"
                    and err:find(":" .. caller_line .. ": blame", 1, true) ~= nil
                    and err:find("player", 1, true) == nil
            end,
        },
        {
            id = "a4",
            run = function(s)
                local ledger = {}
                for i = 1, 32 do
                    ledger[i] = false
                end
                local ok, err = s.Errors.record(ledger, s.Errors.new("expected", "task", "failed"))
                local value, why = s.Errors.diagnose("stranger")
                return ok == nil and type(err) == "string" and #ledger == 32 and value == nil and type(why) == "string"
            end,
        },
    },
    hints = {
        "Keep the object itself. A string is a rendering, not the scheduler's evidence.",
        "Use rawget for object fields; bound the chain and refuse to call a function cause.",
        "Read the named line, then return a runnable minimal repair. A correct guess without evidence fails.",
    },
}

for _, level in ipairs(Levels) do
    for _, test in ipairs(level.tests) do
        test.kind = test.id:sub(1, 1) == "v" and "validation" or "adversarial"
        test.say = "The Clockmaker asks for the channel, the cause, and the evidence: " .. test.id
    end
end
return Levels
