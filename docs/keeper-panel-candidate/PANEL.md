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
`panel/derive_panel.py`): per-column warps of V1a's own strokes.
The blink frame is a lid descent: each eye's own lash band is
translated down its own columns until it rests on that eye's own
bottom line (curves read off V1a's eye geometry), the iris rows
are never sampled, and the lid skin above the band stretches to
fill — no reconstructed-skin patch and no drawn arc (the v1
patch-and-arc blink failed the Owner's eye; see the cure section
below). No generative pass touched any frame.

## The panel

| Frame | File | sha256 | Derivation |
|---|---|---|---|
| keeper_neutral | keeper_neutral.png | (V1a itself) | the shipped image, unchanged |
| keeper_blink | keeper_blink.png | `79962bf9…` | eyes closed: lid descent of V1a's own lash band, per eye (cure iteration 3: v4 census band + bounded-stretch skin fill) |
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
| Change confinement | changed pixels: blink 2,118 · weary 4,752 · pleased 3,590 — all inside the boxes (≤0.38% of the image) |
| Skin-tone (palette) | mean skin delta vs V1a over 5 fixed sample points: neutral 0.00 · blink 0.00 · weary 0.13 · pleased 0.00 |
| Positive control — V1c (skin-tone drift of record) | skin delta **146.93**, image diff 100% → the gate **rejects** it by two orders of magnitude |
| Positive control — V1b (identity drift of record) | skin delta **31.67**, image diff 99.99% → **rejected** |
| Twin-run | derive script run twice → identical sha256 for all frames |
| Selftest (branch tree) | 549/0, twin-run byte-identical — undisturbed (docs + candidate assets only; no game code) |

## Known artefacts, for the Owner's eye (not hidden)

- The v1 blink's straight shelf (a skin-patch edge) is gone with
  the patch itself. The cure's known remainder: the left lid
  carries a soft shadow wash where the lid crease stretches
  during the descent — visible in the verdict pack's zoom row,
  reads as lid shading at the game's 268px display width.
- The weary read is deliberately slight (1–4px warps): heavier
  warps tore the line work in iteration. Whether slight-but-clean
  or stronger is the eye's call.
- Two derivation attempts were discarded in-lane (flat-fill
  rectangles; a crop-clamped sampler that smeared the brow) —
  the failure modes are recorded in TRANCHE-T4.md so the method's
  limits are on record, not just its success.

## Blink cure (2026-12-07) — Owner eye verdict on v1, and the cure

The v1 blink frame **failed the Owner's eye** (Matt, 2026-12-07
~05:32 PT), verbatim: *"the eye blink looks like it's was
slapped over her eyes please fix"*. Diagnosis, from the v1
derivation itself: the eye boxes were replaced wholesale by a
synthetic skin-gradient patch (sampled from below the eye) under
a 3px rectangular feather, with a freehand geometric arc as the
closed lash — a pasted band with a straight top seam (the
"shelf" noted in v1's artefacts), in tones sampled from rows the
patch does not abut.

The cure (script of record, `panel/derive_panel.py` v3) derives
the blink from V1a's own strokes: per eye, control curves for
the lash band's top, its bottom, and the eye's bottom line were
read off a per-column dark/orange interval census of V1a itself
(the two eyes differ by ~6px and are fitted separately); the
band is then translated down each column — 1:1, its own pixels —
until it rests on the eye's bottom line, the iris rows are
never sampled, displacement is eased into the lid skin above
and is zero at every edit-box edge, so there is no rectangle
and no seam. Declared blink edit boxes (re-declared for the
cure, replacing v1's EYE_R/EYE_L): `(456,264,536,296)` and
`(532,268,604,302)` — larger than v1's because the descent
needs the lid's full travel plus the eye's true bottom line;
the outside-box gate below runs against these boxes. All other
frames are byte-identical to v1 (weary `2b4eb7b0…`, pleased
`7c26248b…`, neutral = V1a `bc27dd5b…`). Gates re-run in full
for the cure: outside-box 0 changed · skin-tone delta (5 fixed
points: forehead/nose-side/cheeks/chin) blink 0.00 with V1b/V1c
controls rejected at 76.91/186.40 · twin-run identical
(`3fb7db0b…`) · selftest 549/0 with transcript sha256
`2f641026…`, proven identical with and without this cure
change (stash-tested on this branch; the T1-era baseline hash
`0578f9f7…` predates T3's landed test changes in this branch's
lineage — the check count is unchanged at 549/0).
New verdict pack: `panel/verdict_pack_v2.png` in the programme
workspace. Status remains CANDIDATE — the cure claims nothing;
the Owner's eye decides again.


## Blink cure iteration 2 (2026-12-07) — Owner eye verdict on the cure, and the re-cure

The lid-descent cure above was presented in verdict pack v2.
The Owner's eye (Matt, 2026-12-07 ~05:53 PT), verbatim: *"this
is better but you can still see some of the iris at the bottom
of the left eye lid"* — the v3 blink is better and still FAILS
on residual iris. (Rule 13: the verdict stands here beside the
candidate it judged.)

Reproduction (census before cure, per column, both eyes): the
leak is in the iris-mass columns — LEFT x540–550 (iris rows 1–2
deep directly under the descended band's bottom edge) and RIGHT
x493–496 plus x477 (a single boundary row). Confirmed cause, two
parts: (1) the hand-read band-bottom curve cuts 2–3 rows INTO
the iris in the mass columns — at x548 the true lash core is
rows 275–278 and V1a rows 279–280 are already iris, but the
curve read bb≈280.6, so the translated "band" carried the
iris's own top rows to its bottom edge (the v3 output's x548
rows 284–285 sample V1a rows ≈279.5/280.5 — iris, not band);
(2) fractional resampling blends the boundary row into the
band's last row elsewhere (x494: last band row samples
sy≈274.7, half iris-top). The v3 check looked for bright orange
BELOW the rest line; the leak sat INSIDE the band's landing
interval, at its bottom edge — which is why it passed that gate
and failed the eye. The slanted-rim hypothesis (rest line above
the rim's lowest rows at x564–574) was tested and does NOT
hold: that zone is the lit edge of the hair strand crossing the
cheek, and the descent already covers it (0 uncovered there in
v3 as well).

The re-cure (script of record, `panel/derive_panel.py` v4)
keeps the descent and changes where the band comes from: a
per-column census of V1a finds the lash dark core directly
above the iris mass (classifier stated in the script; cores
LEFT tops 275–276, bottoms 278–281 · RIGHT tops 267–271,
bottoms 272–275); the core — never an iris row — is translated
with INTEGER 1:1 sampling (no blend fringe) to rest at
land = max(v3 eye-bottom line, iris lowest extent + 1,
eye-opening bottom + 1) in every column, max-dilated by one
column so no single-column notch remains. Columns the census
cannot read (hair merges, the strand zone) keep the v3 curves
as fallback geometry under the same integer mapping and the
same coverage floor. Edit boxes unchanged from the cure:
`(456,264,536,296)` and `(532,268,604,302)`.

Gates re-run in full for the re-cure: iris coverage — **0
iris-classified pixels at or below the descended band's top
edge in every treated column, both eyes** (independent recount
agrees; the only iris-classified pixels remaining inside the
generous boxes are untouched V1a brow/hair paint outside the
treated spans and brow tones stretched above the lash line —
both present in V1a itself) · outside-box identity **0
changed** · confinement: blink 2,118 changed px, all inside
the boxes · skin-tone delta blink 0.00, with V1b/V1c controls
still rejected at 76.91/186.40 · twin-run identical (blink
`7068cb86…`) · all other frames byte-identical (neutral = V1a
`bc27dd5b…`, weary `2b4eb7b0…`, pleased `7c26248b…`) ·
selftest **549/0**, transcript sha256 `2f641026…` —
byte-identical to the iteration-1 transcript. New verdict
pack: `panel/verdict_pack_v3.png` in the programme workspace
(blink full portrait + LEFT-eye zoom). Status remains
CANDIDATE — the re-cure claims nothing; the Owner's eye
decides again.

Known remainder of the re-cure (stated, not hidden): the lid
skin above each lash line carries the stretch of the descent —
a soft mottled wash, the same family as the cure's shadow
wash and slightly deeper, because the true core is thinner
than the hand-read band it replaces. Visible in the pack's
zoom row; at the game's 268px display width it reads as lid
shading.

## Blink cure iteration 3 (2026-12-07) — Owner eye verdicts on iteration 2, banked; re-cure

**Owner eye verdicts on verdict_pack_v3 (Matt, 2026-12-07
~06:09–06:10 PT), verbatim:** "now it looks like the top of
the left eyelid is melting" and "and the top of the right has
a star" — iteration 2's band cure holds (no iris complaint)
but its skin fill FAILS the eye on both lids. (Rule 13: these
verdicts stand in the record beside the candidate they judged
— the iteration-2 section above, whose own "known remainder"
named the lid stretch a soft mottled wash; the Owner reads it
at the left lid's top as melting.)

**Diagnosis (measured on v4's own geometry, before any
cure):** v4 filled the lid skin with the eased profile
sy = y − travel·(1−(1−u)²). Its sampling derivative
dsy/dy = 1 − 2·travel·(1−u)/span is at its worst at the box's
TOP row — exactly where the Owner reads the melting — and
wherever 2·travel ≥ span it reaches zero or goes negative:
the map FOLDS, sampling source rows in reverse and smearing
them flat. Counted per eye over treated columns: fold rows
R 103 / L 118; local stretch ≥ 2× on 37–38% of skin rows,
concentrated at each lid's top; peak finite stretch 36–50×.
The mottled wash is this fold zone dragging the lid's shading
features (crease shadow, soft mottling) unevenly, each column
at a different phase. **The star:** V1a's own warm upper-lid
crease line (source row 268, (173,104,67)-family, x≈495–506)
passes through the right lid's fold zone and is smeared into
a blotchy cross at output rows 273–275 — traced value-for-
value (output (500,274) sampled source ≈267.6, the crease
row, at a column-dependent phase). It is not a displaced
highlight and not a resampling sparkle: it is the crease
stroke, fold-smeared.

**Cure (derive_panel.py v5, script of record):** the band is
NOT touched — census core, integer 1:1 translation and the
rest line are v4's exactly, so the iris-coverage gate's terms
are unchanged. Only the skin fill changes: per column, the
source skin interval [stop, top) maps onto [stop,
band_top_out) at a CONSTANT local stretch factor
(out_len/src_len) — the minimum possible peak for a monotone
same-column map, with no fold and no within-column stretch
gradient. stop is the column's top walked UP from the old box
top through skin-classified rows only (cap 6; the brow stroke
and hair stop the walk — the walk reaches 262 at the right
mass columns; on the left the brow's lower edge blocks most
columns at 266–268), so where a column offers taller lid skin
the source is compressively taller and the factor drops. The
blink boxes' tops are re-declared upward by the same 6 rows
(R `(456,258,536,296)`, L `(532,262,604,302)`) to contain the
walked interval; brow/hair pixels are never sampled.
Invariants kept: every output pixel is a V1a pixel from the
same column; no patch, arc, or new colour.

**Melting proxy (a proxy — the Owner's eye remains the
verdict), local stretch of the skin fill, census-read (mass)
columns:** LEFT v4 fold 0 / max 13.0× / mean 2.61× → v5 fold
0 / max 1.86× / mean 1.67×, rows ≥ 2×: 68 → 0. RIGHT v4 fold
35 / max 36.0× / mean 3.42× → v5 fold 0 / max 4.75× / mean
2.22× (the high factors sit in the eye's inner-corner span
x475–487 — 4.75× at the census-read x477–478, 5.0× at the
fallback x479–480 — whose source interval is 4–7 rows of
hair-shadow tones, not lid skin; the central columns x490–505
sit at 1.6–2.0×).
All-treated-columns figures, for the record: fold rows
R 103 → 0, L 118 → 0. The crease line now maps to a coherent
1-row line at output y273 across x495–505 (sy trace uniform),
its own colour carried from V1a row 268.

**Gates re-run in full (iteration 3):** iris coverage **0
uncovered, both eyes** — the derive script's gate AND an
independent recount that finds the output's own descended
band per column and counts iris-classified pixels at/below
its top edge (0, both eyes) · outside-box identity **0
changed** (against the re-declared boxes) · confinement:
blink 2,168 changed px · skin-tone delta blink **0.00**;
controls still rejected — V1b **76.91**, V1c **186.40** (mean
Euclidean over the 5 fixed points, the iteration-1/2 method)
· all other frames byte-identical (neutral = V1a
`bc27dd5b…`, weary `2b4eb7b0…`, pleased `7c26248b…`) ·
twin-run identical (blink
`79962bf9ad8cd86db6eedda03f61c81e60c5bf5ad49a73cc55608cf7e3d050f5`)
· selftest (branch tree, Lua 5.5 runner) **549 PASS / 0
FAIL**, transcript sha256 `2f641026…` — byte-identical to
the iteration-1/2 transcript (the cure touches docs +
candidate assets only). New verdict pack:
`panel/verdict_pack_v4.png` (sha256 `f06675c3…`) — blink
full portrait + LEFT-eye zoom + RIGHT-eye zoom + both-eyes
context + the proxy numbers, captioned CANDIDATE.

**Known remainder of the re-cure (stated, not hidden):** the
uniform stretch still softens the lid's shading vertically —
≈1.7× LEFT / ≈2.2× RIGHT mean on the mass columns; that is
the floor for any same-column fill of this descent, and
whether it reads as shading or as softness is the Owner's
eye. The inner-corner span (R x475–487) and the LEFT
strand-zone columns carry higher factors (≤5×) over
hair-shadow rows, not skin. Status remains CANDIDATE; the
re-cure claims nothing — adoption is the Owner's eye, again.

## What adoption would mean (not done)

An Owner verdict adopting the panel moves these frames to
`host/assets/` as the censused panel, flips the T3 rows'
face_status from candidate to shipped, and unblocks the wiring
tranche (T3 spec §7). Until then they are candidates in docs/,
and the game's one static Keeper image remains the whole truth
of her face.
