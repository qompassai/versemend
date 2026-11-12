-- Reference builds and deliberate counterexamples for the Clockmaker.
local F = {}
F.d9l1 = {
    solution = [[
local EXPECTED = {
    absent_guest=true, bad_name=true, duplicate_guest=true, full_inn=true,
    missing_room=true, unknown_action=true, bad_pattern=true, bad_config=true,
    unknown_module=true, missing_file=true,
}
local INVARIANTS = {
    count_drift=true, shared_owner=true, lost_return=true, leaked_global=true,
    queue_cycle=true, stale_task=true, unordered_report=true, implicit_room=true,
    negative_steps=true, double_commit=true,
}
function classify(site)
    if type(site) ~= "string" then return nil, "site" end
    if EXPECTED[site] then return "expected" end
    if INVARIANTS[site] then return "invariant" end
    return nil, "unknown site"
end
function mail(site, holds)
    local kind, err = classify(site)
    if not kind then return nil, err end
    if type(holds) ~= "boolean" then return nil, "condition" end
    if kind == "invariant" then assert(holds, site) end
    if not holds then return nil, site end
    return true
end
]],
    wrong = [[
function classify(site) return "expected" end
function mail(site, holds) return true end
]],
    wrong_first_fail = "v2",
}
F.d9l2 = {
    solution = [[
local STEP_MAX = 3
local TOTAL_MAX = 1000
local function valid_total(n)
    return type(n)=="number" and n%1==0 and n>=0 and n<=TOTAL_MAX
end
function repair(book, steps)
    if type(book)~="table" or not valid_total(book.total) then return nil,"book" end
    if type(steps)~="table" or #steps~=STEP_MAX then return nil,"steps" end
    for i=1,STEP_MAX do if type(steps[i])~="function" then return nil,"step "..i end end
    local candidate = book.total
    for i=1,STEP_MAX do
        local ok,value,err = pcall(steps[i],candidate)
        if not ok then return nil,"step "..i..": "..tostring(value) end
        if value==nil then return nil,"step "..i..": "..tostring(err) end
        if not valid_total(value) then return nil,"step "..i..": total" end
        candidate=value
    end
    book.total=candidate
    return true
end
]],
    wrong = [[
function repair(book, steps)
    for i=1,3 do
        local ok, value = pcall(steps[i], book.total)
        if not ok then return nil, "step "..i..": "..tostring(value) end
        book.total=value
    end
    return true
end
]],
    wrong_first_fail = "v3",
}
local format_source = [[
local CAUSE_MAX = 8
local function render(value, depth, seen)
    depth,seen=depth or 0,seen or {}
    local kind=type(value)
    if kind=="nil" then return "-" end
    if kind=="string" then return value end
    if kind=="boolean" or kind=="number" then return tostring(value) end
    if kind~="table" then return "<"..kind..">" end
    if depth>=CAUSE_MAX or seen[value] then return "<limit>" end
    local k,site=rawget(value,"kind"),rawget(value,"site")
    if type(k)~="string" or type(site)~="string" then return "<table>" end
    seen[value]=true
    return k.."@"..site..": "..render(rawget(value,"cause"),depth+1,seen)
end
]]
F.d9l3 = {
    solution = format_source
        .. [=[
Errors = {}
local LEDGER_MAX=32
function Errors.new(kind,site,cause)
    if kind~="expected" and kind~="invariant" then return nil,"kind" end
    if type(site)~="string" or site=="" then return nil,"site" end
    if cause==nil then return nil,"cause" end
    return {kind=kind,site=site,cause=cause}
end
function Errors.raise(object) error(object,2) end
function Errors.record(ledger,object)
    if type(ledger)~="table" or #ledger>=LEDGER_MAX then return nil,"ledger" end
    if type(object)~="table" then return nil,"object" end
    ledger[#ledger+1]=object
    return true
end
function Errors.capture(scheduler,name,ledger)
    if type(scheduler)~="table" or type(scheduler.error_of)~="function" then return nil,"scheduler" end
    if type(name)~="string" or name=="" then return nil,"name" end
    local cause=scheduler:error_of(name)
    if cause==nil then return nil,"no failure" end
    local object=Errors.new("invariant",name,cause)
    local ok,err=Errors.record(ledger,object)
    if not ok then return nil,err end
    return object
end
Errors.format=render
local diagnoses={
    guest={"nil-index","guest:2",'local guests={} local g=guests.missing if g==nil then return "absent" end return g.name'},
    task={"lost-return","task:3",'local function f(...) return ... end local function forward(...) return f(...) end return table.pack(forward(1,nil,3)).n'},
    bell={"swallowed-pcall","bell:1",'local ok,err=pcall(function() error("broken",0) end) if not ok then return err end return "clean"'},
}
function Errors.diagnose(name)
    local d=diagnoses[name]
    if not d then return nil,"unknown corpse" end
    return d[1],d[2],d[3]
end
]=],
    wrong = [[
Errors = {}
function Errors.new(kind,site,cause) return {kind=kind,site=site,cause=tostring(cause)} end
function Errors.raise(e) error(e,1) end
function Errors.record(ledger,e) ledger[#ledger+1]=tostring(e) return true end
function Errors.format(e) return tostring(e) end
function Errors.diagnose(name) return nil,"unknown" end
]],
    wrong_first_fail = "v1",
}
F.boss9_act1 = {
    solution = [[
function watch(source,name,step_max)
    return watch_bounded(source,name,step_max)
end
]],
    wrong = [[
function watch(source,name,step_max)
    pcall(watch_bounded,source,name,step_max)
    return {channel="clean"}
end
]],
    wrong_first_fail = "v2",
}
F.boss9_act2 = {
    solution = format_source
        .. [[
Bell = {}
local CASE_MAX=16
local NAME_MAX=40
local SOURCE_MAX=65536
local STEP_MAX=10000
local function validate(cases)
    if type(cases)~="table" then return nil,"cases" end
    local count=0
    for k in pairs(cases) do
        count=count+1
        if count>CASE_MAX then return nil,"case count" end
        if type(k)~="number" or k%1~=0 or k<1 or k>CASE_MAX then return nil,"case key" end
    end
    if count>CASE_MAX then return nil,"case count" end
    local copy,names={},{}
    for i=1,count do
        local c=cases[i]
        if type(c)~="table" then return nil,"case" end
        if type(c.name)~="string" or #c.name>NAME_MAX or not c.name:match("^[a-z][a-z0-9_-]*$") then return nil,"name" end
        if names[c.name] then return nil,"duplicate name" end
        if type(c.source)~="string" or #c.source>SOURCE_MAX then return nil,"source" end
        names[c.name]=true
        copy[i]={name=c.name,source=c.source}
    end
    table.sort(copy,function(a,b) return a.name<b.name end)
    return copy
end
local function audit(source)
    local lines,line={},1
    for text in (source.."\n"):gmatch("([^\n]*)\n") do
        if text:find("pcall",1,true) then lines[#lines+1]=line end
        line=line+1
    end
    return lines
end
function Bell.run(cases)
    local copy,err=validate(cases)
    if not copy then return nil,err end
    local entries,lines={},{}
    for _,c in ipairs(copy) do
        local result,why=watch_bounded(c.source,c.name,STEP_MAX)
        if not result then return nil,why end
        result.name=c.name
        result.unproven=audit(c.source)
        entries[#entries+1]=result
        local proof="proven"
        if #result.unproven>0 then proof="unproven:"..table.concat(result.unproven,",") end
        local cause=render(result.cause):gsub("[\r\n|]"," "):gsub("0x%x+","0xADDR")
        lines[#lines+1]=c.name.."|"..result.channel.."|"..cause.."|"..proof
    end
    return {entries=entries,text=table.concat(lines,"\n")}
end
]],
    wrong = [[
Bell={}
function Bell.run(cases) return {entries={},text=""} end
]],
    wrong_first_fail = "v2",
}
return F
