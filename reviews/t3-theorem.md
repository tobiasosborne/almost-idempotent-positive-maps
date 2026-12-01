# Review of t3-theorem — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5 (effort xhigh). Node file: `nodes/t3-theorem.tex` (draft, prover Astra).
Read: NORTHSTAR.md, CLAUDE.md, dictionary.tex (as of 6cc5fce), dag.md rows, plan/plan.tex v3
⟨1⟩5 and target T3, and the inputs `n1-spectral`, `n1-jordan`, `t2-class-unit`, `t2-assembly`
(with its review), `t2-reset-bijective` (statement), `t3-signed-legs`, `t3-no-albert`,
`t3-product-free`, `t3-repair-sums` (with its review).

Scope. This verdict covers the assembly: N3, with the stated rate, follows from the cited inputs.
**N3 is not proved until N2 is.** See "What N3 is conditional on" below.

## Gaps
None. Every step is true and justified from the cited inputs, and the constants are universal.
The five points I was asked to check all hold (details under Checked).

## What N3 is conditional on (as of commit 6cc5fce)
- **One open input: `t2-blocks`** (draft; round 1 FIX NEEDED, round 2 not yet written). This is
  the only N2 input that is not accepted.
- Accepted inputs on the N2 side: `t2-assembly` (the reduction), `t2-uniformity` and `t2-links`
  (both round 2, commit 6cc5fce), C-reset `t2-reset-linf`, B-reset `t2-reset-bijective`,
  `t2-class-unit`, `t2-idempotent`, `t2-peirce`. The other inputs of `t2-blocks` (`t2-rank2`,
  `t2-bounded-dim`) are also accepted.
- Accepted inputs on the N1 and N3 side: `n1-spectral`, `n1-jordan` (via `n1-holes`,
  `n1-weighted-kadison`), `t3-signed-legs`, `t3-no-albert`, `t3-product-free`, `t3-repair-sums`.
- Literature: Kitaev Prop. 3.1 (via `n1-spectral`); Effros–Størmer Thm. 1.4(1) and HOS
  Cor. 2.8.5 (via `t3-no-albert`); HOS 3.2.4, 3.3.6, 3.3.10 (via `t3-product-free`); the
  literature inputs of B-reset (HOS 2.9.6, 3.2.4, 3.3.3, 3.3.10, Loring Cor. 2.6 (corrected citation, commit `a63a114`), Schafer
  Thm. 4).
- **Not a condition: `t3-repair-matrix`.** The header of `t3-repair-sums` cites it ("sandwich
  transfer and real lift, under review"). The √s conclusion used here comes from
  `t3-repair-sums` ⟨1⟩1–⟨1⟩7. Those steps re-prove the sandwich transfer (1) in full
  (⟨1⟩2⟨2⟩1–⟨2⟩3). The real lift enters only ⟨1⟩9⟨2⟩4, the linear rate for real, spin and scalar
  sums, which this node does not use. (A round-1 ACCEPT for the H_r(ℝ) part of t3-repair-matrix
  also exists as an untracked file, `reviews/t3-repair-matrix.md`.)

Once `t2-blocks` is accepted, N3 holds as stated: all three factorization errors are at most
`200000·√(5+485R_B)·√η` for `η ≤ η_*`, and at most `ω(η) = min{2√(η/η_*), 2}` for all `η`.
Here `η_*` is universal but not effective, and `R_B = 4096·10^300003` is B-reset's output
coefficient with Albert blocks allowed. The rate is `√η`, not Kitaev's `η`. The linear rate is
open for general `J`.

## Nits
1. **Name the conditional input.** The statement says "Assume the inputs of the N2 structure
   theorem in t2-assembly", and the closing remark says "some inputs … including the block
   construction, are still in review". Both are vague, and after 6cc5fce only `t2-blocks` is open.
   Write "Assume `t2-blocks`" (or "Assume N2, i.e. the statement of `t2-assembly`, whose only
   unaccepted input is `t2-blocks`"). The dag row's "depends on" column says "N2". Make it
   t3-repair-sums, t3-no-albert, t3-product-free, n1-jordan, n1-spectral, t2-class-unit,
   t2-assembly, so that it matches the node header. Also say in the remark that `t3-repair-matrix`
   is not needed (see above), since the header of `t3-repair-sums` still calls it "under review".
2. **Define C in the statement.** "ω(η) = C√η for 0 ≤ η ≤ η_*" leaves C undefined. Only the QED
   fixes `C = 2/√η_*`, and the statement then also gives the different coefficient
   `200000√K`. Put `ω(η) = min{2√(η/η_*), 2}` in the statement. Say that C, like η_*, is not
   effective, while `200000√K` is explicit but proved only on the interval `[0, η_*]`.
3. **Cite the step, or use the statement, of t3-repair-sums.** Step ⟨1⟩4 quotes
   `t ≤ 55000√s` and `‖ΔΥ−Φ‖_sa ≤ 55000√s + ρ`. These bounds appear only in the proof of
   `t3-repair-sums` (⟨1⟩7⟨2⟩1), not in its statement. Either cite that step, or use the statement
   directly. Its statement already bounds all three errors by `200000√s`, product error included,
   which with `s ≤ Kη` gives step ⟨1⟩5 at once. Then the call to `t3-product-free` is a
   cross-check, not a necessity. Either way the result is the same.
4. **JC versus special.** Plan target T3 asks for a JC-algebra J. The statement gives a "special
   JB-algebra" and ⟨1⟩3 says it "can be realized as a JC-algebra". Add one sentence: an isometric
   Jordan isomorphism `π: J → J'` onto a JC-algebra is an order isomorphism (positive cone = squares).
   So `Δπ⁻¹` and `πΥ` are positive and unital with the same three errors. The concrete realization
   is already in `t3-repair-sums` ⟨1⟩6⟨2⟩2 (Clifford realization of spin blocks; the matrix blocks
   are JC as they stand, `H_r(ℍ) ⊂ H_{2r}(ℂ)`).
5. **⟨1⟩2: name the η ≤ 1/16 hypothesis.** `n1-jordan`, `n1-spectral` and `t3-signed-legs` all
   need `η ≤ 1/16`. This is in the minimum of ⟨1⟩1 but is not named where it is used.
6. **Optional corollary.** When the model J that N2 returns has only real matrix, spin and scalar
   blocks, `t3-repair-sums` (statement, last sentence) gives the linear rate:
   `11000000·(5+485R_B)·η` on the same interval. One sentence would record that the √η loss comes
   only from complex and quaternionic blocks. Phrase it as conditional on the shape of J, which
   N2 does not control.

## Checked
- **(1) Class conversions; unital; lands in (R,•).**
  - `n1-jordan`: (R,•) is an *ordered* 485η-JB-algebra for η ≤ 1/16, with exact unit 1 and
    operator norm = order-unit norm.
  - `t2-class-unit` ⟨1⟩1: forgetting the cone gives a norm-only algebra with the *same* ε. The
    sum-of-squares axiom comes from square positivity. `‖1x−x‖ = 0` and `‖1‖ = 1` (proper cone).
  - `t2-assembly` ⟨1⟩1 normalizes to A by `‖x‖' = ‖x‖/‖e‖`, `x⋆y = L_e⁻¹(xy)`. For R,
    `‖1‖ = 1` and `L_1 = I_R`, so `A = A_0 = (R,•)` *exactly*: same norm, `⋆ = •`. No conversion
    cost arises. In any case `t2-assembly` ⟨1⟩3 returns to the original target A_0 with its
    original product and designated element. It B-resets the bijection onto all of A_0 at defect
    ε, giving `R_B·ε` in the original product and norm (its review checked this numerically).
  - So N2 outputs a dictionary δ-isomorphism `v: J → (R,•)`: bijective, `v(1_J) = 1`, with
    `‖P(v(x)∘v(y)) − v(x∘y)‖ ≤ δ‖x‖‖y‖` and `δ = R_B·485η`. This is exactly ⟨1⟩3.
- **(2) Thresholds.** `η_* = min{1/16, ε_*/485, η_1, δ_1/(485R_B), 10⁻¹²/K}` with
  `K = 5+485R_B`. Each hypothesis holds for η ≤ η_*:
  - n1-jordan, n1-spectral, t3-signed-legs: η ≤ 1/16.
  - N2: 485η ≤ ε_*.
  - t3-no-albert: η ≤ η_1 and δ = 485R_Bη ≤ δ_1.
  - t3-repair-sums: η < 1/4, δ ≤ δ_1 ≤ 1/2 < 1, and `s = η+ρ+δ ≤ (1+4+485R_B)η = Kη ≤ 10⁻¹²`.
  - Numerically (mpmath, 50 digits), for R_B ∈ {1, 4096·10⁷, 4096·10^300003} at η = 10⁻¹²/K:
    s ≤ 10⁻¹², s ≤ Kη and δ < 1 all hold.
  - `ρ ≤ 4η` on (0, 1/16]: the maximum of ρ/η on a 2·10⁵-point grid is 3.7128, attained at
    η = 1/16 (ρ/η is increasing). This matches the closed form 6/(√(3/4)(1+√(3/4))).
  - All five numbers in the minimum are universal. ε_*, η_1 and δ_1 come from contradiction
    arguments, so η_* is not effective, as the node says.
- **(3) Albert exclusion.** `t3-no-albert` (statement, second sentence): if J is δ-isomorphic to
  (R,•) with δ ≤ δ_1 and η ≤ η_1, then J has no summand isomorphic to H₃(𝕆).
  - Its QED restricts v along the isometric Jordan embedding `i(x) = (x,0)`. Its ⟨1⟩1 imposes no
    condition on `u(1_F)`, so a non-unital summand is covered.
  - The restriction keeps the norm bounds `(1±δ)` (max norm) and the product error δ
    (`i(x)∘i(y) = i(x∘y)`).
  - The direction J → R matches.
  - So the J of ⟨1⟩3 is a finite supremum direct sum of scalars, spin factors and
    `H_r(ℝ/ℂ/ℍ)`. This is exactly the hypothesis class of `t3-repair-sums`. It is special
    (HOS §2.9 list, no Albert block).
- **(4) The three errors, as in the dictionary entry "Factorization errors".**
  - Ambient error `‖ΔΥ−Φ‖_sa ≤ 55000√s + ρ ≤ 55001√s`, using `ρ ≤ s ≤ √s` for s ≤ 1.
  - Inverse error `‖ΥΔ−I_J‖ ≤ 55000√s` (operator norm on J's max norm).
  - Product error: `t3-product-free` (any unital JB-algebra, Δ and Υ positive unital) gives
    `3t‖x‖‖y‖ ≤ 165000√s` on the unit ball. The supremum over the unit ball equals the
    dictionary's supremum over unit x, y, by bilinearity.
  - All three are ≤ `200000√s ≤ 200000√K·√η`. These match `t3-repair-sums` ⟨1⟩7 line by line.
- **QED, large η.** J = ℝ, `Δ(a) = a·1`, `Υ = λ` (a state).
  - Inverse and product errors are exactly 0. The ambient error is ≤ 2, since λ(X)1 and Φ(X) both
    lie in [−1,1] for hermitian contractions X. A numeric spot check (2000 random hermitian
    contractions, Φ a mixture of transpose and diagonal pinching on M₄, random state λ) gave
    worst value 1.29 ≤ 2.
  - `ω = min{C√η, 2}` with `C = 2/√η_*`. Since η_* ≤ 10⁻¹²/K, `C ≥ 2·10⁶√K ≥ 200000√K`
    (ratio exactly 10 at the extreme). So ω dominates the small-η bound on [0, η_*], and ω = 2
    beyond it.
  - The trivial factorization does not need P, so η ≥ 1/4 is covered.
  - η = 0 is included (s = 0 case of t3-repair-sums).
- **Statement against dag.md, plan and NORTHSTAR.** It matches dag row t3-theorem and plan v3
  ⟨1⟩5 / T3 (universal ω → 0; the stretch goal Cη is not claimed). NORTHSTAR N3 asks for positive
  unital `Δ: J → B(H)_sa` and `Υ: B(H)_sa → J`, which the node gives. The √η rate and the
  non-effective threshold are stated openly; neither is a hidden weakening. The node does not
  claim N3 is proved: the closing remark says it is conditional on N2.
- **Lamport form.** Numbered steps, each with a justification naming its inputs, and a QED.
  The constants are tracked explicitly and are dimension-free.
