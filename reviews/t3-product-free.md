# Review of t3-product-free — round 1
Verdict: ACCEPT

## Gaps
None.

## Nits
1. **HOS 3.3.6 is stated in the unitization.** HOS always adjoins a new unit (§3.3.1:
   `Ã = A ⊕ ℝ`, even if `A` is already unital) and proves `{aba} ≥ 0` for `a, b ∈ Ã`, `b ∈ Ã₊`. In
   step ⟨2⟩1, `b−λᵢ1` and `Fᵢ` lie in `B`, so `U_{b−λᵢ1}Fᵢ ∈ Ã₊ ∩ B = B₊` by HOS 3.3.3. Add this
   half-sentence, and add 3.3.3 (positive elements are exactly the squares, `A₊ = Ã₊ ∩ A`) to the
   header. 3.3.3 is also what makes `fᵢ(a) = (fᵢ^{1/2}(a))²` positive in step ⟨2⟩2.
2. **Closedness of the cone.** Step ⟨2⟩2 says "The cone is closed". Cite HOS 3.3.5, or 3.3.10 together
   with the dictionary's definition of an order-unit space, which has a closed cone.
3. **Spectrum inside the subdivided interval.** Step ⟨2⟩2 needs `Sp a ⊆ [−‖a‖, ‖a‖]`, which holds
   because the functional calculus (HOS 3.2.4) is isometric. Also, `C(a)` is a JB-algebra in the given
   norm because it is a closed subalgebra (HOS 3.2.3), so the hypothesis of HOS 3.2.4 holds. One clause
   would make this explicit.
4. **Notation.** The product on `J` is written `x∘y` and its unit `e`. The dictionary reserves `∘` for
   `B(H)` and writes the JB-product as juxtaposition. In step ⟨2⟩1 the unit of `B` is written `1`.
   This is harmless, but unify it with the dictionary (the same applies to the `dag.md` row and
   `t3-signed-legs`).
5. **The dag row should be updated.** `dag.md` says "J JC … ≤ 4t". The node proves more: `J` any
   unital JB-algebra, exceptional ones included, with constant `3t`. The row (and plan ⟨1⟩5⟨2⟩3)
   should state the stronger form once accepted, so that downstream nodes can cite `3t` and the JB
   generality.
6. **Uniform interpolation error.** "converges to `s²` uniformly" could state the explicit bound
   `0 ≤ Σλᵢ²fᵢ(s) − s² ≤ h²/4`, which makes the limit argument one line:
   `S(a²) ≥ (Sa)² − (h²/4)·1` for every `h`, and the cone is closed.

## Checked
- **Statement against `dag.md` and `plan/plan.tex` ⟨1⟩5⟨2⟩3.** The statement is stronger than both:
  `J` is a JB-algebra rather than a JC-algebra, and the constant is `3t ≤ 4t`. There is no weakening.
  The proof never uses speciality: the only Jordan facts it uses (HOS 3.2.3/3.2.4, 3.3.3, 3.3.5,
  3.3.6, 3.3.10) hold for all JB-algebras, so "including exceptional" is justified.
- **HOS citations, read in `refs/hos/joa-m.md` (the extraction of `refs/hos/hos-book.pdf`).**
  3.2.4 (spectral theorem: `C(a) ≅ C(Sp a)` isometrically when `C(a)` is a JB-algebra); 3.3.6
  (`b ≥ 0 ⇒ {aba} ≥ 0`, for `a, b` in the unitization); 3.3.10 (a unital JB-algebra is a complete
  order-unit space with order unit `1` and the given norm as order norm). I also checked HOS (2.21),
  `{aba} = 2a∘(a∘b) − a²∘b`, and 3.2.7, `U_a b = {aba}`. These agree with the dictionary's
  `U_x = 2L_x² − L_{x²}`. Every citation says what the node uses it for, subject to Nit 1.
- **Step ⟨2⟩1 (the U-operator identity).** I expanded `U_{b−λ1} = 2(L_b−λ)² − L_{b²−2λb+λ²1}` and
  got `U_b − 2λL_b + λ²I`. Summing at `Fᵢ` with `ΣFᵢ = 1` and `ΣλᵢFᵢ = b` gives
  `U_b1 − 2L_b b + Σλᵢ²Fᵢ = b² − 2b² + Σλᵢ²Fᵢ`, using `U_b1 = b²`. Correct. Numerically, in the spin
  factor `S₆` (a JB-algebra that is not a C*-algebra), over 20 000 random instances with 2–5 positive
  `Fᵢ` normalised to sum to `e`: the identity holds to `6·10⁻¹⁵`, and every `U_{b−λᵢe}Fᵢ` lies in the
  cone `a ≥ |v|` (minimum margin ≥ 0 up to rounding).
- **Step ⟨2⟩2 (Kadison's inequality for positive unital maps between unital JB-algebras).** The hat
  functions `fᵢ` are ≥ 0, sum to 1 and reproduce `s` exactly, so `Σfᵢ(a) = 1` and `Σλᵢfᵢ(a) = a`.
  `fᵢ(a)` is a square, hence positive. `Fᵢ = S(fᵢ(a)) ≥ 0`, `ΣFᵢ = 1` and `ΣλᵢFᵢ = Sa`. The
  interpolant of the convex `s²` satisfies `0 ≤ g_h − s² ≤ h²/4`. The calculus is isometric and `S` is
  contractive (positive unital maps send `[−‖x‖1, ‖x‖1]` into the same interval, and the norm is the
  order norm, HOS 3.3.10), so `‖S(g_h(a)) − S(a²)‖ ≤ h²/4`. The cone is closed. The argument is
  correct and does not need finite dimension. Applying it to `Υ` (target `J`, possibly exceptional) is
  the case that needs 3.3.6. For `Δ` (target `B(H)_sa`) the positivity of `U_x y = xyx` is
  elementary.
- **Step ⟨1⟩2.** `(Tz)² = (Υ(Δz))² ≤ Υ((Δz)²)` (Kadison for `Υ` at `Δz ∈ B(H)_sa`), and
  `(Δz)² ≤ Δ(z²)` together with positivity of `Υ` gives `Υ((Δz)²) ≤ T(z²)`. Correct.
- **Step ⟨1⟩3.** Upper bound: `Q(z) ≤ T(z²) − z² ≤ ‖T(z²) − z²‖e ≤ t‖z²‖e = t‖z‖²e`, using the JB
  axiom `‖z²‖ = ‖z‖²` and the order-unit norm. Lower bound: `Q(z) ≥ (Tz)² − z² = (Tz−z)∘(Tz+z)`.
  This identity holds because the product is commutative. Its norm is at most `t‖z‖·2‖z‖`, since
  `‖Tz‖ ≤ ‖z‖` (`T` is positive unital, hence contractive) and the JB product bound holds. So
  `−2t‖z‖²e ≤ Q(z) ≤ t‖z‖²e`. Correct.
- **QED: polarization and the constant 3t.** `Q(x+y) − Q(x−y) = Υ((Δx+Δy)² − (Δx−Δy)²) − ((x+y)² − (x−y)²) = 4(Υ(Δx∘Δy) − x∘y)`,
  using linearity of `Δ` and `Υ`. For unit `x, y`, `‖x±y‖ ≤ 2`, so `Q(x±y) ∈ [−8te, 4te]`, and the
  difference lies in `[−12te, 12te]`. The order-unit norm then gives `‖Υ(Δx∘Δy) − x∘y‖ ≤ 3t`.
  Homogeneity extends this to all `x, y`. The constant is universal, independent of `dim H`, `J`
  and the maps.
- **Numerics, commutative `J = ℓ∞^k`.** For `k = 2…4` and `dim H ≤ 8`, I took 3000 random
  positive unital pairs: `Δ` from a noisy POVM, `Υ` from noisy states adapted to it. I computed `t`
  exactly as the `∞→∞` norm of the stochastic matrix minus `I`, and the product error exactly over
  all pairs of cube vertices. There were no violations of `≤ 3t`; the largest observed ratio of
  product error to `t` was 1.94.
- **Numerics, spin-factor `J = S_m` (non-commutative, not a C*-algebra target).** For `m = 3`
  (`J = H₂(ℂ)`, `dim H = 2`) and `m = 5` (`dim H = 4`), I ran 200 random positive unital pairs.
  `Δ` is a mixture of rotated, unitarily conjugated exact representations, mixed with a state. `Υ`
  is a mixture of rotated canonical expectations `X ↦ (tr X/N, (tr Γ_k VXV*/N)_k)`, mixed with a
  state. Kadison's inequality `Υ(A)² ≤ Υ(A²)` in the spin-factor order (`a ≥ |v|`) and
  `Δ(x)² ≤ Δ(x²)` were tested at 200 points each per trial, with 0 failures. `t` was estimated by
  dense sampling of unit vectors plus local refinement; this estimate of `t` is a lower bound. The
  product error was estimated over sampled extreme pairs `{(±1,0)} ∪ {(0,u)}` of the unit ball;
  this estimate is also a lower bound. There were 0 cases with estimated error > 3·(estimated `t`);
  the largest observed ratio was 1.94. Because both sides are sampled, this is a sanity check, not
  a proof of sharpness. Neither run came close to 3, which suggests 3 may not be sharp. Nothing in
  the node claims that it is.
- **Compilation.** `nodes/t3-product-free.tex` compiles without errors under the `nodes/main.tex`
  preamble plus `nodes/macros.tex`.
