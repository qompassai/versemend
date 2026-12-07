-- Reference builds and deliberate counterexamples for the Registrar.
local F = {}

local grammar = [==[
local WRITE_MAX = 65536
local DEPTH_MAX = 32
local function write_value(value, out, depth, seen)
    local kind = type(value)
    if kind == "nil" then
        out[#out + 1] = "n"
    elseif kind == "boolean" then
        out[#out + 1] = value and "T" or "F"
    elseif kind == "number" then
        if math.type(value) == "integer" then
            out[#out + 1] = "i" .. tostring(value) .. ";"
        else
            if value ~= value or value == math.huge or value == -math.huge then
                return nil, "unwritable: real"
            end
            out[#out + 1] = "r" .. tostring(value) .. ";"
        end
    elseif kind == "string" then
        out[#out + 1] = "s" .. #value .. ":" .. value
    elseif kind == "table" then
        if depth > DEPTH_MAX then
            return nil, "unwritable: depth"
        end
        if seen[value] then
            return nil, "unwritable: cycle"
        end
        seen[value] = true
        local rows = {}
        for k, v in pairs(value) do
            if type(k) == "table" then
                seen[value] = nil
                return nil, "unwritable: table key"
            end
            local kout, vout = {}, {}
            local ok1, e1 = write_value(k, kout, depth + 1, seen)
            if not ok1 then
                seen[value] = nil
                return nil, e1
            end
            local ok2, e2 = write_value(v, vout, depth + 1, seen)
            if not ok2 then
                seen[value] = nil
                return nil, e2
            end
            rows[#rows + 1] = { key = table.concat(kout), val = table.concat(vout) }
        end
        seen[value] = nil
        table.sort(rows, function(a, b)
            return a.key < b.key
        end)
        out[#out + 1] = "m" .. #rows .. ":"
        for _, row in ipairs(rows) do
            out[#out + 1] = row.key
            out[#out + 1] = row.val
        end
    else
        return nil, "unwritable: " .. kind
    end
    return true
end
local function write_top(value)
    local out = {}
    local ok, err = write_value(value, out, 1, {})
    if not ok then
        return nil, err
    end
    local text = table.concat(out)
    if #text > WRITE_MAX then
        return nil, "unwritable: size"
    end
    return text
end
local parse_value
local function parse_fail(reason)
    return false, "unreadable: " .. reason, nil
end
parse_value = function(text, pos, depth)
    if pos > #text then
        return parse_fail("truncated")
    end
    if depth > DEPTH_MAX then
        return parse_fail("depth")
    end
    local letter = text:sub(pos, pos)
    if letter == "n" then
        return true, nil, pos + 1
    elseif letter == "T" then
        return true, true, pos + 1
    elseif letter == "F" then
        return true, false, pos + 1
    elseif letter == "i" then
        local digits = text:match("^%-?%d+;", pos + 1)
        if not digits then
            return parse_fail("integer")
        end
        local n = tonumber(digits:sub(1, -2))
        if math.type(n) ~= "integer" then
            return parse_fail("integer")
        end
        return true, n, pos + 1 + #digits
    elseif letter == "r" then
        local body = text:match("^[^;]+;", pos + 1)
        if not body then
            return parse_fail("real")
        end
        local n = tonumber(body:sub(1, -2))
        if math.type(n) ~= "float" then
            return parse_fail("real")
        end
        return true, n, pos + 1 + #body
    elseif letter == "s" then
        local head = text:match("^%d+:", pos + 1)
        if not head then
            return parse_fail("string")
        end
        local len = tonumber(head:sub(1, -2))
        local first = pos + 1 + #head
        if first + len - 1 > #text then
            return parse_fail("truncated")
        end
        return true, text:sub(first, first + len - 1), first + len
    elseif letter == "m" then
        local head = text:match("^%d+:", pos + 1)
        if not head then
            return parse_fail("count")
        end
        local count = tonumber(head:sub(1, -2))
        local cur = pos + 1 + #head
        local result = {}
        for _ = 1, count do
            local ok1, key, next1 = parse_value(text, cur, depth + 1)
            if not ok1 then
                return false, key, nil
            end
            if key == nil then
                return parse_fail("key")
            end
            local ok2, val, next2 = parse_value(text, next1, depth + 1)
            if not ok2 then
                return false, val, nil
            end
            result[key] = val
            cur = next2
        end
        return true, result, cur
    end
    return parse_fail("letter " .. letter)
end
local function read_top(text)
    if type(text) ~= "string" then
        return nil, "unreadable: text"
    end
    if #text > WRITE_MAX then
        return nil, "unreadable: size"
    end
    local ok, value, next_pos = parse_value(text, 1, 1)
    if not ok then
        return nil, value
    end
    if next_pos ~= #text + 1 then
        return nil, "unreadable: trailing"
    end
    return value
end
]==]

local book = [==[
local PAGE_MAX = 4096
local function is_int(v, lo, hi)
    return math.type(v) == "integer" and v >= lo and v <= hi
end
local function check_book(doc)
    if type(doc) ~= "table" then
        return nil, "book"
    end
    if math.type(doc.version) ~= "integer" then
        return nil, "version"
    end
    local version = doc.version
    if version < 1 or version > 3 then
        return nil, "version"
    end
    local allowed = { version = true, guest = true }
    if version == 3 then
        allowed.days = true
        allowed.toll = true
        allowed.paid = true
    elseif version == 2 then
        allowed.nights = true
        allowed.toll = true
    else
        allowed.nights = true
    end
    for k in pairs(doc) do
        if not allowed[k] then
            return nil, tostring(k)
        end
    end
    if type(doc.guest) ~= "string" or #doc.guest < 1 or #doc.guest > 40 then
        return nil, "guest"
    end
    if version == 3 then
        if not is_int(doc.days, 0, 365) then
            return nil, "days"
        end
        if type(doc.paid) ~= "boolean" then
            return nil, "paid"
        end
    else
        if not is_int(doc.nights, 0, 365) then
            return nil, "nights"
        end
    end
    if version >= 2 then
        if not is_int(doc.toll, 0, 1000) then
            return nil, "toll"
        end
    end
    return true
end
local function migrate_1_2(doc)
    return { version = 2, guest = doc.guest, nights = doc.nights, toll = 0 }
end
local function migrate_2_3(doc)
    return { version = 3, guest = doc.guest, days = doc.nights, toll = doc.toll, paid = false }
end
local function migrate(doc)
    if doc.version == 1 then
        doc = migrate_1_2(doc)
    end
    if doc.version == 2 then
        doc = migrate_2_3(doc)
    end
    return doc
end
local function check_fs(fs)
    if type(fs) ~= "table" then
        return nil, "fs"
    end
    if type(fs.read) ~= "function" or type(fs.write) ~= "function" or type(fs.rename) ~= "function" then
        return nil, "fs"
    end
    return true
end
local function book_save(write_fn, fs, name, doc)
    local ok_fs, fs_err = check_fs(fs)
    if not ok_fs then
        return nil, fs_err
    end
    if type(name) ~= "string" then
        return nil, "name"
    end
    local ok, err = check_book(doc)
    if not ok then
        return nil, err
    end
    if doc.version ~= 3 then
        return nil, "version"
    end
    local text, werr = write_fn(doc)
    if not text then
        return nil, werr
    end
    local page = "DRYLEDGER\n" .. text
    if #page > PAGE_MAX then
        return nil, "too large"
    end
    local wok, wfail = fs.write(name .. ".stage", page)
    if not wok then
        return nil, wfail
    end
    local rok, rfail = fs.rename(name .. ".stage", name)
    if not rok then
        return nil, rfail
    end
    return true
end
local function book_load(read_fn, fs, name)
    local ok_fs, fs_err = check_fs(fs)
    if not ok_fs then
        return nil, fs_err
    end
    if type(name) ~= "string" then
        return nil, "name"
    end
    local text, rerr = fs.read(name)
    if text == nil then
        return nil, rerr
    end
    if type(text) ~= "string" or text:sub(1, 10) ~= "DRYLEDGER\n" then
        return nil, "unreadable: header"
    end
    local doc, perr = read_fn(text:sub(11))
    if doc == nil then
        return nil, perr
    end
    local ok, err = check_book(doc)
    if not ok then
        return nil, err
    end
    return migrate(doc)
end
]==]

F.d10l1 = {
    solution = grammar .. [[
write = write_top
read = read_top
]],
    wrong = grammar .. [[
local function write_wrong(value)
    if value == false then
        return "n"
    end
    if type(value) == "table" then
        local pruned = {}
        for k, v in pairs(value) do
            if v ~= false then
                pruned[k] = v
            end
        end
        return write_top(pruned)
    end
    return write_top(value)
end
write = write_wrong
read = read_top
]],
    wrong_first_fail = "v3",
}
F.d10l2 = {
    solution = [[
local SCHEMA = {
    name = "string",
    days = "integer",
    toll = "integer",
    note = "string",
}
local RANGES = { days = { 0, 365 }, toll = { 0, 1000 } }
function load_ledger(text)
    if type(text) ~= "string" then
        return nil, "text"
    end
    local ok, doc = load_bounded(text, "ledger", {}, 10000)
    if not ok then
        return nil, doc
    end
    if type(doc) ~= "table" then
        return nil, "book"
    end
    for k in pairs(doc) do
        if SCHEMA[k] == nil then
            return nil, tostring(k)
        end
    end
    for field, kind in pairs(SCHEMA) do
        local v = doc[field]
        if v == nil then
            if field ~= "note" then
                return nil, field
            end
        elseif kind == "integer" then
            if math.type(v) ~= "integer" then
                return nil, field
            end
            local range = RANGES[field]
            if v < range[1] or v > range[2] then
                return nil, field
            end
        else
            if type(v) ~= "string" then
                return nil, field
            end
        end
    end
    if #doc.name < 1 or #doc.name > 40 then
        return nil, "name"
    end
    if doc.note ~= nil and #doc.note > 200 then
        return nil, "note"
    end
    return doc
end
]],
    wrong = [[
function load_ledger(text)
    local ok, doc = load_bounded(text, "ledger", {}, 10000)
    if not ok then return nil, doc end
    return doc
end
]],
    wrong_first_fail = "v3",
}
F.d10l3 = {
    solution = grammar .. book .. [[
function store_save(fs, name, doc)
    return book_save(write_top, fs, name, doc)
end
function store_load(fs, name)
    return book_load(read_top, fs, name)
end
]],
    wrong = grammar .. book .. [[
function store_save(fs, name, doc)
    local ok_fs, fs_err = check_fs(fs)
    if not ok_fs then
        return nil, fs_err
    end
    local ok, err = check_book(doc)
    if not ok then
        return nil, err
    end
    if doc.version ~= 3 then
        return nil, "version"
    end
    local text, werr = write_top(doc)
    if not text then
        return nil, werr
    end
    local page = "DRYLEDGER\n" .. text
    if #page > PAGE_MAX then
        return nil, "too large"
    end
    local wok, wfail = fs.write(name, page)
    if not wok then
        return nil, wfail
    end
    return true
end
function store_load(fs, name)
    return book_load(read_top, fs, name)
end
]],
    wrong_first_fail = "a1",
}
F.boss10_act1 = {
    solution = book .. [[
function restore(text)
    if type(text) ~= "string" then
        return nil, "text"
    end
    local ok, doc = load_bounded(text, "restore", {}, 10000)
    if not ok then
        return nil, doc
    end
    local valid, err = check_book(doc)
    if not valid then
        return nil, err
    end
    return migrate(doc)
end
]],
    wrong = [[
local room = {}
function restore(text)
    local ok, doc = load_bounded(text, "restore", room, 10000)
    if not ok or type(doc) ~= "table" then return nil, "unreadable" end
    return doc
end
]],
    wrong_first_fail = "v2",
}
F.boss10_act2 = {
    solution = grammar .. book .. [[
Ledger = {
    write = write_top,
    read = read_top,
}
function Ledger.save(fs, name, doc)
    return book_save(write_top, fs, name, doc)
end
function Ledger.load(fs, name)
    return book_load(read_top, fs, name)
end
]],
    wrong = grammar .. book .. [[
Ledger = {
    write = write_top,
    read = read_top,
}
function Ledger.save(fs, name, doc)
    return book_save(write_top, fs, name, doc)
end
function Ledger.load(fs, name)
    local ok_fs, fs_err = check_fs(fs)
    if not ok_fs then
        return nil, fs_err
    end
    local text, rerr = fs.read(name)
    if text == nil then
        return nil, rerr
    end
    if type(text) ~= "string" or text:sub(1, 10) ~= "DRYLEDGER\n" then
        return nil, "unreadable: header"
    end
    local doc, perr = read_top(text:sub(11))
    if doc == nil then
        return nil, perr
    end
    local ok, err = check_book(doc)
    if not ok then
        return nil, err
    end
    return doc
end
]],
    wrong_first_fail = "v3",
}
return F
