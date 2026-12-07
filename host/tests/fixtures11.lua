-- Reference builds and deliberate counterexamples for the
-- Gardener. The census that never settles reads weather; the
-- garden that never lets go is a hoard; the kitchen that
-- archives its orders serves the right text and keeps the
-- meal. The boss's counterexamples are the clerk as he was
-- found, and a Measure whose clerk files every stick forever
-- and lodges his departed in stone.
local F = {}

local census_prelude = [[
local census_body = function(phases)
    if type(phases) ~= "table" or #phases < 1 or #phases > 16 then
        return nil, "phases"
    end
    for i = 1, #phases do
        if type(phases[i]) ~= "function" then
            return nil, "phases"
        end
    end
    local function settle()
        collectgarbage("collect")
        collectgarbage("collect")
    end
    settle()
    local base = collectgarbage("count")
    local marks, kept = {}, {}
    for i = 1, #phases do
        local ok, ret = pcall(phases[i])
        if not ok then
            settle()
            return nil, "phase"
        end
        kept[i] = ret
        settle()
        marks[i] = collectgarbage("count")
    end
    return { base = base, marks = marks, kept = marks[#marks] - base }
end
]]

local garden_prelude = [[
local function is_garden(garden)
    return type(garden) == "table"
        and type(garden.registry) == "table"
        and type(garden.grounds) == "table"
        and type(garden.bench) == "table"
end

local function valid_name(name)
    return type(name) == "string" and #name >= 1 and #name <= 40
end

local garden_new_body = function()
    return {
        registry = {},
        grounds = setmetatable({}, { __mode = "v" }),
        bench = setmetatable({}, { __mode = "k" }),
    }
end

local garden_keep_body = function(garden, name, guest)
    if not is_garden(garden) then
        return nil, "garden"
    end
    if not valid_name(name) then
        return nil, "name"
    end
    if type(guest) ~= "table" then
        return nil, "guest"
    end
    garden.registry[name] = guest
    return true
end

local garden_lodge_body = function(garden, name, guest)
    if not is_garden(garden) then
        return nil, "garden"
    end
    if not valid_name(name) then
        return nil, "name"
    end
    if type(guest) ~= "table" then
        return nil, "guest"
    end
    garden.grounds[name] = guest
    return true
end

local garden_bench_body = function(garden, token, guest)
    if not is_garden(garden) then
        return nil, "garden"
    end
    if type(token) ~= "table" then
        return nil, "token"
    end
    if type(guest) ~= "table" then
        return nil, "guest"
    end
    garden.bench[token] = guest
    return true
end

local garden_find_body = function(garden, name)
    if not is_garden(garden) then
        return nil
    end
    return garden.registry[name] or garden.grounds[name]
end

local garden_bench_find_body = function(garden, token)
    if not is_garden(garden) then
        return nil
    end
    return garden.bench[token]
end
]]

local serve_prelude = [[
local serve_body = function(orders)
    if type(orders) ~= "table" then
        return nil, "orders"
    end
    local totals = {}
    for i = 1, #orders do
        local order = orders[i]
        if type(order) ~= "table" then
            return nil, "orders"
        end
        if type(order.name) ~= "string" or #order.name < 1 or #order.name > 40 then
            return nil, "name"
        end
        if math.type(order.items) ~= "integer" or order.items < 0 or order.items > 100000 then
            return nil, "items"
        end
        totals[order.name] = (totals[order.name] or 0) + order.items
    end
    local names = {}
    for name in pairs(totals) do
        names[#names + 1] = name
    end
    table.sort(names)
    local parts = table.create(#names + 1, 0)
    local total = 0
    for i, name in ipairs(names) do
        parts[i] = name .. " " .. totals[name]
        total = total + totals[name]
    end
    parts[#names + 1] = "total " .. total
    return table.concat(parts, "\n")
end
]]

local clerk_prelude = [[
local QUEUE_MAX = 4096

local function settle_panel()
    collectgarbage("collect")
    collectgarbage("collect")
end

local function new_clerk(nets)
    local clerk = {
        admitted = 0,
        turned = 0,
        bound = nil,
        closed = false,
        ledger = {},
        grounds = setmetatable({}, { __mode = "v" }),
        report = nil,
    }
    function clerk:watch(sticks)
        if self.closed then
            return nil, "closed"
        end
        if type(sticks) ~= "table" or #sticks > 8192 then
            return nil, "sticks"
        end
        local admitted, turned = 0, 0
        for i = 1, #sticks do
            local stick = sticks[i]
            if math.type(stick) ~= "integer" or stick < 0 or stick > 255 then
                return nil, "sticks"
            end
            if admitted >= QUEUE_MAX then
                turned = turned + 1
                self.bound = "queue"
            else
                admitted = admitted + 1
                local guest = stick % 64 + 1
                local kind = (stick // 64) % 4
                if kind == 3 then
                    local tally = self.ledger[guest]
                    if tally ~= nil then
                        self.grounds[guest] = { guest = guest, count = tally }
                        self.ledger[guest] = nil
                    end
                else
                    self.ledger[guest] = (self.ledger[guest] or 0) + 1
                end
            end
        end
        self.admitted = self.admitted + admitted
        self.turned = self.turned + turned
        return admitted, turned
    end
    function clerk:tally_total()
        local total = 0
        for guest = 1, 64 do
            local count = self.ledger[guest]
            if count ~= nil then
                total = total + count
            end
        end
        return total
    end
    function clerk:present()
        local n = 0
        for guest = 1, 64 do
            if self.ledger[guest] ~= nil then
                n = n + 1
            end
        end
        return n
    end
    function clerk:close()
        if self.closed then
            return self.report
        end
        self.closed = true
        settle_panel()
        local grounds_kept = 0
        for _ in pairs(self.grounds) do
            grounds_kept = grounds_kept + 1
        end
        local tallies, tally_total, present = {}, 0, 0
        for guest = 1, 64 do
            local count = self.ledger[guest]
            if count ~= nil then
                tallies[#tallies + 1] = { guest = guest, count = count }
                tally_total = tally_total + count
                present = present + 1
            end
        end
        self.report = {
            admitted = self.admitted,
            turned = self.turned,
            bound = self.bound,
            present = present,
            tally_total = tally_total,
            tallies = tallies,
            grounds_kept = grounds_kept,
            closed = true,
            netted = 0,
        }
        return self.report
    end
    return setmetatable(clerk, {
        __gc = function(self)
            if not self.closed then
                nets.n = nets.n + 1
            end
        end,
    })
end
]]

local clerk_wrong_prelude = [[
local QUEUE_MAX = 4096

local function settle_panel()
    collectgarbage("collect")
    collectgarbage("collect")
end

local function new_clerk(nets)
    local clerk = {
        admitted = 0,
        turned = 0,
        bound = nil,
        closed = false,
        ledger = {},
        grounds = {},
        archive = {},
        report = nil,
    }
    function clerk:watch(sticks)
        if self.closed then
            return nil, "closed"
        end
        if type(sticks) ~= "table" or #sticks > 8192 then
            return nil, "sticks"
        end
        local admitted, turned = 0, 0
        for i = 1, #sticks do
            local stick = sticks[i]
            if math.type(stick) ~= "integer" or stick < 0 or stick > 255 then
                return nil, "sticks"
            end
            if admitted >= QUEUE_MAX then
                turned = turned + 1
                self.bound = "queue"
            else
                admitted = admitted + 1
                local guest = stick % 64 + 1
                local kind = (stick // 64) % 4
                self.archive[#self.archive + 1] = { stick = stick, guest = guest, kind = kind }
                if kind == 3 then
                    local tally = self.ledger[guest]
                    if tally ~= nil then
                        self.grounds[guest] = { guest = guest, count = tally }
                        self.ledger[guest] = nil
                    end
                else
                    self.ledger[guest] = (self.ledger[guest] or 0) + 1
                end
            end
        end
        self.admitted = self.admitted + admitted
        self.turned = self.turned + turned
        return admitted, turned
    end
    function clerk:tally_total()
        local total = 0
        for guest = 1, 64 do
            local count = self.ledger[guest]
            if count ~= nil then
                total = total + count
            end
        end
        return total
    end
    function clerk:present()
        local n = 0
        for guest = 1, 64 do
            if self.ledger[guest] ~= nil then
                n = n + 1
            end
        end
        return n
    end
    function clerk:close()
        if self.closed then
            return self.report
        end
        self.closed = true
        settle_panel()
        local grounds_kept = 0
        for _ in pairs(self.grounds) do
            grounds_kept = grounds_kept + 1
        end
        local tallies, tally_total, present = {}, 0, 0
        for guest = 1, 64 do
            local count = self.ledger[guest]
            if count ~= nil then
                tallies[#tallies + 1] = { guest = guest, count = count }
                tally_total = tally_total + count
                present = present + 1
            end
        end
        self.report = {
            admitted = self.admitted,
            turned = self.turned,
            bound = self.bound,
            present = present,
            tally_total = tally_total,
            tallies = tallies,
            grounds_kept = grounds_kept,
            closed = true,
            netted = 0,
        }
        return self.report
    end
    return setmetatable(clerk, {
        __gc = function(self)
            if not self.closed then
                nets.n = nets.n + 1
            end
        end,
    })
end
]]

local measure_tail = [[
local nets = { n = 0 }
local night = nil

Measure = {
    census = census_body,
    garden_new = garden_new_body,
    garden_keep = garden_keep_body,
    garden_lodge = garden_lodge_body,
    garden_bench = garden_bench_body,
    garden_find = garden_find_body,
    garden_bench_find = garden_bench_find_body,
    serve = serve_body,
    clerk = function()
        return new_clerk(nets)
    end,
    night_clerk = function()
        if night == nil or night.closed then
            night = new_clerk(nets)
        end
        return night
    end,
    netted = function()
        return nets.n
    end,
}
]]

F.d11l1 = {
    solution = census_prelude .. [[

census = census_body
]],
    wrong = [[
-- The census of the latest thing: it settles and reads
-- honestly, but it keeps only the most recent phase's
-- return, dropping each phase's leavings as the next
-- phase begins. A hall is not its latest event: what the
-- first phase kept is gone from its count by the second
-- reading, though the hall still holds it.
function census(phases)
    if type(phases) ~= "table" or #phases < 1 or #phases > 16 then
        return nil, "phases"
    end
    for i = 1, #phases do
        if type(phases[i]) ~= "function" then
            return nil, "phases"
        end
    end
    local function settle()
        collectgarbage("collect")
        collectgarbage("collect")
    end
    settle()
    local base = collectgarbage("count")
    local marks = {}
    local kept = {}
    for i = 1, #phases do
        local ok, ret = pcall(phases[i])
        if not ok then
            settle()
            return nil, "phase"
        end
        kept = { ret }
        settle()
        marks[i] = collectgarbage("count")
    end
    return { base = base, marks = marks, kept = marks[#marks] - base }
end
]],
    wrong_first_fail = "v3",
}

F.d11l2 = {
    solution = garden_prelude .. [[

garden_new = garden_new_body
garden_keep = garden_keep_body
garden_lodge = garden_lodge_body
garden_bench = garden_bench_body
garden_find = garden_find_body
garden_bench_find = garden_bench_find_body
]],
    wrong = [[
-- The garden whose grounds are stone: the registry and
-- the bench keep the law, but a lodged guest is held as
-- strongly as a kept one, and never departs.
function garden_new()
    return {
        registry = {},
        grounds = {},
        bench = setmetatable({}, { __mode = "k" }),
    }
end

local function is_garden(garden)
    return type(garden) == "table"
        and type(garden.registry) == "table"
        and type(garden.grounds) == "table"
        and type(garden.bench) == "table"
end

local function valid_name(name)
    return type(name) == "string" and #name >= 1 and #name <= 40
end

function garden_keep(garden, name, guest)
    if not is_garden(garden) then
        return nil, "garden"
    end
    if not valid_name(name) then
        return nil, "name"
    end
    if type(guest) ~= "table" then
        return nil, "guest"
    end
    garden.registry[name] = guest
    return true
end

function garden_lodge(garden, name, guest)
    if not is_garden(garden) then
        return nil, "garden"
    end
    if not valid_name(name) then
        return nil, "name"
    end
    if type(guest) ~= "table" then
        return nil, "guest"
    end
    garden.grounds[name] = guest
    return true
end

function garden_bench(garden, token, guest)
    if not is_garden(garden) then
        return nil, "garden"
    end
    if type(token) ~= "table" then
        return nil, "token"
    end
    if type(guest) ~= "table" then
        return nil, "guest"
    end
    garden.bench[token] = guest
    return true
end

function garden_find(garden, name)
    if not is_garden(garden) then
        return nil
    end
    return garden.registry[name] or garden.grounds[name]
end

function garden_bench_find(garden, token)
    if not is_garden(garden) then
        return nil
    end
    return garden.bench[token]
end
]],
    wrong_first_fail = "v3",
}

F.d11l3 = {
    solution = serve_prelude .. [[

serve = serve_body
]],
    wrong = [[
-- The kitchen that archives: the tally is lean and the
-- text is right, but every order it has ever served is
-- filed away with its line, and the archive is never
-- cleared. What it built, it kept.
local archive = {}

function serve(orders)
    if type(orders) ~= "table" then
        return nil, "orders"
    end
    local totals = {}
    for i = 1, #orders do
        local order = orders[i]
        if type(order) ~= "table" then
            return nil, "orders"
        end
        if type(order.name) ~= "string" or #order.name < 1 or #order.name > 40 then
            return nil, "name"
        end
        if math.type(order.items) ~= "integer" or order.items < 0 or order.items > 100000 then
            return nil, "items"
        end
        archive[#archive + 1] = order
        archive[#archive + 1] = order.name .. ":" .. order.items
        totals[order.name] = (totals[order.name] or 0) + order.items
    end
    local names = {}
    for name in pairs(totals) do
        names[#names + 1] = name
    end
    table.sort(names)
    local parts = table.create(#names + 1, 0)
    local total = 0
    for i, name in ipairs(names) do
        parts[i] = name .. " " .. totals[name]
        total = total + totals[name]
    end
    parts[#names + 1] = "total " .. total
    return table.concat(parts, "\n")
end
]],
    wrong_first_fail = "a3",
}

F.boss11_act1 = {
    solution = clerk_prelude .. [[

local nets = { n = 0 }

function run_watch(sticks)
    local clerk = new_clerk(nets)
    local admitted, err = clerk:watch(sticks)
    if admitted == nil then
        return nil, err
    end
    return clerk:close()
end
]],
    wrong = [[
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
    wrong_first_fail = "v2",
}

F.boss11_act2 = {
    solution = census_prelude .. garden_prelude .. serve_prelude .. clerk_prelude .. measure_tail,
    wrong = census_prelude .. garden_prelude .. serve_prelude .. clerk_wrong_prelude .. measure_tail,
    wrong_first_fail = "v4",
}

return F
