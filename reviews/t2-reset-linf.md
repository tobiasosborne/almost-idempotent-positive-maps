# Review of t2-reset-linf — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5 (effort xhigh), 2026-12-01. Node file as of commit 877293b.

## Gaps

None. I checked every step by hand, recomputed the Hermite constants exactly, and found no
counterexample in the numerics. The constants are absurd, but they are explicit and do not
depend on dimension.

## Nits

1. **State the closed form of the correction (recommended).** Since `E_s s_i s_j = δ_ij`,
   `C(z) = Σ_i z_i B(e_i,e_i)`. So the corrected map is, on coordinates,
   `f_+(e_i) = p_i*p_i − p_i*C(1)` with `p_i = f(e_i)` and `C(1) = Σ_j (p_j*p_j − p_j) = E_s B(s,s)`.
   For `n = 2` in the unital case this is Newton's idempotent step `3p² − 2p·p²`. One line in ⟨1⟩2
   would make the construction explicit. It would also show where n-independence enters:
   `C(1)` is a sum of `n` terms of size `O(d)`, but its norm is at most `d` because it equals an
   average of `B(s,s)` over signs. No triangle inequality over the `n` terms is used.
2. **"Jordan defect at most η" for the auxiliary product.** Steps ⟨1⟩1 and ⟨1⟩3 use this phrase for
   the product `*`, and the phrase is not in the dictionary. Say explicitly that it means
   `‖[L_x, L_{x*x}]‖ ≤ η‖x‖³`, which is the dictionary's fourth axiom with `*` and `η` in place of
   the original product and `ε`.
3. **The dependency in dag.md.** The row lists `t2-class-unit`. The node does not cite it: it makes
   the unit exact itself in ⟨1⟩3 by `a*b = L_e^{-1}(ab)` and checks the constants there (product
   bound, unit norm, Jordan defect 49ε ≤ 100ε). Either cite the node or drop the dependency. The
   proof uses no Peirce estimate.
4. **Lamport form of ⟨1⟩1.** There is no closing ⟨2⟩ QED step. The commutator claim is completed
   in ⟨2⟩4 and the defect claim at the end of ⟨2⟩5. A one-line QED naming both would fix this.
5. **Two harmless slips in the arithmetic.**
   - In ⟨2⟩5, `G_ij` has degree at most `30 − 2m ≤ 28`, and the division takes at most 29 steps.
   - In ⟨2⟩2, `‖T_j‖ ≤ 1` holds, not only `≤ 2`.
6. **The division step in ⟨1⟩3⟨2⟩3.** Dividing by the extrema needs `2g + 2ε ≤ 1`, which holds
   trivially. The a priori bound `m_0 ≥ 1/2` is what excludes the small root of
   `m_0 ≤ (1+ε)m_0² + g`. Say this, because it is the one place where the lower bound of the
   original inclusion is used.
7. **For downstream nodes (not a gap here).** The plan's `τ` is now `10^{-320}`. Stage 1
   (`t2-uniformity`) must produce τ-inclusions with this `τ`. Its ultraproduct threshold is
   non-effective, so this costs nothing, but that node should state `τ = 10^{-320}` explicitly.
8. **Scope.** The proof uses only these properties of `A`: the product bound
   `‖xy‖ ≤ (1+ε)‖x‖‖y‖`, the Jordan identity up to `ε`, the approximate unit, and (for the
   distortion step only) `‖x²‖ ≥ (1−ε)‖x‖²`. The third norm axiom is never used. It is worth one
   sentence, because it shows that the lemma is really about approximately Jordan Banach algebras.

## Checked

**The local homomorphism on at most 8 cells (⟨1⟩1).**
- ⟨2⟩1.
  - Polarisation: the sign-weighted average of `F_3(±b±c±g)` equals twice the sum
    `S = [L_b,L_{cg}]+[L_c,L_{gb}]+[L_g,L_{bc}]`. Each term is at most `27η`, so `‖S‖ ≤ 13.5η`.
  - Applying `S` to `k` gives the four-variable identity (HOS (2.34)). Its right side is
    symmetric. Swapping `b` and `k` gives the analogue of HOS (2.35) with error `28η`; I verified
    each of the six operator terms.
  - Derivation identity: subtracting `G(b,x,y,c) − G(c,x,y,b)` gives exactly
    `D(xy) − x(Dy) − y(Dx)` with `D = [L_b,L_c]`, error `28η`.
  - HOS 2.4.3–2.4.5 were checked against `refs/hos/joa-m.md`, and the citation is accurate.
- ⟨2⟩2.
  - The substitution `(b,c,g) = (u, u^{j−2}, u)` gives the stated recurrence.
  - The commutator recursion is `c_j ≤ 2c_{j−1} + 3c_{j−2} + 14b + 112η`. I recounted it term by
    term: `4b + 2b + 4b + 4b`, and `2·28η·2` for the `E_j` term.
  - The induction to `100^{j+l}η` closes.
- ⟨2⟩3: `u^i u^j − u^{i+j} = [T_i, P^j]e` exactly, because `u^j = P^j e`. Hence the bound
  `2j·100^i η ≤ 10^{67}η`.
- ⟨2⟩4–⟨2⟩5. I recomputed every constant in exact rational arithmetic for all `m ≤ 8` with
  `t_j = j/256`:

  | Quantity | Computed maximum | Claimed bound |
  |---|---|---|
  | `\|ℓ_j\|_1` | 5.7e14 | 1e20 |
  | `\|H_j\|_1` | 4.7e31 | 1e45 |
  | `\|G_ij\|_1` | 1.7e63 | 1e115 |
  | `\|M\|_1` | 1.15 | 2 |
  | `\|M²\|_1` | 1.33 | 2 |

  - `Σ_j H_j = 1` exactly.
  - `H_iH_j − δ_ij H_i` is divisible by `M²` for every `i, j`.
  - The error terms are `‖M[u]‖ ≤ 4d`, `‖(M²)[u]‖ ≤ 32d² + 4·10^{67}η`, and a final pair bound of
    about `1.3e117 d² + 4e183 η`. The defect is quadratic in `d` because the Hermite polynomials
    have double zeros, so `M²` divides `H_iH_j − δ_ij H_i`.

**The averaged correction (⟨1⟩2).**
- Reduction to signs: the defect is bilinear, and every contraction is a convex combination of
  signs.
- Orbit decomposition:
  - The signs that are constant on the cells of `E` act freely, so the uniform average over all
    `2^N` signs equals the average of the orbit averages.
  - `F = ⟨E, s⟩` has at most 8 cells and contains the whole orbit.
  - `t' = Σ_a σ_a s_a` and `t'(t'z) = z`, so averaging leaves exactly `2Σ_a z_a b_a − T(z)`.
- `W_o ≈ (I+D)h`:
  - First term: `s_a z = z_a s_a`, error `2lr`.
  - Second term: `[L_{h(s_a)}, L_{h(z)}]T(s_a)`, controlled by the local commutator estimate.
  - Error total: `11(r+2l²) + 192l² + 16lr + 8·10^{240}ηl ≤ 10^{244}ρ`.
- Defect of `(I+D)h`: `r + 400lr + 8·28·216ηl + 2(2400l)²`. Passing to `W_o` costs
  `27·10^{244}ρ`.
- Covariance step: the mean of the products minus the product of the means equals minus the mean
  of the centred products, so its norm is at most `2(22d)²`. This is exact algebra for bilinear
  maps.

**The brief's four questions.**
- (1) *n-independence.*
  - Every average over `2^N` signs or over orbits is a convex combination, and each bound is
    taken as a supremum over the summands.
  - The only `n`-fold sum, `C(1) = Σ_j B(e_j,e_j)`, is bounded by `d` through its sign-average
    form.
  - The local analysis involves at most 8 cells and at most 4 orbit coordinates.
  - The sup-norm distortion (⟨1⟩3⟨2⟩3) is bounded by Kitaev's square trick (his Prop. 8.1):
    `‖x²‖ = ‖x‖²` in `ℓ_∞^n`, `‖w(x)²‖ ≥ (1−ε)‖w(x)‖²`, and `‖w(x)w(y)‖ ≤ (1+ε)‖w(x)‖‖w(y)‖`.
    It is applied at a norm maximiser and a norm minimiser, with no sum over coordinates.
  - I found no hidden `n`-dependence.
- (2) *Elements outside the image.* The correction terms (`C(z)`, `b_a`, `D` and its values) lie in
  `A` outside `v(ℓ_∞^n)`. They enter only through three facts:
  - the product bound `‖L_x‖ ≤ 2‖x‖`;
  - the linearised Jordan identity and the derivation identity, which hold for all elements of
    `A` up to `28η` and use no associativity;
  - the commutator estimate for the polynomial images `h(F)`.

  Products of two correction terms are second order (`l²`). No structure of `A` beyond the
  defect axioms is used.
- (3) *Iteration and thresholds.*
  - `Kγ ≤ 10^{310}·10^{-320} = 10^{-10}`, so `γ' = K(γ² + ε) < γ/2` whenever `γ > 4Kε`, and the
    smallness hypothesis persists.
  - The movements sum to at most `400δ`, and the iteration stops at `4Kε ≤ 10^{311}ε`.
  - At `ε = 0` the movements are summable and the limit is exact. If `ε ≥ δ`, the input is
    already a solution.
  - Unital inputs stay unital, because `f_+(1) = e + C(1) − e*C(1) = e` exactly for `*`.
- (4) *The non-unital case.*
  - With `f(x,b) = v(x − b1) + be`, the `*`-defect at `(x,b),(y,c)` is exactly the original
    `*`-defect at `x − b1, y − c1`, because `(x−b1)(y−c1) + b(y−c1) + c(x−b1) = xy − bc1`. I
    verified this.
  - Restricting along the multiplicative isometry `x ↦ (x,0)` preserves the defect bound. The
    distortion is recovered afterwards by the square trick, so no lower bound is needed for the
    extended map.
  - The unit image is a `10^{311}ε`-idempotent, by evaluating the defect at `(1,1)`.

**How Kitaev's three uses of ε-associativity (his Lemma 8.2) are replaced.**
- Kitaev uses associativity (a) for the approximate 2-cocycle identity, and (b), (c) to move
  `v(X)` and `v(Y)` through the products `v(A_j)g(B_j,·)`.
- Here the cocycle is never formed. Instead, on each orbit the proof compares with a local
  near-homomorphism `h` of defect `O(d²+η)`, built from powers of a single element. This is
  approximate power associativity, which follows from the Jordan identity alone (HOS 2.4.5).
- Steps (b) and (c) are replaced by two facts:
  - the elements of `h(F)` approximately operator-commute, up to `10^{240}η`;
  - `[L_a, L_b]` is a derivation up to `28η`.
- Both facts need only the Jordan defect and the product bound. Both therefore hold in a
  norm-only target, and each replacement is valid there.

**Numerics** (python/numpy, scratchpad scripts; norms computed exactly from the block structure).
- **Closed form.** The formula `f_+(e_i) = p_i*p_i − p_i*C(1)` agrees with the explicit average
  over `2^N` signs to 3e-16.
- **Exact targets, random noise.** Targets `ℓ_∞^a ⊕ S_m ⊕ H_r(ℝ)` with
  `(a,m,r) ∈ {(0,0,6), (2,4,0), (1,3,3), (0,5,4)}`, `n ≤ 6`, unital and non-unital inputs, and
  random noise with `δ = 1e-2, 1e-3, 1e-4`.
  - One step gives `d_1/d_0² ∈ [0.25, 1.7]`.
  - The movement is about `0.5 d_0`.
- **Dependence on `n`.** Target `H_n(ℝ)`, unital rank-one frames, `n = 2, …, 9`, three trials per
  case, exact supremum over all `4^n` sign pairs. The ratio `d_1/d_0²` falls from 0.75 (`n = 2`)
  to about 0.3 (`n = 8, 9`). It does not grow with `n`.
- **Adversarial search.** Nelder–Mead maximising `d_1/d_0²` over the noise direction, with the
  supremum over sign pairs computed exactly.
  - Spin factor `S_5`, unital `n = 2`: maximum 0.7505.
  - Spin factor `S_5`, non-unital `n = 1`: maximum 3.004. This is the Newton constant
    `q² − q ≈ 3(p² − p)²` for a single idempotent.
  - `ℓ_∞^1 ⊕ S_3 ⊕ H_2(ℝ)`, unital `n = 4`: maximum 0.887.
  - `H_4(ℝ)`, non-unital `n = 3`: maximum 1.29.
  - The searches were short: three starts and 600 evaluations each. No direction made the ratio
    grow.
- **Norm-only perturbed targets.** Product `x∘y + κΓ(x,y)` with random symmetric `Γ` normalised
  to norm about 1, and `κ = 1e-4, 1e-6, 1e-8`. The `ε` was estimated by sampling, so it is a
  lower estimate. Starting from `δ_0 = 1e-2` with `n = 4`, unital and non-unital:
  - the product defect falls to between `1.5ε` and `2.7ε` within 2–3 steps and stays there;
  - the upper distortion is at most `ε`;
  - the total movement is about `0.5–0.7` times `d_0`.

  At `κ = 0` the defect converges quadratically to machine precision (1e-2 → 1e-4 → 1e-8 →
  1e-16).
- **Two-sided distortion after three steps.** The norm minimum over the sphere `‖x‖_∞ = 1` was found
  by local optimisation on every face.
  - `ℓ_∞^1 ⊕ S_3 ⊕ H_2(ℝ)` with `κ = 1e-6`: distortion 1.5e-6 (unital) and 1.9e-6 (non-unital),
    against the node's bound `2g + 2ε ≈ 1.1e-5`.
  - `S_3 ⊕ H_3(ℝ)` with `κ = 1e-8`: distortion 1.2e-8 and 1.1e-8, against bounds 9.6e-8 and
    9.1e-8.
  - In every case the starting distortion was about 1e-2.

Limits of the numerics: `n ≤ 9`, dimension of `A` at most 15, and random or briefly optimised
perturbations. They support the analysis and do not replace it.
