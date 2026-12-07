# Keeper of Lamps — Expression Panel CANDIDATE (T4, 2026-12-07)

**Status: CANDIDATE — pending the Owner's eye verdict. No adoption
is claimed. Nothing here is wired into the game; `host/assets/`
is untouched.**

**Status update (2026-12-07 ~07:48 PT): ADOPTED-PROVISIONAL
by Owner ruling — see the closing section of this record.
The CANDIDATE status above stands as the state this panel
was in until that ruling (rule 13).**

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
| keeper_blink | keeper_blink.png | `b02f8523…` | eyes closed: lid descent of V1a's own lash band, per eye (cure iteration 6: the iteration-5 field, with the RIGHT eye's profiles blended toward their uniform-increment ramps; LEFT eye byte-identical to iteration 5) |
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

## Blink cure iteration 4 (2026-12-07) — Owner eye verdict on iteration 3, banked; diagnosis in progress

**Owner eye verdict on verdict_pack_v4 (Matt, 2026-12-07
~06:22 PT), verbatim:** "now there's a vertical line on the
right eye lid and the scar and on left its still melting" —
iteration 3's fold cure holds in part (the star is not
re-reported) but the v5 blink FAILS the eye again: a vertical
line on the right lid, a defect at the scar, and the left lid
still reads as melting. (Rule 13: this verdict stands in the
record beside the candidate it judged — the iteration-3
section above, whose own known remainder named the uniform
stretch's softening as the same-column floor; the Owner's
eye does not accept that floor as shading.)

**Diagnosis (measured on v5's own field/geometry before any
cure; full account in BLINK-V6-STATUS.md):** (1) The vertical
line is a 1-px UNTREATED stripe at RIGHT x506: its fallback
band interval rounds to thickness 1 and the v4 rules drop the
column, so the open eye stands verbatim inside the descended
lid (displacement steps ~6.00/5.29 px at its edges) — and the
iris gate never saw it, because the gate iterates treated
columns only. Secondary: span-edge shear 8.00 px at x471→472
and per-column stretch-factor jumps. (2) The scar is on the
LEFT eye (code LEFT = viewer's right), bbox ~x536–572,
y252–280, sheared by v5's per-column stretch variance
(1.4→4.0) and by the strand-zone fallback — whose rest lines
dive to y296–301 because the column census warm-classifies
the hair strand's lit edge as iris (iris_bot 294–299 at
x564–569), forcing v4/v5's rest line there. (3) The left
"melting" decomposes into uniform-stretch softening (mean
1.67×, the same-column floor), per-column phase disagreement
(factors 1.400–1.857), and the strand-zone stretch chaos
(up to 4.000×).

**Cure attempt (derive_panel.py v6, workspace, uncommitted):**
v4's census band and integer 1:1 translation kept; the field
around it rebuilt — gap fill for dropped interior columns,
fallback rest-line clamp at census-max-land + 3, a foreign-
iris cutoff ending the LEFT span at x563 (the strand columns
x564–575 leave the span untreated), an edge taper with an
output-tested coverage floor, a feather extension past the
span ends, and ONE displacement field D = PHI(u)·T_s(x)
(smoothed travel everywhere in the skin), plus the
seam-continuity gate of record this iteration adds (bounds
stated in advance: interior seam ≤ 1.0 px, boundary mismatch
≤ 1.5 rows, scar interval gap ≤ 1.0, crease step ≤ 1.0,
fold 0). Gate state of the v6 field (BLINK-V6-STATUS.md §5,
reproduced on the restored script): iris gate CLEAN both
eyes, outside-box 0, confinement 1,910 px, scar gap 0.72,
crease step 0.68, fold 0 — but boundary mismatch RIGHT 3.42 /
LEFT 1.93 against the 1.5 bound: the wide-smoothed field lags
the floor-raised and tapered travels at the band edge.

**Final in-family attempt — the u∈[0.8, 1.0] travel blend
(Owner ruling, Matt, 2026-12-07 ~06:49 PT: "Try the last
in-family shape (the travel blend)"): TRIED, and it FAILS.**
Shape as specified in BLINK-V6-STATUS.md §5:
T~(x,u) = T_s(x) + w(u)·(tr(x) − T_s(x)), w a clipped linear
ramp on u in [0.8, 1.0]. Full battery on the blend output
(workspace blink sha256 `de44263b…`): twin-run byte-identical;
iris gate CLEAN both eyes AND independent recount 0/0;
outside-box 0 changed; confinement 1,910 px; skin-tone delta
0.00 with V1b 76.91 / V1c 186.40 still rejected; other frames
byte-identical (neutral = V1a `bc27dd5b…`, weary `2b4eb7b0…`,
pleased `7c26248b…`); scar interval gap 0.72 ✓; crease step
0.68 ✓; LEFT interior seam improved 1.32 → 0.81 ✓. Failures,
all measured per-column:
- **Fold 12 rows RIGHT / 5 rows LEFT (bound 0).** The ramp's
  slope term folds the deep-travel columns where the
  displacement must climb to the column's own travel inside
  the ramp: RIGHT x477, x479–481 at rows 280–282; LEFT
  x558–560 at rows 281–282.
- **RIGHT interior seam 1.19 px at (487, 277) (bound 1.0).**
  Pulling each column toward its own travel near the band
  re-introduces the census travel step at x487→488 (9→7)
  that the wide smoothing existed to spread (pre-blend:
  0.95, marginal pass).
- **Boundary mismatch unmoved at its maxima: RIGHT 3.42 /
  LEFT 1.93 (bound 1.5)** — and the cause is structural, not
  tuning: the maxima sit at the edge-taper columns (RIGHT
  x472: own travel 2 vs smoothed 7.75; LEFT x563: 2 vs 5.94),
  where u at the last skin row is 0.688 / 0.651 — BELOW the
  ramp's 0.8 start — because u is normalised by the smoothed
  band-top (bto_s ≈ 280) while the taper pulled the column's
  own band-top to 276–277. Where the blend does engage it
  works (mismatch x482 0.99, x486 0.82, LEFT x555 0.67,
  x544 0.61 — all inside bound); by its own definition it
  cannot engage where the mismatch is worst.

**STOP — the same-column family is exhausted on this
descent.** The seesaw is now measured at both ends and the
last designed in-family shape is spent: a field smooth
enough across columns to pass the interior bound carries
its smoothing lag at the band edge (mismatch 3.42/1.93 >
1.5); a field that meets the band with each column's own
travel folds (the blend) or steps per column (v5's
constants, the iteration-3 artefact the Owner rejected).
No further shape will be tried under this brief.

**Disposition:** NO new candidate image. The blend output
was a workspace artefact only — never transferred, never
presented; the workspace script and blink were restored to
the pre-blend v6 state (blink `56be1b3d…`, uncommitted, not
a candidate). The panel's blink of record remains the v5
frame (`79962bf9…`, primo branch `pax/teaching-update-t4-
20261207` @ `043424c`); the panel as a whole remains
CANDIDATE and unadopted. Selftest NOT RUN on this path: the
primo branch tree is untouched by this outcome (records-only
commit), and its standing result (549 PASS / 0 FAIL,
transcript `2f641026…`) is of record for the identical tree.

**The two exits — Owner decisions, neither taken here:**
1. **Relax the invariant** every iteration has held (every
   output pixel a V1a pixel from the same column) to
   cross-column V1a sampling, letting the field borrow
   neighbouring columns' pixels to break the seesaw.
2. **Ship the panel without a blink frame** — neutral /
   weary / pleased only (or keep the v5 blink as-is, knowing
   the Owner's eye has rejected it; that too is the Owner's
   call, not this lane's).

## Blink cure iteration 5 (2026-12-07) — the relaxed invariant, ruled and tried

**Owner ruling (Matt, 2026-12-07 ~06:56 PT), verbatim:**
"Relax to cross-column V1a sampling and try again" — exit 1
of the two the iteration-4 STOP named. The invariant of
record is now: every output pixel is still a V1a pixel —
provenance unchanged, no synthetic colour, no patch, no arc;
skin samples are bilinear blends of V1a pixels inside the eye
region (the same blend class v5/v6's fractional vertical
samples already used), and the band remains exact integer
V1a rows — but the skin field is a true 2D field and the
sampler a 2D sampler.

**Cure (derive_panel.py v7, script of record):** the band is
NOT touched — v4's census core, integer 1:1 translation and
rest line, plus all of v6's geometry repairs (gap fill,
fallback rest-line clamp, foreign-iris cutoff ending the
LEFT span at x563, edge taper with its output-tested floor,
feather extension). Only the skin field changes: the vertical
displacement A(x,y) is SOLVED on the 2D grid of each eye's
skin region — discrete Laplace (Gauss-Seidel/SOR, fixed sweep
order) with Dirichlet data A = 0 at/above the walked stop
curve and A = tr(x), the column's OWN travel, at its band-top
curve — so the band meet is imposed per column, not smoothed
toward, and the interior is the smoothest field honouring
both curves. Measured on the raw harmonic field first
(investigate-and-reproduce): interior seam passes (R 0.56 /
L 0.44) and both stroke traces pass, but the field loiters
under its low-travel neighbours in the high-travel corner
columns (RIGHT x475–482, travels 10–16 over 17–20-row spans)
and sprints to its boundary value in the last rows — fold 27
rows, boundary mismatch 2.23 at x477, LEFT mismatch 1.71 at
x560. The shipped field therefore alternates the Laplace
sweeps with a per-column SLOPE PROJECTION onto increments in
[0.02, 0.88] with endpoints pinned (A(stop) = 0, A(B) = tr):
the climb the loiter was deferring is distributed over the
whole span. The cap is load-bearing — the shipped field's
worst increment is exactly 0.88, so dsy/dy ≥ 0.12 everywhere
(fold impossible by construction) and the boundary mismatch
is ≤ 0.88 by the same construction. A horizontal shear-tilt
family (sampling tilted toward the smoothed travel gradient;
kappa 0.5 and 1.0, both signs) was implemented and measured
during the lane and REJECTED: it only degraded the 2D
sample-jump seam (0.64 → 1.00 at kappa 1.0), drove the
Jacobian negative on one sign (min −0.65), and did not move
the scar trace — so the shipped sampler's horizontal
component is zero, and the field's 2D-ness is in A itself, a
2D-solved surface, not a stack of per-column constants. The
seam gate of record is unchanged in definition and bounds;
it additionally reports the 2D sample-jump interior measure
(which reduces to the vertical measure at zero horizontal
component) and traces both strokes through the actual
sampler by nearest-sample landing search (untreated columns
land at identity, the gate's own definition — an earlier
draft of this lane's trace let a feather column's outputs
claim an untreated neighbour's scar point and reported a
spurious 1.07 gap at x536→537; the corrected trace reads
0.74, the same pair v6 measured at 0.72).

**Gates re-run in full (iteration 5):**
- Iris coverage: **0 uncovered, both eyes** — the derive
  script's gate CLEAN both eyes AND an independent recount
  that finds the output's own descended band per column and
  counts iris-classified pixels at/below its top edge (0,
  both eyes, no column missing its band). One recount note:
  at RIGHT x478 the descended band merges into the brow/hair
  dark run (the column is dark from row 258 to 289), so the
  finder takes the merged run whole; its fill is dark
  hair-shadow (nothing reaches the iris class's r ≥ 130
  floor), and the band rows themselves are pixel-exact V1a
  core rows 268–272 at output rows 283–287, verified
  value-for-value.
- Seam gate of record: RIGHT interior **0.64** at (487, 277)
  (bound 1.0) · boundary mismatch **0.88** (bound 1.5) ·
  fold **0** · crease step **0.62** (bound 1.0) · 2D
  sample-jump interior 0.64 · edge transition 1.95 at
  (476, 282) (reported, designed ramp) · top-edge 0.37.
  LEFT interior **0.53** at (554, 280) · boundary mismatch
  **0.88** · fold **0** · scar interval gap **0.74** at
  x536→537 (bound 1.0) · 2D sample-jump 0.53 · edge
  transition 2.12 at (560, 282) (reported) · top-edge 0.22.
  Jacobian minimum over the skin grid: +0.120 both eyes
  (the map is locally invertible everywhere). Stretch proxy
  (reported, not a verdict): max 8.33× — exactly the slope
  cap's 1/(1−0.88), at the corner columns — mean R 2.75 /
  L 2.11, rows ≥ 2×: R 270/575, L 52/292.
- Outside-box identity: **0 changed pixels** outside the
  boxes; blink confinement **1,906** changed px.
- Skin-tone delta vs V1a (5 fixed points): blink **0.00**;
  positive controls still rejected by the same gate —
  V1b **76.91**, V1c **186.40**.
- All other frames byte-identical: neutral = V1a
  `bc27dd5b…`, weary `2b4eb7b0…`, pleased `7c26248b…`.
- Twin-run: derive_panel.py v7 run twice — blink
  `738cfbf32e79599a6d5efa4eba0e04a6521a14059280bd0dc8f1046faed43c7f`
  both runs.
- Selftest (branch tree, Lua 5.5 runner over
  host/game+host/tests): **549 PASS / 0 FAIL**, transcript
  sha256 `2f641026…` — byte-identical to the standing
  transcript (the cure touches docs + candidate assets only).

**Landed:** this section + the panel table's blink row +
keeper_blink.png (hash-verified `738cfbf3…` on both sides
before commit). New verdict pack:
`panel/verdict_pack_v5.png` (sha256 `d7d196ec…`) in the
programme workspace — blink full portrait + LEFT-eye zoom +
RIGHT-eye zoom incl. the scar region + both-eyes context +
the gate numbers, captioned CANDIDATE.

**Known remainder of the re-cure (for the Owner's eye):**
the corner columns' skin still carries the descent's
stretch — capped at 8.33× by construction, mean ≈2.8× RIGHT
/ ≈2.1× LEFT over the treated spans — over hair-shadow rows
at the inner corners, lid skin elsewhere. Whether the solved
field's redistribution reads as shading or as softness is
the Owner's eye, as it has been at every iteration. Status
remains CANDIDATE; the re-cure claims nothing — adoption is
the Owner's eye, again.

## Blink cure iteration 6 (2026-12-07) — Owner eye verdict on iteration 5, banked; RIGHT-eye cleanup

**Owner eye verdict on verdict pack v5 (Matt, 2026-12-07
~07:19 PT), verbatim:** *"this one is way closer, just need
to clean up the right eyelid"* — iteration 5's field is
accepted as the family; the one named residue is the right
eyelid. (Rule 13: the verdict stands beside the candidate it
judged — the iteration-5 section above, whose known
remainder named the corner columns' capped stretch over
hair-shadow rows; the Owner's eye confirms that remainder is
the visible dirt and asks for its cleanup, on that eye.)

**Which eyelid (the labelling trap, stated plainly):** the
pack's zooms are labelled by code side. The cured eye is the
code-RIGHT eye — the pack's RIGHT zoom, the character's
right eye, viewer's left. The code-LEFT eye (scar side,
viewer's right — the other candidate reading of "right") was
measured too and is cleaner on every proxy, so the evidence
and the pack label agree; the LEFT eye is untouched and its
output is byte-identical to iteration 5 (verified below).

**Diagnosis (measured on v7's own field before any cure):**
the RIGHT corner columns x473–487 carry travels 9–16 over
14–20-row spans, sourced from a 4–6-row strip of hair-shadow
edge rows — at x477, V1a rows 264–267 are (43,13,6),
(32,8,0), (52,18,6), (117,71,57): the hair mass's lit edge,
not lid skin; that strip is all the source the corner has.
The v7 field's increments ramp 0.57 → 0.88 across those
columns and sit AT the 0.88 slope cap for the back half of
the span — 65 cap-hit rows in the eye (LEFT: 21); columns
x477–482 sit at ≥ 2× stretch on essentially every skin row
(output vertical detail 3–9 there vs 18–30 mid-eye). The
sprint is systematically in the LAST increments before the
band, so the strip's last rows — the lit hair-edge row among
them — are smeared over ~8 output rows directly above the
lash band: the banded, mottled patch the eye reads as dirt.
Increment spread (population sd) in the corner zone:
mean 0.096, worst columns 0.165–0.211.

**Cure (derive_panel.py v8; RIGHT eye only, inside the v7
family):** the band, the geometry repairs and the LEFT
eye's solve are untouched. In the RIGHT eye's
sweep/projection alternation, each profile is additionally
blended toward its own uniform-increment ramp (constant
increment = the column's mean m, same pinned endpoints)
with factor 0.35. A convex blend of two feasible profiles
is feasible — increments stay inside [0.02, 0.88] by
construction, endpoints pinned — so the slope projection's
guarantees (fold impossible, mismatch ≤ 0.88) survive while
the sprint is redistributed over the whole span. Measured
on the cure: cap-hit rows **65 → 0** (worst increment 0.85);
max stretch **8.33× → 6.76×**; mean **2.75× → 2.50×**;
rows ≥ 2× **270 → 233** of 575; corner-zone increment sd
**0.096 → 0.032** (worst column 0.211 → 0.086); x477's
increments flatten from the 0.57 → 0.88 ramp (12 rows at
cap) to 0.75–0.78 over the first 12 rows and 0.85 over the
last 7. Two stronger shapes were implemented, measured and
REJECTED in-lane: a detail-weighted projection (increments
inversely weighted by sampled source detail — unbounded and
banded variants) broke the seam battery (interior
1.56–1.58, crease 1.57–2.24: the weights' phase differs per
column and the coupled field tears) and raised mean stretch
to 3.31× (by convexity, extreme increments cost more than
they hide); the pure ramp (blend factor 1.0) broke the
crease trace (1.41 at x506→x507 — independent ramps ignore
the neighbour coupling the trace measures). The factor was
set by measurement: 0.25 / 0.30 / 0.35 pass with crease
0.78 / 0.80 / 0.81; 0.50 fails the crease at 1.04; 0.35 is
the largest passing factor.

**Gates re-run in full (iteration 6):**
- Iris coverage: **0 uncovered, both eyes** — the derive
  script's gate CLEAN both eyes AND the independent recount
  (0, both eyes).
- Seam gate of record: RIGHT interior **0.73** at (487, 277)
  (bound 1.0) · boundary mismatch **0.85** (bound 1.5) ·
  fold **0** · crease step **0.81** at x504→x505 (bound 1.0)
  · 2D sample-jump 0.73 · edge transition 2.03 at (472, 275)
  (reported, designed ramp) · top-edge 0.49. LEFT interior
  **0.53** · mismatch **0.88** · fold **0** · scar gap
  **0.74** — every LEFT number identical to iteration 5, as
  is its field.
- Untouched-eye identity: the LEFT eye region (x525–615,
  y250–310, feather margins included) differs from the
  iteration-5 blink in **0 pixels**; the whole-image diff
  against iteration 5 is 582 px, all inside the RIGHT eye's
  field.
- Outside-box identity: **0 changed pixels**; blink
  confinement **1,896** changed px.
- Skin-tone delta vs V1a (5 fixed points): blink **0.00**;
  controls V1b **76.91** / V1c **186.40** still rejected.
- All other frames byte-identical: neutral = V1a
  `bc27dd5b…`, weary `2b4eb7b0…`, pleased `7c26248b…`.
- Twin-run: derive_panel.py v8 run twice — blink
  `b02f85230c417fe673febc169c2ba9320463b0e346b1902fd4858467b64206fa`
  both runs.
- Selftest (branch tree, Lua 5.5 runner over
  host/game+host/tests): **549 PASS / 0 FAIL**, transcript
  sha256 `2f641026…` — reproduced on the untouched tree
  before landing and byte-identical after (the cure touches
  docs + candidate assets only).

**Landed:** this section + the panel table's blink row +
keeper_blink.png (hash-verified `b02f8523…` on both sides
before commit). New verdict pack:
`panel/verdict_pack_v6.png` (sha256 `721f1dc0…`) in the
programme workspace — blink full portrait + RIGHT-eye zoom
+ LEFT-eye zoom incl. the scar region + both-eyes context +
a before/after zoom of the cured RIGHT eyelid + the gate
numbers, captioned CANDIDATE.

**Known remainder of the cleanup (for the Owner's eye):**
the corner fill's detail content is source-limited — the
strip is 4 rows of hair-shadow tones, and no field shape
creates detail that is not in V1a (output vertical detail
in the corner columns is unchanged, mean 9.9 before and
after). What the cure removes is the banded sprint: the
stretch is still there (mean 2.50× RIGHT) but it is now
spread evenly instead of saturating at the cap above the
lash band. Whether the evened field reads as clean is the
Owner's eye, as at every iteration. Status remains
CANDIDATE; the cleanup claims nothing — adoption is the
Owner's eye, again.

## Owner ruling (2026-12-07 ~07:48 PT) — blink PASSES FOR NOW; panel ADOPTED-PROVISIONAL

**Owner ruling (Matt, 2026-12-07 ~07:48 PT), verbatim:**
"lets have it pass for now- as we build out the animation
tooling we can come back to it later but i dont want to get
stuck on a small detail thats going to keep the overall game
from moving forward"

**Effect of the ruling:** the iteration-6 blink (verdict
pack v6, keeper_blink.png `b02f8523…`) PASSES FOR NOW and
the panel as a whole is **ADOPTED-PROVISIONAL** — adopted
so this detail does not block the game from moving forward.
This is a provisional adoption, not a final acceptance.

**Revisit trigger (named by the ruling):** revisit the
blink when the animation tooling is built out. Until that
revisit, no further blink iteration is commissioned.

**Standing remainder — kept visible, NOT struck:** the
iteration-6 known remainder stands exactly as recorded
above: the RIGHT corner fill's detail content is
source-limited (4 rows of hair-shadow tones; no field shape
creates detail that is not in V1a; output vertical detail
in the corner columns unchanged, mean 9.9), and the corner
stretch remains at mean 2.50× (RIGHT), now evenly spread
rather than saturating at the cap. The provisional adoption
does not cure, soften, or strike that remainder; it is the
first thing the revisit re-examines.
