# Truth ledger

One row for every factual sentence and every number in the content files. Status is one of `machine-checked`, `proved on paper only`, `computed in the page`, `from the literature`. Sources: `S§…` is a section of `summary/summary.tex` ("glance" = "Main results at a glance"; "question", "known", "aim", "state", "lean" = the sections "The question", "What was known", "The aim of this project", "Current state", "Machine-checked proofs"); `Main.lean` names are theorems in `lean/AlmostIdempotent/Main.lean`; `D§…` is an entry of `dictionary.tex`; `K` is Kitaev, arXiv:2405.02434v2, read in `refs/kitaev-2405.02434/`; "hand" is the hand check recorded in `design/PLAN.md` §4 and `design/DESIGN-BRIEF.md` (Checks); "engine" is `site/engine/` (tests in `*.test.ts`, facts listed in its `README.md`).

Definitions (positive, unital, idempotent, norm of a map, Jordan product, Jordan algebra, JB-algebra) are marked `from the literature` and point to the dictionary entry the page follows.

File format of the content files: `## Lead`, `## Body`, `## Statements` (section 6 only), `## Caption`, `## Key`, `## Readouts` (templates; placeholders in braces are computed by the page).

## 00-front.md

| sentence | source | status |
|---|---|---|
| "A map is idempotent if doing it twice is the same as doing it once." | S§question (idempotent) | from the literature |
| "What such a map leaves almost unchanged multiplies, to within an error proportional to the defect, like a Jordan algebra." | S§glance N1; `n1` | machine-checked |
| "Three theorems with explicit constants, all checked by machine." | S§lean; `n1`, `n2`, `n3`, `n3_lower_bound(_abstract)`; `lean/STATUS.md` | machine-checked (the remark that N1's rate is optimal is not; see 08) |
| "The completely positive case … is due to Alexei Kitaev … arXiv:2405.02434 (Theorems 2.3, 12.1 and 12.3 there)." | K Thm 2.3, Thm 12.1, Thm 12.3; NORTHSTAR table (labels `th_main`, `th_almost_idemp`, `th_factorization`) | from the literature |

## 01-twice.md

| sentence | source | status |
|---|---|---|
| "A qubit state is a point (x, y, z) in a ball, its Bloch vector." | standard; engine `qubit.ts` | from the literature |
| "The map Φ keeps x and y and multiplies z by a number δ …" | PLAN §4 | computed in the page (definition of the example; engine `workedExampleT`) |
| "It is positive … here, it keeps the ball inside itself." | D§"Positive, unital"; hand; engine `isPositiveUnitalQubit` | computed in the page |
| "It is unital …" | hand; engine `unitalQubitMap` | computed in the page |
| "It is not completely positive: applied to one half of an entangled pair, it can produce something that is not a state, so it is not a quantum channel." | S§question (definition of complete positivity); hand (1 + δ ≥ 2 fails); engine README (Choi eigenvalue −0.47 at δ = 0.06) | computed in the page |
| "Applied twice, Φ multiplies z by δ²." | arithmetic | computed in the page |
| "The defect η is the largest change … matrix of norm at most 1, the norm being the largest singular value." | S§question (norm of a map); D§"Norms of maps", D§"Defect η" | from the literature |
| "Here η = δ(1 − δ); with δ = 0.06, η = 0.0564." | hand; engine `defectNormUnitalQubit`, `qubitMaps.test.ts` | computed in the page |
| Caption: heights δ and δ²; registration marks offset by η | as above | computed in the page |
| Readout `inRange` / `outOfRange`: threshold 1/16 | S§glance N1; `n1` (`n1Threshold`) | machine-checked |
| Readout `presetWorked`: δ = 0.06, η = 0.0564, positive, unital, not CP | hand; engine | computed in the page |
| Readout `presetSymmetrisation`: flattens onto y = 0; positive, unital, not CP, exactly idempotent, η = 0; keeps the real symmetric matrices | engine README; PLAN §5.1 (corrected); Bloch matrix diag(1, 0, 1) | computed in the page |
| Readout `presetTranspose`: reflection in y = 0; positive, unital, not CP; applied twice gives the identity; η = 2 | S§question (transpose is positive, not CP); engine README ("Φ² = I, so ‖Φ² − Φ‖ = 2") | computed in the page |

## 02-exact-nearby.md

| sentence | source | status |
|---|---|---|
| "Close to an almost-idempotent map lies an exactly idempotent one, P." | `n1` (P² = P, ‖P − Φ‖ₛₐ ≤ 4η); D§"Spectral idempotent P" | machine-checked (for η ≤ 1/16) |
| "… a formula that moves each eigenvalue near 1 exactly to 1 and each eigenvalue near 0 exactly to 0." | D§"Spectral idempotent P" formula; on an eigenvector with eigenvalue λ the formula gives ½[1 + (2λ − 1)/((2λ − 1)²)^{1/2}], i.e. 0 or 1 (engine `spectral.ts` header); K Prop. 3.1 (θ(2P − I)) | computed in the page |
| "An exactly idempotent map has no eigenvalues other than 0 and 1. An almost-idempotent map has eigenvalues close to them." | elementary: Φv = λv gives (Φ² − Φ)v = (λ² − λ)v, so \|λ² − λ\| ≤ η | proved on paper only (one line, given here) |
| "The qubit map Φ has eigenvalue 1 on the identity and on X and Y, and eigenvalue δ on Z." | definition of the example | computed in the page |
| "The formula, taken from Kitaev's paper, is P = ½[I + (2Φ − I)(I − 4(Φ − Φ²))^(−1/2)] … power series." | D§"Spectral idempotent P" (Kitaev's θ(2Φ − 1), K Prop. 3.1) | from the literature |
| "It works whenever η is below 1/4." | D§"Spectral idempotent P" ("For η < 1/4") | from the literature |
| "For the qubit map, P keeps 1, X and Y and sends Z to 0: it flattens the ball exactly onto the disc." | hand; engine `spectral.test.ts` | computed in the page |
| "The first theorem says that P differs from Φ by at most 4η on hermitian matrices whenever η ≤ 1/16." | `n1` (fourth conjunct); S§glance N1 | machine-checked |
| "Here the difference is δ = 0.06; 4η is 0.2256." | hand; DESIGN-BRIEF Checks; PLAN §4 (both norms give 0.06) | computed in the page |
| "P is exactly idempotent but need not be positive." | D§"Spectral idempotent P" ("P need not be positive"); S§aim N1 | from the literature (dictionary statement) |
| Readout `aboveThreshold`: P exists for η < 1/4, no distance claim above 1/16 | D§"Spectral idempotent P"; `n1` hypothesis | from the literature |
| Readout `formulaFails`: at δ = 0.5, η = 1/4, formula undefined | η = 0.5·0.5 = 1/4; series needs < 1/4 | computed in the page |

## 03-jordan.md

| sentence | source | status |
|---|---|---|
| "A positive map may reverse the order of a product." | transpose example, S§question | from the literature |
| "For completely positive maps, Kitaev worked with the ordinary matrix product." | K Thm 12.1 and eq. (12.5), X⋆Y = Φ̃(XY) | from the literature |
| "For a map that is only positive, the general tool is Kadison's inequality, Φ(a)² ≤ Φ(a²) …" | S§aim; D§"Kadison's inequality" (proof: node `n1-spectral`, step ⟨1⟩1) | proved on paper only (also used inside the Lean development; not a headline theorem) |
| "It controls squares, not products of two different observables." | S§aim (wording taken from there) | from the literature (summary's statement) |
| "The transpose … is positive, and it turns ab into bᵀaᵀ." | S§question; (ab)ᵀ = bᵀaᵀ | from the literature |
| "a∘b = (ab + ba)/2 does not care about order, and it turns hermitian matrices into hermitian matrices." | D§"Jordan product"; S§aim | from the literature |
| "Its rules are commutativity … and the Jordan identity ((a∘a)∘b)∘a = (a∘a)∘(b∘a)." | D§"JB-algebra" ((x²y)x = x²(yx)) | from the literature |
| "A real space of hermitian matrices closed under ∘ is a Jordan algebra." | D§"JB-algebra", JC-algebra entry (HOS 3.1.2) | from the literature |
| "The matrices kept by P … a·1 + xX + yY, form one: X∘Y = 0 and X∘X = Y∘Y = 1 stay inside, while XY = iZ leaves." | hand (PLAN §4); Pauli algebra | computed in the page |
| Caption: a∘b = (a₁b₁ + a₂b₂ + a₃b₃)·1; ordinary product adds i(a × b)·σ, not hermitian; transposed product has the opposite imaginary part from the product of transposes; Jordan product unchanged | Pauli identity (a·σ)(b·σ) = (a·b)1 + i(a × b)·σ; Xᵀ = X, Yᵀ = −Y, Zᵀ = Z | computed in the page |

## 04-targets.md

| sentence | source | status |
|---|---|---|
| "The theorems end in a genuine Jordan algebra …" | `n2`, `n3` (output `JBModel s`); `jbModel_laws` | machine-checked |
| "All but one can be realised inside ordinary hermitian matrices." | D§"Finite-dimensional JB-algebras" (Albert algebra not special, HOS Cor. 2.8.5); D§"Spin factor" (matrix representation of S_m); H_n(ℝ), H_n(ℂ) ⊂ hermitian matrices, H_n(ℍ) ⊂ H_{2n}(ℂ) | from the literature |
| "A JB-algebra is a Jordan algebra with a norm …: ‖a∘b‖ ≤ ‖a‖‖b‖, ‖a∘a‖ = ‖a‖², ‖a∘a‖ ≤ ‖a∘a + b∘b‖." | D§"JB-algebra" (HOS Def. 3.1.4) | from the literature |
| "Every finite-dimensional JB-algebra is a direct sum … hermitian matrices over ℝ, ℂ, ℍ … spin factors … one exceptional algebra … dimension 27." | S§glance (setting); D§"Finite-dimensional JB-algebras" (HOS §2.9) | from the literature; also machine-checked as the ε = 0 case of `n2` (`lean/STATUS.md`, `N2.exactClassification`) |
| "(n = 1 gives the real numbers)" | `lean/STATEMENTS.md` ("Scalar summands are H₁(ℝ)") | from the literature |
| "spin factors, spanned by the identity and m anticommuting Pauli-type matrices" | S§aim; D§"Spin factor" | from the literature |
| "The exceptional algebra cannot be realised by hermitian matrices of any size with the symmetrised product." | D§"Finite-dimensional JB-algebras" (HOS Cor. 2.8.5) | from the literature |
| "This classification, due to Jordan, von Neumann and Wigner (1934), was not assumed … zero-error case of the second theorem." | S§lean ("Classical theorems proved, not assumed"); `lean/STATUS.md` (Literature inputs no longer needed) | machine-checked |
| Caption: 1, 2, 4, 8 real components; diagonal entries real | standard (dimensions of ℝ, ℂ, ℍ, 𝕆) | from the literature |
| Readouts: dimension n + k·n(n − 1)/2; spin factor m + 1; 3 + 8·3 = 27 | counting; D§"Spin factor" (ℝ ⊕ ℝᵐ) | computed in the page |

## 05-peirce.md

| sentence | source | status |
|---|---|---|
| "A projection p cuts every hermitian matrix into three pieces, which the Jordan product with p multiplies by exactly 1, ½ and 0." | D§"Peirce spaces" (HOS 2.6); engine `peirce.ts`, `peirce.test.ts` | from the literature |
| "a = pap + (paq + qap) + qaq" and the factors 1, ½, 0 | direct computation (p∘pap = pap, p∘paq = ½paq, p∘qaq = 0) | computed in the page |
| "The second theorem deals with algebras in which every rule holds only approximately." | S§state N2; `n2` | machine-checked |
| "Its proof finds approximate projections and cuts along them … merges the blocks two at a time, resetting the error after each merge so that it does not grow with the dimension." | S§state N2 "How" (i)–(iv) | proved on paper only (the description of the paper proof; the theorem itself is machine-checked) |
| Readouts: rank, sizes, residuals | engine `peirce.ts` | computed in the page |

## 06-theorems.md

| sentence | source | status |
|---|---|---|
| Lead: "each with an explicit constant that does not depend on the dimension" | S§glance; `n1`, `n2`, `n3`, `n3_lower_bound_abstract` | machine-checked |
| "The first theorem applies to the worked example, whose η = 0.0564 is below 1/16." | hand; `n1` threshold | computed in the page |
| "There its bound is 485η = 27.35, far too large to say anything." | 485 × 0.0564 = 27.354; DESIGN-BRIEF Checks ("says nothing") | computed in the page |
| "The true error of the example is 0, since the matrices P keeps form an exact Jordan algebra." | hand; DESIGN-BRIEF Checks | computed in the page |
| "The bound only bites when η is far below 1/485, which is about 0.002." | 1/485 = 0.00206 | computed in the page |
| "The second and third theorems need ε ≤ 10⁻¹¹⁰⁵ and η ≤ 10⁻¹¹⁰⁸." | S§glance; `n2Threshold`, `n3Threshold` | machine-checked |
| "10⁻¹¹⁰⁸ is a decimal point, 1107 zeros and a 1." | arithmetic | computed in the page |
| "The constant of the third theorem is about 6·10⁸²." | S§glance; `n3Const` = 3·10⁶⁹(5 + 485·4096·10⁷) = 5.96·10⁸²; engine `constants.ts` | machine-checked |
| "The theorems are true as stated. The constants are honest bounds, far from the best possible …" | S§glance ("How sure we are": "honest bounds and far from optimal"); `n1`–`n3` | machine-checked (truth); "far from the best possible" is the summary's judgement |
| "The lower bound shows that the third theorem has the right rate: no factorisation has errors smaller than an eighth of the defect." | `n3_lower_bound_abstract`; S§glance N3 | machine-checked |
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
| Caption: ruler 485 to 10⁻¹¹⁰⁸; bands up to 1/16 and up to 10⁻¹¹⁰⁸; η = 0.0564 more than a thousand decades above 10⁻¹¹⁰⁸ | constants as above; log₁₀ 0.0564 ≈ −1.25 | computed in the page |
| Readouts: 4η, 485η, Cη, η/8, decades | constants as above | computed in the page |

## 07-one-short.md

| sentence | source | status |
|---|---|---|
| "The exact projection P need not be positive …" | D§"Spectral idempotent P" | from the literature |
| "… sometimes no positive one exists nearby." | `side_spin`, `side_simplex` | machine-checked |
| "Kitaev asked whether every almost-idempotent quantum channel is close to an exactly idempotent channel, with a bound independent of the dimension." | K §1.2 (text after eq. (1.16): "This seems to be an open problem") | from the literature |
| "The answer is no, even if the idempotent may be any positive unital map." | `side_spin`, `side_simplex` (competitors: all positive unital idempotents); S§state Side result | machine-checked |
| "For k ≥ 4, take m = 2k Pauli-type matrices that anticommute in pairs." | node `s-spin`, statement and step ⟨2⟩1; `side_spin` (hk : 4 ≤ k) | proved on paper only (construction); the theorem is machine-checked |
| "With the identity they span a spin factor, which needs matrices of size 2ᵏ to be realised faithfully." | D§"Spin factor" (minimal faithful representation 2^⌊m/2⌋) | from the literature |
| "Cut them down to a subspace one dimension smaller, n = 2ᵏ − 1." | node `s-spin` step ⟨2⟩1 (hyperplane H_m) | proved on paper only |
| "The resulting positive unital map Φ has defect at most 2/n, yet stays at distance at least 1/3 from every exactly idempotent positive unital map." | `side_spin` | machine-checked |
| "What such a map keeps is a Jordan algebra that fits on the same space (Effros and Størmer, 1979); this spin factor does not fit." | S§state Side result; node `s-corner`; Effros–Størmer, Math. Scand. 45 (1979) | from the literature (the facts used are machine-checked inside `side_spin`, `lean/STATUS.md`) |
| "A second family, of quantum channels, stays at distance at least 1/64." | `side_simplex` (n ≥ 256) | machine-checked |
| "Tian (2026) found this independently for channels." | S§state Side result; `refs/tian-zenodo-22906336/` | from the literature |
| Caption: k = 4, 5, 6, n = 15, 31, 63; bound 2/n; computed hermitian defect (n − 1)/n²; line at 1/3; "no finite computation ranges over all idempotent maps" | `side_spin`; engine `spinFamilyDefectSa` (argument in its doc comment, not a reviewed node), `spin.test.ts`, engine README | 2/n and 1/3: machine-checked; (n − 1)/n²: computed in the page |
| Readouts `member`, `defect`, `distance`, `simplex` | as above; `side_simplex` | as above |

## 08-how-sure.md

| sentence | source | status |
|---|---|---|
| Lead: theorems, lower bound and both families checked, "with the constants and thresholds stated on this page" | S§lean; `lean/STATUS.md` (all eight PROVED) | machine-checked |
| "A proof assistant accepts a proof only after checking that every step follows from the axioms by the rules of logic." | S§lean | from the literature |
| "We used Lean 4 with its library Mathlib." | S§lean | from the literature |
| The three axioms and their one-sentence descriptions | S§lean (wording); `lean/STATUS.md` (`#print axioms` output) | machine-checked |
| "The classical theorems used were proved in Lean, not assumed." | S§lean ("Classical theorems proved, not assumed"); `lean/STATUS.md` | machine-checked |
| "Not formalised: … rate η … (proved on paper only); … entanglement breaking … (not needed); Adams's theorem … (not used)." | S§lean "What is not formalised" (i)–(iii); `lean/STATUS.md` | from the literature (the summary's list) |
| "An AI model that had not written the formal statements compared them with the informal ones." | S§lean ("Are the formal statements the right ones?"); `lean/STATEMENTS.md` (Independent audit) | from the literature (project record) |
| "The written proofs were produced and reviewed by AI models. AI models also wrote the formal proofs of the eight theorems, and Lean checked those." | S§glance ("How sure we are"); CLAUDE.md (who does what) | from the literature (project record) |
| "No human mathematician has checked them yet." | S§glance ("No human mathematician has checked the proofs so far") | from the literature (project record) |
| Caption: proof map from the lemma graph; slug line with axioms, commit, date | `dag.md`; `lean/STATUS.md` (last check 2026-12-02, 52dcdcc) | computed in the page |
| Readout `axioms` | `lean/STATUS.md` | machine-checked |

## 09-colophon.md

| sentence | source | status |
|---|---|---|
| Kitaev: title, arXiv number, version 2, Thms 12.1, 2.3, 12.3, Prop. 3.1, §1.2 | `refs/kitaev-2405.02434/` (PDF and LaTeX) | from the literature |
| Effros–Størmer: title, Math. Scand. 45 (1979), 127–138; content | `refs/effros-stormer-1979/ocr-pages/page-01.txt`; S§state Side result | from the literature |
| "The formalisation proves the facts it needs directly." | `lean/STATUS.md` (Literature inputs no longer needed; `SideResult/Corner`) | machine-checked |
| Tian: title, Zenodo DOI, 2026, negative answer for completely positive idempotents | `refs/README.md`; `refs/tian-zenodo-22906336/tian-2026.txt` (abstract) | from the literature |
| Hanche-Olsen–Størmer; Jordan, von Neumann and Wigner (1934) | `refs/hos/`; S§lean | from the literature |
| Cohn 1954, Canad. J. Math. 6, Thm 4.2, used for the third theorem, proved in Lean | `refs/README.md`; `lean/STATUS.md` (`Inputs.cohn_reversal`, reached by n3) | machine-checked |
| Commutative case: within a constant times √η | S§known; README | from the literature |
| Repository address; file roles | README; `lean/` | from the literature (project record) |
| `cd lean && scripts/check.sh`; what the script checks; expected axiom list | README; `lean/scripts/check.sh`; `lean/scripts/PrintAxioms.lean`; `lean/STATUS.md` | from the literature (project record) |
| "As written, the script expects the project's own machine set-up …" | `lean/scripts/lake.sh`, `lean/scripts/setup-worktree.sh` | from the literature (project record) |
| "Nothing is taken on trust except Lean's small core and these three axioms." | S§lean | machine-checked |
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
