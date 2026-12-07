# Character Panel Census — Versemend (2026-12-07)

Census of record for character representation, counted mechanically
from this tree (`host/assets/`, `host/game/content.lua`,
`host/game/app.lua`). Method + planted control: see the tranche
record in the teaching-titles update programme
(`~/workspace/teaching-titles-update-20261207/versemend/`).

## Roster x representation

| Character | Role | Image in tree | Expression variants | Blink | Motion |
|---|---|---|---|---|---|
| Keeper of Lamps | Master D1, D3 | keeper.png (only character image) | 1 (static) | none | none |
| Registrar | Master D2, D8 | none | 0 | none | none |
| Keeper of Mirrors | Master D4 | none | 0 | none | none |
| Ferryman | Master D5, D6 | none | 0 | none | none |
| Weaver | Master D7 | none | 0 | none | none |
| Clockmaker | Master D9 | none | 0 | none | none |
| The Apprentice | player | none | 0 | none | none |

Environment/UI images: plate-town.png, frame.png. Sound cues:
bell.wav, lamp.wav, page.wav, thud.wav.

## Panel declaration (per Character Standards STD-F5)

Panel sections for the one pictured character, declared honestly:
- mouth: ABSENT (single static image; no variants)
- eye/pupil: ABSENT
- brow: ABSENT
- cheek/effects: ABSENT
- expression recipes (STD-F1): NONE — no recipe table exists
- blink subsystem (STD-F2): NOT DECLARED in code; the caret blink
  in app.lua is a text-editor UI element, not character blink
- joint reaction rows (STD-F6): NOT PRESENT — dialogue entries are
  speaker + text only; sound cue is chosen by screen, not by row

## Canon anchors (outside this tree)

- Keeper portrait V1a ADOPTED as canon anchor (D-843); V1b (weary)
  and V1c (pleased) exist as unadopted candidates with recorded
  identity/skin-tone drift — evidence, not sources.
- Town plate V2b ADOPTED (D-844). UI frame V3a ADOPTED (D-845).

## Law for future work

Variation ships as redraws split at state-change boundaries
(eye/mouth/brow), never runtime sliders. Identity lock (V1a)
precedes any variant; the Owner's eye is the verdict on frames.
