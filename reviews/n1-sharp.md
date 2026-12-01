# Review of n1-sharp — round 1
Verdict: ACCEPT

## Gaps
None. Every step is correct and adequately justified. The constants are explicit
(L = η/(2−η), u = η/2, c = 1−η/2) and do not depend on the dimension. The statement delivers
what dag.md and plan ⟨1⟩2⟨2⟩5 ask for, and somewhat more. On an M₄ family the Jordan defect is
L+L² ≥ η/2. A spin-factor family has square-norm loss η/2 with ‖Φ²−Φ‖ ≤ η, and this goes in the
right direction because the true defect is at most η. No weakening relative to the dag row.

## Nits
1. **Statement omits a witness that the QED step uses.** Step ⟨1⟩3 also proves that the M₄ map
   gives a square-norm loss of exactly η/2 at exact defect η (via D(1,√(1−u)Z), whose square is
   (1−u)I₄). The statement lists only three of the four axioms for M₄ and leaves square-norm to
   the spin family. The QED conclusion holds either way, but the statement should list this
   witness too, so that a single M₄ family visibly witnesses all four axioms.
2. **The spin-factor defect bound is loose.** ‖Φ_c²−Φ_c‖ ≤ 2(1−c) is correct but not sharp. For
   the M₃ example of ⟨2⟩4, (Φ_c−F_c)(B) = c·offdiag(B₁₁) ⊕ 0, so ‖Φ_c−F_c‖ = c exactly and
   ‖Φ_c²−Φ_c‖ = c(1−c) ≈ η/2. This was checked analytically and numerically. The square-norm loss
   1−c is therefore about the true defect, not half of it. That is harmless, but worth a remark
   because it makes the lower bound twice as strong.
3. **Directness of the sum in ⟨1⟩2 is left implicit.** ⟨1⟩2 shows im D + ker U = M₄. That the sum
   is direct (D x ∈ ker U ⇒ Kx = 0 ⇒ x = 0) is not spelled out. The same applies to the reuse in
   ⟨1⟩4⟨2⟩3, which also needs D_c to be injective. That holds because c > 0 means every coordinate
   is retained somewhere, and the node only says this later. One sentence each would fix it.
4. **Validity of the scalar formula for P.** The scalar formula (1+(2λ−1)/|2λ−1|)/2 holds where
   the scalar binomial series converges. That needs |4λ(1−λ)| < 1, which is true for
   λ ∈ {0, 1−u, 1} (spectral radius ≤ ‖4(Φ−Φ²)‖ < 1). Say so explicitly, and note that a
   norm-convergent power series in Φ acts on an eigenvector of Φ by the scalar series.
5. **Lamport form.** ⟨1⟩1 and ⟨1⟩4 have ⟨2⟩ sub-steps but no closing ⟨2⟩QED. ⟨1⟩1⟨2⟩1 and
   ⟨1⟩4⟨2⟩1 have no \pf marker; their justification is run into the claim.
6. **Vocabulary.** "spectral range" should be the dictionary's "range algebra R". "graph
   coordinates", "hermitian graph", "graph component", "projected square", "complexified spin
   space" and "the planned equal-weight family" are node-local terms. Each should be defined at
   first use or replaced; the last one is project slang.
7. **Scope remark (optional).** The sharpness is for the specific N1 structure: P from the
   dictionary and a•b = P(a∘b) on the ordered class. It says nothing about the dictionary's new
   norm-only class or about the N3 factorization errors. That is fine for N1. One sentence would
   stop the summary from overreading it.

## Checked
- **Positivity of Φ on M₄** (not just hermiticity preservation). Φ(Y) is block-diagonal with
  blocks (1−u)Y₁₁+uY₄₄ ≥ 0, S(X) = (X+X̄)/2 ≥ 0 and τ(X) ≥ 0. Numerically, the least eigenvalue of
  Φ(ψψ*), minimised over pure states ψ (30 Nelder–Mead runs for each of η ∈ {0.01, 0.1, 0.2, 0.249}),
  is ≥ −1e−16. Φ(I₄) = I₄.
- **Φ is not CP.** The Choi matrix of the full Φ has least eigenvalue −1/2, matching
  (ΩΩ*+F)/2 on the middle corner.
- **Exact defect ‖Φ²−Φ‖ = η in the full complex induced norm.** (Φ²−Φ)(Y) = u·Tr(ρY)·e₁₁ with
  ρ = diag(−(1−u), ½, ½, −u). The functional has norm ‖ρ‖₁ = 2, so the map norm is exactly 2u = η.
  The witness diag(−1,1,1,−1) attains it, which I confirmed numerically (the formula holds on 20
  random complex Y, and the witness gives exactly η). Random unitaries give lower values, as they
  should.
- **P = DK⁻¹U.** Φ is diagonalisable with eigenvalue 1 on {D(τ(A),A)}, 1−u on D(s,0) and 0 on
  ker U. The 16×16 binomial-series P from the dictionary agrees with DK⁻¹U to 4e−16, and P² = P.
- **Range algebra R.** R = {D(s,A): s ∈ ℝ, A real symmetric}, with norm max(|s|, ‖A‖). The
  product formula a•b = D(sr + L[τ(A)τ(B) − τ(A∘B)], A∘B) checks by hand.
- **The four witness values**, computed with the series-P at η ∈ {0.01, 0.1, 0.2, 0.249}, all
  agree to machine precision:
  - p = a•a = diag(−L,1,1,1), with least eigenvalue −L, and p•a = a;
  - the Jordan residual (p•a)•a − p•(a•a) has norm L+L²;
  - ‖D(1,Z)•D(1,−Z)‖ = 1+L, with both factors of norm 1;
  - D(1,√(1−u)Z)•D(1,√(1−u)Z) = (1−u)I₄.
- **Spin construction.**
  - The Jordan–Wigner matrices pairwise anticommute, are traceless involutions, and have
    τ_j(G_ji G_jh) = δ_ih.
  - D_c is positive on the cone a ≥ |v|, and U_c maps PSD to the spin cone (the argument via
    τ_j(C(I−G_j(v))) ≥ 0 is correct).
  - U_cD_c = (a, cv), and Φ_c² − Φ_c = −(1−c)(Φ_c − F_c). F_c is positive unital.
  - The graph product is (ab + c⟨v,w⟩, aw + bv), and (a,v) ↦ (a,√c v) is a Jordan isomorphism
    onto the dictionary spin factor.
  - D_c(0,e_i) has norm 1 and projected square cI_N.
  - Numerically verified on three instances: the M₃ example at η ∈ {0.05, 0.2}; a mixed-block
    example (K = {1..4}, {1,2}, {3,4}, weights 0.8/0.1/0.1, N = 8, c = 0.9); and the equal-weight
    family at t = 3 (N = 192, c = 2/3). The t = 3 case falls outside 2(1−c) < 1/4, but the
    spectral series still converges because 4c(1−c) = 8/9 < 1, so the formulas could be tested.
    On these instances:
    - positivity: the least eigenvalue over sampled and optimised pure states is ≥ 0, up to 1e−8;
    - unitality and the identity for Φ_c² − Φ_c both hold;
    - series-P = D_cK⁻¹U_c to 2e−14;
    - the product formula and x•x = cI both hold.
  - For M₃ the exact value ‖Φ_c²−Φ_c‖ = c(1−c) (nit 2).
- **Equal-weight family arithmetic.** |K_j| = 2(t²−t), coverage (t−1)/t, η = 2/t < 1/4 ⇔ t ≥ 9,
  and the loss is 1/t = η/2.
- **QED.** L ≥ η/2, so all four axioms need ε ≥ η/2 on the M₄ family. That family has fixed size,
  so the bound is trivially dimension-free.
- The node file compiles standalone with nodes/macros.tex.
