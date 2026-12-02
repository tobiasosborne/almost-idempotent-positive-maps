# Truth ledger

One row for every factual sentence and every number in the content files. Status is one of `machine-checked`, `proved on paper only`, `computed in the page`, `from the literature`. Sources: `S§…` is a section of `summary/summary.tex` ("glance" = "Main results at a glance"; "question", "known", "aim", "state", "lean" = the sections "The question", "What was known", "The aim of this project", "Current state", "Machine-checked proofs"); `Main.lean` names are theorems in `lean/AlmostIdempotent/Main.lean`; `D§…` is an entry of `dictionary.tex`; `K` is Kitaev, arXiv:2405.02434v2, read in `refs/kitaev-2405.02434/`; "hand" is the hand check recorded in `design/PLAN.md` §4 and `design/DESIGN-BRIEF.md` (Checks); "engine" is `site/engine/` (tests in `*.test.ts`, facts listed in its `README.md`).

Definitions (positive, unital, idempotent, norm of a map, Jordan product, Jordan algebra, JB-algebra) are marked `from the literature` and point to the dictionary entry the page follows.

File format of the content files: `## Lead`, `## Body`, `## Statements` (section 6 only), `## Caption`, `## Key`, `## Readouts` (templates; placeholders in braces are computed by the page).

## 00-front.md

| sentence | source | status |
|---|---|---|
| "A map is idempotent when twice equals once." | S§question (idempotent) | from the literature |
| "If a linear map preserves positivity, fixes the identity, and comes close enough to idempotent, an exact idempotent lies nearby; it need not be positive." | `n1` (`P² = P`, `‖P − Φ‖ₛₐ ≤ 4η` for `η ≤ 1/16`); D§"Spectral idempotent P" (`η < 1/4`, `P` need not be positive) | machine-checked (existence and `4η` bound for `η ≤ 1/16`); from the literature (`P` need not be positive) |
| "Positive linear maps for which twice is almost once: what they nearly keep multiplies like a Jordan algebra, up to an error proportional to the defect." | S§glance N1; `n1` | machine-checked |
| "The completely positive case (quantum channels) is due to Alexei Kitaev, *Almost-idempotent quantum channels and approximate C\*-algebras*, arXiv:2405.02434 (Theorems 2.3, 12.1 and 12.3). Here the maps are only positive." | K Thm 2.3, Thm 12.1, Thm 12.3; NORTHSTAR table (labels `th_main`, `th_almost_idemp`, `th_factorization`) | from the literature |

## 01-twice.md

| sentence | source | status |
|---|---|---|
| "A qubit state is a Bloch vector (x, y, z) along Pauli matrices X, Y, Z" | standard; engine `qubit.ts` | from the literature |
| "Φ scales z by δ." | PLAN §4 | computed in the page (definition of the example; engine `workedExampleT`) |
| "Positive maps send positive matrices (hermitian, A† = A, eigenvalues ≥ 0) to positive ones — here keeping the ball inside itself" | D§"Positive, unital"; hand; engine `isPositiveUnitalQubit` | computed in the page |
| "unital maps fix the identity." | hand; engine `unitalQubitMap` | computed in the page |
| "For δ < 1, Φ fails positivity on half of an entangled pair: not completely positive (not a quantum channel)." | S§question (definition of complete positivity); hand (`1 + δ ≥ 2` fails for `δ < 1`); engine README (Choi eigenvalue −0.47 at δ = 0.06) | computed in the page |
| "The defect η = ‖Φ² − Φ‖ is the largest difference between Φ² and Φ on matrices of norm (largest singular value) ≤ 1" | S§question (norm of a map); D§"Norms of maps", D§"Defect η" | from the literature |
| "here η = δ(1 − δ)." | hand; engine `defectNormUnitalQubit`, `qubitMaps.test.ts` | computed in the page |
| Readout `delta`: height δ once, δ² twice | arithmetic | computed in the page |
| Labels (`ballCaption*`, `magCaption`, `sixCaption`, `fig*`): surface dots 0.1 apart, pink after Φ²; pink holes 0.1 across and 0.1/K high; heights δ and δ²; bracket = η | as above; engine & `site/core/section1.ts`, `ball3d.ts` | computed in the page |
| Readout `inRange` / `outOfRange`: threshold 1/16 | S§glance N1; `n1` (`n1Threshold`) | machine-checked |
| Readout `exactNoClaim` / `exactUndefined`: P exists for η < 1/4, undefined at η = 1/4 | D§"Spectral idempotent P"; `n1` hypothesis | from the literature |
| Readout `jordanWeak` / `jordanBites`: 485η bound; says nothing at worked η; computed true error | `n1` (`n1Const`); hand; DESIGN-BRIEF Checks | machine-checked (bound); computed in the page (true error and vacuousness at worked η) |
| Readout `presetWorked`: δ = 0.06, η = 0.0564; positive, unital, not completely positive | hand; engine | computed in the page |
| Readout `presetSymmetrisation`: projects onto y = 0; exact (η = 0); keeps real symmetric matrices | engine README; PLAN §5.1 (corrected); Bloch matrix diag(1, 0, 1) | computed in the page |
| Readout `presetTranspose`: reflects in y = 0; not idempotent, applied twice is the identity; η = 2 | S§question (transpose is positive, not CP); engine README ("Φ² = I, so ‖Φ² − Φ‖ = 2") | computed in the page |

## 02-exact-nearby.md

| sentence | source | status |
|---|---|---|
| "Near an almost-idempotent map lies an exact idempotent P" | `n1` (P² = P, ‖P − Φ‖ₛₐ ≤ 4η); D§"Spectral idempotent P" | machine-checked (for η ≤ 1/16) |
| "built by snapping each eigenvalue near 1 to 1 and each near 0 to 0." | D§"Spectral idempotent P" formula; on an eigenvector with eigenvalue λ the formula gives ½[1 + (2λ − 1)/((2λ − 1)²)^{1/2}], i.e. 0 or 1 (engine `spectral.ts` header); K Prop. 3.1 (θ(2P − I)) | computed in the page |
| "An exact idempotent has eigenvalues only at 0 and 1; an almost-idempotent map has them nearby." | elementary: Φv = λv gives (Φ² − Φ)v = (λ² − λ)v, so \|λ² − λ\| ≤ η | proved on paper only (one line, given here) |
| "Kitaev's power-series formula P = ½[I + (2Φ − I)(I − 4(Φ − Φ²))^(−1/2)]" | D§"Spectral idempotent P" (Kitaev's θ(2Φ − 1), K Prop. 3.1) | from the literature |
| "works whenever η < 1/4." | D§"Spectral idempotent P" ("For η < 1/4") | from the literature |
| "Whenever η ≤ 1/16, the first theorem gives ‖P − Φ‖ ≤ 4η on hermitian matrices." | `n1` (fourth conjunct); S§glance N1 | machine-checked |
| "P is exactly idempotent, but need not be positive (see slanted eigenvectors)." | D§"Spectral idempotent P" ("P need not be positive"); S§aim N1; engine `oblique` preset | from the literature (dictionary statement); computed in the page (example) |
| Caption: each row applies x ↦ 3x² − 2x³ to the row above; pink bars measure distance from 0 or 1; green last row is exact P | engine `spectral.ts`, `site/core/section2.ts` | computed in the page |
| Readout `aboveThreshold`: P exists for η < 1/4, no distance claim above 1/16 | D§"Spectral idempotent P"; `n1` hypothesis | from the literature |
| Readout `formulaFails`: eigenvalue ½ gives η = {eta}, formula undefined | η = 0.5·0.5 = 1/4; series needs < 1/4 | computed in the page |
| Readouts `quarter`, `phiNotPositive`, `pNotPositive`: iteration finds P at computed distance; P leaves the ball by computed overshoot | engine `spectral.ts`, `site/core/exact.ts` | computed in the page |

## 03-jordan.md

| sentence | source | status |
|---|---|---|
| "A positive map may reverse product order." | transpose example, S§question | from the literature |
| "The product that survives is the symmetrised Jordan product a∘b = (ab + ba)/2, which ignores order." | D§"Jordan product"; S§aim | from the literature |
| "Kitaev's completely positive case uses the ordinary matrix product." | K Thm 12.1 and eq. (12.5), X⋆Y = Φ̃(XY) | from the literature |
| "For merely positive maps, the general tool is Kadison's inequality, Φ(a)² ≤ Φ(a²) for hermitian a" | S§aim; D§"Kadison's inequality" (proof: node `n1-spectral`, step ⟨1⟩1) | proved on paper only (also used inside the Lean development; not a headline theorem) |
| "it controls squares, not products of distinct observables" | S§aim (wording taken from there) | from the literature (summary's statement) |
| "the positive transpose reverses order, (ab)ᵀ = bᵀaᵀ." | S§question; (ab)ᵀ = bᵀaᵀ | from the literature |
| Label `transposeNote`: positive, not completely positive, not idempotent, applied twice it is the identity | S§question; (Xᵀ)ᵀ = X | from the literature |
| "Unlike ab, a∘b keeps hermitian matrices hermitian" | D§"Jordan product"; S§aim | from the literature |
| "obeys commutativity (a∘b = b∘a) and the Jordan identity ((a∘a)∘b)∘a = (a∘a)∘(b∘a), a weak associativity." | D§"JB-algebra" ((x²y)x = x²(yx)) | from the literature |
| "A real space of hermitian matrices closed under ∘ is a Jordan algebra." | D§"JB-algebra", JC-algebra entry (HOS 3.1.2) | from the literature |
| "In the qubit example, P's range a·1 + xX + yY is one: X∘Y = 0 and X∘X = Y∘Y = 1 stay inside, while XY = iZ leaves." | hand (PLAN §4); Pauli algebra | computed in the page |
| Caption & Readouts: ba = (ab)†; green marks agreement centred on a∘b, pink marks commutator ab − ba; holes 0.1 apart; commuting pairs register; transpose sends ab to bᵀaᵀ | Pauli algebra; `site/core/section3.ts`, `section3.test.ts` | computed in the page |

## 04-targets.md

| sentence | source | status |
|---|---|---|
| "The theorems end in a genuine Jordan algebra." | `n2`, `n3` (output `JBModel s`); `jbModel_laws` | machine-checked |
| "In finite dimensions, every one is a block-diagonal direct sum of the five kinds below." | S§glance (setting); D§"Finite-dimensional JB-algebras" (HOS §2.9) | from the literature; also machine-checked as the ε = 0 case of `n2` (`lean/STATUS.md`, `N2.exactClassification`) |
| "A JB-algebra is a Jordan algebra with a norm obeying ‖a∘b‖ ≤ ‖a‖‖b‖, ‖a∘a‖ = ‖a‖² and ‖a∘a‖ ≤ ‖a∘a + b∘b‖." | D§"JB-algebra" (HOS Def. 3.1.4) | from the literature |
| "Spin factors are spanned by the identity and m anticommuting Pauli-type matrices." | S§aim; D§"Spin factor" | from the literature |
| "The lone exceptional algebra — 3×3 octonion hermitian matrices, dimension 27 — cannot be realised by hermitian matrices of any size under ∘; all the other kinds can." | D§"Finite-dimensional JB-algebras" (Albert algebra not special, HOS Cor. 2.8.5); D§"Spin factor" (matrix representation of S_m); H_n(ℝ), H_n(ℂ) ⊂ hermitian matrices, H_n(ℍ) ⊂ H_{2n}(ℂ) | from the literature |
| "This classification (Jordan, von Neumann and Wigner, 1934) was not assumed in the machine-checked proof: it comes out as the zero-error case of the second theorem." | S§lean ("Classical theorems proved, not assumed"); `lean/STATUS.md` (Literature inputs no longer needed) | machine-checked |
| Caption & plate: one stroke on the diagonal, k above (1, 2, 4, 8 on the plate), none below (fixed by conjugation), so strokes count the dimension; spin factors show identity beside m generators | standard (dimensions of ℝ, ℂ, ℍ, 𝕆); counting | from the literature |
| Readout line: dimension n + k·n(n − 1)/2; spin factor 1 + m; 3 + 8·3 = 27 | counting; D§"Spin factor" (ℝ ⊕ ℝᵐ) | computed in the page |

## 05-peirce.md

| sentence | source | status |
|---|---|---|
| "A projection p cuts every hermitian matrix into three pieces, which the Jordan product with p multiplies by 1, ½ and 0." | D§"Peirce spaces" (HOS 2.6); engine `peirce.ts`, `peirce.test.ts` | from the literature |
| "A projection is a hermitian matrix with p² = p. With q = 1 − p, every hermitian matrix a splits into its Peirce decomposition a = pap + (paq + qap) + qaq, written a₁ + a½ + a₀." | direct computation (p∘pap = pap, p∘paq = ½paq, p∘qaq = 0) | computed in the page |
| "In the second theorem, every algebra rule holds only approximately." | S§state N2; `n2` | machine-checked |
| "Its proof builds a maximal family of nearly orthogonal approximate projections, cuts along them, recognises each linked block as one of sheet 4's algebras, and merges blocks pairwise — resetting the error after each merge so it stays independent of dimension." | S§state N2 "How" (i)–(iv) | proved on paper only (the description of the paper proof; the theorem itself is machine-checked) |
| Caption, Readout line & Readouts: norm-1 hermitian 3×3 matrix, holes 0.125 apart; rank, v, Peirce identities exact to rounding, block sizes, largest modulus in a½ and p∘a½ | engine `peirce.ts`, `site/core/section5.ts` | computed in the page |

## 06-theorems.md

| sentence | source | status |
|---|---|---|
| Lead: "Three theorems and a lower bound, all with explicit dimension-free constants. The first applies at moderate η; the second and third need η far too small for practical use." | S§glance; `n1`, `n2`, `n3`, `n3_lower_bound_abstract` | machine-checked |
| Readout `firstVacuous`: "First theorem applies, but 485η ≥ 1, so that bound says nothing; it bites only below η = 1/485." | 1/485 = 0.00206; `site/core/section6.ts` | computed in the page |
| Readout line & Labels: second theorem `485η ≤ 10⁻¹¹⁰⁵`, third theorem `η ≤ 10⁻¹¹⁰⁸`, `Cη` with `C ≈ 6·10⁸²` | S§glance; `n2Threshold`, `n3Threshold`, `n3Const` = 3·10⁶⁹(5 + 485·4096·10⁷) = 5.96·10⁸²; engine `constants.ts` | machine-checked |
| "Written out, 10⁻¹¹⁰⁸ is a decimal point, 1107 zeros and a 1." | arithmetic | computed in the page |
| "The theorems are true as stated, but the constants and thresholds are honest bounds far from optimal." | S§glance ("How sure we are": "honest bounds and far from optimal"); `n1`–`n3` | machine-checked (truth); "far from optimal" is the summary's judgement |
| "The lower bound shows the third theorem has the optimal linear rate: for any positive unital factorisation, the larger of the two errors is at least η/8." | `n3_lower_bound_abstract`; S§glance N3 | machine-checked |
| Statements, Setting (H, B(H), operator norm, positive, unital, ‖L‖, ‖L‖ₛₐ) | D§"Ambient objects", D§"Norms of maps"; `lean/STATEMENTS.md` (Common modelling) | from the literature |
| First theorem: η ≤ 1/16; formula for P; P² = P; P(1) = 1; hermitian to hermitian; ‖P − Φ‖ₛₐ ≤ 4η; R, •, unit, order and norm; the four inequalities with ε = 485η | `n1`; `IsOrderedApproxJB` field by field (`lean/STATEMENTS.md`, N1); D§"ε-JB-algebra" | machine-checked |
| "With ε = 0 these are the rules of a JB-algebra." | D§"ε-JB-algebra" ("At ε = 0 this is exactly a finite-dimensional JB-algebra with its canonical order") | from the literature |
| "The order η cannot be improved: explicit positive unital maps violate each rule by an amount proportional to η." | node `n1-sharp` (statement: a 4×4 family for three rules, spin-factor maps for the square-norm rule); S§state N1; `lean/STATEMENTS.md` ("Not formalised: the optimality of the rate") | proved on paper only |
| Second theorem: definition of approximate JB-algebra (six inequalities) | D§"norm-only ε-JB-algebra"; `IsNormApproxJB` | machine-checked (as the hypothesis of `n2`) |
| "Every nonzero algebra R of the first theorem is one, with the same ε." | S§state N2; node `t2-class-unit`; Lean `N2.forgetOrder` (`Approx/ClassUnit.lean`, per `lean/STATEMENTS.md`) | machine-checked (not a headline theorem) |
| ε ≤ 10⁻¹¹⁰⁵; J from the list; linear bijection v with v(1) = e, norm distortion 1 ± Cε, product error Cε‖x‖‖y‖; C = 4096·10⁷ | `n2`; `resetConstB` | machine-checked |
| Third theorem: η ≤ 10⁻¹¹⁰⁸; J without exceptional summand; positive unital Δ, Υ; three inequalities; C = 3·10⁶⁹·(5 + 485·4096·10⁷) ≈ 6·10⁸² | `n3`; `n3Const`; S§glance N3 | machine-checked |
| "Positive means: Δ sends squares in J to positive matrices, and Υ sends positive matrices to squares in J." | `n3` hypotheses; `lean/STATEMENTS.md` Difference 3 | machine-checked (this is the formal encoding) |
| Lower bound: every positive unital Φ, no condition on η, every finite-dimensional JB-algebra J, positive unital Δ, Υ: max(‖ΔΥ − Φ‖ₛₐ, ‖ΥΔ − I‖) ≥ ‖Φ² − Φ‖/8 | `n3_lower_bound_abstract`; `n3LowerConst` = 8 | machine-checked |
| Caption: 1,111 holes from 485 down to 10⁻¹¹⁰⁸; yellow marks first theorem across nearly every row, second and third only at the end of the last row | constants as above; `site/core/section6.ts` | computed in the page |
| Readout line & Readouts: 4η, 485η, Cη, η/8, decades | constants as above | computed in the page |

## 07-one-short.md

| sentence | source | status |
|---|---|---|
| "Exact P need not be positive" | D§"Spectral idempotent P" | from the literature |
| "and sometimes no positive idempotent exists nearby: a map can imitate a Jordan algebra needing one more dimension." | `side_spin`, `side_simplex` | machine-checked |
| "Kitaev asked whether every almost-idempotent quantum channel lies near an exact idempotent channel with a dimension-free bound." | K §1.2 (text after eq. (1.16): "This seems to be an open problem") | from the literature |
| "No — not even allowing any positive unital idempotent." | `side_spin`, `side_simplex` (competitors: all positive unital idempotents); S§state Side result | machine-checked |
| "For k ≥ 4, m = 2k anticommuting Pauli-type matrices" | node `s-spin`, statement and step ⟨2⟩1; `side_spin` (hk : 4 ≤ k) | proved on paper only (construction); the theorem is machine-checked |
| "and the identity span a spin factor needing size 2ᵏ matrices to be realised faithfully." | D§"Spin factor" (minimal faithful representation 2^⌊m/2⌋) | from the literature |
| "Cutting to n = 2ᵏ − 1" | node `s-spin` step ⟨2⟩1 (hyperplane H_m) | proved on paper only |
| "gives a positive unital Φ with defect ≤ 2/n, yet distance ≥ 1/3 from every exact positive unital idempotent" | `side_spin` | machine-checked |
| "an exact one's fixed Jordan algebra fits on the same space (Effros and Størmer, 1979), and this spin factor does not." | S§state Side result; node `s-corner`; Effros–Størmer, Math. Scand. 45 (1979) | from the literature (the facts used are machine-checked inside `side_spin`, `lean/STATUS.md`) |
| Readout `simplex`: "Second family (quantum channels on n − 1 dimensions, n ≥ 256): defect ≤ 2/n, distance ≥ 1/64 from every positive unital idempotent (proved;" | `side_simplex` (n ≥ 256) | machine-checked |
| Readout `simplex`: "found independently for channels by Tian, 2026)." | S§state Side result; `refs/tian-zenodo-22906336/` | from the literature |
| Caption, Readout line & Readout `member`: k = 4, 5, 6, n = 15, 31, 63; exact hermitian defect (n − 1)/n²; full-norm bracket; proved bound 2/n; proved distance ≥ 1/3 | `side_spin`; engine `spinFamilyDefectSa`, `spin.test.ts`, engine README | 2/n and 1/3: machine-checked; (n − 1)/n² and full-norm bracket: computed in the page |

## 08-how-sure.md

| sentence | source | status |
|---|---|---|
| Lead: "The three theorems, the lower bound and both counterexample families were checked by a proof assistant, with the constants and thresholds stated here." | S§lean; `lean/STATUS.md` (all eight PROVED) | machine-checked |
| "A proof assistant accepts a proof only when every step follows from the axioms by logic." | S§lean | from the literature |
| "The formalisation uses Lean 4 and Mathlib" | S§lean | from the literature |
| The three axioms and their one-sentence descriptions | S§lean (wording); `lean/STATUS.md` (`#print axioms` output) | machine-checked |
| "every classical theorem it uses is proved in Lean, not assumed." | S§lean ("Classical theorems proved, not assumed"); `lean/STATUS.md` | machine-checked |
| "Not formalised: optimality of the first theorem's rate η (proved on paper only); that the second counterexample family is entanglement breaking, leaving no entanglement on half of a pair (not needed); Adams's theorem on vector fields on spheres (not used)." | S§lean "What is not formalised" (i)–(iii); `lean/STATUS.md` | from the literature (the summary's list) |
| "An AI model that had not written the formal statements compared them with the informal ones." | S§lean ("Are the formal statements the right ones?"); `lean/STATEMENTS.md` (Independent audit) | from the literature (project record) |
| "The written proofs were produced and reviewed by AI models. AI models also wrote the formal proofs of the eight theorems, and Lean checked those." | S§glance ("How sure we are"); CLAUDE.md (who does what) | from the literature (project record) |
| "No human mathematician has checked either yet." | S§glance ("No human mathematician has checked the proofs so far") | from the literature (project record) |
| Caption & Readout line: 56 written lemmas (table rows), 38 proved on paper and reviewed, 29 named in Lean, 8 squares in `Main.lean` joined to the lemmas it cites | `dag.md`; `site/data/`; `lean/STATUS.md` (last check 2026-12-02, 52dcdcc) | computed in the page |
| Label `verify`: `lean/scripts/check.sh` fails unless all eight theorems use only these three axioms; `lean/scripts/verify.sh` reruns from a fresh clone (~20 min), downloading prebuilt Mathlib files rather than rechecking them | `lean/scripts/check.sh`; `lean/scripts/verify.sh`; `lean/STATUS.md` | from the literature (project record) |

## 09-colophon.md

| sentence | source | status |
|---|---|---|
| Kitaev: title, arXiv:2405.02434 (v2), Thms 12.1, 2.3, 12.3, Prop. 3.1, §1.2 | `refs/kitaev-2405.02434/` (PDF and LaTeX) | from the literature |
| Effros–Størmer: title, Math. Scand. 45 (1979), 127–138; content | `refs/effros-stormer-1979/ocr-pages/page-01.txt`; S§state Side result | from the literature |
| "the formalisation proves the facts it needs directly." | `lean/STATUS.md` (Literature inputs no longer needed; `SideResult/Corner`) | machine-checked |
| Tian: title, Zenodo DOI, 2026, negative answer for completely positive idempotents | `refs/README.md`; `refs/tian-zenodo-22906336/tian-2026.txt` (abstract) | from the literature |
| Hanche-Olsen–Størmer; Jordan–von Neumann–Wigner (1934) | `refs/hos/`; S§lean | from the literature |
| Cohn 1954, Canad. J. Math. 6, Thm 4.2, used for the third theorem, proved in Lean | `refs/README.md`; `lean/STATUS.md` (`Inputs.cohn_reversal`, reached by n3) | machine-checked |
| Commutative case: stochastic matrices, exact idempotent stochastic matrix within O(√η) | S§known; README | from the literature |
| Repository address; file roles (`Main.lean`, `STATEMENTS.md`, `STATUS.md`, `summary/summary.pdf`) | README; `lean/` | from the literature (project record) |
| `lean/scripts/verify.sh` command, prerequisites (`elan`, `git`, `curl`), steps (`cache get`, `lake build`, `PrintAxioms.lean`), checks (`sorry`, custom axioms, `native_decide`, exact axiom list), `VERIFIED:` / `NOT VERIFIED:` lines | `lean/scripts/verify.sh`; `lean/scripts/PrintAxioms.lean`; `lean/STATUS.md` | from the literature (project record) |
| Trusted inputs: Lean's core, the three axioms, and Mathlib's downloaded prebuilt files (not rechecked) | S§lean; `lean/scripts/verify.sh` | machine-checked (project files checked by Lean's kernel; trust boundary per `verify.sh`) |
| Fresh-clone test on 2 December 2026 (12-core, 30 GB laptop, ~1 min download, 15–20 min build, 8.5 GB clone + 0.46 GB cache); pinned versions; `lean/scripts/check.sh` on local set-up | `lean/lean-toolchain`; `lean/lake-manifest.json`; `lean/scripts/check.sh`; project record | from the literature (project record) |
| Design credit; typefaces | `design/DESIGN-BRIEF.md` | from the literature (project record) |

## film.md

| on-screen words | source | status |
|---|---|---|
| `η = 0.0564` | hand | computed in the page |
| `P² = P, exactly` | `n1` | machine-checked |
| `XY = iZ` / `leaves the disc` | hand | computed in the page |
| `a∘b = (ab + ba)/2` | D§"Jordan product" | from the literature |
| `ℝ ℂ ℍ 𝕆`, spin factors, one exceptional 27-dimensional | D§"Finite-dimensional JB-algebras" | from the literature |
| `Jordan rules hold to within 485 η` / `for η ≤ 1/16, in any dimension` | `n1` | machine-checked |
| `Φ ≈ ΔΥ` / `every factorisation errs by at least η/8` | `n3`, `n3_lower_bound_abstract` | machine-checked |
| `η → 0` / `no exact positive unital idempotent within 1/3` | `side_spin` | machine-checked |
| `checked by Lean 4` / axioms | `lean/STATUS.md` | machine-checked |
| Authorship lines | S§glance | from the literature (project record) |
| Optional: `for η ≤ 10⁻¹¹⁰⁸: error ≤ 6·10⁸² η` | `n3` (5.96·10⁸² ≤ 6·10⁸²) | machine-checked |
