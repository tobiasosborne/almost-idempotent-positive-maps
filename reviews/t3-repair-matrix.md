# Review of t3-repair-matrix (H_r(ℝ) part) — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5. Source reviewed: `explore/repair-matrix.md` (no `nodes/t3-repair-matrix.tex`
exists yet). Plan context `plan/plan.tex` ⟨1⟩5⟨2⟩4; inputs `nodes/t3-signed-legs.tex`,
`nodes/n1-spectral.tex`, dictionary (δ-isomorphism, spectral idempotent, Kadison).

## Gaps
None. Every step of ⟨1⟩1–⟨1⟩10 is correct with the stated constants. Constants are independent of
`r`, `dim H` and `Φ`. I looked specifically for hidden dependence on `r` and found none (see Checked,
items E1–E5 and D1–D4). The remarks ⟨1⟩11 and Scope are also correct.

What the node proves, stated plainly. Take `J = H_r(ℝ)` (one real matrix factor, any `r`) and a
δ-isomorphism `v : J → (R,•)`. Set `s = η+ρ+δ ≤ 1e-8`. Then there are positive unital
`Δ : J → B(H)_sa` and `Υ : B(H)_sa → J` with `‖Δ−D₀‖ ≤ 2800√s`, `‖Υ−U₀‖_sa ≤ 25200 s`, and both
composition errors `≤ 54000√s`. The encoder has a square-root rate and the decoder a linear one. The
third factorization error (the product error) is not stated here. It follows from
`t3-product-free` (`≤ 4·54000√s`, since `H_r(ℝ)` is JC), which is itself a draft.

## Nits
1. **"[PROVED]" tags.** CLAUDE.md says a claim may be called proved only once its node is accepted.
   The opening disclaimer does not cure this. When this is promoted to `nodes/t3-repair-matrix.tex`,
   drop the tags. Do the same in any copy that reaches the summary.
2. **Hypotheses by reference.** "with the hypotheses of the question" is leftover prompt text. State
   the hypotheses: `Φ` positive unital on `B(H)` with `‖Φ²−Φ‖ ≤ η` in the full map norm; `P` the
   spectral idempotent; `v : H_r(ℝ) → (R,•)` a unital δ-isomorphism with `0 ≤ δ < 1`. Note that
   `s ≤ 1e-8` forces `η < 1/4`, so `P` exists.
3. **Dependencies.** The proof uses `‖P−Φ‖_sa ≤ ρ`, `P² = P`, `P(1) = 1` and `ρ ≤ 6η`. These are
   proved in `n1-spectral`, which is still a draft. It re-derives the content of `t3-signed-legs`
   in ⟨1⟩1. The dag row lists only `t3-signed-legs`. Add `n1-spectral` to the row and to the node
   header, and add Kadison's inequality as a dictionary input. Acceptance of this node is
   conditional on those drafts.
4. **Lamport format at promotion.** There is no QED step. Several step headers carry both the claim
   and its proof, for example ⟨1⟩4, ⟨1⟩5 and ⟨1⟩9. ⟨1⟩6 bundles two claims: the estimate on `T`
   and a general normalization lemma. The normalization lemma is reused in ⟨1⟩8 and should be its
   own numbered step. ⟨1⟩10 mixes the theorem's conclusion with a remark about large `s`.
5. **Arithmetic slack, harmless.**
   (a) In ⟨1⟩3 the costs add to `8ρ + 312s + 15δ ≤ 327s`, not 335s.
   (b) In ⟨1⟩5 the bound `‖a_u‖ ≤ 3|u|` holds, but the sharp constant is `2/√3 ≈ 1.155`. Write
   `u = ce + w` with `w ⊥ e`. Then `a_u` is the 2×2 matrix `[[c,|w|],[|w|,0]]`.
   (c) In ⟨1⟩10 the bound is `2800√s + 2·25200 s + ρ ≤ 53201√s`, using `s ≤ √s`. Say that this
   is where 54000 comes from.
6. **⟨1⟩7: p ≠ 0.** Add one clause: `m ≤ r√s + 1 ≤ 2r√s < r`, so `p ≠ 0` and `α ≤ 2√s`. This uses
   `1/r ≤ √s`.
7. **⟨1⟩10, large-s remark.** The claim that scalar-state legs give errors at most 2 covers only the
   two composition errors. The distances to `D₀` and `U₀` are undefined there once `η ≥ 1/4`. The
   remark needs `54000√s ≥ 2`, which holds because `s > 1e-8` gives `54000√s > 5.4`. Say both.
8. **⟨1⟩4.** Name the duality being used: the dual of `B(H)_sa` is the hermitian trace class with
   the trace norm. That is what gives `‖fU₀‖_sa = ‖Y‖₁`.
9. **⟨1⟩11 lives on `H_r(ℂ)`.** The same example works verbatim on `H_r(ℝ)` with `H = ℂ^r` and
   `Φ = P = Re` (the cyclic shift is a real permutation). That version speaks directly to this
   node's family. Its last sentence, "obstructs the scalar-state recipe only", is accurate. The
   single-vector decoder of ⟨1⟩5 repairs exactly this example at linear cost (numerics D4 below).
10. **Name `σ`'s dependence.** `σ` depends on the chosen coordinate vector `e`. The decoder is
    therefore not canonical, which is fine. Say "any fixed `e`" in the statement of ⟨1⟩4–⟨1⟩6 so
    that later direct-sum assembly knows the choice is free.

## Checked
Analytic, step by step:

- **⟨1⟩1.** `(1+ρ)/(1−δ) ≤ 1+2s` holds for `δ ≤ 1/2`, using `ρ+δ ≤ s`. `U₀v = I` and `vU₀ = P`
  hold because `P` fixes `R`.
- **⟨1⟩2.** Steps ⟨2⟩1–⟨2⟩3 all hold:
  - `0 ≤ G(a) ≤ I` and `‖ΦG(a)‖ ≤ η+2ρ`.
  - `‖h(a,a)+G(a)‖ ≤ 3ρ`. The identity behind it is `h+G = (a²−Φ(a)²) − (P−Φ)(a²)`.
  - `N` is a seminorm: it is a supremum of the semi-inner-product seminorms `λΦ(z∘w)`.
  - `N(G) ≤ √(2s)`, because `G² ≤ G`. Also `N(z) ≤ ‖z‖`. Polarization works because `h` is
    symmetric bilinear and `(a±b)/2` are range contractions.
  - `K` is positive semidefinite by Kadison under the positive functional `λΦ`, so Cauchy–Schwarz
    applies.
  - `K(h,h) ≤ ‖Φ²(h²)‖ ≤ ‖Φ(h²)‖`, by contractivity on positives.
  - `Ph = 0` and `‖h‖ ≤ 2+ρ ≤ 3`, so `‖Φh‖ ≤ 3ρ`. Also `‖P−Φ²‖_sa ≤ ρ+η`.
  - Total: `6ρ + 3η + 4s + 6√(2s)ρ ≤ 13s` when `√(2s) ≤ 1/2`.
- **⟨1⟩3.** `ABA = 2A∘(A∘B) − B∘A²` (expanded by hand).
  - Replacing `Φ` by `P` costs `8ρ`.
  - Inserting `P` on the inner products costs `2·8·13s + 8·13s`, by scaling `h` bilinearly to
    `A/2` and `B/2`.
  - Each nested term is within `(1+ρ)(1+δ)δ + δ` of `v(d∘(f∘g))`. The weights 2 and 1 recombine
    to `v(aba)`.
- **⟨1⟩4.** `Tr Y = 1` and `Tr Y₋ = (‖Y‖₁−1)/2 ≤ s`. `σ = Y₊/Tr Y₊` satisfies `‖σ−Y‖₁ = 2 Tr Y₋`.
- **⟨1⟩5, decoder positivity.**
  - For `X ≥ 0`, `v(a_u) X v(a_u) ≥ 0` because `v(a_u)` is hermitian. So `Φ(·) ≥ 0`,
    `σ(·) ≥ 0`, and the real quadratic form `u ↦ uᵗW(X)u` is nonnegative for every `u ∈ ℝ^r`.
    Hence `W(X) ∈ H_r(ℝ)₊` for every positive input, with no restriction on `X`.
  - `W(X)` is real symmetric by polarization of a real quadratic form.
  - `a_u e = u` and `eᵗa_u y a_u e = uᵗyu`.
  - `‖W‖ ≤ 36`. `‖Wv−I‖ ≤ 9·340s + 2s·2·9 = 3096s`, using (1) with `‖a_u‖ ≤ 3|u|`, uniformly
    in `r`.
- **⟨1⟩6.**
  - `WP − U₀ = (Wv−I)U₀`, because `P = vU₀`.
  - Normalization `L' = g^{-1/2}Lg^{-1/2}` with `‖L−L'‖ ≤ (‖g^{1/2}‖+1)‖g^{1/2}−1‖ ≤ 3b`. The
    estimate uses `|√λ−1| ≤ |λ−1|`. `g^{-1/2}` is real symmetric, so `Υ` stays `H_r(ℝ)`-valued.
  - `‖Υ−U₀‖ ≤ 3·6300s + 6300s = 25200s`.
- **⟨1⟩7, encoder averaging measure.** Item E1 below.
- **⟨1⟩8.**
  - `qz = 0` and `zq = z`, so `aqa = zzᵗ` and `‖a‖ = ‖z‖ ≤ 1`.
  - The integrand is within `340s + δ(1+δ)²/2 ≤ 342s` of `v(zzᵗ)`, pointwise in `(q,O)`.
  - `E_q(pxp) = x − 2αx + E_q(qxq)` and `‖E_q qxq‖ ≤ α`.
  - So `‖L−v‖ ≤ 684s/α + 6α ≤ 696√s`, using `α ∈ [√s, 2√s]`. Normalizing gives
    `4·696 = 2784 ≤ 2800`.
- **⟨1⟩9.**
  - For `x ≥ 0`, `v(x) ≥ −(δ/2)‖x‖`, from `‖v(2x/‖x‖−1)‖ ≤ 1+δ`.
  - `r·τ(x) = tr x ≥ ‖x‖`.
  - `‖Δ−v‖ ≤ (2+δ)rδ/2 ≤ (1+δ/2)√s`, since `rδ < δ/√s ≤ √s`.
  - The `s = 0` case: norm-one unital maps are positive.
- **⟨1⟩10.**
  - `ΥΔ − I = Υ(Δ−v) + (Υ−U₀)v`.
  - `ΔΥ − Φ = (Δ−v)Υ + v(Υ−U₀) + (P−Φ)`.
  - Positive unital maps are contractive on self-adjoint elements.

**Hidden dependence on `r`.** Adversarial pass, encoder:

- **E1.** `O` is uniform over the hyperoctahedral group: a permutation times independent signs.
  Either convention, signs on rows or on columns, gives `E O_{bj}O_{dl} = δ_{bd}δ_{jl}/r` exactly.
  Hence `E_O[z_{ij}z_{kl}] = (pxp)_{ik}q_{jl}/r`, `E_O zzᵗ = (m/r)·pxp = α·pxp`, and
  `E_q q = αI`. No concentration and no `r`-dependent tail enters. Every average is exact.
- **E2.** `r` enters only through `α = m/r`. The encoder error is `342s/α` from the
  sandwich-transfer step plus `3(1+δ)α` from compressing by `p`. Choosing `α ∈ [√s, 2√s]` is
  possible exactly when `r ≥ 1/√s`. For smaller `r`, ⟨1⟩9 pays `rδ ≤ √s`. Both branches are
  `O(√s)` with absolute constants.
- **E3.** The pointwise error bound (1) holds for every `(q,O)` with constants that do not involve
  `r`. It depends only on `‖a‖ ≤ 1`, `‖q‖ = 1`, `Φ` and `v`.
- **E4.** Linearity, ⟨1⟩7⟨2⟩1: the integrand is a quadratic polynomial in `z`. `M_q = v(q)+δ/2`
  does not depend on `O`. So the `O`-average depends only on the second moments, which are linear
  in `x`. The extension agrees with (2) on effects, and positivity extends to the cone by
  homogeneity.
- **E5.** Positivity: `v(q) ≥ −δ/2`, from `‖v(2q−1)‖ ≤ 1+δ`, so every summand
  `Φ(v(a)(v(q)+δ/2)v(a))` is positive.

Decoder:

- **D1.** One fixed vector state `f = eᵗ·e`. The lift `a_u` has norm `≤ 3|u|`, uniformly in `r`.
- **D2.** The `σ`-correction costs `2s` and does not depend on `r`.
- **D3.** Positivity holds for every positive input (see ⟨1⟩5 above).

**Mixing-threshold example ⟨1⟩11.**

- The geometric series for `v = U⁻¹` has positive weights summing to 1, so `v` is positive, unital
  and contractive.
- `‖v−I‖ ≤ 2h`, the lower bound is `1/(1+2h)`, and the multiplicativity defect is `≤ 6h`.
- `U(p_i)` has entry `−h` at `i+1` (needs `r ≥ 2`).
- Some atom has `τ(p_i) ≤ 1/r`. This forces `t ≥ h/(τ(p_i)+h) ≥ rh/(1+rh)`, and forces `c ≥ r` for
  domination.
- Sharpness: at `t = rh/(1+rh)` the normalized trace works, since
  `−h/(1+rh) + (rh/(1+rh))(1/r) = 0`.
- Effect bound: `U(x) ≥ −h` on effects.
- Thresholds at `h = 1/64` and `r = 4, 16, 64, 256`: 0.058824, 0.2, 0.5, 0.8. These are correct.
  I re-ran `scratch/repair-matrix/check.py` and reproduced them, together with the encoder identity
  errors 6.8e-15 and 4.3e-15.

**Scope paragraph.** No hermitian `a` has `a e = ie`, since `⟨e, ae⟩` would be `i`. Correct.

Numerics (my script, kept in the session scratchpad: `rm_check2.py`). Setup: `H = ℂ^r`,
`P₀(X) = (X+Xᵀ)/2`, a positive unital idempotent with range `H_r(ℝ)`, and
`Φ = (1−t)P₀ + t·(tr/r)·1`. I checked numerically, through the dictionary's series formula, that
the spectral idempotent of `Φ` equals `P₀`. Bounds used: `η ≤ 2t(1−t)`, `ρ = ρ(η)`, and `δ` from
an explicit upper bound. All norms of maps are lower bounds from 100–300 sampled extreme points
(symmetries).

- **N1 (identity (1)).** Non-positive `v = I + ε·tr(·K)·M` with `N(1) = 0`, `t = ε = 1e-3`,
  `s = 0.0153`, `r = 3,4,5,6,8`. The sampled ratio `‖Φ(v(a)v(b)v(a)) − v(aba)‖/s` is at most
  0.35, against the claimed 340.
- **N2 (decoder, same `v`).** `‖Wv−I‖/s ≤ 0.21` (claim 3096). `‖Υ−U₀‖/s ≤ 0.18` (claim 25200).
  `Υ(1) = I` to 1e-15. The smallest eigenvalue of `Υ` on random rank-one inputs and diagonal atoms
  is `≥ 1.2e-4`, while `U₀` has smallest eigenvalue `−1.2e-3`. This confirms that `U₀` is not
  positive and the repaired decoder is.
- **N3 (encoder, same `v`).**
  - The linear covariance formula for `L` matches the full enumeration over all rank-`m` subsets
    and all 384 signed permutations, at `r = 4` and `m = 1,2,3`, to 3e-15.
  - For `r = 4,5,6` and every `1 ≤ m < r`: `α·‖L(x) − v(E_q pxp)‖/s ≤ 0.11` on random effects
    (claim 342). The smallest eigenvalue of `L` on random rank-one inputs and diagonal atoms is
    `≥ 1.5e-4 > 0`. `‖L−v‖` stays below `684s/α + 6α`.
  - Here `α ≥ 1/r` is large, so `‖L−v‖ ≈ 0.4–1.1`. That is expected and consistent with the bound.
    The `√s` regime needs `r ≥ 1/√s`, which is out of reach for exact enumeration.
- **N4 (cyclic family, `v = U⁻¹` positive, `U₀ = U` not positive).** `h = 1e-3`, `s = 6h`,
  `r = 2,3,4,6,8,12,16`.
  - `Tr Y₋/s = 1/6`, so the state correction is genuinely active.
  - `‖Wv−I‖/s ∈ [0.66, 0.85]` and `‖Υ−U₀‖/s ∈ [0.32, 0.38]`, flat in `r` (0.78 and 0.32 at
    `r = 16`). The scalar-mixing
    threshold for the same instance grows like `rh/(1+rh)`.
  - The smallest eigenvalue of `Υ` on rank-one inputs is `≥ −3e-16` (round-off). `U₀` has `−h`.
  - So the single-vector decoder repairs, at linear cost uniform in `r`, exactly the instance on
    which the scalar-state recipe needs cost `~rh`.


## Note (orchestrator, after promotion)
This review read the markdown draft explore/repair-matrix.md. The promoted node file (nodes/t3-repair-matrix.tex) was read by the end-to-end audit of the N3 chain (audit/fable.md, verdict SOUND); no second review round is needed.
