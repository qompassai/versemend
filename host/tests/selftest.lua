-- The game's proof script. Runs identically under the system Lua
-- interpreter (tests/run-all.lua) and inside the shipped binary
-- (host --selftest): unit gates for the harness, the save, and the
-- photosafety law, then a full scripted playthrough of the loop —
-- title, hall, thirty-three commissions, a backlash, eleven bosses,
-- eleven seals, the codex leaves working in the world as stations — asserting
-- screens, verdicts, and the chronicle as it goes.
-- Output: a transcript. The two runs' transcripts must be
-- byte-identical; the harness diffs them.
local Selftest = {}

function Selftest.run(platform_factory)
    local out = {}
    local failures = 0
    local function emit(s)
        out[#out + 1] = s
    end
    local function check(name, cond)
        if cond then
            emit("check " .. name .. " PASS")
        else
            emit("check " .. name .. " FAIL")
            failures = failures + 1
        end
    end

    local Gate = require("gate")
    local Levels = require("levels")
    local Boss = require("boss")
    local Boss2 = require("boss2")
    local Boss3 = require("boss3")
    local Boss4 = require("boss4")
    local Boss5 = require("boss5")
    local Boss6 = require("boss6")
    local Boss7 = require("boss7")
    local Boss8 = require("boss8")
    local Boss9 = require("boss9")
    local Boss10 = require("boss10")
    local Boss11 = require("boss11")
    local BossG1 = require("bossg1")
    local Save = require("save")
    local Effects = require("effects")
    local F = require("fixtures")

    local level_by_id = {}
    for _, l in ipairs(Levels) do
        level_by_id[l.id] = l
    end

    -- ---- unit: the harness against fixtures, five runs each ----
    local function gate_unit(level, source, want_pass, tag)
        local sums = {}
        local verdicts = {}
        for i = 1, 5 do
            local record, passed = Gate.run(level, source)
            sums[i] = Gate.checksum(record)
            verdicts[i] = passed
        end
        local stable = true
        for i = 2, 5 do
            if sums[i] ~= sums[1] or verdicts[i] ~= verdicts[1] then
                stable = false
            end
        end
        check(tag .. " verdict", verdicts[1] == want_pass)
        check(tag .. " deterministic-x5", stable)
        emit("unit " .. tag .. " checksum " .. sums[1])
        return Gate.run(level, source)
    end

    for _, l in ipairs(Levels) do
        local fix = F[l.id]
        gate_unit(l, fix.solution, true, l.id .. "-solution")
        local wrong_record = gate_unit(l, fix.wrong, false, l.id .. "-wrong")
        check(
            l.id .. "-wrong-first-fail",
            wrong_record:find("test " .. fix.wrong_first_fail .. " FAIL", 1, true) ~= nil
        )
    end
    -- Hostile programs, against Level 1's suite.
    local l1 = level_by_id.d1l1
    local rec_run = gate_unit(l1, F.hostile.runaway, false, "hostile-runaway")
    check("hostile-runaway budget", rec_run:find("budget FAIL", 1, true) ~= nil)
    local rec_co = gate_unit(l1, F.hostile.coroutine_runaway, false, "hostile-coroutine")
    check("hostile-coroutine budget", rec_co:find("budget FAIL", 1, true) ~= nil)
    local rec_leak = gate_unit(l1, F.hostile.leaker, false, "hostile-leaker")
    check("hostile-leaker leak", rec_leak:find("leak FAIL total", 1, true) ~= nil)
    local rec_miss = gate_unit(l1, F.hostile.missing, false, "hostile-missing")
    check("hostile-missing named", rec_miss:find("tests FAIL census-missing", 1, true) ~= nil)

    -- The boss: both acts together.
    local function boss_unit(src1, src2, want, tag)
        local sums, verdicts = {}, {}
        for i = 1, 5 do
            local record, passed = Gate.run(Boss, { src1, src2 })
            sums[i] = Gate.checksum(record)
            verdicts[i] = passed
        end
        local stable = true
        for i = 2, 5 do
            if sums[i] ~= sums[1] or verdicts[i] ~= verdicts[1] then
                stable = false
            end
        end
        check(tag .. " verdict", verdicts[1] == want)
        check(tag .. " deterministic-x5", stable)
        emit("unit " .. tag .. " checksum " .. sums[1])
        return Gate.run(Boss, { src1, src2 })
    end
    boss_unit(F.boss_act1.solution, F.boss_act2.solution, true, "boss-solution")
    local boss_wrong = boss_unit(F.boss_act1.solution, F.boss_act2.wrong, false, "boss-wrong")
    check("boss-wrong-first-fail", boss_wrong:find("test " .. F.boss_act2.wrong_first_fail .. " FAIL", 1, true) ~= nil)

    -- The second boss: both acts together, the same law.
    local function boss2_unit(src1, src2, want, tag)
        local sums, verdicts = {}, {}
        for i = 1, 5 do
            local record, passed = Gate.run(Boss2, { src1, src2 })
            sums[i] = Gate.checksum(record)
            verdicts[i] = passed
        end
        local stable = true
        for i = 2, 5 do
            if sums[i] ~= sums[1] or verdicts[i] ~= verdicts[1] then
                stable = false
            end
        end
        check(tag .. " verdict", verdicts[1] == want)
        check(tag .. " deterministic-x5", stable)
        emit("unit " .. tag .. " checksum " .. sums[1])
        return Gate.run(Boss2, { src1, src2 })
    end
    boss2_unit(F.boss2_act1.solution, F.boss2_act2.solution, true, "boss2-solution")
    local boss2_wrong = boss2_unit(F.boss2_act1.solution, F.boss2_act2.wrong, false, "boss2-wrong")
    check(
        "boss2-wrong-first-fail",
        boss2_wrong:find("test " .. F.boss2_act2.wrong_first_fail .. " FAIL", 1, true) ~= nil
    )

    -- The third boss: both acts together, the same law.
    local function boss3_unit(src1, src2, want, tag)
        local sums, verdicts = {}, {}
        for i = 1, 5 do
            local record, passed = Gate.run(Boss3, { src1, src2 })
            sums[i] = Gate.checksum(record)
            verdicts[i] = passed
        end
        local stable = true
        for i = 2, 5 do
            if sums[i] ~= sums[1] or verdicts[i] ~= verdicts[1] then
                stable = false
            end
        end
        check(tag .. " verdict", verdicts[1] == want)
        check(tag .. " deterministic-x5", stable)
        emit("unit " .. tag .. " checksum " .. sums[1])
        return Gate.run(Boss3, { src1, src2 })
    end
    boss3_unit(F.boss3_act1.solution, F.boss3_act2.solution, true, "boss3-solution")
    local boss3_wrong = boss3_unit(F.boss3_act1.solution, F.boss3_act2.wrong, false, "boss3-wrong")
    check(
        "boss3-wrong-first-fail",
        boss3_wrong:find("test " .. F.boss3_act2.wrong_first_fail .. " FAIL", 1, true) ~= nil
    )

    -- The fourth boss: both acts together, the same law.
    local function boss4_unit(src1, src2, want, tag)
        local sums, verdicts = {}, {}
        for i = 1, 5 do
            local record, passed = Gate.run(Boss4, { src1, src2 })
            sums[i] = Gate.checksum(record)
            verdicts[i] = passed
        end
        local stable = true
        for i = 2, 5 do
            if sums[i] ~= sums[1] or verdicts[i] ~= verdicts[1] then
                stable = false
            end
        end
        check(tag .. " verdict", verdicts[1] == want)
        check(tag .. " deterministic-x5", stable)
        emit("unit " .. tag .. " checksum " .. sums[1])
        return Gate.run(Boss4, { src1, src2 })
    end
    boss4_unit(F.boss4_act1.solution, F.boss4_act2.solution, true, "boss4-solution")
    local boss4_wrong = boss4_unit(F.boss4_act1.solution, F.boss4_act2.wrong, false, "boss4-wrong")
    check(
        "boss4-wrong-first-fail",
        boss4_wrong:find("test " .. F.boss4_act2.wrong_first_fail .. " FAIL", 1, true) ~= nil
    )

    -- The fifth boss: both acts together, the same law.
    local function boss5_unit(src1, src2, want, tag)
        local sums, verdicts = {}, {}
        for i = 1, 5 do
            local record, passed = Gate.run(Boss5, { src1, src2 })
            sums[i] = Gate.checksum(record)
            verdicts[i] = passed
        end
        local stable = true
        for i = 2, 5 do
            if sums[i] ~= sums[1] or verdicts[i] ~= verdicts[1] then
                stable = false
            end
        end
        check(tag .. " verdict", verdicts[1] == want)
        check(tag .. " deterministic-x5", stable)
        emit("unit " .. tag .. " checksum " .. sums[1])
        return Gate.run(Boss5, { src1, src2 })
    end
    boss5_unit(F.boss5_act1.solution, F.boss5_act2.solution, true, "boss5-solution")
    local boss5_wrong = boss5_unit(F.boss5_act1.solution, F.boss5_act2.wrong, false, "boss5-wrong")
    check(
        "boss5-wrong-first-fail",
        boss5_wrong:find("test " .. F.boss5_act2.wrong_first_fail .. " FAIL", 1, true) ~= nil
    )

    -- The ninth boss: both acts, good and broken, five deterministic runs.
    local function boss9_unit(src1, src2, want, tag)
        local sums, verdicts = {}, {}
        for i = 1, 5 do
            local record, passed = Gate.run(Boss9, { src1, src2 })
            sums[i], verdicts[i] = Gate.checksum(record), passed
        end
        local stable = true
        for i = 2, 5 do
            if sums[i] ~= sums[1] or verdicts[i] ~= verdicts[1] then
                stable = false
            end
        end
        check(tag .. " verdict", verdicts[1] == want)
        check(tag .. " deterministic-x5", stable)
        emit("unit " .. tag .. " checksum " .. sums[1])
    end
    boss9_unit(F.boss9_act1.solution, F.boss9_act2.solution, true, "boss9-solution")
    boss9_unit(F.boss9_act1.wrong, F.boss9_act2.solution, false, "boss9-muffled")
    boss9_unit(F.boss9_act1.solution, F.boss9_act2.wrong, false, "boss9-wrong")

    -- The tenth boss: both acts, good and broken, five deterministic runs.
    local function boss10_unit(src1, src2, want, tag)
        local sums, verdicts = {}, {}
        for i = 1, 5 do
            local record, passed = Gate.run(Boss10, { src1, src2 })
            sums[i], verdicts[i] = Gate.checksum(record), passed
        end
        local stable = true
        for i = 2, 5 do
            if sums[i] ~= sums[1] or verdicts[i] ~= verdicts[1] then
                stable = false
            end
        end
        check(tag .. " verdict", verdicts[1] == want)
        check(tag .. " deterministic-x5", stable)
        emit("unit " .. tag .. " checksum " .. sums[1])
        return Gate.run(Boss10, { src1, src2 })
    end
    boss10_unit(F.boss10_act1.solution, F.boss10_act2.solution, true, "boss10-solution")
    local boss10_wet = boss10_unit(F.boss10_act1.wrong, F.boss10_act2.solution, false, "boss10-wet")
    check(
        "boss10-wet-first-fail",
        boss10_wet:find("test " .. F.boss10_act1.wrong_first_fail .. " FAIL", 1, true) ~= nil
    )
    local boss10_wrong = boss10_unit(F.boss10_act1.solution, F.boss10_act2.wrong, false, "boss10-wrong")
    check(
        "boss10-wrong-first-fail",
        boss10_wrong:find("test " .. F.boss10_act2.wrong_first_fail .. " FAIL", 1, true) ~= nil
    )

    -- The Yard's boss: both acts, good and broken, five deterministic runs.
    local function bossg1_unit(src1, src2, want, tag)
        local sums, verdicts = {}, {}
        for i = 1, 5 do
            local record, passed = Gate.run(BossG1, { src1, src2 })
            sums[i] = Gate.checksum(record)
            verdicts[i] = passed
        end
        local stable = true
        for i = 2, 5 do
            if sums[i] ~= sums[1] or verdicts[i] ~= verdicts[1] then
                stable = false
            end
        end
        check(tag .. " verdict", verdicts[1] == want)
        check(tag .. " deterministic-x5", stable)
        emit("unit " .. tag .. " checksum " .. sums[1])
        return Gate.run(BossG1, { src1, src2 })
    end
    bossg1_unit(F.bossg1_act1.solution, F.bossg1_act2.solution, true, "bossg1-solution")
    bossg1_unit(F.bossg1_act1.wrong, F.bossg1_act2.solution, false, "bossg1-muffled")
    local bossg1_wrong = bossg1_unit(F.bossg1_act1.solution, F.bossg1_act2.wrong, false, "bossg1-wrong")
    check(
        "bossg1-wrong-first-fail",
        bossg1_wrong:find("test " .. F.bossg1_act2.wrong_first_fail .. " FAIL", 1, true) ~= nil
    )

    -- Trusted-side probes for the pump (love-stub 1.0's privileged
    -- half): hook preservation, room isolation, budget enforced on
    -- the hosted game's own callbacks, boundary refusals.
    do
        local Pump = require("lovestub").pump
        local game_ok = [[
game = {}
function game.load(state) state.world = { ticks = 0 } end
function game.update(state, dt_ms) state.world.ticks = state.world.ticks + 1 end
function game.draw(state) return { "ticks:" .. state.world.ticks } end
]]
        local before, mask, count = debug.gethook()
        for _, source in ipairs({ "return true", "while true do end", "return (", 'error("fault")' }) do
            local result = Pump(source, "teardown", 1000)
            assert(result ~= nil)
            local after, amask, acount = debug.gethook()
            check("pump teardown " .. result.channel, before == after and mask == amask and count == acount)
        end
        local dealt = Pump(game_ok, "probe", 100000)
        assert(dealt ~= nil)
        check("pump deals the storm", dealt.channel == "dealt" and dealt.states[1] == "ticks=13" and #dealt.draws == 20)
        local isolated = Pump("assert(os == nil) assert(debug == nil)\n" .. game_ok, "probe", 100000)
        assert(isolated ~= nil)
        check("pump room isolation", isolated.channel == "dealt")
        local spinning = Pump(
            "game = {}\n"
                .. "function game.load(state) state.world = {} end\n"
                .. "function game.update(state, dt_ms) while true do end end\n"
                .. "function game.draw(state) return {} end\n",
            "probe",
            100000
        )
        assert(spinning ~= nil)
        check("pump budget on callbacks", spinning.channel == "budget")
        local a, e = Pump(string.rep(" ", 65537), "large", 1000)
        local b, f = Pump("", "", 1000)
        local c, g = Pump("", "steps", 100001)
        check(
            "pump refuses boundaries",
            a == nil and type(e) == "string" and b == nil and type(f) == "string" and c == nil and type(g) == "string"
        )
    end

    -- The eleventh boss: both acts, good and broken, five deterministic runs.
    local function boss11_unit(src1, src2, want, tag)
        local sums, verdicts = {}, {}
        for i = 1, 5 do
            local record, passed = Gate.run(Boss11, { src1, src2 })
            sums[i], verdicts[i] = Gate.checksum(record), passed
        end
        local stable = true
        for i = 2, 5 do
            if sums[i] ~= sums[1] or verdicts[i] ~= verdicts[1] then
                stable = false
            end
        end
        check(tag .. " verdict", verdicts[1] == want)
        check(tag .. " deterministic-x5", stable)
        emit("unit " .. tag .. " checksum " .. sums[1])
        return Gate.run(Boss11, { src1, src2 })
    end
    boss11_unit(F.boss11_act1.solution, F.boss11_act2.solution, true, "boss11-solution")
    local boss11_wet = boss11_unit(F.boss11_act1.wrong, F.boss11_act2.solution, false, "boss11-wet")
    check(
        "boss11-wet-first-fail",
        boss11_wet:find("test " .. F.boss11_act1.wrong_first_fail .. " FAIL", 1, true) ~= nil
    )
    local boss11_wrong = boss11_unit(F.boss11_act1.solution, F.boss11_act2.wrong, false, "boss11-wrong")
    check(
        "boss11-wrong-first-fail",
        boss11_wrong:find("test " .. F.boss11_act2.wrong_first_fail .. " FAIL", 1, true) ~= nil
    )

    -- Trusted-side adversarial probes: exact hook preservation, isolation,
    -- hostile objects, canonical order, audit limitations, invalid boundaries.
    do
        local Watch = require("watch9")
        local before, mask, count = debug.gethook()
        for _, source in ipairs({ "return true", "while true do end", "return (", 'error("fault")' }) do
            local result = Watch.run(source, "teardown", 1000)
            assert(result ~= nil)
            local after, amask, acount = debug.gethook()
            check("watch teardown " .. result.channel, before == after and mask == amask and count == acount)
        end
        local close_runaway = Watch.run(
            'local x <close> = setmetatable({}, {__close=function() while true do end end}) error("fault")',
            "closing",
            1000
        )
        assert(close_runaway ~= nil)
        local retired = Watch.run("error(coroutine.create(function() return true end))", "retired", 1000)
        assert(retired ~= nil)
        local cleaned = type(retired.cause) == "thread"
            and debug.gethook(retired.cause) == nil
            and coroutine.status(retired.cause) == "dead"
            and coroutine.close(retired.cause) == true
            and coroutine.close(retired.cause) == true
        check(
            "watch close work bounded",
            close_runaway.channel == "budget" and close_runaway.ended_by == "steps" and cleaned
        )
        local env = Gate.load_program(Boss9.acts[2], F.boss9_act2.solution)
        assert(env ~= nil)
        local run = env.Bell.run
        local cases = { { name = "z", source = "return true" }, { name = "a", source = "return nil, false" } }
        local forward = run(cases)
        local backward = run({ cases[2], cases[1] })
        check("bell insertion order", forward.text == backward.text and cases[1].name == "z")
        check("bell false cause", forward.text:find("a|expected|false|proven", 1, true) ~= nil)
        local audit = run({
            {
                name = "audit",
                source = "-- pcall in a comment\nlocal ok,err=pcall(function() return true end)\nreturn ok",
            },
        })
        check("bell conservative audit", audit.text == "audit|clean|-|unproven:1,2")
        local opaque = run({ { name = "opaque", source = "error({})" } })
        check("bell table without fields", opaque.text == "opaque|invariant|<table>|proven")
        local isolated = run({
            {
                name = "isolation",
                source = 'assert(os==nil) assert(debug==nil) assert(type(coroutine.create)=="function") return true',
            },
        })
        check("watch room isolation", isolated.entries[1].channel == "clean")
        local shared =
            run({ { name = "a", source = "table.stain=true" }, { name = "b", source = "assert(table.stain==nil)" } })
        check("watch libraries copied", shared.entries[2].channel == "clean" and rawget(table, "stain") == nil)
        for _, bad in ipairs({
            false,
            { [2] = { name = "hole", source = "" } },
            { { name = "bad", source = false } },
            { { name = "", source = "" } },
        }) do
            local value, err = run(bad)
            check("bell rejects bad cases", value == nil and type(err) == "string")
        end
        local many = {}
        for i = 1, 17 do
            many[i] = { name = "case" .. i, source = "" }
        end
        local value, err = run(many)
        check("bell case bound", value == nil and type(err) == "string")
        local a, e = Watch.run(string.rep(" ", 65537), "large", 1000)
        local b, f = Watch.run("", "", 1000)
        local c, g = Watch.run("", "steps", 100001)
        check(
            "watch refuses boundaries",
            a == nil and type(e) == "string" and b == nil and type(f) == "string" and c == nil and type(g) == "string"
        )
        -- Earlier boss builds execute under the Watchman's hook. Their
        -- complete original suites remain independently gated above and in
        -- the playthrough; here the Bell runs their module construction.
        for i = 1, 8 do
            local second = i == 1 and "boss_act2" or "boss" .. i .. "_act2"
            local report = run({ { name = "domain" .. i, source = F[second].solution .. "\nreturn true" } })
            check("bell earlier boss " .. i, report.entries[1].channel == "clean")
        end
        local sentinel = function() end
        debug.sethook(sentinel, "", 1000000)
        Watch.run("while true do end", "outer-hook", 1000)
        local kept, kept_mask, kept_count = debug.gethook()
        debug.sethook()
        check("watch enclosing hook preserved", kept == sentinel and kept_mask == "" and kept_count == 1000000)
    end

    -- ---- unit: the save round-trips, byte for byte ----
    do
        local st = Save.fresh()
        st.seen_arrival = true
        st.motion_chosen = true
        st.sealed.d1l1 = true
        st.drafts.d1l1 = F.d1l1.solution
        st.settings.motion = "reduced"
        local bytes1 = Save.serialize(st)
        local back, err = Save.parse(bytes1)
        check("save parses", back ~= nil)
        local bytes2 = back and Save.serialize(back) or ""
        check("save round-trip identical", bytes1 == bytes2)
        local corrupt = bytes1:sub(1, 40) .. "X" .. bytes1:sub(42)
        local bad = Save.parse(corrupt)
        check("save corruption refused", bad == nil)
        local future = Save.fresh()
        future.version = 2
        check("save version refused", Save.parse(Save.serialize(future)) == nil)
        emit("unit save checksum " .. Gate.checksum(bytes1))
    end

    -- ---- unit: the photosafety law, measured on the shipped curves ----
    do
        local names = {}
        for name in pairs(Effects.effects) do
            names[#names + 1] = name
        end
        table.sort(names)
        for _, name in ipairs(names) do
            local def = Effects.effects[name]
            local window = math.max(def.duration_ms or 10000, 1000)
            local rate = Effects.flashes_per_second(def, window, 120)
            check("flash " .. name, rate <= Effects.FLASH_PER_SECOND_MAX)
            emit(("unit flash %s %.3f"):format(name, rate))
        end
    end

    -- ---- the playthrough ----
    local Mock = platform_factory
    local platform = Mock.new()
    local App = require("app")
    local app = App.new(platform)

    local function click(x, y)
        app:event({ type = "click", x = x, y = y })
        app:render()
        app:update(16)
    end
    local function set_buffer(idx, source)
        local buf = app.editor.buffers[idx]
        buf.lines = {}
        for line in (source .. "\n"):gmatch("(.-)\n") do
            buf.lines[#buf.lines + 1] = line
        end
        if #buf.lines == 0 then
            buf.lines[1] = ""
        end
        buf.row, buf.col, buf.scroll = 1, 0, 0
    end

    check("boot screen", app.screen == "motion")
    app:render()
    click(500, 493) -- Motion: full
    check("title reached", app.screen == "title")
    click(640, 694) -- Begin the Journey
    check("arrival reached", app.screen == "arrival")
    for _ = 1, 4 do
        click(1080, 717)
    end -- the Keeper's four pages
    check("hub reached", app.screen == "hub")
    click(700, 475) -- the district door, still shut
    check("g1 door closed early", app.screen == "hub")

    -- Domain 4's board is present from the start, and locked:
    -- its rows name the reason and do not open.
    click(170, 570) -- the Keeper of Mirrors' tab
    check("domain 4 board", app.hub_domain == 4)
    click(700, 171) -- a locked commission row: nothing opens
    check("domain 4 locked early", app.screen == "hub")
    click(207, 570) -- the Ferryman's tab
    check("domain 5 board", app.hub_domain == 5)
    click(700, 171) -- a locked commission row: nothing opens
    check("domain 5 locked early", app.screen == "hub")
    click(244, 570) -- the Ferryman's second tab
    check("domain 6 board", app.hub_domain == 6)
    click(281, 570) -- the Weaver's tab
    check("domain 7 board", app.hub_domain == 7)
    click(700, 171) -- a locked commission row: nothing opens
    check("domain 6 locked early", app.screen == "hub")
    click(59, 570) -- back to the first tab
    check("domain 1 board again", app.hub_domain == 1)

    -- The guest book before the seal: present, and honestly closed.
    click(650, 543) -- The Guest Book
    check("guestbook closed before the seal", app.screen == "guestbook" and app.guest_book.state == "closed")
    click(640, 602) -- back to the hall
    check("hub after guestbook", app.screen == "hub")

    local function play_level(level, board_y, solution, demo_cards)
        click(700, board_y) -- the commission board
        check(level.id .. " commission", app.screen == "commission")
        click(1080, 717) -- the brief
        check(level.id .. " demo", app.screen == "demo")
        for _ = 1, demo_cards do
            click(640, 604)
        end
        check(level.id .. " editor", app.screen == "editor")
        set_buffer(1, solution)
        click(1045, 82) -- Run the Gate
        check(level.id .. " gate pass", app.screen == "gate" and app.gate_view.passed)
        check(level.id .. " sealed", app.state.sealed[level.id] == true)
        click(640, 714) -- back to the hall
        check(level.id .. " hub again", app.screen == "hub")
    end

    play_level(level_by_id.d1l1, 171, F.d1l1.solution, 3)
    play_level(level_by_id.d1l2, 247, F.d1l2.solution, 2)
    play_level(level_by_id.d1l3, 323, F.d1l3.solution, 2)

    -- Practice at the yard: a wrong program, a backlash, a repair.
    click(700, 171)
    click(1080, 717)
    for _ = 1, 3 do
        click(640, 604)
    end
    check("practice editor", app.screen == "editor")
    -- The input path itself: type, correct, type.
    app:event({ type = "text", text = "ab" })
    app:event({ type = "key", key = "backspace" })
    app:event({ type = "text", text = "c" })
    check("typing path", app.editor.buffers[1].lines[1]:sub(1, 2) == "ac")
    set_buffer(1, F.d1l1.wrong)
    click(1045, 82)
    check("practice gate fails", app.screen == "gate" and not app.gate_view.passed)
    check("practice first fail named", app.gate_view.fail_id == F.d1l1.wrong_first_fail)
    click(430, 714) -- Hear the Keeper
    check("backlash reached", app.screen == "backlash")
    click(430, 646) -- Return to the Writing Surface
    check(
        "backlash keeps the draft",
        app.screen == "editor" and table.concat(app.editor.buffers[1].lines, "\n"):find("value ~= nil", 1, true) ~= nil
    )
    set_buffer(1, F.d1l1.solution)
    click(1045, 82)
    check("practice repair passes", app.screen == "gate" and app.gate_view.passed)
    click(640, 714)
    check("hub after practice", app.screen == "hub")

    -- The boss.
    click(700, 399)
    check("boss commission", app.screen == "commission")
    click(1080, 717)
    for _ = 1, 1 do
        click(640, 604)
    end
    check("boss editor", app.screen == "editor")
    set_buffer(1, F.boss_act1.solution)
    click(727, 84) -- Act II tab
    set_buffer(2, F.boss_act2.solution)
    click(1045, 82)
    check("boss gate pass", app.screen == "gate" and app.gate_view.passed)
    check("boss sealed", app.state.boss_done == true)
    click(640, 714) -- See the Seal
    check("completion reached", app.screen == "completion")
    click(480, 664) -- The Chronicle
    check("chronicle reached", app.screen == "chronicle")
    click(640, 658) -- back to the hall
    check("hub after boss", app.screen == "hub")

    -- The leaf works in the world: the guest book is kept by the
    -- player's own sealed ledger program.
    click(650, 543) -- The Guest Book
    check("guestbook open after the seal", app.screen == "guestbook" and app.guest_book.state == "open")
    click(360, 493) -- Ada
    check(
        "guestbook finds Ada",
        app.guest_book.result ~= nil and app.guest_book.result.found and app.guest_book.result.attrs.seat == 4
    )
    click(744, 493) -- Cy
    check(
        "guestbook keeps a chosen false",
        app.guest_book.result ~= nil and app.guest_book.result.found and app.guest_book.result.attrs.lamp == false
    )
    click(936, 493) -- The Hollow Guest — the absent name
    check(
        "guestbook receives absence",
        app.guest_book.result ~= nil and not app.guest_book.result.found and type(app.guest_book.result.err) == "string"
    )
    click(640, 602) -- back to the hall
    check("hub after kept book", app.screen == "hub")

    -- A later hand overwrites the sealed draft: the book refuses
    -- honestly, and nothing crashes.
    app.state.drafts["d1boss-act2"] = "this is not lua at all (("
    app:persist()
    click(650, 543)
    check("guestbook broken draft refused", app.screen == "guestbook" and app.guest_book.state == "broken")
    click(640, 602)
    app.state.drafts["d1boss-act2"] = F.boss_act2.solution
    app:persist()

    -- Domain 2: the Registrar's board. The inn desk before the
    -- second seal: present, and honestly closed.
    click(752, 543) -- The Inn Desk
    check("inndesk closed before the seal", app.screen == "inndesk" and app.inn_desk.state == "closed")
    click(640, 602) -- back to the hall
    check("hub after inndesk", app.screen == "hub")
    click(96, 570) -- the Registrar's tab
    check("domain 2 board", app.hub_domain == 2)

    play_level(level_by_id.d2l1, 171, F.d2l1.solution, 2)
    play_level(level_by_id.d2l2, 247, F.d2l2.solution, 2)
    play_level(level_by_id.d2l3, 323, F.d2l3.solution, 3)

    -- The second boss.
    click(700, 399)
    check("boss2 commission", app.screen == "commission")
    click(1080, 717)
    for _ = 1, 2 do
        click(640, 604)
    end
    check("boss2 editor", app.screen == "editor")
    set_buffer(1, F.boss2_act1.solution)
    click(727, 84) -- Act II tab
    set_buffer(2, F.boss2_act2.solution)
    click(1045, 82)
    check("boss2 gate pass", app.screen == "gate" and app.gate_view.passed)
    check("boss2 sealed", app.state.sealed.d2boss == true)
    click(640, 714) -- See the Seal
    check("completion2 reached", app.screen == "completion")
    click(480, 664) -- The Chronicle
    check("chronicle2 reached", app.screen == "chronicle")
    click(640, 658) -- back to the hall
    check("hub after boss2", app.screen == "hub")

    -- The second leaf works in the world: the inn desk is kept by
    -- the player's own sealed allocation library.
    click(752, 543) -- The Inn Desk
    check("inndesk open after the seal", app.screen == "inndesk" and app.inn_desk.state == "open")
    click(360, 493) -- Ada
    check(
        "inndesk lets Ada room 1",
        app.inn_desk.result ~= nil and app.inn_desk.result.kind == "let" and app.inn_desk.result.room == 1
    )
    click(552, 493) -- Wren
    check(
        "inndesk lets Wren room 2",
        app.inn_desk.result ~= nil and app.inn_desk.result.kind == "let" and app.inn_desk.result.room == 2
    )
    click(744, 493) -- Cy
    check(
        "inndesk lets Cy room 3",
        app.inn_desk.result ~= nil and app.inn_desk.result.kind == "let" and app.inn_desk.result.room == 3
    )
    click(936, 493) -- The Late Traveller — the house is full
    check("inndesk keeps the count at full", app.inn_desk.result ~= nil and app.inn_desk.result.kind == "full")
    click(360, 493) -- Ada gives the room back
    check("inndesk release", app.inn_desk.result ~= nil and app.inn_desk.result.kind == "given_back")
    click(640, 602) -- back to the hall
    check("hub after kept desk", app.screen == "hub")

    -- A later hand overwrites the sealed draft: the desk refuses
    -- honestly, and nothing crashes.
    app.state.drafts["d2boss-act2"] = "Inn = {}"
    app:persist()
    click(752, 543)
    check("inndesk broken draft refused", app.screen == "inndesk" and app.inn_desk.state == "broken")
    click(640, 602)
    app.state.drafts["d2boss-act2"] = F.boss2_act2.solution
    app:persist()

    -- The mirror room before the fourth seal: present, and
    -- honestly closed.
    click(184, 535) -- The Mirror Room
    check("mirrorroom closed before the seal", app.screen == "mirrorroom" and app.mirror_room.state == "closed")
    click(640, 602) -- back to the hall
    check("hub after mirrorroom", app.screen == "hub")

    -- The letter box before the third seal: present, and
    -- honestly closed.
    -- The ferry before the fifth seal: present, and
    -- honestly closed.
    click(854, 543) -- The Ferry (the board's station row)
    check("ferry closed before the seal", app.screen == "ferry" and app.ferry.state == "closed")
    click(640, 602) -- back to the hall
    check("hub after ferry", app.screen == "hub")

    -- The timetable before the sixth seal: present, and
    -- honestly closed.
    click(956, 543) -- The Timetable (the board's station row)
    check("timetable closed before the seal", app.screen == "timetable" and app.timetable.state == "closed")
    click(640, 602) -- back to the hall
    check("hub after timetable", app.screen == "hub")

    -- The customs house before the seventh seal: present,
    -- and honestly closed.
    click(1058, 543) -- The Customs House (the board's station row)
    check("customs closed before the seal", app.screen == "customs" and app.customs.state == "closed")
    click(640, 602) -- back to the hall
    check("hub after customs", app.screen == "hub")

    -- The key room before the eighth seal: present, and
    -- honestly closed.
    click(1160, 543) -- The Key Room (the board's station row)
    check("keyroom closed before the seal", app.screen == "keyroom" and app.key_room.state == "closed")
    click(640, 602) -- back to the hall
    check("hub after keyroom", app.screen == "hub")

    click(90, 535) -- The Letter Box
    check("letterbox closed before the seal", app.screen == "letterbox" and app.letter_box.state == "closed")
    click(640, 602) -- back to the hall
    check("hub after letterbox", app.screen == "hub")

    -- Domain 3: the Keeper's second board.
    click(133, 570) -- the third tab
    check("domain 3 board", app.hub_domain == 3)

    play_level(level_by_id.d3l1, 171, F.d3l1.solution, 2)
    play_level(level_by_id.d3l2, 247, F.d3l2.solution, 3)
    play_level(level_by_id.d3l3, 323, F.d3l3.solution, 2)

    -- The third boss.
    click(700, 399)
    check("boss3 commission", app.screen == "commission")
    click(1080, 717)
    for _ = 1, 2 do
        click(640, 604)
    end
    check("boss3 editor", app.screen == "editor")
    set_buffer(1, F.boss3_act1.solution)
    click(727, 84) -- Act II tab
    set_buffer(2, F.boss3_act2.solution)
    click(1045, 82)
    check("boss3 gate pass", app.screen == "gate" and app.gate_view.passed)
    check("boss3 sealed", app.state.sealed.d3boss == true)
    click(640, 714) -- See the Seal
    check("completion3 reached", app.screen == "completion")
    click(480, 664) -- The Chronicle
    check("chronicle3 reached", app.screen == "chronicle")
    click(640, 658) -- back to the hall
    check("hub after boss3", app.screen == "hub")

    -- The third leaf works in the world: the letter box is
    -- kept by the player's own sealed subscription library.
    click(90, 535) -- The Letter Box
    check("letterbox open after the seal", app.screen == "letterbox" and app.letter_box.state == "open")
    click(360, 493) -- Ada lets the bell-rope go; the bell rings
    check(
        "letterbox Ada off, others heard",
        app.letter_box.heard.Ada == 0 and app.letter_box.heard.Wren == 1 and app.letter_box.heard.Cy == 1
    )
    click(360, 493) -- Ada takes the rope up again; the bell rings
    check(
        "letterbox Ada back on",
        app.letter_box.heard.Ada == 1 and app.letter_box.heard.Wren == 2 and app.letter_box.heard.Cy == 2
    )
    click(552, 493) -- Wren lets go; the bell rings
    check(
        "letterbox counts keep apart",
        app.letter_box.heard.Ada == 2 and app.letter_box.heard.Wren == 2 and app.letter_box.heard.Cy == 3
    )
    click(640, 602) -- back to the hall
    check("hub after kept box", app.screen == "hub")

    -- A later hand overwrites the sealed draft: the box
    -- refuses honestly, and nothing crashes.
    app.state.drafts["d3boss-act2"] = "Letters = {}"
    app:persist()
    click(90, 535)
    check("letterbox broken draft refused", app.screen == "letterbox" and app.letter_box.state == "broken")
    click(640, 602)
    app.state.drafts["d3boss-act2"] = F.boss3_act2.solution
    app:persist()

    -- Domain 4: the Keeper of Mirrors' board.
    click(170, 570) -- the fourth tab
    check("domain 4 board open", app.hub_domain == 4)

    play_level(level_by_id.d4l1, 171, F.d4l1.solution, 3)
    play_level(level_by_id.d4l2, 247, F.d4l2.solution, 3)
    play_level(level_by_id.d4l3, 323, F.d4l3.solution, 2)

    -- The fourth boss.
    click(700, 399)
    check("boss4 commission", app.screen == "commission")
    click(1080, 717)
    for _ = 1, 2 do
        click(640, 604)
    end
    check("boss4 editor", app.screen == "editor")
    set_buffer(1, F.boss4_act1.solution)
    click(727, 84) -- Act II tab
    set_buffer(2, F.boss4_act2.solution)
    click(1045, 82)
    check("boss4 gate pass", app.screen == "gate" and app.gate_view.passed)
    check("boss4 sealed", app.state.sealed.d4boss == true)
    click(640, 714) -- See the Seal
    check("completion4 reached", app.screen == "completion")
    click(480, 664) -- The Chronicle
    check("chronicle4 reached", app.screen == "chronicle")
    click(640, 658) -- back to the hall
    check("hub after boss4", app.screen == "hub")

    -- The fourth leaf works in the world: the mirror room is
    -- kept by the player's own sealed class system.
    click(184, 535) -- The Mirror Room
    check("mirrorroom open after the seal", app.screen == "mirrorroom" and app.mirror_room.state == "open")
    click(360, 493) -- Pip is touched; the count is Pip's own
    check(
        "mirrorroom Pip touched alone",
        app.mirror_room.creatures.Pip.touched == 1
            and app.mirror_room.creatures.Moss.touched == 0
            and app.mirror_room.creatures.Vex.touched == 0
    )
    click(744, 493) -- Vex is touched; Pip's count does not move
    check(
        "mirrorroom counts keep apart",
        app.mirror_room.creatures.Pip.touched == 1
            and app.mirror_room.creatures.Moss.touched == 0
            and app.mirror_room.creatures.Vex.touched == 1
    )
    click(640, 602) -- back to the hall
    check("hub after kept room", app.screen == "hub")

    -- A later hand overwrites the sealed draft: the room
    -- refuses honestly, and nothing crashes.
    app.state.drafts["d4boss-act2"] = "Mirror = {}"
    app:persist()
    click(184, 535)
    check("mirrorroom broken draft refused", app.screen == "mirrorroom" and app.mirror_room.state == "broken")
    click(640, 602)
    app.state.drafts["d4boss-act2"] = F.boss4_act2.solution
    app:persist()

    -- Domain 5: the Ferryman's board.
    click(207, 570) -- the fifth tab
    check("domain 5 board open", app.hub_domain == 5)

    play_level(level_by_id.d5l1, 171, F.d5l1.solution, 3)
    play_level(level_by_id.d5l2, 247, F.d5l2.solution, 3)
    play_level(level_by_id.d5l3, 323, F.d5l3.solution, 2)

    -- The fifth boss.
    click(700, 399)
    check("boss5 commission", app.screen == "commission")
    click(1080, 717)
    for _ = 1, 2 do
        click(640, 604)
    end
    check("boss5 editor", app.screen == "editor")
    set_buffer(1, F.boss5_act1.solution)
    click(727, 84) -- Act II tab
    set_buffer(2, F.boss5_act2.solution)
    click(1045, 82)
    check("boss5 gate pass", app.screen == "gate" and app.gate_view.passed)
    check("boss5 sealed", app.state.sealed.d5boss == true)
    click(640, 714) -- See the Seal
    check("completion5 reached", app.screen == "completion")
    click(480, 664) -- The Chronicle
    check("chronicle5 reached", app.screen == "chronicle")
    click(640, 658) -- back to the hall
    check("hub after boss5", app.screen == "hub")

    -- The fifth leaf works in the world: the ferry is kept by
    -- the player's own sealed iteration toolkit.
    click(854, 543) -- The Ferry
    check("ferry open after the seal", app.screen == "ferry" and app.ferry.state == "open")
    check(
        "ferry crossing woven by the toolkit",
        app.ferry.order ~= nil
            and table.concat(app.ferry.order, ",") == "Ada,Lamp,Wren,Rope,Cy"
            and app.ferry.bound == 128
    )
    click(330, 493) -- Ada crosses
    check(
        "ferry Ada crossed alone",
        app.ferry.crossed.Ada == 1 and app.ferry.crossed.Lamp == 0 and app.ferry.crossed.Wren == 0
    )
    click(486, 493) -- the Lamp crosses; Ada's count does not move
    check(
        "ferry crossings keep apart",
        app.ferry.crossed.Ada == 1 and app.ferry.crossed.Lamp == 1 and app.ferry.crossed.Cy == 0
    )
    click(640, 602) -- back to the hall
    check("hub after kept ferry", app.screen == "hub")

    -- A later hand overwrites the sealed draft: the ferry
    -- refuses honestly, and nothing crashes.
    app.state.drafts["d5boss-act2"] = "Toolkit = {}"
    app:persist()
    click(854, 543)
    check("ferry broken draft refused", app.screen == "ferry" and app.ferry.state == "broken")
    click(640, 602)
    app.state.drafts["d5boss-act2"] = F.boss5_act2.solution
    app:persist()

    -- Domain 6: the Ferryman's second board.
    click(244, 570) -- the sixth tab
    check("domain 6 board open", app.hub_domain == 6)

    play_level(level_by_id.d6l1, 171, F.d6l1.solution, 2)
    play_level(level_by_id.d6l2, 247, F.d6l2.solution, 3)
    play_level(level_by_id.d6l3, 323, F.d6l3.solution, 2)

    -- The sixth boss.
    click(700, 399)
    check("boss6 commission", app.screen == "commission")
    click(1080, 717)
    for _ = 1, 2 do
        click(640, 604)
    end
    check("boss6 editor", app.screen == "editor")
    set_buffer(1, F.boss6_act1.solution)
    click(727, 84) -- Act II tab
    set_buffer(2, F.boss6_act2.solution)
    click(1045, 82)
    check("boss6 gate pass", app.screen == "gate" and app.gate_view.passed)
    check("boss6 sealed", app.state.sealed.d6boss == true)
    click(640, 714) -- See the Seal
    check("completion6 reached", app.screen == "completion")
    click(480, 664) -- The Chronicle
    check("chronicle6 reached", app.screen == "chronicle")
    click(640, 658) -- back to the hall
    check("hub after boss6", app.screen == "hub")

    -- The sixth leaf works in the world: the timetable board
    -- is kept by the player's own sealed scheduler.
    click(956, 543) -- The Timetable
    check("timetable open after the seal", app.screen == "timetable" and app.timetable.state == "open")
    check(
        "timetable ledger honest at rest",
        app.timetable.tt:ledger() == "producer:suspended,transform:suspended,sink:suspended"
    )
    click(486, 571) -- cancel transform
    check(
        "timetable cancel cleans up once",
        app.timetable.tt:cleanups("transform") == 1 and app.timetable.tt:status("transform") == "cancelled"
    )
    click(486, 571) -- cancel transform again: refused, unmoved
    check("timetable second cancel refused", app.timetable.tt:cleanups("transform") == 1)
    click(824, 571) -- run the timetable
    check(
        "timetable ran the rotation",
        app.timetable.trace == "producer:rope,sink:stored,producer:lamp"
            and app.timetable.tt:ledger() == "producer:dead,transform:cancelled,sink:dead"
    )
    click(640, 602) -- back to the hall
    check("hub after kept timetable", app.screen == "hub")

    -- A later hand overwrites the sealed draft: the board
    -- refuses honestly, and nothing crashes.
    app.state.drafts["d6boss-act2"] = "Timetable = {}"
    app:persist()
    click(956, 543)
    check("timetable broken draft refused", app.screen == "timetable" and app.timetable.state == "broken")
    click(640, 602)
    app.state.drafts["d6boss-act2"] = F.boss6_act2.solution
    app:persist()

    -- Domain 7: the Weaver's board.
    click(281, 570) -- the seventh tab
    check("domain 7 board open", app.hub_domain == 7)

    play_level(level_by_id.d7l1, 171, F.d7l1.solution, 2)
    play_level(level_by_id.d7l2, 247, F.d7l2.solution, 2)
    play_level(level_by_id.d7l3, 323, F.d7l3.solution, 2)

    -- The seventh boss.
    click(700, 399)
    check("boss7 commission", app.screen == "commission")
    click(1080, 717)
    for _ = 1, 2 do
        click(640, 604)
    end
    check("boss7 editor", app.screen == "editor")
    set_buffer(1, F.boss7_act1.solution)
    click(727, 84) -- Act II tab
    set_buffer(2, F.boss7_act2.solution)
    click(1045, 82)
    check("boss7 gate pass", app.screen == "gate" and app.gate_view.passed)
    check("boss7 sealed", app.state.sealed.d7boss == true)
    click(640, 714) -- See the Seal
    check("completion7 reached", app.screen == "completion")
    click(480, 664) -- The Chronicle
    check("chronicle7 reached", app.screen == "chronicle")
    click(640, 658) -- back to the hall
    check("hub after boss7", app.screen == "hub")

    -- The seventh leaf works in the world: the customs house
    -- is kept by the player's own sealed Loom.
    click(1058, 543) -- The Customs House
    check("customs open after the seal", app.screen == "customs" and app.customs.state == "open")
    click(374, 553) -- waybill № 0042: in order
    check("customs first sample inspected", app.customs.picked == 1)
    click(622, 553) -- waybill № 0017: the note is struck
    check("customs second sample inspected", app.customs.picked == 2)
    click(870, 553) -- waybill № 0023: refused at the weight
    check("customs third sample inspected", app.customs.picked == 3)
    click(640, 602) -- back to the hall
    check("hub after kept customs", app.screen == "hub")

    -- A later hand overwrites the sealed draft: the house
    -- refuses honestly, and nothing crashes.
    app.state.drafts["d7boss-act2"] = "Loom = {}"
    app:persist()
    click(1058, 543)
    check("customs broken draft refused", app.screen == "customs" and app.customs.state == "broken")
    click(640, 602)
    app.state.drafts["d7boss-act2"] = F.boss7_act2.solution
    app:persist()

    -- Domain 8: the Registrar's second board.
    click(318, 570) -- the eighth tab
    check("domain 8 board open", app.hub_domain == 8)

    play_level(level_by_id.d8l1, 171, F.d8l1.solution, 2)
    play_level(level_by_id.d8l2, 247, F.d8l2.solution, 2)
    play_level(level_by_id.d8l3, 323, F.d8l3.solution, 2)

    -- The eighth boss.
    click(700, 399)
    check("boss8 commission", app.screen == "commission")
    click(1080, 717)
    for _ = 1, 2 do
        click(640, 604)
    end
    check("boss8 editor", app.screen == "editor")
    set_buffer(1, F.boss8_act1.solution)
    click(727, 84) -- Act II tab
    set_buffer(2, F.boss8_act2.solution)
    click(1045, 82)
    check("boss8 gate pass", app.screen == "gate" and app.gate_view.passed)
    check("boss8 sealed", app.state.sealed.d8boss == true)
    click(640, 714) -- See the Seal
    check("completion8 reached", app.screen == "completion")
    click(480, 664) -- The Chronicle
    check("chronicle8 reached", app.screen == "chronicle")
    click(640, 658) -- back to the hall
    check("hub after boss8", app.screen == "hub")

    -- The eighth leaf works in the world: the key room is
    -- kept by the player's own sealed Host.
    click(1160, 543) -- The Key Room
    check("keyroom open after the seal", app.screen == "keyroom" and app.key_room.state == "open")
    click(374, 553) -- Marlowe: at work in its room
    check("keyroom first sample inspected", app.key_room.picked == 1)
    click(622, 553) -- Vesper: refused at the door
    check("keyroom second sample inspected", app.key_room.picked == 2)
    click(870, 553) -- Ilex: departed, nothing remains
    check("keyroom third sample inspected", app.key_room.picked == 3)
    click(640, 602) -- back to the hall
    check("hub after kept keyroom", app.screen == "hub")

    -- A later hand overwrites the sealed draft: the room
    -- refuses honestly, and nothing crashes.
    app.state.drafts["d8boss-act2"] = "Host = {}"
    app:persist()
    click(1160, 543)
    check("keyroom broken draft refused", app.screen == "keyroom" and app.key_room.state == "broken")
    click(640, 602)
    app.state.drafts["d8boss-act2"] = F.boss8_act2.solution
    app:persist()

    -- Domain 9 is a branch from Domains 3 and 6, not a ninth linear lock.
    check("domain9 prerequisites open", app:domain_open(9))
    app.state.sealed.d3boss = nil
    check("domain9 missing prerequisite refuses", not app:domain_open(9))
    app.state.sealed.d3boss = true
    app.state.sealed.d6boss = nil
    check("domain9 second prerequisite refuses", not app:domain_open(9))
    app.state.sealed.d6boss = true
    click(278, 535) -- The Bell Tower (moved up for the eleventh tab)
    check("bell closed before seal", app.screen == "bell" and app.bell.state == "closed")
    click(640, 602)
    click(59, 611)
    check("domain9 board open", app.hub_domain == 9)
    play_level(level_by_id.d9l1, 171, F.d9l1.solution, 2)
    play_level(level_by_id.d9l2, 247, F.d9l2.solution, 2)
    play_level(level_by_id.d9l3, 323, F.d9l3.solution, 2)
    click(700, 399)
    check("boss9 commission", app.screen == "commission")
    click(1080, 717)
    for _ = 1, 2 do
        click(640, 604)
    end
    check("boss9 editor", app.screen == "editor")
    set_buffer(1, F.boss9_act1.solution)
    click(727, 84)
    set_buffer(2, F.boss9_act2.solution)
    click(1045, 82)
    check("boss9 gate pass", app.screen == "gate" and app.gate_view.passed)
    check("boss9 sealed", app.state.sealed.d9boss == true)
    click(640, 714)
    check("completion9 reached", app.screen == "completion")
    click(480, 664)
    check("chronicle9 reached", app.screen == "chronicle")
    click(386, 678)
    check("chronicle later page", app.chronicle_page == 2)
    click(640, 658)
    click(278, 535) -- The Bell Tower (moved up for the eleventh tab)
    check("bell open after seal", app.screen == "bell" and app.bell.state == "open")
    local reports =
        { "lamp|clean|-|proven", "gear|invariant|invariant@gear: broken|proven", "keeper|clean|-|unproven:1" }
    for i = 1, 3 do
        click(374 + (i - 1) * 248, 553)
        check("bell field sample " .. i, app.bell.picked == i and app.bell.report == reports[i])
    end
    click(640, 602)
    app.state.drafts["d9boss-act2"] = "Bell = {}"
    app:persist()
    click(278, 535) -- The Bell Tower (moved up for the eleventh tab)
    check("bell broken draft refused", app.bell.state == "broken" and app.state.sealed.d9boss)
    click(640, 602)
    app.state.drafts["d9boss-act2"] = F.boss9_act2.solution
    app:persist()
    click(446, 543)
    check("codex ninth leaf", app.screen == "codex" and app.state.sealed.d9boss)
    click(954, 189)
    check("codex ninth tab", app.codex_leaf == 9)
    click(640, 602)

    -- Domain 10 follows the ninth seal down the same road.
    check("domain10 opens after ninth seal", app:domain_open(10))
    click(206, 611) -- The Dry Store, before the seal
    check("store closed before seal", app.screen == "store" and app.store.state == "closed")
    click(640, 602)
    click(101, 611) -- the Registrar's tab
    check("domain10 board open", app.hub_domain == 10)
    play_level(level_by_id.d10l1, 171, F.d10l1.solution, 2)
    play_level(level_by_id.d10l2, 247, F.d10l2.solution, 2)
    play_level(level_by_id.d10l3, 323, F.d10l3.solution, 2)
    click(700, 399)
    check("boss10 commission", app.screen == "commission")
    click(1080, 717)
    for _ = 1, 2 do
        click(640, 604)
    end
    check("boss10 editor", app.screen == "editor")
    set_buffer(1, F.boss10_act1.solution)
    click(727, 84)
    set_buffer(2, F.boss10_act2.solution)
    click(1045, 82)
    check("boss10 gate pass", app.screen == "gate" and app.gate_view.passed)
    check("boss10 sealed", app.state.sealed.d10boss == true)
    click(640, 714)
    check("completion10 reached", app.screen == "completion")
    click(480, 664)
    check("chronicle10 reached", app.screen == "chronicle")
    click(640, 658)
    click(206, 611)
    check("store open after seal", app.screen == "store" and app.store.state == "open")
    local store_reports = { "Ama|3|0", "Bryn|2|5", "refused" }
    for i = 1, 3 do
        click(374 + (i - 1) * 248, 553)
        check("store field sample " .. i, app.store.picked == i and app.store.report == store_reports[i])
    end
    click(640, 602)
    app.state.drafts["d10boss-act2"] = "Ledger = {}"
    app:persist()
    click(206, 611)
    check("store broken draft refused", app.store.state == "broken" and app.state.sealed.d10boss)
    click(640, 602)
    app.state.drafts["d10boss-act2"] = F.boss10_act2.solution
    app:persist()
    click(446, 543)
    check("codex tenth leaf", app.screen == "codex" and app.state.sealed.d10boss)
    click(958, 189)
    check("codex tenth tab", app.codex_leaf == 10)
    click(640, 602)

    -- The district door stands open now: the Yard (Track 1, Games).
    check("g1 district door open", app:domain_open("g1"))
    click(700, 475) -- the district door
    check("g1 district reached", app.screen == "district")
    click(475, 543) -- The Engine, cold
    check("engine closed before seal", app.screen == "engine" and app.engine.state == "closed")
    click(640, 602) -- back to the Yard
    check("district after cold engine", app.screen == "district")

    local function play_track_level(level, board_y, solution, demo_cards)
        click(700, board_y) -- the district board
        check(level.id .. " commission", app.screen == "commission")
        click(1080, 717) -- the brief
        check(level.id .. " demo", app.screen == "demo")
        for _ = 1, demo_cards do
            click(640, 604)
        end
        check(level.id .. " editor", app.screen == "editor")
        set_buffer(1, solution)
        click(1045, 82) -- Run the Gate
        check(level.id .. " gate pass", app.screen == "gate" and app.gate_view.passed)
        check(level.id .. " sealed", app.state.sealed[level.id] == true)
        click(640, 714) -- back to the hall
        check(level.id .. " hub again", app.screen == "hub")
        click(700, 475) -- the district door
        check(level.id .. " district again", app.screen == "district")
    end

    play_track_level(level_by_id.g1l1, 171, F.g1l1.solution, 2)
    play_track_level(level_by_id.g1l2, 247, F.g1l2.solution, 2)
    play_track_level(level_by_id.g1l3, 323, F.g1l3.solution, 2)

    click(700, 399) -- the boss of the Yard
    check("g1boss commission", app.screen == "commission")
    click(1080, 717)
    for _ = 1, 2 do
        click(640, 604)
    end
    check("g1boss editor", app.screen == "editor")
    set_buffer(1, F.bossg1_act1.solution)
    click(727, 84) -- Act II
    set_buffer(2, F.bossg1_act2.solution)
    click(1045, 82)
    check("g1boss gate pass", app.screen == "gate" and app.gate_view.passed)
    check("g1boss sealed", app.state.sealed.g1boss == true)
    click(640, 714) -- See the Seal
    check("g1 completion reached", app.screen == "completion")
    click(480, 664) -- The Chronicle
    check("g1 chronicle reached", app.screen == "chronicle")
    click(640, 658) -- back to the hall
    check("hub after g1boss", app.screen == "hub")
    click(700, 475)
    check("district after g1boss", app.screen == "district")

    -- The Engine works in the Yard, dealt by the player's own core.
    click(475, 543) -- The Engine
    check("engine open after seal", app.screen == "engine" and app.engine.state == "open")
    local settle_lines = {
        "settle steps=4 dropped_ms=0 log=4",
        "settle steps=13 dropped_ms=0 log=4",
        "settle steps=4 dropped_ms=0 log=11",
    }
    for i = 1, 3 do
        click(374 + (i - 1) * 248, 553)
        check("engine field sample " .. i, app.engine.picked == i and app.engine.report == settle_lines[i])
    end
    click(640, 602)
    check("district after engine", app.screen == "district")
    app.state.drafts["g1boss-act2"] = "Engine = {}"
    app:persist()
    click(475, 543)
    check("engine broken draft refused", app.screen == "engine" and app.engine.state == "broken")
    click(640, 602)
    app.state.drafts["g1boss-act2"] = F.bossg1_act2.solution
    app:persist()

    -- The district leaf: filled now that the boss has fallen.
    click(637, 543) -- The Leaf
    check("g1 leaf filled", app.screen == "gleaf" and app.state.sealed.g1boss)
    click(640, 602)
    check("district after leaf", app.screen == "district")
    click(799, 543) -- The Hall
    check("hub after district", app.screen == "hub")

    -- The Yard's seals are kept in the same single save file.
    local g1_saved = platform.read_save()
    local g1_parsed = g1_saved and Save.parse(g1_saved)
    check(
        "g1 save parses",
        g1_parsed ~= nil
            and g1_parsed.sealed.g1l1
            and g1_parsed.sealed.g1l2
            and g1_parsed.sealed.g1l3
            and g1_parsed.sealed.g1boss
            and g1_parsed.drafts["g1boss-act2"] == F.bossg1_act2.solution
    )

    -- Domain 11 follows the tenth seal down the same road, and
    -- the Region III seal leg stands up behind it: the law the
    -- curriculum states — the eighth boss and the tenth, plus
    -- any one more of Region III's four. The ninth's evidence
    -- is already on the table when the leg is first asked.
    check("region3 seal leg stands on the ninth", app:domain_open(12))
    check("domain11 opens after tenth seal", app:domain_open(11))
    click(290, 611) -- The Garden, before the seal
    check("garden closed before seal", app.screen == "garden" and app.garden.state == "closed")
    click(640, 602)
    click(143, 611) -- the Gardener's tab
    check("domain11 board open", app.hub_domain == 11)
    play_level(level_by_id.d11l1, 171, F.d11l1.solution, 2)
    play_level(level_by_id.d11l2, 247, F.d11l2.solution, 2)
    play_level(level_by_id.d11l3, 323, F.d11l3.solution, 2)
    click(700, 399)
    check("boss11 commission", app.screen == "commission")
    click(1080, 717)
    for _ = 1, 2 do
        click(640, 604)
    end
    check("boss11 editor", app.screen == "editor")
    set_buffer(1, F.boss11_act1.solution)
    click(727, 84)
    set_buffer(2, F.boss11_act2.solution)
    click(1045, 82)
    check("boss11 gate pass", app.screen == "gate" and app.gate_view.passed)
    check("boss11 sealed", app.state.sealed.d11boss == true)
    click(640, 714)
    check("completion11 reached", app.screen == "completion")
    click(480, 664)
    check("chronicle11 reached", app.screen == "chronicle")
    click(640, 658)
    click(290, 611)
    check("garden open after seal", app.screen == "garden" and app.garden.state == "open")
    local garden_reports = { "600|0|held", "5000|904|queue", "3000|0|held" }
    for i = 1, 3 do
        click(374 + (i - 1) * 248, 553)
        check("garden field sample " .. i, app.garden.picked == i and app.garden.report == garden_reports[i])
    end
    click(640, 602)
    app.state.drafts["d11boss-act2"] = "Measure = {}"
    app:persist()
    click(290, 611)
    check("garden broken draft refused", app.garden.state == "broken" and app.state.sealed.d11boss)
    click(640, 602)
    app.state.drafts["d11boss-act2"] = F.boss11_act2.solution
    app:persist()
    click(446, 543)
    check("codex eleventh leaf", app.screen == "codex" and app.state.sealed.d11boss)
    click(967, 189)
    check("codex eleventh tab", app.codex_leaf == 11)
    click(640, 602)

    -- The seal leg's planted controls: one condition removed at
    -- a time, the leg refuses; restored, it stands.
    app.state.sealed.d9boss = nil
    check("region3 seal leg stands on the eleventh", app:domain_open(12))
    app.state.sealed.d11boss = nil
    check("region3 seal leg refuses without a third", not app:domain_open(12))
    app.state.sealed.d11boss = true
    app.state.sealed.d8boss = nil
    check("region3 seal leg refuses without the eighth", not app:domain_open(12))
    app.state.sealed.d8boss = true
    app.state.sealed.d10boss = nil
    check("region3 seal leg refuses without the tenth", not app:domain_open(12))
    app.state.sealed.d10boss = true
    check("region3 seal leg restored", app:domain_open(12))

    -- The chronicle survives a restart, in the same single file.
    local saved = platform.read_save()
    check("save exists", type(saved) == "string")
    local parsed = saved and Save.parse(saved)
    check(
        "save parses after play",
        parsed ~= nil
            and parsed.boss_done == true
            and parsed.sealed.d1l1
            and parsed.sealed.d1l2
            and parsed.sealed.d1l3
            and parsed.sealed.d2l1
            and parsed.sealed.d2l2
            and parsed.sealed.d2l3
            and parsed.sealed.d2boss
            and parsed.sealed.d3l1
            and parsed.sealed.d3l2
            and parsed.sealed.d3l3
            and parsed.sealed.d3boss
            and parsed.sealed.d4l1
            and parsed.sealed.d4l2
            and parsed.sealed.d4l3
            and parsed.sealed.d4boss
            and parsed.sealed.d5l1
            and parsed.sealed.d5l2
            and parsed.sealed.d5l3
            and parsed.sealed.d5boss
            and parsed.sealed.d6l1
            and parsed.sealed.d6l2
            and parsed.sealed.d6l3
            and parsed.sealed.d6boss
            and parsed.sealed.d7l1
            and parsed.sealed.d7l2
            and parsed.sealed.d7l3
            and parsed.sealed.d7boss
            and parsed.sealed.d8l1
            and parsed.sealed.d8l2
            and parsed.sealed.d8l3
            and parsed.sealed.d8boss
            and parsed.sealed.d9l1
            and parsed.sealed.d9l2
            and parsed.sealed.d9l3
            and parsed.sealed.d9boss
            and parsed.sealed.d10l1
            and parsed.sealed.d10l2
            and parsed.sealed.d10l3
            and parsed.sealed.d10boss
            and parsed.sealed.d11l1
            and parsed.sealed.d11l2
            and parsed.sealed.d11l3
            and parsed.sealed.d11boss
            and parsed.drafts["d9boss-act2"] == F.boss9_act2.solution
            and parsed.drafts["d10boss-act2"] == F.boss10_act2.solution
            and parsed.drafts["d11boss-act2"] == F.boss11_act2.solution
    )
    local app2 = App.new(platform)
    check("restart lands on title", app2.screen == "title")
    app2:render()
    click = function(x, y)
        app2:event({ type = "click", x = x, y = y })
        app2:render()
        app2:update(16)
    end
    click(640, 694) -- Continue the Journey — no arrival twice
    check("restart continues at hub", app2.screen == "hub")

    app2:open_bell()
    app2:bell_inspect(3)
    check("restart bell works", app2.bell.state == "open" and app2.bell.report == "keeper|clean|-|unproven:1")

    app2:open_store()
    app2:store_inspect(1)
    check("restart store works", app2.store.state == "open" and app2.store.report == "Ama|3|0")

    app2:open_garden()
    app2:garden_inspect(2)
    check("restart garden works", app2.garden.state == "open" and app2.garden.report == "5000|904|queue")

    -- Reduced motion is a first-class choice, persisted.
    local platform2 = Mock.new()
    local app3 = App.new(platform2)
    app3:render()
    app3:event({ type = "click", x = 780, y = 493 }) -- Motion: reduced
    app3:render()
    check("reduced chosen", app3.state.settings.motion == "reduced")
    local saved2 = Save.parse(platform2.read_save() or "")
    check("reduced persisted", saved2 ~= nil and saved2.settings ~= nil and saved2.settings.motion == "reduced")

    -- The transcript is the app's own log lines plus this script's.
    for _, line in ipairs(app.transcript) do
        emit(line)
    end
    emit("SELFTEST failures " .. failures)
    return table.concat(out, "\n") .. "\n", failures
end

return Selftest
