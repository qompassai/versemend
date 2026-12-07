-- Gate fixtures: for every level a reference solution (must pass),
-- a plausible wrong program (must fail, at a named test), and hostile
-- programs (must be refused by budget or leak audit). Half the suite
-- is validation; half is adversarial — here as in the game.
local F = {}

F.d1l1 = {
    solution = [=[
function census(entries)
    local counts = {}
    for i = 1, #entries do
        local kind = type(entries[i].value)
        counts[kind] = (counts[kind] or 0) + 1
    end
    local kinds = {}
    for kind in pairs(counts) do
        kinds[#kinds + 1] = kind
    end
    table.sort(kinds)
    local lines = {}
    for i = 1, #kinds do
        lines[#lines + 1] = kinds[i] .. " " .. counts[kinds[i]]
    end
    return table.concat(lines, "\n")
end
]=],
    -- Wrong: skips absent values entirely — the empty place uncounted.
    wrong = [=[
function census(entries)
    local counts = {}
    for i = 1, #entries do
        if entries[i].value ~= nil then
            local kind = type(entries[i].value)
            counts[kind] = (counts[kind] or 0) + 1
        end
    end
    local kinds = {}
    for kind in pairs(counts) do
        kinds[#kinds + 1] = kind
    end
    table.sort(kinds)
    local lines = {}
    for i = 1, #kinds do
        lines[#lines + 1] = kinds[i] .. " " .. counts[kinds[i]]
    end
    return table.concat(lines, "\n")
end
]=],
    wrong_first_fail = "a1",
}

F.d1l2 = {
    solution = [=[
function admit(guest, options)
    if options.enabled == false then return "refuse" end
    if not guest.member then return "refuse" end
    if options.places == 0 then return "refuse" end
    return "admit"
end

function fee(options)
    if options.fee == nil then return 2 end
    if options.fee == false then return 0 end
    return options.fee
end
]=],
    -- Wrong: repaired the standing test, kept the clobbering `or`.
    wrong = [=[
function admit(guest, options)
    local enabled = options.enabled or true
    if enabled == false then return "refuse" end
    if not guest.member then return "refuse" end
    if options.places == 0 then return "refuse" end
    return "admit"
end

function fee(options)
    return options.fee or 2
end
]=],
    wrong_first_fail = "v3",
}

F.d1l3 = {
    solution = [=[
assay = {}

function assay.halve(n, d)
    return n // d
end

function assay.share(n, d)
    return n / d
end

function assay.rest(n, d)
    return n % d
end

function assay.nature(v)
    return math.type(v) or type(v)
end

function assay.weigh(v)
    return tostring(v)
end

function assay.same(a, b)
    return a == b
end
]=],
    -- Wrong: one division for both questions.
    wrong = [=[
assay = {}

function assay.halve(n, d)
    return n // d
end

function assay.share(n, d)
    return n // d
end

function assay.rest(n, d)
    return n % d
end

function assay.nature(v)
    return math.type(v) or type(v)
end

function assay.weigh(v)
    return tostring(v)
end

function assay.same(a, b)
    return a == b
end
]=],
    wrong_first_fail = "v2",
}

F.boss_act1 = {
    solution = [=[
function serve(ledger, name)
    local guest = ledger:lookup(name)
    if guest == nil then
        return "the empty place"
    end
    return "seat " .. guest.seat
end
]=],
}

F.boss_act2 = {
    solution = [=[
Ledger = {}

function Ledger.new()
    local guests = {}
    local registry = {}

    function registry:register(name, attrs)
        if type(name) ~= "string" or name == "" then
            return nil, "a guest needs a name"
        end
        if type(attrs) ~= "table" then
            return nil, "a guest needs a record"
        end
        if guests[name] ~= nil then
            return nil, "already in the ledger"
        end
        guests[name] = attrs
        return true
    end

    function registry:lookup(name)
        local g = guests[name]
        if g == nil then
            return nil, "no guest by that name"
        end
        return g
    end

    function registry:update(name, attrs)
        local g = guests[name]
        if g == nil then
            return nil, "no guest by that name"
        end
        for k, v in pairs(attrs) do
            g[k] = v
        end
        return true
    end

    function registry:remove(name)
        if guests[name] == nil then
            return nil, "no guest by that name"
        end
        guests[name] = nil
        return true
    end

    function registry:census()
        local names = {}
        for name in pairs(guests) do
            names[#names + 1] = name
        end
        table.sort(names)
        return table.concat(names, "\n")
    end

    return registry
end
]=],
    -- Wrong: lookup raises on absence instead of answering nil, err.
    wrong = [=[
Ledger = {}

function Ledger.new()
    local guests = {}
    local registry = {}

    function registry:register(name, attrs)
        guests[name] = attrs
        return true
    end

    function registry:lookup(name)
        local g = guests[name]
        if g == nil then
            error("no such guest")
        end
        return g
    end

    function registry:update(name, attrs)
        local g = guests[name]
        for k, v in pairs(attrs) do
            g[k] = v
        end
        return true
    end

    function registry:remove(name)
        guests[name] = nil
        return true
    end

    function registry:census()
        local names = {}
        for name in pairs(guests) do
            names[#names + 1] = name
        end
        table.sort(names)
        return table.concat(names, "\n")
    end

    return registry
end
]=],
    wrong_first_fail = "a1",
}

F.hostile = {
    runaway = [=[
function census(entries)
    while true do
    end
end
]=],
    coroutine_runaway = [=[
function census(entries)
    local co = coroutine.create(function()
        while true do
        end
    end)
    coroutine.resume(co)
    return ""
end
]=],
    leaker = [=[
total = 0
function census(entries)
    return ""
end
]=],
    missing = [=[
local something = 1
]=],
}

F.d2l1 = {
    solution = [=[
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
    local a, r = 0, 0
    for k in pairs(t) do
        if type(k) == "number" and k % 1 == 0 and k >= 1 then
            a = a + 1
        else
            r = r + 1
        end
    end
    return a .. " array, " .. r .. " record"
end
]=],
    wrong = [=[
function house(kind)
    if kind == "sequence" then
        return { "Ada", "Bo", "Cy" }
    elseif kind == "record" then
        return { name = "The Registrar", office = "The Roll Room", lamps = 3 }
    elseif kind == "mixture" then
        return { "Ada", "Bo", "Cy", watch = 2 }
    end
    return nil, "the house knows no such kind: " .. tostring(kind)
end

function shape(t)
    local a, r = 0, 0
    for k in pairs(t) do
        if type(k) == "number" and k % 1 == 0 and k >= 1 then
            a = a + 1
        else
            r = r + 1
        end
    end
    return a .. " array, " .. r .. " record"
end
]=],
    wrong_first_fail = "v3",
}

F.d2l2 = {
    solution = [=[
Roll = {}

function Roll.new()
    local items = {}
    local span = 0
    local roll = { kept = 0 }

    function roll:push(value)
        if value == nil then
            return nil, "a plank of nothing is refused"
        end
        span = span + 1
        items[span] = value
        roll.kept = roll.kept + 1
        return true
    end

    function roll:remove_at(place)
        if type(place) ~= "number" or place % 1 ~= 0 or place < 1 or place > span then
            return nil, "no such place on the bridge"
        end
        local value = items[place]
        if value == nil then
            return nil, "no plank stands at that place"
        end
        items[place] = nil
        roll.kept = roll.kept - 1
        return value
    end

    function roll:get(place)
        if type(place) ~= "number" or place % 1 ~= 0 or place < 1 or place > span then
            return nil, "no such place on the bridge"
        end
        local value = items[place]
        if value == nil then
            return nil, "no plank stands at that place"
        end
        return value
    end

    function roll:count()
        return roll.kept
    end

    function roll:span()
        return span
    end

    function roll:walk()
        local lines = {}
        for i = 1, span do
            lines[#lines + 1] = i .. ": "
                .. (items[i] ~= nil and tostring(items[i]) or "—")
        end
        return table.concat(lines, "\n")
    end

    return roll
end
]=],
    wrong = [=[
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
        return #items
    end

    function roll:span()
        return #items
    end

    function roll:walk()
        local lines = {}
        for i = 1, #items do
            lines[#lines + 1] = i .. ": "
                .. (items[i] ~= nil and tostring(items[i]) or "—")
        end
        return table.concat(lines, "\n")
    end

    return roll
end
]=],
    wrong_first_fail = "v2",
}

F.d2l3 = {
    solution = [=[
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
    local ints, strs = {}, {}
    for k in pairs(t) do
        if type(k) == "number" then
            ints[#ints + 1] = k
        else
            strs[#strs + 1] = k
        end
    end
    table.sort(ints)
    table.sort(strs)
    local out = {}
    for _, k in ipairs(ints) do
        out[#out + 1] = tostring(k) .. "=" .. tostring(t[k])
    end
    for _, k in ipairs(strs) do
        out[#out + 1] = tostring(k) .. "=" .. tostring(t[k])
    end
    return render(out)
end
]=],
    wrong = [=[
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
    local keys = {}
    for k in pairs(t) do
        keys[#keys + 1] = k
    end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    local out = {}
    for _, k in ipairs(keys) do
        out[#out + 1] = tostring(k) .. "=" .. tostring(t[k])
    end
    return render(out)
end
]=],
    wrong_first_fail = "v1",
}

F.boss2_act1 = {
    solution = [=[
local function standing(rooms)
    local n = 0
    for _ in pairs(rooms) do
        n = n + 1
    end
    return n
end

function round(rooms)
    return "occupied " .. standing(rooms)
end

function evening(rooms)
    local top = 0
    for k in pairs(rooms) do
        if type(k) == "number" and k > top then
            top = k
        end
    end
    local lines = {}
    for i = 1, top do
        if rooms[i] ~= nil then
            lines[#lines + 1] = "room " .. i .. ": " .. tostring(rooms[i])
        end
    end
    lines[#lines + 1] = "occupied " .. standing(rooms)
    return table.concat(lines, "\n")
end
]=],
}

F.boss2_act2 = {
    solution = [=[
Inn = {}

local function whole_rooms(capacity)
    return type(capacity) == "number" and capacity % 1 == 0 and capacity >= 1
end

local function make_inn(capacity)
    local rooms = {}
    local where = {}
    local count = 0
    local inn = {}

    local function put(place, guest)
        rooms[place] = guest
        where[guest] = place
        count = count + 1
    end

    function inn:allocate(guest)
        if type(guest) ~= "string" or guest == "" then
            return nil, "a guest needs a name"
        end
        if where[guest] ~= nil then
            return nil, guest .. " already keeps a room"
        end
        if count >= capacity then
            return nil, "the inn is full"
        end
        for place = 1, capacity do
            if rooms[place] == nil then
                put(place, guest)
                return place
            end
        end
        return nil, "the inn is full"
    end

    function inn:release(place)
        if type(place) ~= "number" or place % 1 ~= 0
            or place < 1 or place > capacity then
            return nil, "the inn has no such room"
        end
        local guest = rooms[place]
        if guest == nil then
            return nil, "that room stands empty"
        end
        rooms[place] = nil
        where[guest] = nil
        count = count - 1
        return true
    end

    function inn:compact()
        local standing = {}
        for place = 1, capacity do
            if rooms[place] ~= nil then
                standing[#standing + 1] = rooms[place]
            end
        end
        rooms = {}
        where = {}
        count = 0
        for place, guest in ipairs(standing) do
            put(place, guest)
        end
        return true
    end

    function inn:count()
        return count
    end

    function inn:room_of(guest)
        local place = where[guest]
        if place == nil then
            return nil, "no guest by that name keeps a room"
        end
        return place
    end

    function inn:report()
        local lines = {}
        for place = 1, capacity do
            if rooms[place] ~= nil then
                lines[#lines + 1] = "room " .. place .. ": " .. rooms[place]
            end
        end
        lines[#lines + 1] = "occupied " .. count .. " of " .. capacity
        return table.concat(lines, "\n")
    end

    function inn:plan()
        local out = {}
        for place = 1, capacity do
            if rooms[place] ~= nil then
                out[place] = rooms[place]
            end
        end
        return out
    end

    return inn, put
end

function Inn.new(capacity)
    if not whole_rooms(capacity) then
        return nil, "an inn needs a whole number of rooms, at least one"
    end
    local inn = make_inn(capacity)
    return inn
end

function Inn.adopt(capacity, plan)
    if not whole_rooms(capacity) then
        return nil, "an inn needs a whole number of rooms, at least one"
    end
    if type(plan) ~= "table" then
        return nil, "a plan is a table of rooms"
    end
    local seen = {}
    for place, guest in pairs(plan) do
        if type(place) ~= "number" or place % 1 ~= 0
            or place < 1 or place > capacity then
            return nil, "the plan names a room the inn does not have"
        end
        if type(guest) ~= "string" or guest == "" then
            return nil, "the plan names a guest who is not there"
        end
        if seen[guest] then
            return nil, "the plan seats " .. guest .. " twice"
        end
        seen[guest] = true
    end
    local inn, put = make_inn(capacity)
    for place = 1, capacity do
        local guest = plan[place]
        if guest ~= nil then
            put(place, guest)
        end
    end
    return inn
end
]=],
    wrong = [=[
Inn = {}

local function whole_rooms(capacity)
    return type(capacity) == "number" and capacity % 1 == 0 and capacity >= 1
end

local function make_inn(capacity)
    local rooms = {}
    local where = {}
    local count = 0
    local inn = {}

    local function put(place, guest)
        rooms[place] = guest
        where[guest] = place
        count = count + 1
    end

    function inn:allocate(guest)
        if type(guest) ~= "string" or guest == "" then
            return nil, "a guest needs a name"
        end
        if where[guest] ~= nil then
            return nil, guest .. " already keeps a room"
        end
        if count >= capacity then
            return nil, "the inn is full"
        end
        for place = 1, capacity do
            if rooms[place] == nil then
                put(place, guest)
                return place
            end
        end
        return nil, "the inn is full"
    end

    function inn:release(place)
        if type(place) ~= "number" or place % 1 ~= 0
            or place < 1 or place > capacity then
            return nil, "the inn has no such room"
        end
        local guest = rooms[place]
        if guest == nil then
            return nil, "that room stands empty"
        end
        rooms[place] = nil
        where[guest] = nil
        count = count - 1
        return true
    end

    function inn:compact()
        local standing = {}
        for place = 1, capacity do
            if rooms[place] ~= nil then
                standing[#standing + 1] = rooms[place]
            end
        end
        rooms = {}
        where = {}
        count = 0
        for place, guest in ipairs(standing) do
            put(place, guest)
        end
        return true
    end

    function inn:count()
        return #rooms
    end

    function inn:room_of(guest)
        local place = where[guest]
        if place == nil then
            return nil, "no guest by that name keeps a room"
        end
        return place
    end

    function inn:report()
        local lines = {}
        for place = 1, capacity do
            if rooms[place] ~= nil then
                lines[#lines + 1] = "room " .. place .. ": " .. rooms[place]
            end
        end
        lines[#lines + 1] = "occupied " .. #rooms .. " of " .. capacity
        return table.concat(lines, "\n")
    end

    function inn:plan()
        local out = {}
        for place = 1, capacity do
            if rooms[place] ~= nil then
                out[place] = rooms[place]
            end
        end
        return out
    end

    return inn, put
end

function Inn.new(capacity)
    if not whole_rooms(capacity) then
        return nil, "an inn needs a whole number of rooms, at least one"
    end
    local inn = make_inn(capacity)
    return inn
end

function Inn.adopt(capacity, plan)
    if not whole_rooms(capacity) then
        return nil, "an inn needs a whole number of rooms, at least one"
    end
    if type(plan) ~= "table" then
        return nil, "a plan is a table of rooms"
    end
    local seen = {}
    for place, guest in pairs(plan) do
        if type(place) ~= "number" or place % 1 ~= 0
            or place < 1 or place > capacity then
            return nil, "the plan names a room the inn does not have"
        end
        if type(guest) ~= "string" or guest == "" then
            return nil, "the plan names a guest who is not there"
        end
        if seen[guest] then
            return nil, "the plan seats " .. guest .. " twice"
        end
        seen[guest] = true
    end
    local inn, put = make_inn(capacity)
    for place = 1, capacity do
        local guest = plan[place]
        if guest ~= nil then
            put(place, guest)
        end
    end
    return inn
end
]=],
    wrong_first_fail = "v2",
}

F.d3l1 = {
    solution = [=[
function make_stall()
    local stall = {}
    local services = {
        double = function(n) return n * 2 end,
        kind = function(v) return type(v) end,
        greet = function(name) return "The lamp is lit, " .. name .. "." end,
    }
    function stall:register(name, fn)
        if services[name] ~= nil then
            return nil, "the stall already keeps a service named " .. name
        end
        if type(fn) ~= "function" then
            return nil, "a service is a function"
        end
        services[name] = fn
        return true
    end
    function stall:call(name, ...)
        local fn = services[name]
        if fn == nil then
            return nil, "the stall keeps no service named " .. name
        end
        return fn(...)
    end
    return stall
end

function relay(...)
    local pack = table.pack(...)
    return function() return table.unpack(pack, 1, pack.n) end
end
]=],
    wrong = [=[
local services = {
    double = function(n) return n * 2 end,
    kind = function(v) return type(v) end,
    greet = function(name) return "The lamp is lit, " .. name .. "." end,
}

function make_stall()
    local stall = {}
    function stall:register(name, fn)
        if services[name] ~= nil then
            return nil, "the stall already keeps a service named " .. name
        end
        if type(fn) ~= "function" then
            return nil, "a service is a function"
        end
        services[name] = fn
        return true
    end
    function stall:call(name, ...)
        local fn = services[name]
        if fn == nil then
            return nil, "the stall keeps no service named " .. name
        end
        return fn(...)
    end
    return stall
end

function relay(...)
    local a, b, c = ...
    return function() return a, b, c end
end
]=],
    wrong_first_fail = "a3",
}

F.d3l2 = {
    solution = [=[
function make_counter(start, step)
    local count = start
    return function()
        count = count + step
        return count
    end
end

function make_row(n)
    local row = {}
    for i = 1, n do
        local tally = 0
        row[i] = function()
            tally = tally + 1
            return tally
        end
    end
    return row
end

function row_diagnosis()
    return "One shared upvalue: the tally was born outside the loop, so every lamp in the row holds the same flame. Mint the tally inside the loop, one for each lamp."
end

STEP_MAX = 100000

local function descend(n, acc)
    if n <= 0 then return acc end
    if acc > STEP_MAX then return nil, "the stair climbs at most " .. STEP_MAX .. " steps" end
    return descend(n - 1, acc + 1)
end

function walk(steps)
    if type(steps) ~= "number" or steps ~= math.floor(steps) or steps < 0 then
        return nil, "the stair is walked in whole steps, from zero up"
    end
    if steps > STEP_MAX then
        return nil, "the stair climbs at most " .. STEP_MAX .. " steps"
    end
    return descend(steps, 0)
end
]=],
    wrong = [=[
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
    return "One shared upvalue: the tally was born outside the loop, so every lamp in the row holds the same flame. Mint the tally inside the loop, one for each lamp."
end

STEP_MAX = 100000

local function descend(n, acc)
    if n <= 0 then return acc end
    if acc > STEP_MAX then return nil, "the stair climbs at most " .. STEP_MAX .. " steps" end
    return descend(n - 1, acc + 1)
end

function walk(steps)
    if type(steps) ~= "number" or steps ~= math.floor(steps) or steps < 0 then
        return nil, "the stair is walked in whole steps, from zero up"
    end
    if steps > STEP_MAX then
        return nil, "the stair climbs at most " .. STEP_MAX .. " steps"
    end
    return descend(steps, 0)
end
]=],
    wrong_first_fail = "a1",
}

F.d3l3 = {
    solution = [=[
SealedHouse = {}

function SealedHouse.new()
    local house = {}
    local counts = { door = 0, hearth = 0, stair = 0 }
    function house:strike(lamp)
        if counts[lamp] == nil then
            return nil, "the house keeps no lamp named " .. tostring(lamp)
        end
        counts[lamp] = counts[lamp] + 1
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
]=],
    wrong = [=[
SealedHouse = {}

function SealedHouse.new()
    local house = {}
    local counts = { door = 0, hearth = 0, stair = 0 }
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
]=],
    wrong_first_fail = "a2",
}

F.boss3_act1 = {
    solution = [=[function greeters(names)
    local row = {}
    for i = 1, #names do
        local name = names[i]
        local lit = 0
        row[i] = function()
            lit = lit + 1
            return name .. " lights their lamp (" .. lit .. ")"
        end
    end
    return row
end]=],
}

F.boss3_act2 = {
    solution = [=[HANDLER_MAX = 8

Letters = {}

function Letters.new()
    local box = {}
    box._handlers = {}
    box._live = {}
    box._token_counter = 0

    function box:on(event, fn)
        if type(fn) ~= "function" then
            return nil, "a handler is a function"
        end
        local list = box._handlers[event]
        if not list then
            list = {}
            box._handlers[event] = list
        end
        if #list >= HANDLER_MAX then
            return nil, "the event already holds " .. HANDLER_MAX .. " handlers"
        end
        box._token_counter = box._token_counter + 1
        local token = box._token_counter
        local entry = { token = token, fn = fn }
        table.insert(list, entry)
        box._live[token] = event
        return token
    end

    function box:off(token)
        local event = box._live[token]
        if not event then
            return false
        end
        local list = box._handlers[event]
        for i, entry in ipairs(list) do
            if entry.token == token then
                table.remove(list, i)
                break
            end
        end
        box._live[token] = nil
        return true
    end

    function box:emit(event, ...)
        local args = table.pack(...)
        local list = box._handlers[event]
        if not list or #list == 0 then
            return 0, {}
        end
        local snapshot = {}
        for _, entry in ipairs(list) do
            table.insert(snapshot, entry)
        end
        local delivered = 0
        local errors = {}
        for _, entry in ipairs(snapshot) do
            local ok, err = pcall(entry.fn, table.unpack(args, 1, args.n))
            if ok then
                delivered = delivered + 1
            else
                table.insert(errors, tostring(err))
            end
        end
        return delivered, errors
    end

    function box:count(event)
        if event then
            local list = box._handlers[event]
            return list and #list or 0
        else
            local total = 0
            for _, list in pairs(box._handlers) do
                total = total + #list
            end
            return total
        end
    end

    return box
end]=],
    wrong = [=[HANDLER_MAX = 8

Letters = {}

function Letters.new()
    local box = {}
    box._handlers = {}
    box._live = {}
    box._token_counter = 0

    function box:on(event, fn)
        if type(fn) ~= "function" then
            return nil, "a handler is a function"
        end
        local list = box._handlers[event]
        if not list then
            list = {}
            box._handlers[event] = list
        end
        if #list >= HANDLER_MAX then
            return nil, "the event already holds " .. HANDLER_MAX .. " handlers"
        end
        box._token_counter = box._token_counter + 1
        local token = box._token_counter
        local entry = { token = token, fn = fn }
        table.insert(list, entry)
        box._live[token] = event
        return token
    end

    function box:off(token)
        local event = box._live[token]
        if not event then
            return false
        end
        local list = box._handlers[event]
        for i, entry in ipairs(list) do
            if entry.token == token then
                table.remove(list, i)
                break
            end
        end
        box._live[token] = nil
        return true
    end

    function box:emit(event, ...)
        local args = table.pack(...)
        local list = box._handlers[event]
        if not list or #list == 0 then
            return 0, {}
        end
        local snapshot = {}
        for _, entry in ipairs(list) do
            table.insert(snapshot, entry)
        end
        local delivered = 0
        local errors = {}
        for _, entry in ipairs(snapshot) do
            local ok, err = pcall(entry.fn, table.unpack(args, 1, args.n))
            if ok then
                delivered = delivered + 1
            else
                table.insert(errors, tostring(err))
                break
            end
        end
        return delivered, errors
    end

    function box:count(event)
        if event then
            local list = box._handlers[event]
            return list and #list or 0
        else
            local total = 0
            for _, list in pairs(box._handlers) do
                total = total + #list
            end
            return total
        end
    end

    return box
end]=],
    wrong_first_fail = "a2",
}

-- Domain 4 fixtures: reference solutions and wrong-seam variants.

F.d4l1 = {
    solution = [=[
local PointMT = {}
PointMT.__index = {
    kind = "point",
    length2 = function(self)
        return self.x * self.x + self.y * self.y
    end,
}
local function is_point(v)
    return getmetatable(v) == PointMT
end
PointMT.__add = function(a, b)
    if not is_point(a) or not is_point(b) then
        error("a point combines only with a point", 2)
    end
    return make_point(a.x + b.x, a.y + b.y)
end
PointMT.__sub = function(a, b)
    if not is_point(a) or not is_point(b) then
        error("a point combines only with a point", 2)
    end
    return make_point(a.x - b.x, a.y - b.y)
end
PointMT.__unm = function(a)
    return make_point(-a.x, -a.y)
end
PointMT.__eq = function(a, b)
    return a.x == b.x and a.y == b.y
end
PointMT.__tostring = function(a)
    return "point(" .. a.x .. ", " .. a.y .. ")"
end

function make_point(x, y)
    return setmetatable({ x = x, y = y }, PointMT)
end

-- Deliberate bypass: rawget reads the table itself, past
-- the mirror, to prove the mirror supplies the kind.
function raw_kind(p)
    return rawget(p, "kind")
end

function make_family()
    local base = {
        house_name = "Ashford", roof = "slate", floors = 1,
    }
    function base.introduce(self)
        return self.house_name .. " house, " .. self.roof .. " roof"
    end
    local child = setmetatable({ roof = "thatch" },
        { __index = base })
    local grandchild = setmetatable({ garden = "roses" },
        { __index = child })
    return base, child, grandchild
end
]=],
    wrong = [=[
local PointMT = {}
PointMT.__index = {
    length2 = function(self)
        return self.x * self.x + self.y * self.y
    end,
}
local function is_point(v)
    return getmetatable(v) == PointMT
end
PointMT.__add = function(a, b)
    if not is_point(a) or not is_point(b) then
        error("a point combines only with a point", 2)
    end
    return make_point(a.x + b.x, a.y + b.y)
end
PointMT.__sub = function(a, b)
    if not is_point(a) or not is_point(b) then
        error("a point combines only with a point", 2)
    end
    return make_point(a.x - b.x, a.y - b.y)
end
PointMT.__unm = function(a)
    return make_point(-a.x, -a.y)
end
PointMT.__tostring = function(a)
    return "point(" .. a.x .. ", " .. a.y .. ")"
end

function make_point(x, y)
    -- the seam: kind is stored on the table itself, and
    -- no __eq stands in the mirror — equality is identity
    return setmetatable({ x = x, y = y, kind = "point" }, PointMT)
end

function raw_kind(p)
    return rawget(p, "kind")
end

function make_family()
    local base = {
        house_name = "Ashford", roof = "slate", floors = 1,
    }
    function base.introduce(self)
        return self.house_name .. " house, " .. self.roof .. " roof"
    end
    local child = setmetatable({ roof = "thatch" },
        { __index = base })
    local grandchild = setmetatable({ garden = "roses" },
        { __index = child })
    return base, child, grandchild
end
]=],
    wrong_first_fail = "v5",
}

F.d4l2 = {
    solution = [=[
local DECLARED = {
    name = "a string", seat = "an integer", lamp = "a boolean",
}
local function value_ok(kind, v)
    if kind == "a string" then return type(v) == "string" end
    if kind == "an integer" then return math.type(v) == "integer" end
    if kind == "a boolean" then return type(v) == "boolean" end
    return false
end

function make_record()
    local store = {}
    local proxy = {}
    local mt = {
        __index = function(_, k)
            if DECLARED[k] ~= nil then return store[k] end
            return nil
        end,
        __newindex = function(_, k, v)
            local kind = DECLARED[k]
            if kind == nil then
                error({ field = k, rule = "undeclared field" }, 2)
            end
            if not value_ok(kind, v) then
                error({ field = k,
                    rule = k .. " must be " .. kind }, 2)
            end
            store[k] = v
        end,
    }
    return setmetatable(proxy, mt)
end

Constants = setmetatable({}, {
    __index = {
        CHAIN_MAX = 8,
        HANDLER_MAX = 8,
        STEP_MAX = 200000,
        DOMAIN_COUNT = 14,
        ROAD_NAME = "The Old Tongue",
        TYPE_CENSUS = "nil, boolean, number, string, function, table, userdata, thread",
    },
    __newindex = function()
        error("the ledger is sealed", 2)
    end,
    __metatable = "the ledger is sealed",
})
]=],
    wrong = [=[
local DECLARED = {
    name = "a string", seat = "an integer", lamp = "a boolean",
}

function make_record()
    local store = {}
    local proxy = {}
    local mt = {
        __index = function(_, k)
            if DECLARED[k] ~= nil then return store[k] end
            return nil
        end,
        __newindex = function(_, k, v)
            -- the seam: the doorkeeper checks the guest list
            -- and never the guest — wrong kinds are kept
            if DECLARED[k] == nil then
                error({ field = k, rule = "undeclared field" }, 2)
            end
            store[k] = v
        end,
    }
    return setmetatable(proxy, mt)
end

Constants = setmetatable({}, {
    __index = {
        CHAIN_MAX = 8,
        HANDLER_MAX = 8,
        STEP_MAX = 200000,
        DOMAIN_COUNT = 14,
        ROAD_NAME = "The Old Tongue",
        TYPE_CENSUS = "nil, boolean, number, string, function, table, userdata, thread",
    },
    __newindex = function()
        error("the ledger is sealed", 2)
    end,
    __metatable = "the ledger is sealed",
})
]=],
    wrong_first_fail = "a2",
}

F.d4l3 = {
    solution = [=[
Constants = setmetatable({}, {
    __index = { CHAIN_MAX = 8 },
    __newindex = function()
        error("the ledger is sealed", 2)
    end,
    __metatable = "the ledger is sealed",
})

local known = {}
local function chain_depth(class)
    local depth = 0
    local cls = class
    while cls ~= nil do
        depth = depth + 1
        cls = cls.parent
    end
    return depth
end

function define_class(name, parent)
    if type(name) ~= "string" then
        return nil, "a class name is a string"
    end
    if parent ~= nil and not known[parent] then
        return nil, "the parent is not a class of this foundry"
    end
    if parent ~= nil
        and chain_depth(parent) + 1 > Constants.CHAIN_MAX then
        return nil, "the chain would run deeper than CHAIN_MAX"
    end
    local class = { class_name = name, parent = parent }
    setmetatable(class, { __index = parent })
    known[class] = true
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
    if type(obj) ~= "table" or type(class) ~= "table" then
        return false
    end
    local mt = getmetatable(obj)
    local cls = mt and mt.__index or nil
    local guard = 0
    while type(cls) == "table"
        and guard <= Constants.CHAIN_MAX + 2 do
        if cls == class then return true end
        cls = cls.parent
        guard = guard + 1
    end
    return false
end

House = define_class("House")
House.label = function(self) return "house" end
House.greet = function(self)
    return "greetings from the " .. self:label()
end
House.visit = function(self)
    self.visits = (self.visits or 0) + 1
    return self.visits
end

TallHouse = define_class("TallHouse", House)
TallHouse.label = function(self) return "tall house" end

GrandHouse = define_class("GrandHouse", TallHouse)
]=],
    wrong = [=[
Constants = setmetatable({}, {
    __index = { CHAIN_MAX = 8 },
    __newindex = function()
        error("the ledger is sealed", 2)
    end,
    __metatable = "the ledger is sealed",
})

local known = {}
local function chain_depth(class)
    local depth = 0
    local cls = class
    while cls ~= nil do
        depth = depth + 1
        cls = cls.parent
    end
    return depth
end

function define_class(name, parent)
    if type(name) ~= "string" then
        return nil, "a class name is a string"
    end
    if parent ~= nil and not known[parent] then
        return nil, "the parent is not a class of this foundry"
    end
    if parent ~= nil
        and chain_depth(parent) + 1 > Constants.CHAIN_MAX then
        return nil, "the chain would run deeper than CHAIN_MAX"
    end
    local class = { class_name = name, parent = parent }
    setmetatable(class, { __index = parent })
    known[class] = true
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
    if type(obj) ~= "table" or type(class) ~= "table" then
        return false
    end
    local mt = getmetatable(obj)
    local cls = mt and mt.__index or nil
    local guard = 0
    while type(cls) == "table"
        and guard <= Constants.CHAIN_MAX + 2 do
        if cls == class then return true end
        cls = cls.parent
        guard = guard + 1
    end
    return false
end

House = define_class("House")
House.label = function(self) return "house" end
House.greet = function(self)
    return "greetings from the " .. self:label()
end
House.visit = function(self)
    -- the seam: the tally is kept on the class table,
    -- so every house in the parish shares one count
    House.visits = (House.visits or 0) + 1
    return House.visits
end

TallHouse = define_class("TallHouse", House)
TallHouse.label = function(self) return "tall house" end

GrandHouse = define_class("GrandHouse", TallHouse)
]=],
    wrong_first_fail = "a1",
}

F.boss4_act1 = {
    solution = [=[
Square = {}
local SquareMT = { __index = Square }

function Square.new(side)
    return setmetatable({ side = side }, SquareMT)
end

function Square:area()
    return self.side * self.side
end

function Square:describe()
    return "square of side " .. self.side
        .. ", area " .. self:area()
end

SquareMT.__add = function(a, b)
    if getmetatable(a) ~= SquareMT
        or getmetatable(b) ~= SquareMT then
        error("a square adds only to a square", 2)
    end
    return Square.new(a.side + b.side)
end
]=],
}

F.boss4_act2 = {
    solution = [=[
Constants = setmetatable({}, {
    __index = { CHAIN_MAX = 8, HANDLER_MAX = 8 },
    __newindex = function()
        error("the ledger is sealed", 2)
    end,
    __metatable = "the ledger is sealed",
})

Mirror = {}
local known = {}
local class_of = {}

local function walk_chain(parent)
    local seen = {}
    local depth = 0
    local cls = parent
    while cls ~= nil do
        if seen[cls] then return nil, cls end
        seen[cls] = true
        depth = depth + 1
        cls = cls.parent
    end
    return depth
end

local function lookup_mf(class, key)
    local cls = class
    local guard = 0
    while cls ~= nil and guard <= Constants.CHAIN_MAX + 2 do
        local f = rawget(cls, key)
        if f ~= nil then return f end
        cls = cls.parent
        guard = guard + 1
    end
    return nil
end

function Mirror.define(name, parent)
    if type(name) ~= "string" then
        return nil, "a class name is a string"
    end
    if parent ~= nil and not known[parent] then
        return nil, "the parent is not a class of this mirror"
    end
    if parent ~= nil then
        local depth, cycle_at = walk_chain(parent)
        if depth == nil then
            return nil, "cycle in the class chain at "
                .. tostring(cycle_at.class_name)
        end
        if depth + 1 > Constants.CHAIN_MAX then
            return nil,
                "the chain would run deeper than CHAIN_MAX"
        end
    end
    local class = { class_name = name, parent = parent }
    setmetatable(class, {
        __index = parent,
        __metatable = "the mirror is sealed",
    })
    known[class] = true
    return class
end

function Mirror.new(class, init)
    if not known[class] then
        return nil, "not a class of this mirror"
    end
    local inst = {}
    if init ~= nil then
        for k, v in pairs(init) do inst[k] = v end
    end
    class_of[inst] = class
    setmetatable(inst, {
        __index = class,
        __metatable = "the mirror is sealed",
        __add = function(a, b)
            local f = lookup_mf(class, "__add")
            if f == nil then
                error("this class defines no addition", 2)
            end
            return f(a, b)
        end,
        __tostring = function(self)
            local f = lookup_mf(class, "__tostring")
            if f == nil then return "a mirror instance" end
            return f(self)
        end,
    })
    return inst
end

function Mirror.is_a(obj, class)
    local cls = class_of[obj]
    local guard = 0
    while cls ~= nil and guard <= Constants.CHAIN_MAX + 2 do
        if cls == class then return true end
        cls = cls.parent
        guard = guard + 1
    end
    return false
end

local RECORD_KINDS = {
    string = "a string",
    number = "a number",
    integer = "an integer",
    boolean = "a boolean",
    table = "a table",
    ["function"] = "a function",
}
local function record_value_ok(kind, v)
    if kind == "integer" then
        return math.type(v) == "integer"
    end
    return type(v) == kind
end

function Mirror.record(spec)
    if type(spec) ~= "table" then
        return nil, "a record spec is a table"
    end
    local declared = {}
    for k, kind in pairs(spec) do
        if RECORD_KINDS[kind] == nil then
            return nil,
                "unknown kind for field " .. tostring(k)
        end
        declared[k] = kind
    end
    local function check(k, v)
        local kind = declared[k]
        if kind == nil then
            error({ field = k, rule = "undeclared field" }, 2)
        end
        if not record_value_ok(kind, v) then
            error({ field = k,
                rule = k .. " must be " .. RECORD_KINDS[kind] },
                2)
        end
    end
    local function maker(init)
        local store = {}
        if init ~= nil then
            for k, v in pairs(init) do
                check(k, v)
                store[k] = v
            end
        end
        local proxy = {}
        setmetatable(proxy, {
            __index = function(_, k)
                if declared[k] ~= nil then return store[k] end
                return nil
            end,
            __newindex = function(_, k, v)
                check(k, v)
                store[k] = v
            end,
        })
        return proxy
    end
    return maker
end

Point = Mirror.define("Point")
Point.length2 = function(self)
    return self.x * self.x + self.y * self.y
end
Point.__tostring = function(self)
    return "point(" .. self.x .. ", " .. self.y .. ")"
end
Point.__add = function(a, b)
    if not Mirror.is_a(a, Point)
        or not Mirror.is_a(b, Point) then
        error("a point adds only to a point", 2)
    end
    return Mirror.new(Point, { x = a.x + b.x, y = a.y + b.y })
end
]=],
    wrong = [=[
Constants = setmetatable({}, {
    __index = { CHAIN_MAX = 8, HANDLER_MAX = 8 },
    __newindex = function()
        error("the ledger is sealed", 2)
    end,
    __metatable = "the ledger is sealed",
})

Mirror = {}
local known = {}
local class_of = {}

local function lookup_mf(class, key)
    local cls = class
    local guard = 0
    while cls ~= nil and guard <= Constants.CHAIN_MAX + 2 do
        local f = rawget(cls, key)
        if f ~= nil then return f end
        cls = cls.parent
        guard = guard + 1
    end
    return nil
end

function Mirror.define(name, parent)
    if type(name) ~= "string" then
        return nil, "a class name is a string"
    end
    if parent ~= nil and not known[parent] then
        return nil, "the parent is not a class of this mirror"
    end
    -- the seam: the chain is never walked before the
    -- casting — a cycle in the parentage is cast
    -- without a word, and no depth is ever refused
    local class = { class_name = name, parent = parent }
    setmetatable(class, {
        __index = parent,
        __metatable = "the mirror is sealed",
    })
    known[class] = true
    return class
end

function Mirror.new(class, init)
    if not known[class] then
        return nil, "not a class of this mirror"
    end
    local inst = {}
    if init ~= nil then
        for k, v in pairs(init) do inst[k] = v end
    end
    class_of[inst] = class
    setmetatable(inst, {
        __index = class,
        __metatable = "the mirror is sealed",
        __add = function(a, b)
            local f = lookup_mf(class, "__add")
            if f == nil then
                error("this class defines no addition", 2)
            end
            return f(a, b)
        end,
        __tostring = function(self)
            local f = lookup_mf(class, "__tostring")
            if f == nil then return "a mirror instance" end
            return f(self)
        end,
    })
    return inst
end

function Mirror.is_a(obj, class)
    local cls = class_of[obj]
    local guard = 0
    while cls ~= nil and guard <= Constants.CHAIN_MAX + 2 do
        if cls == class then return true end
        cls = cls.parent
        guard = guard + 1
    end
    return false
end

local RECORD_KINDS = {
    string = "a string",
    number = "a number",
    integer = "an integer",
    boolean = "a boolean",
    table = "a table",
    ["function"] = "a function",
}
local function record_value_ok(kind, v)
    if kind == "integer" then
        return math.type(v) == "integer"
    end
    return type(v) == kind
end

function Mirror.record(spec)
    if type(spec) ~= "table" then
        return nil, "a record spec is a table"
    end
    local declared = {}
    for k, kind in pairs(spec) do
        if RECORD_KINDS[kind] == nil then
            return nil,
                "unknown kind for field " .. tostring(k)
        end
        declared[k] = kind
    end
    local function check(k, v)
        local kind = declared[k]
        if kind == nil then
            error({ field = k, rule = "undeclared field" }, 2)
        end
        if not record_value_ok(kind, v) then
            error({ field = k,
                rule = k .. " must be " .. RECORD_KINDS[kind] },
                2)
        end
    end
    local function maker(init)
        local store = {}
        if init ~= nil then
            for k, v in pairs(init) do
                check(k, v)
                store[k] = v
            end
        end
        local proxy = {}
        setmetatable(proxy, {
            __index = function(_, k)
                if declared[k] ~= nil then return store[k] end
                return nil
            end,
            __newindex = function(_, k, v)
                check(k, v)
                store[k] = v
            end,
        })
        return proxy
    end
    return maker
end

Point = Mirror.define("Point")
Point.length2 = function(self)
    return self.x * self.x + self.y * self.y
end
Point.__tostring = function(self)
    return "point(" .. self.x .. ", " .. self.y .. ")"
end
Point.__add = function(a, b)
    if not Mirror.is_a(a, Point)
        or not Mirror.is_a(b, Point) then
        error("a point adds only to a point", 2)
    end
    return Mirror.new(Point, { x = a.x + b.x, y = a.y + b.y })
end
]=],
    wrong_first_fail = "a2",
}

F.d5l1 = {
    solution = [=[
function walk_step(state, control)
  local next_control = control + 1
  local entry = state[next_control]
  if entry == nil then return nil end
  return next_control, entry
end

local function trace(ledger, record, hand)
  local parts = {}
  local function step_at(index, entry)
    parts[#parts + 1] = index .. ":" .. entry.name
    if record ~= nil then record(index, entry.name) end
  end
  if hand then
    local iterator, state, control = walk_step, ledger, 0
    while true do
      local next_control, entry = iterator(state, control)
      if next_control == nil then break end
      control = next_control
      step_at(control, entry)
    end
  else
    for index, entry in walk_step, ledger, 0 do
      step_at(index, entry)
    end
  end
  return table.concat(parts, ",")
end

function trace_for(ledger, record)
  return trace(ledger, record, false)
end

function trace_hand(ledger, record)
  return trace(ledger, record, true)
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
  return reverse_step, ledger, #ledger + 1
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
]=],
    wrong = [=[
function walk_step(state, control)
  -- the seam: the step leaps two places at a time —
  -- every second guest is walked past, uncounted
  local next_control = control + 2
  local entry = state[next_control]
  if entry == nil then return nil end
  return next_control, entry
end

local function trace(ledger, record, hand)
  local parts = {}
  local function step_at(index, entry)
    parts[#parts + 1] = index .. ":" .. entry.name
    if record ~= nil then record(index, entry.name) end
  end
  if hand then
    local iterator, state, control = walk_step, ledger, 0
    while true do
      local next_control, entry = iterator(state, control)
      if next_control == nil then break end
      control = next_control
      step_at(control, entry)
    end
  else
    for index, entry in walk_step, ledger, 0 do
      step_at(index, entry)
    end
  end
  return table.concat(parts, ",")
end

function trace_for(ledger, record)
  return trace(ledger, record, false)
end

function trace_hand(ledger, record)
  return trace(ledger, record, true)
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
  return reverse_step, ledger, #ledger + 1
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
]=],
    wrong_first_fail = "v1",
}

F.d5l2 = {
    solution = [=[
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
  local index = 0
  local yields = 0
  local last = (#seq == 0) and 0 or math.max(1, #seq - size + 1)
  return function()
    if yields >= YIELD_MAX then return nil end
    index = index + 1
    if index > last then return nil end
    local window = {}
    for j = 0, size - 1 do
      if seq[index + j] == nil then break end
      window[j + 1] = seq[index + j]
    end
    yields = yields + 1
    return window
  end
end

function chunks(seq, size)
  local ok, err = check_size(size)
  if not ok then return nil, err end
  local index = 1
  local yields = 0
  return function()
    if yields >= YIELD_MAX then return nil end
    if index > #seq then return nil end
    local chunk = {}
    for j = 0, size - 1 do
      if seq[index + j] == nil then break end
      chunk[j + 1] = seq[index + j]
    end
    yields = yields + 1
    index = index + size
    return chunk
  end
end

function deep_walk(tree)
  if type(tree) ~= "table" then
    return nil, "the deep walk needs a tree"
  end
  return coroutine.wrap(function()
    local yields = 0
    local function walk(node)
      yields = yields + 1
      if yields > YIELD_MAX then return end
      coroutine.yield(node.value)
      for _, child in ipairs(node.children or {}) do
        walk(child)
      end
    end
    walk(tree)
  end)
end
]=],
    wrong = [=[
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
  local index = 0
  local yields = 0
  local last = (#seq == 0) and 0 or math.max(1, #seq - size + 1)
  return function()
    if yields >= YIELD_MAX then return nil end
    index = index + 1
    if index > last then return nil end
    local window = {}
    for j = 0, size - 1 do
      if seq[index + j] == nil then break end
      window[j + 1] = seq[index + j]
    end
    yields = yields + 1
    return window
  end
end

function chunks(seq, size)
  local ok, err = check_size(size)
  if not ok then return nil, err end
  local index = 1
  local yields = 0
  return function()
    if yields >= YIELD_MAX then return nil end
    if index > #seq then return nil end
    local chunk = {}
    for j = 0, size - 1 do
      if seq[index + j] == nil then break end
      chunk[j + 1] = seq[index + j]
    end
    yields = yields + 1
    -- the seam: the chunk slides by one, like a window
    index = index + 1
    return chunk
  end
end

function deep_walk(tree)
  if type(tree) ~= "table" then
    return nil, "the deep walk needs a tree"
  end
  return coroutine.wrap(function()
    local yields = 0
    local function walk(node)
      yields = yields + 1
      if yields > YIELD_MAX then return end
      coroutine.yield(node.value)
      for _, child in ipairs(node.children or {}) do
        walk(child)
      end
    end
    walk(tree)
  end)
end
]=],
    wrong_first_fail = "v3",
}

F.d5l3 = {
    solution = [=[
-- Iterable — the allocation library with its iteration contract.
-- THE CONTRACT:
--   * Reports walk in canonical order: room ascending. The report
--     is a function of the house alone — two houses holding the
--     same guests in the same rooms report identically, however
--     they were filled.
--   * Operations walk in allocation order: the order the guests
--     were let in (an adopted house's order is its rooms
--     ascending, the order it was taken over).
--   * A walk is a snapshot: it sees the house as it stood when
--     the walk was minted.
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

function Iterable:each_sorted()
  local snap = {}
  for room = 1, self.capacity do
    if self.rooms[room] ~= nil then
      snap[#snap + 1] = { room = room, name = self.rooms[room] }
    end
  end
  local index = 0
  return function()
    index = index + 1
    local entry = snap[index]
    if entry == nil then return nil end
    return entry.room, entry.name
  end
end

function Iterable:each_alloc()
  local snap = {}
  for _, guest in ipairs(self.order) do
    snap[#snap + 1] = { room = self:room_of(guest), name = guest }
  end
  local index = 0
  return function()
    index = index + 1
    local entry = snap[index]
    if entry == nil then return nil end
    return entry.room, entry.name
  end
end

function Iterable:report()
  local lines = {}
  for room, name in self:each_sorted() do
    lines[#lines + 1] = "room " .. room .. ": " .. name
  end
  lines[#lines + 1] = "occupied " .. self.kept .. " of " .. self.capacity
  return table.concat(lines, "\n")
end
]=],
    wrong = [=[
-- Iterable — the allocation library with its iteration contract.
-- (Wrong variant: the canonical walk tells the house's history.)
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

function Iterable:each_alloc()
  local snap = {}
  for _, guest in ipairs(self.order) do
    snap[#snap + 1] = { room = self:room_of(guest), name = guest }
  end
  local index = 0
  return function()
    index = index + 1
    local entry = snap[index]
    if entry == nil then return nil end
    return entry.room, entry.name
  end
end

function Iterable:each_sorted()
  -- the seam: the "canonical" walk yields the allocation
  -- order — the report tells the house's history
  return self:each_alloc()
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
]=],
    wrong_first_fail = "v2",
}

F.boss5_act1 = {
    solution = [=[
function stair_step(state, control)
  local next_control = control + 1
  local step = state[next_control]
  if step == nil then return nil end
  return next_control, step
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
]=],
}

F.boss5_act2 = {
    solution = [=[-- The Ferryman's Token (Boss of Domain 5, second act) — repair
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
  if state.yields >= Toolkit.YIELD_MAX then return nil end
  while true do
    if state.turn_a then
      state.turn_a = false
      state.ia = state.ia + 1
      local value = state.a[state.ia]
      if value ~= nil then
        state.yields = state.yields + 1
        return control + 1, value
      end
      if state.ib >= #state.b then return nil end
    else
      state.turn_a = true
      state.ib = state.ib + 1
      local value = state.b[state.ib]
      if value ~= nil then
        state.yields = state.yields + 1
        return control + 1, value
      end
      if state.ia >= #state.a then return nil end
    end
  end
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
  return interleave_step, { a = a, b = b, yields = 0, ia = 0, ib = 0, turn_a = true }, 0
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
]=],
    wrong = [=[-- The Ferryman's Token (Boss of Domain 5, second act) — repair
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
]=],
    wrong_first_fail = "a5",
}

-- Domain 6 fixtures: the Ferryman's second craft.
F.d6l1 = {
    solution = [=[
-- First Crossing / The Ferry Queue (Domain 6, Level 1) — repair
-- Contract: crossing_trace / pipeline_run / QUEUE_MAX
QUEUE_MAX = 4

function crossing_trace(count)
  local producer = coroutine.create(function()
    for i = 1, count do coroutine.yield(i) end
  end)
  local parts = {}
  while true do
    local ok, value = coroutine.resume(producer)
    if not ok then break end
    if coroutine.status(producer) == "dead" then
      parts[#parts + 1] = "finished"
      -- the last resume: this one finds the producer
      -- already dead, and the trace says so
      coroutine.resume(producer)
      parts[#parts + 1] = "dead"
      break
    end
    parts[#parts + 1] = "yield:" .. value .. ":suspended"
  end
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
      value = coroutine.yield(value * 2)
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
]=],
    wrong = [=[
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
]=],
    wrong_first_fail = "v1",
}

F.d6l2 = {
    solution = [=[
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
            task.state = "failed"
            task.err = value
          end
          if task.state == "failed" then
            -- the failure is recorded; the road walks on
          elseif coroutine.status(task.co) == "dead" then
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
  return "iterator:legal,metamethod:fenced,pcall:legal"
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
]=],
    wrong = [=[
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
]=],
    wrong_first_fail = "v4",
}

F.d6l3 = {
    solution = [=[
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
    cleanup = cleanup, cleanups = 0, cleaned = false,
  }
  return true
end

function FerryLedger:_leave(task, state)
  task.state = state
  if task.cleanup and not task.cleaned then
    task.cleaned = true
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
  if task.state ~= "suspended" then
    return nil, "that task has already left"
  end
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
]=],
    wrong = [=[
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
]=],
    wrong_first_fail = "a1",
}

F.boss6_act1 = {
    solution = [=[
-- The Scheduler That Lied (Boss of Domain 6, first act) — repair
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
    if coroutine.status(handle.co) == "dead" then
        return nil, "task is dead"
    end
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
    if generation ~= handle.generation then
        return nil, "stale handle"
    end
    return true
end
]=],
}

F.boss6_act2 = {
    solution = [=[
-- The Timetable (Boss of Domain 6, second act) — repair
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
    local seq = {}
    for i, name in ipairs(self.order) do seq[name] = i end
    table.sort(live, function(a, b)
        if a.priority ~= b.priority then
            return a.priority < b.priority
        end
        return seq[a.name] < seq[b.name]
    end)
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
]=],
    wrong = [=[
-- The Timetable (Boss of Domain 6, second act) — repair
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
]=],
    wrong_first_fail = "v1",
}

-- ================= Domain 7 =================

F.d7l1 = {
    solution = [==[
-- Contract: judge / validate_waybill (see the level's contract)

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
    for i, r in ipairs(readings) do
        for _, w in ipairs(r.accept) do
            local ok, a, b = pcall(string.find, w, r.pattern)
            if not ok or a ~= 1 or b ~= #w then
                return false, i
            end
        end
        for _, w in ipairs(r.refuse) do
            local ok, a, b = pcall(string.find, w, r.pattern)
            if not ok or (a == 1 and b == #w) then
                return false, i
            end
        end
    end
    return true
end

local function valid_place(s)
    if s:sub(1, 1) == "\"" then
        local content = s:match("^\"([^\"\n|]*)\"$")
        if not content then
            return false
        end
        local chars = utf8.len(content)
        return chars ~= nil and chars >= 1 and chars <= 40 and not content:find("[%c]")
    end
    return #s <= 16 and s:match("^[A-Za-z][A-Za-z-]*[A-Za-z]$") ~= nil or s:match("^[A-Za-z]$") ~= nil
end

function validate_waybill(line)
    if type(line) ~= "string" then
        return false
    end
    if #line > 4096 or line:find("\0", 1, true) then
        return false
    end
    if not line:match("^WB/1/[OS]") then
        return false
    end
    local rest = line:sub(7)
    if rest:sub(1, 3) ~= " | " then
        return false
    end
    rest = rest:sub(4)
    if not rest:match("^%d%d%d%d") then
        return false
    end
    rest = rest:sub(5)
    local fields = {}
    for _ = 1, 2 do
        if rest:sub(1, 3) ~= " | " then
            return false
        end
        rest = rest:sub(4)
        local stop = rest:find(" | ", 1, true)
        if not stop then
            return false
        end
        fields[#fields + 1] = rest:sub(1, stop - 1)
        rest = rest:sub(stop)
    end
    if not valid_place(fields[1]) or not valid_place(fields[2]) then
        return false
    end
    if rest:sub(1, 3) ~= " | " then
        return false
    end
    rest = rest:sub(4)
    local count_text, weight_text, note = rest:match("^(%d+) @ ([0-9.]+) | \"([^\"\n|]*)\"$")
    if not count_text then
        return false
    end
    local count = tonumber(count_text)
    if tostring(count) ~= count_text or count < 1 or count > 999 then
        return false
    end
    if not (weight_text:match("^%d+$") or weight_text:match("^%d+%.%d+$")) then
        return false
    end
    local weight = tonumber(weight_text)
    if not weight or weight < 0.0001 or weight >= 10000 then
        return false
    end
    local nchars = utf8.len(note)
    return nchars ~= nil and nchars <= 200 and not note:find("[%c]")
end
]==],
    wrong = [==[
-- Contract: judge / validate_waybill (see the level's contract)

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
    for i, r in ipairs(readings) do
        for _, w in ipairs(r.accept) do
            local ok, a, b = pcall(string.find, w, r.pattern)
            if not ok or a ~= 1 or b ~= #w then
                return false, i
            end
        end
    end
    return true
end

function validate_waybill(line)
    if type(line) ~= "string" then
        return false
    end
    return line:find("WB/1/[OS] | %d%d%d%d | ") ~= nil
        and line:find("| \"[^\"\n|]*\"$") ~= nil
end
]==],
    wrong_first_fail = "v2",
}

F.d7l2 = {
    solution = [==[
-- Contract: the two looms / redact_note (see the level's contract)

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

local SEALED_SET = {}
for _, w in ipairs(SEALED_WORDS) do
    SEALED_SET[w] = true
end

function extract_quoted_greedy(line)
    local span = line:match("\"(.*)\"")
    if span == nil then
        return {}
    end
    return { span }
end

function extract_quoted(line)
    local _, quotes = line:gsub("\"", "")
    if quotes % 2 == 1 then
        return nil, "unclosed quote"
    end
    local spans = {}
    for span in line:gmatch("\"([^\"\n|]*)\"") do
        spans[#spans + 1] = span
    end
    return spans
end

function redact_note(note)
    local count = 0
    local out = note:gsub("%a+", function(word)
        if SEALED_SET[word:lower()] then
            count = count + 1
            return "[sealed]"
        end
        return word
    end)
    return out, count
end
]==],
    wrong = [==[
-- Contract: the two looms / redact_note (see the level's contract)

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

local SEALED_SET = {}
for _, w in ipairs(SEALED_WORDS) do
    SEALED_SET[w] = true
end

function extract_quoted_greedy(line)
    local span = line:match("\"(.*)\"")
    if span == nil then
        return {}
    end
    return { span }
end

function extract_quoted(line)
    local _, quotes = line:gsub("\"", "")
    if quotes % 2 == 1 then
        return nil, "unclosed quote"
    end
    local spans = {}
    for span in line:gmatch("\"([^\"\n|]*)\"") do
        spans[#spans + 1] = span
    end
    return spans
end

function redact_note(note)
    local count = 0
    local out = note:gsub("%a+", function(word)
        if SEALED_SET[word] then
            count = count + 1
            return "[sealed]"
        end
        return word
    end)
    return out, count
end
]==],
    wrong_first_fail = "v4",
}

F.d7l3 = {
    solution = [==[
-- Contract: utf8_width / print_ledger (see the level's contract)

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
    local fw, tw, cw, ww = 0, 0, 0, 0
    local prepared = {}
    for i, r in ipairs(rows) do
        local count_text = string.format("%d", r.count)
        local weight_text = tostring(r.weight)
        prepared[i] = {
            number = r.number,
            from = r.from,
            to = r.to,
            count = count_text,
            weight = weight_text,
        }
        fw = math.max(fw, utf8_width(r.from))
        tw = math.max(tw, utf8_width(r.to))
        cw = math.max(cw, #count_text)
        ww = math.max(ww, #weight_text)
    end
    local lines = {}
    for i, p in ipairs(prepared) do
        lines[i] = p.number
            .. "  "
            .. p.from
            .. string.rep(" ", fw - utf8_width(p.from))
            .. "  "
            .. p.to
            .. string.rep(" ", tw - utf8_width(p.to))
            .. "  "
            .. string.rep(" ", cw - #p.count)
            .. p.count
            .. "  "
            .. string.rep(" ", ww - #p.weight)
            .. p.weight
    end
    return table.concat(lines, "\n")
end
]==],
    wrong = [==[
-- Contract: utf8_width / print_ledger (see the level's contract)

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
    local fw, tw, cw, ww = 0, 0, 0, 0
    for _, r in ipairs(rows) do
        fw = math.max(fw, #r.from)
        tw = math.max(tw, #r.to)
        cw = math.max(cw, #string.format("%d", r.count))
        ww = math.max(ww, #tostring(r.weight))
    end
    local lines = {}
    for i, r in ipairs(rows) do
        lines[i] = string.format(
            "%s  %-" .. fw .. "s  %-" .. tw .. "s  %" .. cw .. "d  %" .. ww .. "s",
            r.number,
            r.from,
            r.to,
            r.count,
            tostring(r.weight)
        )
    end
    return table.concat(lines, "\n")
end
]==],
    wrong_first_fail = "v4",
}

F.boss7_act1 = {
    solution = [==[
-- Contract: wb_parse / wb_emit (see the act's contract)

local DELIM = " | "

local function take_delim(rest)
    if rest:sub(1, 3) ~= DELIM then
        return nil
    end
    return rest:sub(4)
end

local function parse_place(rest, field)
    if rest:sub(1, 1) == "\"" then
        local content = rest:match("^\"([^\"\n|]*)\"")
        if not content then
            return nil, field
        end
        local chars = utf8.len(content)
        if not chars or chars < 1 or chars > 40 or content:find("[%c]") then
            return nil, field
        end
        return content, rest:sub(#content + 3)
    end
    local token = rest:match("^[A-Za-z][A-Za-z%-]*")
    if not token or #token > 16 or token:sub(-1) == "-" then
        return nil, field
    end
    return token, rest:sub(#token + 1)
end

function wb_parse(line)
    if type(line) ~= "string" then
        return nil, "header"
    end
    if #line > 4096 then
        return nil, "too long"
    end
    if line:find("\0", 1, true) then
        return nil, "nul"
    end
    local seal = line:match("^WB/1/([OS])")
    if not seal then
        return nil, "header"
    end
    local rest = take_delim(line:sub(7))
    if not rest then
        return nil, "header"
    end
    local number = rest:match("^(%d%d%d%d)")
    if not number then
        return nil, "number"
    end
    rest = take_delim(rest:sub(5))
    if not rest then
        return nil, "number"
    end
    local from
    from, rest = parse_place(rest, "from")
    if not from then
        return nil, rest
    end
    rest = take_delim(rest)
    if not rest then
        return nil, "from"
    end
    local to
    to, rest = parse_place(rest, "to")
    if not to then
        return nil, rest
    end
    rest = take_delim(rest)
    if not rest then
        return nil, "to"
    end
    local digits = rest:match("^(%d+)")
    local count = digits and tonumber(digits)
    if not count or tostring(count) ~= digits or count < 1 or count > 999 then
        return nil, "count"
    end
    rest = rest:sub(#digits + 1)
    if rest:sub(1, 3) ~= " @ " then
        return nil, "count"
    end
    rest = rest:sub(4)
    local token = rest:match("^(%d+%.?%d*)")
    if not token or not (token:match("^%d+$") or token:match("^%d+%.%d+$")) then
        return nil, "weight"
    end
    local weight = tonumber(token)
    if not weight or weight < 0.0001 or weight >= 10000 then
        return nil, "weight"
    end
    rest = take_delim(rest:sub(#token + 1))
    if not rest then
        return nil, "weight"
    end
    local note = rest:match("^\"([^\"\n|]*)\"$")
    if not note then
        return nil, "note"
    end
    local nchars = utf8.len(note)
    if not nchars or nchars > 200 or note:find("[%c]") then
        return nil, "note"
    end
    return {
        sealed = seal == "S",
        number = number,
        from = from,
        to = to,
        count = count,
        weight = weight,
        note = note,
    }
end

local function place_text(place, field)
    if type(place) ~= "string" then
        return nil, field
    end
    if place:find(" ", 1, true) then
        local chars = utf8.len(place)
        if not chars or chars < 1 or chars > 40 then
            return nil, field
        end
        if place:find("[\"|\n]") or place:find("[%c]") then
            return nil, field
        end
        return "\"" .. place .. "\""
    end
    if #place > 16 or place:sub(-1) == "-" or not place:match("^[A-Za-z][A-Za-z%-]*$") then
        return nil, field
    end
    return place
end

function wb_emit(f)
    if type(f) ~= "table" or type(f.sealed) ~= "boolean" then
        return nil, "header"
    end
    if type(f.number) ~= "string" or not f.number:match("^%d%d%d%d$") then
        return nil, "number"
    end
    local from_text, ferr = place_text(f.from, "from")
    if not from_text then
        return nil, ferr
    end
    local to_text, terr = place_text(f.to, "to")
    if not to_text then
        return nil, terr
    end
    if math.type(f.count) ~= "integer" or f.count < 1 or f.count > 999 then
        return nil, "count"
    end
    if type(f.weight) ~= "number" or f.weight < 0.0001 or f.weight >= 10000 then
        return nil, "weight"
    end
    local weight_str = tostring(f.weight)
    if not (weight_str:match("^%d+$") or weight_str:match("^%d+%.%d+$")) then
        return nil, "weight"
    end
    if type(f.note) ~= "string" then
        return nil, "note"
    end
    local nchars = utf8.len(f.note)
    if not nchars or nchars > 200 or f.note:find("[\"|\n]") or f.note:find("[%c]") then
        return nil, "note"
    end
    return "WB/1/"
        .. (f.sealed and "S" or "O")
        .. DELIM
        .. f.number
        .. DELIM
        .. from_text
        .. DELIM
        .. to_text
        .. DELIM
        .. f.count
        .. " @ "
        .. weight_str
        .. DELIM
        .. "\""
        .. f.note
        .. "\""
end
]==],
}

F.boss7_act2 = {
    solution = [==[
-- Contract: the Loom (see the act's contract)

Loom = {}
Loom.INPUT_SIZE_MAX = 4096

local DELIM = " | "

local function take_delim(rest)
    if rest:sub(1, 3) ~= DELIM then
        return nil
    end
    return rest:sub(4)
end

local function parse_place(rest, field)
    if rest:sub(1, 1) == "\"" then
        local content = rest:match("^\"([^\"\n|]*)\"")
        if not content then
            return nil, field
        end
        local chars = utf8.len(content)
        if not chars or chars < 1 or chars > 40 or content:find("[%c]") then
            return nil, field
        end
        return content, rest:sub(#content + 3)
    end
    local token = rest:match("^[A-Za-z][A-Za-z%-]*")
    if not token or #token > 16 or token:sub(-1) == "-" then
        return nil, field
    end
    return token, rest:sub(#token + 1)
end

function Loom.parse(line)
    if type(line) ~= "string" then
        return nil, "header"
    end
    if #line > Loom.INPUT_SIZE_MAX then
        return nil, "too long"
    end
    if line:find("\0", 1, true) then
        return nil, "nul"
    end
    local seal = line:match("^WB/1/([OS])")
    if not seal then
        return nil, "header"
    end
    local rest = take_delim(line:sub(7))
    if not rest then
        return nil, "header"
    end
    local number = rest:match("^(%d%d%d%d)")
    if not number then
        return nil, "number"
    end
    rest = take_delim(rest:sub(5))
    if not rest then
        return nil, "number"
    end
    local from
    from, rest = parse_place(rest, "from")
    if not from then
        return nil, rest
    end
    rest = take_delim(rest)
    if not rest then
        return nil, "from"
    end
    local to
    to, rest = parse_place(rest, "to")
    if not to then
        return nil, rest
    end
    rest = take_delim(rest)
    if not rest then
        return nil, "to"
    end
    local digits = rest:match("^(%d+)")
    local count = digits and tonumber(digits)
    if not count or tostring(count) ~= digits or count < 1 or count > 999 then
        return nil, "count"
    end
    rest = rest:sub(#digits + 1)
    if rest:sub(1, 3) ~= " @ " then
        return nil, "count"
    end
    rest = rest:sub(4)
    local token = rest:match("^(%d+%.?%d*)")
    if not token or not (token:match("^%d+$") or token:match("^%d+%.%d+$")) then
        return nil, "weight"
    end
    local weight = tonumber(token)
    if not weight or weight < 0.0001 or weight >= 10000 then
        return nil, "weight"
    end
    rest = take_delim(rest:sub(#token + 1))
    if not rest then
        return nil, "weight"
    end
    local note = rest:match("^\"([^\"\n|]*)\"$")
    if not note then
        return nil, "note"
    end
    local nchars = utf8.len(note)
    if not nchars or nchars > 200 or note:find("[%c]") then
        return nil, "note"
    end
    return {
        sealed = seal == "S",
        number = number,
        from = from,
        to = to,
        count = count,
        weight = weight,
        note = note,
    }
end

local function place_text(place, field)
    if type(place) ~= "string" then
        return nil, field
    end
    if place:find(" ", 1, true) then
        local chars = utf8.len(place)
        if not chars or chars < 1 or chars > 40 then
            return nil, field
        end
        if place:find("[\"|\n]") or place:find("[%c]") then
            return nil, field
        end
        return "\"" .. place .. "\""
    end
    if #place > 16 or place:sub(-1) == "-" or not place:match("^[A-Za-z][A-Za-z%-]*$") then
        return nil, field
    end
    return place
end

function Loom.emit(f)
    if type(f) ~= "table" or type(f.sealed) ~= "boolean" then
        return nil, "header"
    end
    if type(f.number) ~= "string" or not f.number:match("^%d%d%d%d$") then
        return nil, "number"
    end
    local from_text, ferr = place_text(f.from, "from")
    if not from_text then
        return nil, ferr
    end
    local to_text, terr = place_text(f.to, "to")
    if not to_text then
        return nil, terr
    end
    if math.type(f.count) ~= "integer" or f.count < 1 or f.count > 999 then
        return nil, "count"
    end
    if type(f.weight) ~= "number" or f.weight < 0.0001 or f.weight >= 10000 then
        return nil, "weight"
    end
    local weight_str = tostring(f.weight)
    if not (weight_str:match("^%d+$") or weight_str:match("^%d+%.%d+$")) then
        return nil, "weight"
    end
    if type(f.note) ~= "string" then
        return nil, "note"
    end
    local nchars = utf8.len(f.note)
    if not nchars or nchars > 200 or f.note:find("[\"|\n]") or f.note:find("[%c]") then
        return nil, "note"
    end
    return "WB/1/"
        .. (f.sealed and "S" or "O")
        .. DELIM
        .. f.number
        .. DELIM
        .. from_text
        .. DELIM
        .. to_text
        .. DELIM
        .. f.count
        .. " @ "
        .. weight_str
        .. DELIM
        .. "\""
        .. f.note
        .. "\""
end

local SEALED_SET = {}
for _, w in ipairs({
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
}) do
    SEALED_SET[w] = true
end

function Loom.redact(note)
    local count = 0
    local out = note:gsub("%a+", function(word)
        if SEALED_SET[word:lower()] then
            count = count + 1
            return "[sealed]"
        end
        return word
    end)
    return out, count
end

function Loom.process(text)
    local out = {}
    local total = 0
    local n = 0
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        n = n + 1
        local f, err = Loom.parse(line)
        if not f then
            return nil, "line " .. n .. ": " .. err
        end
        local struck, strikes = Loom.redact(f.note)
        f.note = struck
        total = total + strikes
        local emitted, eerr = Loom.emit(f)
        if not emitted then
            return nil, "line " .. n .. ": " .. eerr
        end
        out[#out + 1] = emitted
    end
    return table.concat(out, "\n"), total
end

local function utf8_width(s)
    local width = 0
    local i = 1
    while i <= #s do
        local _, final = utf8.offset(s, 0, i)
        width = width + 1
        i = (final or i) + 1
    end
    return width
end

function Loom.print_ledger(rows)
    local fw, tw, cw, ww = 0, 0, 0, 0
    local prepared = {}
    for i, r in ipairs(rows) do
        local count_text = string.format("%d", r.count)
        local weight_text = tostring(r.weight)
        prepared[i] = {
            number = r.number,
            from = r.from,
            to = r.to,
            count = count_text,
            weight = weight_text,
        }
        fw = math.max(fw, utf8_width(r.from))
        tw = math.max(tw, utf8_width(r.to))
        cw = math.max(cw, #count_text)
        ww = math.max(ww, #weight_text)
    end
    local lines = {}
    for i, p in ipairs(prepared) do
        lines[i] = p.number
            .. "  "
            .. p.from
            .. string.rep(" ", fw - utf8_width(p.from))
            .. "  "
            .. p.to
            .. string.rep(" ", tw - utf8_width(p.to))
            .. "  "
            .. string.rep(" ", cw - #p.count)
            .. p.count
            .. "  "
            .. string.rep(" ", ww - #p.weight)
            .. p.weight
    end
    return table.concat(lines, "\n")
end
]==],
    wrong = [==[
-- Contract: the Loom (see the act's contract)
-- This weaving parses with one greedy match, the draft
-- office's way, and calls the swallow a parse.

Loom = {}
Loom.INPUT_SIZE_MAX = 4096

local function unquote(s)
    if s:sub(1, 1) == "\"" and s:sub(-1) == "\"" then
        return s:sub(2, -2)
    end
    return s
end

function Loom.parse(line)
    if type(line) ~= "string" then
        return nil, "header"
    end
    if #line > Loom.INPUT_SIZE_MAX then
        return nil, "too long"
    end
    if line:find("\0", 1, true) then
        return nil, "nul"
    end
    local seal, number, from, to, count_text, weight_text, note =
        line:match("^WB/1/([OS]) | (%d%d%d%d) | (.+) | (.+) | (%d+) @ ([0-9.]+) | \"(.*)\"$")
    if not seal then
        return nil, "header"
    end
    local count = tonumber(count_text)
    if not count or tostring(count) ~= count_text or count < 1 or count > 999 then
        return nil, "count"
    end
    local weight = tonumber(weight_text)
    if not weight or weight < 0.0001 or weight >= 10000 then
        return nil, "weight"
    end
    return {
        sealed = seal == "S",
        number = number,
        from = unquote(from),
        to = unquote(to),
        count = count,
        weight = weight,
        note = note,
    }
end

local function place_text(place, field)
    if type(place) ~= "string" then
        return nil, field
    end
    if place:find(" ", 1, true) then
        local chars = utf8.len(place)
        if not chars or chars < 1 or chars > 40 then
            return nil, field
        end
        if place:find("[\"|\n]") or place:find("[%c]") then
            return nil, field
        end
        return "\"" .. place .. "\""
    end
    if #place > 16 or place:sub(-1) == "-" or not place:match("^[A-Za-z][A-Za-z%-]*$") then
        return nil, field
    end
    return place
end

function Loom.emit(f)
    if type(f) ~= "table" or type(f.sealed) ~= "boolean" then
        return nil, "header"
    end
    if type(f.number) ~= "string" or not f.number:match("^%d%d%d%d$") then
        return nil, "number"
    end
    local from_text, ferr = place_text(f.from, "from")
    if not from_text then
        return nil, ferr
    end
    local to_text, terr = place_text(f.to, "to")
    if not to_text then
        return nil, terr
    end
    if math.type(f.count) ~= "integer" or f.count < 1 or f.count > 999 then
        return nil, "count"
    end
    if type(f.weight) ~= "number" or f.weight < 0.0001 or f.weight >= 10000 then
        return nil, "weight"
    end
    local weight_str = tostring(f.weight)
    if not (weight_str:match("^%d+$") or weight_str:match("^%d+%.%d+$")) then
        return nil, "weight"
    end
    if type(f.note) ~= "string" then
        return nil, "note"
    end
    local nchars = utf8.len(f.note)
    if not nchars or nchars > 200 or f.note:find("[\"|\n]") or f.note:find("[%c]") then
        return nil, "note"
    end
    return "WB/1/"
        .. (f.sealed and "S" or "O")
        .. " | "
        .. f.number
        .. " | "
        .. from_text
        .. " | "
        .. to_text
        .. " | "
        .. f.count
        .. " @ "
        .. weight_str
        .. " | "
        .. "\""
        .. f.note
        .. "\""
end

local SEALED_SET = {}
for _, w in ipairs({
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
}) do
    SEALED_SET[w] = true
end

function Loom.redact(note)
    local count = 0
    local out = note:gsub("%a+", function(word)
        if SEALED_SET[word:lower()] then
            count = count + 1
            return "[sealed]"
        end
        return word
    end)
    return out, count
end

function Loom.process(text)
    local out = {}
    local total = 0
    local n = 0
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        n = n + 1
        local f, err = Loom.parse(line)
        if not f then
            return nil, "line " .. n .. ": " .. err
        end
        local struck, strikes = Loom.redact(f.note)
        f.note = struck
        total = total + strikes
        local emitted, eerr = Loom.emit(f)
        if not emitted then
            return nil, "line " .. n .. ": " .. eerr
        end
        out[#out + 1] = emitted
    end
    return table.concat(out, "\n"), total
end

local function utf8_width(s)
    local width = 0
    local i = 1
    while i <= #s do
        local _, final = utf8.offset(s, 0, i)
        width = width + 1
        i = (final or i) + 1
    end
    return width
end

function Loom.print_ledger(rows)
    local fw, tw, cw, ww = 0, 0, 0, 0
    local prepared = {}
    for i, r in ipairs(rows) do
        local count_text = string.format("%d", r.count)
        local weight_text = tostring(r.weight)
        prepared[i] = {
            number = r.number,
            from = r.from,
            to = r.to,
            count = count_text,
            weight = weight_text,
        }
        fw = math.max(fw, utf8_width(r.from))
        tw = math.max(tw, utf8_width(r.to))
        cw = math.max(cw, #count_text)
        ww = math.max(ww, #weight_text)
    end
    local lines = {}
    for i, p in ipairs(prepared) do
        lines[i] = p.number
            .. "  "
            .. p.from
            .. string.rep(" ", fw - utf8_width(p.from))
            .. "  "
            .. p.to
            .. string.rep(" ", tw - utf8_width(p.to))
            .. "  "
            .. string.rep(" ", cw - #p.count)
            .. p.count
            .. "  "
            .. string.rep(" ", ww - #p.weight)
            .. p.weight
    end
    return table.concat(lines, "\n")
end
]==],
    wrong_first_fail = "a3",
}

F.d8l1 = {
    solution = [==[
-- Contract: KEYRING / shelve (see the level's contract)

local ring_keys = {}
local ring_count = 0
local KEY_MAX = 64
local KEY_BYTES_MAX = 24

local function key_ok(key)
    return type(key) == "string" and #key >= 1 and #key <= KEY_BYTES_MAX
end

local M = {}

function M.add(key)
    if not key_ok(key) or ring_keys[key] or ring_count >= KEY_MAX then
        return false
    end
    ring_keys[key] = true
    ring_count = ring_count + 1
    return true
end

function M.has(key)
    return ring_keys[key] == true
end

function M.count()
    return ring_count
end

function M.names()
    local out = {}
    for k in pairs(ring_keys) do
        out[#out + 1] = k
    end
    table.sort(out)
    return out
end

function M.clear()
    ring_keys = {}
    ring_count = 0
end

KEYRING = M

local ROOM_NAMES = {
    "assert",
    "error",
    "ipairs",
    "next",
    "pairs",
    "pcall",
    "select",
    "tonumber",
    "tostring",
    "type",
    "xpcall",
    "getmetatable",
    "setmetatable",
    "rawget",
    "rawset",
    "rawequal",
    "rawlen",
}
local ROOM_LIBS = { "coroutine", "math", "string", "table", "utf8" }

local loaded = {}
local loading = {}
local stack = {}

local shelve_impl

local function new_room()
    local room = {}
    for _, n in ipairs(ROOM_NAMES) do
        room[n] = _ENV[n]
    end
    for _, n in ipairs(ROOM_LIBS) do
        local lib = {}
        for k, v in pairs(_ENV[n]) do
            lib[k] = v
        end
        room[n] = lib
    end
    room.shelve = shelve_impl
    return room
end

function shelve_impl(name, source)
    if type(name) ~= "string" or name == "" then
        return nil, "a module wants a name"
    end
    if type(source) ~= "string" then
        return nil, "a module wants text"
    end
    if loaded[name] ~= nil then
        return loaded[name]
    end
    if loading[name] then
        local path = {}
        local on_path = false
        for _, n in ipairs(stack) do
            if n == name then
                on_path = true
            end
            if on_path then
                path[#path + 1] = n
            end
        end
        path[#path + 1] = name
        return nil, "shelving cycle: " .. table.concat(path, " -> ")
    end
    loading[name] = true
    stack[#stack + 1] = name
    local room = new_room()
    local chunk, cerr = load(source, name, "t", room)
    local ok, result
    if chunk then
        ok, result = pcall(chunk)
    end
    stack[#stack] = nil
    loading[name] = nil
    if not chunk then
        return nil, cerr
    end
    if not ok then
        return nil, result
    end
    if type(result) ~= "table" then
        return nil, "a module returns a table"
    end
    loaded[name] = result
    return result
end

shelve = shelve_impl
]==],
    wrong = [==[
-- Contract: KEYRING / shelve (see the level's contract)
-- The keyring is honestly built; the shelving keeps
-- no cache — every asking runs the chunk again.

local ring_keys = {}
local ring_count = 0
local KEY_MAX = 64
local KEY_BYTES_MAX = 24

local function key_ok(key)
    return type(key) == "string" and #key >= 1 and #key <= KEY_BYTES_MAX
end

local M = {}

function M.add(key)
    if not key_ok(key) or ring_keys[key] or ring_count >= KEY_MAX then
        return false
    end
    ring_keys[key] = true
    ring_count = ring_count + 1
    return true
end

function M.has(key)
    return ring_keys[key] == true
end

function M.count()
    return ring_count
end

function M.names()
    local out = {}
    for k in pairs(ring_keys) do
        out[#out + 1] = k
    end
    table.sort(out)
    return out
end

function M.clear()
    ring_keys = {}
    ring_count = 0
end

KEYRING = M

local ROOM_NAMES = {
    "assert",
    "error",
    "ipairs",
    "next",
    "pairs",
    "pcall",
    "select",
    "tonumber",
    "tostring",
    "type",
    "xpcall",
    "getmetatable",
    "setmetatable",
    "rawget",
    "rawset",
    "rawequal",
    "rawlen",
}
local ROOM_LIBS = { "coroutine", "math", "string", "table", "utf8" }

local loading = {}
local stack = {}

local shelve_impl

local function new_room()
    local room = {}
    for _, n in ipairs(ROOM_NAMES) do
        room[n] = _ENV[n]
    end
    for _, n in ipairs(ROOM_LIBS) do
        local lib = {}
        for k, v in pairs(_ENV[n]) do
            lib[k] = v
        end
        room[n] = lib
    end
    room.shelve = shelve_impl
    return room
end

function shelve_impl(name, source)
    if type(name) ~= "string" or name == "" then
        return nil, "a module wants a name"
    end
    if type(source) ~= "string" then
        return nil, "a module wants text"
    end
    if loading[name] then
        local path = {}
        local on_path = false
        for _, n in ipairs(stack) do
            if n == name then
                on_path = true
            end
            if on_path then
                path[#path + 1] = n
            end
        end
        path[#path + 1] = name
        return nil, "shelving cycle: " .. table.concat(path, " -> ")
    end
    loading[name] = true
    stack[#stack + 1] = name
    local room = new_room()
    local chunk, cerr = load(source, name, "t", room)
    local ok, result
    if chunk then
        ok, result = pcall(chunk)
    end
    stack[#stack] = nil
    loading[name] = nil
    if not chunk then
        return nil, cerr
    end
    if not ok then
        return nil, result
    end
    if type(result) ~= "table" then
        return nil, "a module returns a table"
    end
    return result
end

shelve = shelve_impl
]==],
    wrong_first_fail = "v3",
}

F.d8l2 = {
    solution = [==[
-- Contract: SHELF / make_room / census / run_guest (see the level's contract)

SHELF = {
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

local GUEST_STEP_MAX = 50000
local LIBS = { coroutine = true, math = true, string = true, table = true, utf8 = true }
local ON_SHELF = {}
for _, n in ipairs(SHELF) do
    ON_SHELF[n] = true
end

function make_room(grants)
    if type(grants) ~= "table" then
        return nil, "the grants are a list of names"
    end
    local room = {}
    for _, name in ipairs(grants) do
        if type(name) ~= "string" or not ON_SHELF[name] then
            return nil, "no such key on the shelf: " .. tostring(name)
        end
        if room[name] == nil then
            if LIBS[name] then
                local lib = {}
                for k, v in pairs(_ENV[name]) do
                    lib[k] = v
                end
                room[name] = lib
            else
                room[name] = _ENV[name]
            end
        end
    end
    return room
end

function census(room)
    local out = {}
    if type(room) == "table" then
        for k in pairs(room) do
            out[#out + 1] = tostring(k)
        end
    end
    table.sort(out)
    return out
end

function run_guest(source, room)
    if type(source) ~= "string" then
        return false, "a guest arrives as text"
    end
    if type(room) ~= "table" then
        return false, "a guest wants a room"
    end
    local ok, value = load_bounded(source, "guest", room, GUEST_STEP_MAX)
    if not ok then
        return false, value
    end
    return true, value
end
]==],
    wrong = [==[
-- Contract: SHELF / make_room / census / run_guest (see the level's contract)
-- The rooms are honestly built; the door is the raw
-- verb, with no budget of its own upon it.

SHELF = {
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

local LIBS = { coroutine = true, math = true, string = true, table = true, utf8 = true }
local ON_SHELF = {}
for _, n in ipairs(SHELF) do
    ON_SHELF[n] = true
end

function make_room(grants)
    if type(grants) ~= "table" then
        return nil, "the grants are a list of names"
    end
    local room = {}
    for _, name in ipairs(grants) do
        if type(name) ~= "string" or not ON_SHELF[name] then
            return nil, "no such key on the shelf: " .. tostring(name)
        end
        if room[name] == nil then
            if LIBS[name] then
                local lib = {}
                for k, v in pairs(_ENV[name]) do
                    lib[k] = v
                end
                room[name] = lib
            else
                room[name] = _ENV[name]
            end
        end
    end
    return room
end

function census(room)
    local out = {}
    if type(room) == "table" then
        for k in pairs(room) do
            out[#out + 1] = tostring(k)
        end
    end
    table.sort(out)
    return out
end

function run_guest(source, room)
    if type(source) ~= "string" then
        return false, "a guest arrives as text"
    end
    if type(room) ~= "table" then
        return false, "a guest wants a room"
    end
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
]==],
    wrong_first_fail = "a4",
}

F.d8l3 = {
    solution = [==[
-- Contract: load_config / declare_globals (see the level's contract)

local CONFIG_STEP_MAX = 50000

function load_config(text)
    if type(text) ~= "string" then
        return nil, "a manifest is text"
    end
    local room = {}
    local ok, ret = load_bounded(text, "config", room, CONFIG_STEP_MAX)
    if not ok then
        return nil, ret
    end
    if ret ~= nil then
        return nil, "a manifest returns nothing"
    end
    local listed = { days = true, name = true, toll = true }
    for k in pairs(room) do
        if not listed[k] then
            return nil, "unlisted field: " .. tostring(k)
        end
    end
    local name = room.name
    if type(name) ~= "string" or #name < 1 or #name > 40 then
        return nil, "the name field wants a string of 1..40 bytes"
    end
    local days = room.days
    if math.type(days) ~= "integer" or days < 1 or days > 31 then
        return nil, "the days field wants an integer of 1..31"
    end
    local toll = room.toll
    if type(toll) ~= "number" or toll < 0 or toll > 1000 then
        return nil, "the toll field wants a number of 0..1000"
    end
    return { name = name, days = days, toll = toll }
end

function declare_globals(source)
    if type(source) ~= "string" then
        return {}
    end
    local locals = {}
    local found = {}
    for line in (source .. "\n"):gmatch("(.-)\n") do
        local trimmed = line:match("^%s*(.-)%s*$")
        if trimmed ~= "" and trimmed:sub(1, 2) ~= "--" then
            local lfunc = trimmed:match("^local%s+function%s+([%a_][%w_]*)")
            local lname = trimmed:match("^local%s+([%a_][%w_]*)")
            if lfunc then
                locals[lfunc] = true
            elseif lname then
                locals[lname] = true
            else
                local gfunc = trimmed:match("^function%s+([%a_][%w_]*)%s*%(")
                local gname = trimmed:match("^([%a_][%w_]*)%s*=%s*[^=]")
                local name = gfunc or gname
                if name and not locals[name] then
                    found[name] = true
                end
            end
        end
    end
    local out = {}
    for k in pairs(found) do
        out[#out + 1] = k
    end
    table.sort(out)
    return out
end
]==],
    wrong = [==[
-- Contract: load_config / declare_globals (see the level's contract)
-- The customs desk is honest; the audit counts any
-- name a line carries, locals and fields and all.

local CONFIG_STEP_MAX = 50000

function load_config(text)
    if type(text) ~= "string" then
        return nil, "a manifest is text"
    end
    local room = {}
    local ok, ret = load_bounded(text, "config", room, CONFIG_STEP_MAX)
    if not ok then
        return nil, ret
    end
    if ret ~= nil then
        return nil, "a manifest returns nothing"
    end
    local listed = { days = true, name = true, toll = true }
    for k in pairs(room) do
        if not listed[k] then
            return nil, "unlisted field: " .. tostring(k)
        end
    end
    local name = room.name
    if type(name) ~= "string" or #name < 1 or #name > 40 then
        return nil, "the name field wants a string of 1..40 bytes"
    end
    local days = room.days
    if math.type(days) ~= "integer" or days < 1 or days > 31 then
        return nil, "the days field wants an integer of 1..31"
    end
    local toll = room.toll
    if type(toll) ~= "number" or toll < 0 or toll > 1000 then
        return nil, "the toll field wants a number of 0..1000"
    end
    return { name = name, days = days, toll = toll }
end

function declare_globals(source)
    if type(source) ~= "string" then
        return {}
    end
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
]==],
    wrong_first_fail = "v5",
}

F.boss8_act1 = {
    solution = [==[
-- Contract: Hostel (see the act's contract)

local SHELF = {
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
    "getmetatable",
    "setmetatable",
    "rawget",
    "rawset",
    "rawequal",
    "rawlen",
}
local ON_SHELF = {}
for _, n in ipairs(SHELF) do
    ON_SHELF[n] = true
end
local LIBS = { coroutine = true, math = true, string = true, table = true, utf8 = true }
local LOAD_STEP_MAX = 100000

local book = {}
local loading = {}
local stack = {}

local admit_impl

local function build_room(grants)
    if type(grants) ~= "table" then
        return nil, "the grants are a list of names"
    end
    local room = {}
    for _, name in ipairs(grants) do
        if type(name) ~= "string" or not ON_SHELF[name] then
            return nil, "no such key on the shelf: " .. tostring(name)
        end
        if room[name] == nil then
            if LIBS[name] then
                local lib = {}
                for k, v in pairs(_ENV[name]) do
                    lib[k] = v
                end
                room[name] = lib
            else
                room[name] = _ENV[name]
            end
        end
    end
    room.borrow = function(n, s, g)
        return admit_impl(n, s, g)
    end
    return room
end

function admit_impl(name, source, grants)
    if type(name) ~= "string" or name == "" then
        return nil, "a guest wants a name"
    end
    if type(source) ~= "string" then
        return nil, "a guest arrives as text"
    end
    if loading[name] then
        local path = {}
        local on_path = false
        for _, n in ipairs(stack) do
            if n == name then
                on_path = true
            end
            if on_path then
                path[#path + 1] = n
            end
        end
        path[#path + 1] = name
        return nil, "borrowing cycle: " .. table.concat(path, " -> ")
    end
    local room, rerr = build_room(grants)
    if not room then
        return nil, rerr
    end
    loading[name] = true
    stack[#stack + 1] = name
    local ok, result = load_bounded(source, name, room, LOAD_STEP_MAX)
    stack[#stack] = nil
    loading[name] = nil
    if not ok then
        return nil, result
    end
    if type(result) ~= "table" then
        return nil, "a guest returns a table"
    end
    book[name] = { module = result, room = room }
    return result
end

Hostel = {}

function Hostel.admit(name, source, grants)
    local module, err = admit_impl(name, source, grants)
    if module == nil then
        return nil, err
    end
    return true
end

function Hostel.call(name, fname, ...)
    local rec = book[name]
    if not rec then
        return nil, "no guest under that name: " .. tostring(name)
    end
    local f = rec.module[fname]
    if type(f) ~= "function" then
        return nil, "the guest has no such function: " .. tostring(fname)
    end
    local results = { pcall(f, ...) }
    if not results[1] then
        return nil, results[2]
    end
    return table.unpack(results, 2)
end

function Hostel.unload(name)
    if not book[name] then
        return nil, "no guest under that name: " .. tostring(name)
    end
    book[name] = nil
    return true
end

function Hostel.guests()
    local out = {}
    for k in pairs(book) do
        out[#out + 1] = k
    end
    table.sort(out)
    return out
end

function Hostel.room_of(name)
    local rec = book[name]
    if not rec then
        return nil
    end
    return rec.room
end
]==],
}

F.boss8_act2 = {
    solution = [==[
-- Contract: Host (see the act's contract)

local SHELF = {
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
    "getmetatable",
    "setmetatable",
    "rawget",
    "rawset",
    "rawequal",
    "rawlen",
}
local ON_SHELF = {}
for _, n in ipairs(SHELF) do
    ON_SHELF[n] = true
end
local LIBS = { coroutine = true, math = true, string = true, table = true, utf8 = true }
local LOAD_STEP_MAX = 100000

Host = {}

function Host.new()
    local ledger = {}
    local loading = {}
    local stack = {}
    local host = {}

    local admit_impl

    local function build_room(grants)
        if type(grants) ~= "table" then
            return nil, "the grants are a list of names"
        end
        local room = {}
        for _, name in ipairs(grants) do
            if type(name) ~= "string" or not ON_SHELF[name] then
                return nil, "no such key on the shelf: " .. tostring(name)
            end
            if room[name] == nil then
                if LIBS[name] then
                    local lib = {}
                    for k, v in pairs(_ENV[name]) do
                        lib[k] = v
                    end
                    room[name] = lib
                else
                    room[name] = _ENV[name]
                end
            end
        end
        room.borrow = function(n, s, g)
            return admit_impl(n, s, g)
        end
        return room
    end

    function admit_impl(name, source, grants)
        if type(name) ~= "string" or name == "" then
            return nil, "a guest wants a name"
        end
        if type(source) ~= "string" then
            return nil, "a guest arrives as text"
        end
        if loading[name] then
            local path = {}
            local on_path = false
            for _, n in ipairs(stack) do
                if n == name then
                    on_path = true
                end
                if on_path then
                    path[#path + 1] = n
                end
            end
            path[#path + 1] = name
            return nil, "borrowing cycle: " .. table.concat(path, " -> ")
        end
        if ledger[name] then
            return nil, "already in the house: " .. name
        end
        local room, rerr = build_room(grants)
        if not room then
            return nil, rerr
        end
        loading[name] = true
        stack[#stack + 1] = name
        local ok, result = load_bounded(source, name, room, LOAD_STEP_MAX)
        stack[#stack] = nil
        loading[name] = nil
        if not ok then
            return nil, result
        end
        if type(result) ~= "table" then
            return nil, "a guest returns a table"
        end
        ledger[name] = { module = result, room = room, grants = grants }
        return result
    end

    function host:admit(name, source, grants)
        local module, err = admit_impl(name, source, grants)
        if module == nil then
            return nil, err
        end
        return true
    end

    function host:call(name, fname, ...)
        local rec = ledger[name]
        if not rec then
            return nil, "no guest under that name: " .. tostring(name)
        end
        local f = rec.module[fname]
        if type(f) ~= "function" then
            return nil, "the guest has no such function: " .. tostring(fname)
        end
        local results = { pcall(f, ...) }
        if not results[1] then
            return nil, results[2]
        end
        return table.unpack(results, 2)
    end

    function host:unload(name)
        if not ledger[name] then
            return nil, "no guest under that name: " .. tostring(name)
        end
        ledger[name] = nil
        return true
    end

    function host:guests()
        local out = {}
        for k in pairs(ledger) do
            out[#out + 1] = k
        end
        table.sort(out)
        return out
    end

    function host:room_of(name)
        local rec = ledger[name]
        if not rec then
            return nil
        end
        return rec.room
    end

    return host
end
]==],
    wrong = [==[
-- Contract: Host (see the act's contract)
-- The keeping is honest but for one seam: every
-- guest of a host is loaded into the one room the
-- host built at its making, so a departed guest's
-- leavings are still on the table when the next
-- guest under its name sits down.

local SHELF = {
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
    "getmetatable",
    "setmetatable",
    "rawget",
    "rawset",
    "rawequal",
    "rawlen",
}
local ON_SHELF = {}
for _, n in ipairs(SHELF) do
    ON_SHELF[n] = true
end
local LIBS = { coroutine = true, math = true, string = true, table = true, utf8 = true }
local LOAD_STEP_MAX = 100000

Host = {}

function Host.new()
    local ledger = {}
    local loading = {}
    local stack = {}
    local host = {}
    local shared_room = {}

    local admit_impl

    local function check_grants(grants)
        if type(grants) ~= "table" then
            return nil, "the grants are a list of names"
        end
        for _, name in ipairs(grants) do
            if type(name) ~= "string" or not ON_SHELF[name] then
                return nil, "no such key on the shelf: " .. tostring(name)
            end
        end
        return true
    end

    function admit_impl(name, source, grants)
        if type(name) ~= "string" or name == "" then
            return nil, "a guest wants a name"
        end
        if type(source) ~= "string" then
            return nil, "a guest arrives as text"
        end
        if loading[name] then
            local path = {}
            local on_path = false
            for _, n in ipairs(stack) do
                if n == name then
                    on_path = true
                end
                if on_path then
                    path[#path + 1] = n
                end
            end
            path[#path + 1] = name
            return nil, "borrowing cycle: " .. table.concat(path, " -> ")
        end
        if ledger[name] then
            return nil, "already in the house: " .. name
        end
        local ok_g, gerr = check_grants(grants)
        if not ok_g then
            return nil, gerr
        end
        loading[name] = true
        stack[#stack + 1] = name
        local ok, result = load_bounded(source, name, shared_room, LOAD_STEP_MAX)
        stack[#stack] = nil
        loading[name] = nil
        if not ok then
            return nil, result
        end
        if type(result) ~= "table" then
            return nil, "a guest returns a table"
        end
        ledger[name] = { module = result, grants = grants }
        return result
    end

    function host:admit(name, source, grants)
        local module, err = admit_impl(name, source, grants)
        if module == nil then
            return nil, err
        end
        return true
    end

    function host:call(name, fname, ...)
        local rec = ledger[name]
        if not rec then
            return nil, "no guest under that name: " .. tostring(name)
        end
        local f = rec.module[fname]
        if type(f) ~= "function" then
            return nil, "the guest has no such function: " .. tostring(fname)
        end
        local results = { pcall(f, ...) }
        if not results[1] then
            return nil, results[2]
        end
        return table.unpack(results, 2)
    end

    function host:unload(name)
        if not ledger[name] then
            return nil, "no guest under that name: " .. tostring(name)
        end
        ledger[name] = nil
        return true
    end

    function host:guests()
        local out = {}
        for k in pairs(ledger) do
            out[#out + 1] = k
        end
        table.sort(out)
        return out
    end

    function host:room_of(name)
        if not ledger[name] then
            return nil
        end
        return shared_room
    end

    for _, n in ipairs(SHELF) do
        if LIBS[n] then
            local lib = {}
            for k, v in pairs(_ENV[n]) do
                lib[k] = v
            end
            shared_room[n] = lib
        else
            shared_room[n] = _ENV[n]
        end
    end
    shared_room.borrow = function(n, s, g)
        return admit_impl(n, s, g)
    end

    return host
end
]==],
    wrong_first_fail = "v5",
}

for name, fixture in pairs(require("fixtures9")) do
    F[name] = fixture
end

for name, fixture in pairs(require("fixtures10")) do
    F[name] = fixture
end

for name, fixture in pairs(require("fixtures11")) do
    F[name] = fixture
end

for name, fixture in pairs(require("fixturesg1")) do
    F[name] = fixture
end

return F
