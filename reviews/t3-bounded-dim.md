# Review of t3-bounded-dim — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5. The node is a **partial result**: the modulus depends on the model dimension
`d` (rate `(η+δ)^{1/d}`, constant exponential in `d`). It is labelled as such in the title, the remark,
`dag.md` (row `t3-bounded-dim`) and `plan/plan.tex` §4 (last row of the fallback table). The modulus
does not depend on `dim H` or on `Φ`.

## Gaps
None. Every step is true and adequately justified. The nits below are presentation or citation
points. Nit 1 should be fixed before the summary mentions infinite-dimensional `H`.

## Nits
1. **Statement, last two sentences, and step ⟨1⟩1 (the infinite-dimensional clause).**
   `dictionary.tex` fixes `H` as finite-dimensional. `n1-spectral` and `t3-signed-legs` are stated in
   that setting. The statement here widens `H` to "arbitrary dim H". That is a local redefinition (rule 1),
   and its justification is a sketch:
   - "the same spectral estimate holds" is asserted, not derived;
   - `‖2Φ−I‖ ≤ 3` in the full norm needs `‖Φ‖ = 1`, which is Russo–Dye. The dictionary asserts it
     under "Norms of maps", but without a citation.

   The clause is nevertheless true. I checked that the proofs of `n1-spectral` ⟨1⟩1–⟨1⟩2 (accepted)
   never use `dim H < ∞`. They get the full-norm convergence from `‖4(Φ−Φ²)‖ ≤ 4η < 1`, and they avoid
   Russo–Dye by using the elementary order bound `‖2Φ−I‖_sa ≤ 3`. Then `P−Φ = X(S−I)/2` gives
   `‖P−Φ‖_sa ≤ r` verbatim. Nothing else in the node uses finite dimension: HOS 1.2.6(ii) holds in any
   order-unit space, and `R` is finite-dimensional because `v` is a bijection from `J`.

   Fix: replace the sentence with "`n1-spectral` ⟨1⟩1–⟨1⟩2 hold verbatim for arbitrary `H` (they use
   only `‖Φ‖_sa ≤ 1` and the full-norm hypothesis)". Alternatively, move the infinite-dimensional
   claim to the Remark. Two further points:
   - In infinite dimension, `(R,•)` has not been shown to be an ε-JB-algebra. The dictionary's
     "δ-isomorphism" presupposes one, so the hypothesis should say that only the three defining
     inequalities of `v` are used.
   - The Remark could add that `h`, and hence `Υ`, need not be normal there.
2. **Step ⟨1⟩2, Auerbach basis.** Say explicitly that `‖u_i‖ = 1`: from `f_i(u_i) = 1` and
   `‖f_i‖ ≤ 1`. Actually `‖u_i‖ ≤ 1` suffices for both uses (`‖Σ f_i(x)u_i‖ ≤ Σ|f_i(x)|` here, and
   `|(g−q)(u_i)| ≤ θ` in ⟨2⟩2). Also, "their sum `w_i` is a state" uses "a positive functional has norm
   equal to its value at the unit" (HOS Lemma 1.2.2, scaled). That fact is first stated only in ⟨2⟩2,
   so cite HOS 1.2.2 at its first use.
3. **Step ⟨1⟩1, constants.** `n1-spectral` (accepted) gives `r ≤ 4η` for `η ≤ 1/16`, which is exactly
   this regime. Citing it would replace the re-derived `6η`. The other bounds are loose too: `a` is in
   fact `≤ (5/4)mξ` (stated as `3dξ`), and the `T`-term in the product estimate is `≤ 4.5a` (stated as
   `6a`). None of this matters for the theorem.
4. **Lamport structure.** The proof of ⟨1⟩3 has no explicit ⟨2⟩QED; ⟨2⟩3 (define `Υ`, verify) plays
   that role. Step ⟨1⟩1 bundles three things: the trivial bound 2, the reduction to signed legs, and the
   `s = 0` observation. Splitting it or labelling the parts would help the reader.
5. **Statement.** Declare `d` a positive integer. The header should also list `n1-spectral` (for the
   `P` estimate and its dimension-free proof) and HOS Lemma 1.2.2.
6. **Dependence on the draft `t3-signed-legs`.** This is light. Step ⟨1⟩1 re-derives every estimate
   it uses from the dictionary. Only `TD = I` and `DT = P` are taken from that node, and they are two
   lines from `P² = P` and the bijectivity of `v`.

## Checked
- **Match with `dag.md` and the plan.** The statement is exactly the row "fixed dim J: positive repair
  by state nets, modulus independent of dim H; partial result". It is also the fallback "positive legs …
  for fixed `dim J` (modulus independent of `dim H`)" in `plan/plan.tex` §4. There is no weakening.
- **Trivial regime and the `min{2,·}`.** The legs `Δ = ω(·)1` and `Υ = ρ(·)e` are positive and unital.
  All three errors are at most 2, by contractivity of the legs, of `Φ` (on `B(H)_sa`) and of both
  Jordan products. For `s ≥ 1/16`: `C_d(8s)^{1/d} ≥ C_d/2 ≥ 26.5/2 > 2`, so `ω'_d = 2` there. For
  `s ≤ 1/16`, the repaired legs are positive unital contractions, so they also satisfy the bound 2.
- **Step ⟨1⟩1 (signed legs, `s ≤ 1/16`).**
  - `r = 6η/(√(1−4η)(1+√(1−4η))) ≤ 6η` for `η ≤ 1/8`.
  - `‖D‖ ≤ 1+δ ≤ 1+ξ`.
  - `‖T‖ − 1 ≤ (r+δ)/(1−δ) ≤ (16/15)·6s < 8s`.
  - Product defect: `T(Dx∘Dy) − x∘y = v^{-1}(v(x)•v(y) − v(x∘y))`, of norm `≤ δ/(1−δ) ≤ 2s`.
  - At `s = 0`, a unital contraction between order-unit spaces is positive, via `‖2L(a)−1‖ ≤ 1` for
    `0 ≤ a ≤ 1`.
- **Step ⟨1⟩2 (encoder).**
  - Auerbach basis by maximal `|det|` plus Cramer's rule. Checked HOS Lemma 1.2.6(ii) in
    `refs/hos/joa-m.md`: `f = σ − ω` with `‖f‖ = ‖σ‖ + ‖ω‖`.
  - `w_i = σ_i + ω_i` is a state, and `w_i(x) ≥ |f_i(x)|` for `x ≥ 0`. Hence `mτ(x) ≥ ‖x‖` on `J_+`.
  - `0 ≤ x ≤ e` gives `‖2x−e‖ ≤ 1`, hence `D(x) ≥ −(ξ/2)‖x‖1`. So
    `D(x) + (mξ/2)τ(x)1 ≥ 0`: `Δ` is positive and unital.
  - `‖Δ−D‖ ≤ c(‖τ‖+‖D‖)/(1+c) ≤ c(2+ξ)/(1+c) ≤ (5/4)mξ ≤ 3dξ`.
- **Step ⟨2⟩1 (net).** States lie in the affine hyperplane `g(e) = 1` and within 2 of a fixed state.
  The `θ/2`-balls of a maximal `θ`-separated family are disjoint inside the `(2+θ/2)`-ball. Volume
  comparison in dimension `m−1` gives `|F| ≤ (1+4/θ)^{m−1}`, and maximality gives covering radius `< θ`.
  For `m = 1` the net is the unique state.
- **Step ⟨2⟩2 (decoder correction).**
  - HOS 1.2.6(ii) applies on the order-unit space `B(H)_sa` in any dimension.
  - `(qT)(1) = q(e) = 1` and `‖qT‖ ≤ 1+ξ`, so `n_q(1) ≤ ξ/2`. Also `k_i(1) = ‖f_iT‖ ≤ 1+ξ`.
  - The dual-basis expansion `g − q = Σ(g−q)(u_i)f_i` has coefficients `≤ θ`, which gives
    `gT ≥ −n_q − θΣk_i ≥ −h` on `B(H)_+`.
  - Mass: `h(1) ≤ |F|ξ/2 + θm(1+ξ)`.
- **Step ⟨2⟩3.**
  - Positivity of `Υ` follows from HOS Lemma 1.2.5(i) on `J`, using the order-unit structure from HOS
    3.3.10 (both read in `refs/hos/joa-m.md`). Unitality holds since `T1 = e`.
  - With `θ = ξ^{1/d} ≤ 1`: `|F| ≤ (5/θ)^{d−1}`, so `|F|ξ/2 ≤ (5^{d−1}/2)ξ^{1/d}`. And
    `θm(1+ξ) ≤ 2dξ^{1/d}`.
  - `‖Υ−T‖ = ‖(h(·)e − h(1)T)/(1+h(1))‖ ≤ h(1)(2+ξ)/(1+h(1)) ≤ 3h(1)`.
- **QED and the constant.**
  - The three decompositions are correct, giving:
    - `‖ΔΥ−Φ‖_sa ≤ b + (1+ξ)a + r`;
    - `‖ΥΔ−I‖ ≤ b + (1+ξ)a`;
    - product error `≤ b + (1+ξ)(2+ξ)a + 2s ≤ b + 6a + 2s`.
  - All three are `≤ b + 6a + 6s`. Moreover
    `b + 6a + 6s ≤ (3/2·5^{d−1} + 6d)ξ^{1/d} + 18dξ + (3/4)ξ ≤ (1 + 24d + 3/2·5^{d−1})ξ^{1/d} = C_dξ^{1/d}`,
    using `ξ ≤ ξ^{1/d}`. This matches `C_d` and `ω'_d` in the statement.
- **Independence of `dim H`.** The only counting is the net on the state space of `J`, which has
  dimension `m−1 ≤ d−1`. All splittings on `B(H)_sa` are single applications of HOS 1.2.6(ii),
  `|F| + m` of them, with masses controlled by `‖T‖` alone. No matrix size, trace, normality or Choi
  data enters any constant. The constants are explicit and depend only on `d`.
- **Positivity and unitality of both legs.** Checked analytically (above) and numerically (below).
- **Numerics** (Python/NumPy). I implemented the node's construction literally: spectral idempotent by
  binomial series; `D = v`; `T = v^{-1}P`; `τ` from the Auerbach dual basis; `Δ`; a greedy maximal
  `θ`-separated net (or a grid with verified covering radius `≤ θ` when `θ` is small); `h` from
  Jordan decompositions of the representing hermitian matrices; `Υ`.
  - Models: `J = ℓ_∞^3 ⊂ M_3` (pinching), `J = ℓ_∞^2 ⊂ M_4` (block pinching), `J = H_2(ℝ) ⊂ M_2`
    (symmetrisation) and `J = H_2(ℝ) ⊗ 1 ⊂ M_4`.
  - Perturbations: `Φ = (1−t)Φ_0 + t·U(·)^T U†`, which is positive and not completely positive, with
    `t ∈ {0, 1e−9, …, 2e−4}`. `v = P∘ι∘(I+N)` with nilpotent `N`, `N(e) = 0`, of size `1e−8` to `1e−3`.
    This makes both signed legs genuinely non-positive (minimum eigenvalues down to `−1e−3`).
  - `η` was replaced by a rigorous upper bound (realignment-SVD bound on `‖Φ²−Φ‖`). `δ` was estimated
    from the extreme points of the unit ball of `J` (exact for the upper norm and product defect;
    sampled for the lower norm).
  - Results over 10 configurations, `d = m ∈ {2, 3}`, including four in the non-trivial regime
    `C_dξ^{1/d} < 2`:
    - `Δ` and `Υ` are positive, with minimum eigenvalue over pure states of `J` (respectively the
      composed functionals) `≥ +6.9e−8`.
    - Both legs are unital to `1e−15`.
    - `a ≤ c(2+ξ)/(1+c) ≤ 3dξ`.
    - `|F| ≤ (1+4/θ)^{m−1}` for the greedy nets.
    - `h(1) ≤ |F|ξ/2 + θm(1+ξ) ≤ (5^{d−1}/2+2d)ξ^{1/d}`.
    - Sampled `b ≤ 3h(1)`, and all three sampled errors `≤ b+6a+6s ≤ C_dξ^{1/d}`.
    - Zero violations.
  - Observation (no action needed): the `θΣk_i ≈ θm` term dominates `h(1)`. The net term `Σn_q(1)` is
    orders of magnitude below its budget `|F|ξ/2`. The realised errors are about `mξ^{1/d}`, roughly
    `30–60×` below `C_dξ^{1/d}`.
- **Compilation.** `nodes/main.log` shows `t3-bounded-dim.tex` (pp. 44–45) compiling without errors.
