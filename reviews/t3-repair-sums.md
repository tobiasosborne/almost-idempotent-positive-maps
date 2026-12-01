# Review of t3-repair-sums — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5. Source reviewed: `explore/repair-matrix-2.md`. At the time of this review,
`nodes/t3-repair-sums.tex` had yet to be transcribed. Context read: `dag.md` row, `plan/plan.tex` v2 ⟨1⟩5⟨2⟩4,
`dictionary.tex`, `explore/repair-matrix.md` (and its review), `explore/repair-spin-decoder.md`,
`nodes/t3-repair-spin-enc.tex`, council items A9 (`council/r2-astra.md`) and C5 (`council/r2-claude.md`).

The subsequent [end-to-end audit](../audit/fable.md) checked the transcribed [TeX node](../nodes/t3-repair-sums.tex) line by line.

## Gaps
None. I checked every step of ⟨1⟩1–⟨1⟩9 and the two closing remarks, and recomputed the constants.
I looked specifically for hidden dependence on the rank `r` and on the number of blocks, and for
the council failure mode (a left inverse that does not recover `Φ`). I found none. Details are under
Checked.

**What the draft proves.** Let `J` be a finite direct sum of blocks `H_r(ℝ)`, `H_r(ℂ)`, `H_r(ℍ)`,
spin factors and `ℝ`, with any ranks, any spin dimensions and any number of blocks. Let
`v : J → (R,•)` be a unital δ-isomorphism and `s = η+ρ+δ ≤ 1e-12`. Then there are positive unital
`Δ`, `Υ` with
- `‖Δ−v‖ ≤ 14000√s` and `‖Υ−v⁻¹P‖ ≤ 40000√s`;
- `‖ΥΔ−I‖ ≤ 55000√s`, `‖ΔΥ−Φ‖_sa ≤ 55000√s+ρ`, and product error `≤ 3·55001√s`.

All of these are at most `200000√s`. If every block is a real matrix block, a spin factor or a
scalar, all errors are at most `1.1e7·s` (linear rate). For larger `s`, scalar-state legs give
composition and product errors of at most 2, so the rate statement is universal. The draft also
gives an explicit family (⟨1⟩8) on which the rectangular-encoder recipe, and the scalar-state
mixing recipe, both have error at least of order `√s`. That is a lower bound for those recipes
only, not for the problem. The draft says so.

**Council correction (A9/C5).** It is satisfied, and by an actual argument. The decoder is
`Υ = L∘Φ` with `L = U_{g^{-1/2}}∘(W_i)_i`, which is positive and unital. In each block,
`W_iΦ − π_iT = W_i(Φ−P) + (W_i v − π_i)T` (using `WP = WvT`). The estimate `‖W_i v − π_i‖` is
proved on **all** of `J`, inputs from the other blocks included:
- the transfer (1) sends `U_A y` to `A y_i A` for `A` in block `i`;
- in (5), `f(a∘y) = τ(a∘y_i)`.

So `‖Υ−T‖` is small. Then `‖ΔΥ−Φ‖ ≤ ‖Δ−v‖ + ‖v‖‖Υ−T‖ + ‖vT−Φ‖`, with `vT = P`. A left inverse of
Δ alone is never used.

## Nits
1. **"[PROVED]" tags.** As in the review of t3-repair-matrix: CLAUDE.md allows "proved" only for
   accepted nodes. Drop the tags when this is promoted to `nodes/t3-repair-sums.tex`, and in any
   summary text. The two closing "Limit" paragraphs are remarks about particular formulas, not
   theorems. Label them as remarks.
2. **State the hypotheses in the theorem.**
   - `Φ` is positive and unital on `B(H)` with `‖Φ²−Φ‖ ≤ η`.
   - `P` is the spectral idempotent.
   - `v : J → (R,•)` is a unital δ-isomorphism with `δ < 1`.
   - The block list contains no exceptional summand.

   Note that `s ≤ 1e-12` forces `η < 1/4`, so `P` exists. "The supplied global v" is prompt
   language.
3. **Dependencies (dag row).** The row lists t3-repair-matrix, t3-repair-spin-dec and
   t3-repair-comm.
   - The proof does not use t3-repair-spin-dec or t3-repair-comm. Section ⟨1⟩5 is a
     self-contained spin decoder, and scalars are treated as rank-one blocks.
   - It re-proves the sandwich transfer (1) of t3-repair-matrix, for general `J`.
   - Its real-block decoder (⟨1⟩9⟨2⟩4) is the single-anchor lift of `explore/repair-matrix.md`
     ⟨1⟩5. That lift is the same computation as ⟨1⟩4⟨2⟩2 here, with no average over the unit group.
   - It uses `‖P−Φ‖_sa ≤ ρ`, `P²=P`, `P1=1` (n1-spectral) and the content of t3-signed-legs
     (re-derived in ⟨1⟩1).
   - ⟨1⟩7 re-proves the "product estimate is free" step of plan ⟨1⟩5⟨2⟩3 (t3-product-free).

   Correct the row to: n1-spectral, t3-signed-legs, t3-repair-matrix (transfer and real lift).
4. **Lamport format at promotion.** Several step headers carry both the claim and its proof, for
   example ⟨1⟩3, ⟨1⟩4, ⟨1⟩5 and ⟨1⟩9. ⟨1⟩6⟨2⟩2 bundles the normalization lemma, the Clifford
   realization of spin factors and the two resulting bounds. Make the normalization lemma its own
   step; it is used three times. ⟨1⟩7 mixes the QED with Kadison for maps into `J` and with the
   large-`s` remark.
5. **⟨1⟩3⟨2⟩2: say that `m < r`.** Add `m ≤ r√s+1 ≤ 2r√s < r` (using `1/r ≤ √s`). This gives
   `p ≠ 0` and `√s ≤ α ≤ 2√s`, which the final `696√s` uses.
6. **⟨1⟩5, opening paragraph.** The sentence "This estimate uses positive endpoint states,
   including when a block carries zero weight" is unclear. The only zero-weight case in the proof
   is `t_± = 0`, which ⟨2⟩1 handles by omission. Also say there that "small" means `r√s < 1`, as in
   ⟨1⟩3⟨2⟩1.
7. **⟨1⟩9⟨2⟩2–3: name the load-bearing point.** The derivative trick works because the bracket is
   bounded by `1368s` for **every** `q`, including large `q`. That needs `‖A_q‖ ≤ 2` for every `q`,
   which uses `‖q·diag(B)‖ ≤ max_j|B_jj| ≤ ‖B‖ ≤ 1`. Without it, the `r` singleton brackets would
   only sum to `O(rs)`. Say this in one sentence. Also say that the interpolation bound is applied
   to an operator-valued polynomial, coefficient by coefficient in norm (or through states).
8. **Large-`s` remark (⟨1⟩7).** As in t3-repair-matrix: the fallback covers the three
   factorization errors, not the two signed-leg distances. The signed-leg distances are not even
   defined once `η ≥ 1/4`. For the linear theorem, state the universal constant that the fallback
   produces. Normalization only needs `824680s ≤ 1/2`, so the linear statement holds directly for
   `s ≤ 6e-7`. Below that, the fallback constant is about `3.4e6`, rather than the `2e12` that the
   `1e-12` threshold gives.
9. **Arithmetic slack, harmless.**
   - In ⟨1⟩2⟨2⟩3 the costs sum to `8ρ+312s+15δ ≤ 327s`.
   - In ⟨1⟩5⟨2⟩2 the commutator constant is `(√12+4)(1+δ) ≈ 7.47`, well below 24.
   - In ⟨1⟩5⟨2⟩3 the cost of replacing `D` is `2s(1+δ)² ≈ 2s`, not 8s.
   - In ⟨1⟩6 the bound is `‖ΥΔ−I‖ ≤ 14000√s+(1+δ)40000√s ≤ 54001√s`.
10. **Broken LaTeX** in the last paragraph: `$Phi=v=I$`, `H_r(mathbb C)`, `operatorname{diag}`,
    `rge2`. The backslashes are missing.
11. **⟨1⟩8 scope.** Add one sentence. The same family over ℝ (take `Φ = P = Re` on `B(ℂ^r)`) is
    where the ⟨1⟩9 encoder beats the rectangular recipe: linear against `√`. See numerics N2.
    Over ℂ, ⟨1⟩8 obstructs only the two named recipes. A linear encoder for complex and
    quaternionic blocks remains open, and so does a rank-uniform linear decoder for them. The
    draft says both; keep that wording in the summary.

## Checked

**⟨1⟩1 (signed legs).**
- `T = v⁻¹P` with `Tv = I` and `vT = P`.
- `‖T‖ ≤ (1+ρ)/(1−δ) ≤ 1+2s`. The last step needs `ρ+δ+2sδ ≤ 2s`, which holds.

**⟨1⟩2, the transfer (1), for general J.** I re-derived each part.
- `0 ≤ G ≤ I`.
- `‖ΦG‖ ≤ η+2ρ`, using `‖A−ΦA‖ = ‖(P−Φ)A‖ ≤ ρ`.
- `‖h(A,A)+G(A)‖ ≤ 3ρ`.
- `N` is a seminorm. `N(G) ≤ √(2s)` because `G² ≤ G`. Polarization of the bilinear `h` holds.
- The form `K` is positive semidefinite (Kadison).
  - `K(C,C) ≤ 2s`.
  - `K(h,h) ≤ ‖Φ²(h²)‖ ≤ N(h)²`.
  - `|λΦ(ΦC∘Φh)| ≤ 3ρ`.
  - Replacing `P` by `Φ²` costs `3(η+ρ)`.
  - These combine to `≤ 13s`.
- The ambient identity `ABA = 2A∘(A∘B) − A²∘B` and `U_a b = 2a∘(a∘b) − a²∘b` in `J`; on blocks,
  `U_a b = aba` (associativity also holds over ℍ).
- Costs: `8ρ + 3·8·13s + 15δ`.

**⟨1⟩3 (local encoders).**
- `v_i(x) ≥ −(δ/2)‖x‖` via `2x/‖x‖ − 1_J`.
- Small rank: `rτ ≥ ‖·‖` on positives, also over ℍ (`Re Tr` is the sum of the real eigenvalues).
  Spin: `2a ≥ a+|w|`.
- Large rank:
  - `Q8 = {±1,±i,±j,±k}` and `{±1,±i}` are groups.
  - Each column of `O` is uniform on the signed real orthonormal basis of `F^r ≅ ℝ^{dr}`.
  - Cross covariances vanish because `E u = 0`.
  - Real covariance of a column of `z`: `(pxp)_ℝ/(dr)`, via `M_ℝM_ℝᵀ = (MM*)_ℝ`. Numerics N3.
  - Quadratic expectations depend only on second moments, so the extension is real linear.
  - Positivity: the middle factor `v(q)+δ/2 ≥ 0`.
  - `z = pzq`, `‖A‖ = ‖z‖ ≤ 1`, `AqA = zz*`, `E_O OqO* = α1`. The last needs `uu* = 1` for unit
    quaternions.
  - `E_q pxp = x − 2αx + E qxq`, and `‖E qxq‖ ≤ α` by order.
  - Total `684s/α + 6α ≤ 696√s`. No `r` survives.

**⟨1⟩4 (large-rank decoder).**
- `fT` is unital with `‖fT‖ ≤ 1+2s`, and the positive-part state is within `2Tr Y₋ ≤ 2s`.
- `A_e(u)` is hermitian and real linear, with `A_e(u)e = p_e u` and `‖A_e(u)‖ = |p_e u|`
  (eigenvalues `±|p_e u|`).
- The averaged form is invariant under right multiplication by the unit group. Its real symmetric
  matrix commutes with right multiplication by `i, j, k`, so it is a right-F-linear hermitian matrix
  over F. Numerics N3 check this group average directly over ℍ.
- `f(AyA) = h̄(u*p_e y_i p_e u)h = u*p_e y_i p_e u`, because the middle factor is real.
- `r⁻¹Σ_e p_e y p_e = (1−2/r)y + diag(y)/r`, at distance `≤ 3/r`. This is `≤ 3√s` when `r√s ≥ 1`.
- `‖W‖ ≤ 4`.

**⟨1⟩5 (trace-state decoder: small matrix blocks and spin blocks).**
- `τ(p_±∘·)` is positive (cyclicity of `Re Tr`; for spin, `ab ≥ |w||z|`), sums to `f`, and has
  values `±t_±` on `y`.
- `D_±` is within `2s` of `g_±T`, uniformly in `t_±` (no division blow-up). `‖μ−D‖₁ ≤ 4s`.
- `Tr D_±(I∓B) ≤ δ+2s`. The `2s` (not `4s`) is right because `Tr(D−Y) = 0` and `‖(I∓B)−I‖ ≤ 1`.
- `(B∓I)² ≤ 2(I∓B)`, giving `‖BF−FS‖₂² ≤ 6s`.
- The HS Lipschitz bound for `|·|`, entrywise in the eigenbasis of `Z`. `|Z| = diag(√μ, √F*F)`.
  The two off-diagonal blocks of `[V,Z]` have equal HS norm.
- Powers–Størmer bound `‖√M−√N‖₂² ≤ ‖M−N‖₁` (argument re-checked).
- Exact identity `Tr(√DA√DY) − Tr(D(A∘Y)) = ½Tr([√D,A][√D,Y])`.
- `T(v(a)∘v(y))` is within `δ/(1−δ)` of `a∘y`.
- `τ(b∘·)` is an inner product on each block, so `W` exists.
  - `kτ(uu*∘z) = u*zu`, also over ℍ: `Re Tr(uu*z) = Re(u*zu)`.
  - `2τ((1,w)/2∘z) = z₀ + w·z_vec`.
  - These evaluations give positivity and the norm. Spin norm `= max_w|z₀ + w·z_vec|`.
- `‖Wv−π_i‖ ≤ 300ks + 2c ≤ 301ks`, and `‖W‖ = ‖W(I)‖`.
- `ks ≤ √s` in both cases (`r√s < 1`; `k = 2`, `√s ≤ 1/2`). Spin is linear: `2000s`.
- Nothing depends on `dim H`, `m` or the number of blocks.

**⟨1⟩6 (assembly).**
- `ΣΦ(E_i²) = Φ(E_ε v(Σε_ie_i)²) ≤ 4I`, which is free of the block count. The order sandwich
  `±700√s E_i²` gives the first replacement.
- Polarized (1): `((A+C)B(A+C) − (A−C)B(A−C))/4 = (ABC+CBA)/2`, at cost `680s`. The model value
  is exactly `x`, since central scalars square to 1. The sign averages keep `i=j=k`.
- No orthogonality of the `E_i` is needed.
- Normalization:
  - `U_{g^{-1/2}}` is positive on every block. Over ℍ, `u*(aba)u = (au)*b(au)`. For spin, the
    Jordan–Wigner `γ_j` anticommute, square to `I` and are traceless, and `aI+Σw_jγ_j` has
    eigenvalues `a±|w|`.
  - `‖L−L'‖ ≤ (1+‖g^{1/2}‖)‖g^{1/2}−1‖‖L'‖ ≤ 3b` for `b ≤ 1/2`.
  - `b` for `T'` is the maximum over blocks of `‖T_i(I) − π_iT(I)‖`.
- Decoder positivity into the sum is positivity in each block, and the norm on `J` is the maximum
  over blocks.

**⟨1⟩7 (QED).**
- The insertions `Υv`, `vΥ`.
- Kadison for positive unital maps between `J` and `B(H)_sa`. I verified
  `Σ_jU_{w−t_j}c_j = S(z²) − w²` from `U_{w−t}c = U_wc − 2t w∘c + t²c`.
- The order interval `[−2t, t]` gives `3t` after polarizing at `(x±y)/2`.
- `ρ = 6η/[√(1−4η)(1+√(1−4η))] ≤ 6η` for `η ≤ 1/8`.
- The `s = 0` case.

**⟨1⟩8 (lower bound for the recipes).**
- `v` is the Schur multiplier with `d_ij ∈ {1, 1+2h}`. `‖v−I‖ ≤ 2h`, and the defect is `≤ 8h`.
- The integrand is `(1+c)ZZ* + cZ*Z`.
- The covariance formula. `γ ≥ (1+c)(1−α)`. `κ ≤ (1+2h)²(1−m/(r−1))`. The distance is
  `≥ 1/(r−1) − 5h ≥ 1/(2r)` for `r ≥ 12`.
- Scalar-state mixing: atoms `(e_j±e_l)/√2`, `t ≥ 1/(r+1)`, and the distance on `x` is `≥ t`.
- Numerics N1.

**⟨1⟩9 (linear real encoder).**
- `A_q = pBq + qBᵀp + q·diag(B)` is symmetric with `‖A_q‖ ≤ 2` for every `q`.
- For a singleton, `A_{e_j}e_j = Be_j`, and `Σ_j(Be_j)(Be_j)ᵀ = BBᵀ = x` exactly. In fact
  `A_{e_j} = ue_jᵀ + e_juᵀ − u_jE_jj` with `u = Be_j`, the real-draft lift.
- The entries are polynomials of degree `≤ 2+1+2 = 5` in the indicators. Multilinearization and
  Bernoulli(t) averaging give a polynomial in `t` of degree `≤ 5`, with `F(0) = 0`.
- `F'(0) = ΣG({j})`: the `|q|=0` term carries `G(∅) = 0`, and terms with `|q| ≥ 2` vanish at 0.
- Lagrange coefficients `|ℓ_j'(0)| = 5C(5,j)/j`, which sum to `73.92 < 75` (computed both by
  formula and directly).
- `206000s`.
- The real-block decoder: `‖A(u)‖ ≤ 3|u|`, `A(u)e = u`, `9·344s`, `‖W‖ ≤ 36`, `6300s`.
- The linear assembly constants: `≈ 3.32e6·s` for the compositions, `≈ 1.0e7·s` for the product.

**Closing remarks.**
- Retained-diagonal limit: with `B = O` and a phase `i` fixed at `j`, the column vanishes.
- Complementary-corner limit: `(1−1/r)I`, `(r−2)/(r−1)`.

**Numerics.** Scripts are in the session scratchpad,
`/tmp/claude-1000/-home-tobias-Projects-almost-idempotent-positive-maps/d7ae02f2-7fb0-4dab-b8e9-ec8dd6cb6d34/scratchpad/sums/`,
which is temporary. They contain the formulas below, so they can be rerun.

- **N1, ⟨1⟩8 exact.** Expectation over `O` from the rank-one decomposition
  `E = r⁻¹Σ_{b∈q}[(1+c)D_b pyp D_b + c·Tr(D_b pyp D_b)E_bb]`, which I derived independently of
  the draft. Expectation over `q` by full enumeration of subsets.

  | r | m | min distance | 1/(2r) | min distance/√s | bounds |
  |---|---|---|---|---|---|
  | 12 | 1–11 | 0.1135 (at m=1) | 0.0417 | 0.482 | `γ ≥ (1+c)(1−α)` and `κ ≤ (1+2h)²(1−m/(r−1))` held at every m |
  | 16 | 1–15 | 0.0803 (at m=1) | 0.0313 | 0.454 | same |
  | 20 | 1, 2, 3, 17, 18, 19 | 0.0617 (at m=1) | 0.0250 | 0.436 | same |

  The minimum distance divided by √s settles near 0.44, so the recipe error is of order √s.

  In every case `D(I)` was exactly scalar and `D(x)` exactly a multiple of `x` (residual
  `< 1e-14`).
- **N2, ⟨1⟩9 linear encoder.** Real instance `Φ = Re`, `v = (1+h)I − hC`, `s = 8h`. `C` is either
  conjugation by `diag(±1)` or by a random orthogonal matrix. The encoder was computed exactly:
  the covariance is replaced by the sum over eigenvectors of `x` and the basis directions. I
  sampled symmetries and matrix-unit inputs.

  | Instance | r | ‖D_lin−v‖ / s |
  |---|---|---|
  | `h = 1/r²` | 6–32 | 1.22–1.38, flat in r |
  | `h = 1e-3` fixed | 6, 12, 24 | 1.30, 1.35, 1.37 |

  For comparison, the rectangular recipe (2) on the same real instance, for r = 6, 10, 16
  (Monte Carlo over `q`): error/s = 4.7, 9.0, 16.5, which grows like r; error/√s ≈ 2.2–2.9.
  `D_lin` was positive on random effects.
- **N3, quaternions.** Exact enumeration over columns `e_k u`, `u ∈ Q8`, for a random `3×3`
  quaternionic `M`, gives `(MM*)_ℝ/(4r)`. Also `M_ℝM_ℝᵀ = (MM*)_ℝ` and `(M*)_ℝ = (M_ℝ)ᵀ`. Averaging
  a random real quadratic form over `Q8` gives a matrix that commutes with `R_i, R_j, R_k` and
  equals `N_ℝ` for a hermitian quaternionic `N`. All errors `< 4e-15`.
- **N4, end-to-end √ pipeline on the ⟨1⟩8 instance (complex).** Rectangular encoder with
  `m = ⌈r√s⌉`, the ⟨1⟩4 decoder in closed form `W(X) = r⁻¹Σ_e p_eD_eXD_ep_e` (here `σ_e` is exactly
  the vector state), and the normalization of ⟨1⟩6.

  | r | ‖Δ−v‖ | ‖Υ−T‖ | ‖ΥΔ−I‖ | ‖ΔΥ−Φ‖ | product error |
  |---|---|---|---|---|---|
  | 12 | 2.09√s | 0.58√s | 2.49√s | 2.49√s | 2.28√s |
  | 16 | 2.03√s | 0.59√s | 2.48√s | 2.48√s | 2.49√s |
  | 24 | 1.75√s | 0.53√s | 2.19√s | 2.19√s | 2.46√s |
  | 32 | 1.59√s | 0.49√s | 2.03√s | 2.03√s | 2.52√s |

  All are flat in r, and both legs were positive on sampled effects. The √ rate is real for
  these recipes on this family, consistent with ⟨1⟩8.

## Note (orchestrator, after promotion)
This review was written against the explore/ draft. The promoted node file (nodes/t3-repair-sums.tex) was read in full by the end-to-end audit (audit/fable.md, verdict SOUND); no second review round is needed.
