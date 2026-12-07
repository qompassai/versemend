-- Reference solutions and pinned wrong drafts for Track 1 (Games),
-- The Tablewright's Yard. Mirrors tests/fixtures9.lua: each entry is
-- { solution, wrong, wrong_first_fail } and the selftest gates every
-- one generically. Solutions live here, never in the game.
local F = {}

F.g1l1 = {
    solution = [[
game = {}
local STEP_MS = 100
local STEP_MAX = 8
function game.load(state)
    state.world = { wheel = 0, hand = {}, steps = 0, dealt = 0, dropped_ms = 0, carry = 0 }
end
local function deal_one(w)
    w.steps = w.steps + 1
    w.dealt = w.dealt + 1
    w.wheel = w.steps % 12
    w.hand[#w.hand + 1] = ((w.dealt - 1) % 12) + 1
    if #w.hand > 3 then table.remove(w.hand, 1) end
end
function game.update(state, dt_ms)
    assert(type(dt_ms) == "number" and dt_ms >= 0, "dt")
    local w = state.world
    w.carry = w.carry + dt_ms
    local ran = 0
    while w.carry >= STEP_MS and ran < STEP_MAX do
        deal_one(w)
        w.carry = w.carry - STEP_MS
        ran = ran + 1
    end
    if w.carry >= STEP_MS then
        w.dropped_ms = w.dropped_ms + w.carry
        w.carry = 0
    end
end
function game.draw(state)
    local w = state.world
    return { "wheel:" .. w.wheel, "hand:" .. table.concat(w.hand, ","), "steps:" .. w.steps }
end
]],
    wrong = [[
game = {}
function game.load(state)
    state.world = { wheel = 0, hand = {}, steps = 0, dealt = 0, dropped_ms = 0, carry = 0 }
end
function game.update(state, dt_ms)
    local w = state.world
    w.steps = w.steps + 1
    w.dealt = w.dealt + 1
    w.wheel = w.steps % 12
    w.hand[#w.hand + 1] = ((w.dealt - 1) % 12) + 1
    if #w.hand > 3 then table.remove(w.hand, 1) end
end
function game.draw(state)
    local w = state.world
    return { "wheel:" .. w.wheel, "hand:" .. table.concat(w.hand, ","), "steps:" .. w.steps }
end
]],
    wrong_first_fail = "v1",
}

F.g1l2 = {
    solution = [[
game = {}
local NAME_MAX = 24
local function refuse(state, why)
    state.load_error = "pack: " .. why
    state.world = { rooms = 0, guests = 0, names = {} }
end
local function is_data(v, depth)
    local t = type(v)
    if t == "function" or t == "userdata" or t == "thread" then return false end
    if t ~= "table" then return true end
    if depth > 6 then return false end
    for k, val in pairs(v) do
        if type(k) ~= "string" and type(k) ~= "number" then return false end
        if not is_data(val, depth + 1) then return false end
    end
    return true
end
function game.load(state, pack)
    if type(pack) ~= "string" then return refuse(state, "absent") end
    local room = {}
    local ok, ret = load_bounded(pack, "pack", room, 10000)
    if not ok then return refuse(state, "did not run") end
    if next(room) ~= nil then return refuse(state, "proclaimed") end
    if type(ret) ~= "table" then return refuse(state, "no table") end
    for k in pairs(ret) do
        if k ~= "rooms" and k ~= "guests" then return refuse(state, "rooms or guests") end
    end
    if type(ret.rooms) ~= "table" then return refuse(state, "rooms") end
    if type(ret.guests) ~= "table" then return refuse(state, "guests") end
    if not is_data(ret.rooms, 0) or not is_data(ret.guests, 0) then return refuse(state, "not data") end
    local room_count = 0
    for name, r in pairs(ret.rooms) do
        if type(name) ~= "string" or #name == 0 or #name > NAME_MAX or type(r) ~= "table" then
            return refuse(state, "room " .. tostring(name))
        end
        local keys = 0
        for k in pairs(r) do
            keys = keys + 1
            if k ~= "seats" then return refuse(state, "room " .. name .. " key " .. tostring(k)) end
        end
        if keys ~= 1 or type(r.seats) ~= "number" or r.seats % 1 ~= 0 or r.seats < 1 or r.seats > 12 then
            return refuse(state, "seats in " .. name)
        end
        room_count = room_count + 1
    end
    if #ret.guests < 1 or #ret.guests > 6 then return refuse(state, "guests") end
    local names, seen = {}, {}
    for i, g in ipairs(ret.guests) do
        if type(g) ~= "table" then return refuse(state, "guest " .. i) end
        for k in pairs(g) do
            if k ~= "name" and k ~= "script" then return refuse(state, "guest " .. i) end
        end
        if type(g.name) ~= "string" or #g.name == 0 or #g.name > NAME_MAX or seen[g.name] then
            return refuse(state, "guest " .. i .. " name")
        end
        seen[g.name] = true
        if type(g.script) ~= "table" or #g.script < 1 or #g.script > 40 then
            return refuse(state, "guest " .. i .. " script")
        end
        for _, ins in ipairs(g.script) do
            if type(ins) ~= "table" then return refuse(state, "guest " .. i .. " script") end
        end
        names[#names + 1] = g.name
    end
    state.load_error = nil
    state.world = { rooms = room_count, guests = #ret.guests, names = names }
end
function game.update(state, dt_ms) end
function game.draw(state)
    local w = state.world
    return { "rooms:" .. w.rooms, "guests:" .. w.guests }
end
]],
    wrong = [[
game = {}
function game.load(state, pack)
    state.world = { rooms = 0, guests = 0, names = {} }
    if type(pack) ~= "string" then
        state.load_error = "pack: absent"
        return
    end
    local chunk = load(pack, "pack", "t", {})
    if not chunk then
        state.load_error = "pack: did not run"
        return
    end
    local ret = chunk()
    if type(ret) ~= "table" then
        state.load_error = "pack: no table"
        return
    end
    local rooms = 0
    if type(ret.rooms) == "table" then
        for _ in pairs(ret.rooms) do rooms = rooms + 1 end
    end
    local names = {}
    if type(ret.guests) == "table" then
        for _, g in ipairs(ret.guests) do names[#names + 1] = g.name end
    end
    state.load_error = nil
    state.world = { rooms = rooms, guests = #names, names = names }
end
function game.update(state, dt_ms) end
function game.draw(state)
    local w = state.world
    return { "rooms:" .. w.rooms, "guests:" .. w.guests }
end
]],
    wrong_first_fail = "a1",
}

local PACK_LAW = [[
local NAME_MAX = 24
local function is_data(v, depth)
    local t = type(v)
    if t == "function" or t == "userdata" or t == "thread" then return false end
    if t ~= "table" then return true end
    if depth > 6 then return false end
    for k, val in pairs(v) do
        if type(k) ~= "string" and type(k) ~= "number" then return false end
        if not is_data(val, depth + 1) then return false end
    end
    return true
end
local function judge_pack(pack)
    if type(pack) ~= "string" then return nil, "absent" end
    local room = {}
    local ok, ret = load_bounded(pack, "pack", room, 10000)
    if not ok then return nil, "did not run" end
    if next(room) ~= nil then return nil, "proclaimed" end
    if type(ret) ~= "table" then return nil, "no table" end
    for k in pairs(ret) do
        if k ~= "rooms" and k ~= "guests" then return nil, "rooms or guests" end
    end
    if type(ret.rooms) ~= "table" then return nil, "rooms" end
    if type(ret.guests) ~= "table" then return nil, "guests" end
    if not is_data(ret.rooms, 0) or not is_data(ret.guests, 0) then return nil, "not data" end
    for name, r in pairs(ret.rooms) do
        if type(name) ~= "string" or #name == 0 or #name > NAME_MAX or type(r) ~= "table" then
            return nil, "room " .. tostring(name)
        end
        local keys = 0
        for k in pairs(r) do
            keys = keys + 1
            if k ~= "seats" then return nil, "room " .. name .. " key " .. tostring(k) end
        end
        if keys ~= 1 or type(r.seats) ~= "number" or r.seats % 1 ~= 0 or r.seats < 1 or r.seats > 12 then
            return nil, "seats in " .. name
        end
    end
    if #ret.guests < 1 or #ret.guests > 6 then return nil, "guests" end
    local seen = {}
    for i, g in ipairs(ret.guests) do
        if type(g) ~= "table" then return nil, "guest " .. i end
        for k in pairs(g) do
            if k ~= "name" and k ~= "script" then return nil, "guest " .. i end
        end
        if type(g.name) ~= "string" or #g.name == 0 or #g.name > NAME_MAX or seen[g.name] then
            return nil, "guest " .. i .. " name"
        end
        seen[g.name] = true
        if type(g.script) ~= "table" or #g.script < 1 or #g.script > 40 then
            return nil, "guest " .. i .. " script"
        end
        for m, ins in ipairs(g.script) do
            if type(ins) ~= "table" then return nil, "guest " .. i .. " script" end
            local keys, kind = 0, nil
            for k, v in pairs(ins) do
                keys = keys + 1
                kind = k
                if k == "wait" then
                    if type(v) ~= "number" or v % 1 ~= 0 or v < 0 or v > 60000 then
                        return nil, "guest " .. i .. " instruction " .. m
                    end
                elseif k == "say" or k == "act" then
                    if type(v) ~= "string" or #v > 80 then
                        return nil, "guest " .. i .. " instruction " .. m
                    end
                elseif k == "loop" then
                    if v ~= true then return nil, "guest " .. i .. " instruction " .. m end
                else
                    return nil, "guest " .. i .. " instruction " .. m
                end
            end
            if keys ~= 1 then return nil, "guest " .. i .. " instruction " .. m end
        end
    end
    return ret.guests
end
]]

local GUEST_LAW = [[
local STEP_MS = 100
local GUEST_STEP_MAX = 16
local function guest_body(guest, emit)
    local pc, waited = 1, 0
    local script = guest.script
    while pc <= #script do
        local ins = script[pc]
        if ins.wait ~= nil then
            waited = waited + STEP_MS
            if waited >= ins.wait then
                waited = 0
                pc = pc + 1
                coroutine.yield("did")
            else
                coroutine.yield("rest")
            end
        else
            coroutine.yield("ask")
            if ins.say ~= nil then
                emit(guest.name .. ": " .. ins.say)
                pc = pc + 1
            elseif ins.act ~= nil then
                emit(guest.name .. " *" .. ins.act .. "*")
                pc = pc + 1
            elseif ins.loop ~= nil then
                pc = 1
            end
        end
    end
end
local function run_guest(seat, emit, is_parked, is_done, park, finish)
    local co = seat.co
    local spent = 0
    while coroutine.status(co) ~= "dead" do
        local ok, tag = coroutine.resume(co)
        if not ok then
            park(seat.name)
            return
        end
        if coroutine.status(co) == "dead" then
            finish(seat.name)
            return
        end
        if tag == "rest" then
            return
        elseif tag == "did" then
            spent = spent + 1
            if spent > GUEST_STEP_MAX then
                park(seat.name)
                coroutine.close(co)
                return
            end
        elseif tag == "ask" then
            if spent >= GUEST_STEP_MAX then
                park(seat.name)
                coroutine.close(co)
                return
            end
            spent = spent + 1
        end
    end
    finish(seat.name)
end
]]

F.g1l3 = {
    solution = [[
game = { effect = { segments = {
    { name = "enter", ms = 200, from = 0, to = 100 },
    { name = "hold", ms = 600, level = 100 },
    { name = "exit", ms = 200, from = 100, to = 0 },
} } }
]] .. PACK_LAW .. GUEST_LAW .. [[
local STEP_MAX = 8
local function empty_world()
    return { log = {}, parked = {}, done = {}, names = {}, seated = 0, steps = 0, carry = 0, dropped_ms = 0 }
end
function game.load(state, pack)
    local guests, why = judge_pack(pack)
    if not guests then
        state.load_error = "pack: " .. why
        state.world = empty_world()
        state.seats = {}
        return
    end
    state.load_error = nil
    local world = empty_world()
    world.seated = #guests
    state.seats = {}
    for i, g in ipairs(guests) do
        world.names[i] = g.name
        state.seats[i] = { name = g.name, co = coroutine.create(function()
            guest_body(g, function(line)
                world.log[#world.log + 1] = line
            end)
        end) }
    end
    state.world = world
end
local function fixed_step(state)
    local world = state.world
    world.steps = world.steps + 1
    for _, seat in ipairs(state.seats) do
        if not world.parked[seat.name] and not world.done[seat.name] then
            run_guest(seat, nil, nil, nil, function(name)
                world.parked[name] = true
                world.log[#world.log + 1] = name .. " is parked"
            end, function(name)
                world.done[name] = true
            end)
        end
    end
end
function game.update(state, dt_ms)
    assert(type(dt_ms) == "number" and dt_ms >= 0, "dt")
    local world = state.world
    world.carry = world.carry + dt_ms
    local ran = 0
    while world.carry >= STEP_MS and ran < STEP_MAX do
        fixed_step(state)
        world.carry = world.carry - STEP_MS
        ran = ran + 1
    end
    if world.carry >= STEP_MS then
        world.dropped_ms = world.dropped_ms + world.carry
        world.carry = 0
    end
end
local function lamp_at(world)
    local t = (world.steps * STEP_MS + world.carry) % 1000
    local acc = 0
    for _, seg in ipairs(game.effect.segments) do
        if t < acc + seg.ms then
            local lt = t - acc
            if seg.level ~= nil then return seg.name, seg.level end
            return seg.name, (seg.from * (seg.ms - lt) + seg.to * lt) // seg.ms
        end
        acc = acc + seg.ms
    end
    return "enter", 0
end
function game.draw(state)
    local world = state.world
    local name, level = lamp_at(world)
    return { "guests:" .. world.seated, "log:" .. #world.log, "lamp:" .. name .. ":" .. level }
end
]],
    wrong = [[
game = { effect = { segments = {
    { name = "enter", ms = 200, from = 0, to = 100 },
    { name = "hold", ms = 600, level = 100 },
    { name = "exit", ms = 200, from = 100, to = 0 },
} } }
]] .. PACK_LAW .. [[
local STEP_MS = 100
local STEP_MAX = 8
local function empty_world()
    return { log = {}, parked = {}, done = {}, names = {}, seated = 0, steps = 0, carry = 0, dropped_ms = 0 }
end
function game.load(state, pack)
    local guests, why = judge_pack(pack)
    if not guests then
        state.load_error = "pack: " .. why
        state.world = empty_world()
        state.seats = {}
        return
    end
    state.load_error = nil
    local world = empty_world()
    world.seated = #guests
    state.seats = {}
    for i, g in ipairs(guests) do
        world.names[i] = g.name
        state.seats[i] = { name = g.name, script = g.script, pc = 1, waited = 0 }
    end
    state.world = world
end
local function run_seat(seat, world)
    while seat.pc <= #seat.script do
        local ins = seat.script[seat.pc]
        if ins.wait ~= nil then
            seat.waited = seat.waited + STEP_MS
            if seat.waited >= ins.wait then
                seat.waited = 0
                seat.pc = seat.pc + 1
            else
                return
            end
        elseif ins.say ~= nil then
            world.log[#world.log + 1] = seat.name .. ": " .. ins.say
            seat.pc = seat.pc + 1
        elseif ins.act ~= nil then
            world.log[#world.log + 1] = seat.name .. " *" .. ins.act .. "*"
            seat.pc = seat.pc + 1
        elseif ins.loop ~= nil then
            seat.pc = 1
        end
    end
    world.done[seat.name] = true
end
function game.update(state, dt_ms)
    assert(type(dt_ms) == "number" and dt_ms >= 0, "dt")
    local world = state.world
    world.carry = world.carry + dt_ms
    local ran = 0
    while world.carry >= STEP_MS and ran < STEP_MAX do
        world.steps = world.steps + 1
        for _, seat in ipairs(state.seats) do
            if not world.done[seat.name] then run_seat(seat, world) end
        end
        world.carry = world.carry - STEP_MS
        ran = ran + 1
    end
    if world.carry >= STEP_MS then
        world.dropped_ms = world.dropped_ms + world.carry
        world.carry = 0
    end
end
local function lamp_at(world)
    local t = (world.steps * STEP_MS + world.carry) % 1000
    local acc = 0
    for _, seg in ipairs(game.effect.segments) do
        if t < acc + seg.ms then
            local lt = t - acc
            if seg.level ~= nil then return seg.name, seg.level end
            return seg.name, (seg.from * (seg.ms - lt) + seg.to * lt) // seg.ms
        end
        acc = acc + seg.ms
    end
    return "enter", 0
end
function game.draw(state)
    local world = state.world
    local name, level = lamp_at(world)
    return { "guests:" .. world.seated, "log:" .. #world.log, "lamp:" .. name .. ":" .. level }
end
]],
    wrong_first_fail = "a1",
}

F.bossg1_act1 = {
    solution = [[
function host(source, name, step_max)
    if type(source) ~= "string" or #source > 65536 then return nil, "source" end
    if type(name) ~= "string" or #name == 0 or #name > 80 then return nil, "name" end
    if type(step_max) ~= "number" or step_max % 1 ~= 0 or step_max < 100 or step_max > 100000 then
        return nil, "steps"
    end
    return pump_bounded(source, name, step_max)
end
]],
    wrong = [[
function host(source, name, step_max)
    pcall(pump_bounded, source, name, step_max)
    return { channel = "dealt" }
end
]],
    wrong_first_fail = "v1",
}

F.bossg1_act2 = {
    solution = [[
Engine = {}
]] .. PACK_LAW .. GUEST_LAW .. [[
local STEP_MAX = 8
local FRAME_MAX = 4096
function Engine.new(pack_text)
    local guests, why = judge_pack(pack_text)
    if not guests then return nil, "pack: " .. why end
    if #guests ~= 3 then return nil, "pack: three guests" end
    local engine = { record = nil }
    function engine:match(frames)
        if type(frames) ~= "table" or #frames > FRAME_MAX then return nil, "frames" end
        for _, dt in ipairs(frames) do
            if type(dt) ~= "number" or dt < 0 or dt ~= dt or dt == math.huge then
                return nil, "frames"
            end
        end
        if self.record then return self.record end
        local events = {}
        local clock = { step = 0 }
        local seats = {}
        local parked, done = {}, {}
        for i, g in ipairs(guests) do
            seats[i] = { name = g.name, co = coroutine.create(function()
                guest_body(g, function(line)
                    events[#events + 1] = clock.step .. " " .. line
                end)
            end) }
        end
        local steps, carry, dropped_ms = 0, 0, 0
        local function fixed_step()
            steps = steps + 1
            clock.step = steps
            for _, seat in ipairs(seats) do
                if not parked[seat.name] and not done[seat.name] then
                    run_guest(seat, nil, nil, nil, function(name)
                        parked[name] = true
                        events[#events + 1] = clock.step .. " " .. name .. " is parked"
                    end, function(name)
                        done[name] = true
                    end)
                end
            end
        end
        for _, dt in ipairs(frames) do
            carry = carry + dt
            local ran = 0
            while carry >= STEP_MS and ran < STEP_MAX do
                fixed_step()
                carry = carry - STEP_MS
                ran = ran + 1
            end
            if carry >= STEP_MS then
                dropped_ms = dropped_ms + carry
                carry = 0
            end
        end
        local names = {}
        for i, g in ipairs(guests) do names[i] = g.name end
        local lines = { "deal " .. table.concat(names, ",") }
        for _, line in ipairs(events) do lines[#lines + 1] = line end
        lines[#lines + 1] = "settle steps=" .. steps .. " dropped_ms=" .. dropped_ms .. " log=" .. #events
        self.record = table.concat(lines, "\n")
        return self.record
    end
    return engine
end
]],
    wrong = [[
Engine = {}
]] .. PACK_LAW .. [[
local FRAME_MAX = 4096
function Engine.new(pack_text)
    local guests, why = judge_pack(pack_text)
    if not guests then return nil, "pack: " .. why end
    if #guests ~= 3 then return nil, "pack: three guests" end
    local engine = { record = nil }
    function engine:match(frames)
        if type(frames) ~= "table" or #frames > FRAME_MAX then return nil, "frames" end
        for _, dt in ipairs(frames) do
            if type(dt) ~= "number" or dt < 0 then return nil, "frames" end
        end
        if self.record then return self.record end
        local events = {}
        local seats = {}
        for i, g in ipairs(guests) do
            seats[i] = { name = g.name, script = g.script, pc = 1, waited_ms = 0, parked = false, done = false }
        end
        local frame_no = 0
        for _, dt in ipairs(frames) do
            frame_no = frame_no + 1
            for _, seat in ipairs(seats) do
                if seat.parked or seat.done then
                    -- seated guests who are finished rest
                else
                    local spent = 0
                    while seat.pc <= #seat.script do
                        local ins = seat.script[seat.pc]
                        if ins.wait ~= nil then
                            seat.waited_ms = seat.waited_ms + dt
                            if seat.waited_ms >= ins.wait then
                                seat.waited_ms = 0
                                seat.pc = seat.pc + 1
                                spent = spent + 1
                            else
                                break
                            end
                        elseif ins.say ~= nil then
                            events[#events + 1] = frame_no .. " " .. seat.name .. ": " .. ins.say
                            seat.pc = seat.pc + 1
                            spent = spent + 1
                        elseif ins.act ~= nil then
                            events[#events + 1] = frame_no .. " " .. seat.name .. " *" .. ins.act .. "*"
                            seat.pc = seat.pc + 1
                            spent = spent + 1
                        elseif ins.loop ~= nil then
                            seat.pc = 1
                            spent = spent + 1
                        end
                        if spent > 16 then
                            seat.parked = true
                            events[#events + 1] = frame_no .. " " .. seat.name .. " is parked"
                            break
                        end
                    end
                    if seat.pc > #seat.script then seat.done = true end
                end
            end
        end
        local names = {}
        for i, g in ipairs(guests) do names[i] = g.name end
        local lines = { "deal " .. table.concat(names, ",") }
        for _, line in ipairs(events) do lines[#lines + 1] = line end
        lines[#lines + 1] = "settle steps=" .. frame_no .. " dropped_ms=0 log=" .. #events
        self.record = table.concat(lines, "\n")
        return self.record
    end
    return engine
end
]],
    wrong_first_fail = "v1",
}

return F
