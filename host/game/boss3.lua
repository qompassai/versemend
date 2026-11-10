-- BOSS of Domain 3 — The Guest Who Stayed.
-- Act 1 is a diagnosis: the greeters, minted in a row, all closing over
-- one name and one count. Act 2 is the build: the Sealed Letter Kit, an
-- event-subscription library: handlers as closures, unsubscription by
-- token, a named bound, errors collected and reported after the round.
local Boss3 = {
    id = "d3boss",
    domain = 3,
    title = "The Guest Who Stayed",
    master = "The Keeper of Lamps",
    brief = {
        "A guest came to the hall for one night and stayed the",
        "season. He is no villain: his lamps are lit, his letters",
        "are answered, his greeters stand at the door. It is the",
        "wiring that is wrong — somewhere in his household,",
        "things that should be kept apart are held in common,",
        "and things spoken in one room are heard in all of them.",
        "",
        "Walk his house, Apprentice. Set his greeters right,",
        "each with its own name and its own count. Then take",
        "his letter box and keep the parish's post yourself:",
        "handlers for every letter, struck off by token, the",
        "round bounded, and no error swallowed on the way.",
    },
    demo = {
        {
            title = "Three greeters, one voice",
            lines = {
                "The guest's greeters were minted in a row, and the",
                "minting shared its materials: one name-slot, one",
                "tally, every greeter closing over both. Whoever is",
                "struck, the last greeter answers, with the whole",
                "house's count.",
            },
            boxes = {
                { text = '"Wren lights (3)"', sub = "Ada's lamp, struck" },
                { text = '"Wren lights (3)"', sub = "Wren's lamp, struck" },
                { text = '"Wren lights (3)"', sub = "Cy's lamp, struck" },
            },
        },
        {
            title = "The letter box",
            lines = {
                "The box keeps a list for every event: handlers, in",
                "the order they were given. A round of post walks a",
                "snapshot of the list. A handler that fails does not",
                "stop the post — its error is written down and",
                "reported when the round is done.",
            },
            boxes = {
                { text = "on → token", sub = "kept, in order" },
                { text = "HANDLER_MAX", sub = "8 to an event" },
                { text = "errors", sub = "collected, reported" },
            },
        },
    },
    loot = "The Sealed Letter Kit",
    codex = {
        title = "A closure keeps what it was born holding",
        lines = {
            "Know which variables your functions carry. It works",
            "because shared state is not wrong — *unnoticed*",
            "shared state is.",
        },
    },
    acts = {
        {
            id = "d3boss-act1",
            title = "The Greeters",
            contract = "greeters(names) -> array of functions\n"
                .. "  One greeter per name, in order. A greeter, called\n"
                .. '  with no arguments, answers "<name> lights their\n'
                .. "  lamp (n)\", where n is that greeter's own count of\n"
                .. "  lightings, from 1. Greeters minted together still\n"
                .. "  count apart, and each speaks its own name.",
            starter = [=[
-- The Greeters (Boss of Domain 3, first act) — repair
-- Contract: greeters(names) -> array of greeter functions
function greeters(names)
    local row = {}
    local name
    local lit = 0
    -- the seam is here: the name and the tally stand
    -- outside the minting — every greeter closes over
    -- the same name and the same count
    for i = 1, #names do
        name = names[i]
        row[i] = function()
            lit = lit + 1
            return name .. " lights their lamp (" .. lit .. ")"
        end
    end
    return row
end
]=],
            provides = { "greeters" },
            tests = {
                {
                    id = "v1",
                    kind = "validation",
                    say = "Two greeters, Ada and Wren, each speak their own name and count from 1.",
                    run = function(env)
                        local g = env.greeters({ "Ada", "Wren" })
                        return g[1]() == "Ada lights their lamp (1)"
                    end,
                },
                {
                    id = "v2",
                    kind = "validation",
                    say = "Three greeters: Wren struck once answers (2), Cy struck once answers (1).",
                    run = function(env)
                        local g = env.greeters({ "Ada", "Wren", "Cy" })
                        g[2]()
                        return g[2]() == "Wren lights their lamp (2)" and g[3]() == "Cy lights their lamp (1)"
                    end,
                },
                {
                    id = "a1",
                    kind = "adversarial",
                    say = "Rows minted apart count apart: Ada struck twice, Wren once, interleaved.",
                    run = function(env)
                        local g = env.greeters({ "Ada", "Wren", "Cy" })
                        g[1]()
                        g[1]()
                        g[2]()
                        local a = g[1]()
                        local w = g[2]()
                        local c = g[3]()
                        return a == "Ada lights their lamp (3)"
                            and w == "Wren lights their lamp (2)"
                            and c == "Cy lights their lamp (1)"
                    end,
                },
                {
                    id = "a2",
                    kind = "adversarial",
                    say = "A row minted later starts its own count from one, however often an earlier row was struck.",
                    run = function(env)
                        local first = env.greeters({ "Ada" })
                        first[1]()
                        first[1]()
                        local second = env.greeters({ "Bo" })
                        return second[1]() == "Bo lights their lamp (1)"
                    end,
                },
            },
            hints = {
                "Mint the name inside the minting: for i = 1, #names do local name = names[i]; ... end — a local born in the loop body is born again each round.",
                "The tally is per greeter, not per row: declare it beside the name, inside the loop, so each returned function closes over its own.",
                "Test your repair the way the disease hides: strike Ada twice and Wren once, interleaved, and read all three answers.",
            },
        },
        {
            id = "d3boss-act2",
            title = "The Letter Box",
            contract = "HANDLER_MAX = 8\n"
                .. "Letters.new() -> box\n"
                .. "  box:on(event, fn) -> a token, or nil, err when the\n"
                .. "    event already holds HANDLER_MAX handlers, or fn\n"
                .. "    is not a function. Tokens are numbers, never\n"
                .. "    reused.\n"
                .. "  box:off(token) -> true when a live handler was\n"
                .. "    removed, false otherwise.\n"
                .. "  box:emit(event, ...) -> delivered, errors\n"
                .. "    Calls the event's handlers in registration order,\n"
                .. "    each with emit's own arguments. A handler that\n"
                .. "    raises does not stop the post: its message is\n"
                .. "    collected into errors (an array of strings, in\n"
                .. "    order) and the remaining handlers still run.\n"
                .. "    delivered counts the handlers that ran clean.\n"
                .. "    The round walks a snapshot: handlers registered\n"
                .. "    or removed during a round take effect next round.\n"
                .. "  box:count(event) -> the event's live handlers;\n"
                .. "  box:count() -> all live handlers.",
            starter = [=[
-- The Letter Box (Boss of Domain 3, second act) — repair
-- Contract: Letters.new() -> box (see the act's contract)
HANDLER_MAX = 8

Letters = {}

function Letters.new()
    local box = {}
    local lists = {}
    function box:on(event, fn)
        -- the seam is here: the bound is proclaimed at the
        -- door and never kept — every handler is taken
        local list = lists[event]
        if list == nil then
            list = {}
            lists[event] = list
        end
        list[#list + 1] = fn
        return #list
    end
    function box:off(token)
        -- the seam is here: nothing is ever struck off;
        -- the token was only the handler's place in line
        return false
    end
    function box:emit(event, ...)
        local list = lists[event]
        local delivered = 0
        if list ~= nil then
            for _, fn in ipairs(list) do
                local ok = pcall(fn, ...)
                -- the seam is here: a handler that raises is
                -- passed over in silence, and the round walks
                -- the live list, so the post can change
                -- mid-round
                if ok then delivered = delivered + 1 end
            end
        end
        return delivered, {}
    end
    function box:count(event)
        if event ~= nil then
            local list = lists[event]
            return list and #list or 0
        end
        local n = 0
        for _, list in pairs(lists) do n = n + #list end
        return n
    end
    return box
end
]=],
            provides = { "Letters", "HANDLER_MAX" },
            tests = {
                {
                    id = "v1",
                    kind = "validation",
                    say = 'Registration and order — a log table; box = env.Letters.new(); box:on("bell", function() log[#log + 1] = "a" end) and two more appending "b", "c"; local delivered, errors = box:emit("bell"); return delivered == 3 and #errors == 0 and table.concat(log) == "abc".',
                    run = function(env)
                        local log = {}
                        local box = env.Letters.new()
                        box:on("bell", function()
                            log[#log + 1] = "a"
                        end)
                        box:on("bell", function()
                            log[#log + 1] = "b"
                        end)
                        box:on("bell", function()
                            log[#log + 1] = "c"
                        end)
                        local delivered, errors = box:emit("bell")
                        return delivered == 3 and #errors == 0 and table.concat(log) == "abc"
                    end,
                },
                {
                    id = "v2",
                    kind = "validation",
                    say = 'Unsubscribe by token — two handlers appending "a" and "b"; off the first token returns true; off it again returns false; emit leaves log == "b"; box:count("bell") == 1.',
                    run = function(env)
                        local log = {}
                        local box = env.Letters.new()
                        local t1 = box:on("bell", function()
                            log[#log + 1] = "a"
                        end)
                        local t2 = box:on("bell", function()
                            log[#log + 1] = "b"
                        end)
                        local ok1 = box:off(t1)
                        local ok2 = box:off(t1)
                        local delivered, errors = box:emit("bell")
                        return ok1 == true
                            and ok2 == false
                            and delivered == 1
                            and #errors == 0
                            and table.concat(log) == "b"
                            and box:count("bell") == 1
                    end,
                },
                {
                    id = "v3",
                    kind = "validation",
                    say = 'Per-event isolation — a handler on "bell" and one on "post"; emit("post") runs only the post handler; box:count() == 2 and box:count("bell") == 1.',
                    run = function(env)
                        local log = {}
                        local box = env.Letters.new()
                        box:on("bell", function()
                            log[#log + 1] = "bell"
                        end)
                        box:on("post", function()
                            log[#log + 1] = "post"
                        end)
                        local delivered, errors = box:emit("post")
                        return delivered == 1
                            and #errors == 0
                            and table.concat(log) == "post"
                            and box:count() == 2
                            and box:count("bell") == 1
                    end,
                },
                {
                    id = "v4",
                    kind = "validation",
                    say = "The whole message: a handler receives the round's arguments entire — three of them, the second a silence.",
                    run = function(env)
                        local saw = {}
                        local box = env.Letters.new()
                        box:on("bell", function(...)
                            saw.n = select("#", ...)
                            saw.second = select(2, ...)
                        end)
                        box:emit("bell", 1, nil, "x")
                        return saw.n == 3 and saw.second == nil
                    end,
                },
                {
                    id = "a1",
                    kind = "adversarial",
                    say = 'Loop-minted handlers keep their own state — for i = 1, 3 do box:on("bell", function() log[#log + 1] = tostring(i) end) end; emit; table.concat(log) == "123".',
                    run = function(env)
                        local log = {}
                        local box = env.Letters.new()
                        for i = 1, 3 do
                            box:on("bell", function()
                                log[#log + 1] = tostring(i)
                            end)
                        end
                        box:emit("bell")
                        return table.concat(log) == "123"
                    end,
                },
                {
                    id = "a2",
                    kind = "adversarial",
                    say = 'The error is collected, never fatal — handlers: one appends "a", one calls error("the ink is dry"), one appends "c"; delivered == 2, #errors == 1, errors[1] contains "the ink is dry" (find with plain text), and the log is "ac" — the round finished.',
                    run = function(env)
                        local log = {}
                        local errors = {}
                        local box = env.Letters.new()
                        box:on("bell", function()
                            log[#log + 1] = "a"
                        end)
                        box:on("bell", function()
                            error("the ink is dry")
                        end)
                        box:on("bell", function()
                            log[#log + 1] = "c"
                        end)
                        local delivered, errs = box:emit("bell")
                        errors = errs
                        return delivered == 2
                            and #errors == 1
                            and string.find(errors[1], "the ink is dry")
                            and table.concat(log) == "ac"
                    end,
                },
                {
                    id = "a3",
                    kind = "adversarial",
                    say = "The snapshot round: a handler that takes up a second handler mid-round does not hear it until the next round.",
                    run = function(env)
                        local log = {}
                        local box = env.Letters.new()
                        local armed = true
                        box:on("bell", function()
                            log[#log + 1] = "first"
                            if armed then
                                armed = false
                                box:on("bell", function()
                                    log[#log + 1] = "late"
                                end)
                            end
                        end)
                        box:emit("bell")
                        local round1 = table.concat(log)
                        box:emit("bell")
                        return round1 == "first" and table.concat(log) == "firstfirstlate"
                    end,
                },
                {
                    id = "a4",
                    kind = "adversarial",
                    say = "The bound is kept per event: eight handlers stand, the ninth is refused by name, and another event still takes its first.",
                    run = function(env)
                        local box = env.Letters.new()
                        local tokens = {}
                        for i = 1, 8 do
                            local t = box:on("bell", function() end)
                            tokens[i] = t
                        end
                        local t9 = box:on("bell", function() end)
                        local t_other = box:on("other", function() end)
                        return env.HANDLER_MAX == 8 and t9 == nil and t_other ~= nil and box:count("bell") == 8
                    end,
                },
            },
            hints = {
                "Keep each handler with its token: the list holds { token = t, fn = f } pairs, and a separate record maps a token to its event, so off can strike exactly one.",
                "The round walks a copy: build the snapshot before the first handler runs, and let on and off write to the live list only.",
                "Wrap each handler in pcall inside the round: a clean run counts toward delivered; a raised message goes into errors, in order, and the round goes on.",
            },
        },
    },
}
return Boss3
