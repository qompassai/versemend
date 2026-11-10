-- Screenshot driver for the host's --screenshot mode: walks the
-- same path as the selftest playthrough and calls the host's
-- HOST_SHOT(name) global at named visual beats, after a render.
-- The Owner's eye is the gate; these frames are the evidence.
local Shots = {}

function Shots.run(factory)
    local App = require("app")
    local F = require("fixtures")
    local platform = factory.new()
    local app = App.new(platform)

    local function beat(name)
        app:render()
        HOST_SHOT(name) -- luacheck: ignore (host-provided global)
    end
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

    beat("01-motion")
    click(500, 493) -- full motion
    beat("02-title")
    click(640, 694) -- begin
    beat("03-arrival")
    for _ = 1, 4 do
        click(1080, 717)
    end
    beat("04-hub")
    click(700, 171) -- Level 1 commission
    beat("05-commission")
    click(1080, 717) -- the brief
    beat("06-demo")
    for _ = 1, 3 do
        click(640, 604)
    end
    beat("07-editor-starter")
    set_buffer(1, require("fixtures").d1l1.solution)
    beat("08-editor-solution")
    click(1045, 82) -- run the gate
    beat("09-gate-pass")
    click(640, 714) -- to the hall
    -- Seal levels 2 and 3 silently, then show a backlash and the boss.
    local Levels = require("levels")
    local Boss = require("boss")
    local function seal(level, board_y, demo_cards, srcs)
        click(700, board_y)
        click(1080, 717)
        for _ = 1, demo_cards do
            click(640, 604)
        end
        for i, s in ipairs(srcs) do
            set_buffer(i, s)
        end
        click(1045, 82)
        click(640, 714)
    end
    seal(Levels[2], 247, 2, { F.d1l2.solution })
    seal(Levels[3], 323, 2, { F.d1l3.solution })
    -- Backlash: practice Level 1 with the wrong program.
    click(700, 171)
    click(1080, 717)
    for _ = 1, 3 do
        click(640, 604)
    end
    set_buffer(1, F.d1l1.wrong)
    click(1045, 82)
    beat("10-gate-fail")
    click(430, 714) -- hear the Keeper
    beat("11-backlash")
    click(430, 646) -- back to the writing surface
    set_buffer(1, F.d1l1.solution)
    click(1045, 82)
    click(640, 714)
    -- The boss, both acts on the surface.
    click(700, 399)
    click(1080, 717)
    click(640, 604)
    set_buffer(1, F.boss_act1.solution)
    click(727, 84) -- Act II tab
    set_buffer(2, F.boss_act2.solution)
    beat("12-editor-boss")
    click(1045, 82)
    beat("13-gate-boss-pass")
    click(640, 714) -- see the seal
    beat("14-completion")
    click(480, 664) -- the chronicle
    beat("15-chronicle")
    click(640, 658) -- back
    app:event({ type = "key", key = "escape" })
    click(476, 543) -- the codex
    beat("16-codex")
    click(640, 602) -- back to the hall
    click(736, 543) -- the guest book, kept by the player's own ledger
    beat("17-guestbook")
    click(936, 493) -- the absent name, received at the door
    beat("18-guestbook-absence")
    click(640, 602) -- back to the hall
    -- Domain 2: the Registrar's board, a commission, the second seal.
    click(112, 570) -- the Registrar's tab
    beat("19-hub-domain2")
    click(700, 247) -- The Missing Plank
    beat("20-commission-d2")
    click(1080, 717) -- the brief
    click(640, 604) -- the second card
    beat("21-demo-d2")
    click(640, 604) -- to the writing surface
    beat("22-editor-d2")
    set_buffer(1, F.d2l2.solution)
    click(1045, 82)
    click(640, 714)
    seal(Levels[4], 171, 2, { F.d2l1.solution })
    seal(Levels[6], 323, 3, { F.d2l3.solution })
    local Boss2 = require("boss2")
    seal(Boss2, 399, 2, { F.boss2_act1.solution, F.boss2_act2.solution })
    beat("23-completion-d2")
    click(480, 664) -- the chronicle, both domains
    beat("24-chronicle-full")
    click(640, 658) -- back to the hall
    click(476, 543) -- the codex, two leaves filled
    beat("25-codex-two-leaves")
    click(640, 602) -- back to the hall
    click(805, 543) -- the inn desk, kept by the player's own keys
    beat("26-inndesk")
    click(360, 493) -- let Ada the first room
    beat("27-inndesk-evening")
    click(640, 602) -- back to the hall
    click(158, 570) -- the Keeper's third tab
    beat("28-hub-domain3")
    seal(Levels[7], 171, 2, { F.d3l1.solution })
    seal(Levels[8], 247, 3, { F.d3l2.solution })
    seal(Levels[9], 323, 2, { F.d3l3.solution })
    local Boss3 = require("boss3")
    seal(Boss3, 399, 2, { F.boss3_act1.solution, F.boss3_act2.solution })
    beat("29-completion-d3")
    click(480, 664) -- the chronicle, three domains
    beat("30-chronicle-fuller")
    click(640, 658) -- back to the hall
    click(476, 543) -- the codex, three leaves filled
    beat("31-codex-three-leaves")
    click(640, 602) -- back to the hall
    click(117, 535) -- the letter box, kept by the player's own kit
    beat("32-letterbox")
    click(360, 493) -- Ada lets the rope go; the bell rings for two
    beat("33-letterbox-bell")
    click(640, 602) -- back to the hall
    click(183, 570) -- the Keeper of Mirrors' tab
    beat("34-hub-domain4")
    seal(Levels[10], 171, 3, { F.d4l1.solution })
    seal(Levels[11], 247, 3, { F.d4l2.solution })
    seal(Levels[12], 323, 2, { F.d4l3.solution })
    local Boss4 = require("boss4")
    seal(Boss4, 399, 2, { F.boss4_act1.solution, F.boss4_act2.solution })
    beat("35-completion-d4")
    click(480, 664) -- the chronicle, four domains
    beat("36-chronicle-d4")
    click(640, 658) -- back to the hall
    click(476, 543) -- the codex, four leaves filled; leaf IV open
    beat("37-codex-four-leaves")
    click(338, 189) -- the Leaf I tab: the first page, still kept
    beat("38-codex-leaf-one")
    click(640, 602) -- back to the hall
    click(257, 535) -- the mirror room, kept by the player's own mirror
    beat("39-mirrorroom")
    click(360, 493) -- Pip is touched; its own count moves
    beat("40-mirrorroom-touch")
    click(640, 602) -- back to the hall
    click(223, 570) -- the Ferryman's tab
    beat("41-hub-domain5")
    seal(Levels[13], 171, 3, { F.d5l1.solution })
    seal(Levels[14], 247, 3, { F.d5l2.solution })
    seal(Levels[15], 323, 2, { F.d5l3.solution })
    local Boss5 = require("boss5")
    seal(Boss5, 399, 2, { F.boss5_act1.solution, F.boss5_act2.solution })
    beat("42-completion-d5")
    click(480, 664) -- the chronicle, five domains
    beat("43-chronicle-d5")
    click(640, 658) -- back to the hall
    click(476, 543) -- the codex, five leaves filled; leaf V open
    beat("44-codex-five-leaves")
    click(640, 602) -- back to the hall
    click(922, 543) -- the ferry, kept by the player's own toolkit
    beat("45-ferry")
    click(330, 493) -- Ada crosses; the woven order holds
    beat("46-ferry-crossing")
    click(640, 602) -- back to the hall
    click(263, 570) -- the Ferryman's second tab
    beat("47-hub-domain6")
    seal(Levels[16], 171, 2, { F.d6l1.solution })
    seal(Levels[17], 247, 3, { F.d6l2.solution })
    seal(Levels[18], 323, 2, { F.d6l3.solution })
    local Boss6 = require("boss6")
    seal(Boss6, 399, 2, { F.boss6_act1.solution, F.boss6_act2.solution })
    beat("48-completion-d6")
    click(480, 664) -- the chronicle, six domains
    beat("49-chronicle-d6")
    click(640, 658) -- back to the hall
    click(476, 543) -- the codex, six leaves filled; leaf VI open
    beat("50-codex-six-leaves")
    click(640, 602) -- back to the hall
    click(1039, 543) -- the timetable, kept by the player's own scheduler
    beat("51-timetable")
    click(486, 571) -- transform is cancelled; its cleanup counts once
    click(824, 571) -- the timetable runs without it
    beat("52-timetable-run")
    click(640, 602) -- back to the hall
    click(303, 570) -- the Weaver's tab
    beat("53-hub-domain7")
    seal(Levels[19], 171, 2, { F.d7l1.solution })
    seal(Levels[20], 247, 2, { F.d7l2.solution })
    seal(Levels[21], 323, 2, { F.d7l3.solution })
    local Boss7 = require("boss7")
    seal(Boss7, 399, 2, { F.boss7_act1.solution, F.boss7_act2.solution })
    beat("54-completion-d7")
    click(480, 664) -- the chronicle, seven domains
    beat("55-chronicle-d7")
    click(640, 658) -- back to the hall
    click(454, 543) -- the codex, seven leaves filled; leaf VII open
    beat("56-codex-seven-leaves")
    click(640, 602) -- back to the hall
    click(1156, 543) -- the customs house, kept by the player's own loom
    beat("57-customs")
    click(622, 553) -- № 0017: the note is struck, two words
    beat("58-customs-inspected")
    return true
end

return Shots
