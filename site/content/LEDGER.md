# Truth ledger

One row for every factual sentence and every number in the content files. Status is one of `machine-checked`, `proved on paper only`, `computed in the page`, `from the literature`. Sources: `S§…` is a section of `summary/summary.tex` ("glance" = "Main results at a glance"; "question", "known", "aim", "state", "lean" = the sections "The question", "What was known", "The aim of this project", "Current state", "Machine-checked proofs"); `Main.lean` names are theorems in `lean/AlmostIdempotent/Main.lean`; `D§…` is an entry of `dictionary.tex`; `K` is Kitaev, arXiv:2405.02434v2, read in `refs/kitaev-2405.02434/`; "hand" is the hand check recorded in `design/PLAN.md` §4 and `design/DESIGN-BRIEF.md` (Checks); "engine" is `site/engine/` (tests in `*.test.ts`, facts listed in its `README.md`).

Definitions (positive, unital, idempotent, norm of a map, Jordan product, Jordan algebra, JB-algebra) are marked `from the literature` and point to the dictionary entry the page follows.

File format of the content files: `## Lead`, `## Body`, `## Statements` (section 6 only), `## Caption`, `## Key`, `## Readouts` (templates; placeholders in braces are computed by the page).


Ledger brought in step with the text at commit 7a0c994 (2 December 2026). Interface words with no factual content (`Presets`, `yes`, `no`, `inside`, `outside`, drag and keyboard hints, figure titles) have no row. "WRONG fixed" marks a sentence corrected in the truth check of that date.

## 00-front.md

| sentence | source | status |
|---|---|---|
| Lead: "If applying a positive unital map twice comes close enough to applying it once, then a map nearby gives exactly the same result twice as once." | `n1` (`P² = P`, `‖P − Φ‖ₛₐ ≤ 4η` for `η ≤ 1/16`); D§"Spectral idempotent P" | machine-checked |
| Lead: "That nearby map need not be positive." | D§"Spectral idempotent P" ("P need not be positive"); engine: the `oblique` preset of `site/core/exact.ts` (Φ positive, η = 0.0581 ≤ 1/16, P not positive; recomputed) | from the literature (dictionary); computed in the page (example) |
| Subtitle: "Maps on matrices that are almost idempotent, and the Jordan algebras they nearly keep." | S§glance N1; `n1` | machine-checked (a title; the content is the first theorem) |
| Opening: "A map is idempotent if doing it twice is the same as doing it once." | S§question | from the literature (definition) |
| Opening: "This page is about positive unital maps for which twice is only almost once: what such a map nearly keeps multiplies like a Jordan algebra, up to an error proportional to the defect." (WRONG fixed: "unital" was missing) | S§glance N1; `n1` (error `485η` for `η ≤ 1/16`) | machine-checked |
| Credit: "The completely positive case, for quantum channels, is due to Alexei Kitaev, *Almost-idempotent quantum channels and approximate C\*-algebras*, arXiv:2405.02434 (Theorems 2.3, 12.1 and 12.3 there)." | K Thm 2.3 ("Any finite-dimensional ε-C\* algebra A is O(ε)-isomorphic to some C\* algebra B"), Thm 12.1, Thm 12.3, read in `refs/kitaev-2405.02434/kitaev-2405.02434.pdf` (v2, 11 Feb 2025) | from the literature |
| Credit: "Here the maps are only positive." | NORTHSTAR (setting: positive unital) | from the literature (project record) |

## 01-twice.md

| sentence | source | status |
|---|---|---|
| Lead: "A map is idempotent when applying it twice gives the same as applying it once." | S§question | from the literature (definition) |
| Lead: "The map here comes close when δ is small: the second application then changes almost nothing." | η = δ(1 − δ), small when δ is small; worked example η = 0.0564 (engine `press`) | computed in the page |
| "A qubit state is a point (x, y, z) in a ball, its Bloch vector: the matrix ½(1 + xX + yY + zZ), with X, Y and Z the Pauli matrices." | standard; engine `qubit.ts` | from the literature |
| "The map Φ keeps x and y and multiplies z by δ: it presses the ball towards the disc z = 0." | definition of the example, Bloch matrix diag(1, 1, δ); `site/core/press.ts` | computed in the page |
| "Φ is positive: it sends positive matrices (hermitian, with no negative eigenvalue) to positive matrices, so the ball stays inside itself." | D§"Positive, unital"; S§question (positive matrix); engine `isPositiveUnitalQubit` (0 ≤ δ ≤ 1) | computed in the page |
| "It is unital: it leaves the identity matrix unchanged." | engine `unitalQubitMap` | computed in the page |
| "For δ < 1 it is not completely positive: applied to one half of an entangled pair it can produce something that is not a state, so it is not a quantum channel." | S§question (complete positivity); recomputed: for Bloch diag(λ₁, λ₂, λ₃) complete positivity needs \|λ₁ + λ₂\| ≤ 1 + λ₃, here 2 ≤ 1 + δ, false for δ < 1; engine README (Choi eigenvalues −0.47, 0.47, 0.47, 1.53 at δ = 0.06) | computed in the page |
| "The defect η = ‖Φ² − Φ‖ is the largest change the second application makes to a matrix of norm at most 1, the norm being the largest singular value." | S§question (norm of a map); D§"Norms of maps", D§"Defect η" | from the literature (definition) |
| "Here η = δ(1 − δ)." | recomputed: Φ² − Φ kills 1, X, Y and sends Z to (δ² − δ)Z; \|Tr(XZ)/2\| ≤ ‖X‖ for every X, with equality at X = Z, so ‖Φ² − Φ‖ = δ − δ²; engine `blochMapNorm`, `qubitMaps.test.ts` | computed in the page |
| Caption: "The ball of qubit states: cyan before the map, the near-black outline after Φ once, pink after Φ twice, green the exact idempotent P." | `site/core/section1.ts`, `ball3d.ts` | computed in the page |
| Key: "…yellow, where the first theorem applies." | `n1` (`n1Threshold` = 1/16) | machine-checked |
| Readout `delta`: "δ = {delta}. Once, the ball is pressed to height {delta}. Twice, to {delta2}." | T² = diag(1, 1, δ²) | computed in the page |
| Readout `defect`: "Defect η = δ(1 − δ) = {eta}." | as above | computed in the page |
| Readout `point`: "The point ({x}, {y}, {z}) goes to … after one application and to … after two: the second moves it by {gap}." | `site/web/src/lib/s1.ts` `pointLine` | computed in the page |
| Readout `inRange`: "η = {eta} is at most 1/16: the first theorem applies." | `n1` (`n1Threshold`) | machine-checked |
| Readout `outOfRange`: "η is above 1/16: the first theorem says nothing about this map." | `n1` hypothesis `η ≤ 1/16` | machine-checked (scope of the theorem) |
| Readout `presetWorked`: "The worked example: δ = 0.06, η = 0.0564. Positive, unital, not completely positive." | 0.06 · 0.94 = 0.0564; CP test as above | computed in the page |
| Readout `presetSymmetrisation`: "Symmetrisation, X ↦ (X + Xᵀ)/2, flattens the ball onto the plane y = 0. It is exactly idempotent, and what it keeps are the real symmetric matrices." | Xᵀ = X, Yᵀ = −Y, Zᵀ = Z, so Bloch diag(1, 0, 1), idempotent; its hermitian fixed points are the hermitian M with Mᵀ = M, the real symmetric matrices; engine README | computed in the page |
| Readout `presetTranspose`: "The transpose, X ↦ Xᵀ, reflects the ball in the plane y = 0. It is not almost idempotent: applied twice it is the identity, so η = 2, and none of the three theorems applies to it." (WRONG fixed: it said "nothing on this page applies to it", but the lower bound holds for every positive unital map) | Bloch diag(1, −1, 1); ‖I − T‖ = 2, attained at X = iY (X − Xᵀ = 2X); engine README ("Φ² = I, so ‖Φ² − Φ‖ = 2"); the three theorems need η ≤ 1/16 | computed in the page |
| Readout `exactFlat`: "The exact idempotent P nearby flattens the ball onto the disc z = 0." | for δ < ½ the eigenvalue δ goes to 0: P = diag(1, 1, 0); D§"Spectral idempotent P" | computed in the page |
| Readout `exactIdentity`: "The exact idempotent P nearby is the identity." | for δ > ½ the eigenvalue δ goes to 1 | computed in the page |
| Readout `exactNoClaim`: "P still exists, because η is below 1/4, but above 1/16 the first theorem makes no claim about its distance from Φ." | D§"Spectral idempotent P" (`η < 1/4`); `n1` hypothesis | from the literature (dictionary); machine-checked (scope) |
| Readout `exactUndefined`: "At δ = {delta}, η = 1/4: the eigenvalue δ is as close to 1 as to 0, and P is not defined." | δ = ½: η = ¼ and I − 4(Φ − Φ²) has the eigenvalue 0 | computed in the page |
| Readout `exactItself`: "Here Φ is itself idempotent: the two impressions register, and P = Φ." | δ ∈ {0, 1} | computed in the page |
| Readout `jordanWeak`: "The first theorem also says that what P keeps multiplies like a Jordan algebra (sheet 3) up to 485η = {bound}. At this η that allows errors of 100% or more. The true error, computed, is {err}." (WRONG fixed: it said "that says nothing"; for 1 ≤ 485η < 2(1 + 4η)³ the Jordan-identity bound is below the trivial estimate) | `n1` (`n1Const` = 485), shown when 485η ≥ 1 (`s1.ts`); true error: engine `rangeAlgebra.ts` (≈ 0: span{1, X, Y} is an exact spin factor) | machine-checked (bound); computed in the page (error) |
| Readout `jordanBites`: "The first theorem also says that what P keeps multiplies like a Jordan algebra (sheet 3) up to 485η = {bound}. The true error, computed, is {err}." | as above, shown when 485η < 1 | machine-checked (bound); computed in the page (error) |
| Readout line `range`: "range of the theorem, η ≤ 1/16"; Label `stripKey`: "yellow: η ≤ 1/16, the theorem applies" | `n1` (`n1Threshold`) | machine-checked |
| Readout line `dist`: "‖Φ − P‖ on hermitian inputs; at most 4η when η ≤ 1/16" | `n1` (fourth conjunct) for η ≤ 1/16; value computed: ‖Φ − P‖ = δ for δ < ½, 1 − δ for δ > ½, at most 4η = 4δ(1 − δ) on the whole strip | machine-checked (bound); computed in the page (value) |
| Readout line `bound`: "bound 485η"; `rangeError`: "error of what P keeps"; `cp`: "completely positive" | `n1Const`; engine | computed in the page |
| Labels `presetPName`: "P itself, δ = 0"; `presetIdentityName`: "the identity, δ = 1" | P = diag(1, 1, 0) for δ < ½ | computed in the page |
| Labels `ballCaption*`, `trueCaption*`, `sixCaption`: holes and dots 0.1 apart, each dot covering the fraction \|z\| of its cell or patch, pink dots the same dots after Φ twice | `site/core/section1.ts`, `ball3d.ts` (`HOLE_STEP`) | computed in the page |
| Labels `magCaption`, `magCaptionTrue`: "…its area is how far Φ² moves that dot, largest at the pole, where it is η." | a dot at height z after Φ moves by \|δz − δ²z\| = η\|z\| | computed in the page |
| Label `figBracket`: "bracket: gap at the pole = η = {eta}" | δ − δ² = η | computed in the page |
| Label `slugNote`: "registration crosses: second impression offset by η" | `site/core/furniture.ts` | computed in the page |

## 02-exact-nearby.md

| sentence | source | status |
|---|---|---|
| Lead: "Close to an almost-idempotent map lies an exactly idempotent one, P." | D§"Spectral idempotent P"; K Prop. 3.1 (‖P̃ − P‖ ≤ ‖2P − I‖·O(δ) for δ < 1/4); `n1` (4η for η ≤ 1/16) | from the literature; machine-checked (the 4η bound) |
| Lead: "It is built from Φ by moving each eigenvalue near 1 exactly to 1 and each eigenvalue near 0 exactly to 0." | D§ formula: on an eigenvector with eigenvalue λ it gives ½[1 + (2λ − 1)((2λ − 1)²)^{−1/2}] ∈ {0, 1}; engine `spectral.ts` | computed in the page |
| "An exactly idempotent map has no eigenvalues other than 0 and 1; an almost-idempotent map has eigenvalues close to them." | Φv = λv gives (Φ² − Φ)v = (λ² − λ)v, so \|λ² − λ\| ≤ η | proved on paper only (one line, given here) |
| "The formula, taken from Kitaev's paper, is P = ½[I + (2Φ − I)(I − 4(Φ − Φ²))^(−1/2)], with the inverse square root expanded as a power series." | K Prop. 3.1, eq. (3.6) (θ(2P − I), θ(X) = ½(I + sgn X)), with (2Φ − I)² = I − 4(Φ − Φ²); D§"Spectral idempotent P" | from the literature |
| "It works whenever η is below 1/4." | D§ ("For η < 1/4"); K Prop. 3.1 (δ < 1/4) | from the literature |
| "The first theorem says that P differs from Φ by at most 4η on hermitian matrices whenever η ≤ 1/16." | `n1` (fourth conjunct) | machine-checked |
| "P is exactly idempotent but need not be positive: press *slanted eigenvectors* below." | D§ ("P need not be positive"); `oblique` preset (recomputed: Φ positive, η = 0.0581 ≤ 1/16, P not positive) | from the literature; computed in the page (example) |
| Caption: "Each row applies x ↦ 3x² − 2x³ to the row above, starting from Φ. Black rings are the eigenvalues of that impression; … the pink ring is the eigenvalue farthest from 0 or 1. The last row, in green, is P: exactly on 0 and 1." | engine `spectralIdempotentIteration`; spectral mapping theorem; `site/core/exact.ts` | computed in the page |
| Key: "…the crosses at the end of each row are off by the defect of that impression." | `exact.ts` (`iterateDefects`) | computed in the page |
| Readout `aboveThreshold`: "η = {eta} is above 1/16. P still exists, because η is below 1/4, but the first theorem makes no claim about its distance from Φ." | D§ (`η < 1/4`); `n1` hypothesis | from the literature; machine-checked (scope) |
| Readout `formulaFails`: "An eigenvalue is ½, as close to 1 as to 0: η = {eta}, and the formula does not define P." | λ = ½ gives \|λ² − λ\| = ¼ and the inverse square root of 0 | computed in the page |
| Readout `quarter`: "η = {eta} is not below 1/4, where the formula is not claimed to work; the iteration still finds an exact P, at distance {dist} from Φ." | `exact.ts` | computed in the page |
| Readout `phiNotPositive`: "Φ is not positive at these eigenvalues, so no theorem on this page applies to it. P exists and differs from Φ by {dist}." | every theorem and the lower bound assume Φ positive; engine `isPositiveUnitalQubit` | computed in the page |
| Readout `pNotPositive`: "P is exactly idempotent but not positive: it sends part of the ball outside itself, by {by}." | `exact.ts` (`pOvershoot`) | computed in the page |
| Readout line `dist`: "‖Φ − P‖ on hermitian inputs; at most 4η when η ≤ 1/16" | `n1` for η ≤ 1/16; value computed (at the seven presets ‖Φ − P‖ ≤ 4η, recomputed) | machine-checked (bound); computed in the page (value) |
| Readout line `steps`, `series`, `phiPos`, `pPos` | engine `spectral.ts`, `exact.ts` | computed in the page |
| Label `noLimit`: "no limit: an eigenvalue ½ stays at ½" | 3·¼ − 2·⅛ = ½ | computed in the page |
| Label `galleryCaption`: "Seven maps from the side … green rings mark where P leaves the ball." | the seven presets of `exact.ts` | computed in the page |
| Labels `presetPlane`, `presetLine`, `presetPast` ("η above 1/16": diag(1, 1, 0.2), η = 0.16), `presetHalf` | `exact.ts` | computed in the page |

## 03-jordan.md

| sentence | source | status |
|---|---|---|
| Lead: "A positive map may reverse the order of a product." | the transpose, S§question | from the literature |
| Lead: "The product that survives is the one that does not depend on order, a∘b = (ab + ba)/2, called the Jordan product." | D§"Jordan product"; S§aim | from the literature |
| "For completely positive maps, Kitaev worked with the ordinary matrix product." | K §1.2 and Thm 12.1 (product Φ̃(XY)) | from the literature |
| "For a unital map that is only positive, the general tool is Kadison's inequality, Φ(a)² ≤ Φ(a²) for every hermitian a, which controls squares but not products of two different matrices." (WRONG fixed: "unital" was missing; the inequality fails for 2·id) | D§"Kadison's inequality" (positive unital Φ, hermitian a); S§aim; S§lean (proved inside the formalisation) | from the literature (also proved inside the Lean development, not a headline theorem) |
| "The transpose shows why: it is positive, and it turns ab into bᵀaᵀ, the product in the opposite order." | S§question; (ab)ᵀ = bᵀaᵀ | from the literature |
| "The Jordan product is commutative and satisfies the Jordan identity ((a∘a)∘b)∘a = (a∘a)∘(b∘a), a weak form of associativity." | D§"JB-algebra" ((x²y)x = x²(yx)) | from the literature |
| "A real space of hermitian matrices closed under ∘ is a Jordan algebra." | D§"JB-algebra", JC-algebra (HOS 3.1.2) | from the literature |
| "In the qubit example the matrices P keeps, t·1 + xX + yY, form one: X∘Y = 0 stays inside, while XY = iZ leaves." | P = diag(1, 1, 0) for δ < ½; Pauli algebra | computed in the page |
| Caption: "…ba = (ab)† in pink … Green is where the two agree, centred on a∘b; the pink is as wide as the commutator ab − ba. Holes are 0.1 apart." | (ab)† = ba for hermitian a, b; `site/core/section3.ts` | computed in the page |
| Readouts `general`, `commuting` ("ab = ba = a∘b"), `transposeOn` ("onto bᵀaᵀ"), `qubitRange` ("a∘b = X∘Y = 0 … ab = XY = iZ … on the diagonal", iZ = diag(i, −i)) | Pauli algebra; `section3.ts`, `section3.test.ts` | computed in the page |
| Readout line `commNorm`, `defect`, `reversed`, `jordanKept` | `section3.ts` | computed in the page |
| Label `transposeNote`: "positive, not completely positive, not idempotent: applied twice it is the identity" | S§question; (Xᵀ)ᵀ = X | from the literature |

## 04-targets.md

| sentence | source | status |
|---|---|---|
| Lead: "The second and third theorems end in a genuine JB-algebra, a Jordan algebra with a norm like the matrix norm, and in finite dimensions there are only a few kinds." | `n2`, `n3` (output `JBModel s`); `jbModel_laws`; D§"Finite-dimensional JB-algebras" (HOS 2.9.6) | machine-checked |
| Lead: "All but one can be realised inside ordinary hermitian matrices." | D§ (Albert algebra not special, HOS Cor. 2.8.5); HOS 3.1.8 | from the literature |
| "A JB-algebra is a Jordan algebra with a norm that behaves like the operator norm: ‖a∘b‖ ≤ ‖a‖‖b‖, ‖a∘a‖ = ‖a‖² and ‖a∘a‖ ≤ ‖a∘a + b∘b‖." | D§"JB-algebra" (HOS Def. 3.1.4) | from the literature |
| "Every finite-dimensional one is a direct sum, that is a block-diagonal combination, of the kinds on the plate: hermitian matrices with real, complex or quaternion entries; spin factors, spanned by the identity and m anticommuting Pauli-type matrices; and one exceptional algebra, the hermitian 3×3 matrices with octonion entries, which hermitian matrices of no size can realise." | D§"Finite-dimensional JB-algebras" (HOS §2.9, Thm 2.9.6; Cor. 2.8.5); D§"Spin factor" | from the literature; also machine-checked as the ε = 0 case of `n2` (`lean/STATUS.md`, `N2.exactClassification`) |
| "This classification, due to Jordan, von Neumann and Wigner (1934), was not assumed in the formalisation: it comes out as the zero-error case of the second theorem." | S§lean ("Classical theorems proved, not assumed"); `lean/STATUS.md` (Literature inputs no longer needed); HOS reference [69], Annals Math. 35 (1934) | machine-checked |
| Caption: "One square per entry … one green stroke per real number … one on the diagonal and one, two, four or eight above it. Entries below the diagonal are conjugates and carry none, so the strokes count the dimension. A spin factor is the identity beside its m generators." | dimensions of ℝ, ℂ, ℍ, 𝕆; dim S_m = 1 + m (D§"Spin factor") | from the literature; computed in the page (counts) |
| Readout line `rule`: "strokes, n + k·n(n − 1)/2"; `ruleSpin`: "strokes, 1 + m"; `dim` | counting; Albert 3 + 8·3 = 27 | computed in the page |
| Labels `familyO`, `exceptional`, `memberN`, `memberM`: octonion row only at n = 3; spin factors m = 2 … 12 | `site/core/section4.ts` (`PLATE`) | computed in the page |

## 05-peirce.md

| sentence | source | status |
|---|---|---|
| Lead: "A projection p cuts every hermitian matrix into three pieces, which the Jordan product with p multiplies by exactly 1, ½ and 0." | D§"Peirce spaces" (HOS 2.6); p∘pap = pap, p∘(paq + qap) = ½(paq + qap), p∘qaq = 0; engine `peirce.ts` | computed in the page (direct computation) |
| "A projection is a hermitian matrix with p² = p." | definition | from the literature |
| "With q = 1 − p, every hermitian matrix splits as a = pap + (paq + qap) + qaq." | p + q = 1 | computed in the page |
| "This is the Peirce decomposition, and the three pieces are written a₁, a½ and a₀." | D§"Peirce spaces" | from the literature |
| "The second theorem deals with algebras in which every rule holds only approximately." | `n2` (`IsNormApproxJB`) | machine-checked |
| "Its proof finds approximate projections and cuts along them in this way." | S§state N2 "How" (i)–(ii) | proved on paper only (description of the proof) |
| "It takes a largest family of nearly orthogonal projections, recognises each linked block of pieces as one of the algebras of sheet 4, and merges the blocks two at a time, resetting the error after each merge so that it does not grow with the dimension." | S§state N2 "How" (iii)–(iv); node `t2-uniformity` ⟨1⟩5 ("the largest eligible size r"); `t2-assembly` | proved on paper only (description of the proof; the theorem is machine-checked) |
| Caption: "A hermitian 3×3 matrix a of norm 1 … holes are 0.125 apart … The green print of p∘a covers the bar fully in a₁, half of it in a½ and none of it in a₀." | engine `peirce.ts`; `site/core/section5.ts` | computed in the page |
| Readouts `pieces`, `half`; Readout line `rules`: "p² = p, p∘a₁ = a₁, p∘a½ = ½a½, p∘a₀ = 0, a₁ + a½ + a₀ = a", `exact`: "exact, checked to rounding" | engine `peirce.ts`, `peirce.test.ts` | computed in the page |
| Label `padHint`: rank one projects onto the line through v, rank two onto the plane at right angles to v | `section5.ts` | computed in the page |

## 06-theorems.md

| sentence | source | status |
|---|---|---|
| Lead: "Three theorems and a lower bound, each with an explicit constant that does not depend on the dimension." | S§glance; `n1`, `n2`, `n3`, `n3_lower_bound_abstract`; `lean/AlmostIdempotent/Constants.lean` | machine-checked |
| Lead: "The first applies at moderate η; the other two only at values of η far too small to be of practical use." | `n1Threshold` = 1/16; `n2Threshold` = 10⁻¹¹⁰⁵ (applied to ε = 485η); `n3Threshold` = 10⁻¹¹⁰⁸; S§glance ("the thresholds are absurdly small") | machine-checked (thresholds); the judgement is the summary's |
| "Written out, 10⁻¹¹⁰⁸ is a decimal point, 1107 zeros and a 1." | 10⁻ⁿ has n − 1 zeros after the point | computed in the page |
| "The theorems are true as stated; the large constants and the tiny thresholds are what the proof gives, with no attempt to make them sharp." | `n1`–`n3` (Lean); S§glance ("The constants are honest bounds and far from optimal; the thresholds are absurdly small") | machine-checked (truth); that no sharpening was attempted is the project record |
| "The lower bound shows that the third theorem has the right rate: however Φ is factored through a finite-dimensional JB-algebra by positive unital maps Δ and Υ, one of the two errors ‖ΔΥ − Φ‖ₛₐ and ‖ΥΔ − I‖ is at least ‖Φ² − Φ‖/8." (WRONG fixed: it said η/8, false when η is only an upper bound, as in the Setting below) | `n3_lower_bound_abstract`; S§glance N3 | machine-checked |
| In words (print only): "If η ≤ 1/16, an exactly idempotent map P lies within 4η of Φ on hermitian matrices, and what P keeps obeys each rule of a JB-algebra up to an error of 485η." | `n1` (ε = 485η relative to the norms in each rule) | machine-checked |
| In words (print only): "A product that obeys the rules of a JB-algebra up to a small enough error ε comes from a genuine JB-algebra, with norms and products changed by at most Cε." | `n2` (ε ≤ 10⁻¹¹⁰⁵, C = 4096·10⁷), `IsApproxIncl` | machine-checked |
| In words (print only): "For small enough η, Φ is within Cη of a decoder into a genuine JB-algebra followed by an encoder back into the hermitian matrices; decoding after encoding changes nothing, and the pair respects the Jordan product, each up to Cη." | `n3` (three inequalities, η ≤ 10⁻¹¹⁰⁸; the first on hermitian inputs) | machine-checked |
| Statements, Setting: H, B(H), operator norm, B(H)ₛₐ, positive, unital, ‖L‖, ‖L‖ₛₐ, "Throughout, Φ is positive, unital and ‖Φ² − Φ‖ ≤ η. No constant below depends on the dimension of H." | D§"Ambient objects", D§"Norms of maps"; `lean/STATEMENTS.md` (Common modelling, Difference 1) | from the literature (definitions); machine-checked (as the hypotheses of the theorems) |
| First theorem: "Suppose η ≤ 1/16. Let P = ½[I + (2Φ − I)(I − 4(Φ − Φ²))^(−1/2)] … Then P² = P, P(1) = 1, P sends hermitian matrices to hermitian matrices, and ‖P − Φ‖ₛₐ ≤ 4η." | `n1`, conjuncts 1–4 (`Main.lean` lines 58–63); `N1/Defs.lean` (binomial series) | machine-checked |
| First theorem: "Let R = P(B(H)ₛₐ), with the product a•b = P(a∘b), the unit 1, and the order and norm of the hermitian matrices. Then, with ε = 485η, for all x, y in R: ‖x•y‖ ≤ (1 + ε)‖x‖‖y‖; ‖x•x‖ ≥ (1 − ε)‖x‖²; x•x ≥ −ε‖x‖²·1; ‖((x•x)•y)•x − (x•x)•(y•x)‖ ≤ ε‖x‖³‖y‖." | `n1`, conjuncts 5–7; `IsOrderedApproxJB` (`Approx/Defs.lean` lines 51–60), field by field | machine-checked |
| "With ε = 0 these are the rules of a JB-algebra." | D§"ε-JB-algebra" ("At ε = 0 this is exactly a finite-dimensional JB-algebra with its canonical order") | from the literature |
| "The order η cannot be improved: explicit positive unital maps violate each rule by an amount proportional to η." | node `n1-sharp` (accepted); S§state N1; `lean/STATEMENTS.md` ("Not formalised: the optimality of the rate") | proved on paper only |
| Second theorem: definition of an approximate JB-algebra with defect ε (finite-dimensional real normed space, commutative bilinear product, element e, six inequalities) | `IsNormApproxJB` (`Approx/Defs.lean` lines 38–46), field by field; D§"norm-only ε-JB-algebra" | machine-checked (as the hypothesis of `n2`) |
| "Every nonzero algebra R of the first theorem is one, with the same ε." | `N2.forgetOrder` (`Approx/ClassUnit.lean` line 33: `[Nontrivial A]`, `0 ≤ ε`, ordered ⇒ norm-only, same ε); node `t2-class-unit` | machine-checked (not one of the eight theorems) |
| "If 0 ≤ ε ≤ 10⁻¹¹⁰⁵, there are a genuine JB-algebra J, a direct sum of the kinds listed on the sheet "The genuine Jordan algebras", and a linear bijection v from J to A with v(1) = e and, for all x, y in J, (1 − Cε)‖x‖ ≤ ‖v(x)‖ ≤ (1 + Cε)‖x‖ and ‖v(x)v(y) − v(xy)‖ ≤ Cε‖x‖‖y‖, where C = 4096·10⁷." | `n2` (`Main.lean` lines 134–140); `IsApproxIncl` (`Approx/Defs.lean` lines 66–71); `resetConstB`, `n2Threshold`; `jbModel_laws` | machine-checked |
| Third theorem: "Suppose η ≤ 10⁻¹¹⁰⁸. There are a genuine JB-algebra J with no exceptional summand and positive unital real-linear maps Δ … and Υ … such that, for all hermitian X and all x, y in J, ‖Δ(Υ(X)) − Φ(X)‖ ≤ Cη‖X‖, ‖Υ(Δ(x)) − x‖ ≤ Cη‖x‖, ‖Υ(Δ(x)∘Δ(y)) − x∘y‖ ≤ Cη‖x‖‖y‖" | `n3` (`Main.lean` lines 75–86; `s.albert = 0`) | machine-checked |
| "where C = 3·10⁶⁹·(5 + 485·4096·10⁷), about 6·10⁸²." | `n3Const`; recomputed: 485·4096·10⁷ + 5 = 19 865 600 000 005, times 3 is 59 596 800 000 015, so C = 5.96·10⁸²; engine `N3_CONST` | machine-checked (value); computed in the page (rounding) |
| "Positive means: Δ sends squares in J to positive matrices, and Υ sends positive matrices to squares in J." | `n3` hypotheses; `lean/STATEMENTS.md` Difference 3 | machine-checked (the formal encoding) |
| Lower bound: "For every positive unital Φ, with no condition on η, every finite-dimensional unital JB-algebra J and all positive unital real-linear Δ, Υ as above, the larger of ‖ΔΥ − Φ‖ₛₐ and ‖ΥΔ − I‖ is at least ‖Φ² − Φ‖/8." | `n3_lower_bound_abstract` (`Main.lean` lines 107–118), with c the larger error; `n3LowerConst` = 8 | machine-checked |
| Caption: "A ruler in powers of ten, one hole per decade: {holes} holes, from 485 at the top left down to 10⁻¹¹⁰⁸ at the bottom right. Yellow marks where each theorem applies: the first along almost the whole ruler, the second and the third only at the end of the last row." | exponents 2 down to −1108: 1,111 holes; `site/core/section6.ts` | computed in the page |
| Key: "…pink, the size of the error it allows, and the lower bound η/8." | the reader's η is a defect value on the ruler | computed in the page |
| Readout `first`: "Here the first theorem applies and 485η is below 1: its bound says something." | `section6.ts` (`bites`) | computed in the page |
| Readout `firstVacuous`: "Here the first theorem applies, but 485η is at least 1, so its bound allows errors of 100% or more. It bites only below η = 1/485." (WRONG fixed: "so its bound says nothing") | 1/485 = 0.00206; `section6.ts` | computed in the page |
| Readout `firstOut`: "Above η = 1/16 the first theorem does not apply." | `n1Threshold` | machine-checked |
| Readout line `first` "first theorem, η ≤ 1/16"; `four` "4η"; `b485` "485η"; `second` "second theorem, 485η ≤ 10⁻¹¹⁰⁵"; `third` "third theorem, η ≤ 10⁻¹¹⁰⁸"; `cEta` "Cη, C ≈ 6·10⁸²"; `lower` "lower bound η/8" | `n1Threshold`, `n1Const`, `n2Threshold` applied to ε = 485η through `N2.forgetOrder`, `n3Threshold`, `n3Const`, `n3LowerConst` | machine-checked |
| Readout line `decades`: "decades down to 10⁻¹¹⁰⁸" | `section6.ts` | computed in the page |
| Labels `secondTrack`: "second theorem, from 10⁻¹¹⁰⁵/485 down"; `thirdTrack`: "third theorem, from 10⁻¹¹⁰⁸ down" | as above | machine-checked |
| Labels `presetWorked`: "the worked example, 0.0564"; `presetBite`: "10⁻⁴, where 485η says something" (485·10⁻⁴ = 0.0485 < 1); `presetThird`: "10⁻¹¹⁰⁸, where the third theorem begins"; `bite`: "1/485"; `sixteenth`: "1/16" | arithmetic; thresholds as above | computed in the page |
| Label `plateNote`: "the setting, the three theorems and the lower bound" | the Statements block | from the literature (project record) |

## 07-one-short.md

| sentence | source | status |
|---|---|---|
| Lead: "The exact projection P need not be positive, and sometimes no positive unital one exists nearby." (WRONG fixed: "no positive one"; the Lean theorems exclude positive unital idempotents only) | D§"Spectral idempotent P"; `side_spin`, `side_simplex` | from the literature (first clause); machine-checked (second clause) |
| Lead: "Some almost-idempotent maps imitate a Jordan algebra that needs one more dimension than they have." | S§state Side result (dimension count); nodes `s-spin` (2ᵏ against 2ᵏ − 1), `s-simplex` | proved on paper only (the explanation; the theorems are machine-checked) |
| "Kitaev asked whether every almost-idempotent quantum channel is close to an exactly idempotent channel, with a bound independent of the dimension." | K §1.2, after eq. (1.16) ("Is it possible to approximate all η-idempotent UCP maps by idempotent ones … This seems to be an open problem") | from the literature |
| "The answer is no, … and it stays no even if the idempotent may be any positive unital map." (the credit is in the row of the readout `simplex`) | `side_simplex` (UCP Ψ, cb defect ≤ 2/n, distance ≥ 1/64 from every positive unital idempotent); S§state Side result | machine-checked |
| "For k ≥ 4, take m = 2k Pauli-type matrices that anticommute in pairs." | node `s-spin` ⟨2⟩1 (Pauli strings G₁ … G_{2k}); `side_spin` (`hk : 4 ≤ k`) | proved on paper only (construction; the theorem is machine-checked) |
| "With the identity they span a spin factor, which needs matrices of size 2ᵏ to be realised faithfully." | D§"Spin factor" (minimal faithful representation 2^⌊m/2⌋) | from the literature |
| "Cut them down to a subspace one dimension smaller, n = 2ᵏ − 1." | node `s-spin` ⟨2⟩1 (H_m = pK, p = I − ξξ*) | proved on paper only |
| "The resulting positive unital map Φ has defect at most 2/n, yet stays at distance at least 1/3 from every exactly idempotent positive unital map." | `side_spin` (`Main.lean` lines 148–155) | machine-checked |
| "What an exactly idempotent positive unital map E keeps is a Jordan algebra under the product E(a∘b), one that fits on the same space (Effros and Størmer, 1979); this spin factor does not fit." | Effros–Størmer Thm 1.4(1) and Lemma 1.2(2)–(3), read in `refs/effros-stormer-1979/ocr-pages/` (pp. 129–131); node `s-corner`; S§state Side result | from the literature (the facts used are proved inside `side_spin`, `SideResult/Corner`) |
| Caption: "The same strip printed twice for n = 15, 31 and 63 … the pink at the defect on hermitian inputs. The green edge at 1/3 is the proved lower bound on the distance to every exactly idempotent positive unital map. Dashed, at the far end: the one slot more a faithful spin factor needs." (WRONG fixed: "is the proved distance") | `side_spin`; `site/data/spin-family.json` ((n − 1)/n² = 0.0622, 0.0312, 0.0156) | machine-checked (1/3); computed in the page (defects) |
| Key: "near-black, Φ applied once; pink, Φ applied twice; green, exact positive unital idempotents." | legend | computed in the page |
| Readout `member`: "k = {k}: {m} anticommuting matrices on n = {n} dimensions, one short of {twoToK}." | m = 2k, n = 2ᵏ − 1; `spin-family.json` | computed in the page |
| Readout `simplex`: "A second family, of quantum channels on n − 1 dimensions with n ≥ 256, has defect at most 2/n and stays at distance at least 1/64 from every exactly idempotent positive unital map (proved)." | `side_simplex` (`Main.lean` lines 161–169; the cb defect bounds ‖Ψ² − Ψ‖) | machine-checked |
| Readout `simplex`: "It is the simplex channel of Tian (2026) and of Li, Lin and Ragone (2026), who showed it far from every idempotent channel; here the idempotent may be any positive unital map." Body: "The answer is no, as Tian and Li, Lin and Ragone showed in 2026, and it stays no even if the idempotent may be any positive unital map." | `nodes/s-simplex.tex` (Remark: "This is Tian's simplex channel on M_m, with m = n − 1", Tian eqs. (9)–(12), Thm 1.1); `refs/li-lin-ragone-2609.40214/appendix_sharpness.tex` (eq. sharp-simplex-maps and Prop. C.4: the same maps, UCP idempotents, cb norm); `side_simplex` for positive unital competitors | from the literature (both read); machine-checked (positive competitors) |
| Readout line `bound`: "defect, bound 2/n"; `dist`: "distance to exact, bound"; `atLeast`: "≥ {v}" (1/3) | `side_spin` | machine-checked |
| Readout line `sa`: "defect on hermitian inputs, exact" ((n − 1)/n²) | engine `spinFamilyDefectSa` (closed form, proof in its doc comment), `spin.test.ts` | computed in the page |
| Readout line `full`: "defect, full norm, bracket" ([numerical lower bound, 2(n − 1)/n²]) | engine `spinFamilyDefectLowerBound`; D§"Norms of maps" (‖L‖ ≤ 2‖L‖ₛₐ) | computed in the page |
| Label `greenLabel`: "exact positive unital idempotents: 1/3 or further" (WRONG fixed: "unital" was missing) | `side_spin` | machine-checked |
| Label `rowAria`: "k = {k}, n = {n}: second impression off by {v}" | `spin-family.json` | computed in the page |

## 08-how-sure.md

| sentence | source | status |
|---|---|---|
| Lead: "The three theorems, the lower bound and both counterexample families were checked by a computer proof assistant, with the constants and thresholds stated on this page." | S§lean ("What is checked"); `lean/STATUS.md` (all eight PROVED) | machine-checked |
| Authorship: "An AI model that had not written the formal statements compared them with the informal ones." | S§lean ("Are the formal statements the right ones?"); `lean/STATEMENTS.md` (Independent audit, 2026-12-02) | from the literature (project record) |
| Authorship: "The written proofs were produced and reviewed by AI models. AI models also wrote the formal proofs of the eight theorems, and Lean checked those." | S§glance ("How sure we are"); CLAUDE.md (who does what) | from the literature (project record) |
| Authorship: "No human mathematician has checked either yet." | S§glance ("No human mathematician has checked the proofs so far") | from the literature (project record) |
| "A proof assistant accepts a proof only after checking that every step follows from the axioms by the rules of logic." | S§lean | from the literature |
| "This one is Lean 4, with its library Mathlib." | S§lean | from the literature (project record) |
| "The classical theorems used were proved in Lean, not assumed." | S§lean ("Classical theorems proved, not assumed"); `lean/STATUS.md` (Classical inputs: all PROVED) | machine-checked |
| "Not formalised: that the first theorem's rate η cannot be improved (proved on paper only); that the second counterexample family is entanglement breaking, meaning that applied to half of any entangled pair it leaves an unentangled state (not needed); Adams's theorem on vector fields on spheres (not used)." | S§lean "What is not formalised" (i)–(iii); `lean/STATUS.md` (Adams side library removed) | from the literature (the summary's list) |
| Caption, Caption tall: "the {lemmas} rows of the written proof's lemma table, searches and dropped routes included … The {theorems} squares … are the theorems stated in Lean, joined to the lemmas Main.lean cites for them." | `site/data/proofmap.json` (56 rows of `dag.md`; 8 theorems), `counts.json` | computed in the page |
| Key: square "a theorem proved in Lean from the three axioms"; disc "a lemma named by a Lean docstring or the formalisation's architecture table, so part of it, not necessarily all, is formalised"; ink ring "proved on paper and reviewed, named by no Lean file"; thin ring "not reviewed, dropped from the final route, or superseded"; dashed ring "a search … no theorem claimed"; lines | `lean/STATUS.md`; `proofmap.json` (rules, 29 of 56 named in Lean); `dag.md` statuses (38 accepted, 2 draft, 10 off path, 1 superseded, 5 explored; recounted) | computed in the page |
| Labels `bandCount`: "{k} of the {n} lemmas on its route named in Lean"; `offRoute`; Readouts `stAccepted` … `stExplored`, `lemmaHead`, `routeServes`, `routeNone`, `uses*`, `inputs`, `leanDecl*`, `leanFiles`, `leanArch`, `leanHeadline`, `leanNone`, `theoremRests`, `theoremNoRoots` | `proofmap.json`; `dag.md`; `lean/ARCHITECTURE.md` | computed in the page |
| Readout `theoremHead`: "{plain}: {lean}, {file}, lines {first}–{last}. Proved in Lean on the three axioms." | `lean/STATUS.md` (`#print axioms` output); `site/data/lean-excerpts.json` | machine-checked |
| Labels `n1` … `jbModelLaws` (plain names of the eight theorems); `n3LowerBoundAbstract`: "lower bound, any finite-dimensional JB-algebra" | `Main.lean` | machine-checked |
| Label `verify`: "lean/scripts/check.sh fails unless each of the eight theorems depends on these three axioms only; lean/scripts/verify.sh repeats the whole check from a fresh clone in about twenty minutes. Mathlib's prebuilt files are downloaded, not rechecked." | `lean/scripts/check.sh`, `checks-lib.sh` (`check_axioms`: a subset of the three passes), `verify.sh` (`lake exe cache get`) | from the literature (project record) |
| Label `checked`: "Lean check recorded {date}, commit {commit}." | `lean/STATUS.md` (2026-12-02, e001bf4) | from the literature (project record) |
| Axioms: `propext` "propositional extensionality: two equivalent statements are equal."; `QuotSound` "a rule for forming quotients, sets of equivalence classes."; `ClassicalChoice` "the axiom of choice." | S§lean (wording); `lean/STATUS.md` (`#print axioms` output) | machine-checked |

## 09-colophon.md

| sentence | source | status |
|---|---|---|
| Kitaev: title, arXiv:2405.02434 (version 2); "Theorem 12.1 (the approximate C\*-algebra), Theorem 2.3 (closeness to a genuine C\*-algebra), Theorem 12.3 (the factorisation); Proposition 3.1 (the exact idempotent near an almost-idempotent element); the question about a nearby idempotent channel, section 1.2." | `refs/kitaev-2405.02434/kitaev-2405.02434.pdf` (v2): Thm 2.3, Prop. 3.1, §1.2 (open problem after eq. (1.16)), Thm 12.1, Thm 12.3, each read | from the literature |
| Effros–Størmer: title, "Mathematica Scandinavica 45 (1979), 127–138: the fixed points of a positive unital idempotent P form a Jordan algebra under the product P(a∘b), on a subspace of the same space." | `refs/effros-stormer-1979/ocr-pages/page-01.txt` (Math. Scand. 45 (1979), 127–138); Thm 1.4(1) (JC-algebra under r∗s = P(r∘s)) and Lemma 1.2(2)–(3) (er = re, eP(x)e = exe) | from the literature |
| "The formalisation proves the facts it needs directly." | `lean/STATUS.md` (Literature inputs no longer needed; `SideResult/Corner`) | machine-checked |
| Tian: title, "Zenodo, doi:10.5281/zenodo.22906336 (2026): the negative answer to Kitaev's question for completely positive idempotents." | `refs/tian-zenodo-22906336/tian-2026.txt` (title, abstract); `refs/README.md` | from the literature |
| Hanche-Olsen–Størmer, *Jordan Operator Algebras*: "JB-algebras, spin factors and the finite-dimensional classification of Jordan, von Neumann and Wigner (1934)." | `refs/hos/joa-m.md` (2.9.6, 2.9.7, 3.1.4; reference [69], 1934) | from the literature |
| Cohn: "*On homomorphic images of special Jordan algebras*, Canadian Journal of Mathematics 6 (1954), Theorem 4.2, used for the third theorem and proved in the formalisation." | `refs/cohn-1954/paper.pdf` (Thm 4.2, p. 259); `lean/STATUS.md` (`Inputs.cohn_reversal`, PROVED, reached by n3) | from the literature; machine-checked (its use) |
| "The commutative case, where Φ is a stochastic matrix and an exactly idempotent stochastic matrix within a constant times √η does exist" | S§known; `refs/aism-paper/` | from the literature |
| "The summary of the results in plain words: `summary/summary.pdf` in the repository." (WRONG fixed: it said "plain-text … with every statement in full"; the summary states several results only in words) | `summary/summary.tex` | from the literature (project record) |
| Repository address; "The formal statements are in `lean/AlmostIdempotent/Main.lean`; `lean/STATEMENTS.md` compares them line by line with the informal ones, and `lean/STATUS.md` records the axioms each result depends on." | the files themselves | from the literature (project record) |
| "You need elan, the Lean installer (github.com/leanprover/elan), together with `git` and `curl`." | `lean/scripts/verify.sh` lines 3–4 | from the literature (project record) |
| "The script downloads the pinned version of Mathlib … (`lake exe cache get`); builds the whole development with … Lake (`lake build`); and runs `scripts/PrintAxioms.lean`, which prints the axioms each of the eight main theorems depends on." | `verify.sh` lines 24–40 | from the literature (project record) |
| "It fails if any file contains an unproved statement (`sorry`), declares a new axiom, or uses `native_decide`, and it fails if any main theorem depends on an axiom other than `propext`, `Classical.choice` and `Quot.sound`." (WRONG fixed: it said the theorems must be "listed as depending on `propext`, `Classical.choice`, `Quot.sound` and nothing else"; the script also accepts a subset) | `verify.sh`, `checks-lib.sh` (`scan_forbidden`; `check_axioms`, which accepts a subset and "does not depend on any axioms") | from the literature (project record) |
| "If everything passes, its last line is `VERIFIED: all 8 main theorems built and checked by Lean; each depends only on propext, Classical.choice, Quot.sound.` and otherwise a line beginning `NOT VERIFIED:` that says what failed." | `verify.sh` lines 43–47 | from the literature (project record) |
| "Every file of this project is checked by Lean's kernel on your machine; beyond that, what is trusted is Lean's small core, these three axioms and Mathlib, whose prebuilt files are downloaded from Mathlib's official build rather than rechecked." | S§lean; `verify.sh` | from the literature (project record) |
| "This was run in fresh clones on 2 December 2026, on a laptop with 12 cores and 30 GB of memory that already had Lean installed: about 1 minute of download and 15 to 20 minutes of building, after which the clone took 8.5 GB of disk, plus 0.46 GB of downloaded Mathlib files …" | `README.md`, `lean/ARCHITECTURE.md` (the record); this machine reports 12 cores and 30 GB | from the literature (project record; not re-run here) |
| "The Lean and Mathlib versions are pinned in `lean/lean-toolchain` and `lean/lake-manifest.json`. The project's own gate, `lean/scripts/check.sh`, applies the same checks on the project's machine set-up." | the files; `check.sh` and `verify.sh` both source `checks-lib.sh` | from the literature (project record) |
| Design: "The design takes its cue from Karel Martens's overprinted monoprints. Type: Jost, Commissioner and Cutive Mono, with Noto Sans Math for mathematics and Noto Sans Mono for Lean code." | `design/DESIGN-BRIEF.md`; `site/web/src/lib/print/print.css` | from the literature (project record) |

## film.md

| on-screen words | source | status |
|---|---|---|
| `Φ, once` / `Φ, twice` / `η = 0.0564` | worked example, δ(1 − δ) at δ = 0.06 | computed in the page |
| `P² = P, exactly` | `n1` | machine-checked |
| `XY = iZ` / `leaves the disc` | Pauli algebra; P keeps span{1, X, Y} | computed in the page |
| `a∘b = (ab + ba)/2` | D§"Jordan product" | from the literature |
| `real numbers · complex numbers · quaternions · octonions · spin factors` (the plate's row names, from `04-targets.md`) / `spin factors · one exceptional, 27-dimensional` | D§"Finite-dimensional JB-algebras"; 3 + 8·3 = 27 | from the literature |
| `Jordan rules hold to within 485 η` / `for η ≤ 1/16, in any dimension` | `n1` | machine-checked |
| `Φ ≈ ΔΥ` / `for η ≤ 10⁻¹¹⁰⁸: all three errors ≤ Cη, C ≈ 6·10⁸²` | `n3` (C = 5.96·10⁸²) | machine-checked |
| `for every η: the two round-trip errors are never both below η/8` | `n3_lower_bound_abstract`, with η the map's own defect (storyboard note to beat 9) | machine-checked |
| `η → 0` / `no exact positive unital idempotent closer than 1/3` | `side_spin` | machine-checked |
| `checked by Lean 4` / `axioms: propext, Classical.choice, Quot.sound` | `lean/STATUS.md` | machine-checked |
| `Written proofs and formal proofs by AI models. The formal proofs checked by Lean.` / `No human mathematician has checked them yet.` | S§glance; CLAUDE.md | from the literature (project record) |
| `Twice is almost once` / `after Kitaev, arXiv:2405.02434` / repository address | K | from the literature |
| Storyboard note: "at η = 0.0564, 485η = 27.35 says nothing" | 485 × 0.0564 = 27.354; 27.35 exceeds the trivial bound 2(1 + 4η)³ = 3.68 on the Jordan defect, so here the bound really is empty | computed in the page |

## Print-only text (`site/web/src/lib/print/`)

The PDF also prints the sheets' own content (above), the Statements block of `06-theorems.md` verbatim, the colophon of `09-colophon.md`, and the front's Subtitle, Opening and Credit. The rows below are the words that exist only in the print components.

| sentence | source | status |
|---|---|---|
| `Statements.svelte`, results note: "These are the results as checked in Lean, each named in green beside it, except the one sentence marked beside the first theorem as not checked; yellow marks where each applies." | `Main.lean`; the first theorem's last sentence (optimality) is not in Lean and its rail says so | machine-checked (except that sentence) |
| Rail, first theorem: applies "η ≤ 1/16"; constant "485", "ε = 485η: the error allowed in each rule"; checked in Lean `n1` with its file and lines; note "Not checked in Lean: that the order η cannot be improved."; in words: the first sentence of `## In words` in `06-theorems.md` | `n1`; `lean/STATEMENTS.md` (Not formalised); `lean-excerpts.json` | machine-checked; the note is true (proved on paper only) |
| Rail, second theorem: applies "ε ≤ 10⁻¹¹⁰⁵"; constant "4096·10⁷", "C: norms and products are distorted by at most Cε"; `n2`; in words: the second sentence of `## In words` | `n2`, `IsApproxIncl` | machine-checked |
| Rail, third theorem: applies "η ≤ 10⁻¹¹⁰⁸"; constant "3·10⁶⁹·(5 + 485·4096·10⁷) ≈ 6·10⁸²", "C: each of the three errors is at most Cη"; `n3`; in words: the third sentence of `## In words` | `n3`, `n3Const` | machine-checked |
| Rail, lower bound: applies "no condition on η"; constant "1/8", "the larger of the two errors is at least ‖Φ² − Φ‖/8"; `n3_lower_bound`, `n3_lower_bound_abstract`; in words: the sheet 6 Body sentence "The lower bound shows …" (now with ‖Φ² − Φ‖/8) | `n3_lower_bound`, `n3_lower_bound_abstract` | machine-checked |
| Side result, page head: the Lead of `07-one-short.md` | as in that section | as there |
| 5a, first counterexample family: "For every k ≥ 4, with n = 2ᵏ − 1, there is a positive unital map Φ on B(H), dim H = n, such that ‖Φ² − Φ‖ ≤ 2/n and ‖Φ − E‖ₛₐ ≥ 1/3 for every positive unital map E on B(H) with E² = E." | `side_spin` (`Main.lean` lines 148–155), held to by the build guard in `Statements.svelte` | machine-checked |
| 5a rail: applies "k ≥ 4"; constant "1/3", "the distance from Φ to every exactly idempotent positive unital map is at least 1/3" | `side_spin` | machine-checked |
| 5b, second counterexample family: "For every n ≥ 256 there is a unital completely positive map (a quantum channel) Ψ on B(H), dim H = n − 1, such that sup_k ‖id_k ⊗ (Ψ² − Ψ)‖ ≤ 2/n and ‖Ψ − E‖ₛₐ ≥ 1/64 for every positive unital map E on B(H) with E² = E. The supremum is over all k, id_k acting on k × k matrices." | `side_simplex` (`Main.lean` lines 161–169: `CStarMatrix` norm on M_k(M_{n−1})) | machine-checked |
| 5b rail: applies "n ≥ 256"; constant "1/64", "the distance from Ψ to every exactly idempotent positive unital map is at least 1/64" | `side_simplex` | machine-checked |
| Axioms note: "Each Lean theorem named on these pages depends on three axioms only: propext, Quot.sound and Classical.choice, the standard axioms built into Lean. The Lean statements verbatim, and the recorded output of #print axioms, are in the appendix." | `lean/STATUS.md`; S§lean | machine-checked |
| `FrontMatter.svelte`, cover note: "Cover: the ball of the first sheet at the worked example, δ = 0.06. Cyan dots sit on its surface; the pink dots are the same dots after Φ applied twice; the ink outline is the image of the ball after Φ once. The title and the registration crosses are printed twice, the pink impression off by η = 0.0564 at the page's scale (1 = 37 mm)." | `PrintBall.svelte`, `Cover.svelte`; 140 px · 25.4/96 = 37.04 mm (`REG_SCALE`) | computed in the page |
| `FrontMatter.svelte`, Lean fact: "The Lean development: 537 files, 65,875 non-blank lines, 2,377 theorems and lemmas. Back cover: the same development as a perforated form. The counting rules are in the colophon." | `site/data/counts.json` (rules there); recounted at 5264c08: 537 files, 65,875 non-blank lines | computed in the page |
| `Cover.svelte`, back: "The Lean development, one paper hole for every 20 non-blank lines of each file: 537 files, 65,875 non-blank lines, 2,377 theorems and lemmas. The counting rules are in the colophon." | `site/print/data/cover.json` totals (equal to `counts.json`); holes ⌈lines/20⌉ per file (`Cover.svelte`) | computed in the page |
| `Cover.svelte`, registration note: "pink printed off by η = 0.0564 (1 = 37 mm)" and slug "built from {commit} · Lean check recorded {date}, {commit} · propext, Classical.choice, Quot.sound" | `site/core/furniture.ts` `regLabel`; `slug.json`; `lean/STATUS.md` | computed in the page |
| `Cover.svelte`, study `twice` (rendered on /print/covers only; the edition prints `ball` and `holes`, `edition.ts`): "Each row one map of the family Φ = diag(1, 1, δ) … Ink: Φ once … δ. Pink … Φ twice, δ². The pink falls short by η = δ − δ². Yellow: η ≤ 1/16, the first theorem applies. Green: η = 0, exactly idempotent." | as sheet 1 | computed in the page; machine-checked (1/16) |
| `Appendix.svelte`, constants note: "Every constant of the theorems, as the page's engine holds it (site/engine/constants.ts), with the name it has in the Lean development and the result of the summary (summary/summary.tex) it belongs to. None depends on the dimension." | `site/engine/constants.ts`; `Constants.lean` | machine-checked |
| Constants table: "1/16 — the first theorem assumes η ≤ 1/16 — n1Threshold"; "4 — ‖P − Φ‖ₛₐ ≤ 4η (a literal 4 in the Lean statement of n1)"; "485 — ε = 485η, the error allowed in each rule of R = P(B(H)ₛₐ) — n1Const"; "10⁻¹¹⁰⁵ — n2Threshold"; "4096·10⁷ — resetConstB"; "10⁻¹¹⁰⁸ — n3Threshold"; "59596800000015·10⁶⁹ — C = 3·10⁶⁹·(5 + 485·4096·10⁷), about 6·10⁸² — n3Const"; "1/8 — n3LowerConst, n3_lower_bound"; "1/3 — first counterexample family: distance at least 1/3 to every positive unital idempotent, with defect at most 2/n, n = 2ᵏ − 1, k ≥ 4 — side_spin"; "1/64 — second counterexample family: distance at least 1/64 to every positive unital idempotent, with defect at most 2/n even when the map acts on part of a larger system, n ≥ 256 — side_simplex" | `Constants.lean`; `Main.lean` line 63; the build fails if a value differs from `constants.ts` | machine-checked |
| Lean section note: "Verbatim from lean/AlmostIdempotent/Main.lean at commit 5264c08, the last commit that changed the file, with its true line numbers." | `git log -1 -- lean/AlmostIdempotent/Main.lean` = 5264c08 (checked); `lean-excerpts.json` | from the literature (project record) |
| Axioms section: the three axiom sentences of `08-how-sure.md`; "The output of #print axioms for the eight theorems, as recorded in {file}, lines …"; caveat "Copied from lean/STATUS.md, which records the output of scripts/check.sh; it was not re-run by this script." | `lean/STATUS.md`; `lean-excerpts.json` | machine-checked |
| Colophon, "The covers": "Front: the ball of the first sheet at the worked example, a still of the page's own three-dimensional drawing at print resolution, with the title and the registration crosses printed twice. Back: the Lean development as a perforated green form: one paper hole for every 20 non-blank lines of a file, rounded up, so that a file of 1 to 20 such lines has one hole; the files in the order of their paths, one place left unpunched between two files, each top-level folder starting a new row. 537 files, 65,875 non-blank lines." | `Cover.svelte` (holes loop: ⌈nonBlank/20⌉, one skipped place, new row per top-level folder); `PrintBall.svelte` | computed in the page |
| Colophon, counts: "537 Lean files.", "65,875 non-blank lines.", "2,377 declarations (2,372 by theorem, 5 by lemma).", "56 rows in the lemma table of the written proof, 38 of them accepted.", each followed by its rule | `counts.json`; recounted (dag.md: 56 rows, 38 accepted) | computed in the page |
| Colophon, Credit (the front's Credit), Design, Sources, Checking (from `09-colophon.md`) | as in those sections | as there |
| `PrintBall.svelte`: sheet 1's `ballTitle`, `ballCaptionRows` (step 0.1) and point line | as sheet 1 | computed in the page |
| `edition.ts`: trim 189 × 246 mm, cover study `ball`, back `holes`, statements at the front | configuration | no factual claim |
| `FrontMatter.svelte`, inside cover, one note per cover: the ball (as before); `twice` ("one row for each δ from 0 to 1 … pink falls short by η = δ − δ² … yellow marks the rows with η ≤ 1/16 … green, those with η = 0"); `map` ("each mark is a row of the written proof's lemma table, joined to the rows it uses, which lie above it; the squares at the foot are the theorems stated in Lean"); `decls` ("the name of every theorem and lemma … 2,377 names in the order of the files. The eight on green are the theorems of Main.lean"); `holes` ("one hole for every 20 of its non-blank lines; one place is left unpunched between files, and each folder starts a new row") | `Cover.svelte` (what each cover draws); `site/print/data/cover.json` (537 files, 2,377 names, 8 in `Main.lean`); engine `press` | computed in the page |
| Inside cover: "This edition is printed with five covers; the page deals one at random." Page, `## Edition` of `00-front.md`: "{pages} pages, 189 × 246 mm, with the exact statements at the front. It is printed with {n} covers, and this page deals one at random."; "This time, cover {k} of {n}: {name}." | `edition.ts` (`STUDIES`, trim); `site/print/build.mjs --release` (prints the five and counts the pages); `Edition.svelte` (a uniform draw in the browser) | computed in the page |
| Back cover of the edition whose front is the perforated form: "The Lean development by name, every theorem and lemma in the order of the files, the eight theorems of Main.lean on green: …" | `cover.json` | computed in the page |
| Foot of the page, `## Also` of `00-front.md`: "{pages} pages: the results with every proof written out, the related work, and what the Lean formalisation checks."; "{seconds} seconds, without narration. Its sound is made from what happens on screen."; "The written proofs, the Lean development and this page: github.com/tobiasosborne/almost-idempotent-positive-maps" | `site/tools/stage-also.mjs` (the pages of `paper/paper.pdf` by pdfinfo, the film's length by ffprobe, the sizes from the files); `paper/paper.tex` (its divisions: results, related work, the four proof divisions with every lemma file, the formalisation); `film/NOTES.md` (no narration; `tools/sound.py` synthesises the sound from the score that `tools/score.ts` walks from the frames) | measured when the files are staged |
