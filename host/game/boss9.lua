-- The Silent Bell: repair a muffled diagnostic, then build the Bell.
local Boss = {
    id = "d9boss",
    domain = 9,
    title = "The Silent Bell",
    master = "The Clockmaker",
    loot = "The Clockmaker's Bell",
    brief = {
        "The tower's bell has been muffled by a keeper who",
        "disliked bad news. The road's failures have not stopped.",
        "Repair the Watchman, then build the Bell: a diagnostic",
        "harness whose clean report never hides unproven ground.",
    },
    demo = {
        {
            title = "Silence is not proof",
            lines = { "A program may eat its own errors. Report the audit separately from its execution." },
            boxes = { { text = "clean", sub = "ran" }, { text = "unproven", sub = "unchecked pcall" } },
        },
        {
            title = "The Watchman",
            lines = { "A counted hook ends runaway work. Teardown removes it, even after failure." },
            boxes = { { text = "steps", sub = "enforced" }, { text = "trace", sub = "evidence" } },
        },
    },
    codex = {
        title = "The bell must ring.",
        lines = {
            "Expected failures return; broken invariants raise.",
            "A protected call captures, checks, and carries its cause.",
            "Silence with unproven ground is never a clean bill.",
        },
    },
    acts = {},
}
Boss.acts[1] = {
    id = "d9boss-act1",
    title = "The Muffled Watchman",
    diagnostic = true,
    contract = [[
watch(source, name, step_max) -> result | nil, err.
Repair the draft: preserve watch_bounded's complete result, never
swallow its channels. Validate text/name/steps through the adapter.

The privileged host adapter watch_bounded(source,name,step_max)
loads text in its own whitelist room, with name declared. It returns:
channel = clean / expected / invariant / compile / budget,
cause = original error object (nil only on clean), trace = traceback,
ended_by = complete / compile / steps / time, counted steps,
time_max_ms = 1000 (separate coarse wall-clock backstop).
Step budget must be integer 100..100000; source max 65536 bytes.
Returned nil, err means invalid input to the adapter.

Expected is a chunk returning nil, non-nil reason. Any other normal
return is clean (including false). A raise is invariant. The adapter
owns debug hooks: a fresh isolated thread, hook removed after every
run, thread closed. It lends bounded coroutines (max 32) and the road's bounded loader,
not debug. Child threads share the step count and are closed too.
The watchdog cannot recover errors a program ate: Act II must audit.
]],
    starter = [[
function watch(source, name, step_max)
    pcall(watch_bounded, source, name, step_max)
    return { channel = "clean" }
end
]],
    provides = { "watch" },
    tests = {
        {
            id = "v1",
            run = function(s)
                return s.watch("return true", "lamp", 10000).channel == "clean"
            end,
        },
        {
            id = "v2",
            run = function(s)
                local r = s.watch('return nil, {kind="expected",site="door",cause=false}', "door", 10000)
                return r.channel == "expected" and r.cause.kind == "expected" and r.cause.cause == false
            end,
        },
        {
            id = "v3",
            run = function(s)
                local r = s.watch('error({kind="invariant",site="gear",cause="broken"})', "gear", 10000)
                return r.channel == "invariant" and r.cause.site == "gear" and r.trace:find("gear", 1, true) ~= nil
            end,
        },
        {
            id = "v4",
            run = function(s)
                local r = s.watch("return false", "false-is-value", 10000)
                return r.channel == "clean" and r.time_max_ms == 1000 and r.ended_by == "complete"
            end,
        },
        {
            id = "a1",
            run = function(s)
                local r = s.watch("while true do end", "loop", 1000)
                local child = s.watch(
                    "local co=coroutine.create(function() while true do end end) coroutine.resume(co) return true",
                    "child",
                    1000
                )
                local nested =
                    s.watch('load_bounded("while true do end", "nested", {}, 100000) return true', "loader", 1000)
                return r.channel == "budget"
                    and r.ended_by == "steps"
                    and r.cause == "STEP_BUDGET"
                    and child.channel == "budget"
                    and nested.channel == "budget"
            end,
        },
        {
            id = "a2",
            run = function(s)
                local r = s.watch("local function f() return 1 + f() end return f()", "recursion", 1000)
                return r.channel == "budget"
                    and r.ended_by == "steps"
                    and s.watch("return 7", "after", 10000).channel == "clean"
            end,
        },
        {
            id = "a3",
            run = function(s)
                local r = s.watch("return (", "broken-source", 1000)
                local value, err = s.watch("return 1", "bad-budget", 0)
                return r.channel == "compile"
                    and r.cause:find("broken-source", 1, true) ~= nil
                    and value == nil
                    and type(err) == "string"
            end,
        },
        {
            id = "a4",
            run = function(s)
                local r = s.watch('error(function() error("must not call") end)', "opaque", 10000)
                return r.channel == "invariant" and type(r.cause) == "function"
            end,
        },
    },
    hints = {
        "The adapter already owns the privileged hook. Carry its result, not an invented clean bill.",
        "A nil adapter result is a refused call; a result with a failure channel is captured evidence.",
        "Do not stringify error objects. A function cause must remain data, never be called.",
    },
}
Boss.acts[2] = {
    id = "d9boss-act2",
    title = "The Clockmaker's Bell",
    diagnostic = true,
    contract = [[
Build Bell.run(cases) -> report | nil, err.
Cases: proven sequence of max 16 {name, source}; distinct names match
^[a-z][a-z0-9_-]*$, max 40 bytes; source max 65536 bytes.
Invalid external input refuses before any workload executes.
Run each through watch_bounded(source, name, 10000).
report.entries sorted by name, each {name, channel, cause, trace,
ended_by, unproven}; cause/trace preserve raw evidence.
report.text is deterministic, one line per case:
  name|channel|rendered_cause|audit
where audit is "proven" or "unproven:<comma-separated line numbers>".
Empty cases returns {entries={}, text=""}, a value, never an error.

Render causes safely: nil -> "-", strings unchanged, booleans and
numbers rendered; error objects -> kind@site: cause recursively,
max 8 links, cycles -> <limit>. Other types -> <type>. Use rawget:
never call a function or __tostring/__index handler. Replace CR, LF,
and | in rendered text with spaces; no addresses or tracebacks in
canonical text. Tracebacks remain in entries for diagnosis.

Static audit is deliberately conservative and line-oriented: every
line containing the literal 'pcall' (including xpcall) is unproven,
even in a comment/string or assigned to a variable. This includes
bare pcall sites; it NEVER certifies that a captured result was
checked. List line numbers ascending once each. A program that ate
its errors can run clean but remains unproven. No lexer/flow proof
is claimed. Keep source and workload bounded by named constants.

The diagnostic can run any earlier build supplied as a chunk with
its tests. Failures during a guest's own error handling are captured
as invariant failures. The privileged adapter's teardown is outside
guest code: a broken handler cannot eat the watchdog's evidence.
]],
    starter = [[
Bell = {}
function Bell.run(cases)
    return { entries = {}, text = "" }
end
]],
    provides = { "Bell" },
    tests = {
        {
            id = "v1",
            run = function(s)
                local r = s.Bell.run({})
                return type(r) == "table" and r.text == "" and #r.entries == 0
            end,
        },
        {
            id = "v2",
            run = function(s)
                local r = s.Bell.run({
                    { name = "z", source = "return true" },
                    { name = "a", source = 'return nil, "shut"' },
                })
                return r.text == "a|expected|shut|proven\nz|clean|-|proven"
                    and r.entries[1].name == "a"
                    and r.entries[1].cause == "shut"
            end,
        },
        {
            id = "v3",
            run = function(s)
                local r =
                    s.Bell.run({ { name = "gear", source = 'error({kind="invariant",site="gear",cause="broken"})' } })
                return r.text == "gear|invariant|invariant@gear: broken|proven"
                    and r.entries[1].trace:find("gear", 1, true) ~= nil
            end,
        },
        {
            id = "v4",
            run = function(s)
                -- Earlier boss artifact, exercised as a complete chunk, not a quiz.
                local source = require("fixtures").boss_act2.solution
                    .. '\nlocal r=Ledger.new()\nassert(r:register("Ada", {lit=false}))\nassert(r:lookup("Ada").lit==false)\nreturn true'
                local r = s.Bell.run({ { name = "guest-ledger", source = source } })
                local again = s.Bell.run({ { name = "guest-ledger", source = source } })
                return r.text == "guest-ledger|clean|-|proven"
                    and r.text == again.text
                    and #r.entries == 1
                    and type(r.entries[1].trace) == "string"
            end,
        },
        {
            id = "a1",
            run = function(s)
                local r =
                    s.Bell.run({ { name = "muffled", source = 'pcall(function() error("hidden") end)\nreturn true' } })
                return r.text == "muffled|clean|-|unproven:1" and r.entries[1].unproven[1] == 1
            end,
        },
        {
            id = "a2",
            run = function(s)
                local r = s.Bell.run({
                    {
                        name = "handler",
                        source = 'local ok,err=xpcall(function() error("first") end,function() error("second") end)\nerror(err,0)',
                    },
                })
                return r.entries[1].channel == "invariant" and r.entries[1].unproven[1] == 1
            end,
        },
        {
            id = "a3",
            run = function(s)
                local r = s.Bell.run({ { name = "opaque", source = 'error(function() error("called") end)' } })
                local hostile = s.Bell.run({
                    {
                        name = "veiled",
                        source = 'error(setmetatable({}, {__index=function() error("read") end,__tostring=function() error("render") end}))',
                    },
                })
                return r.text == "opaque|invariant|<function>|proven"
                    and type(r.entries[1].cause) == "function"
                    and hostile.text == "veiled|invariant|<table>|proven"
            end,
        },
        {
            id = "a4",
            run = function(s)
                local a, e =
                    s.Bell.run({ { name = "same", source = "return true" }, { name = "same", source = "return true" } })
                local b, f = s.Bell.run({ { name = "bad|name", source = "return true" } })
                local r = s.Bell.run({ { name = "loop", source = "while true do end" } })
                return a == nil
                    and type(e) == "string"
                    and b == nil
                    and type(f) == "string"
                    and r.text == "loop|budget|STEP_BUDGET|proven"
            end,
        },
    },
    hints = {
        "Validate all cases first; then sort a copy by name before running or rendering.",
        "Keep raw objects and traces as evidence. Render a separate canonical account with a bounded, raw field walk.",
        "A static audit marks unproven ground. A clean execution cannot prove a swallowed failure never happened.",
    },
}
for _, act in ipairs(Boss.acts) do
    for _, test in ipairs(act.tests) do
        test.kind = test.id:sub(1, 1) == "v" and "validation" or "adversarial"
        test.say = "The bell must carry the evidence: " .. test.id
    end
end
return Boss
