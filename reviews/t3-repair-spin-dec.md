# Review of t3-repair-spin-dec — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5. Reviewed text: `explore/repair-spin-decoder.md` (markdown draft, not yet a
`nodes/` file). Read with: `dictionary.tex`, `nodes/n1-spectral.tex`, `nodes/t3-signed-legs.tex`,
`nodes/t3-repair-spin-enc.tex`, `nodes/s-spin.tex`, `plan/plan.tex` ⟨1⟩5⟨2⟩4.

## Gaps
None. I checked every step of the main statement (⟨1⟩1–⟨1⟩5) and of the side claim (⟨1⟩6–⟨1⟩7) by
hand and numerically. They are correct with the stated constants. No step sums over a basis of
`ℝ^m`. Every estimate is a supremum over a unit vector `u`, against one density `ρ` that does not
depend on `u`, so no factor of `√m` or `m` appears anywhere. Details are under "Checked".

The verdict applies to the mathematics. The nits below must be dealt with when the text is moved into
`nodes/t3-repair-spin-dec.tex`. Nit 1 is mandatory under CLAUDE.md.

## Nits
1. **"[PROVED]" tags (every step) break the project's one hard rule.** CLAUDE.md: "Never write that
   something is proved unless its node is `accepted`." Drop the tags in the node file. Also rewrite
   the last sentence of ⟨1⟩5 ("The proposed factorization theorem therefore has a complete draft proof
   for a single spin factor"). The node proves the factorization for `Φ` **given** a δ-isomorphism
   `v : S_m → R`, that is, conditional on the structure theorem N2 supplying one. It covers only
   `J = S_m`, a single spin factor, not a summand of a direct sum. The construction uses that the
   encoder has the form `a·1 + B(x)` and that the scalar part of `T` has trace-one density
   (`T(1) = (1,0)`). For a summand of `J = S_m ⊕ J'` the block unit maps to a non-trivial
   δ-idempotent, not to `1`. Then neither fact holds, and the endpoint estimates and the
   normalisation of `ρ` would have to be redone for the block.
2. **Dependencies.** The proof uses `n1-spectral` (P is a unital idempotent preserving hermitian
   operators, `R = P(B(H)_sa)`, and `r ≤ 4η` for `η ≤ 1/16`). It uses `t3-repair-spin-enc` (Δ is
   positive and unital, `B(u)` is a contraction, `‖Δ − v‖ ≤ δ`) and `t3-signed-legs` (`T = U_0`,
   `‖T‖ ≤ (1+r)/(1−δ)`). The `dag.md` row lists only `t3-signed-legs`. Add the other two, and note
   that `n1-spectral` is still a draft, so acceptance here is conditional on it.
3. **Hypotheses actually used. Worth stating.** Of `v` the proof uses only these facts: unital,
   bijective onto `R`, `‖v(0,u)‖ ≤ 1+δ` for unit `u`, and `‖v^{-1}‖ ≤ 1/(1−δ)`. It never uses the
   product inequality. Of `Φ` it uses positivity, unitality and `‖P − Φ‖_sa ≤ r`. Saying so makes the
   node reusable after a reset step, where the multiplicativity defect is uncontrolled.
4. **⟨1⟩1 is a heading without a precise claim.** It bundles the setup (`T`, `r`, `h`, the
   contraction property of `B(u)`, positivity of Δ) with the endpoint estimates. Split it:
   ⟨1⟩1 = setup facts, including `‖T‖ ≤ 1+h` from `‖P‖_sa ≤ 1+r` and `‖v^{-1}‖ ≤ (1−δ)^{-1}`, citing
   `t3-signed-legs` ⟨1⟩2. ⟨1⟩2 = the precise claim: for every unit `u`, the densities `ρ, σ_±` satisfy
   `‖μ − ρ‖_1 ≤ 2h`, `Tr σ_±(I ∓ B) ≤ e` and `|Tr ρB| ≤ h`.
5. **Small missing justifications. Each is a clause.**
   (a) ⟨1⟩1⟨2⟩1: "density" should mean the unique hermitian `Y` with `f(X) = Tr YX` on `B(H)_sa`.
   `‖Y‖_1 ≤ 1+h` uses that `(a,x) ↦ a ± ⟨u,x⟩` has norm 1 for the spin norm `|a|+|x|`. Say both.
   (b) ⟨1⟩2⟨2⟩3: give the convention `sign(0) = 0`. The inequality `‖√S − √T'‖_2² ≤ ‖S − T'‖_1` is the
   Powers–Størmer inequality. The self-contained proof given is correct; a citation is optional.
   (c) ⟨1⟩3: say that `β(X) ∈ ℝ^m` is defined by `β_i(X) = Tr √ρ B(e_i) √ρ X`, which is real for
   hermitian `X` and linear in the direction because `B` is linear. Positivity then reads
   `|β(X)| = sup_{|u|=1} Tr(B(u) √ρX√ρ) ≤ Tr √ρX√ρ = α(X)`.
   (d) ⟨1⟩4: `‖ΔL − I‖ ≤ 2` and `‖Δ‖ = ‖L‖ = 1` (positive unital maps between order-unit spaces) are
   used silently. State them.
   (e) ⟨1⟩5: write the arithmetic out. It is `ε ≤ (2304/31)η + (762/31)δ`,
   `r + ε ≤ (2428/31)η + (762/31)δ ≤ 79(η+δ)`, `(1+δ)(1+h) ≤ (33/32)(36/31) < 1.2`, and
   `2r + 1.2ε ≤ 97.2η + 29.5δ ≤ 102(η+δ)`. I confirmed all four, so 79 and 102 have slack.
6. **Side claim ⟨1⟩6–⟨1⟩7 belongs in a remark,** outside the proof chain. The main statement does not
   use it. Two clarity points.
   (a) ⟨1⟩7⟨2⟩3 "The constant germs also select these values on generalized eigenvectors" is terse.
   Say instead: `P = g(Φ)` with `g` holomorphic on `{|4(z−z²)| < 1}`, equal to `0` for `Re z < 1/2` and
   to `1` for `Re z > 1/2` (the principal square root of `(2z−1)²`). So `P` is the Riesz projection
   onto the generalized eigenspaces of the eigenvalues `1` and `λ`. By ⟨2⟩2 these eigenspaces are the
   constant block coefficients.
   (b) Say plainly what the example costs. At `η ≤ 1/32` the effect with ratio `> M` has
   `a_X = p^n/2` with `n ≳ 384·ln M`, astronomically small. The example rules out a relative bound
   `|b_X| ≤ C·a_X` for `U_0Φ`, and hence any repair that only rescales its vector part. It is
   consistent with the additive bound ⟨1⟩6, `|b_X| ≤ a_X + (h/2)‖X‖`.
7. **Plan and dag text to update when this is accepted. For the orchestrator.**
   (a) `plan.tex` ⟨1⟩5⟨2⟩4 says "A repair that ignores Φ must cost ≥ √h". The decoder `L` here uses
   `Φ` only through `T = v^{-1}P` and `‖T‖ ≤ 1+h`. It escapes the `√h` obstruction of
   `t3-repair-spin-enc` Remark 2 because of the structure `T B(u) = (0,u)/(1+δ)` with contractions
   `B(u)`, which that example lacks. There `TB(e_j) = (0,e_j)/(1+δ)` forces the diagonal of `B(e_j)`
   to have `x_{j+} − x_{j−} = m/(1+δ)`, so `‖B(e_j)‖ ≥ m/(2(1+δ))`.
   Rephrase the plan as "a repair using only `‖T‖ − 1` must cost ≥ √h".
   (b) In the spin case `L` is the Petz-type map of the plan with `W = ρ`. In the trace pairing
   `Δ*(√ρX√ρ) = (α(X), β(X))` and `σ = Δ*(ρ) = (1, b)`. The affine correction `(β − bα)/(1+|b|)`
   replaces `U_{σ^{-1/2}}`. The open Gram bound of `t3-repair-petz` for spin ranges is therefore
   proved here by ⟨1⟩2, at linear rate, for this `W`: the normalized positive part of the scalar
   density of `U_0`, not an invariant state of `Φ`. The `t3-repair-petz` row should say so.

## Checked
**Hand check, step by step.**
- ⟨1⟩1: `T1 = (1,0)`, `Tv = I`, `‖T‖ ≤ (1+r)/(1−δ) = 1+h`. `B(u)` is a hermitian contraction for
  every unit `u` by the upper norm bound applied to `(0,u)`, whose spin norm is `|u|`. Hence Δ is
  positive and `‖Δ − v‖ ≤ δ/(1+δ)·|x| ≤ δ`.
- ⟨1⟩1⟨2⟩1: `Tr Y = 1` and `‖Y‖_1 ≤ 1+h` for `Y ∈ {A, A_±}`. So `Tr Y_- ≤ h/2`, and
  `‖Ŷ − Y‖_1 = (Tr Y_+ − 1) + Tr Y_- = 2 Tr Y_- ≤ h`.
- ⟨1⟩1⟨2⟩2: `(A_+ + A_-)/2 = A` gives `‖μ − ρ‖_1 ≤ 2h`. `TB(u) = (0,u)/(1+δ)` because `P` fixes
  `R`. So `Tr A_±B = ±1/(1+δ)` and `Tr AB = 0`, which give `Tr σ_±(I ∓ B) ≤ δ/(1+δ) + h ≤ e` and
  `|Tr ρB| ≤ h`.
- ⟨1⟩2⟨2⟩1: `FF* = μ` and `‖BF − FJ‖_2² = ½Σ_± Tr σ_±(B ∓ I)²`. The scalar inequalities
  `(1∓s)² ≤ 2(1∓s)` and `1 − s² ≤ 2(1∓s)` on `[−1,1]` give the bounds `2e`.
- ⟨1⟩2⟨2⟩2: in an eigenbasis of `Z`, `[W,|Z|]_{ij} = W_{ij}(|z_j| − |z_i|)`. `|Z| = diag(√μ, |F|)`.
  The off-diagonal blocks of `[W,Z]` are `BF − FJ` and `−(BF − FJ)*`. So `‖[B,√μ]‖_2² ≤ 4e`.
- ⟨1⟩2⟨2⟩3: `S − T' = CG + GD`; cyclicity and `[sign G, G] = 0` give `Tr|G|(C+D)`. Diagonal
  domination `(C+D)_{ii} ≥ |C_{ii} − D_{ii}| = |g_i|` holds in an eigenbasis of `G`. This gives
  `‖[B,√ρ]‖_2 ≤ 2√e + 2√(2h)` and `Tr ρ(I − B²) ≤ 2e + 2h`.
- ⟨1⟩2⟨2⟩4: the identity `1 − Tr √ρB√ρB = Tr ρ(I−B²) + ½‖[B,√ρ]‖_2²` (expand `−Tr[B,√ρ]²`). The
  bound `2e + 2h + 4e + 8h = 6e + 10h`. The upper bound 1 follows from the same identity.
- ⟨1⟩3: positivity of `L` holds on the whole positive cone, uniformly in `m`, since
  `−ρ ≤ √ρB(u)√ρ ≤ ρ` and `X ≥ 0` give `|⟨u,β(X)⟩| ≤ Tr ρX`, followed by the triangle inequality
  with `|b|`. `L(1) = (1,0)` and `|b| = sup_u Tr ρB(u) ≤ h`. `K` is real symmetric by cyclicity.
  `⟨u,Ku⟩ ∈ [1−d, 1]` for **every** unit `u` gives `spec K ⊂ [1−d, 1]` directly; there is no union
  bound and no dimension factor. The vector error `(K − I − bbᵀ − |b|I)x/(1+|b|)` has norm at most
  `(d + |b|)|x|`, and the scalar error is `⟨b,x⟩`. Hence `‖LΔ − I‖ ≤ d + 2h = 6δ + 18h`.
- ⟨1⟩4: `ΥΔ − I = L(Φ−P)Δ + (LΔ − I)` gives `r + ε`. Also
  `ΔΥ − Φ = (ΔL − I)(Φ − P) + Δ(LΔ − I)Δ^{-1}P` with `Δ^{-1}P = diag(1, (1+δ)I)T`, giving
  `2r + (1+δ)(1+h)ε`. The remark `Υ − T = L(Φ − P) + (Lv − I)T` holds with
  `‖Lv − I‖ ≤ δ + ε`. `Υ = LΦ` is positive and unital as a composition.
- ⟨1⟩5: constants as in nit 5(e). `r ≤ 4η` is `n1-spectral` ⟨1⟩2 (η ≤ 1/16 ⊇ η ≤ 1/32).
- ⟨1⟩6: `TΦ` is unital of norm `≤ 1+h`. Testing `2X − I` against `(a,x) ↦ a + ⟨u,x⟩` gives
  `a_X − |b_X| ≥ −h/2` for effects of norm 1.
- ⟨1⟩7: positivity and unitality of `Φ` and `E`. `‖Φ − E‖ ≤ 2p(1−p) + 2p ≤ 4p` and
  `‖Φ² − Φ‖ ≤ 3‖Φ − E‖ ≤ 12p = η`. The coefficient actions `Q_p` and `λQ_{p/λ}`, using
  `(1−p)c/λ = 1 − p/λ`. `Q_s^n` is the projection onto constants (the coupling argument), with
  `Q_s^n 1_{{n}} = s^n`. `R` is the constant blocks, `δ = 0`, and `|b_X|/a_X = λ^{1−n}`.

**Numerics** (python3/numpy/scipy; scripts in the reviewer's scratchpad, not committed). `P` was
computed from the dictionary formula as a matrix function on the real superoperator, or exactly as
`D(UD)^{-1}U` for maps of that form. `h_T := ‖T‖ − 1` was computed as a *lower* estimate by
ascent over `u` of `‖sA + Σu_iV_i‖_1`. This makes the checks below stricter than the proof requires,
since every right-hand side increases with `h`.
- **s-spin compression maps** (`nodes/s-spin.tex`, k = 2, 3, 4, so m = 4, 6, 8 and n = 3, 7, 15),
  with `v = D` and also with random unital perturbations `v = D∘(I+N)`. The range of `v` is the range
  of `P` to 1e-15. `Tr A_- = 0`, `|b| ≤ 1e-14`, `spec K ⊂ [1−d, 1]`, and
  `‖LΔ − I‖/ε ≤ 0.14`. The worst positivity violation of `L` was ≤ 3e-16 (round-off). In this
  family `h = 1/(n−1)` is not small, so the bounds hold but are not stringent.
- **Non-tracial family, small h, m up to 14.** `D` an exact Clifford representation on
  `ℂ^{2^⌈m/2⌉}`. `U(X) = (Tr ωX, (Tr √ωG_i√ωX − g_i Tr ωX)/(1+|g|))` with `ω = e^{tW}/Tr` far from
  tracial in shape, `t ∈ {0.01, 0.05}`, `Φ = DU`, and `v = D∘(I+N)` with `‖N‖ = t/5`. Here δ is the
  rigorous upper bound `|N_{0·}| + ‖I+N'‖ − 1 ≥ sup_u ‖v(0,u)‖ − 1`, valid for an exact Clifford
  representation since `‖aI + G(y)‖ = |a| + |y|`. Runs: m ∈ {3, 5, 8, 11, 12, 13, 14}, N up to 128,
  `h_T` between 7e-4 and 7e-3. Worst ratios: `(1 − λ_min(K))/d ≤ 0.26` and
  `‖LΔ − I‖/ε ≤ 0.24`, with no growth in m. `‖ΥΔ − I‖ ≤ 0.033 · 79(η+δ)`, using `η ≤ 2‖UD − I‖`.
  Positivity of `L`: `max_u λ_max(density of ⟨u, L_vec⟩ − density of L_scal) ≤ −6e-6`, i.e. strictly
  inside the cone. An earlier run that *estimated* δ by ascent (a lower estimate) showed a violation
  of 2.5e-5. That came from the underestimated δ making `B(u)` slightly non-contractive; it disappeared
  with the rigorous δ. This confirms that the contraction property of `B(u)` is exactly what
  positivity uses.
- **Same family with a non-CP perturbation, m ≤ 8 (full superoperator, P from the dictionary
  formula).** `Φ = (1 − t/4)DU + (t/4)Ψ`, with Ψ the transpose of a random unital channel (positive,
  not CP), `t ∈ {0.02, 0.08}`, and `v = P∘D∘(I+N)`. Worst ratios: `‖LΔ − I‖/ε ≤ 0.19` and
  `(1 − λ_min K)/d ≤ 0.20`, with positivity violation `≤ −7.6e-6`.
- **Rank-deficient invariant state, m ≤ 6.** `H = ℂ^{2^k} ⊗ ℂ²`, `ω = I/2^k ⊗ |0⟩⟨0|`, with
  `Φ = (1−s)DU + sΨ`, Ψ random UCP or non-CP, `s ∈ {0.005, 0.02}`. Worst ratios:
  `‖LΔ − I‖/ε ≤ 0.14` and `(1 − λ_min K)/d ≤ 0.15`, with positivity violation `≤ −8e-8`.
- **Observation.** In every *map-derived* test above, `A ≥ 0` exactly and `b = 0`. Here is why. For
  `Φ = DU` with `U` positive, the scalar density of `T` is `ω − Σc_iF_i` with `|c|` small, and
  `ω ± F_u ≥ 0` forces this to be positive. The normalisation branch (`Ŷ ≠ Y`, `b ≠ 0`) was
  therefore exercised by a **synthetic** test of the core ⟨1⟩1–⟨1⟩3. There
  `T = U_0 + E` with `E(1) = 0` and `ED = 0`, and `E` is built from densities on the off-diagonal
  and `|1⟩⟨1|` blocks off the support of `ω`. The scalar row was coupled to `G_1 ⊗ σ_x`, so that
  `A` has a genuine negative part. m ∈ {2, 3, 5, 8, 10}, N up to 64, `κ ∈ {0.002, 0.01, 0.03}`, three
  draws each. Results: `Tr A_- ≤ 0.40·(h/2)`, `|b| ≤ 0.066·h` (nonzero, up to 2e-3),
  `(1 − λ_min K)/d ≤ 0.014`, `‖LΔ − I‖/ε ≤ 0.015`, and positivity of `L` exact to 3e-16.
- **Not checked numerically:** `‖ΔΥ − Φ‖_sa`. It is a non-convex supremum over the hermitian unit
  ball. Its bound in ⟨1⟩4 is two lines of algebra, which I checked by hand.
- **Side example ⟨1⟩7** for `(n,p) ∈ {(3,.1), (5,.05), (6,.2), (4,.3)}`, on the full `B(H)_sa`
  (`N = 2(n+1)`). `rank P = 4`, and the range of `P` is exactly the constant blocks (`‖Pv − v‖ ≤ 1e-14`).
  `a_X = p^n/2` and `|b_X| = λ(p/λ)^n/2` agree to all printed digits, and the ratio equals
  `λ^{1−n}` (1.2076, 1.2149, 2.3911, 2.0282). The additive bound ⟨1⟩6 holds. The main decoder on
  these maps gives `L = ` the π-weighted block average, `LΔ = I` exactly, and
  `‖ΥΔ − I‖ = 1 − λ = p(1−p)`.

