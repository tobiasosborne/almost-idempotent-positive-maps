# Minimal text audit (`site/content/`)

> Working document of the minimal-text pass (Gemini 4 Neon, 2 Dec 2026): for each sheet, every fact and where it is carried. The advisor kept these decisions and rewrote the resulting prose into whole sentences; the wording quoted below is therefore not the wording on the page. `site/content/*.md` is the text.

Working document for reviewing the prose trim across `00-front.md` through `09-colophon.md`. Every distinct fact stated by the original files is listed with one decision:

- `figure` — already shown by the drawing under `GRAMMAR.md` rules or by the readout line, so prose drops it.
- `once` — kept in one named block on the sheet.
- `elsewhere` — belongs on another sheet that states it (or in another block on the same sheet when previously duplicated).
- `cut` — not needed for the page's claim.

Nothing was deleted silently. Untouched by rule: `06-theorems.md` `## Statements`, `08-how-sure.md` `## Authorship` and `## Axioms`, Lean quotations, all numbers/constants, and `film.md`. All keys and `{placeholders}` in `## Readouts`, `## Readout line` and `## Labels` are preserved.

## Summary of word counts (default state at 1440 px)

**Target words** = visible `Lead + Body + Captions + default Readouts` (whitespace-separated tokens measured directly from the rendered DOM at 1440 px; mathematical operators such as `=`, `≤`, `→`, `×` count as tokens in the raw count). On Sheet 6, `## Statements` (531 tokens) is excluded from the target; on Sheet 8, untouched `## Authorship` (48 words) and the Lean panel are shown separately.

| File / Sheet | Target before | Target after | Key before → after | Notes |
|---|---:|---:|---:|---|
| `00-front.md` (all blocks) | 144 | 104 | — | Only Title, `Lead` (33 w) and `Credit` (29 w) render on Sheet 1; `Opening` unused |
| Sheet 1 (`01-twice.md` + `00-front` Lead) | 361 | 210 | 41 → 18 | 210 tokens ≈ 196 lexical words (includes 14 standalone math symbols); carries 8 foundational definitions |
| Sheet 2 (`02-exact-nearby.md`) | 300 | 149 | 46 → 23 | Default state has 0 live readout words |
| Sheet 3 (`03-jordan.md`) | 252 | 186 | 14 → 12 | Includes `discHint` (9 w) and `general` live readout (10 w) |
| Sheet 4 (`04-targets.md`) | 233 | 152 | 8 → 8 | No `Readouts` block |
| Sheet 5 (`05-peirce.md`) | 343 | 191 | 49 → 10 | Includes `padHint` (24 w) and both live readouts (19 w) |
| Sheet 6 (`06-theorems.md`, excl. Statements) | 233 | 144 | 24 → 12 | `## Statements` untouched (531 tokens) |
| Sheet 7 (`07-one-short.md`) | 289 | 195 | 9 → 7 | Second family stated once (`simplex`), removed from Body |
| Sheet 8 (`08-how-sure.md`, excl. Authorship) | 171 | 137 | 97 → 45 | With untouched `Authorship` (48 w): 219 → 185 |
| `09-colophon.md` (all blocks) | 517 | 345 | — | Not currently rendered by `site/web`; trimmed for print/PDF parity |
| **Sheets 1–8 total (excl. Statements/Authorship)** | **2,182** | **1,364** | **288 → 135** | **−37% prose; −53% key words** |

---

## Front matter (`00-front.md`)

**Words:** 144 → 104 across all blocks (`Lead`: 33 → 33; `Subtitle`: 14 → 12; `Opening`: 57 → 26; `Credit`: 36 → 29). Rendered visibly on Sheet 1: `Title` + `Lead` (33) + `Credit` (29).

### Fact list and decisions

| # | Original fact | Decision | Where / reason |
|---|---|---|---|
| 1 | Definition of idempotent: applying a map twice equals applying it once (`## Opening`, implicit in `## Lead`). | `once` | Moved explicitly into `00-front.md` `## Lead` so *idempotent* is defined at the top of Sheet 1 before any readout uses it (`01-twice.md` `## Lead` is not rendered). |
| 2 | If a positive unital linear map comes close enough to idempotent, an exact idempotent lies nearby (`## Lead`). | `once` | `00-front.md` `## Lead` (plain English: "preserves positivity, fixes the identity" so undefined jargon is avoided before Sheet 1 `## Body`). |
| 3 | That nearby exact idempotent need not be positive (`## Lead`). | `once` | `00-front.md` `## Lead` (core caveat of the page). |
| 4 | Subtitle: almost-idempotent positive maps on matrices and the Jordan algebras they nearly keep (`## Subtitle`). | `once` | `00-front.md` `## Subtitle` (HTML `<meta name="description">` only). |
| 5 | What such a map leaves almost unchanged multiplies like a Jordan algebra up to an error proportional to the defect (`## Opening`). | `once` (unrendered) / `elsewhere` | Shortened in `## Opening` (kept as block exists); on the rendered page this belongs to Sheets 1, 3 and 6. |
| 6 | Three theorems with explicit constants, all checked by machine (`## Opening`). | `elsewhere` | Sheets 6 and 8 state this directly; dropped from `## Opening`. |
| 7 | Completely positive case (quantum channels) is due to Alexei Kitaev, arXiv:2405.02434 (Theorems 2.3, 12.1 and 12.3); this page treats maps that are only positive (`## Credit`). | `once` | `00-front.md` `## Credit` (Sheet 1 footer). |

### Proposed code changes (`00-front.md`)

- `## Opening` is exported as `text.opening` in `site/web/src/lib/s1.ts` but never rendered by `Section1.svelte`. Propose removing `text.opening` and deleting `## Opening` from `00-front.md` unless a separate cover/PDF uses it.

---

## Sheet 1: Doing it twice (`01-twice.md`)

**Default visible words (with `00-front.md` Lead):** 361 → 210 (`Lead`: 33 → 33; `Body`: 152 → 98; visible `Captions`: 105 → 37; default `Readouts`: 71 → 42). **Key:** 41 → 18. **Readout line + header:** 60 → 56.

### Fact list and decisions

| # | Original fact | Decision | Where / reason |
|---|---|---|---|
| 1 | Definition of idempotent; here the second step changes almost nothing (`## Lead`, unrendered). | `elsewhere` | `00-front.md` `## Lead` defines idempotent on Sheet 1 (`01-twice.md` `## Lead` is not rendered; kept concise). |
| 2 | A qubit state is a point `(x, y, z)` in the Bloch ball (`## Body`). | `once` | `## Body` (expanded by 5 words to introduce Pauli matrices `X, Y, Z` here so Sheet 3 never uses them undefined). |
| 3 | `Φ` keeps `x, y` and multiplies `z` by `δ ∈ [0, 1]`, pressing the ball towards `z = 0` (`## Body`, `Readout line`, `stripLabel`). | `once` | `## Body` ("`Φ` scales `z` by `δ`"); full diagonal `(1, 1, 0.060)` is in the readout line and pressing is visible in the 3D ball. |
| 4 | Definition of positive matrices (hermitian, no negative eigenvalues) and positive maps; here keeping the ball inside itself (`## Body`). | `once` | `## Body` (adds `A† = A` so *hermitian* is defined at first use). |
| 5 | Definition of unital: leaves the identity matrix unchanged (`## Body`). | `once` | `## Body`. |
| 6 | Not completely positive: on half of an entangled pair can fail positivity, so not a quantum channel (`## Body`). | `once` | `## Body`, narrowed truthfully to `For δ < 1` (at `δ = 1`, `Φ = I` *is* completely positive). Dropped undefined "(Choi test)" from `Readout line` `cp`. |
| 7 | Applied twice, `Φ` multiplies `z` by `δ²` (`## Body`, `Readout line`, `Readouts` `delta`). | `figure` | Shown in `Readout line` (`twice, by (1, 1, 0.0036)`) and figure labels (`once: height 0.060`, `twice: height 0.0036`). Dropped from `## Body`. |
| 8 | Defect `η = ‖Φ² − Φ‖` is the largest difference on matrices of norm ≤ 1, norm = largest singular value (`## Body`). | `once` | `## Body`. |
| 9 | Here `η = δ(1 − δ)` (`## Body`, `Readouts` `defect`). | `once` | `## Body`. |
| 10 | Static worked-example values `δ = 0.06`, `η = 0.0564` in `## Body`. | `figure` | Shown live in `Readout line`, corner registration note, and `presetWorked`; static values in `## Body` go stale when `δ` changes. |
| 11 | `## Caption` describing cyan ball, near-black once, pink twice, green P, corner marks (`## Caption`, unrendered). | `figure` | Unrendered; all ink meanings are in `## Key` and the corner registration label (`RegMarks`). Kept concise. |
| 12 | 3D surface dots are 0.1 apart in height and spacing; pink dots are after `Φ²`; drag interactions (`ballCaptionRows`). | `once` | `Labels` `ballCaptionRows` (required by `GRAMMAR.md` §3: state the screen pitch). Keyboard instructions stay in `ballLabel` (`aria-label`). |
| 13 | Magnified side view: heights ×K, widths to scale, cyan hairline frame, pink holes 0.1 across and `0.1/K` high (`magCaption`). | `once` | `Labels` `magCaption` (pitch required by `GRAMMAR.md` §3; cyan frame explanation dropped as redundant with the figure and key). |
| 14 | Six small multiples at heights ×5, holes `0.1 × 0.02`, clickable to set `δ` (`sixCaption`). | `once` | `Labels` `sixCaption`. |
| 15 | Point trajectory `(x,y,z) → once → twice` and step size (`Readouts` `point`). | `once` | `Readouts` `point` (compressed from 27 words to 12 words). |
| 16 | Nearby exact idempotent `P` flattens the ball to `z = 0` (`exactFlat`). | `once` | `Readouts` `exactFlat` (9 words). |
| 17 | `485η = 27.35` bound says nothing at this `η`; computed true error is `0` (`jordanWeak`). | `once` | `Readouts` `jordanWeak` (kept as required caveat; refers to "algebra bound (sheet 3)" to avoid using *Jordan algebra* before Sheet 3 defines it). |
| 18 | Presets (`symmetrisation`, `transpose` not idempotent: applied twice is the identity, `η = 2`), threshold `1/16`, `P` existence `< 1/4`, undefined at `1/4` (`Readouts`). | `once` | Kept in their respective state-dependent `Readouts` templates. |
| 19 | `Readout line` `dist`: `‖Φ − P‖, at most 4η`. | `once` | Fixed accuracy to `‖Φ − P‖ (hermitian), ≤ 4η` so the theorem's hermitian-input condition is stated cleanly here too. |

### Sentences kept long for truthfulness (`01-twice.md`)

- `## Body` retains all eight foundational definitions (`Bloch vector / Pauli X, Y, Z`, `positive matrix`, `hermitian A† = A`, `positive map`, `unital`, `completely positive / quantum channel` qualified by `For δ < 1`, `defect η`, `operator norm`) so no later sheet uses an undefined term.
- `presetTranspose` keeps "Not idempotent: applied twice it is the identity, so η = 2 and nothing here applies."
- `jordanWeak` keeps the full caveat that `485η` says nothing at this `η` while the true error is `0`.

### Proposed code changes (`01-twice.md`)

- Delete unused blocks `## Lead` and `## Caption` from `01-twice.md` (and `text.lead`, `text.caption` from `s1.ts`), which `Section1.svelte` no longer renders.
- Delete unused keys from `01-twice.md`: `Readouts` `delta`, `defect`, `inRange`, `presetWorked`; `Labels` `presets`, `trueTitle`, `trueCaptionNoWindow`, `trueCaption`, `slugNote`.
- Consider hiding `exactFlat` / `exactIdentity` on Sheet 1, since the 3D ball already labels `P: the disc` / `P: all of the ball` in green and the magnified view labels `P: height 0, exact`.

---

## Sheet 2: The exact projection nearby (`02-exact-nearby.md`)

**Default visible words:** 300 → 149 (`Lead`: 36 → 24; `Body`: 133 → 63; `Captions` + `dragHint` + `galleryCaption`: 131 → 62; default `Readouts`: 0 → 0). **Key:** 46 → 23. **Readout line + header:** 55 → 46.

### Fact list and decisions

| # | Original fact | Decision | Where / reason |
|---|---|---|---|
| 1 | Near an almost-idempotent map lies an exact idempotent `P`, built by moving eigenvalues near 1 to 1 and near 0 to 0 (`## Lead`). | `once` | `## Lead` (24 words). |
| 2 | Exact idempotents have eigenvalues only at 0 and 1; almost-idempotent maps have them nearby (`## Body`). | `once` | `## Body`. |
| 3 | In the worked example, `Φ` has eigenvalue 1 on `1, X, Y` and `δ` on `Z` (`## Body`). | `figure` | Shown in row `Φ` of the snap figure (`1, 1, 0.06`) and on Sheet 1; static text also goes stale when rings are dragged. |
| 4 | Kitaev's power-series formula `P = ½[I + (2Φ − I)(I − 4(Φ − Φ²))^(−1/2)]` works whenever `η < 1/4` (`## Body`). | `once` | `## Body`. |
| 5 | In the worked example, `P` keeps `1, X, Y` and sends `Z` to 0, flattening the ball onto the disc (`## Body`). | `elsewhere` | Already stated on Sheet 1 (`exactFlat`) and shown in the first ball of the gallery. |
| 6 | Whenever `η ≤ 1/16`, the first theorem gives `‖P − Φ‖ ≤ 4η` on hermitian matrices (`## Body`, `Readout line`). | `once` | `## Body` (with both conditions `η ≤ 1/16` and `on hermitian matrices`) plus `Readout line` `dist`. |
| 7 | `P` is exact, but need not be positive (`## Body`, `pNotPositive`, gallery). | `once` | `## Body` (pointing directly to *slanted eigenvectors*) plus state caveat `pNotPositive`. |
| 8 | Snap rows apply `x ↦ 3x² − 2x³` to the row above; pink bars measure distance from 0 or 1; green last row is exact `P` (`## Caption`). | `once` | `## Caption` (27 words; dropped re-narration of SVG headers `eigenvalues, 0 to 1`, `farthest eigenvalue from 0 or 1, one hole per decade`, and registration crosses). |
| 9 | Gallery of 7 maps in side view (`x` across, `z` up); green rings mark where `P` leaves the ball; click to load, active tracks top row (`galleryCaption`). | `once` | `Labels` `galleryCaption` (dropped re-narration of cyan/black/green/pink ink meanings already in `## Key`). |
| 10 | Non-default state caveats: `η > 1/16`, eigenvalue `½`, `η ≥ 1/4`, `Φ` not positive, `P` not positive (`## Readouts`). | `once` | Kept concise in `## Readouts`, preserving every validity condition. |

### Sentences kept long for truthfulness (`02-exact-nearby.md`)

- `## Body` keeps Kitaev's full formula with "power-series" and "whenever η < 1/4", and keeps both "Whenever η ≤ 1/16" and "on hermitian matrices" on the `4η` bound.

### Proposed code changes (`02-exact-nearby.md`)

- None required; all keys and blocks are used cleanly. (`lamList` in `s2.ts` is an unused helper.)

---

## Sheet 3: Why the product turns Jordan (`03-jordan.md`)

**Default visible words:** 252 → 186 (`Lead`: 32 → 24; `Body`: 144 → 107; `Caption` + `discHint`: 65 → 45; default `Readout`: 11 → 10). **Key:** 14 → 12. **Readout line + header:** 30 → 30.

### Fact list and decisions

| # | Original fact | Decision | Where / reason |
|---|---|---|---|
| 1 | A positive map may reverse product order; the surviving product is the symmetrised Jordan product `a∘b = (ab + ba)/2`, which ignores order (`## Lead`, repeated in `## Body`). | `once` | `## Lead` only; formula and "ignores order" removed from `## Body`. |
| 2 | Kitaev's completely positive case uses the ordinary matrix product (`## Body`). | `once` | `## Body`. |
| 3 | For merely positive maps, the general tool is Kadison's inequality `Φ(a)² ≤ Φ(a²)` for hermitian `a`, controlling squares rather than products of distinct observables (`## Body`). | `once` | `## Body`. |
| 4 | The transpose is positive and reverses product order, `(ab)ᵀ = bᵀaᵀ` (`## Body`, `transposeOn`). | `once` | `## Body` (plus `transposeOn` when toggled). |
| 5 | The transpose is positive, not completely positive, and not idempotent: applied twice it is the identity (`transposeNote`). | `once` | `Labels` `transposeNote` (kept verbatim). |
| 6 | `a∘b` keeps hermitian matrices hermitian (`## Body`). | `once` | `## Body`. |
| 7 | Rules of `∘`: commutativity `a∘b = b∘a` and Jordan identity `((a∘a)∘b)∘a = (a∘a)∘(b∘a)`; a real space of hermitian matrices closed under `∘` is a Jordan algebra (`## Body`). | `once` | `## Body`. |
| 8 | Qubit range `a·1 + xX + yY` is a Jordan algebra: `X∘Y = 0` and `X∘X = Y∘Y = 1` stay inside, while `XY = iZ` leaves (`## Body`). | `once` | `## Body`. |
| 9 | Matrix figure: each cell is the complex plane around its cross at 0; `ab` black, `ba = (ab)†` pink; green where they agree (`a∘b`), pink where they differ (commutator `ab − ba`); holes 0.1 apart (`## Caption`). | `once` | `## Caption` (36 words, keeping hole pitch and `ba = (ab)†`). |
| 10 | Interactive hints and state readouts (`discHint`, `general`, `commuting`, `transposeOn`, `qubitRange`). | `once` | Tightened in `## Labels` and `## Readouts`. |

### Proposed code changes (`03-jordan.md`)

- **CSS bug (visible at 1440 px):** `Section3.svelte` sets `.prose .section { columns: 2; }` inside `.prose`, which already inherits `columns: 2` from `page.css`. With two paragraphs in `## Body`, both paragraphs sit in two narrow columns on the **left half** of the sheet, leaving the right half blank. Fix: remove `columns: 2` from `.prose .section` (or set `.s3 .prose { columns: auto; }`) in `Section3.svelte`.

---

## Sheet 4: The genuine Jordan algebras (`04-targets.md`)

**Default visible words:** 233 → 152 (`Lead`: 28 → 23; `Body`: 128 → 88; `Caption`: 77 → 41; `Readouts`: none). **Key:** 8 → 8. **Readout line + header:** 35 → 35.

### Fact list and decisions

| # | Original fact | Decision | Where / reason |
|---|---|---|---|
| 1 | The theorems end in a genuine Jordan algebra (`## Lead`). | `once` | `## Lead`. |
| 2 | Every finite-dimensional JB-algebra is a block-diagonal direct sum of the five kinds shown (`## Lead` + `## Body`). | `once` | `## Lead` (dropped duplicate enumeration of real/complex/quaternion/octonion/spin from `## Body`, since the plate shows all five directly). |
| 3 | `n = 1` gives the real numbers (`## Body`). | `figure` | Shown at the start of the plate (`1 n=1`). |
| 4 | Definition of a JB-algebra: Jordan algebra with norm obeying `‖a∘b‖ ≤ ‖a‖‖b‖`, `‖a∘a‖ = ‖a‖²` and `‖a∘a‖ ≤ ‖a∘a + b∘b‖` (`## Body`). | `once` | `## Body`. |
| 5 | Spin factors are spanned by the identity and `m` anticommuting Pauli-type matrices (`## Body`). | `once` | `## Body`. |
| 6 | The lone exceptional algebra (`3×3` octonion hermitian, dim 27) cannot be realised inside ordinary hermitian matrices of any size under `∘`; all the other kinds can (`## Lead` + `## Body`, previously stated twice). | `once` | `## Body` only (removed duplicate from `## Lead`). |
| 7 | Jordan–von Neumann–Wigner (1934) classification was not assumed in the machine-checked proof: it comes out as the zero-error case of the second theorem (`## Body`). | `once` | `## Body` ("machine-checked proof" rather than "Lean", which is introduced on Sheet 8). |
| 8 | Plate reading rule: one square per entry, one green stroke per real parameter (1 on diagonal, `k` above, none below by conjugation), so strokes count dimension; spin factors show identity beside `m` generators; press any algebra (`## Caption`). | `once` | `## Caption` (41 words; dropped explicit `1, 2, 4, 8` list already printed as `k = 1, 2, 4, 8` on the plate). |

### Proposed code changes (`04-targets.md`)

- None required. (Note: `site/core/section6.test.ts` asserts that line 1 of `04-targets.md` matches the cross-reference inside `06-theorems.md` `## Statements`, so `# The genuine Jordan algebras` must stay verbatim.)

---

## Sheet 5: Cutting along a projection (`05-peirce.md`)

**Default visible words:** 343 → 191 (`Lead`: 23 → 22; `Body`: 150 → 91; `Caption` + `padHint`: 135 → 59; default `Readouts`: 35 → 19). **Key:** 49 → 10. **Readout line + header:** 40 → 40.

### Fact list and decisions

| # | Original fact | Decision | Where / reason |
|---|---|---|---|
| 1 | A projection `p` cuts every hermitian matrix into three pieces multiplied by `1`, `½` and `0` under `p∘` (`## Lead`, repeated in `## Body`, `## Caption`, `## Key`, `Readout line`, `Readouts` `half`, and SVG labels). | `once` | `## Lead` (plus the exact identities in `Readout line` and `×1`, `×½`, `×0` in the SVG). Dropped from `## Body`, `## Caption`, `## Key` and `half`. |
| 2 | Definition of projection: hermitian matrix with `p² = p` (`## Body`). | `once` | `## Body` (dropped "picks out a subspace", shown by the `v` pad). |
| 3 | With `q = 1 − p`, Peirce decomposition `a = pap + (paq + qap) + qaq`, written `a₁ + a½ + a₀` (`## Body`). | `once` | `## Body`. |
| 4 | How the second theorem's proof uses this: maximal nearly orthogonal approximate projections, Peirce cuts, recognising linked blocks as sheet 4's algebras, pairwise merging with error resets to stay dimension-independent (`## Body`). | `once` | `## Body` (compressed from 79 words to 51 words without dropping a step). |
| 5 | Matrix figure: hermitian `3×3` matrix `a` of norm 1 in a basis where `p` is diagonal; bar length = entry modulus (width 1, holes 0.125 apart); drag green knobs to change rank (`## Caption`). | `once` | `## Caption` (35 words, down from 97; drops re-explanation of cyan/green full/half/empty bars shown directly by the figure and key). |
| 6 | Direction pad: rank 1 projects onto `v`, rank 2 onto the plane perpendicular to `v` (green ellipse); dragging `v` rotates the basis while cuts stay fixed (`padHint`). | `once` | `Labels` `padHint` (24 words, down from 38). |
| 7 | Live block sizes and largest modulus in `a½` vs `p∘a½` (`Readouts` `pieces`, `half`). | `once` | Kept minimal in `## Readouts` (19 words total, down from 35). |

### Proposed code changes (`05-peirce.md`)

- **CSS bug (visible at 1440 px):** Same as Sheet 3 — `Section5.svelte` nests `.prose .section { columns: 2; }` inside `.prose { columns: 2; }` from `page.css`, squeezing both Body paragraphs into the left half of the sheet. Fix: remove `columns: 2` from `.prose .section` (or override `.s5 .prose { columns: auto; }`).
- **Optional simplification:** Consider removing the two live sentences (`pieces` and `half`) from `Section5.svelte` and deleting `## Readouts` in `05-peirce.md`: the readout line already gives `rank of p` and checks `p∘a½ = ½a½` to rounding, and the 3×3 matrix already shows the block dimensions and halved green bars visually. That would bring Sheet 5 down to 172 words.

---

## Sheet 6: The three theorems, stated plainly (`06-theorems.md`)

**Default visible words (excluding untouched `## Statements`):** 233 → 144 (`Lead`: 41 → 29; `Body`: 78 → 56; `Caption` + `rulerHint`: 92 → 40; default `Readout`: 22 → 19). **Key:** 24 → 12. **Readout line + header:** 52 → 52. **`## Statements`:** 531 tokens (untouched byte-for-byte).

### Fact list and decisions

| # | Original fact | Decision | Where / reason |
|---|---|---|---|
| 1 | Three theorems and a lower bound, all with explicit dimension-free constants; first applies at moderate `η`, second and third need `η` far too small for practical use (`## Lead`). | `once` | `## Lead` (29 words). |
| 2 | True error of worked example is 0 because `P`'s range is an exact Jordan algebra (`## Body`). | `elsewhere` | Already stated on Sheet 1 (`jordanWeak`, readout `0`) and Sheet 3 (`Body`). Removed from Sheet 6 `## Body`. |
| 3 | `10⁻¹¹⁰⁸` is a decimal point, 1107 zeros and a 1; theorems are true as stated, constants and thresholds are honest bounds far from optimal (`## Body`). | `once` | `## Body` (dropped duplicate "of no use yet for any computation" already in `## Lead`). |
| 4 | Lower bound shows the third theorem has the optimal linear rate: for any positive unital factorisation, the larger of the two errors is at least `η/8` (`## Body`). | `once` | `## Body` (tightened wording to match `n3_lower_bound_abstract` accurately: "larger of the two errors is at least `η/8`"). |
| 5 | `## Statements` (Setting, First, Second, Third theorems, Lower bound). | `once` | Untouched by hard rule. |
| 6 | Ruler: `{holes}` (1,111) holes from `485` down to `10⁻¹¹⁰⁸`; yellow marks first theorem across nearly every row and second/third only at the end of the last row (`## Caption`). | `once` | `## Caption` (29 words; dropped re-narration of `rulerTitle`, `1/16`, black ring, and pink rings already on the figure and in `## Key`). |
| 7 | Live threshold state (`first`, `firstVacuous`: `485η ≥ 1` says nothing, bites only below `1/485`; `firstOut`: above `1/16`). | `once` | `## Readouts` (uses exact boundary `485η ≥ 1` matching `reading().bites` in `site/core/section6.ts`). |
| 8 | Drag / keyboard instructions (`rulerHint`). | `once` | `Labels` `rulerHint` (11 words, down from 22). |

### Proposed code changes (`06-theorems.md`)

- None required; all keys and blocks are used cleanly.

---

## Sheet 7: One dimension short (`07-one-short.md`)

**Default visible words:** 289 → 195 (`Lead`: 30 → 24; `Body`: 159 → 98; `Caption`: 64 → 27; `Readouts` `member` + `simplex`: 36 → 46). **Key:** 9 → 7. **Readout line + header:** 45 → 45.

### Fact list and decisions

| # | Original fact | Decision | Where / reason |
|---|---|---|---|
| 1 | Exact `P` need not be positive, and sometimes no positive idempotent exists nearby: a map can imitate a Jordan algebra needing one more dimension (`## Lead`). | `once` | `## Lead` (24 words). |
| 2 | Kitaev asked whether every almost-idempotent quantum channel lies near an exact idempotent channel with a dimension-free bound; answer is no, even allowing any positive unital idempotent (`## Body`). | `once` | `## Body`. |
| 3 | First family (`side_spin`): for `k ≥ 4`, `m = 2k` anticommuting Pauli-type matrices with `1` span a spin factor needing size `2ᵏ` matrices to be realised faithfully; cutting to `n = 2ᵏ − 1` gives positive unital `Φ` with defect `≤ 2/n`, distance `≥ 1/3` from every exact positive unital idempotent (`## Body`). | `once` | `## Body` (all hypotheses and bounds preserved; `size 2ᵏ matrices` kept distinct from Jordan algebra dimension `2k + 1`). |
| 4 | Reason: an exact positive unital idempotent's fixed Jordan algebra fits on the same space (Effros and Størmer, 1979); this spin factor does not (`## Body`). | `once` | `## Body`. |
| 5 | Second family (`side_simplex`): quantum channels on `n − 1` dimensions, `n ≥ 256`, defect `≤ 2/n`, distance `≥ 1/64` from every positive unital idempotent (proved); found independently for channels by Tian (2026) (`## Body` + `Readouts` `simplex`, previously stated twice). | `once` | Consolidated into `Readouts` `simplex` (rendered directly under the figure); duplicate paragraph removed from `## Body`. |
| 6 | Figure: one distance scale from `Φ`, black edge at 0, pink offset by hermitian defect, dashed missing slot, green at proved `1/3` bound (`## Caption`, `greenLabel`). | `once` | `## Caption` (27 words, down from 64; drops `n = 15, 31, 63` already labelled on the strips). `greenLabel` updated to `exact positive unital idempotents: ≥ 1/3` (fits 390 px cleanly). |
| 7 | Selected row readout: `k`, `m`, `n`, `2ᵏ` (`Readouts` `member`) and `exact` / `bracket` / `bound` distinction (`Readout line`). | `once` | Kept verbatim in `Readouts` `member` and `Readout line`. |

### Sentences kept long for truthfulness (`07-one-short.md`)

- `## Body` keeps `k ≥ 4`, `m = 2k`, `size 2ᵏ matrices to be realised faithfully`, `n = 2ᵏ − 1`, `positive unital`, `defect ≤ 2/n`, `distance ≥ 1/3 from every exact positive unital idempotent`, and the Effros–Størmer reason.
- `Readouts` `simplex` keeps `n − 1 dimensions`, `n ≥ 256`, `defect ≤ 2/n`, `distance ≥ 1/64 from every positive unital idempotent`, and Tian (2026) for channels.
- `Readout line` keeps the three-way distinction between `exact`, `bracket` and `bound`.

### Proposed code changes (`07-one-short.md`)

- **Mobile overlap at 390 px:** `Section7.svelte` passes `symbol="defect on hermitian inputs"` to `<RegMarks>`, producing `pink printed off by defect on hermitian inputs = 0.0622 (1 = 140 px)`. At 390 px wide this wraps to two lines and collides with the sheet header `Almost idempotent positive maps`. Propose shortening the prop in `Section7.svelte` to `symbol="hermitian defect"` (or increasing mobile top padding slightly).

---

## Sheet 8: What is checked (`08-how-sure.md`)

*(Title changed from `# How sure we are` to `# What is checked` to honour the no-"we" rule; flagged for reviewer in case the original heading from `summary.tex` is preferred.)*

**Default visible words:** 171 → 137 excluding untouched `## Authorship` (219 → 185 including `## Authorship`: `Lead`: 26 → 23; `Authorship`: 48 → 48; `Body`: 86 → 74; `Caption` wide: 49 → 30; `mapHint`: 10 → 10). **Key:** 97 → 45 (every item now fits on a single line at 1440 px). **Readout line + header:** 33 → 27.

### Fact list and decisions

| # | Original fact | Decision | Where / reason |
|---|---|---|---|
| 1 | The three theorems, lower bound and both counterexample families were checked by a proof assistant with the constants and thresholds stated here (`## Lead`). | `once` | `## Lead` (23 words). |
| 2 | `## Authorship` (AI models produced/reviewed proofs and compared statements; Lean checked the eight theorems; no human mathematician has checked either yet). | `once` | Untouched by hard rule (48 words). |
| 3 | What a proof assistant checks; formalisation uses Lean 4 and Mathlib; classical theorems used were proved in Lean, not assumed (`## Body`). | `once` | `## Body` (removed "We" from "We used Lean 4"). |
| 4 | Three items not formalised: optimality of N1's rate `η` (paper only), second family entanglement breaking (not needed; defined inline), Adams's theorem (not used) (`## Body`). | `once` | `## Body` (all three caveats kept). |
| 5 | Proof map caption (`{lemmas}` written lemmas, one per table row, joined to what they use; `{theorems}` squares in `Main.lean`, joined to the lemmas it cites) (`## Caption`, `## Caption tall`). | `once` | `## Caption` (30 words, down from 49) and `## Caption tall` (33 words, down from 57; dropped dead-end sentence already shown by the `dead ends` label and key). |
| 6 | Key for all 8 glyphs (`square`, `disc`, `ink ring alone`, `thin ring`, `dashed ring`, `line`, `dotted line`, `bowed line`) (`## Key`). | `once` | `## Key` (45 words rendered, down from 97; preserves all 8 exact parser names, the `disc` partial-formalisation caveat, and the `bowed line` non-circularity caveat). |
| 7 | `## Axioms` (`propext`, `Quot.sound`, `Classical.choice`). | `once` | Untouched by hard rule. |
| 8 | Verification scripts (`check.sh`, `verify.sh`, ~20 min from fresh clone, prebuilt Mathlib downloaded rather than rechecked) (`Labels` `verify`). | `once` | `Labels` `verify` (31 words, down from 36; keeps Mathlib trust caveat). |
| 9 | Interactive mark readouts (`## Readouts`). | `once` | Compressed while keeping every key, placeholder, and partial-formalisation caveat (`part, not necessarily all, formalised`). |

### Sentences kept long for truthfulness (`08-how-sure.md`)

- `## Key` `disc` keeps `(part, not necessarily all, formalised)` and `bowed line` keeps `without a step-level circle`.
- `## Body` keeps all three "Not formalised" items and defines `entanglement breaking` inline.
- `Labels` `verify` keeps `downloading prebuilt Mathlib files rather than rechecking them`.

### Proposed code changes (`08-how-sure.md`)

- `Labels` `theoremsTitleShort` is defined in `08-how-sure.md` but never read by `s8.ts` or `Section8.svelte`; propose deleting it.

---

## Colophon (`09-colophon.md`)

**Words:** 517 → 345 (not currently rendered by `site/web`; trimmed for future web footer / PDF colophon, and "We" removed).

### Fact list and decisions

| # | Original fact | Decision | Where / reason |
|---|---|---|---|
| 1 | Author placeholder `{author}` (`## Author`). | `once` | `## Author`. |
| 2 | Seven literature/companion sources: Kitaev (arXiv:2405.02434 v2, Thms 12.1, 2.3, 12.3, Prop. 3.1, §1.2), Effros–Størmer (1979; facts proved directly in Lean), Tian (2026, Zenodo DOI), Hanche-Olsen–Størmer (JB-algebras, spin factors, JvNW 1934), Cohn (1954, Thm 4.2, proved in Lean), stochastic companion repo (`O(√η)`), `summary/summary.pdf` (`## Sources`). | `once` | `## Sources` (all 7 entries kept with exact citations and theorem numbers, phrasing tightened). |
| 3 | Repository URL and file roles: `Main.lean`, `STATEMENTS.md`, `STATUS.md` (`## Repository`). | `once` | `## Repository`. |
| 4 | Self-verification instructions: prerequisites (`elan`, `git`, `curl`), 3-line clone + `lean/scripts/verify.sh`, what `verify.sh` does (`cache get`, `lake build`, `PrintAxioms.lean`), failure conditions (`sorry`, custom axiom, `native_decide`, extra axioms), exact `VERIFIED:` / `NOT VERIFIED:` lines, trust boundary (Lean core, 3 axioms, downloaded prebuilt Mathlib), 2 Dec 2026 fresh-clone timing/disk numbers, pinned toolchain/manifest, `check.sh` (`## Checking the proofs yourself`). | `once` | `## Checking the proofs yourself` (trimmed from 267 to ~155 words; "We ran this..." rewritten impersonally as "Tested in fresh clones..."). |
| 5 | Design cue (Karel Martens) and typefaces (`Jost`, `Commissioner`, `Cutive Mono`) (`## Design`). | `once` | `## Design`. |

### Proposed code changes (`09-colophon.md`)

- `site/web/src/lib/content.ts` loads `0*.md` but filters `sections` to `docNumber(d) >= 1 && docNumber(d) <= 8`, so `09-colophon.md` is not rendered on the web page. If a web colophon footer or sheet 9 is wanted, `content.ts` and `+page.svelte` need wiring for `docNumber(d) === 9`.

---

## Consolidated code-change proposals for the reviewer

1. **Fix nested multi-column bug on Sheets 3 and 5:** `Section3.svelte` (line 223) and `Section5.svelte` (line 239) set `.prose .section { columns: 2; }` inside `.prose { columns: 2; }` from `page.css`, confining two-paragraph bodies to the left half of the sheet at 1440 px. Remove `columns: 2` from `.prose .section` (or reset `.prose { columns: auto; }` inside those components).
2. **Fix 390 px registration-note overlap on Sheet 7:** `Section7.svelte` line 48 passes `symbol="defect on hermitian inputs"`, which wraps onto two lines and overlaps `Almost idempotent positive maps` at 390 px. Shorten to `symbol="hermitian defect"`.
3. **Delete unused prose blocks:** `00-front.md` `## Opening` (`text.opening` in `s1.ts`), `01-twice.md` `## Lead` and `## Caption` (`text.lead`, `text.caption` in `s1.ts`).
4. **Delete unused template keys:**
   - `01-twice.md`: `Readouts` `delta`, `defect`, `inRange`, `presetWorked`; `Labels` `presets`, `trueTitle`, `trueCaptionNoWindow`, `trueCaption`, `slugNote`.
   - `08-how-sure.md`: `Labels` `theoremsTitleShort`.
5. **Optional further cuts requiring component edits:**
   - Sheet 1 (`s1.ts`): drop `exactFlat` / `exactIdentity` live lines (the 3D ball and magnified side view already label `P` directly).
   - Sheet 5 (`Section5.svelte` / `s5.ts`): drop the `pieces` and `half` live sentences (rank, block geometry and exact halving are already shown in the readout line and 3×3 matrix).
6. **Confirm Sheet 8 heading:** `# How sure we are` was changed to `# What is checked` to satisfy the no-"we" rule; revert if the original heading matching `summary/summary.tex` is preferred.
