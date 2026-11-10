-- BOSS of Domain 4 — The Mirror That Answers.
-- Act 1 is a repair: a household of squares whose side lives
-- on the class, and a metamethod that answers for strangers.
-- Act 2 is the build: the Answering Mirror itself — the
-- road’s class system raised to release quality, with locked
-- mirrors, cycles refused by name at the door, validated
-- records, and the road’s constants under seal.
local Boss4 = {
    id = "d4boss",
    domain = 4,
    title = "The Mirror That Answers",
    master = "The Keeper of Mirrors",
    brief = {
        "A mirror in the Keeper's hall has learned to answer —",
        "but its household is wrongly wired: what should live in",
        "each guest lives instead in the mirror they all share,",
        "and its arithmetic reaches sideways, answering for",
        "strangers as if they were its own.",
        "",
        "Set the household right, then raise the road's class",
        "system to release quality: the Answering Mirror itself.",
    },
    demo = {
        {
            title = "The shared reflection",
            lines = {
                "Squares minted from one household all show",
                "the same side, because the side lives on the",
                "class, not on each square.",
            },
            boxes = {
                { text = "side 9", sub = "the first square, asked" },
                { text = "side 9", sub = "the second, unasked" },
            },
        },
        {
            title = "The mirror that answers",
            lines = {
                "A class system with locked mirrors, cycles",
                "refused at the door by name, validated",
                "records, and constants sealed in a ledger.",
            },
            boxes = {
                { text = "CHAIN_MAX", sub = "8, the chain's bound" },
                { text = "cycle", sub = "refused, and named" },
                { text = "__metatable", sub = "the seal itself" },
            },
        },
    },
    loot = "The Answering Mirror",
    codex = {
        title = "The mirror is not the guest",
        lines = {
            "Know what your mirror holds and what your guest",
            "holds. It works because a field on the mirror is",
            "not a field on the thing — and a lookup that",
            "cannot end is a loop wearing a mirror.",
        },
    },
    acts = {
        {
            id = "d4boss-act1",
            title = "The Shared Reflection",
            contract = [[Square.new(side) -> a square
  square:area() -> side * side
  square:describe() -> "square of side <side>,
  area <area>"
  square + square -> a new square whose side is
  the sum of the two sides. Adding a square to
  anything that is not a square is refused: the
  metamethod raises an error whose message says
  a square adds only to a square.
  Instance state lives on instances: the Square
  table itself carries no side.]],
            starter = [[-- The Shared Reflection (Boss of Domain 4, first act) — repair
-- Contract: Square.new(side) -> square (see the act's contract)
Square = {}

local current_side = 0

local SquareMT = { __index = Square }

function Square.new(side)
    -- the seam is here: the side lives in one slot
    -- outside the squares — every square minted reads
    -- the same side, whichever was minted last
    current_side = side
    return setmetatable({}, SquareMT)
end

function Square:area()
    return current_side * current_side
end

function Square:describe()
    return "square of side " .. current_side
        .. ", area " .. self:area()
end

SquareMT.__add = function(a, b)
    -- the seam is here: the mirror answers for
    -- strangers — a number is taken as a side, and a
    -- table as the current side, instead of refusing
    local b_side = current_side
    if type(b) == "number" then b_side = b end
    return Square.new(current_side + b_side)
end
]],
            provides = { "Square" },
            tests = {
                {
                    id = "v1",
                    kind = "validation",
                    say = "A square of side 3 has area 9.",
                    run = function(env)
                        return env.Square.new(3):area() == 9
                    end,
                },
                {
                    id = "v2",
                    kind = "validation",
                    say = "A square describes itself: its side and its area, in its own words.",
                    run = function(env)
                        return env.Square.new(3):describe() == "square of side 3, area 9"
                    end,
                },
                {
                    id = "v3",
                    kind = "validation",
                    say = "Two squares added make a square of the summed side, and neither operand moves.",
                    run = function(env)
                        local a = env.Square.new(2)
                        local b = env.Square.new(5)
                        local s = a + b
                        return s:area() == 49 and a:area() == 4 and b:area() == 25
                    end,
                },
                {
                    id = "a1",
                    kind = "adversarial",
                    say = "Two squares minted apart keep apart sides: the first still answers 4 when the second says 81.",
                    run = function(env)
                        local a = env.Square.new(2)
                        local b = env.Square.new(9)
                        return a:area() == 4 and b:area() == 81
                    end,
                },
                {
                    id = "a2",
                    kind = "adversarial",
                    say = "A square refuses a stranger: adding a number or a bare table raises the refusal, naming the square.",
                    run = function(env)
                        local ok1, err1 = pcall(function()
                            return env.Square.new(2) + 5
                        end)
                        local ok2 = pcall(function()
                            return env.Square.new(2) + {}
                        end)
                        return ok1 == false and tostring(err1):find("square", 1, true) ~= nil and ok2 == false
                    end,
                },
                {
                    id = "a3",
                    kind = "adversarial",
                    say = "The class table stays clean: no side lives on Square itself.",
                    run = function(env)
                        local a = env.Square.new(4)
                        local b = env.Square.new(6)
                        return env.Square.side == nil
                    end,
                },
            },
            hints = {
                "The side belongs in the instance table returned by new — one table per square, its mirror the shared Square.",
                "__add receives both operands: refuse unless the other operand's metatable is the square's own mirror, and say so in the error.",
                "Test the trap the way it hides: mint two squares, then ask the FIRST for its area.",
            },
        },
    },
}

-- Boss4 Act 2: The Answering Mirror (spliced by the host
-- from the lane's boss4-act2.lua; act table follows).

Boss4.acts[2] = {
    id = "d4boss-act2",
    title = "The Answering Mirror",
    contract = [[Constants -> a sealed ledger: CHAIN_MAX = 8,
  HANDLER_MAX = 8. Writes refused; the mirror
  locked (getmetatable answers "the ledger is
  sealed").
Mirror.define(name, parent) -> class, or nil, err
  name a string; parent nil or a Mirror class.
  The foundry walks the parent's chain before
  casting: a chain that revisits a class is a
  cycle — refused, with the cycle and the class
  where it closes named in the error; a chain
  deeper than Constants.CHAIN_MAX is refused
  naming CHAIN_MAX. A class's mirror is locked:
  its __index is its parent, and __metatable
  answers "the mirror is sealed".
Mirror.new(class, init) -> instance, or nil, err
  init's fields are copied onto the instance.
  The instance's mirror is locked; its __index
  is its class, and metamethods the class carries
  as fields (__add, __tostring) answer for it,
  resolved through the chain.
Mirror.is_a(obj, class) -> boolean
  The walk up the instance's class chain.
Mirror.record(spec) -> maker, or nil, err
  spec maps field names to kinds: "string",
  "number", "integer", "boolean", "table",
  "function". maker(init) -> a proxy record with
  the Doorkeeper's law: declared, typed writes
  only; refusals raise error objects { field,
  rule } at level 2; the store is an upvalue and
  the proxy stays empty.
Point -> a class cast by Mirror.define, with
  fields x and y, the method length2, __tostring
  answering "point(x, y)", and __add combining
  two points only — a stranger operand raises an
  error saying a point adds only to a point.]],
    starter = [[-- The Answering Mirror (Boss of Domain 4, second act) — repair
-- Contract: Mirror / Constants / Point (see the act's contract)
Constants = { CHAIN_MAX = 8, HANDLER_MAX = 8 }

Mirror = {}
local known = {}
local class_of = {}

function Mirror.define(name, parent)
    local class = { class_name = name, parent = parent }
    -- the seam is here: the parent's fields are copied
    -- down into the child, and the chain is never
    -- walked — a cycle in the parentage is cast
    -- without a word, and no depth is ever refused
    if parent ~= nil then
        for k, v in pairs(parent) do
            if class[k] == nil then class[k] = v end
        end
    end
    setmetatable(class, { __index = parent })
    known[class] = true
    return class
end

function Mirror.new(class, init)
    local inst = {}
    if init ~= nil then
        for k, v in pairs(init) do inst[k] = v end
    end
    class_of[inst] = class
    -- the seam is here: the instance's mirror is an
    -- ordinary metatable — any later hand may swap it
    setmetatable(inst, {
        __index = class,
        __add = function(a, b)
            local f = rawget(class, "__add")
            if f == nil then
                error("this class defines no addition", 2)
            end
            return f(a, b)
        end,
        __tostring = function(self)
            local f = rawget(class, "__tostring")
            if f == nil then return "a mirror instance" end
            return f(self)
        end,
    })
    return inst
end

function Mirror.is_a(obj, class)
    local cls = class_of[obj]
    while cls ~= nil do
        if cls == class then return true end
        cls = cls.parent
    end
    return false
end

function Mirror.record(spec)
    -- the seam is here: the "record" is a plain table —
    -- any field may be written, of any kind, and the
    -- store lies open on the record itself
    return function(init)
        local rec = {}
        if init ~= nil then
            for k, v in pairs(init) do rec[k] = v end
        end
        return rec
    end
end

Point = Mirror.define("Point")
Point.length2 = function(self)
    return self.x * self.x + self.y * self.y
end
Point.__tostring = function(self)
    return "point(" .. self.x .. ", " .. self.y .. ")"
end
Point.__add = function(a, b)
    -- the seam is here: a number is answered as if it
    -- were a point with that much x — the mirror
    -- speaks for strangers
    if type(b) == "number" then
        return Mirror.new(Point, { x = b, y = 0 })
    end
    return Mirror.new(Point, { x = a.x + b.x, y = a.y + b.y })
end
]],
    provides = { "Mirror", "Constants", "Point" },
    tests = {
        {
            id = "v1",
            kind = "validation",
            say = "The chain of mirrors reflects inheritance faithfully.",
            run = function(env)
                local A = env.Mirror.define("A")
                A.greet = function(self)
                    return "I am " .. self.name
                end
                local B = env.Mirror.define("B", A)
                local C = env.Mirror.define("C", B)
                C.ping = function(self)
                    return "pong"
                end
                local inst = env.Mirror.new(C, { name = "Vex" })
                return inst:greet() == "I am Vex" and inst:ping() == "pong"
            end,
        },
        {
            id = "v2",
            kind = "validation",
            say = "The mirror recognizes its own lineage and no other.",
            run = function(env)
                local A = env.Mirror.define("VA")
                local B = env.Mirror.define("VB", A)
                local inst = env.Mirror.new(B, {})
                return env.Mirror.is_a(inst, A)
                    and env.Mirror.is_a(inst, B)
                    and env.Mirror.is_a(inst, env.Point) == false
                    and env.Mirror.is_a({}, A) == false
            end,
        },
        {
            id = "v3",
            kind = "validation",
            say = "The record keeps its own counsel, separate from its kin.",
            run = function(env)
                local maker = env.Mirror.record({ name = "string", seat = "integer" })
                local rec = maker()
                rec.name = "Ada"
                rec.seat = 4
                local fresh = maker()
                return rec.name == "Ada" and rec.seat == 4 and fresh.name == nil
            end,
        },
        {
            id = "v4",
            kind = "validation",
            say = "Points move through space according to their nature.",
            run = function(env)
                local p = env.Mirror.new(env.Point, { x = 1, y = 2 })
                local q = env.Mirror.new(env.Point, { x = 3, y = 4 })
                local s = p + q
                return s.x == 4
                    and s.y == 6
                    and tostring(p) == "point(1, 2)"
                    and p:length2() == 5
                    and env.Constants.CHAIN_MAX == 8
                    and env.Constants.HANDLER_MAX == 8
            end,
        },
        {
            id = "v5",
            kind = "validation",
            say = "The mirror accepts what is offered when it fits the form.",
            run = function(env)
                local maker, err = env.Mirror.record({ name = "string" })
                local rec = maker({ name = "Bo" })
                return rec.name == "Bo"
            end,
        },
        {
            id = "v6",
            kind = "validation",
            say = "The foundry rejects what cannot be shaped into a mirror.",
            run = function(env)
                local c1, e1 = env.Mirror.define(5)
                local c2, e2 = env.Mirror.define("Q", {})
                return c1 == nil and type(e1) == "string" and c2 == nil and type(e2) == "string"
            end,
        },
        {
            id = "a1",
            kind = "adversarial",
            say = "The sealed mirror resists tampering with its form.",
            run = function(env)
                local A = env.Mirror.define("TA")
                local inst = env.Mirror.new(A, {})
                local ok1 = pcall(setmetatable, A, {})
                local ok2 = pcall(setmetatable, inst, {})
                return ok1 == false and ok2 == false and getmetatable(A) == "the mirror is sealed"
            end,
        },
        {
            id = "a2",
            kind = "adversarial",
            say = "The cycle in the chain is named and the casting refused.",
            run = function(env)
                local X = env.Mirror.define("X")
                local Y = env.Mirror.define("Y", X)
                Y.parent = Y
                local c, err = env.Mirror.define("Z", Y)
                return c == nil
                    and type(err) == "string"
                    and err:find("cycle", 1, true) ~= nil
                    and err:find("Y", 1, true) ~= nil
            end,
        },
        {
            id = "a3",
            kind = "adversarial",
            say = "Points refuse union with strangers to their kind.",
            run = function(env)
                local p = env.Mirror.new(env.Point, { x = 1, y = 2 })
                local ok1, err1 = pcall(function()
                    return p + 5
                end)
                local ok2 = pcall(function()
                    return p + {}
                end)
                return ok1 == false and tostring(err1):find("point", 1, true) ~= nil and ok2 == false
            end,
        },
        {
            id = "a4",
            kind = "adversarial",
            say = "Each point stands alone, untouched by another's passage.",
            run = function(env)
                local p = env.Mirror.new(env.Point, { x = 1, y = 2 })
                local q = env.Mirror.new(env.Point, { x = 9, y = 9 })
                return p.x == 1 and q.x == 9 and env.Point.x == nil
            end,
        },
        {
            id = "a5",
            kind = "adversarial",
            say = "The chain that exceeds the measure is named and broken.",
            run = function(env)
                local parent = nil
                local ok = true
                for i = 1, 8 do
                    parent = env.Mirror.define("Deep" .. i, parent)
                    if parent == nil then
                        ok = false
                    end
                end
                local too_deep, err = env.Mirror.define("Deep9", parent)
                return ok and too_deep == nil and type(err) == "string" and err:find("CHAIN_MAX", 1, true) ~= nil
            end,
        },
        {
            id = "a6",
            kind = "adversarial",
            say = "The record's law is absolute: only the declared may enter.",
            run = function(env)
                local maker = env.Mirror.record({ seat = "integer" })
                local rec = maker()
                rec.seat = 4
                local ok1, e1 = pcall(function()
                    rec.secret = 1
                end)
                local ok2, e2 = pcall(function()
                    rec.seat = "x"
                end)
                return ok1 == false
                    and type(e1) == "table"
                    and e1.field == "secret"
                    and ok2 == false
                    and type(e2) == "table"
                    and e2.field == "seat"
                    and rawget(rec, "seat") == nil
                    and next(rec) == nil
            end,
        },
    },
    hints = {
        "K as upvalues: the classes the mirror cast, and each instance's class; the mirrors stay locked because the bookkeeping never travels through them.",
        "W's chain with a visited set before casting: a revisit is the cycle — name it and the class where the walk closes; count the walk against CHAIN_MAX.",
        "A's __add is a courier, not the author: it resolves the class's own __add field through the chain and hands it both operands entire, so the refusal lives in one place.",
    },
}

return Boss4
