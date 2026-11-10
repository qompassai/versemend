-- BOSS of Domain 6 — The Ferryman Asleep.
-- Act 1 is a diagnosis: a provided scheduler that looks
-- finished carries the domain's two woven failure classes
-- — a resume attempted on a dead task treated as success
-- (the coroutine resumed wrong), and a task waking to a
-- stale handle (the handle outlived the yield that made
-- it). The player diagnoses and repairs both before the
-- trial build begins.
-- Act 2 is the build: the Timetable, a cooperative
-- scheduler raised to a small operating system for
-- journeys — priorities, bounded queues, budgets,
-- cancellation, an honest status ledger — Domain 3's
-- Sealed Letter Kit delivering its events, Domain 5's
-- Ferryman's Token providing its walks.
local Boss6 = {
    id = "d6boss",
    domain = 6,
    title = "The Ferryman Asleep",
    master = "The Ferryman",
    brief = {
        "The Ferryman sleeps at his post, and the river's",
        "timetable — kept by a scheduler that looks finished",
        "— has begun to lie: it reports crossings that never",
        "happened, for a resume on a dead task is counted a",
        "success, and a task may wake holding a handle the",
        "river has already taken back.",
        "",
        "Diagnose the sleeping scheduler, set its refusals",
        "honest — then build the Timetable itself, so the",
        "river's work is carried in turns, by priority,",
        "inside stated bounds, and cancelled cleanly.",
    },
    demo = {
        {
            title = "The resume that lied",
            lines = {
                "A resume attempted on a dead task is not a",
                "crossing. The honest scheduler refuses it,",
                "by name: nil, and the reason. A success",
                "reported for work that never ran is the",
                "coroutine resumed wrong.",
            },
            boxes = {
                { text = "resume", sub = "on a dead task" },
                { text = "nil, err", sub = "the honest refusal" },
                { text = "ledger", sub = "says what happened" },
            },
        },
        {
            title = "The stale handle",
            lines = {
                "A handle names a task at a generation. When",
                "the task is closed and its place taken again,",
                "the generation moves: an old handle, woken,",
                "is refused as stale — generation tokens are",
                "the road's answer, in full.",
            },
            boxes = {
                { text = "handle", sub = "name + generation" },
                { text = "invalidate", sub = "the generation moves" },
                { text = "stale", sub = "refused by name" },
            },
        },
    },
    loot = "The Timetable",
    codex = {
        title = "Check the shore before you push off.",
        lines = {
            "Look at what a resume will actually meet before",
            "you trust its answer: a dead task, a stale",
            "handle, a full queue. It works because the",
            "check is cheap and the crossing is not.",
        },
    },
    acts = {
        {
            id = "d6boss-act1",
            title = "The Scheduler That Lied",
            contract = [[make_task(source) -> handle
  source is an array of values (the task yields each in
  order, then returns) or a function used as the
  coroutine body. The handle is a table; its generation
  starts at 1.
resume_task(handle) -> true, value | true, nil | nil, err
  One resume. If the task yields, true and the value.
  If that resume finishes the task, true and nil. If
  the task errors, nil and the error's message. If the
  task is ALREADY dead when called, the documented
  refusal: nil, "task is dead" — a resume on a dead
  task is never a success.
task_status(handle) -> "suspended" | "dead"
  The coroutine's honest status.
invalidate_task(handle) -> the new generation
  Bumps the handle's generation: every token minted
  before this call is now stale.
wake_task(handle, generation) -> true | nil, err
  True only when generation is the handle's current
  generation; otherwise nil, "stale handle".]],
            starter = [[-- The Scheduler That Lied (Boss of Domain 6, first act) — repair
-- Contract: make_task / resume_task / task_status /
-- invalidate_task / wake_task (see the act's contract)
function make_task(source)
    local body
    if type(source) == "function" then
        body = source
    else
        body = function()
            for _, value in ipairs(source) do
                coroutine.yield(value)
            end
        end
    end
    return { co = coroutine.create(body), generation = 1 }
end

function resume_task(handle)
    -- the seam is here: a dead task is resumed anyway,
    -- and whatever comes back is reported as a success —
    -- the crossing that never happened, counted
    local ok, value = coroutine.resume(handle.co)
    if not ok then return nil, tostring(value) end
    return true, value
end

function task_status(handle)
    return coroutine.status(handle.co)
end

function invalidate_task(handle)
    handle.generation = handle.generation + 1
    return handle.generation
end

function wake_task(handle, generation)
    -- the seam is here: the generation is never checked,
    -- so a handle from before the invalidation wakes as
    -- if nothing had happened to it
    return true
end
]],
            provides = {
                "make_task",
                "resume_task",
                "task_status",
                "invalidate_task",
                "wake_task",
            },
            tests = {
                {
                    id = "v1",
                    kind = "validation",
                    say = "A task yields its values in order, one per resume.",
                    run = function(env)
                        local h = env.make_task({ "a", "b" })
                        local ok1, v1 = env.resume_task(h)
                        local ok2, v2 = env.resume_task(h)
                        return ok1 == true and v1 == "a" and ok2 == true and v2 == "b"
                    end,
                },
                {
                    id = "v2",
                    kind = "validation",
                    say = "The finishing resume answers true and nil, and the status afterwards is honestly dead.",
                    run = function(env)
                        local h = env.make_task({ "a" })
                        env.resume_task(h)
                        local ok, v = env.resume_task(h)
                        return ok == true and v == nil and env.task_status(h) == "dead"
                    end,
                },
                {
                    id = "v3",
                    kind = "validation",
                    say = "A handle wakes with its current generation, and invalidation answers the new generation.",
                    run = function(env)
                        local h = env.make_task({ "a" })
                        local gen = env.invalidate_task(h)
                        return gen == 2 and env.wake_task(h, 2) == true
                    end,
                },
                {
                    id = "a1",
                    kind = "adversarial",
                    say = "A resume attempted on a dead task is refused by name — never counted a success.",
                    run = function(env)
                        local h = env.make_task({})
                        env.resume_task(h)
                        local ok, err = env.resume_task(h)
                        return ok == nil and err == "task is dead"
                    end,
                },
                {
                    id = "a2",
                    kind = "adversarial",
                    say = "A handle from before an invalidation is stale, and is refused by name when it wakes.",
                    run = function(env)
                        local h = env.make_task({ "a" })
                        env.invalidate_task(h)
                        local ok, err = env.wake_task(h, 1)
                        return ok == nil and err == "stale handle"
                    end,
                },
                {
                    id = "a3",
                    kind = "adversarial",
                    say = "A task that errors is reported as nil with its error's message — not as a success, not as a crash.",
                    run = function(env)
                        local h = env.make_task(function()
                            error("the rope snaps")
                        end)
                        local ok, err = env.resume_task(h)
                        return ok == nil and tostring(err):find("the rope snaps", 1, true) ~= nil
                    end,
                },
            },
            hints = {
                "Check the shore before you push off: resume_task asks the status first, and a task already dead is refused before any resume is attempted.",
                "The generation lives on the handle: wake_task compares the caller's token against it and refuses any other by name.",
                "A task's own error still arrives as resume's second value — report it; only the dead-task resume is the lie.",
            },
        },
    },
}

-- Boss6 Act 2: The Timetable — the scheduler library.
Boss6.acts[2] = {
    id = "d6boss-act2",
    title = "The Timetable",
    contract = [[Timetable — the scheduler library. Timetable.QUEUE_MAX
  is 4 and Timetable.SLICE_MAX is 32: no task is resumed
  more than SLICE_MAX times in one run, and the queue
  between tasks never holds more than QUEUE_MAX items.

Timetable.contract_note() -> the honesty contract, in
  words: the scheduler cannot preempt a task that never
  yields; cooperation is the tasks' duty, and the slice
  budget is the road's provided means. The note is part
  of the surface — the boss grades its honesty.

Timetable.new() -> tt
tt:add(name, priority, fn, cleanup?) -> true | nil, err
  Registers a task. priority is a whole number; lower
  runs earlier in each round; equal priorities run in
  registration order. fn is the coroutine body: it
  yields values, which the run records. cleanup, when
  given, runs exactly once when the task leaves the
  scheduler — by finishing, failing, cancellation, or
  teardown, whichever comes first. A name already
  registered is refused; re-adding a cancelled or
  finished name mints a new generation for it.
tt:resume_one(name) -> true, value | true, nil | nil, err
  One honest resume, under the Act 1 law: a dead task
  is refused with nil, "task is dead".
tt:run() -> the trace: "name:value" entries joined by
  ",", in the order the resumes yielded them. Rounds
  run by (priority, registration); each live task is
  resumed once per round until every task has left.
  A task that errors is failed: its error is captured
  and recorded, the others complete. A task past its
  slice budget is failed with "slice budget exceeded".
tt:status(name) -> "suspended" | "dead" | "failed" |
  "cancelled" | nil, err
tt:error_of(name) -> the recorded error | nil
tt:ledger() -> "name:status" entries in registration
  order, joined by "," — the honest status ledger.
tt:cleanups(name) -> how many times the task's cleanup
  has run (0 for a task that named none).
tt:cancel(name) -> true | nil, err
  Cancels a live task: its cleanup runs, exactly once.
  Cancelling a task that has already left is refused.
tt:generation(name) -> the task's current generation
tt:check_handle(name, generation) -> true | nil, err
  The stale-handle law: any generation but the current
  one is refused with nil, "stale handle".
tt:enqueue(item) -> true | nil, "queue full"
tt:dequeue() -> the oldest queued item | nil
tt:queue_size() -> the queue's kept count
tt:on(event, handler) -> token; tt:off(token) -> true
  The Sealed Letter Kit's shape, kept: handlers for
  "task_done", "task_failed", "task_cancelled" are
  called in registration order with (event, name) as
  the event is dispatched, after the task has left.
tt:teardown() -> the names cancelled by this call, in
  registration order, joined by "," ("" when none).]],
    starter = [[-- The Timetable (Boss of Domain 6, second act) — repair
-- Contract: Timetable (see the act's contract)
Timetable = { QUEUE_MAX = 4, SLICE_MAX = 32 }

function Timetable.contract_note()
    return "This scheduler cannot preempt a task that never yields. "
        .. "Cooperation is the tasks' duty: a task yields, or it "
        .. "holds the river. The slice budget is the road's "
        .. "provided means — a task past it is failed, by name."
end

local TimetableMT = { __index = Timetable }

function Timetable.new()
    local tt = setmetatable({}, TimetableMT)
    tt.tasks = {}
    tt.order = {}
    tt.queue = {}
    tt.handlers = {}
    tt.next_token = 0
    return tt
end

function Timetable:add(name, priority, fn, cleanup)
    if type(name) ~= "string" or name == "" then
        return nil, "a task needs a name"
    end
    if type(priority) ~= "number" or priority % 1 ~= 0 then
        return nil, "a priority is a whole number"
    end
    if type(fn) ~= "function" then
        return nil, "a task needs a function"
    end
    local existing = self.tasks[name]
    if existing and existing.state == "suspended" then
        return nil, "that task is already registered"
    end
    local generation = existing and (existing.generation + 1) or 1
    if not existing then
        self.order[#self.order + 1] = name
    end
    self.tasks[name] = {
        name = name, priority = priority,
        co = coroutine.create(fn), cleanup = cleanup,
        state = "suspended", resumes = 0, cleanups = 0,
        generation = generation, err = nil, cleaned = false,
    }
    return true
end

function Timetable:_leave(task, state, err)
    task.state = state
    task.err = err
    if task.cleanup and not task.cleaned then
        task.cleaned = true
        task.cleanups = task.cleanups + 1
        task.cleanup()
    end
    local event = (state == "dead" and "task_done")
        or (state == "failed" and "task_failed")
        or (state == "cancelled" and "task_cancelled")
    if event then
        for _, h in ipairs(self.handlers) do
            if h.event == event then h.fn(event, task.name) end
        end
    end
end

function Timetable:resume_one(name)
    local task = self.tasks[name]
    if task == nil then return nil, "no such task" end
    if task.state ~= "suspended" then
        return nil, "task is dead"
    end
    if task.resumes >= Timetable.SLICE_MAX then
        self:_leave(task, "failed", "slice budget exceeded")
        return nil, "slice budget exceeded"
    end
    task.resumes = task.resumes + 1
    local ok, value = coroutine.resume(task.co)
    if not ok then
        self:_leave(task, "failed", tostring(value))
        return nil, tostring(value)
    end
    if coroutine.status(task.co) == "dead" then
        self:_leave(task, "dead")
        return true, nil
    end
    return true, value
end

function Timetable:_round_order()
    local live = {}
    for _, name in ipairs(self.order) do
        local task = self.tasks[name]
        if task.state == "suspended" then live[#live + 1] = task end
    end
    -- the seam is here: the round runs in registration
    -- order alone — priority, the timetable's whole
    -- law of precedence, is never consulted
    return live
end

function Timetable:run()
    local trace = {}
    while true do
        local live = self:_round_order()
        if #live == 0 then break end
        for _, task in ipairs(live) do
            if task.state == "suspended" then
                local ok, value = self:resume_one(task.name)
                if ok and value ~= nil then
                    trace[#trace + 1] = task.name .. ":" .. tostring(value)
                end
            end
        end
    end
    return table.concat(trace, ",")
end

function Timetable:status(name)
    local task = self.tasks[name]
    if task == nil then return nil, "no such task" end
    return task.state
end

function Timetable:error_of(name)
    local task = self.tasks[name]
    if task == nil then return nil end
    return task.err
end

function Timetable:ledger()
    local parts = {}
    for _, name in ipairs(self.order) do
        parts[#parts + 1] = name .. ":" .. self.tasks[name].state
    end
    return table.concat(parts, ",")
end

function Timetable:cleanups(name)
    local task = self.tasks[name]
    if task == nil then return 0 end
    return task.cleanups
end

function Timetable:cancel(name)
    local task = self.tasks[name]
    if task == nil then return nil, "no such task" end
    if task.state ~= "suspended" then
        return nil, "that task has already left"
    end
    self:_leave(task, "cancelled")
    return true
end

function Timetable:generation(name)
    local task = self.tasks[name]
    if task == nil then return nil end
    return task.generation
end

function Timetable:check_handle(name, generation)
    local task = self.tasks[name]
    if task == nil then return nil, "no such task" end
    if generation ~= task.generation then
        return nil, "stale handle"
    end
    return true
end

function Timetable:enqueue(item)
    if #self.queue >= Timetable.QUEUE_MAX then
        return nil, "queue full"
    end
    self.queue[#self.queue + 1] = item
    return true
end

function Timetable:dequeue()
    if #self.queue == 0 then return nil end
    return table.remove(self.queue, 1)
end

function Timetable:queue_size()
    return #self.queue
end

function Timetable:on(event, handler)
    self.next_token = self.next_token + 1
    self.handlers[#self.handlers + 1] = {
        token = self.next_token, event = event, fn = handler,
    }
    return self.next_token
end

function Timetable:off(token)
    for i, h in ipairs(self.handlers) do
        if h.token == token then
            table.remove(self.handlers, i)
            return true
        end
    end
    return true
end

function Timetable:teardown()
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
]],
    provides = { "Timetable" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "Priority orders the round: the lower number runs earlier, whatever the registration order.",
            run = function(env)
                local tt = env.Timetable.new()
                tt:add("slow", 2, function()
                    coroutine.yield("s1")
                end)
                tt:add("swift", 1, function()
                    coroutine.yield("w1")
                end)
                return tt:run() == "swift:w1,slow:s1"
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "Equal priorities keep the rotation: registration order, round by round, to the end.",
            run = function(env)
                local tt = env.Timetable.new()
                tt:add("a", 1, function()
                    coroutine.yield("a1")
                    coroutine.yield("a2")
                end)
                tt:add("b", 1, function()
                    coroutine.yield("b1")
                end)
                return tt:run() == "a:a1,b:b1,a:a2"
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "The pipeline holds against its reference: three tasks hand three loads down the river, in order.",
            run = function(env)
                local tt = env.Timetable.new()
                tt:add("source", 1, function()
                    for _, v in ipairs({ 1, 2, 3 }) do
                        tt:enqueue(v)
                        coroutine.yield("put" .. v)
                    end
                end)
                tt:add("ferry", 2, function()
                    for _ = 1, 3 do
                        coroutine.yield("cross")
                    end
                end)
                local trace = tt:run()
                local drained = {}
                while true do
                    local item = tt:dequeue()
                    if item == nil then
                        break
                    end
                    drained[#drained + 1] = item
                end
                return trace == "source:put1,ferry:cross,source:put2," .. "ferry:cross,source:put3,ferry:cross"
                    and table.concat(drained, ",") == "1,2,3"
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "The ledger is honest after a run: every task's state, in registration order.",
            run = function(env)
                local tt = env.Timetable.new()
                tt:add("a", 1, function()
                    coroutine.yield("x")
                end)
                tt:add("b", 1, function()
                    error("boom")
                end)
                tt:run()
                return tt:ledger() == "a:dead,b:failed" and tt:status("a") == "dead"
            end,
        },
        {
            id = "v5",
            kind = "validation",
            say = "The Letter Kit's shape is kept: done and failed events arrive as their tasks leave, with their names.",
            run = function(env)
                local tt = env.Timetable.new()
                local seen = {}
                tt:on("task_done", function(_, name)
                    seen[#seen + 1] = "done:" .. name
                end)
                tt:on("task_failed", function(_, name)
                    seen[#seen + 1] = "failed:" .. name
                end)
                tt:add("a", 1, function()
                    coroutine.yield("x")
                end)
                tt:add("b", 1, function()
                    error("boom")
                end)
                tt:run()
                return table.concat(seen, ",") == "failed:b,done:a"
            end,
        },
        {
            id = "v6",
            kind = "validation",
            say = "The honesty contract is on the surface: it names what the scheduler cannot do, in words.",
            run = function(env)
                local note = env.Timetable.contract_note()
                return note:find("cannot preempt", 1, true) ~= nil
                    and note:find("Cooperation is the tasks' duty", 1, true) ~= nil
                    and env.Timetable.QUEUE_MAX == 4
                    and env.Timetable.SLICE_MAX == 32
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "A resume attempted on a dead task returns the documented refusal — the Act 1 law, kept by the library.",
            run = function(env)
                local tt = env.Timetable.new()
                tt:add("a", 1, function()
                    coroutine.yield("x")
                end)
                tt:run()
                local ok, err = tt:resume_one("a")
                return ok == nil and err == "task is dead"
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "The queue floods no further than QUEUE_MAX: the fifth item is refused, and the four kept stand in order.",
            run = function(env)
                local tt = env.Timetable.new()
                for i = 1, 4 do
                    if tt:enqueue(i) ~= true then
                        return false
                    end
                end
                local ok, err = tt:enqueue(5)
                if ok ~= nil or err ~= "queue full" then
                    return false
                end
                if tt:queue_size() ~= 4 then
                    return false
                end
                return tt:dequeue() == 1 and tt:dequeue() == 2
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "A task that never yields completes in its one resume — the scheduler does not pretend it was preempted.",
            run = function(env)
                local tt = env.Timetable.new()
                tt:add("stone", 1, function()
                    return 42
                end)
                tt:add("a", 1, function()
                    coroutine.yield("x")
                end)
                local trace = tt:run()
                return trace == "a:x" and tt:status("stone") == "dead"
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "The stale handle is refused in the library too: a generation from before a re-adding no longer wakes.",
            run = function(env)
                local tt = env.Timetable.new()
                tt:add("a", 1, function()
                    coroutine.yield("x")
                end)
                local gen = tt:generation("a")
                tt:cancel("a")
                tt:add("a", 1, function()
                    coroutine.yield("y")
                end)
                local ok, err = tt:check_handle("a", gen)
                return ok == nil and err == "stale handle" and tt:check_handle("a", gen + 1) == true
            end,
        },
        {
            id = "a5",
            kind = "adversarial",
            say = "Cancellation cleans up exactly once: cancel, cancel again, teardown — the counter stands at one.",
            run = function(env)
                local tt = env.Timetable.new()
                local cleaned = 0
                tt:add("a", 1, function()
                    coroutine.yield("x")
                    coroutine.yield("y")
                end, function()
                    cleaned = cleaned + 1
                end)
                tt:resume_one("a")
                if tt:cancel("a") ~= true then
                    return false
                end
                tt:cancel("a")
                tt:teardown()
                return cleaned == 1 and tt:cleanups("a") == 1 and tt:status("a") == "cancelled"
            end,
        },
        {
            id = "a6",
            kind = "adversarial",
            say = "A poisoned task fails alone: its error is in the ledger with the object intact, and the others complete.",
            run = function(env)
                local tt = env.Timetable.new()
                tt:add("bad", 1, function()
                    error("the rope snaps")
                end)
                tt:add("good", 1, function()
                    coroutine.yield("g1")
                end)
                local trace = tt:run()
                local err = tt:error_of("bad")
                return trace == "good:g1"
                    and tt:status("bad") == "failed"
                    and tostring(err):find("the rope snaps", 1, true) ~= nil
            end,
        },
    },
    hints = {
        "The round's order is a sort, not a hope: collect the live tasks, order them by priority and then by registration, and resume in that order.",
        "Every refusal in this act was taught in Act 1: check the shore — the task's state — before you push off with a resume.",
        "A task leaves exactly once: one private door marks its state, runs its cleanup under a guard, and dispatches its event — finish, fail, cancel, and teardown all walk through it.",
    },
}

return Boss6
