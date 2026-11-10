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

return F
