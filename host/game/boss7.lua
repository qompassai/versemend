-- Versemend — Domain 7 boss: The Weaver's Snare.
-- Act 1 is a repair: the draft office's waybill tools look
-- finished and have "always worked" — and carry the
-- domain's woven failure classes: a pattern that matched
-- too much (the greedy capture that swallows its own
-- delimiters) and the float-format mirage (a fixed-decimal
-- verb inventing digits the waybill never carried), with
-- three quieter seams woven beside them.
-- Act 2 is the build: the Weaver's Loom, the field
-- library the whole road borrows — parse and emit by one
-- law, the Redaction Office's stamp, whole-manifest
-- processing, and the printed ledger — kept afterwards
-- by the Customs House, the seventh station.
local Boss = {
    id = "d7boss",
    domain = 7,
    title = "The Weaver's Snare",
    master = "The Weaver",
    brief = {
        "The Weaver keeps the gorge's customs house, and",
        "the house keeps the road's waybills — every cart,",
        "every load, every sealed note, in one format. The",
        "format has never been written down. It lives in a",
        "draft office build that 'has always worked' and",
        "in the clerks' habits, and the two no longer",
        "agree.",
        "",
        "Take the Snare in two acts: repair the draft",
        "office's tools into the law — then weave the Loom",
        "itself, the library the whole road will borrow.",
    },
    demo = {
        {
            title = "The pattern that matched too much",
            lines = {
                "A greedy capture does not stop at its own",
                "delimiter: it swallows the separators and",
                "half the line, and calls the swallow a",
                "field. The right loom takes each field in",
                "its turn and refuses the rest.",
            },
            boxes = {
                { text = "greedy", sub = "takes the line" },
                { text = "walk", sub = "field by field" },
                { text = "refuse", sub = "names the field" },
            },
        },
        {
            title = "The float-format mirage",
            lines = {
                "A fixed-decimal verb writes 12.5 as 12.50",
                "and calls it tidier. The road reads it back",
                "as a different waybill. The canonical verb",
                "writes a weight as the tongue prints the",
                "number itself — read-back identical.",
            },
            boxes = {
                { text = "%.2f", sub = "the mirage" },
                { text = "print", sub = "the number itself" },
                { text = "identical", sub = "read back" },
            },
        },
    },
    loot = "The Weaver's Loom",
    codex = {
        title = "Anchor it, or call it a rumour.",
        lines = {
            "A pattern without anchors is a rumour about a",
            "string: it matches somewhere, in something, and",
            "swears to the whole. State the format's law,",
            "anchor at both ends, and let every refusal name",
            "the field that failed.",
        },
    },
    acts = {
        {
            id = "d7boss-act1",
            title = "The Draft Office",
            contract = [[
The Snare, Act 1 — The Draft Office

Repair TWO functions:

  wb_parse(line) -> fields | nil, err
  wb_emit(fields) -> line | nil, err

THE WAYBILL. One line, six fields joined by " | " (a space,
a bar, a space), in this order, and no other order:

  WB/<version>/<seal> | <number> | <from> | <to> |
  <count> @ <weight> | "<note>"

  header  "WB/1/S" or "WB/1/O" — the version is 1, the seal
          letter is S (sealed) or O (open). Any other
          version or letter is refused, naming "header".
  number  exactly four digits — an identifier, not a
          quantity: "0042" is itself, never 42.
  place   (from, then to) one of two shapes: a bare token —
          a letter, then letters and hyphens, hyphens
          internal, 1..16 characters; or a quoted name in
          double quotes — letters (the tongue's own, UTF-8
          welcome), spaces, and hyphens, 1..40 characters.
          Canonical emit quotes a place exactly when it
          contains a space.
  load    count: an integer 1..999, written with no leading
          zeros. weight: a decimal from 0.0001 up to under
          10000, written canonically — integers without a
          point, fractions as the number's own print writes
          them (the tongue prints a float so it reads back
          identically; a fixed-decimal verb is a mirage).
  note    always double-quoted, 0..200 characters, and may
          contain anything except a double quote, a bar, a
          NUL, or a newline. Nested quotes are forbidden:
          a quote inside a quoted span ends it, and what
          follows is refused, naming the field.

The line itself: no leading or trailing whitespace, no
NUL, at most 4096 bytes.

parse returns the fields table:
  { sealed = <boolean>, number = <the four digits, a
    string>, from = <place, unquoted>, to = <place,
    unquoted>, count = <integer>, weight = <number>,
    note = <the note's text, unquoted> }
or nil and an error NAMING the first field that failed:
"header" | "number" | "from" | "to" | "count" | "weight" |
"note" — or "too long" / "nul" for the line's own faults,
checked before any field is read.

emit validates its table by the SAME law (same names) and
writes the canonical line: fields in format order, places
quoted exactly when they contain a space, the weight by
the canonical verb. Emit refuses a weight its own print
cannot write as a plain decimal.

THE LAW OF THE PAIR: for every canonical line,
emit(parse(line)) is that line, byte for byte; for every
valid fields table, parse(emit(fields)) holds the same
fields. A valid non-canonical line (a weight written
12.50) parses, and emit canonicalizes it.

The office's draft is on the loom. Its pattern is not
anchored, its captures are greedy, its emitter formats
the weight with a fixed-decimal verb, its place check
accepts the empty name, and its header is captured and
never compared. Repair all of it.
]],
            starter = [=[
-- The Draft Office's copy: wb_parse / wb_emit.
-- It has always worked. It has never been checked.

local function unquote(s)
    if s:sub(1, 1) == "\"" and s:sub(-1) == "\"" then
        return s:sub(2, -2)
    end
    return s
end

local function place_ok(s)
    return s:match("^\"?[%a%s%-]*\"?$") ~= nil
end

function wb_parse(line)
    if type(line) ~= "string" then
        return nil, "header"
    end
    local _version, seal, number, from, to, count_text, weight_text, note =
        line:match("WB/(%d)/([OS]) | (%d%d%d%d) | (.+) | (.+) | (%d+) @ ([0-9.]+) | \"(.*)\"")
    if not seal then
        return nil, "header"
    end
    from = unquote(from)
    to = unquote(to)
    if not place_ok(from) then
        return nil, "from"
    end
    if not place_ok(to) then
        return nil, "to"
    end
    local count = tonumber(count_text)
    if not count or count < 1 or count > 999 then
        return nil, "count"
    end
    local weight = tonumber(weight_text)
    if not weight or weight <= 0 or weight >= 10000 then
        return nil, "weight"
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

function wb_emit(f)
    local function place_text(p)
        if p:find(" ", 1, true) then
            return "\"" .. p .. "\""
        end
        return p
    end
    return "WB/1/"
        .. (f.sealed and "S" or "O")
        .. " | "
        .. f.number
        .. " | "
        .. place_text(f.from)
        .. " | "
        .. place_text(f.to)
        .. " | "
        .. string.format("%d", f.count)
        .. " @ "
        .. string.format("%.2f", f.weight)
        .. " | \""
        .. f.note
        .. "\""
end
]=],
            provides = { "wb_parse", "wb_emit" },
            tests = {
                {
                    id = "v1",
                    run = function(s)
                        local line =
                            'WB/1/S | 0042 | "Mill Town" | "Far Ford" | 3 @ 12.5 | "glass lamps, packed in straw"'
                        local f = s.wb_parse(line)
                        return f
                            and f.sealed == true
                            and f.number == "0042"
                            and f.from == "Mill Town"
                            and f.to == "Far Ford"
                            and f.count == 3
                            and f.weight == 12.5
                            and f.note == "glass lamps, packed in straw"
                            and s.wb_emit(f) == line
                    end,
                },
                {
                    id = "v2",
                    run = function(s)
                        local line = 'WB/1/O | 0007 | Ashford | Mill | 12 @ 100 | ""'
                        local f = s.wb_parse(line)
                        return f
                            and f.sealed == false
                            and f.number == "0007"
                            and f.from == "Ashford"
                            and f.to == "Mill"
                            and f.count == 12
                            and f.weight == 100
                            and f.note == ""
                            and s.wb_emit(f) == line
                    end,
                },
                {
                    id = "v3",
                    run = function(s)
                        local f, e1 = s.wb_parse('WB/9/S | 0042 | Ashford | Mill | 3 @ 12.5 | "x"')
                        local g, e2 = s.wb_parse('0042 | Ashford | Mill | 3 @ 12.5 | "x"')
                        return f == nil and e1 == "header" and g == nil and e2 == "header"
                    end,
                },
                {
                    id = "v4",
                    run = function(s)
                        local line = 'WB/1/S | 0042 | Ashford | Mill | 3 @ 12.5 | "x"'
                        local f, e1 = s.wb_parse("Manifest: " .. line)
                        local g, e2 = s.wb_parse(line .. " (copy)")
                        return f == nil and e1 == "header" and g == nil and e2 == "note"
                    end,
                },
                {
                    id = "v5",
                    run = function(s)
                        local line, e0 = s.wb_emit({
                            sealed = false,
                            number = "0017",
                            from = "Far Ford",
                            to = "Ashford",
                            count = 1,
                            weight = 0.75,
                            note = "sealed goods",
                        })
                        local bad1, e1 = s.wb_emit({
                            sealed = true,
                            number = "0017",
                            from = "Ashford",
                            to = "Mill",
                            count = 0,
                            weight = 1,
                            note = "",
                        })
                        local bad2, e2 = s.wb_emit({
                            sealed = true,
                            number = "42",
                            from = "Ashford",
                            to = "Mill",
                            count = 1,
                            weight = 1,
                            note = "",
                        })
                        return line == 'WB/1/O | 0017 | "Far Ford" | Ashford | 1 @ 0.75 | "sealed goods"'
                            and e0 == nil
                            and bad1 == nil
                            and e1 == "count"
                            and bad2 == nil
                            and e2 == "number"
                    end,
                },
                {
                    id = "v6",
                    run = function(s)
                        local f = s.wb_parse('WB/1/S | 0023 | Ashford | Mill | 3 @ 12.50 | "x"')
                        return f
                            and f.weight == 12.5
                            and s.wb_emit(f) == 'WB/1/S | 0023 | Ashford | Mill | 3 @ 12.5 | "x"'
                    end,
                },
                {
                    id = "a1",
                    run = function(s)
                        local f, e1 = s.wb_parse('WB/1/S | 0023 | Ashford | Mill | 3 @ 12.7.5 | "x"')
                        local g, e2 = s.wb_parse('WB/1/S | 0023 | Ashford | Mill | 007 @ 12.5 | "x"')
                        local h, e3 = s.wb_parse('WB/1/S | 0023 | Ashford | Mill | 1000 @ 12.5 | "x"')
                        return f == nil and e1 == "weight" and g == nil and e2 == "count" and h == nil and e3 == "count"
                    end,
                },
                {
                    id = "a2",
                    run = function(s)
                        local f, e1 = s.wb_parse('WB/1/S | 0023 | Ashford | Mill | 3 @ 12.5 | "a "quoted" note"')
                        local g, e2 = s.wb_parse('WB/1/S | 0023 | "Mill "Town"" | Mill | 3 @ 12.5 | "x"')
                        return f == nil and e1 == "note" and g == nil and e2 == "from"
                    end,
                },
                {
                    id = "a3",
                    run = function(s)
                        local long = 'WB/1/S | 0023 | Ashford | Mill | 3 @ 12.5 | "' .. string.rep("x", 4200) .. '"'
                        local f, e1 = s.wb_parse(long)
                        local g, e2 = s.wb_parse('WB/1/S | 0023 | Ash\0ford | Mill | 3 @ 12.5 | "x"')
                        return f == nil and e1 == "too long" and g == nil and e2 == "nul"
                    end,
                },
                {
                    id = "a4",
                    run = function(s)
                        local bad1, e1 = s.wb_emit({
                            sealed = true,
                            number = "0023",
                            from = "Ashford",
                            to = "Mill",
                            count = 3,
                            weight = 0.00001,
                            note = "",
                        })
                        local bad2, e2 = s.wb_emit({
                            sealed = true,
                            number = "0023",
                            from = "Ash|ford",
                            to = "Mill",
                            count = 3,
                            weight = 1,
                            note = "",
                        })
                        return bad1 == nil and e1 == "weight" and bad2 == nil and e2 == "from"
                    end,
                },
                {
                    id = "a5",
                    run = function(s)
                        local f, e1 = s.wb_parse('WB/1/S | 0023 | "" | Mill | 3 @ 12.5 | "x"')
                        local g, e2 = s.wb_parse('WB/1/S | 0023 | Mill Town | Mill | 3 @ 12.5 | "x"')
                        local h, e3 = s.wb_parse('WB/1/S | 0042 | Ashford | Mill | Extra | 3 @ 12.5 | "x"')
                        return f == nil and e1 == "from" and g == nil and e2 == "from" and h == nil and e3 == "count"
                    end,
                },
                {
                    id = "a6",
                    run = function(s)
                        local lines = {
                            'WB/1/S | 0042 | "Mill Town" | "Far Ford" | 3 @ 12.5 | "glass lamps, packed in straw"',
                            'WB/1/O | 0007 | Ashford | Mill | 12 @ 100 | ""',
                            'WB/1/S | 0017 | "São Miguel" | Ashford | 12 @ 0.75 | "salt, dried"',
                            'WB/1/O | 0512 | Far-Ford | Mill | 999 @ 9999.5 | "a"',
                            'WB/1/S | 1000 | A | B | 1 @ 0.0001 | "edge"',
                        }
                        for _, line in ipairs(lines) do
                            local f = s.wb_parse(line)
                            if not f or s.wb_emit(f) ~= line then
                                return false
                            end
                        end
                        return true
                    end,
                },
            },
            hints = {
                "Walk the line, don't swallow it: read the header, the delimiter, and each field off the front of what remains, and let the note's closing quote be the line's last byte.",
                "The weight is the number's own print: tostring writes an integer plainly and a float so it reads back identically — a fixed-decimal verb invents digits the waybill never carried.",
                "Refusals name the first field that failed: check the line's own faults (length, NUL) before any field, and charge a missing delimiter to the field it should have followed.",
            },
        },
    },
}

Boss.acts[2] = {
    id = "d7boss-act2",
    title = "The Loom",
    contract = [[
The Snare, Act 2 — The Loom

Build ONE module table, Loom, carrying the whole law:

  Loom.parse(line)            -> fields | nil, err
  Loom.emit(fields)           -> line | nil, err
  Loom.redact(note)           -> struck note, strike count
  Loom.process(text)          -> canonical text, strikes
                                 | nil, err
  Loom.print_ledger(rows)     -> string
  Loom.INPUT_SIZE_MAX         = 4096

parse and emit obey Act 1's law, letter for letter — the
same grammar, the same error names, the same canonical
emit. The Custom House samples, the gate, and the road
all judge by that one statement of it.

redact strikes the note's sealed words (the Redaction
Office's law): a word is a maximal run of letters; a word
is struck when its lower-case form stands on the sealed
list — bribe, contraband, forged, midnight, smuggler,
stowaway, untaxed, unlisted, unsealed, unweighed. The
whole word is replaced by the marker "[sealed]", exactly,
in ONE pass over the note: the marker is never re-scanned
and no struck word is ever counted twice. Redaction
touches the note, and nothing else — a town named
Midnight keeps its name.

process takes a manifest: waybill lines joined by "\n",
with no trailing newline (a blank line is a refused line,
naming its line and "header"). It parses every line,
strikes each note's sealed words, and re-emits every line
canonically. On success it returns the canonical text and
the total strikes across all lines. On the FIRST bad
line it returns nil and "line <n>: <field>", with the
field name Act 1's law gives that line.

print_ledger takes rows of field tables (as parse
returns) and prints one line per row:
  <number>  <from>  <to>  <count>  <weight>
columns separated by exactly two spaces; from and to
padded on the right to the widest entry in their column,
width counted in CHARACTERS — a multi-byte letter is one
character, and a name's width states both ends of each
character (utf8.offset), never its byte count; count
right-aligned as an integer; weight right-aligned,
written by Act 1's canonical verb. Lines are joined by
"\n", with no trailing newline and no trailing spaces;
no rows prints the empty string.

The starter on the loom runs — mostly. Its emitter
quotes every place, quoted or not, and its process
strikes the sealed words across the whole line before
parsing, places and all. Repair both.
]],
    starter = [=[
-- The Loom, first weaving. It runs — mostly.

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
    local chars = utf8.len(place)
    if not chars or chars < 1 or chars > 40 then
        return nil, field
    end
    if place:find("[\"|\n]") or place:find("[%c]") then
        return nil, field
    end
    return "\"" .. place .. "\""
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

local function strike(text)
    local count = 0
    local out = text:gsub("%a+", function(word)
        if SEALED_SET[word:lower()] then
            count = count + 1
            return "[sealed]"
        end
        return word
    end)
    return out, count
end

function Loom.redact(note)
    return strike(note)
end

function Loom.process(text)
    local out = {}
    local total = 0
    local n = 0
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        n = n + 1
        local struck, strikes = strike(line)
        total = total + strikes
        local f, err = Loom.parse(struck)
        if not f then
            return nil, "line " .. n .. ": " .. err
        end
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
]=],
    provides = { "Loom" },
    tests = {
        {
            id = "v1",
            run = function(s)
                local text = 'WB/1/S | 0042 | "Mill Town" | "Far Ford" | 3 @ 12.5 | "glass lamps, packed in straw"'
                    .. "\n"
                    .. 'WB/1/O | 0007 | Ashford | Mill | 12 @ 100 | ""'
                local out, strikes = s.Loom.process(text)
                return out == text and strikes == 0
            end,
        },
        {
            id = "v2",
            run = function(s)
                local text = 'WB/1/S | 0017 | Ashford | Mill | 2 @ 3.25 | "unlisted silk and contraband"'
                local out, strikes = s.Loom.process(text)
                return out == 'WB/1/S | 0017 | Ashford | Mill | 2 @ 3.25 | "[sealed] silk and [sealed]"'
                    and strikes == 2
            end,
        },
        {
            id = "v3",
            run = function(s)
                local lines = {
                    'WB/1/S | 0017 | "São Miguel" | Ashford | 12 @ 0.75 | "salt, dried"',
                    'WB/1/O | 0512 | Far-Ford | Mill | 999 @ 9999.5 | "a"',
                }
                for _, line in ipairs(lines) do
                    local f = s.Loom.parse(line)
                    if not f or s.Loom.emit(f) ~= line then
                        return false
                    end
                end
                return true
            end,
        },
        {
            id = "v4",
            run = function(s)
                local text = 'WB/1/O | 0031 | Midnight | Ashford | 1 @ 2.5 | "the midnight road"'
                local out, strikes = s.Loom.process(text)
                return out == 'WB/1/O | 0031 | Midnight | Ashford | 1 @ 2.5 | "the [sealed] road"' and strikes == 1
            end,
        },
        {
            id = "v5",
            run = function(s)
                local rows = {}
                local lines = {
                    'WB/1/S | 0042 | "Mill Town" | "Far Ford" | 3 @ 12.5 | "glass lamps"',
                    'WB/1/S | 0017 | "São Miguel" | Ashford | 12 @ 0.75 | "salt, dried"',
                }
                for i, line in ipairs(lines) do
                    rows[i] = s.Loom.parse(line)
                end
                return s.Loom.print_ledger(rows)
                    == "0042  Mill Town   Far Ford   3  12.5\n0017  São Miguel  Ashford   12  0.75"
            end,
        },
        {
            id = "v6",
            run = function(s)
                if s.Loom.INPUT_SIZE_MAX ~= 4096 then
                    return false
                end
                local good = 'WB/1/O | 0007 | Ashford | Mill | 12 @ 100 | ""'
                local long = 'WB/1/S | 0023 | Ashford | Mill | 3 @ 12.5 | "' .. string.rep("x", 4200) .. '"'
                local out, err = s.Loom.process(good .. "\n" .. long)
                return out == nil and err == "line 2: too long"
            end,
        },
        {
            id = "a1",
            run = function(s)
                local good = 'WB/1/O | 0007 | Ashford | Mill | 12 @ 100 | ""'
                local bad = 'WB/1/S | 0023 | Ashford | Mill | 3 @ 12.7.5 | "x"'
                local out, err = s.Loom.process(good .. "\n" .. bad .. "\n" .. good)
                return out == nil and err == "line 2: weight"
            end,
        },
        {
            id = "a2",
            run = function(s)
                local bad = 'WB/1/S | 0023 | Ashford | Mill | 3 @ 12.5 | "a "quoted" note"'
                local out, err = s.Loom.process(bad)
                return out == nil and err == "line 1: note"
            end,
        },
        {
            id = "a3",
            run = function(s)
                local text = 'WB/1/O | 0007 | Ashford | Mill | 12 @ 100 | ""'
                local out, strikes = s.Loom.process(text)
                local f = s.Loom.parse(text)
                local bad, berr = s.Loom.parse('WB/1/S | 0042 | Ashford | Mill | Extra | 3 @ 12.5 | "x"')
                return out == text and strikes == 0 and s.Loom.emit(f) == text and bad == nil and berr == "count"
            end,
        },
        {
            id = "a4",
            run = function(s)
                local good = 'WB/1/O | 0007 | Ashford | Mill | 12 @ 100 | ""'
                local out, err = s.Loom.process(good .. "\n" .. good .. "\n")
                return out == nil and err == "line 3: header"
            end,
        },
        {
            id = "a5",
            run = function(s)
                local text = 'WB/1/S | 0017 | Ashford | Mill | 2 @ 3.25 | "unlisted silk"'
                    .. "\n"
                    .. 'WB/1/S | 0018 | Ashford | Mill | 1 @ 1 | "contraband and forged papers"'
                local out, strikes = s.Loom.process(text)
                return out
                        == 'WB/1/S | 0017 | Ashford | Mill | 2 @ 3.25 | "[sealed] silk"' .. "\n" .. 'WB/1/S | 0018 | Ashford | Mill | 1 @ 1 | "[sealed] and [sealed] papers"'
                    and strikes == 3
            end,
        },
        {
            id = "a6",
            run = function(s)
                local text = 'WB/1/S | 0017 | Ashford | Mill | 2 @ 3.25 | "unlisted silk"'
                local out1, n1 = s.Loom.process(text)
                local out2, n2 = s.Loom.process(text)
                local reordered = s.Loom.emit({
                    note = "salt",
                    weight = 0.75,
                    count = 12,
                    to = "Ashford",
                    from = "São Miguel",
                    number = "0017",
                    sealed = true,
                })
                return out1 == out2
                    and n1 == n2
                    and reordered == 'WB/1/S | 0017 | "São Miguel" | Ashford | 12 @ 0.75 | "salt"'
            end,
        },
    },
    hints = {
        "One law, stated twice: let parse and emit share the same field checks, so a line one of them refuses is refused by both, under the same name.",
        "Strike the note, never the line: parse first, redact the note the parse returns, then emit — a town named Midnight keeps its name because places are never struck.",
        "The ledger counts characters: pad from utf8_width, and let the widest entry in a column — wherever it stands — set the column's width.",
    },
}

return Boss
