# Review of t2-peirce — round 1
(Restated version: δ-idempotent, norm-only class. Fresh review; reviewer Claude Opus 5.5.)

Verdict: ACCEPT

## Gaps

None. Every step checks, and every constant is explicit and does not depend on `dim A` (details
under Checked).

## Missing scope (recorded on request; not gaps, because neither the statement nor the dag row claims these)

M1. **Joint decomposition for an ℓ_∞^n-inclusion.** Plan ⟨1⟩4⟨2⟩2 also asks for
    `A = ⊕_{i≤j} A_ij` for the image of an ℓ_∞^n-inclusion, with projections bounded uniformly in
    `n`. The node does not give this. It handles one δ-idempotent at a time. Iterating it over
    `p_1,…,p_n` gives no uniform bound: each `Q_a` costs a factor of up to 320, and the operators
    `L_{p_i}` commute only approximately, so the single-idempotent projections do not compose
    into a joint spectral decomposition. This is a separate lemma, the Jordan analogue of Kitaev
    Lemma 9.1 / Cor. 9.2. It is needed by t2-frame-merge and t2-link-dichotomy, and it should get
    its own node (or be put explicitly into t2-reset-linf / t2-frame-merge). It should not be
    assumed to come from t2-peirce.

M2. **Peirce multiplication rules.** Plan ⟨1⟩4⟨2⟩2 says "the Peirce multiplication rules hold up
    to C(ε+δ)". The node proves only the rule for `A_1·A_1` (step ⟨1⟩3). The argument of ⟨1⟩3
    extends cheaply to `x ∈ A_0 ∪ A_1`. For `x ∈ A_a`,
    `D_x ≈ [L_x,T] + 2a[T,L_x] = (2a−1)[T,L_x]`, so `[T,L_x]` is small for `a ∈ {0,1}`. That
    gives `A_a·A_b ⊂ A_b` approximately, and hence `A_0·A_1 ≈ 0` and `A_1·A_{1/2} ⊂ A_{1/2}`
    approximately. For `a = 1/2` the coefficient `2a−1` vanishes, so the rule
    `A_{1/2}·A_{1/2} ⊂ A_0 + A_1` needs the second-order coefficient of the linearised Jordan
    identity. It is not covered here. t2-rank2 and t2-link-dichotomy will need it, so whichever
    node uses it must prove it or cite a node that does.

M3. **The `Q_0` corner.** It is not stated. With an exact unit it follows at once: apply the node
    to `e−p`. This is exactly a δ-idempotent, since `(e−p)² − (e−p) = p² − p`, and
    `L_{e−p} = I − T`, `f(I−T) = −f(T)`, `Q_a(e−p) = Q_{1−a}(p)`. This is the one place where
    the exact-unit hypothesis earns its keep (see nit N1). A one-line corollary would help the
    nodes downstream.

## Nits

N1. **Exact unit of A is never used.** No step of the proof uses `e`. Either drop the hypothesis,
    which widens the class to the dictionary's approximate-unit norm-only algebras with the same
    constants, or keep it and say that it is there for the `Q_0` corner (M3).

N2. **`‖p‖ ≤ 2` is redundant.** For any δ-idempotent, `(1−ε)‖p‖² ≤ ‖p²‖ ≤ ‖p‖ + δ`. If `‖p‖ ≥ 2`,
    the left side is at least `‖p‖ + 2(1−2ε) > ‖p‖ + δ`, which is impossible. So the hypothesis can
    be stated as automatic, which removes a weakening against the dag row ("for a δ-idempotent p").
    It also covers `e−p` in M3, whose norm is close to 2.

N3. **Identification of the Jordan defect.** In ⟨1⟩1, say in one line that
    `F(v)y = v(v²y) − v²(vy) = (v²y)v − v²(yv)` by commutativity, so that the dictionary's Jordan
    axiom is exactly `‖F(v)‖ ≤ ε‖v‖³` in operator norm.

N4. **Missing QED sub-steps.** Steps ⟨1⟩2, ⟨1⟩4 and ⟨1⟩5 have sub-steps ⟨2⟩k but no closing QED
    sub-step. Their conclusions are evident from the last sub-step, but the house style (CLAUDE.md
    rule 3) asks for one.

N5. **Reality in ⟨1⟩2⟨2⟩2.** Reality is argued for `Q_a` and `V`. For the auxiliary integral of
    `gR` it is not needed, because norms are compared in the complexification. It would help to say
    so, or to note that `g` is real-rational, so that integral is real too.

N6. **Unit of `B` under `*`.** The statement says `b` is an "approximate unit". The numbers behind
    this are `‖L*_b − I_B‖ ≤ α = 1.4·10⁶ s` and
    `1 − α − ε − h ≤ ‖b‖ ≤ 1 + 2004 s`. They could be quoted in the statement, since downstream
    nodes will want them.

## Checked

- **Dictionary match.** The norm-only axioms are used exactly as stated:
  - product bound `(1+ε)` gives `‖L_v‖ ≤ 2‖v‖` and `‖T‖ ≤ 3`;
  - the lower square bound gives `‖p‖ ≤ 1+4s` in ⟨1⟩4;
  - the square-sum inequality is used in ⟨1⟩5⟨2⟩1;
  - the Jordan axiom gives `‖[L_v,L_{v²}]‖ ≤ ε‖v‖³`.
- **⟨1⟩1, cubic identity.** `F(p+tx)` is cubic in `t`, and its `t`-coefficient is
  `[L_x, L_{p²}] + 2[T, L_{px}]`, with `L_{p²} = T + L_r`. The odd part gives
  `c₁ = ½(F(p+x) − F(p−x)) − F(x)`. With `‖p±x‖ ≤ 3`, the bound is `27ε + ε = 28ε`.
  `‖[L_x,L_r]‖ ≤ 2·2·2δ = 8δ`. Evaluating at `p` uses `Tp = p+r`, `L_x p = Tx`, `L_{Tx}p = T²x`
  and `(Tx)(p+r) = T²x + L_rTx`, which gives `D_x p = f(T)x + L_r x − 2L_rTx`. The final bound is
  `56ε + 16δ + 2δ·7 = 56ε + 30δ ≤ 56s`. I verified numerically, to 1e-14, the coefficient
  identity, the evaluation identity, the rewrite of `D_x` used in ⟨1⟩3 and the identity
  `(T−I)(xy) = [T,L_x]y + L_x(T−I)y`, all for a random commutative non-Jordan product on ℝ⁶. These
  identities hold for any commutative product.
- **⟨1⟩2, holomorphic calculus.**
  - The complexification norm `sup_θ‖x cosθ + y sinθ‖` is a complex norm, and real operators keep
    their norms.
  - Off the discs, `|f| ≥ 2(1/8)³ = 1/256`. On the circles, `|f| ≥ 2(1/8)(3/8)² = 9/256`.
  - The factorisation `f(z) − f(T) = (z−T)[2(z²+zT+T²) − 3(z+T) + 1]` holds, and the bracket is
    at most 40.7 ≤ 42 for `|z| ≤ 9/8`, `‖T‖ ≤ 3`.
  - The Neumann factor is `2/|f|`, so `‖R‖ ≤ 42·512/9 ≈ 2389 ≤ 2500` and `‖Q_a‖ ≤ 312.5`.
  - `|g| = 1/(2|z−a′||z−a″|) ≤ 32/9 < 4`, so `‖(T−a)Q_a‖ ≤ 56·312.5·4 s = 70000 s ≤ 10⁵ s`.
  - `V`: `|z−1|⁻¹ ≤ 8/3`, so `‖V‖ ≤ 1875`, and `p − b = V(T−I)p = Vr`.
  - Every bound comes from `‖T‖`, `‖f(T)‖`, the contour lengths and the resolvent formula. Jordan
    blocks are used only for algebraic identities, never for norms. Nothing depends on `dim A`.
- **⟨1⟩3.** `‖[T,L_w]‖ ≤ 12‖w‖`, which gives `24d`. Then `2000(28s + 26d) = 5.2·10⁹ s ≤ h`.
- **⟨1⟩4.** `Q_1(px) = Tx` on `B` because `Q_1` commutes with `T`. The other constants:
  - `α = d + 1.28·10⁶δ ≤ 1.4·10⁶ s`;
  - displacement `α‖b‖ ≤ 3·10⁶ s = ρ/2`;
  - `G(x) − G(y) = (2I − L*_{x+y})(x−y)`, with Lipschitz constant `2α + 4ρ ≈ 2.7·10⁷ s ≤ 1/2`;
  - `β = α + 2ρ = 1.34·10⁷ s`;
  - `‖(L*_u)⁻¹ − I‖ ≤ 2β`;
  - `k = h + 4β ≈ 6.06·10⁹ s`;
  - `u ◇ x = x` exactly, and `◇` is commutative.
- **⟨1⟩5, corner axioms.**
  - Product bound and lower square bound: `ε + k`.
  - Square-sum: `‖m(x,x)‖ ≤ ‖x²‖ + k‖x‖² ≤ ‖x²+y²‖ + ε(…) + k‖x‖² ≤ ‖m(x,x) + m(y,y)‖ + (ε+2k)(…)`.
    This is correct, and it uses the ambient axiom only for `x, y ∈ B ⊂ A`.
  - Jordan identity: the root-first replacement order keeps the inputs of every replaced `m` in
    `B`, which is where the bound `k` holds. There are three replacements per word, each costing at
    most `k·2·2`, so `24k` over the two words, plus the ambient `ε`. The total is
    `ε + 1.68·10¹¹ s ≤ 2·10¹¹ s`.
  - Unit: `‖I_B‖ = 1` gives `‖v‖ ≥ (1−β)/(1+ε+k)`.
- **Remark (3-dimensional example).** Checked symbolically and numerically (t = 10⁻³ for
  visibility; the algebra is exact in t):
  - the unit `(1,1,1)` is exact;
  - `p² − p = (0,t,0)`, so `δ = t`;
  - `L_p = [[1,0,0],[t,1,−t],[0,0,0]]` has eigenvalues `1, 1, 0`, and the contour-integral `Q_1`
    has range `{x₃ = 0}`;
  - the corner product `(a,b)*(c,d) = (ac, bd + tac)` has no unit, since `(a,b)*(1,0) = (a,ta)`;
  - the iteration of `G` converges to `u = (1, 0.998999)` with `u*u = u`.
  The sampled defects (2·10⁵ random and vertex inputs) are product ≈ 4t, Jordan ≈ 4t and
  square-sum 0, all within the claimed `ε = 96t`. The claim `ε = 96t` follows from the ⟨1⟩5
  comparison with bilinear perturbation `4t`.
- **Sanity numerics.** I took perturbed `ℓ_∞^n` (sup norm, `n = 4…32`) with a δ-idempotent near
  `1_{[n/2]}`. Then `‖f(T)‖/(24k+δ) ≈ 0.05–0.11`, `‖Q_a‖_∞ ≈ 1`, `ΣQ_a = I` to 1e-15, and none of
  these grow with `n`.
- **Statement vs dag row.** The node delivers the dag row ("‖f(L_p)‖ ≤ C(ε+δ); exact Peirce
  projections with errors C(ε+δ)") and more: corners, the idempotent `u`, and the exact-unit
  product. The added hypotheses are the exact unit (unused, N1), `‖p‖ ≤ 2` (automatic, N2) and the
  universal threshold `s ≤ 10⁻¹⁴`. None of them is a real weakening. Scope missing relative to the
  plan: M1–M3.
