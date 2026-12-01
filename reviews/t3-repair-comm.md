# Review of t3-repair-comm — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5 (prover: Astra). Read: `nodes/t3-repair-comm.tex`, `dictionary.tex` (version 1;
the δ-isomorphism entry is unchanged in substance), `nodes/t3-signed-legs.tex`, `nodes/t3-product-free.tex`,
`plan/plan.tex` ⟨1⟩5⟨2⟩4, `dag.md` row, `refs/aism-paper/main.tex` (Theorems 1 and 3).

## Gaps

None. Every step is correct as written, the constants are explicit, and nothing depends on `n` or `dim H`.
The acceptance is relative to the two dependencies, which are both still `draft`:
`t3-signed-legs` (its content here is elementary and is in effect re-derived in ⟨1⟩2) and
`t3-product-free` (used only in the QED step, for the third error). If `t3-product-free` fails review,
the first two errors of this node stand, but the third does not.

## Nits

1. **`dag.md` depends-on.** The row lists only `t3-signed-legs`. The node header and the QED step
   also use `t3-product-free`. Add it.
2. **`dag.md` wording.** "commutative J" should read "associative J (= ℓ∞ⁿ(ℝ))", because every Jordan
   algebra is commutative. The node statement itself is precise.
3. **Constant.** As drafted, `t3-product-free` proves `3t`, not `4t`. That gives `63s` for the third error,
   so the node's `84s` is valid but loose. Either is fine; quoting `4t` (as the plan does) is harmless.
4. **Lamport format, ⟨1⟩3.** Sub-steps ⟨2⟩1 and ⟨2⟩2 have no closing `⟨2⟩` QED step. The conclusion of
   ⟨1⟩3 (`‖D₁−D₀‖ ≤ a`, `a ≤ 5s`) is buried at the end of ⟨2⟩2's justification. Add
   "⟨2⟩3 QED: average ⟨2⟩2 over σ and use ⟨2⟩1."
5. **⟨1⟩1.** Implicitly `n ≥ 1`, since `Δ(x)=x₁1` needs a coordinate. Also, "contractivity of the two
   Jordan products" means `‖a∘b‖ ≤ ‖a‖‖b‖` in `B(H)_sa` and the coordinatewise product on ℓ∞ⁿ; say so.
6. **⟨1⟩6.** "contractivity of both repaired maps": only `‖Υ‖ ≤ 1` is used in this step. `‖Δ‖ ≤ 1` was used
   in ⟨1⟩4.
7. **Hypothesis on (R,•).** The dictionary defines a δ-isomorphism between ε-JB-algebras. The proof uses
   only the three defining inequalities of `v` and the facts that `v` is bijective onto `R = P(B(H)_sa)`
   and `P|_R = id`. It uses no property of `(R,•)` itself. One sentence saying this would make the node
   visibly independent of N1's output.
8. **Remark 2.** Both cited results (`refs/aism-paper/main.tex`: Theorem 1 "Stochastic stability", l.52;
   Theorem 3 "Dimension-free factorization ledger", l.191; the numbering is correct because theorem, lemma
   and remark share one counter) need the hypothesis `η ≤ η_K`. Add it.

## Checked

**Statement vs. dag/plan.** This is the commutative case of plan ⟨1⟩5⟨2⟩4. It repairs both legs,
positive and unital, with linear cost `O(η+δ)` and explicit constants (25, 21, 84). There is no weakening.
The node assumes that a commutative model `v` is given; whether the range has one is N2's business, and the
dag row says the same.

**⟨1⟩1 (s ≥ 1/32).** `x ↦ x₁1` and `a ↦ (tr a/dim H)1_J` are positive and unital. All three errors are
`≤ 2 ≤ 64s ≤ 84s`. ✓

**⟨1⟩2.** `r_η = 6η/[√(1−4η)(1+√(1−4η))]`. With `1−4η ≥ 7/8` the denominator is `≥ 1.810`, so
`r ≤ 3.32η ≤ 4η`. Also `‖U₀‖−1 ≤ (r+δ)/(1−δ) ≤ 4s·32/31 ≤ 4.13s ≤ 5s`. ✓

**⟨2⟩1, sign average.** `E_σ Σ_{i,j} x_iσ_iσ_j v(e_i)∘v(e_j) = Σ_i x_i v(e_i)²`. Each `v(e_i)²` is
positive and `Φ` is positive, so `D₁` is positive on `J₊`. ✓

**⟨2⟩2.** `‖v(xσ)•v(σ) − v(x)‖ ≤ δ‖xσ‖‖σ‖ = δ‖x‖` (using `σ²=1`). Swapping `P` for `Φ` costs
`r‖v(xσ)∘v(σ)‖ ≤ r(1+δ)²‖x‖`, and the argument is hermitian, so the `sa` norm applies.
`a ≤ δ + 4(33/32)²η ≤ 4.26s ≤ 5s`. ✓
*The n-dependence danger.* The error of `D₁` is never estimated by summing the `n` terms
`x_iΦ(v(e_i)²)`. It is the error of a convex combination of `2ⁿ` integrands, each within `a‖x‖` of `D₀(x)`.
That is convexity, not the triangle inequality over `i`. ✓

**⟨1⟩4, normalisation.** `‖g−1‖ = ‖(D₁−D₀)(1_J)‖ ≤ a < 1/2`. `X ↦ g^{-1/2}Xg^{-1/2}` is a congruence, so it
preserves positivity, and `Δ` is unital by construction. `Δ` is contractive because it is positive and
unital on ℓ∞ⁿ. From `D₁(x)−Δ(x) = (g^{1/2}−1)Δ(x)g^{1/2} + Δ(x)(g^{1/2}−1)`,
`‖g^{1/2}−1‖ ≤ a/(1+√(1−a))` and `‖g^{1/2}‖ ≤ √(1+a)`, the factor at `a = 1/2` is
`(1+√1.5)/(1+√0.5) = 1.30 ≤ 2`. Hence `‖Δ−D₀‖ ≤ 3a ≤ 15s`. The error stays linear in `a`, with no square
root and no `n`. ✓

**⟨1⟩5, decoder.** The real functionals on `B(H)_sa` are `tr(Y·)` with `Y` hermitian (Riesz for the real
Hilbert–Schmidt product). The dual norm is `tr|Y|`. Unitality gives `tr Y_i = 1`, so
`tr|Y_i| = 1+2m_i`. Each `Z_i = (Y_i)₊/(1+m_i)` is a density matrix, and
`Z_i − Y_i = −(m_i/(1+m_i))(Y_i)₊ + (Y_i)₋` has trace norm `2m_i`. The map norm into ℓ∞ⁿ is the maximum of
the coordinate norms, so `‖Υ−U₀‖ = max_i 2m_i = ‖U₀‖−1 ≤ 5s`. No sum over `i` appears. ✓

**⟨1⟩6.** `ΔΥ−Φ = (Δ−D₀)Υ + D₀(Υ−U₀) + (P−Φ)` gives `15s + (33/32)·5s + 4s ≤ 25s`.
`ΥΔ−I = Υ(Δ−D₀) + (Υ−U₀)D₀` (using `U₀D₀ = I`) gives `15s + 6s = 21s`. ✓

**QED.** Real diagonal matrices realise ℓ∞ⁿ as a JC-algebra. I re-checked the proof of `t3-product-free`
(Kadison on both legs, the two-sided bound `−2t ≤ Q(z) ≤ t`, polarisation). It gives `3t ≤ 4t`, so the
third error is `≤ 84s`. ✓

**Remark 1.** Checked by hand. The product defect is `−h(1−h)(x₁−x₂)(y₁−y₂)` in the second coordinate,
`‖v−I‖ ≤ 2h`, so `v` is a `4h`-isomorphism, and `D₁(1_J) = (1, h²+(1−h)²) ≠ 1`. So the normalisation in
⟨1⟩4 is genuinely needed. ✓

**Numerics** (`python3`, numpy/scipy; script kept outside the repo). Setup:
- `Φ = (1−t)Φ₀ + tΨ` on `M_d`, with `Φ₀(X) = Σ_i tr(ρ_iX)F_i` (block projections `F_i`, states `ρ_i`), and
  `Ψ(X) = QXᵀQ*`, which is positive but **not CP**.
- `P` is computed from the dictionary formula.
- `v(x) = P(Σ(x+Nx)_iF_i)`, with a nilpotent signed twist `N` (`N1 = 0`) so that the signed legs are
  genuinely non-positive.
- `δ` is computed exactly over sign vectors (upper distortion and product defect), plus the lower
  distortion through `‖v⁻¹‖ ≤ ‖U₀‖`.
- `r` and `‖ΔΥ−Φ‖_sa` are computed as `sup_ψ ‖L*(ψψ*)‖₁`, optimised over pure states. The other two errors
  are computed exactly over sign vectors.
- I used `η_eff = r/4` in `s`, which is legitimate because the proof uses `η` only through `r ≤ 4η`.

Results for `(n,d) = (2,4), (3,6), (4,8), (5,10), (6,12)`:
- `Δ(e_i) ≥ 0` and `Z_i ≥ 0` up to roundoff; both legs are unital to `1e−15`.
- `‖D₁−D₀‖ ≤ a`, `‖Δ−D₀‖ ≤ 3a`, and `‖Υ−U₀‖ = ‖U₀‖−1`, as claimed.
- The ratios error/`s` lie between `0.63` and `1.63` for all three errors. They do not grow with `n`, and
  they stay far below `25`, `21` and `84`.

**Build.** `nodes/main.tex` compiles with `pdflatex`, including this node.
