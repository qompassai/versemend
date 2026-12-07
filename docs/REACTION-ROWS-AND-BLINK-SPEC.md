# Joint Reaction Rows + Blink — Specification (T3, 2026-12-07)

Spec tranche. This document specifies; it does not implement. The
row table of record is the specimen
`docs/specimens/reaction-rows/rows.lua` (63 rows, machine-checked —
see §5). A future wiring tranche lands the rows in `content.lua`
and the blink declaration beside `effects.lua`; nothing in this
spec changes shipped behaviour.

Deviations from PLAN.md named up front: the plan scoped T3 as game
code. The commissioning brief for this programme tranche scoped T3
as spec-only, so the code wiring (rows into `content.lua`, blink
into a presentation module) is the named follow-on, not this
tranche. The plan's transcript-determinism gate therefore does not
apply here — no game code moves — and applies in full to the
wiring tranche.

## 1. The joint row (STD-F6, drawn-stratum degradation)

A reaction is selected as ONE row, never as independent triggers:

    { master, domains, act,
      face,        -- panel census name, or "absent" (declared)
      face_status, -- shipped | candidate | absent
      body,        -- effects.lua curve name, or "absent" (declared)
      voice,       -- sound cue name, or "none"
      text }       -- citation of an existing line (grammar in §3)

Versemend's stratum is static drawn portraits, so the joint row
degrades honestly, per the standards synthesis's own degradation
rule for drawn strata: face = portrait variant name; body = the
presentation-effects curve the code attaches to the act, or
declared absent (there is no body carrier in a static-image
stratum, and none is invented); voice = the shipped sound cue;
text = the shipped line. STD-F6's invariant — one row selects all
channels jointly — is what the spec carries; the channels
themselves are the stratum's real ones.

## 2. Act vocabulary (13 acts, closed)

Learner acts, each verified against a shipped surface:

| Act | Surface of record |
|---|---|
| arrival | Content.arrival dialogue (title → first hearing) |
| commission_heard | app.lua start_commission: brief page, speaker = level.master |
| demo_page | demo cards, advance on demo_next |
| gate_pass | gate verdict passed (app.lua gate_view.passed) |
| gate_fail_test | gate verdict failed at a named test (first failing test's say) |
| gate_fail_leak | gate fail class `leak` (unstated surface) |
| gate_fail_budget | gate fail class `budget` (unbounded work) |
| gate_fail_load | gate fail class `load` (inscription did not run) |
| boss_fall | a domain boss level's gate passes |
| loot_kept | the domain's loot line is spoken (grimoire) |
| backlash_wake | the backlash screen (fail_say + attribution) |
| hub_idle | the hub: Keeper portrait + keeper_idle text (Keeper only) |
| hear_the_keeper | the "Hear the Keeper" path from gate/backlash (Keeper only, all domains) |

Two facts the census of surfaces exposed, recorded because the
rows make them visible:

- **The gate speaks with two voices today.** A test failure speaks
  the level's own per-test `say` (levels.lua, in the master's
  voice); the three fail classes (leak/budget/load) speak lines
  hardcoded in app.lua's gate code. Both are the master's reaction;
  the rows cite them by their real homes (`levels:tests.say`,
  `app:fail_say.<class>`). The wiring tranche should move the
  class lines into content.lua — content.lua's own header law says
  all in-game text lives there so the sanitization sweep has one
  throat. Named as a wiring-tranche duty, not done here.
- **"Hear the Keeper" is the Keeper's act for every domain.** The
  gate screen's button is literally hers whatever master taught
  the level, and the backlash attribution line names level.master
  while the button summons her. The rows record this as shipped:
  hear_the_keeper belongs to the Keeper of Lamps, domains = all,
  voice = thud, body = backlash_dim (both fired by that button's
  handler, app.lua).

## 3. Text citation grammar

Rows never carry line text; they cite it.

- `content:<path>` — a key in content.lua (e.g.
  `content:chronicle.d5boss`, `content:hub.keeper_idle`).
- `levels:<field>` — a field of the level record in levels.lua
  (`levels:brief`, `levels:demo`, `levels:tests.say`).
- `app:fail_say` / `app:fail_say.<class>` — the gate fail lines in
  app.lua (see §2, first fact).

**Finding: the joint row needs no new text.** Every act in the
vocabulary already has a shipped line in the master's voice. What
is missing from the game is not words — it is the face channel and
the row itself. No NEW: citations exist in the table; if a future
act needs a line, the citation is `NEW:<slug>` and the checker
rejects it until the line is authored into content.lua.

## 4. Face column and the five text-only masters

Only the Keeper of Lamps has a face carrier (the shipped
keeper.png, byte-identical to canon V1a, sha256 bc27dd5b…). Her
rows name panel census entries: keeper_neutral (the shipped image;
face_status shipped), keeper_weary and keeper_pleased
(face_status candidate — the T4 candidate panel, pending the
Owner's eye verdict; V1b/V1c are drift evidence and are never
sources).

For the Registrar, the Keeper of Mirrors, the Ferryman, the
Weaver, and the Clockmaker, face is "absent" in every row —
declared per STD-F5, not papered over. Their rows are still joint
rows: voice, body, and text select together. A portrait commission
for a text-only master is separate future work under identity
lock; this spec does not pre-authorise one.

Face assignment for the Keeper follows the act's valence as the
canon text carries it: pleased at gate_pass / boss_fall /
loot_kept; weary at the four fail acts, backlash_wake, and
hear_the_keeper; neutral elsewhere. These are recipe names over
the panel (STD-F1), not per-line art direction.

Portrait surface truth: today the Keeper's image is drawn on ONE
surface (the hub, app.lua render_hub). Dialogue, gate, and
backlash screens draw no portrait. The rows bind face for every
act regardless — the row is the selection contract; which
surfaces present a portrait is the wiring tranche's scope, and
the hub is the only surface where a face selection is visible
until that tranche lands.

## 5. Consistency gate (run, this tranche)

`rows.lua` was machine-checked against the live tree (checker in
the programme record, TRANCHE-T3.md):

- every master is one of the six of record; every act is in the
  closed vocabulary;
- every voice is a shipped cue (bell/lamp/page/thud) or "none";
- every body is an effects.lua curve or "absent";
- every face is a panel census name or "absent"; face_status
  agrees with the face (neutral → shipped, weary/pleased →
  candidate, absent → absent); no text-only master carries a face;
- every text citation resolves in content.lua / levels.lua /
  app.lua;
- completeness: all six masters carry the ten common acts; the
  Keeper carries her three singular acts. 63 rows, 0 errors.
- Planted control: a doctored copy (cue "gong", face
  "keeper_smug") fails the same checker with the defects named —
  the gate trips on bad rows, not only passes good ones.

Two shipped-behaviour corrections the checking surfaced, already
reflected in the table: loot lines live in content.lua, not
levels.lua (citation corrected); page_fade is defined in
effects.lua but never started by app.lua, so no row claims it —
it is named here as a defined-but-unfired curve the wiring
tranche may adopt for page turns, or strike.

## 6. Blink subsystem specification (STD-F2)

Blink is a declared subsystem or nothing. The caret blink in
app.lua is a text-editor UI element and is not character blink;
it is excluded by name.

Declaration (for the wiring tranche to land as data beside
effects.lua, in its shape):

    blink = {
        carrier = "keeper",          -- the pictured portrait
        frames = { open = "keeper_neutral", closed = "keeper_blink" },
        interval_s = { 2, 6 },       -- randomised, per STD-F2
        closed_s = 0.16,             -- closed dwell
        rng = "blink stream",        -- see determinism law below
        suppress_when = {
            "motion_reduced",        -- settings.motion == "reduced"
            "page_turn",             -- a dialogue advance within 250 ms
            "expression_held",       -- a non-neutral row face is held
            "keeper_off_screen",     -- any screen but the hub (today)
        },
    }

Laws:

- **Interval and duration** are STD-F2's convergent figures:
  randomised 2–6 s interval, ~0.16 s closed dwell (corpus anchors:
  mia Random(2,6) with suppression; the estate F4 fixture [2,6] s /
  0.16 s, gate-verified; Elven Watcher ~0.13 s).
- **Determinism:** game logic never reads a clock, and transcripts
  and saves must not learn about blinking. The blink schedule is
  presentation-layer only, drawn from its own seeded stream (the
  "blink stream"), seeded when the portrait is shown; it consumes
  no game RNG, writes no save field, and appears in no transcript.
  Twin-run determinism of the game record is therefore untouched
  by construction, and the wiring tranche's gate must prove it
  (selftest checksums identical with blink enabled).
- **Motion setting:** start_effect already refuses to fire under
  Motion: reduced; blink follows the same law (suppression rule
  motion_reduced). Under reduced motion the portrait holds still,
  entirely.
- **Photosafety:** blink is a localised eye-region change, not a
  full-field luminance swing; the §8.3 flash law (≤3 flashes/s,
  FLASH_SWING 0.08 full-field) does not bind it, and at a 2–6 s
  interval it could not trip it regardless. Declared so the
  exemption is a decision, not an oversight.
- **Suppression by expression:** while a reaction row holds a
  non-neutral face (weary/pleased), blink is suppressed — the
  expression is the event; the eyes' state is part of it (the
  candidate weary/pleased frames are drawn with their own lids).
  Blink frames exist only for the neutral face.

## 7. What the wiring tranche owes (named, not done)

1. `Content.reactions` in content.lua carrying these 63 rows;
   selection by (master, act) in app.lua at the surfaces named.
2. The three app.lua fail-class lines moved into content.lua.
3. The blink declaration landed as data + a presentation timer in
   the host render path, gated: selftest 549/0 with identical
   canonical checksums, twin-run byte-identical, and a planted
   control (a row naming a nonexistent cue must fail validation
   in the same session — the T3 checker is the prototype).
4. Portrait presentation on dialogue/gate/backlash surfaces is a
   separate decision (screen layout is the Owner's eye); the rows
   do not presume it.
