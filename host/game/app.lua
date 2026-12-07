-- Versemend — the playable game: Domains 1–11 of the Old Tongue.
-- The whole game flow lives here, in plain Lua, against a small
-- platform interface (draw primitives, events, sound cues, one save
-- file). Any host that implements the interface runs the same game:
-- the SDL host in host/, the mock platform in tests/, and whichever
-- engine the spike's verdict names. Game logic never reads a clock;
-- time enters only through update(dt_ms) and touches only motion.
package.path = package.path .. ";./game/?.lua"
local Content = require("content")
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
local Gate = require("gate")
local Save = require("save")
local Effects = require("effects")

local W, H = 1280, 800

local App = {}
App.__index = App

local BOSSES = { Boss, Boss2, Boss3, Boss4, Boss5, Boss6, Boss7, Boss8, Boss9, Boss10, Boss11, BossG1 }
local function level_by_id(id)
    for _, l in ipairs(Levels) do
        if l.id == id then
            return l
        end
    end
    for _, b in ipairs(BOSSES) do
        if b.id == id then
            return b
        end
    end
    return nil
end

local function boss_of(domain)
    for _, b in ipairs(BOSSES) do
        if b.domain == domain then
            return b
        end
    end
    return nil
end

function App.new(platform)
    local self = setmetatable({}, App)
    self.p = platform
    self.transcript = {}
    self.buttons = {}
    local saved = nil
    local raw = platform.read_save()
    if raw then
        saved = Save.parse(raw)
    end
    self.state = saved or Save.fresh()
    self.corrupt_save = (raw ~= nil and saved == nil)
    self.screen = self.state.motion_chosen and "title" or "motion"
    self.hub_domain = 1
    self.dialogue = nil
    self.editor = nil
    self.gate_view = nil
    self.effect = nil
    self.time_ms = 0
    self.scroll = 0
    self:log("screen " .. self.screen)
    return self
end

function App:log(line)
    self.transcript[#self.transcript + 1] = line
end

function App:persist()
    local bytes = Save.serialize(self.state)
    self.p.write_save(bytes)
    self:log("save " .. Gate.checksum(bytes))
end

function App:go(screen)
    self.screen = screen
    self.scroll = 0
    self:log("screen " .. screen)
    self.p.set_text_input(screen == "editor")
    if screen ~= "editor" then
        self.editor_focus = false
    end
end

-- ---------- shared drawing helpers ----------

function App:wrap(text, kind, max_w)
    local lines = {}
    for _, para in ipairs(type(text) == "table" and text or { text }) do
        local cur = ""
        for word in para:gmatch("%S+") do
            local trial = (cur == "") and word or (cur .. " " .. word)
            local w = self.p.measure(trial, kind)
            if w > max_w and cur ~= "" then
                lines[#lines + 1] = cur
                cur = word
            else
                cur = trial
            end
        end
        lines[#lines + 1] = cur
    end
    return lines
end

function App:text_block(x, y, text, kind, color, max_w, leading)
    local lines = self:wrap(text, kind, max_w)
    local _, lh = self.p.measure("Ag", kind)
    leading = leading or math.floor(lh * 1.35)
    for i, line in ipairs(lines) do
        self.p.draw_text(x, y + (i - 1) * leading, line, kind, color)
    end
    return y + #lines * leading
end

function App:button(x, y, w, h, id, label, kind)
    kind = kind or "body"
    self.buttons[#self.buttons + 1] = { x = x, y = y, w = w, h = h, id = id }
    self.p.draw_rect(x, y, w, h, "ink_blue", 235)
    self.p.draw_rect(x, y, w, 2, "amber", 255)
    local tw = self.p.measure(label, kind)
    local _, th = self.p.measure("Ag", kind)
    self.p.draw_text(x + math.floor((w - tw) / 2), y + math.floor((h - th) / 2), label, kind, "parchment")
end

function App:plate(x, y, w, h)
    self.p.draw_rect(x, y, w, h, "parchment", 245)
    self.p.draw_rect(x, y, w, 3, "amber", 255)
    self.p.draw_rect(x, y + h - 3, w, 3, "amber", 255)
end

-- ---------- dialogue ----------

function App:start_dialogue(pages, after)
    self.dialogue = { pages = pages, index = 1, after = after }
end

function App:render_dialogue()
    local d = self.dialogue
    local page = d.pages[d.index]
    local x, y, w, h = 90, 560, 1100, 190
    self.p.draw_image("frame", x - 14, y - 14, w + 28, h + 28, 255)
    self:plate(x, y, w, h)
    if page.speaker then
        self.p.draw_text(x + 28, y + 16, page.speaker, "body_bold", "ink_blue")
    end
    self:text_block(x + 28, y + 52, page.lines, "body", "ink", w - 56)
    self:button(x + w - 190, y + h - 52, 160, 38, "dlg_next", d.index < #d.pages and "Continue" or "Begin", "body")
end

function App:advance_dialogue()
    local d = self.dialogue
    self.p.sound("page")
    if d.index < #d.pages then
        d.index = d.index + 1
    else
        local after = d.after
        self.dialogue = nil
        if after then
            after(self)
        end
    end
end

-- ---------- events ----------

function App:event(ev)
    if ev.type == "click" then
        for i = #self.buttons, 1, -1 do
            local b = self.buttons[i]
            if ev.x >= b.x and ev.x < b.x + b.w and ev.y >= b.y and ev.y < b.y + b.h then
                self:on_button(b.id)
                return
            end
        end
        if self.screen == "editor" then
            self:editor_click(ev.x, ev.y)
        end
    elseif ev.type == "text" then
        if self.screen == "editor" then
            self:editor_text(ev.text)
        end
    elseif ev.type == "key" then
        self:on_key(ev.key)
    end
end

function App:on_key(key)
    if self.dialogue then
        if key == "return" or key == "space" then
            self:advance_dialogue()
        end
        return
    end
    if self.screen == "editor" then
        self:editor_key(key)
    elseif self.screen == "gate" and key == "pagedown" then
        self.scroll = self.scroll + 10
    elseif self.screen == "gate" and key == "pageup" then
        self.scroll = math.max(0, self.scroll - 10)
    elseif self.screen == "demo" and key == "return" then
        self:demo_advance()
    elseif key == "return" then
        if self.screen == "motion" then
            self:choose_motion("full")
        elseif self.screen == "title" then
            self:title_begin()
        elseif self.screen == "gate" then
            self:go("hub")
        elseif self.screen == "backlash" then
            self:backlash_to_editor()
        elseif self.screen == "completion" then
            self:go("title")
        end
    elseif key == "escape" then
        if
            self.screen == "codex"
            or self.screen == "chronicle"
            or self.screen == "guestbook"
            or self.screen == "inndesk"
            or self.screen == "letterbox"
            or self.screen == "mirrorroom"
            or self.screen == "ferry"
            or self.screen == "timetable"
            or self.screen == "customs"
            or self.screen == "keyroom"
        then
            self:go("hub")
        elseif self.screen == "gate" then
            self:go("hub")
        elseif self.screen == "district" then
            self:go("hub")
        elseif self.screen == "engine" or self.screen == "gleaf" then
            self:go("district")
        end
    end
end

-- ---------- update / effects ----------

function App:start_effect(name)
    if self.state.settings.motion == "reduced" then
        return
    end
    self.effect = { name = name, t = 0 }
end

function App:update(dt_ms)
    self.time_ms = self.time_ms + dt_ms
    if self.effect then
        local def = Effects.effects[self.effect.name]
        self.effect.t = self.effect.t + dt_ms
        if def.duration_ms and self.effect.t >= def.duration_ms then
            local done = self.effect.on_done
            self.effect = nil
            if done then
                done(self)
            end
        end
    end
end

function App:render_effects()
    if self.state.settings.motion ~= "full" then
        return
    end
    local b = 0
    if self.screen == "hub" then
        b = Effects.effects.lamp_breathe.brightness(self.time_ms)
    end
    if self.effect then
        b = Effects.effects[self.effect.name].brightness(self.effect.t)
    end
    if b > 0.004 then
        self.p.draw_rect(0, 0, W, H, "amber", math.floor(b * 255))
    elseif b < -0.004 then
        self.p.draw_rect(0, 0, W, H, "ink", math.floor(-b * 255))
    end
end

-- ---------- screens: motion & title ----------

function App:choose_motion(mode)
    self.state.settings.motion = mode
    self.state.motion_chosen = true
    self:persist()
    self:go("title")
end

function App:title_begin()
    if not self.state.seen_arrival then
        self.state.seen_arrival = true
        self:persist()
        self:go("arrival")
        self:start_dialogue(Content.arrival, function(app)
            app:go("hub")
        end)
    else
        self:go("hub")
    end
end

function App:render_motion()
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 120)
    self:plate(340, 250, 600, 300)
    local m = Content.motion_prompt
    local tw = self.p.measure(m.title, "display")
    self.p.draw_text(math.floor((W - tw) / 2), 286, m.title, "display", "ink_blue")
    self:text_block(380, 340, m.lines, "body", "ink", 520)
    self:button(390, 470, 220, 46, "motion_full", m.full)
    self:button(670, 470, 220, 46, "motion_reduced", m.reduced)
end

function App:render_title()
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 470, W, 330, "ink", 150)
    local tw = self.p.measure(Content.game_title, "title")
    self.p.draw_text(math.floor((W - tw) / 2), 486, Content.game_title, "title", "amber")
    local sw = self.p.measure(Content.game_subtitle, "display")
    self.p.draw_text(math.floor((W - sw) / 2), 566, Content.game_subtitle, "display", "parchment")
    local nw = self.p.measure(Content.course_name, "body")
    self.p.draw_text(math.floor((W - nw) / 2), 622, Content.course_name, "body", "parchment")
    local begin_label = self.state.seen_arrival and Content.title.continue_journey or Content.title.begin
    self:button(440, 668, 400, 52, "title_begin", begin_label, "display")
    local motion_label = self.state.settings.motion == "full" and Content.title.motion_full
        or Content.title.motion_reduced
    self:button(990, 668, 240, 52, "title_motion", motion_label, "body")
    if self.corrupt_save then
        self.p.draw_text(40, 756, "An old chronicle could not be verified and was set aside.", "small", "parchment")
    end
end

-- ---------- screens: hub ----------

function App:is_done(level)
    if level.id == Boss.id then
        return self.state.boss_done
    end
    return self.state.sealed[level.id] or false
end

function App:domain_open(domain)
    if domain == "g1" then
        -- The district door law: the Yard opens when the nine
        -- bosses have fallen (D1 by its own seal, D2-D9 by theirs).
        if not self.state.boss_done then
            return false
        end
        for i = 2, 9 do
            if not self.state.sealed[BOSSES[i].id] then
                return false
            end
        end
        return true
    end
    if domain <= 1 then
        return true
    end
    if domain == 9 then
        return self.state.sealed[Boss3.id] == true and self.state.sealed[Boss6.id] == true
    end
    if domain == 12 then
        -- The Region III seal, in the curriculum's own words:
        -- the boss of Domain 8 and the boss of Domain 10, plus
        -- any one more of Region III's four. The leg could not
        -- be stood up before Domain 11's boss existed to be
        -- named among its choices.
        return self.state.sealed[Boss8.id] == true
            and self.state.sealed[Boss10.id] == true
            and (self.state.sealed[Boss9.id] == true or self.state.sealed[Boss11.id] == true)
    end
    local prev = boss_of(domain - 1)
    if prev == nil then
        return false
    end
    if prev.id == Boss.id then
        return self.state.boss_done
    end
    return self.state.sealed[prev.id] or false
end

function App:board_entries()
    local entries = {}
    for _, l in ipairs(Levels) do
        if l.domain == self.hub_domain then
            entries[#entries + 1] = { level = l, boss = false }
        end
    end
    entries[#entries + 1] = { level = boss_of(self.hub_domain), boss = true }
    return entries
end

function App:boss_unlocked(boss)
    for _, l in ipairs(Levels) do
        if l.domain == boss.domain and not self.state.sealed[l.id] then
            return false
        end
    end
    return true
end

function App:render_hub()
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 90)
    -- The Keeper, at the left of the hall.
    self:plate(36, 36, 300, 560)
    self.p.draw_image("keeper", 52, 52, 268, 335, 255)
    self:text_block(52, 392, Content.hub.keeper_idle, "body", "ink", 268)
    -- The domain tabs: whose board the hall shows. Eight of
    -- them stand side by side at the plate's foot, labelled
    -- short (D1..D8), a breath narrower so eight fit the
    -- plate the four once shared. The ninth, tenth, and
    -- eleventh tabs share the row below with the Dry Store
    -- and the Garden; the letter box, the mirror room, and
    -- the bell tower share the row above them, in thirds;
    -- the remaining stations are reached from the board's
    -- station row.
    self:button(42, 552, 34, 36, "hub_domain_1", Content.hub.domain_tab_d1, "small")
    self:button(79, 552, 34, 36, "hub_domain_2", Content.hub.domain_tab_d2, "small")
    self:button(116, 552, 34, 36, "hub_domain_3", Content.hub.domain_tab_d3, "small")
    self:button(153, 552, 34, 36, "hub_domain_4", Content.hub.domain_tab_d4, "small")
    self:button(190, 552, 34, 36, "hub_domain_5", Content.hub.domain_tab_d5, "small")
    self:button(227, 552, 34, 36, "hub_domain_6", Content.hub.domain_tab_d6, "small")
    self:button(264, 552, 34, 36, "hub_domain_7", Content.hub.domain_tab_d7, "small")
    self:button(301, 552, 34, 36, "hub_domain_8", Content.hub.domain_tab_d8, "small")
    self:button(42, 596, 34, 30, "hub_domain_9", Content.hub.domain_tab_d9, "small")
    self:button(84, 596, 34, 30, "hub_domain_10", Content.hub.domain_tab_d10, "small")
    self:button(126, 596, 34, 30, "hub_domain_11", Content.hub.domain_tab_d11, "small")
    self:button(168, 596, 76, 30, "hub_store", Content.hub.store_button, "small")
    self:button(252, 596, 76, 30, "hub_garden", Content.hub.garden_button, "small")
    self:button(46, 520, 88, 30, "hub_letterbox", Content.hub.letter_box_button, "small")
    self:button(140, 520, 88, 30, "hub_mirrorroom", Content.hub.mirror_room_button, "small")
    self:button(234, 520, 88, 30, "hub_bell", Content.hub.bell_button, "small")
    -- The commission board.
    local bx, by, bw = 372, 36, 872
    self:plate(bx, by, bw, 560)
    self.p.draw_text(bx + 28, by + 18, Content.hub.board_title, "display", "ink_blue")
    self.p.draw_text(
        bx + 28,
        by + 64,
        self.hub_domain == 11 and Content.hub.board_note_d11
            or self.hub_domain == 10 and Content.hub.board_note_d10
            or self.hub_domain == 9 and Content.hub.board_note_d9
            or self.hub_domain == 8 and Content.hub.board_note_d8
            or self.hub_domain == 7 and Content.hub.board_note_d7
            or self.hub_domain == 6 and Content.hub.board_note_d6
            or self.hub_domain == 5 and Content.hub.board_note_d5
            or self.hub_domain == 4 and Content.hub.board_note_d4
            or self.hub_domain == 3 and Content.hub.board_note_d3
            or self.hub_domain == 2 and Content.hub.board_note_d2
            or Content.hub.board_note,
        "small",
        "ink"
    )
    local domain_locked = not self:domain_open(self.hub_domain)
    local y = by + 104
    for _, e in ipairs(self:board_entries()) do
        local l = e.level
        local label, status
        local locked = domain_locked
        if e.boss then
            local open_text = (l.id == Boss11.id and Content.hub.boss_open_d11)
                or (l.id == Boss10.id and Content.hub.boss_open_d10)
                or (l.id == Boss9.id and Content.hub.boss_open_d9)
                or (l.id == Boss8.id and Content.hub.boss_open_d8)
                or (l.id == Boss7.id and Content.hub.boss_open_d7)
                or (l.id == Boss6.id and Content.hub.boss_open_d6)
                or (l.id == Boss5.id and Content.hub.boss_open_d5)
                or (l.id == Boss4.id and Content.hub.boss_open_d4)
                or (l.id == Boss3.id and Content.hub.boss_open_d3)
                or (l.id == Boss2.id and Content.hub.boss_open_d2)
                or Content.hub.boss_open
            local locked_text = (l.id == Boss11.id and Content.hub.boss_locked_d11)
                or (l.id == Boss10.id and Content.hub.boss_locked_d10)
                or (l.id == Boss9.id and Content.hub.boss_locked_d9)
                or (l.id == Boss8.id and Content.hub.boss_locked_d8)
                or (l.id == Boss7.id and Content.hub.boss_locked_d7)
                or (l.id == Boss6.id and Content.hub.boss_locked_d6)
                or (l.id == Boss5.id and Content.hub.boss_locked_d5)
                or (l.id == Boss4.id and Content.hub.boss_locked_d4)
                or (l.id == Boss3.id and Content.hub.boss_locked_d3)
                or (l.id == Boss2.id and Content.hub.boss_locked_d2)
                or Content.hub.boss_locked
            if self:is_done(l) then
                label = l.title .. " — fallen"
                status = Content.hub.practice_mark
                locked = false
            elseif domain_locked then
                label = locked_text
                status = (self.hub_domain == 11 and Content.hub.domain_locked_note_d11)
                    or (self.hub_domain == 10 and Content.hub.domain_locked_note_d10)
                    or (self.hub_domain == 9 and Content.hub.domain_locked_note_d9)
                    or (self.hub_domain == 8 and Content.hub.domain_locked_note_d8)
                    or (self.hub_domain == 7 and Content.hub.domain_locked_note_d7)
                    or (self.hub_domain == 6 and Content.hub.domain_locked_note_d6)
                    or (self.hub_domain == 5 and Content.hub.domain_locked_note_d5)
                    or Content.hub.domain_locked_note
            elseif self:boss_unlocked(l) then
                label = open_text
                status = ""
                locked = false
            else
                label = locked_text
                status = "locked"
                locked = true
            end
        else
            label = ("Level %d — %s (%s)"):format(l.number, l.title, l.mechanism)
            if domain_locked then
                status = (self.hub_domain == 11 and Content.hub.domain_locked_note_d11)
                    or (self.hub_domain == 10 and Content.hub.domain_locked_note_d10)
                    or (self.hub_domain == 9 and Content.hub.domain_locked_note_d9)
                    or (self.hub_domain == 8 and Content.hub.domain_locked_note_d8)
                    or (self.hub_domain == 7 and Content.hub.domain_locked_note_d7)
                    or (self.hub_domain == 6 and Content.hub.domain_locked_note_d6)
                    or (self.hub_domain == 5 and Content.hub.domain_locked_note_d5)
                    or Content.hub.domain_locked_note
            else
                status = self.state.sealed[l.id] and Content.hub.practice_mark or ""
                locked = false
            end
        end
        self:button(bx + 28, y, bw - 56, 62, "board_" .. l.id, label, "body")
        if status ~= "" then
            self.p.draw_text(bx + 44, y + 40, status, "small", locked and "amber" or "leaf")
        end
        y = y + 76
    end
    -- The district door: the first geography beyond the hall.
    local district_open = self:domain_open("g1")
    self:button(bx + 28, 444, bw - 56, 62, "hub_district_g1", Content.hub.district_g1_button, "body")
    self.p.draw_text(
        bx + 44,
        484,
        district_open and Content.hub.district_g1_open_note or Content.hub.district_g1_closed_note,
        "small",
        district_open and "leaf" or "amber"
    )
    self:button(bx + 28, 520, 92, 46, "hub_codex", Content.hub.codex_button, "small")
    self:button(bx + 130, 520, 92, 46, "hub_chronicle", Content.hub.chronicle_button, "small")
    self:button(bx + 232, 520, 92, 46, "hub_guestbook", Content.hub.guest_book_button, "small")
    self:button(bx + 334, 520, 92, 46, "hub_inndesk", Content.hub.inn_desk_button, "small")
    self:button(bx + 436, 520, 92, 46, "hub_ferry_board", Content.hub.ferry_button, "small")
    self:button(bx + 538, 520, 92, 46, "hub_timetable_board", Content.hub.timetable_button, "small")
    self:button(bx + 640, 520, 92, 46, "hub_customs_board", Content.hub.customs_house_button, "small")
    self:button(bx + 742, 520, 92, 46, "hub_key_room_board", Content.hub.key_room_button, "small")
    -- The standing-gates board, at the door.
    self:plate(36, 640, 1208, 120)
    self:text_block(60, 664, {
        "The standing gates: every commission is proved in running code —",
        "execution, the full suite (half validation, half adversarial),",
        "the leak audit, and the determinism of the record.",
    }, "body", "ink", 1160)
end

function App:start_commission(level)
    self.p.sound("lamp")
    self.current = level
    self.practice = self:is_done(level)
    local pages = {
        { speaker = level.master or "The Keeper of Lamps", lines = level.brief },
    }
    self:go("commission")
    self:start_dialogue(pages, function(app)
        app.demo_index = 1
        app:go("demo")
    end)
end

-- ---------- screens: demo ----------

function App:render_demo()
    local level = self.current
    local card = level.demo[self.demo_index]
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 160)
    self:plate(140, 90, 1000, 560)
    self.p.draw_text(180, 122, Content.demo_intro, "small", "ink_blue")
    self.p.draw_text(180, 152, card.title, "display", "ink_blue")
    local y = self:text_block(180, 210, card.lines, "body", "ink", 920)
    local bw = 200
    local total = #card.boxes * bw + (#card.boxes - 1) * 24
    local x = math.floor((W - total) / 2)
    for _, box in ipairs(card.boxes) do
        self.p.draw_rect(x, 430, bw, 110, "ink_blue", 255)
        local tw = self.p.measure(box.text, "display")
        self.p.draw_text(x + math.floor((bw - tw) / 2), 452, box.text, "display", "parchment")
        local sw = self.p.measure(box.sub, "body_bold")
        self.p.draw_text(x + math.floor((bw - sw) / 2), 500, box.sub, "body_bold", "amber")
        x = x + bw + 24
    end
    local last = self.demo_index >= #level.demo
    self:button(490, 580, 300, 48, "demo_next", last and Content.demo_to_editor or Content.demo_next, "body")
    local _ = y
end

function App:demo_advance()
    local level = self.current
    if self.demo_index < #level.demo then
        self.demo_index = self.demo_index + 1
        self.p.sound("page")
    else
        self:open_editor(level)
    end
end

-- ---------- the writing surface ----------

local TOKENS = {
    "local ",
    "function ",
    "end",
    "if ",
    "then ",
    "else ",
    "return ",
    "== ",
    "~= ",
    ".. ",
    "type(",
    "pairs(",
    "ipairs(",
    "table.sort(",
    "nil",
    "false",
    "true",
}

local function split_lines(source)
    local lines = {}
    for line in (source .. "\n"):gmatch("(.-)\n") do
        lines[#lines + 1] = line
    end
    if #lines == 0 then
        lines[1] = ""
    end
    return lines
end

local function join_lines(lines)
    return table.concat(lines, "\n") .. "\n"
end

function App:open_editor(level)
    local acts = level.acts or { level }
    local buffers = {}
    for i, act in ipairs(acts) do
        local draft = self.state.drafts[act.id]
        buffers[i] = {
            lines = split_lines(draft or act.starter),
            row = 1,
            col = 0,
            scroll = 0,
        }
    end
    self.editor = {
        level = level,
        act = 1,
        buffers = buffers,
        show_contract = false,
    }
    self:go("editor")
end

function App:ed_buf()
    return self.editor.buffers[self.editor.act]
end

function App:ed_act()
    local level = self.editor.level
    if level.acts then
        return level.acts[self.editor.act]
    end
    return level
end

function App:ed_persist_drafts()
    local level = self.editor.level
    local acts = level.acts or { level }
    for i, act in ipairs(acts) do
        self.state.drafts[act.id] = join_lines(self.editor.buffers[i].lines)
    end
    self:persist()
end

function App:editor_text(text)
    local buf = self:ed_buf()
    for i = 1, #text do
        local ch = text:sub(i, i)
        if ch == "\n" then
            self:editor_key("return")
        elseif ch >= " " then
            local line = buf.lines[buf.row]
            buf.lines[buf.row] = line:sub(1, buf.col) .. ch .. line:sub(buf.col + 1)
            buf.col = buf.col + 1
        end
    end
end

function App:editor_key(key)
    local buf = self:ed_buf()
    local line = buf.lines[buf.row]
    if key == "backspace" then
        if buf.col > 0 then
            buf.lines[buf.row] = line:sub(1, buf.col - 1) .. line:sub(buf.col + 1)
            buf.col = buf.col - 1
        elseif buf.row > 1 then
            local prev = buf.lines[buf.row - 1]
            buf.col = #prev
            buf.lines[buf.row - 1] = prev .. line
            table.remove(buf.lines, buf.row)
            buf.row = buf.row - 1
        end
    elseif key == "delete" then
        if buf.col < #line then
            buf.lines[buf.row] = line:sub(1, buf.col) .. line:sub(buf.col + 2)
        elseif buf.row < #buf.lines then
            buf.lines[buf.row] = line .. buf.lines[buf.row + 1]
            table.remove(buf.lines, buf.row + 1)
        end
    elseif key == "return" then
        buf.lines[buf.row] = line:sub(1, buf.col)
        table.insert(buf.lines, buf.row + 1, line:sub(buf.col + 1))
        buf.row = buf.row + 1
        buf.col = 0
    elseif key == "tab" then
        self:editor_text("    ")
    elseif key == "left" then
        if buf.col > 0 then
            buf.col = buf.col - 1
        elseif buf.row > 1 then
            buf.row = buf.row - 1
            buf.col = #buf.lines[buf.row]
        end
    elseif key == "right" then
        if buf.col < #line then
            buf.col = buf.col + 1
        elseif buf.row < #buf.lines then
            buf.row = buf.row + 1
            buf.col = 0
        end
    elseif key == "up" then
        if buf.row > 1 then
            buf.row = buf.row - 1
            buf.col = math.min(buf.col, #buf.lines[buf.row])
        end
    elseif key == "down" then
        if buf.row < #buf.lines then
            buf.row = buf.row + 1
            buf.col = math.min(buf.col, #buf.lines[buf.row])
        end
    elseif key == "home" then
        buf.col = 0
    elseif key == "end" then
        buf.col = #line
    elseif key == "pageup" then
        buf.row = math.max(1, buf.row - 15)
        buf.col = math.min(buf.col, #buf.lines[buf.row])
    elseif key == "pagedown" then
        buf.row = math.min(#buf.lines, buf.row + 15)
        buf.col = math.min(buf.col, #buf.lines[buf.row])
    elseif key == "f5" then
        self:run_gate()
    elseif key == "escape" then
        self:ed_persist_drafts()
        self:go("hub")
    end
end

local ED_X, ED_Y, ED_W, ED_H = 70, 118, 1140, 520
local ED_GUTTER = 64
local ED_LINE_H = 24

function App:editor_click(x, y)
    local buf = self:ed_buf()
    if x < ED_X + ED_GUTTER or x >= ED_X + ED_W or y < ED_Y or y >= ED_Y + ED_H then
        return
    end
    local row = buf.scroll + math.floor((y - ED_Y) / ED_LINE_H) + 1
    row = math.max(1, math.min(#buf.lines, row))
    buf.row = row
    local line = buf.lines[row]
    local char_w = self.p.measure("M", "code")
    local col = math.floor((x - ED_X - ED_GUTTER) / char_w + 0.5)
    buf.col = math.max(0, math.min(#line, col))
end

function App:render_editor()
    local ed = self.editor
    local level = ed.level
    local act = self:ed_act()
    local buf = self:ed_buf()
    self.p.draw_image("frame", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 90)
    self.p.draw_text(70, 26, level.title .. Content.editor.title_suffix, "display", "parchment")
    if level.acts then
        for i, a in ipairs(level.acts) do
            self:button(340 + (i - 1) * 262, 66, 250, 36, "ed_tab" .. i, ("Act %d — %s"):format(i, a.title), "small")
        end
    end
    -- The ink-blue plate.
    self.p.draw_rect(ED_X, ED_Y, ED_W, ED_H, "ink_blue", 255)
    self.p.draw_rect(ED_X, ED_Y, ED_GUTTER, ED_H, "ink", 60)
    -- Keep the caret in view.
    if buf.row - buf.scroll < 1 then
        buf.scroll = buf.row - 1
    end
    if buf.row - buf.scroll > 21 then
        buf.scroll = buf.row - 21
    end
    local _, lh = self.p.measure("Ag", "code")
    local first = buf.scroll + 1
    local last = math.min(#buf.lines, buf.scroll + 21)
    for row = first, last do
        local y = ED_Y + (row - buf.scroll - 1) * ED_LINE_H + 3
        self.p.draw_text(ED_X + 12, y, tostring(row), "code_small", "amber")
        self.p.draw_text(ED_X + ED_GUTTER + 8, y, buf.lines[row], "code", "parchment")
    end
    -- The caret (a drawn bar; blinking is motion, logic never reads it).
    if (self.time_ms % 1000) < 600 or self.state.settings.motion == "reduced" then
        local char_w = self.p.measure("M", "code")
        local cx = ED_X + ED_GUTTER + 8 + buf.col * char_w
        local cy = ED_Y + (buf.row - buf.scroll - 1) * ED_LINE_H + 3
        self.p.draw_rect(cx, cy, 2, lh, "amber", 255)
    end
    -- Token keys: entry assistance, never answers.
    local tx = 70
    for i, tok in ipairs(TOKENS) do
        local label = tok:gsub("%s+$", "")
        local w = self.p.measure(label, "code_small") + 18
        self:button(tx, 652, w, 34, "token_" .. i, label, "code_small")
        tx = tx + w + 8
        if tx > 1050 then
            break
        end
    end
    self.p.draw_text(70, 700, Content.editor.token_note, "small", "parchment")
    -- The working buttons.
    self:button(880, 58, 330, 48, "ed_run", Content.editor.run_gate, "body")
    self:button(880, 700, 150, 40, "ed_contract", Content.editor.contract, "small")
    local used = self.state.hints_used[act.id] or 0
    local hlabel = Content.editor.hints .. (" (%d/%d)"):format(math.min(used + 1, #act.hints), #act.hints)
    if used >= #act.hints then
        hlabel = Content.editor.hints .. " — spent"
    end
    self:button(1046, 700, 164, 40, "ed_hint", hlabel, "small")
    self:button(70, 58, 240, 40, "ed_back", Content.editor.back, "small")
    if ed.show_contract then
        self:plate(240, 130, 800, 500)
        self:text_block(276, 160, act.contract, "code", "ink", 730)
        self:button(520, 570, 240, 44, "ed_contract_close", "Close", "body")
    elseif ed.hint_text then
        self:plate(240, 520, 800, 150)
        self:text_block(276, 546, ed.hint_text, "body", "ink", 730)
    end
end

-- ---------- the gate, run ----------

function App:run_gate()
    local ed = self.editor
    local level = ed.level
    self:ed_persist_drafts()
    local record, passed
    if level.acts then
        local sources = {}
        for i in ipairs(level.acts) do
            sources[i] = join_lines(ed.buffers[i].lines)
        end
        record, passed = Gate.run(level, sources)
    else
        record, passed = Gate.run(level, join_lines(ed.buffers[1].lines))
    end
    for line in record:gmatch("[^\n]+") do
        self:log(line)
    end
    self:log("gate " .. level.id .. " checksum " .. Gate.checksum(record))
    -- The first failure, in the Keeper's plain words.
    local fail_say, fail_id = nil, nil
    if not passed then
        local acts = level.acts or { level }
        for _, act in ipairs(acts) do
            for _, t in ipairs(act.tests) do
                if record:find("test " .. t.id .. " FAIL", 1, true) then
                    fail_say, fail_id = t.say, t.id
                    break
                end
            end
            if fail_say then
                break
            end
        end
        if not fail_say then
            if record:find("leak FAIL", 1, true) then
                fail_say = "A name was proclaimed that no contract allows. "
                    .. "What a program creates beyond its stated surface, "
                    .. "the whole hall must answer for."
                fail_id = "leak"
            elseif record:find("budget FAIL", 1, true) then
                fail_say = "The work did not end. A journey states its "
                    .. "length; unbounded work is refused by contract, "
                    .. "not endured."
                fail_id = "budget"
            else
                fail_say = "The inscription did not run. Read the "
                    .. "gate's record: the first line that failed is "
                    .. "where the seam is."
                fail_id = "load"
            end
        end
    end
    self.gate_view = {
        record = record,
        passed = passed,
        level = level,
        fail_say = fail_say,
        fail_id = fail_id,
    }
    if passed then
        self.p.sound("bell")
        if not self.practice then
            if level.id == Boss.id then
                self.state.boss_done = true
            else
                self.state.sealed[level.id] = true
            end
            self:persist()
            self:log("seal " .. level.id)
        end
        self:start_effect("seal_glow")
    else
        self:log("backlash " .. level.id .. " " .. tostring(fail_id))
    end
    self:go("gate")
end

function App:render_gate()
    local gv = self.gate_view
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 140)
    local title = gv.passed and Content.gate.pass_title or Content.gate.fail_title
    local tw = self.p.measure(title, "display")
    self.p.draw_text(math.floor((W - tw) / 2), 40, title, "display", gv.passed and "amber" or "parchment")
    self:plate(190, 110, 900, 500)
    local lines = {}
    for line in gv.record:gmatch("[^\n]+") do
        lines[#lines + 1] = line
    end
    local _, lh = self.p.measure("Ag", "code_small")
    local per = 26
    local first = self.scroll + 1
    local last = math.min(#lines, self.scroll + per)
    for i = first, last do
        self.p.draw_text(226, 126 + (i - first) * (lh + 4), lines[i], "code_small", "ink")
    end
    self:text_block(190, 626, Content.gate.record_note, "small", "parchment", 900)
    if gv.passed then
        if gv.level.acts and not self.practice then
            self:button(440, 690, 400, 48, "gate_primary", "See the Seal", "body")
        else
            self:button(440, 690, 400, 48, "gate_primary", Content.gate.to_hall, "body")
        end
    else
        self:button(240, 690, 380, 48, "gate_keeper", "Hear the Keeper", "body")
        self:button(660, 690, 380, 48, "gate_editor", Content.backlash.to_editor, "body")
    end
end

function App:render_backlash()
    local gv = self.gate_view
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 190)
    local tw = self.p.measure(Content.backlash.title, "title")
    self.p.draw_text(math.floor((W - tw) / 2), 90, Content.backlash.title, "title", "parchment")
    self:plate(240, 220, 800, 330)
    local y = self:text_block(276, 250, Content.backlash.intro, "body", "ink", 730)
    self:text_block(276, y + 12, { '"' .. (gv.fail_say or "") .. '"' }, "body_bold", "ink_blue", 730)
    self.p.draw_text(276, y + 96, "— " .. (gv.level.master or "The Keeper of Lamps"), "body", "ink")
    self:button(240, 620, 380, 52, "backlash_editor", Content.backlash.to_editor, "body")
    self:button(660, 620, 380, 52, "backlash_hall", Content.backlash.to_hall, "body")
end

function App:backlash_to_editor()
    self:open_editor(self.gate_view.level)
end

-- ---------- the guest book: the first leaf, working ----------

-- The hall's residents, as the kept book records them. Cy's lamp is
-- dark by choice: false, kept exactly as chosen — the book shows the
-- Domain 1 lesson every time it is opened.
local GUEST_BOOK_NAMES = { "Ada", "Wren", "Cy", "The Hollow Guest" }
local GUEST_BOOK_SEED = {
    { name = "Ada", attrs = { seat = 4, lamp = true } },
    { name = "Wren", attrs = { seat = 7, lamp = true } },
    { name = "Cy", attrs = { seat = 2, lamp = false } },
}

function App:open_guest_book()
    local gb = { state = "closed", result = nil }
    if self.state.boss_done then
        local act = Boss.acts[2]
        local source = self.state.drafts[act.id]
        local env = source and Gate.load_program(act, source)
        if env then
            local ok, registry = pcall(function()
                local reg = env.Ledger.new()
                for _, seed in ipairs(GUEST_BOOK_SEED) do
                    reg:register(seed.name, seed.attrs)
                end
                return reg
            end)
            if ok and type(registry) == "table" then
                gb.state = "open"
                gb.registry = registry
            else
                gb.state = "broken"
            end
        else
            gb.state = "broken"
        end
    end
    self.guest_book = gb
    self:log("guestbook " .. gb.state)
    self:go("guestbook")
end

function App:guest_book_lookup(name)
    local gb = self.guest_book
    local ok, attrs, err = pcall(gb.registry.lookup, gb.registry, name)
    if ok and attrs ~= nil then
        gb.result = { found = true, name = name, attrs = attrs }
        self:log("guestbook lookup found")
    else
        gb.result = {
            found = false,
            name = name,
            err = (ok and err) or "the ledger could not answer",
        }
        self:log("guestbook lookup absent")
    end
end

function App:render_guest_book()
    local gb = self.guest_book
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 150)
    self:plate(240, 90, 800, 560)
    self.p.draw_text(276, 120, Content.guest_book.title, "display", "ink_blue")
    if gb.state == "closed" then
        self:text_block(276, 176, Content.guest_book.closed_lines, "body", "ink", 730)
    elseif gb.state == "broken" then
        self:text_block(276, 176, Content.guest_book.broken_lines, "body", "ink", 730)
    else
        local y = self:text_block(276, 176, Content.guest_book.open_intro, "body", "ink", 730)
        if gb.result then
            local r = gb.result
            if r.found then
                local lines = {
                    r.name .. " " .. Content.guest_book.found_seat:format(r.attrs.seat or 0),
                    r.attrs.lamp and Content.guest_book.lamp_lit or Content.guest_book.lamp_dark,
                }
                self:text_block(276, y + 24, lines, "body_bold", "ink_blue", 730)
            else
                self:text_block(276, y + 24, {
                    r.name .. " — " .. Content.guest_book.absent .. ".",
                    '"' .. tostring(r.err) .. '"',
                    Content.guest_book.absent_note,
                }, "body_bold", "ink_blue", 730)
            end
        end
        for i, name in ipairs(GUEST_BOOK_NAMES) do
            self:button(272 + (i - 1) * 192, 470, 176, 46, "gb_name_" .. i, name, "small")
        end
    end
    self:button(520, 580, 240, 44, "page_back", Content.guest_book.back, "body")
end

-- ---------- the inn desk: the second leaf, working ----------

-- The inn at the parish edge, kept by the player's own Innkeeper's
-- Keys once the Borderless Inn has fallen: three rooms, let and
-- freed at the desk. The count the desk speaks is the library's own
-- kept count — the Domain 2 lesson, working at the door.
local INN_DESK_GUESTS = { "Ada", "Wren", "Cy", "The Late Traveller" }
local INN_DESK_ROOMS = 3

function App:open_inn_desk()
    local desk = { state = "closed", result = nil }
    if self.state.sealed[Boss2.id] then
        local act = Boss2.acts[2]
        local source = self.state.drafts[act.id]
        local env = source and Gate.load_program(act, source)
        if env then
            local ok, inn = pcall(function()
                return env.Inn.new(INN_DESK_ROOMS)
            end)
            if ok and type(inn) == "table" then
                desk.state = "open"
                desk.inn = inn
            else
                desk.state = "broken"
            end
        else
            desk.state = "broken"
        end
    end
    self.inn_desk = desk
    self:log("inndesk " .. desk.state)
    self:go("inndesk")
end

function App:inn_desk_press(name)
    local desk = self.inn_desk
    local inn = desk.inn
    local ok, room = pcall(inn.room_of, inn, name)
    if ok and room ~= nil then
        local freed = pcall(inn.release, inn, room)
        if freed then
            desk.result = { kind = "given_back", name = name }
            self:log("inndesk release")
        end
        return
    end
    local let_ok, placed = pcall(inn.allocate, inn, name)
    if let_ok and placed ~= nil then
        desk.result = { kind = "let", name = name, room = placed }
        self:log("inndesk allocate")
    elseif let_ok then
        desk.result = { kind = "full", name = name }
        self:log("inndesk full")
    end
end

function App:render_inn_desk()
    local desk = self.inn_desk
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 150)
    self:plate(240, 90, 800, 560)
    self.p.draw_text(276, 120, Content.inn_desk.title, "display", "ink_blue")
    if desk.state == "closed" then
        self:text_block(276, 176, Content.inn_desk.closed_lines, "body", "ink", 730)
    elseif desk.state == "broken" then
        self:text_block(276, 176, Content.inn_desk.broken_lines, "body", "ink", 730)
    else
        local y = self:text_block(276, 176, Content.inn_desk.open_intro, "body", "ink", 730)
        if desk.result then
            local r = desk.result
            local line
            if r.kind == "let" then
                line = r.name .. " " .. Content.inn_desk.let_room:format(r.room)
            elseif r.kind == "given_back" then
                line = r.name .. " " .. Content.inn_desk.given_back
            else
                line = Content.inn_desk.full
            end
            y = self:text_block(276, y + 24, { line }, "body_bold", "ink_blue", 730)
        end
        local ok, report = pcall(desk.inn.report, desk.inn)
        if ok and type(report) == "string" then
            local house = Content.inn_desk.house_line:format(report:gsub("\n", " · "))
            self:text_block(276, y + 16, { house }, "body", "ink", 730)
        end
        for i, name in ipairs(INN_DESK_GUESTS) do
            self:button(272 + (i - 1) * 192, 470, 176, 46, "desk_name_" .. i, name, "small")
        end
    end
    self:button(520, 580, 240, 44, "page_back", Content.inn_desk.back, "body")
end

-- ---------- the letter box: the third leaf, working ----------
--
-- The parish letter box by the Keeper's plate, kept by the
-- player's own Sealed Letter Kit once the Guest Who Stayed has
-- fallen: the hall's three residents stand on the bell list,
-- struck off and taken up by name. Every hearing is counted by
-- a closure of the resident's own minting — the Domain 3
-- lesson, working at the door.

local LETTER_BOX_NAMES = { "Ada", "Wren", "Cy" }

function App:open_letter_box()
    local lb = { state = "closed", result = nil }
    if self.state.sealed[Boss3.id] then
        local act = Boss3.acts[2]
        local source = self.state.drafts[act.id]
        local env = source and Gate.load_program(act, source)
        if env then
            local ok, kept = pcall(function()
                local box = env.Letters.new()
                if type(box) ~= "table" then
                    error("the kit kept no box")
                end
                local heard = {}
                local tokens = {}
                for _, name in ipairs(LETTER_BOX_NAMES) do
                    heard[name] = 0
                    tokens[name] = box:on("bell", function()
                        heard[name] = heard[name] + 1
                    end)
                end
                return { box = box, heard = heard, tokens = tokens }
            end)
            if ok and type(kept) == "table" then
                lb.state = "open"
                lb.box = kept.box
                lb.heard = kept.heard
                lb.tokens = kept.tokens
            else
                lb.state = "broken"
            end
        else
            lb.state = "broken"
        end
    end
    self.letter_box = lb
    self:log("letterbox " .. lb.state)
    self:go("letterbox")
end

function App:letter_box_press(name)
    local lb = self.letter_box
    if lb.tokens[name] ~= nil then
        if lb.box:off(lb.tokens[name]) then
            lb.tokens[name] = nil
            lb.result = { kind = "let_go", name = name }
            self:log("letterbox off " .. name)
        end
    else
        local token = lb.box:on("bell", function()
            lb.heard[name] = lb.heard[name] + 1
        end)
        if token ~= nil then
            lb.tokens[name] = token
            lb.result = { kind = "took_up", name = name }
            self:log("letterbox on " .. name)
        end
    end
    local delivered = lb.box:emit("bell")
    self:log("letterbox bell " .. tostring(delivered))
end

function App:render_letter_box()
    local lb = self.letter_box
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 150)
    self:plate(240, 90, 800, 560)
    self.p.draw_text(276, 120, Content.letter_box.title, "display", "ink_blue")
    if lb.state == "closed" then
        self:text_block(276, 176, Content.letter_box.closed_lines, "body", "ink", 730)
    elseif lb.state == "broken" then
        self:text_block(276, 176, Content.letter_box.broken_lines, "body", "ink", 730)
    else
        local y = self:text_block(276, 176, Content.letter_box.open_intro, "body", "ink", 730)
        if lb.result then
            local r = lb.result
            local line = r.name
                .. " "
                .. (r.kind == "let_go" and Content.letter_box.let_go or Content.letter_box.took_up)
            y = self:text_block(276, y + 16, { line }, "body_bold", "ink_blue", 730)
        end
        local lines = {}
        for _, name in ipairs(LETTER_BOX_NAMES) do
            lines[#lines + 1] = name
                .. " "
                .. (lb.tokens[name] ~= nil and Content.letter_box.hears or Content.letter_box.deaf)
                .. " — heard "
                .. lb.heard[name]
        end
        self:text_block(276, y + 8, lines, "body", "ink", 730)
        for i, name in ipairs(LETTER_BOX_NAMES) do
            self:button(272 + (i - 1) * 192, 470, 176, 46, "lb_name_" .. i, name, "small")
        end
    end
    self:button(520, 580, 240, 44, "page_back", Content.letter_box.back, "body")
end

-- ---------- the mirror room: the fourth leaf, working ----------
--
-- A narrow room off the hall, kept by the player's own
-- Answering Mirror once the Mirror That Answers has fallen:
-- three creatures stand in the glass, each an instance of a
-- class the player's sealed program cast — Sprite, Beast, and
-- the MirrorBeast that inherits the Beast. Touch one and only
-- its own count moves: state on the instance, law on the
-- class — the Domain 4 lesson, working at the door.

function App:open_mirror_room()
    local mr = { state = "closed", result = nil }
    if self.state.sealed[Boss4.id] then
        local act = Boss4.acts[2]
        local source = self.state.drafts[act.id]
        local env = source and Gate.load_program(act, source)
        if env then
            local ok, kept = pcall(function()
                local classes = {}
                for _, spec in ipairs(Content.mirror_room.creatures) do
                    if classes[spec.species] == nil then
                        local parent = nil
                        if spec.species == "MirrorBeast" then
                            parent = classes.Beast
                        end
                        local class, err = env.Mirror.define(spec.species, parent)
                        if class == nil then
                            error(tostring(err))
                        end
                        classes[spec.species] = class
                    end
                end
                local creatures = {}
                for _, spec in ipairs(Content.mirror_room.creatures) do
                    local c = env.Mirror.new(classes[spec.species], { name = spec.name })
                    if type(c) ~= "table" then
                        error("the mirror kept no creature")
                    end
                    c.touched = 0
                    creatures[spec.name] = c
                end
                return creatures
            end)
            if ok and type(kept) == "table" then
                mr.state = "open"
                mr.creatures = kept
            else
                mr.state = "broken"
            end
        else
            mr.state = "broken"
        end
    end
    self.mirror_room = mr
    self:log("mirrorroom " .. mr.state)
    self:go("mirrorroom")
end

function App:mirror_room_press(name)
    local mr = self.mirror_room
    local creature = mr.creatures[name]
    creature.touched = creature.touched + 1
    mr.result = name
    self:log("mirrorroom touch " .. name)
end

function App:render_mirror_room()
    local mr = self.mirror_room
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 150)
    self:plate(240, 90, 800, 560)
    self.p.draw_text(276, 120, Content.mirror_room.title, "display", "ink_blue")
    if mr.state == "closed" then
        self:text_block(276, 176, Content.mirror_room.closed_lines, "body", "ink", 730)
    elseif mr.state == "broken" then
        self:text_block(276, 176, Content.mirror_room.broken_lines, "body", "ink", 730)
    else
        local y = self:text_block(276, 176, Content.mirror_room.open_intro, "body", "ink", 730)
        if mr.result then
            for _, spec in ipairs(Content.mirror_room.creatures) do
                if spec.name == mr.result then
                    y = self:text_block(276, y + 16, { spec.name .. " " .. spec.line }, "body_bold", "ink_blue", 730)
                end
            end
        end
        local lines = {}
        for _, spec in ipairs(Content.mirror_room.creatures) do
            lines[#lines + 1] = spec.name
                .. " the "
                .. spec.species
                .. " — "
                .. Content.mirror_room.touched
                .. " "
                .. mr.creatures[spec.name].touched
        end
        self:text_block(276, y + 8, lines, "body", "ink", 730)
        for i, spec in ipairs(Content.mirror_room.creatures) do
            self:button(272 + (i - 1) * 192, 470, 176, 46, "mr_name_" .. i, spec.name, "small")
        end
    end
    self:button(520, 580, 240, 44, "page_back", Content.mirror_room.back, "body")
end

-- ---------- the ferry: the fifth leaf, working ----------
--
-- The river crossing below the hall, kept by the player's
-- own Ferryman's Token once the Stair That Forgets Its Steps
-- has fallen: three passengers and two crates cross woven by
-- the player's own interleave — a passenger, a crate, a
-- passenger — and the crossing's yield count is shown
-- against the toolkit's proclaimed bound. A journey states
-- its length: the Domain 5 lesson, working at the rope.

local FERRY_PASSENGERS = { "Ada", "Wren", "Cy" }
local FERRY_CARGO = { "Lamp", "Rope" }

function App:open_ferry()
    local fr = { state = "closed", result = nil }
    if self.state.sealed[Boss5.id] then
        local act = Boss5.acts[2]
        local source = self.state.drafts[act.id]
        local env = source and Gate.load_program(act, source)
        if env then
            local ok, kept = pcall(function()
                local order = {}
                for name in env.Toolkit.closure.interleave(FERRY_PASSENGERS, FERRY_CARGO) do
                    order[#order + 1] = name
                end
                if #order ~= #FERRY_PASSENGERS + #FERRY_CARGO then
                    error("the crossing came back short")
                end
                local crossed = {}
                for _, name in ipairs(order) do
                    crossed[name] = 0
                end
                return { order = order, crossed = crossed, bound = env.Toolkit.YIELD_MAX }
            end)
            if ok and type(kept) == "table" then
                fr.state = "open"
                fr.order = kept.order
                fr.crossed = kept.crossed
                fr.bound = kept.bound
            else
                fr.state = "broken"
            end
        else
            fr.state = "broken"
        end
    end
    self.ferry = fr
    self:log("ferry " .. fr.state)
    self:go("ferry")
end

function App:ferry_press(name)
    local fr = self.ferry
    fr.crossed[name] = fr.crossed[name] + 1
    fr.result = name
    self:log("ferry cross " .. name)
end

function App:render_ferry()
    local fr = self.ferry
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 150)
    self:plate(240, 90, 800, 560)
    self.p.draw_text(276, 120, Content.ferry.title, "display", "ink_blue")
    if fr.state == "closed" then
        self:text_block(276, 176, Content.ferry.closed_lines, "body", "ink", 730)
    elseif fr.state == "broken" then
        self:text_block(276, 176, Content.ferry.broken_lines, "body", "ink", 730)
    else
        local y = self:text_block(276, 176, Content.ferry.open_intro, "body", "ink", 730, 30)
        y = self:text_block(276, y + 12, { Content.ferry.order_label }, "body", "ink", 730, 28)
        y = self:text_block(276, y + 2, { table.concat(fr.order, " · ") }, "body_bold", "ink_blue", 730, 28)
        y = self:text_block(
            276,
            y + 2,
            { Content.ferry.bound_line:format(#fr.order, fr.bound) },
            "body",
            "ink",
            730,
            28
        )
        if fr.result then
            y = self:text_block(
                276,
                y + 12,
                { fr.result .. " " .. Content.ferry.crosses },
                "body_bold",
                "ink_blue",
                730,
                28
            )
        end
        local counts = {}
        for _, name in ipairs(fr.order) do
            counts[#counts + 1] = name .. " " .. Content.ferry.crossed .. " " .. fr.crossed[name]
        end
        self:text_block(276, 448, { table.concat(counts, " · ") }, "small", "ink", 730)
        for i, name in ipairs(fr.order) do
            self:button(256 + (i - 1) * 156, 470, 148, 46, "ferry_name_" .. i, name, "small")
        end
    end
    self:button(520, 580, 240, 44, "page_back", Content.ferry.back, "body")
end

-- ---------- the timetable: the sixth leaf, working ----------
--
-- The ferry landing's great board, kept by the player's own
-- Timetable once the Ferryman Asleep has fallen: three named
-- ferry tasks — producer, transform, sink, in the Ferry
-- Queue's shape — are scheduled by the player's program,
-- and the board shows the honest status ledger and the
-- rotation the scheduler actually ran. A cancelled task's
-- cleanup is counted, exactly once, on the board.

local TIMETABLE_TASKS = { "producer", "transform", "sink" }

function App:open_timetable()
    local tb = { state = "closed", result = nil }
    if self.state.sealed[Boss6.id] then
        local act = Boss6.acts[2]
        local source = self.state.drafts[act.id]
        local env = source and Gate.load_program(act, source)
        if env then
            local ok, kept = pcall(function()
                local tt = env.Timetable.new()
                local function task(name, values)
                    local cleaned = 0
                    tt:add(name, 1, function()
                        for _, v in ipairs(values) do
                            coroutine.yield(v)
                        end
                    end, function()
                        cleaned = cleaned + 1
                    end)
                    return function()
                        return cleaned
                    end
                end
                local probes = {}
                probes.producer = task("producer", { "rope", "lamp" })
                probes.transform = task("transform", { "coiled" })
                probes.sink = task("sink", { "stored" })
                return { tt = tt, probes = probes }
            end)
            if ok and type(kept) == "table" then
                tb.state = "open"
                tb.tt = kept.tt
                tb.probes = kept.probes
                tb.trace = nil
            else
                tb.state = "broken"
            end
        else
            tb.state = "broken"
        end
    end
    self.timetable = tb
    self:log("timetable " .. tb.state)
    self:go("timetable")
end

function App:timetable_cancel(name)
    local tb = self.timetable
    local ok = tb.tt:cancel(name)
    if ok == true then
        tb.result = name
        self:log("timetable cancel " .. name)
    end
end

function App:timetable_run()
    local tb = self.timetable
    tb.trace = tb.tt:run()
    tb.result = "ran"
    self:log("timetable run")
end

function App:render_timetable()
    local tb = self.timetable
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 150)
    self:plate(240, 90, 800, 560)
    self.p.draw_text(276, 120, Content.timetable.title, "display", "ink_blue")
    if tb.state == "closed" then
        self:text_block(276, 176, Content.timetable.closed_lines, "body", "ink", 730)
    elseif tb.state == "broken" then
        self:text_block(276, 176, Content.timetable.broken_lines, "body", "ink", 730)
    else
        local y = self:text_block(276, 176, Content.timetable.open_intro, "body", "ink", 730, 28)
        y = self:text_block(276, y + 10, { Content.timetable.ledger_label }, "body", "ink", 730, 28)
        y = self:text_block(276, y + 2, { tb.tt:ledger() }, "body_bold", "ink_blue", 730, 28)
        local counts = {}
        for _, name in ipairs(TIMETABLE_TASKS) do
            counts[#counts + 1] = name .. " " .. Content.timetable.cleanups .. " " .. tb.tt:cleanups(name)
        end
        y = self:text_block(276, y + 2, { table.concat(counts, " · ") }, "body", "ink", 730, 28)
        if tb.trace then
            y = self:text_block(276, y + 10, { Content.timetable.trace_label }, "body", "ink", 730, 28)
            y = self:text_block(276, y + 2, { tb.trace }, "body_bold", "ink_blue", 730, 28)
        end
        if tb.result == "ran" then
            self:text_block(276, y + 6, { Content.timetable.ran_line }, "body_bold", "ink_blue", 730, 28)
        elseif tb.result then
            self:text_block(
                276,
                y + 6,
                { tb.result .. " " .. Content.timetable.cancelled_line },
                "body_bold",
                "ink_blue",
                730,
                28
            )
        end
        for i, name in ipairs(TIMETABLE_TASKS) do
            self:button(256 + (i - 1) * 156, 530, 148, 46, "tt_name_" .. i, name, "small")
        end
        self:button(724, 530, 200, 46, "tt_run", Content.timetable.run_button, "small")
    end
    self:button(520, 584, 240, 44, "page_back", Content.timetable.back, "body")
end

-- ---------- the customs house: the seventh leaf, working ----------
--
-- The Weaver's station at the gorge road's end, kept by the
-- player's own Loom once the Weaver's Snare has fallen: three
-- chalked waybills off the morning cart, and the Loom laid on
-- each in turn — one shown in order, field by field; one
-- struck by the Redaction Office, its strikes counted; one
-- refused, naming the field that failed. The Loom in the
-- world is the Loom from the gate: nothing here re-judges it.

function App:open_customs_house()
    local ch = { state = "closed", picked = nil }
    if self.state.sealed[Boss7.id] then
        local act = Boss7.acts[2]
        local source = self.state.drafts[act.id]
        local env = source and Gate.load_program(act, source)
        if env and type(env.Loom) == "table" then
            local ok, kept = pcall(function()
                local f = env.Loom.parse('WB/1/O | 0007 | Ashford | Mill | 12 @ 100 | ""')
                return type(f) == "table" and f.number == "0007"
            end)
            if ok and kept then
                ch.state = "open"
                ch.loom = env.Loom
            else
                ch.state = "broken"
            end
        else
            ch.state = "broken"
        end
    end
    self.customs = ch
    self:log("customs " .. ch.state)
    self:go("customs")
end

function App:customs_inspect(i)
    self.customs.picked = i
    self:log("customs sample " .. i)
end

function App:render_customs_house()
    local ch = self.customs
    local C = Content.customs_house
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 150)
    self:plate(240, 90, 800, 560)
    self.p.draw_text(276, 120, C.title, "display", "ink_blue")
    if ch.state == "closed" then
        self:text_block(276, 176, C.closed_lines, "body", "ink", 730)
    elseif ch.state == "broken" then
        self:text_block(276, 176, C.broken_lines, "body", "ink", 730)
    else
        local y = self:text_block(276, 176, C.open_intro, "body", "ink", 730, 28)
        if ch.picked then
            local line = C.samples[ch.picked]
            local head = "Waybill № " .. C.sample_numbers[ch.picked]
            local f, err = ch.loom.parse(line)
            if not f then
                y = self:text_block(
                    276,
                    y + 10,
                    { head .. " " .. C.refused:format(err) },
                    "body_bold",
                    "ink_blue",
                    730,
                    28
                )
            else
                local struck, strikes = ch.loom.redact(f.note)
                if strikes > 0 then
                    y = self:text_block(
                        276,
                        y + 10,
                        { head .. " " .. C.struck:format(strikes) },
                        "body_bold",
                        "ink_blue",
                        730,
                        28
                    )
                else
                    y = self:text_block(
                        276,
                        y + 10,
                        { head .. " " .. C.verdict_in_order },
                        "body_bold",
                        "ink_blue",
                        730,
                        28
                    )
                end
                self:text_block(
                    276,
                    y + 2,
                    { C.fields_line:format(f.from, f.to, f.count, tostring(f.weight), struck) },
                    "body",
                    "ink",
                    730,
                    28
                )
            end
        end
        for i = 1, 3 do
            self:button(256 + (i - 1) * 248, 530, 236, 46, "ch_sample_" .. i, "№ " .. C.sample_numbers[i], "small")
        end
    end
    self:button(520, 584, 240, 44, "page_back", C.back, "body")
end

-- ---------- the key room: the eighth leaf, working ----------
--
-- The Registrar's station at the guildhall's far end, kept by
-- the player's own Host once the House of Borrowed Rooms has
-- fallen: three guests off the morning road, and the Host laid
-- on each in turn — one at work in its room, its greeting
-- heard and the book counted; one refused at the door, the
-- refusal carried whole; one departed before the inspection,
-- its name struck and its room with it. The Host in the world
-- is the Host from the gate: nothing here re-judges it.

function App:open_key_room()
    local kr = { state = "closed", picked = nil }
    if self.state.sealed[Boss8.id] then
        local act = Boss8.acts[2]
        local source = self.state.drafts[act.id]
        local env = source and Gate.load_program(act, source)
        if env and type(env.Host) == "table" and type(env.Host.new) == "function" then
            local ok, kept = pcall(function()
                local host = env.Host.new()
                local admitted = host:admit("probe", 'return { ping = function() return "pong" end }', {})
                if not admitted then
                    return false
                end
                local answer = host:call("probe", "ping")
                host:unload("probe")
                return answer == "pong"
            end)
            if ok and kept then
                kr.state = "open"
                kr.host = env.Host.new()
            else
                kr.state = "broken"
            end
        else
            kr.state = "broken"
        end
    end
    self.key_room = kr
    self:log("keyroom " .. kr.state)
    self:go("keyroom")
end

function App:key_room_inspect(i)
    self.key_room.picked = i
    self:log("keyroom sample " .. i)
end

function App:render_key_room()
    local kr = self.key_room
    local C = Content.key_room
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 150)
    self:plate(240, 90, 800, 560)
    self.p.draw_text(276, 120, C.title, "display", "ink_blue")
    if kr.state == "closed" then
        self:text_block(276, 176, C.closed_lines, "body", "ink", 730)
    elseif kr.state == "broken" then
        self:text_block(276, 176, C.broken_lines, "body", "ink", 730)
    else
        local y = self:text_block(276, 176, C.open_intro, "body", "ink", 730, 28)
        if kr.picked then
            local sample = C.samples[kr.picked]
            local head = "Guest № " .. C.sample_numbers[kr.picked]
            local host = kr.host
            if host:room_of(sample.name) then
                host:unload(sample.name)
            end
            if kr.picked == 3 then
                host:admit(sample.name, sample.source, sample.grants)
                host:unload(sample.name)
                y = self:text_block(276, y + 10, { head .. " " .. C.departed }, "body_bold", "ink_blue", 730, 28)
            else
                local admitted, aerr = host:admit(sample.name, sample.source, sample.grants)
                if not admitted then
                    y = self:text_block(
                        276,
                        y + 10,
                        { head .. " " .. C.refused:format(tostring(aerr)) },
                        "body_bold",
                        "ink_blue",
                        730,
                        28
                    )
                else
                    local answer = host:call(sample.name, sample.call)
                    y = self:text_block(
                        276,
                        y + 10,
                        { head .. " " .. C.verdict_working },
                        "body_bold",
                        "ink_blue",
                        730,
                        28
                    )
                    self:text_block(
                        276,
                        y + 2,
                        { C.fields_line:format(C.sample_numbers[kr.picked], tostring(answer), #host:guests()) },
                        "body",
                        "ink",
                        730,
                        28
                    )
                end
            end
        end
        for i = 1, 3 do
            self:button(256 + (i - 1) * 248, 530, 236, 46, "kr_sample_" .. i, "№ " .. C.sample_numbers[i], "small")
        end
    end
    self:button(520, 584, 240, 44, "page_back", C.back, "body")
end

-- ---------- the dry store: the tenth leaf, working ----------
--
-- The Registrar's station at the guildhall's far end, kept by
-- the player's own Dry Ledger once The Dry Ledger has fallen:
-- three books off the morning road rest on an in-memory shelf
-- the store builds fresh each visit — an old book, migrated
-- one named step at a time; a current book, opened as written;
-- a book from the future, refused with dignity. The Ledger in
-- the world is the Ledger from the gate: nothing here re-judges
-- it, and the shelf is a table, not a file.

function App:open_store()
    local store = { state = "closed", picked = nil }
    if self.state.sealed[Boss10.id] then
        local act = Boss10.acts[2]
        local source = self.state.drafts[act.id]
        local env = source and Gate.load_program(act, source)
        if env and type(env.Ledger) == "table" and type(env.Ledger.load) == "function" then
            local files = {}
            for i, sample in ipairs(Content.store.samples) do
                files["book" .. i] = sample.text
            end
            local fs = { files = files }
            function fs.read(name)
                local text = fs.files[name]
                if text == nil then
                    return nil, "no file"
                end
                return text
            end
            function fs.write(name, text)
                fs.files[name] = text
                return true
            end
            function fs.rename(old, new)
                if fs.files[old] == nil then
                    return nil, "no stage"
                end
                fs.files[new] = fs.files[old]
                fs.files[old] = nil
                return true
            end
            store.state, store.fs, store.load = "open", fs, env.Ledger.load
        else
            store.state = "broken"
        end
    end
    self.store = store
    self:log("store " .. store.state)
    self:go("store")
end

function App:store_inspect(i)
    local store = self.store
    if not store or store.state ~= "open" or not Content.store.samples[i] then
        return
    end
    local ok, doc, err = pcall(store.load, store.fs, "book" .. i)
    if ok and type(doc) == "table" then
        store.report = doc.guest .. "|" .. doc.days .. "|" .. doc.toll
    elseif ok then
        store.report = "refused"
    else
        store.state = "broken"
        return
    end
    store.picked = i
    self:log("store sample " .. i .. " " .. store.report)
end

function App:render_store()
    local store, C = self.store, Content.store
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 150)
    self:plate(240, 90, 800, 560)
    self.p.draw_text(276, 120, C.title, "display", "ink_blue")
    if store.state == "closed" then
        self:text_block(276, 176, C.closed_lines, "body", "ink", 730)
    elseif store.state == "broken" then
        self:text_block(276, 176, C.broken_lines, "body", "ink", 730)
    else
        self:text_block(276, 176, C.open_lines, "body", "ink", 730)
        if store.report then
            self:text_block(276, 320, { store.report }, "small", "ink_blue", 730)
        end
        for i, sample in ipairs(C.samples) do
            self:button(256 + (i - 1) * 248, 530, 236, 46, "store_sample_" .. i, sample.label, "small")
        end
    end
    self:button(520, 580, 240, 44, "page_back", Content.gate.to_hall, "body")
end

-- The Night Garden works in the field on the same terms: the
-- player's own Gardener's Measure once The Feast That Eats the
-- House has fallen. Three nights off the road rest in the
-- garden — a calm night, a flood night, a long night — each
-- generated by the contract's own stick law from its stated
-- seed, and run through a fresh clerk of the player's Measure.
-- The line the garden shows is the clerk's closed report:
-- sticks, turned away, and the bound that fired, or "held".

function App:open_garden()
    local garden = { state = "closed", picked = nil }
    if self.state.sealed[Boss11.id] then
        local act = Boss11.acts[2]
        local source = self.state.drafts[act.id]
        local env = source and Gate.load_program(act, source)
        if env and type(env.Measure) == "table" and type(env.Measure.clerk) == "function" then
            garden.state, garden.measure = "open", env.Measure
        else
            garden.state = "broken"
        end
    end
    self.garden = garden
    self:log("garden " .. garden.state)
    self:go("garden")
end

function App:garden_inspect(i)
    local garden = self.garden
    if not garden or garden.state ~= "open" or not Content.garden.samples[i] then
        return
    end
    local sample = Content.garden.samples[i]
    local sticks = {}
    local x = sample.seed
    for n = 1, sample.sticks do
        x = (x * 1103515245 + 12345) % 2147483648
        sticks[n] = x % 256
    end
    local ok, clerk = pcall(garden.measure.clerk)
    if not ok or type(clerk) ~= "table" then
        garden.state = "broken"
        return
    end
    local wok, admitted = pcall(clerk.watch, clerk, sticks)
    local cok, report = pcall(clerk.close, clerk)
    if not wok or admitted == nil or not cok or type(report) ~= "table" then
        garden.state = "broken"
        return
    end
    garden.report = (report.admitted + report.turned) .. "|" .. report.turned .. "|" .. (report.bound or "held")
    garden.picked = i
    self:log("garden sample " .. i .. " " .. garden.report)
end

function App:render_garden()
    local garden, C = self.garden, Content.garden
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 150)
    self:plate(240, 90, 800, 560)
    self.p.draw_text(276, 120, C.title, "display", "ink_blue")
    if garden.state == "closed" then
        self:text_block(276, 176, C.closed_lines, "body", "ink", 730)
    elseif garden.state == "broken" then
        self:text_block(276, 176, C.broken_lines, "body", "ink", 730)
    else
        self:text_block(276, 176, C.open_lines, "body", "ink", 730)
        if garden.report then
            self:text_block(276, 320, { garden.report }, "small", "ink_blue", 730)
        end
        for i, sample in ipairs(C.samples) do
            self:button(256 + (i - 1) * 248, 530, 236, 46, "garden_sample_" .. i, sample.label, "small")
        end
    end
    self:button(520, 580, 240, 44, "page_back", Content.gate.to_hall, "body")
end

-- ---------- codex, chronicle, completion ----------

-- The ninth leaf works in the field: the player's Bell diagnoses real
-- inscriptions. A damaged saved draft refuses honestly, without a re-gate.
function App:open_bell()
    local bell = { state = "closed" }
    if self.state.sealed[Boss9.id] then
        local act = Boss9.acts[2]
        local source = self.state.drafts[act.id]
        local env = source and Gate.load_program(act, source)
        if env and type(env.Bell) == "table" and type(env.Bell.run) == "function" then
            local ok, report = pcall(env.Bell.run, {})
            if ok and type(report) == "table" and report.text == "" and type(report.entries) == "table" then
                bell.state, bell.run = "open", env.Bell.run
            else
                bell.state = "broken"
            end
        else
            bell.state = "broken"
        end
    end
    self.bell = bell
    self:log("bell " .. bell.state)
    self:go("bell")
end

function App:bell_inspect(i)
    local bell = self.bell
    if not bell or bell.state ~= "open" or not Content.bell.samples[i] then
        return
    end
    local sample = Content.bell.samples[i]
    local ok, report = pcall(bell.run, { { name = sample.name, source = sample.source } })
    if not ok or type(report) ~= "table" or type(report.text) ~= "string" then
        bell.state = "broken"
    else
        bell.picked, bell.report = i, report.text
        self:log("bell sample " .. i .. " " .. report.text)
    end
end

function App:render_bell()
    local bell, C = self.bell, Content.bell
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 150)
    self:plate(240, 90, 800, 560)
    self.p.draw_text(276, 120, C.title, "display", "ink_blue")
    if bell.state == "closed" then
        self:text_block(276, 176, C.closed_lines, "body", "ink", 730)
    elseif bell.state == "broken" then
        self:text_block(276, 176, C.broken_lines, "body", "ink", 730)
    else
        self:text_block(276, 176, C.open_lines, "body", "ink", 730)
        if bell.report then
            self:text_block(276, 320, { bell.report }, "small", "ink_blue", 730)
        end
        for i, sample in ipairs(C.samples) do
            self:button(256 + (i - 1) * 248, 530, 236, 46, "bell_sample_" .. i, sample.label, "small")
        end
    end
    self:button(520, 580, 240, 44, "page_back", Content.gate.to_hall, "body")
end

-- ---------- the district: the Tablewright's Yard ----------

function App:district_entries()
    local entries = {}
    for _, l in ipairs(Levels) do
        if l.domain == "g1" then
            entries[#entries + 1] = { level = l, boss = false }
        end
    end
    entries[#entries + 1] = { level = BossG1, boss = true }
    return entries
end

function App:render_district()
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 90)
    -- The Tablewright, at the left of the yard.
    self:plate(36, 36, 300, 560)
    self.p.draw_text(52, 60, Content.district_g1.master_title, "display", "ink_blue")
    self:text_block(52, 110, Content.district_g1.master_lines, "body", "ink", 268)
    -- The district board: the same rows the hall uses, so a
    -- commission is reached the same way in either geography.
    local bx, by, bw = 372, 36, 872
    self:plate(bx, by, bw, 560)
    self.p.draw_text(bx + 28, by + 18, Content.district_g1.title, "display", "ink_blue")
    self.p.draw_text(bx + 28, by + 64, Content.district_g1.board_note, "small", "ink")
    local y = by + 104
    for _, e in ipairs(self:district_entries()) do
        local l = e.level
        local label, status, locked = nil, "", false
        if e.boss then
            if self:is_done(l) then
                label = l.title .. " — fallen"
                status = Content.hub.practice_mark
            elseif self:boss_unlocked(l) then
                label = Content.district_g1.boss_open
            else
                label = Content.district_g1.boss_locked
                status = "locked"
                locked = true
            end
        else
            label = ("Level %d — %s (%s)"):format(l.number, l.title, l.mechanism)
            status = self.state.sealed[l.id] and Content.hub.practice_mark or ""
        end
        self:button(bx + 28, y, bw - 56, 62, "board_" .. l.id, label, "body")
        if status ~= "" then
            self.p.draw_text(bx + 44, y + 40, status, "small", locked and "amber" or "leaf")
        end
        y = y + 76
    end
    self:button(bx + 28, 520, 150, 46, "district_engine", Content.district_g1.engine_button, "small")
    self:button(bx + 190, 520, 150, 46, "district_leaf", Content.district_g1.leaf_button, "small")
    self:button(bx + 352, 520, 150, 46, "district_hall", Content.district_g1.hall_button, "small")
end

-- The Engine works in the field: the player's own Engine deals the
-- Yard's sample matches. A damaged saved draft refuses honestly.
function App:open_engine()
    local engine = { state = "closed" }
    if self.state.sealed[BossG1.id] then
        local act = BossG1.acts[2]
        local source = self.state.drafts[act.id]
        local env = source and Gate.load_program(act, source)
        if env and type(env.Engine) == "table" and type(env.Engine.new) == "function" then
            local ok, probe = pcall(env.Engine.new, Content.engine.samples[1].pack)
            if ok and type(probe) == "table" and type(probe.match) == "function" then
                engine.state, engine.new = "open", env.Engine.new
            else
                engine.state = "broken"
            end
        else
            engine.state = "broken"
        end
    end
    self.engine = engine
    self:log("engine " .. engine.state)
    self:go("engine")
end

function App:engine_inspect(i)
    local engine = self.engine
    if not engine or engine.state ~= "open" or not Content.engine.samples[i] then
        return
    end
    local sample = Content.engine.samples[i]
    local ok, built = pcall(engine.new, sample.pack)
    if not ok or type(built) ~= "table" or type(built.match) ~= "function" then
        engine.state = "broken"
        return
    end
    local mok, transcript = pcall(built.match, built, sample.frames)
    if not mok or type(transcript) ~= "string" then
        engine.state = "broken"
        return
    end
    engine.picked = i
    engine.report = transcript:match("([^\n]*)$")
    self:log("engine sample " .. i .. " " .. engine.report)
end

function App:render_engine()
    local engine, C = self.engine, Content.engine
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 150)
    self:plate(240, 90, 800, 560)
    self.p.draw_text(276, 120, C.title, "display", "ink_blue")
    if engine.state == "closed" then
        self:text_block(276, 176, C.closed_lines, "body", "ink", 730)
    elseif engine.state == "broken" then
        self:text_block(276, 176, C.broken_lines, "body", "ink", 730)
    else
        self:text_block(276, 176, C.open_lines, "body", "ink", 730)
        if engine.report then
            self:text_block(276, 320, { engine.report }, "small", "ink_blue", 730)
        end
        for i, sample in ipairs(C.samples) do
            self:button(256 + (i - 1) * 248, 530, 236, 46, "engine_sample_" .. i, sample.label, "small")
        end
    end
    self:button(520, 580, 240, 44, "engine_back", C.back, "body")
end

function App:render_gleaf()
    local C = Content.codex_g1
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 150)
    self:plate(240, 90, 800, 560)
    self.p.draw_text(276, 120, C.title, "display", "ink_blue")
    if self.state.sealed[BossG1.id] then
        local y = 176
        self.p.draw_text(276, y, C.entry_title, "body_bold", "ink")
        y = self:text_block(276, y + 34, C.lines, "body", "ink", 730, 30)
        self:text_block(276, y + 8, { C.loot_line }, "body_bold", "ink_blue", 730, 30)
    else
        self:text_block(276, 176, C.blank_lines, "body", "ink", 730)
    end
    self:button(520, 580, 240, 44, "gleaf_back", Content.engine.back, "body")
end

function App:render_codex()
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 150)
    self:plate(240, 90, 800, 560)
    local have1 = self.state.boss_done
    local have2 = self.state.sealed[Boss2.id] or false
    local have3 = self.state.sealed[Boss3.id] or false
    local have4 = self.state.sealed[Boss4.id] or false
    local have5 = self.state.sealed[Boss5.id] or false
    local have6 = self.state.sealed[Boss6.id] or false
    local have7 = self.state.sealed[Boss7.id] or false
    local have8 = self.state.sealed[Boss8.id] or false
    local have9 = self.state.sealed[Boss9.id] or false
    local have10 = self.state.sealed[Boss10.id] or false
    local have11 = self.state.sealed[Boss11.id] or false
    if
        not have11
        and not have10
        and not have1
        and not have2
        and not have3
        and not have4
        and not have5
        and not have6
        and not have7
        and not have8
        and not have9
    then
        self.p.draw_text(276, 120, Content.codex_empty.title, "display", "ink_blue")
        self.p.draw_text(276, 152, Content.codex_empty.spread, "small", "ink")
        self:text_block(276, 176, Content.codex_empty.lines, "body", "ink", 730)
    else
        local leaves = {}
        if have1 then
            leaves[#leaves + 1] = Content.codex_d1
        end
        if have2 then
            leaves[#leaves + 1] = Content.codex_d2
        end
        if have3 then
            leaves[#leaves + 1] = Content.codex_d3
        end
        if have4 then
            leaves[#leaves + 1] = Content.codex_d4
        end
        if have5 then
            leaves[#leaves + 1] = Content.codex_d5
        end
        if have6 then
            leaves[#leaves + 1] = Content.codex_d6
        end
        if have7 then
            leaves[#leaves + 1] = Content.codex_d7
        end
        if have8 then
            leaves[#leaves + 1] = Content.codex_d8
        end
        if have9 then
            leaves[#leaves + 1] = Content.codex_d9
        end
        if have10 then
            leaves[#leaves + 1] = Content.codex_d10
        end
        if have11 then
            leaves[#leaves + 1] = Content.codex_d11
        end
        local spread
        if #leaves >= 11 then
            spread = Content.codex_eleven.spread
        elseif #leaves >= 10 then
            spread = Content.codex_ten.spread
        elseif #leaves >= 9 then
            spread = Content.codex_nine.spread
        elseif #leaves >= 8 then
            spread = Content.codex_eight.spread
        elseif #leaves >= 7 then
            spread = Content.codex_seven.spread
        elseif #leaves >= 6 then
            spread = Content.codex_six.spread
        elseif #leaves >= 5 then
            spread = Content.codex_five.spread
        elseif #leaves >= 4 then
            spread = Content.codex_all.spread
        elseif #leaves >= 3 then
            spread = Content.codex_many.spread
        elseif #leaves == 2 then
            spread = Content.codex_both.spread
        else
            spread = leaves[1].spread
        end
        -- One leaf open at a time, chosen by its tab: a filled
        -- leaf is a page, not a paragraph, and four pages no
        -- longer pretend to fit on one plate.
        local sel = self.codex_leaf or #leaves
        if sel > #leaves then
            sel = #leaves
        end
        local leaf = leaves[sel]
        self.p.draw_text(276, 120, leaf.title, "display", "ink_blue")
        self.p.draw_text(276, 152, spread, "small", "ink")
        local numerals = { "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI" }
        local tab_w = #leaves >= 11 and 66 or #leaves >= 10 and 72 or #leaves == 9 and 80 or 92
        for i = 1, #leaves do
            self:button(276 + (i - 1) * tab_w, 172, tab_w - 4, 34, "codex_leaf_" .. i, "Leaf " .. numerals[i], "small")
        end
        local y = 232
        self.p.draw_text(276, y, leaf.entry_title, "body_bold", "ink")
        y = self:text_block(276, y + 34, leaf.lines, "body", "ink", 730, 30)
        y = self:text_block(276, y + 8, { leaf.loot_line }, "body_bold", "ink_blue", 730, 30)
    end
    self:button(520, 580, 240, 44, "page_back", Content.gate.to_hall, "body")
end

function App:render_chronicle()
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 150)
    self:plate(240, 40, 800, 680)
    self.p.draw_text(276, 100, Content.chronicle.title, "display", "ink_blue")
    local y = 130
    local any = false
    local keys = {
        "d1l1",
        "d1l2",
        "d1l3",
        "d1boss",
        "d2l1",
        "d2l2",
        "d2l3",
        "d2boss",
        "d3l1",
        "d3l2",
        "d3l3",
        "d3boss",
        "d4l1",
        "d4l2",
        "d4l3",
        "d4boss",
        "d5l1",
        "d5l2",
        "d5l3",
        "d5boss",
        "d6l1",
        "d6l2",
        "d6l3",
        "d6boss",
        "d7l1",
        "d7l2",
        "d7l3",
        "d7boss",
        "d8l1",
        "d8l2",
        "d8l3",
        "d8boss",
        "d9l1",
        "d9l2",
        "d9l3",
        "d9boss",
        "d10l1",
        "d10l2",
        "d10l3",
        "d10boss",
        "d11l1",
        "d11l2",
        "d11l3",
        "d11boss",
        "g1l1",
        "g1l2",
        "g1l3",
        "g1boss",
    }
    local page = self.chronicle_page or 1
    local first, last = page == 1 and 1 or 17, page == 1 and 16 or #keys
    for i = first, last do
        local id = keys[i]
        local done = (id == "d1boss") and self.state.boss_done or self.state.sealed[id]
        if done then
            any = true
            y = self:text_block(276, y, { "✓ " .. Content.chronicle[id] }, "small", "ink", 730, 15)
        end
    end
    if not any then
        y = self:text_block(276, y, { Content.chronicle.empty }, "body", "ink", 730)
    elseif
        self.state.boss_done
        or self.state.sealed[Boss2.id]
        or self.state.sealed[Boss3.id]
        or self.state.sealed[Boss4.id]
        or self.state.sealed[Boss5.id]
        or self.state.sealed[Boss6.id]
        or self.state.sealed[Boss7.id]
        or self.state.sealed[Boss8.id]
        or self.state.sealed[Boss9.id]
        or self.state.sealed[Boss10.id]
        or self.state.sealed[Boss11.id]
    then
        y = self:text_block(276, y + 6, { Content.chronicle.closing }, "small", "ink_blue", 730, 15)
    end
    self:button(276, 656, 220, 44, "chronicle_page", page == 1 and "Later Domains" or "Earlier Domains", "body")
    self:button(520, 656, 240, 44, "page_back", Content.gate.to_hall, "body")
end

function App:render_completion()
    local c = self.completion or Content.completion
    self.p.draw_image("town", 0, 0, W, H, 255)
    self.p.draw_rect(0, 0, W, H, "ink", 130)
    self:plate(240, 150, 800, 430)
    local tw = self.p.measure(c.title, "display")
    self.p.draw_text(math.floor((W - tw) / 2), 190, c.title, "display", "ink_blue")
    self:text_block(300, 260, c.lines, "body", "ink", 680)
    self:button(340, 640, 280, 48, "completion_chronicle", Content.hub.chronicle_button, "body")
    self:button(660, 640, 280, 48, "completion_title", c.to_title, "body")
end

-- ---------- dispatch ----------

function App:on_button(id)
    if self.dialogue then
        if id == "dlg_next" then
            self:advance_dialogue()
        end
        return
    end
    if id == "motion_full" then
        self:choose_motion("full")
    elseif id == "motion_reduced" then
        self:choose_motion("reduced")
    elseif id == "title_begin" then
        self:title_begin()
    elseif id == "title_motion" then
        self.state.settings.motion = self.state.settings.motion == "full" and "reduced" or "full"
        self:persist()
    elseif id:sub(1, 6) == "board_" then
        local level = level_by_id(id:sub(7))
        if level then
            if not self:domain_open(level.domain) then
                return
            end
            if level.acts and not self:boss_unlocked(level) and not self:is_done(level) then
                return
            end
            self:start_commission(level)
        end
    elseif
        id == "hub_domain_1"
        or id == "hub_domain_2"
        or id == "hub_domain_3"
        or id == "hub_domain_4"
        or id == "hub_domain_5"
        or id == "hub_domain_6"
        or id == "hub_domain_7"
        or id == "hub_domain_8"
        or id == "hub_domain_9"
        or id == "hub_domain_10"
        or id == "hub_domain_11"
    then
        self.hub_domain = tonumber(id:sub(12))
        self:log("hub domain " .. self.hub_domain)
    elseif id == "chronicle_page" then
        self.chronicle_page = (self.chronicle_page or 1) == 1 and 2 or 1
    elseif id == "hub_bell" then
        self:open_bell()
    elseif id == "hub_store" then
        self:open_store()
    elseif id == "hub_garden" then
        self:open_garden()
    elseif id:sub(1, 13) == "store_sample_" then
        if self.store and self.store.state == "open" then
            self:store_inspect(tonumber(id:sub(14)))
        end
    elseif id:sub(1, 14) == "garden_sample_" then
        if self.garden and self.garden.state == "open" then
            self:garden_inspect(tonumber(id:sub(15)))
        end
    elseif id:sub(1, 12) == "bell_sample_" then
        self:bell_inspect(tonumber(id:sub(13)))
    elseif id == "hub_district_g1" then
        if self:domain_open("g1") then
            self:go("district")
        end
    elseif id == "district_engine" then
        self:open_engine()
    elseif id:sub(1, 14) == "engine_sample_" then
        self:engine_inspect(tonumber(id:sub(15)))
    elseif id == "engine_back" then
        self:go("district")
    elseif id == "district_leaf" then
        self:go("gleaf")
    elseif id == "gleaf_back" then
        self:go("district")
    elseif id == "district_hall" then
        self:go("hub")
    elseif id == "hub_codex" then
        self:go("codex")
    elseif id:sub(1, 11) == "codex_leaf_" then
        self.codex_leaf = tonumber(id:sub(12))
        self:log("codex leaf " .. tostring(self.codex_leaf))
    elseif id == "hub_chronicle" then
        self:go("chronicle")
    elseif id == "hub_guestbook" then
        self:open_guest_book()
    elseif id == "hub_inndesk" then
        self:open_inn_desk()
    elseif id == "hub_letterbox" then
        self:open_letter_box()
    elseif id == "hub_mirrorroom" then
        self:open_mirror_room()
    elseif id == "hub_ferry_board" then
        self:open_ferry()
    elseif id == "hub_timetable_board" then
        self:open_timetable()
    elseif id == "hub_customs_board" then
        self:open_customs_house()
    elseif id == "hub_key_room_board" then
        self:open_key_room()
    elseif id:sub(1, 10) == "kr_sample_" then
        if self.key_room and self.key_room.state == "open" then
            self:key_room_inspect(tonumber(id:sub(11)))
        end
    elseif id:sub(1, 10) == "ch_sample_" then
        if self.customs and self.customs.state == "open" then
            self:customs_inspect(tonumber(id:sub(11)))
        end
    elseif id:sub(1, 8) == "tt_name_" then
        local name = TIMETABLE_TASKS[tonumber(id:sub(9))]
        if name and self.timetable and self.timetable.state == "open" then
            self:timetable_cancel(name)
        end
    elseif id == "tt_run" then
        if self.timetable and self.timetable.state == "open" then
            self:timetable_run()
        end
    elseif id:sub(1, 11) == "ferry_name_" then
        local name = self.ferry and self.ferry.order and self.ferry.order[tonumber(id:sub(12))]
        if name and self.ferry.state == "open" then
            self:ferry_press(name)
        end
    elseif id:sub(1, 8) == "mr_name_" then
        local spec = Content.mirror_room.creatures[tonumber(id:sub(9))]
        if spec and self.mirror_room and self.mirror_room.state == "open" then
            self:mirror_room_press(spec.name)
        end
    elseif id:sub(1, 8) == "gb_name_" then
        local name = GUEST_BOOK_NAMES[tonumber(id:sub(9))]
        if name and self.guest_book and self.guest_book.state == "open" then
            self:guest_book_lookup(name)
        end
    elseif id:sub(1, 8) == "lb_name_" then
        local name = LETTER_BOX_NAMES[tonumber(id:sub(9))]
        if name and self.letter_box and self.letter_box.state == "open" then
            self:letter_box_press(name)
        end
    elseif id:sub(1, 10) == "desk_name_" then
        local name = INN_DESK_GUESTS[tonumber(id:sub(11))]
        if name and self.inn_desk and self.inn_desk.state == "open" then
            self:inn_desk_press(name)
        end
    elseif id == "demo_next" then
        self:demo_advance()
    elseif id == "ed_run" then
        self:run_gate()
    elseif id == "ed_back" then
        self:ed_persist_drafts()
        self:go("hub")
    elseif id == "ed_contract" then
        self.editor.show_contract = true
    elseif id == "ed_contract_close" then
        self.editor.show_contract = false
    elseif id == "ed_hint" then
        local act = self:ed_act()
        local used = self.state.hints_used[act.id] or 0
        if used < #act.hints then
            used = used + 1
            self.state.hints_used[act.id] = used
            self.editor.hint_text = act.hints[used]
            self:persist()
        end
    elseif id:sub(1, 6) == "ed_tab" then
        self.editor.act = tonumber(id:sub(7))
    elseif id:sub(1, 6) == "token_" then
        local tok = TOKENS[tonumber(id:sub(7))]
        if tok then
            self:editor_text(tok)
        end
    elseif id == "gate_primary" then
        if self.gate_view.level.acts and not self.practice then
            self.codex_leaf = nil
            self.completion = (self.gate_view.level.id == Boss11.id and Content.completion_d11)
                or (self.gate_view.level.id == Boss10.id and Content.completion_d10)
                or (self.gate_view.level.id == BossG1.id and Content.completion_g1)
                or (self.gate_view.level.id == Boss9.id and Content.completion_d9)
                or (self.gate_view.level.id == Boss8.id and Content.completion_d8)
                or (self.gate_view.level.id == Boss7.id and Content.completion_d7)
                or (self.gate_view.level.id == Boss6.id and Content.completion_d6)
                or (self.gate_view.level.id == Boss5.id and Content.completion_d5)
                or (self.gate_view.level.id == Boss4.id and Content.completion_d4)
                or (self.gate_view.level.id == Boss3.id and Content.completion_d3)
                or (self.gate_view.level.id == Boss2.id and Content.completion_d2)
                or Content.completion
            self:go("completion")
        else
            self:go("hub")
        end
    elseif id == "gate_keeper" then
        self.p.sound("thud")
        self:start_effect("backlash_dim")
        self:go("backlash")
    elseif id == "gate_editor" or id == "backlash_editor" then
        self:backlash_to_editor()
    elseif id == "backlash_hall" then
        self:go("hub")
    elseif id == "page_back" then
        self:go("hub")
    elseif id == "completion_chronicle" then
        self:go("chronicle")
    elseif id == "completion_title" then
        self:go("title")
    end
end

function App:render()
    self.buttons = {}
    local s = self.screen
    if s == "motion" then
        self:render_motion()
    elseif s == "title" then
        self:render_title()
    elseif s == "arrival" then
        self:render_title()
    elseif s == "hub" or s == "commission" then
        self:render_hub()
    elseif s == "demo" then
        self:render_demo()
    elseif s == "editor" then
        self:render_editor()
    elseif s == "gate" then
        self:render_gate()
    elseif s == "backlash" then
        self:render_backlash()
    elseif s == "guestbook" then
        self:render_guest_book()
    elseif s == "inndesk" then
        self:render_inn_desk()
    elseif s == "letterbox" then
        self:render_letter_box()
    elseif s == "mirrorroom" then
        self:render_mirror_room()
    elseif s == "ferry" then
        self:render_ferry()
    elseif s == "timetable" then
        self:render_timetable()
    elseif s == "customs" then
        self:render_customs_house()
    elseif s == "bell" then
        self:render_bell()
    elseif s == "store" then
        self:render_store()
    elseif s == "district" then
        self:render_district()
    elseif s == "engine" then
        self:render_engine()
    elseif s == "gleaf" then
        self:render_gleaf()
    elseif s == "garden" then
        self:render_garden()
    elseif s == "keyroom" then
        self:render_key_room()
    elseif s == "codex" then
        self:render_codex()
    elseif s == "chronicle" then
        self:render_chronicle()
    elseif s == "completion" then
        self:render_completion()
    end
    if self.dialogue then
        self:render_dialogue()
    end
    self:render_effects()
end

return App
