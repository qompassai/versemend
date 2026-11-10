-- BOSS of Domain 5 — The Stair That Forgets Its Steps.
-- Act 1 is a diagnosis: the boss's first servant is an
-- iterator whose state never advances — the endless
-- journey, this domain's failure class. The player
-- diagnoses why boundedness is a contract, not a hope,
-- and sets the stair climbing again.
-- Act 2 is the build: the Ferryman's Token, an iteration
-- toolkit — stateless, closure, and coroutine forms of
-- the road's standard walks under one shared behaviour
-- contract, each form with its cost and ownership stated.
local Boss5 = {
    id = "d5boss",
    domain = 5,
    title = "The Stair That Forgets Its Steps",
    master = "The Ferryman",
    brief = {
        "At the river's head stands a stair the Ferryman built",
        "in his youth, and its first servant has gone wrong: it",
        "offers the same step forever, and a traveller who",
        "trusts it walks one step for all eternity. The endless",
        "journey is not a slow journey — it is a broken",
        "contract: boundedness was hoped for, never stated.",
        "",
        "Diagnose the servant, set the stair climbing again —",
        "then build the Ferryman's own toolkit, so that every",
        "journey on this road states its length.",
    },
    demo = {
        {
            title = "The step that never advances",
            lines = {
                "The servant answers every pull with the first",
                "step. Its state never advances, so its journey",
                "never ends: the failure is in the contract's",
                "keeping, not in the traveller's patience.",
            },
            boxes = {
                { text = "step 1", sub = "the first answer" },
                { text = "step 1", sub = "the second answer" },
                { text = "step 1", sub = "forever" },
            },
        },
        {
            title = "The toolkit of journeys",
            lines = {
                "Five walks — filter, map-apply, window, chunk,",
                "interleave — in three forms each: stateless,",
                "closure, coroutine. One behaviour, three costs,",
                "every journey bounded by YIELD_MAX.",
            },
            boxes = {
                { text = "stateless", sub = "no boat at all" },
                { text = "closure", sub = "a boat per journey" },
                { text = "coroutine", sub = "a thread per journey" },
            },
        },
    },
    loot = "The Ferryman's Token",
    codex = {
        title = "A journey states its length",
        lines = {
            "Know how a walk ends before you take it. It works",
            "because a bound stated in the contract is a promise",
            "the traveller can hold; a bound merely hoped for is",
            "the endless journey wearing a friendly face.",
        },
    },
    acts = {
        {
            id = "d5boss-act1",
            title = "The Servant Who Stands Still",
            contract = [[The stair is a sequence of step names.
stair_step(state, control) -> next_control, step | nil
  The protocol's step over the stair: state is the
  stair (an array of step names), control the index of
  the last step yielded (0 before the first). Each call
  ADVANCES: it returns control + 1 and that step, or nil
  when the stair is climbed — and nil on every later
  call. A control at or past the top answers nil.
stair_bound(steps) -> the stair's proclaimed length,
  the number of steps a climb will yield.
climb(steps) -> the climb's trace: "1:lamp,2:rope,
  3:key" — index, colon, step name, joined by commas,
  walked by the generic for over stair_step. An empty
  stair traces "".]],
            starter = [[-- The Servant Who Stands Still (Boss of Domain 5, first act) — repair
-- Contract: stair_step / stair_bound / climb (see the act's contract)
function stair_step(state, control)
    -- the seam is here: the servant never advances —
    -- it answers the step AT the control, and returns
    -- the control unchanged, so every pull is answered
    -- with the same step, forever. The endless journey
    -- is this one line, repeated.
    if control >= #state then return nil end
    return control, state[control + 1]
end

function stair_bound(steps)
    return #steps
end

function climb(steps)
    local parts = {}
    for index, step in stair_step, steps, 0 do
        parts[#parts + 1] = index .. ":" .. step
    end
    return table.concat(parts, ",")
end
]],
            provides = { "stair_step", "stair_bound", "climb" },
            tests = {
                {
                    id = "v1",
                    kind = "validation",
                    say = "The servant advances: called with control 0 it answers 1 and the first step, then 2 and the second.",
                    run = function(env)
                        local steps = { "lamp", "rope", "key" }
                        local c1, s1 = env.stair_step(steps, 0)
                        local c2, s2 = env.stair_step(steps, c1)
                        return c1 == 1 and s1 == "lamp" and c2 == 2 and s2 == "rope"
                    end,
                },
                {
                    id = "v2",
                    kind = "validation",
                    say = "The climb traces the whole stair, step for step.",
                    run = function(env)
                        return env.climb({ "lamp", "rope", "key" }) == "1:lamp,2:rope,3:key"
                    end,
                },
                {
                    id = "v3",
                    kind = "validation",
                    say = "The stair states its length, and the climb yields exactly that many steps — no more, no fewer.",
                    run = function(env)
                        local steps = { "a", "b", "c", "d" }
                        local n = 0
                        for _ in env.stair_step, steps, 0 do
                            n = n + 1
                        end
                        return env.stair_bound(steps) == 4 and n == 4
                    end,
                },
                {
                    id = "a1",
                    kind = "adversarial",
                    say = "At the top, the servant answers nil — and nil again when asked again.",
                    run = function(env)
                        local steps = { "lamp" }
                        return env.stair_step(steps, 1) == nil and env.stair_step(steps, 1) == nil
                    end,
                },
                {
                    id = "a2",
                    kind = "adversarial",
                    say = "A control from beyond the top is answered calmly: nil, not a invented step.",
                    run = function(env)
                        return env.stair_step({ "lamp", "rope" }, 99) == nil
                    end,
                },
                {
                    id = "a3",
                    kind = "adversarial",
                    say = "An empty stair climbs to an empty trace and proclaims a length of none.",
                    run = function(env)
                        return env.climb({}) == "" and env.stair_bound({}) == 0
                    end,
                },
            },
            hints = {
                "The step advances the control it returns: the next control is control + 1, and the step it yields is state at that next control.",
                "Boundedness is the contract: the step compares the control against the stair's own length and answers nil at the top — every pull, forever.",
                "climb and stair_bound are already honest. The whole fault is one servant who returns what he was given.",
            },
        },
    },
}

-- Boss5 Act 2: The Ferryman's Token — the iteration toolkit.
-- Shared drain helpers (test-side): a stateless walk returns
-- the protocol triple; closure and coroutine walks return
-- one iterator function. Both shapes drain into an array.

local function drain3(fn, state, control)
    local got = {}
    for _, v in fn, state, control do
        got[#got + 1] = v
        if #got > 1000 then
            break
        end
    end
    return got
end

local function drain1(fn)
    local got = {}
    for v in fn do
        got[#got + 1] = v
        if #got > 1000 then
            break
        end
    end
    return got
end

local function drain_form(toolkit, form, walk, ...)
    if form == "stateless" then
        return drain3(toolkit.stateless[walk](...))
    end
    return drain1(toolkit[form][walk](...))
end

Boss5.acts[2] = {
    id = "d5boss-act2",
    title = "The Ferryman's Token",
    contract = [[Toolkit — the iteration toolkit. Toolkit.YIELD_MAX
  is 128: no journey in the toolkit yields more, in any
  form; asked for more, it ends the journey (answers
  nil) — refusal, not drowning.

The road's standard walks, each in three forms:
  filter(pred, seq)     yields the values pred accepts
  map_apply(fn, seq)    yields fn(value) for each value
  window(seq, size)     yields fresh tables of size
                        consecutive values, sliding by
                        one, while a whole window
                        remains; a sequence shorter than
                        the window yields one short
                        window — the whole sequence
  chunk(seq, size)      yields fresh tables, marching
                        without overlap; the final chunk
                        may be short
  interleave(a, b)      yields a's and b's values in
                        turn; when one source ends, the
                        other walks on alone to its end
seq is an array; size a whole number of at least 1
(anything else is answered nil, err by window/chunk).

The three forms, and what each costs and owns:
  Toolkit.stateless.<walk>(...) -> fn, state, control
    One shared step function per walk; the factory
    allocates one state table per journey and nothing
    per step. Owns nothing; nothing to close.
  Toolkit.closure.<walk>(...) -> iterator function
    A fresh closure per journey; its upvalues are the
    journey's boat. Abandoning a journey abandons the
    boat with it; nothing to close.
  Toolkit.coroutine.<walk>(...) -> iterator function
    A thread per journey, walking in natural order.
    The journey owns the thread: a consumer who stops
    early — by choice or by error — drops the iterator,
    and the thread is collected with it. Nothing else
    is opened, so nothing else needs closing.]],
    starter = [[-- The Ferryman's Token (Boss of Domain 5, second act) — repair
-- Contract: Toolkit (see the act's contract)
Toolkit = { YIELD_MAX = 128 }

local function check_size(size)
  if type(size) ~= "number" or size % 1 ~= 0 or size < 1 then
    return nil, "a walk needs a whole size of at least one"
  end
  return true
end

-- stateless forms: one shared step function per walk
local function filter_step(state, control)
  local index = control
  while true do
    index = index + 1
    local value = state.seq[index]
    if value == nil then return nil end
    if state.yields >= Toolkit.YIELD_MAX then return nil end
    if state.pred(value) then
      state.yields = state.yields + 1
      return index, value
    end
  end
end

local function map_step(state, control)
  local index = control + 1
  local value = state.seq[index]
  if value == nil then return nil end
  if state.yields >= Toolkit.YIELD_MAX then return nil end
  state.yields = state.yields + 1
  return index, state.fn(value)
end

local function slice_step(state, control)
  local index = control + 1
  if state.yields >= Toolkit.YIELD_MAX then return nil end
  local first = (index - 1) * state.stride + 1
  if state.mode == "window" then
    first = index
    local last = math.max(1, #state.seq - state.size + 1)
    if index > last then return nil end
  end
  if first > #state.seq then return nil end
  local part = {}
  for j = 0, state.size - 1 do
    if state.seq[first + j] == nil then break end
    part[j + 1] = state.seq[first + j]
  end
  state.yields = state.yields + 1
  return index, part
end

local function interleave_step(state, control)
  -- the seam is here: when the shorter source ends,
  -- the journey ends with it — the longer source's
  -- remaining steps are never walked
  local index = control + 1
  if state.yields >= Toolkit.YIELD_MAX then return nil end
  local turn_a = (index % 2 == 1)
  local source = turn_a and state.a or state.b
  local at = math.floor((index + 1) / 2)
  local value = source[at]
  if value == nil then return nil end
  state.yields = state.yields + 1
  return index, value
end

Toolkit.stateless = {}
function Toolkit.stateless.filter(pred, seq)
  return filter_step, { seq = seq, pred = pred, yields = 0 }, 0
end
function Toolkit.stateless.map_apply(fn, seq)
  return map_step, { seq = seq, fn = fn, yields = 0 }, 0
end
function Toolkit.stateless.window(seq, size)
  local ok, err = check_size(size)
  if not ok then return nil, err end
  return slice_step, { seq = seq, size = size, mode = "window",
    stride = 1, yields = 0 }, 0
end
function Toolkit.stateless.chunk(seq, size)
  local ok, err = check_size(size)
  if not ok then return nil, err end
  return slice_step, { seq = seq, size = size, mode = "chunk",
    stride = size, yields = 0 }, 0
end
function Toolkit.stateless.interleave(a, b)
  return interleave_step, { a = a, b = b, yields = 0 }, 0
end

-- closure forms: a fresh iterator function per journey
local function closure_walk(driver)
  local yields = 0
  return function()
    if yields >= Toolkit.YIELD_MAX then return nil end
    local value = driver()
    if value == nil then return nil end
    yields = yields + 1
    return value
  end
end

Toolkit.closure = {}
function Toolkit.closure.filter(pred, seq)
  local index = 0
  return closure_walk(function()
    while true do
      index = index + 1
      local value = seq[index]
      if value == nil then return nil end
      if pred(value) then return value end
    end
  end)
end
function Toolkit.closure.map_apply(fn, seq)
  local index = 0
  return closure_walk(function()
    index = index + 1
    local value = seq[index]
    if value == nil then return nil end
    return fn(value)
  end)
end
function Toolkit.closure.window(seq, size)
  local ok, err = check_size(size)
  if not ok then return nil, err end
  local index = 0
  local last = (#seq == 0) and 0 or math.max(1, #seq - size + 1)
  return closure_walk(function()
    index = index + 1
    if index > last then return nil end
    local part = {}
    for j = 0, size - 1 do
      if seq[index + j] == nil then break end
      part[j + 1] = seq[index + j]
    end
    return part
  end)
end
function Toolkit.closure.chunk(seq, size)
  local ok, err = check_size(size)
  if not ok then return nil, err end
  local index = 1
  return closure_walk(function()
    if index > #seq then return nil end
    local part = {}
    for j = 0, size - 1 do
      if seq[index + j] == nil then break end
      part[j + 1] = seq[index + j]
    end
    index = index + size
    return part
  end)
end
function Toolkit.closure.interleave(a, b)
  local ia, ib, turn_a = 0, 0, true
  return closure_walk(function()
    while true do
      if turn_a then
        ia = ia + 1
        turn_a = false
        if a[ia] ~= nil then return a[ia] end
        if ib >= #b then return nil end
      else
        ib = ib + 1
        turn_a = true
        if b[ib] ~= nil then return b[ib] end
        if ia >= #a then return nil end
      end
    end
  end)
end

-- coroutine forms: a thread per journey
local WALK_DONE = {}
local function coroutine_walk(walk_fn)
  return coroutine.wrap(function()
    local yields = 0
    local function emit(value)
      yields = yields + 1
      if yields > Toolkit.YIELD_MAX then error(WALK_DONE, 0) end
      coroutine.yield(value)
    end
    local ok, err = pcall(walk_fn, emit)
    if not ok and err ~= WALK_DONE then error(err, 0) end
  end)
end

Toolkit.coroutine = {}
function Toolkit.coroutine.filter(pred, seq)
  return coroutine_walk(function(emit)
    for _, value in ipairs(seq) do
      if pred(value) then emit(value) end
    end
  end)
end
function Toolkit.coroutine.map_apply(fn, seq)
  return coroutine_walk(function(emit)
    for _, value in ipairs(seq) do emit(fn(value)) end
  end)
end
function Toolkit.coroutine.window(seq, size)
  local ok, err = check_size(size)
  if not ok then return nil, err end
  return coroutine_walk(function(emit)
    local last = (#seq == 0) and 0 or math.max(1, #seq - size + 1)
    for index = 1, last do
      local part = {}
      for j = 0, size - 1 do
        if seq[index + j] == nil then break end
        part[j + 1] = seq[index + j]
      end
      emit(part)
    end
  end)
end
function Toolkit.coroutine.chunk(seq, size)
  local ok, err = check_size(size)
  if not ok then return nil, err end
  return coroutine_walk(function(emit)
    local index = 1
    while index <= #seq do
      local part = {}
      for j = 0, size - 1 do
        if seq[index + j] == nil then break end
        part[j + 1] = seq[index + j]
      end
      emit(part)
      index = index + size
    end
  end)
end
function Toolkit.coroutine.interleave(a, b)
  return coroutine_walk(function(emit)
    local ia, ib = 0, 0
    while ia < #a or ib < #b do
      if ia < #a then ia = ia + 1 emit(a[ia]) end
      if ib < #b then ib = ib + 1 emit(b[ib]) end
    end
  end)
end
]],
    provides = { "Toolkit" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "Filter agrees in all three forms: the even values of eight, in order.",
            run = function(env)
                local seq = { 1, 2, 3, 4, 5, 6, 7, 8 }
                local even = function(v)
                    return v % 2 == 0
                end
                for _, form in ipairs({ "stateless", "closure", "coroutine" }) do
                    local got = drain_form(env.Toolkit, form, "filter", even, seq)
                    if table.concat(got, ",") ~= "2,4,6,8" then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "Map-apply agrees in all three forms: each value doubled.",
            run = function(env)
                local double = function(v)
                    return v * 2
                end
                for _, form in ipairs({ "stateless", "closure", "coroutine" }) do
                    local got = drain_form(env.Toolkit, form, "map_apply", double, { 1, 2, 3 })
                    if table.concat(got, ",") ~= "2,4,6" then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "Window agrees in all three forms: sliding pairs over three values.",
            run = function(env)
                for _, form in ipairs({ "stateless", "closure", "coroutine" }) do
                    local got = drain_form(env.Toolkit, form, "window", { 1, 2, 3 }, 2)
                    local flat = {}
                    for _, w in ipairs(got) do
                        flat[#flat + 1] = table.concat(w, ",")
                    end
                    if table.concat(flat, ";") ~= "1,2;2,3" then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "Chunk agrees in all three forms: pairs marching, with a short final chunk.",
            run = function(env)
                for _, form in ipairs({ "stateless", "closure", "coroutine" }) do
                    local got = drain_form(env.Toolkit, form, "chunk", { 1, 2, 3, 4, 5 }, 2)
                    local flat = {}
                    for _, c in ipairs(got) do
                        flat[#flat + 1] = table.concat(c, ",")
                    end
                    if table.concat(flat, ";") ~= "1,2;3,4;5" then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "v5",
            kind = "validation",
            say = "Interleave agrees in all three forms: two short sources woven in turn.",
            run = function(env)
                for _, form in ipairs({ "stateless", "closure", "coroutine" }) do
                    local got = drain_form(env.Toolkit, form, "interleave", { 1, 3, 5 }, { 2, 4 })
                    if table.concat(got, ",") ~= "1,2,3,4,5" then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "v6",
            kind = "validation",
            say = "Empty sources yield nothing, in every walk and every form.",
            run = function(env)
                local yes = function()
                    return true
                end
                local idf = function(v)
                    return v
                end
                for _, form in ipairs({ "stateless", "closure", "coroutine" }) do
                    if #drain_form(env.Toolkit, form, "filter", yes, {}) ~= 0 then
                        return false
                    end
                    if #drain_form(env.Toolkit, form, "map_apply", idf, {}) ~= 0 then
                        return false
                    end
                    if #drain_form(env.Toolkit, form, "window", {}, 2) ~= 0 then
                        return false
                    end
                    if #drain_form(env.Toolkit, form, "chunk", {}, 2) ~= 0 then
                        return false
                    end
                    if #drain_form(env.Toolkit, form, "interleave", {}, {}) ~= 0 then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "Abandoned journeys poison nothing: a step taken and dropped, then a fresh journey walks whole — in every form.",
            run = function(env)
                local yes = function()
                    return true
                end
                local seq = { 5, 6, 7 }
                for _, form in ipairs({ "stateless", "closure", "coroutine" }) do
                    if form == "stateless" then
                        local fn, st, ctl = env.Toolkit.stateless.filter(yes, seq)
                        fn(st, ctl)
                    else
                        local it = env.Toolkit[form].filter(yes, seq)
                        it()
                    end
                    local got = drain_form(env.Toolkit, form, "filter", yes, seq)
                    if table.concat(got, ",") ~= "5,6,7" then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "A consumer who errors mid-journey releases the journey: the next journey in the same form walks clean.",
            run = function(env)
                local yes = function()
                    return true
                end
                local seq = { 1, 2, 3 }
                for _, form in ipairs({ "closure", "coroutine" }) do
                    local ok = pcall(function()
                        for _ in env.Toolkit[form].filter(yes, seq) do
                            error("the traveller falls")
                        end
                    end)
                    if ok then
                        return false
                    end
                    local got = drain_form(env.Toolkit, form, "filter", yes, seq)
                    if table.concat(got, ",") ~= "1,2,3" then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "Asked to run past YIELD_MAX, every form refuses the same way: exactly the stated length of yields, then the journey ends.",
            run = function(env)
                local seq = {}
                for i = 1, 200 do
                    seq[i] = i
                end
                local yes = function()
                    return true
                end
                for _, form in ipairs({ "stateless", "closure", "coroutine" }) do
                    local got = drain_form(env.Toolkit, form, "filter", yes, seq)
                    if #got ~= env.Toolkit.YIELD_MAX then
                        return false
                    end
                end
                return env.Toolkit.YIELD_MAX == 128
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "A window larger than its source yields one short window, then ends — in every form.",
            run = function(env)
                for _, form in ipairs({ "stateless", "closure", "coroutine" }) do
                    local got = drain_form(env.Toolkit, form, "window", { 1, 2 }, 9)
                    if #got ~= 1 or got[1][1] ~= 1 or got[1][2] ~= 2 then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "a5",
            kind = "adversarial",
            say = "Interleave walks the longer source to its end after the shorter is done — and an empty partner is no obstacle.",
            run = function(env)
                for _, form in ipairs({ "stateless", "closure", "coroutine" }) do
                    local got = drain_form(env.Toolkit, form, "interleave", { 1 }, { 2, 3, 4 })
                    if table.concat(got, ",") ~= "1,2,3,4" then
                        return false
                    end
                    local solo = drain_form(env.Toolkit, form, "interleave", {}, { 7, 8 })
                    if table.concat(solo, ",") ~= "7,8" then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "a6",
            kind = "adversarial",
            say = "The forms keep their natures: the stateless factory returns one shared step function, while two closure journeys are two different functions.",
            run = function(env)
                local yes = function()
                    return true
                end
                local f1 = env.Toolkit.stateless.filter(yes, { 1 })
                local f2 = env.Toolkit.stateless.filter(yes, { 2 })
                local c1 = env.Toolkit.closure.filter(yes, { 1 })
                local c2 = env.Toolkit.closure.filter(yes, { 1 })
                return f1 == f2 and c1 ~= c2
            end,
        },
    },
    hints = {
        "Interleave must not end when one source ends: track how far each source has walked, and let the survivor walk on alone until it too is done.",
        "The bound lives in one place per form: count the yields, and when the count reaches Toolkit.YIELD_MAX the journey ends — the same refusal in all three forms.",
        "A stateless walk carries pred, fn, or size in its state table (allocated once at the factory); its step function is one shared local per walk, returned identically every time.",
    },
}

return Boss5
