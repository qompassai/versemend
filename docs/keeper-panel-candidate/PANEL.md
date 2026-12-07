# Keeper of Lamps — Expression Panel CANDIDATE (T4, 2026-12-07)

**Status: CANDIDATE — pending the Owner's eye verdict. No adoption
is claimed. Nothing here is wired into the game; `host/assets/`
is untouched.**

## Provenance (identity lock, Step 0)

Every frame derives from canon **V1a only** (D-843 adopted anchor,
sha256 `bc27dd5b…` — byte-identical to the shipped
`host/assets/keeper.png`). V1b/V1c were **not** used as sources in
any way; they serve below only as positive controls — the drifted
generations the gates must reject. Derivation is deterministic
pixel work (script of record in the programme workspace,
`panel/derive_panel.py`): per-column warps of V1a's own strokes
plus, for the blink frame, a closed-lash arc drawn in V1a's line
colour over skin reconstructed from V1a's own local skin samples.
No generative pass touched any frame.

## The panel

| Frame | File | sha256 | Derivation |
|---|---|---|---|
| keeper_neutral | keeper_neutral.png | (V1a itself) | the shipped image, unchanged |
| keeper_blink | keeper_blink.png | `66b09998…` | eyes closed: skin + closed-lash arc, both eye bands |
| keeper_weary | keeper_weary.png | `2b4eb7b0…` | brows lowered 1px; lid press 4px fading; mouth corners down 2.5px |
| keeper_pleased | keeper_pleased.png | `7c26248b…` | lower lids raised 2px fading; mouth corners up 2.5px, centre down 1px |

Panel declaration (STD-F5), updating the T1 census for the
Keeper — as a CANDIDATE:

- eye/pupil: PRESENT as redraw unit (open = neutral, closed = blink)
- brow: PRESENT as redraw unit (weary lowering)
- mouth: PRESENT as redraw unit (weary / pleased warps)
- cheek/effects: **ABSENT — declared.** No blush/tear/sweat frame
  was derived; the standards carry effects as scalar channels
  (STD-F4) and this stratum has no carrier for them yet.
- expression recipes (STD-F1): the T3 row table names
  keeper_neutral / keeper_weary / keeper_pleased; blink is the
  STD-F2 subsystem's closed frame, not a recipe.

## Gates (run this tranche; script of record)

| Gate | Result |
|---|---|
| Outside-edit-box identity | **0 changed pixels** outside the eye/brow/mouth boxes, all three derived frames (mechanical full-image count) |
| Change confinement | changed pixels: blink 2,805 · weary 4,752 · pleased 3,590 — all inside the boxes (≤0.38% of the image) |
| Skin-tone (palette) | mean skin delta vs V1a over 5 fixed sample points: neutral 0.00 · blink 0.00 · weary 0.13 · pleased 0.00 |
| Positive control — V1c (skin-tone drift of record) | skin delta **146.93**, image diff 100% → the gate **rejects** it by two orders of magnitude |
| Positive control — V1b (identity drift of record) | skin delta **31.67**, image diff 99.99% → **rejected** |
| Twin-run | derive script run twice → identical sha256 for all frames |
| Selftest (branch tree) | 549/0, twin-run byte-identical — undisturbed (docs + candidate assets only; no game code) |

## Known artefacts, for the Owner's eye (not hidden)

- At 6× zoom, the blink frame's left-eye patch shows a faint
  straight shelf at its outer top edge (where the hair-zone pixels
  were preserved). Subpixel at the game's 268px display width;
  visible only in the verdict pack's zoom row.
- The weary read is deliberately slight (1–4px warps): heavier
  warps tore the line work in iteration. Whether slight-but-clean
  or stronger is the eye's call.
- Two derivation attempts were discarded in-lane (flat-fill
  rectangles; a crop-clamped sampler that smeared the brow) —
  the failure modes are recorded in TRANCHE-T4.md so the method's
  limits are on record, not just its success.

## What adoption would mean (not done)

An Owner verdict adopting the panel moves these frames to
`host/assets/` as the censused panel, flips the T3 rows'
face_status from candidate to shipped, and unblocks the wiring
tranche (T3 spec §7). Until then they are candidates in docs/,
and the game's one static Keeper image remains the whole truth
of her face.
