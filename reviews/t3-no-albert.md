# Review of t3-no-albert — round 1
Verdict: ACCEPT

## Gaps
None. Every step is true and justified, and the hypotheses of both cited theorems hold. The constants
`η₁`, `γ` and `δ₁ = min{1/2, γ/8}` come from a compactness argument. They are universal: independent of
`dim H`, of `Φ` and of `J'`. They are not explicit, and the statement says so.

## Nits
1. **⟨2⟩1 → ⟨2⟩3: `E` maps `B_sa` into `B_sa`.** ⟨2⟩3 restricts `E` to `B_sa` and calls the result a
   projection of `B_sa`, which needs `E(B_sa) ⊆ B_sa`. This follows from positivity: write `b = b₊ − b₋`.
   It also follows because every self-adjoint class has a self-adjoint representative `((a_k+a_k*)/2)`
   and each `Φ_k` preserves hermiticity. Say so in one line in ⟨2⟩1.
2. **⟨2⟩2: the source of the facts about `P_k`.** The step uses `P_k² = P_k`, so that `P_k` fixes `R_k`,
   and `‖P_k − Φ_k‖_sa → 0`. It needs only qualitative convergence. Both facts are Kitaev Prop. 3.1
   (`prop_P`: `P̃² = P̃` and `‖P̃ − P‖ ≤ ‖2P − I‖·O(δ)`), applied in the Banach algebra of maps on `B(H)`
   with `‖2Φ − I‖ ≤ 3`. The explicit constant `(3/2)((1−4η)^{-1/2}−1)` belongs to the draft node
   n1-spectral and is not needed here. Cite Kitaev Prop. 3.1 directly and add it to the dag row's
   "depends on". The node then does not inherit the draft status of n1-spectral.
3. **⟨2⟩2: the ultraproduct norm.** `‖[a_k]‖ = lim_U ‖a_k‖` (the quotient norm of `ℓ^∞(B(H_k))/c_U`) is
   standard but used without comment. Add a one-line justification or a reference.
4. **⟨2⟩3: the definition of "special".** HOS Cor. 2.8.5 says that `H₃(𝕆)` is *exceptional*, meaning not
   special in the sense of HOS 2.3.2: not isomorphic to a Jordan subalgebra of *any* associative algebra,
   and no unit condition is imposed. Cite 2.3.2 alongside 2.8.5. Spell out the composite
   `π∘u : F → B(K)_sa`, where `π` is the Jordan isomorphism of `(E(B_sa), *)` onto a JC-algebra given by
   ES 1.4(1). Its image is a real subspace closed under `∘`, so it is a Jordan subalgebra of `B(K)`
   regarded as a real associative algebra. This is exactly what 2.8.5 excludes, and it shows why a
   possibly non-unital `u(1_F)` is harmless.
5. **QED: "direct summand isomorphic to F".** The proof assumes `J = F ⊕ J'` as an external sum with the
   max norm. For an internal summand, or more generally any injective Jordan homomorphism `i : F → J`,
   unital or not, HOS Prop. 3.4.3 gives directly that `i` is isometric. The same proof then shows the
   stronger claim that `J` contains *no Jordan subalgebra* isomorphic to `H₃(𝕆)`. Consider citing 3.4.3
   and stating it that way.
6. **The statement could be as strong as the proof.** ⟨1⟩1 imposes no condition on `u(1_F)`, and the
   QED already uses non-unital maps. The first assertion can therefore be stated for the dictionary's
   new *non-unital* `δ₁`-inclusions, and that is the form corner arguments will want. In addition,
   (R,•) is an ε-JB-algebra only by the draft N1 nodes. Phrase the first assertion as "no real linear
   `v : F → R` satisfying the `δ₁`-inclusion inequalities", so that it visibly does not depend on N1.
7. **Add the consequence that N3 needs.** For finite-dimensional `J`, "no `H₃(𝕆)` summand" is equivalent,
   by HOS 2.9.6 and the dictionary's list, to `J` being a JC-algebra. Each `H_n(ℝ, ℂ, ℍ)` and each spin
   factor is JC, and a finite direct sum of JC-algebras is JC. t3-product-free requires a JC-algebra, so
   one closing sentence would make this hand-off explicit.
8. **Downstream labelling (remark for the orchestrator or advisor, not a defect of this node).** Any N3
   result routed through this node gets a non-explicit threshold `η₁`. Below `η₁` it holds with the
   proved constants. Above `η₁` the bounds are trivial, at a non-explicit cost of order `1/η₁`. The
   constants stay universal. Whether "universal but non-explicit" falls under advisor ruling 3 is for
   the advisor to decide. The summary should say so plainly.

## Checked
- **Statement against `dag.md` and plan ⟨1⟩5⟨2⟩2.** The dag asks for no almost-isometric,
  almost-multiplicative copy of `H₃(𝕆)` in `(R,•)` for small `η`, with a non-explicit threshold. ⟨1⟩1
  proves more: norm distortion anywhere in `[1/2, 2]` and no unit condition. The statement's first
  assertion is the unital special case. The second assertion (no Albert summand in a `J` that is
  `δ`-isomorphic to `R`, in either direction) is what N3 uses. The statement is not weakened.
- **⟨1⟩1, negation and sequence.** "∃ η₁ ∈ (0, 1/4), γ > 0 such that no `u` exists for `η ≤ η₁`" is
  negated by taking `η₁ = 1/(8k)` and `γ = 1/k`. Each `η_k ≤ 1/8 < 1/4`, so each `P_k` is defined.
  `H_k` may vary with `k`. The ultraproduct absorbs that, which is why the constants are dimension-free.
- **⟨2⟩1, ultraproduct.** `c_U` is a closed two-sided self-adjoint ideal of `ℓ^∞(B(H_k))`, so `B` is a
  unital C*-algebra. `E` is well defined because `‖Φ_k‖ = 1` (dictionary; Russo–Dye). `E` is unital.
  `E` is positive: if `b ≥ 0`, lift `b^{1/2}` to `(c_k)`, so that `b = [c_k*c_k]`. Then
  `E(b) = [Φ_k(c_k*c_k)]` is the image of a positive element under the quotient *-homomorphism. Finally
  `E² = E` because `‖(Φ_k² − Φ_k)(a_k)‖ ≤ η_k sup_j ‖a_j‖ → 0`. The estimate uses the full norm
  `‖Φ² − Φ‖`, which matches the hypothesis.
- **⟨2⟩2, exact Jordan embedding in the limit.**
  - `E([a_k]) = [P_k(a_k)]` for every bounded self-adjoint sequence, since `‖P_k − Φ_k‖_sa → 0`.
  - `u(x) = [u_k(x)]` is well defined because `‖u_k(x)‖ ≤ 2‖x‖`. It is real linear and self-adjoint,
    since `R_k ⊂ B(H_k)_sa`.
  - `E` fixes `u(x)`: `u_k(x) ∈ R_k` and `P_k` is idempotent.
  - `u` is injective: `‖u(x)‖ = lim_U ‖u_k(x)‖ ≥ ‖x‖/2`.
  - Product: `u(x)∘u(y) = [u_k(x)∘u_k(y)]`, because the quotient map is a *-homomorphism. Hence
    `E(u(x)∘u(y)) = [P_k(u_k(x)∘u_k(y))] = [u_k(x) •_k u_k(y)]`, and this differs from `[u_k(x∘y)]` by at
    most `lim_U ‖x‖‖y‖/k = 0`.
  - So `u` is an injective, real-linear, exact Jordan homomorphism `F → (E(B_sa), *)`, and
    `u(1_F)` is a `*`-idempotent.
- **⟨2⟩3, Effros–Størmer Thm. 1.4.** Read in `refs/effros-stormer-1979/ocr-pages/page-05.txt` and
  `page-06.txt`, Math. Scand. 45 (1979), p. 131.
  - Hypotheses: "A is a unital JC-algebra and P : A → A a unital positive projection". These hold with
    `A = B_sa` in a faithful unital representation (Gelfand–Naimark) and `P = E|_{B_sa}`, using nit 1.
  - Conclusion (1): "P(A) is a JC-algebra under the given vector operation and the product
    r*s = P(r∘s)". By ES p. 128, JC means isometrically Jordan-isomorphic to a norm-closed Jordan
    algebra of self-adjoint operators.
  - The proof (via A**, Lemmas 1.1–1.3, and P(A) ≅ (P(A)+N)/N) needs no separability, so the
    non-separable ultraproduct is fine. The final step relies on ES ref. [4], quotients of JC-algebras
    are JC. This is confirmed independently by HOS Prop. 4.7.4 (`refs/hos/joa-m.md`).
- **⟨2⟩3, HOS Cor. 2.8.5** (`refs/hos/joa-m.md`, l. 1856). It reads: "`H₃(𝕆)` is exceptional". HOS 2.3.2
  (l. 827) defines special as isomorphic to a Jordan subalgebra of an associative algebra, with no unit
  required, and HOS l. 969 defines exceptional as not special. The proof of 2.8.4 handles the non-unital
  embedding through the `ψ(1)` corner. The node's non-unital `π∘u` is therefore excluded. The dictionary
  defines "special" as "isomorphic to a JC-algebra", which is narrower than HOS's notion. So
  "exceptional" in HOS implies "not special" in the dictionary's sense, and the dictionary entry is
  consistent.
- **⟨1⟩2.** For `δ₁ = min{1/2, γ/8}`: `1 − δ₁ ≥ 1/2`, `1 + δ₁ ≤ 3/2 ≤ 2`, and `δ₁ ≤ γ`. Correct.
- **QED, both directions.**
  - Forward: `u = v∘i` keeps the norm bounds `[1 − δ, 1 + δ]` and the product error `δ`, since `i` is
    an isometric Jordan homomorphism.
  - Reverse, with `v = w^{-1}`: the norm bounds are `(1+δ)^{-1} ≥ 2/3` and `(1−δ)^{-1} ≤ 2`. With
    `err = w(v(a))w(v(b)) − w(v(a)•v(b))` and `‖err‖ ≤ δ‖v(a)‖‖v(b)‖ ≤ δ(1−δ)^{-2}‖a‖‖b‖`, we have
    `v(a)•v(b) − v(a∘b) = −v(err)`, so the error is at most `δ(1−δ)^{-3}‖a‖‖b‖ ≤ 8δ‖a‖‖b‖ ≤ γ‖a‖‖b‖`
    for `δ ≤ 1/2`. Correct; `w` is bijective, so `v` is defined on all of `J`.
- **Numerics** (`python3`/`numpy`, scratch script):
  - Setup: `Φ = (1−t)E₀ + tΨ` on `M₃`, where `E₀(X) = (X + Xᵀ)/2` is an exact positive unital
    idempotent and `Ψ` is a random UCP map.
  - The dictionary formula for `P` gives `P² = P` and `P(1) = 1` to `≤ 5·10⁻¹⁶`.
  - `‖P − Φ‖` (sampled lower estimate) is 0.275, 0.068 and 0.014 for sampled `η` ≈ 0.21, 0.064 and
    0.013. So `P → Φ` as `η → 0`, as ⟨2⟩2 needs.
  - Separately, `δ(1−δ)^{-3} ≤ 8δ` on `[0, 1/2]`, with equality at `1/2`.
- **Compilation.** The node compiles cleanly with `nodes/macros.tex` (scratch build): no errors and no
  undefined macros.
