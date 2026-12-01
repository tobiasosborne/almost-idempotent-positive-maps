# Review of s-simplex — round 1
Verdict: ACCEPT

## Gaps
None. Every step is true and adequately justified. The constants (2/n, 2/(n-2), r = s+4/n, 3r, 6r, 24r,
25r, threshold n ≥ 256, final 1/64) are explicit and do not depend on dimension. The statement matches the
`dag.md` row and plan ⟨1⟩3 ⟨2⟩2–⟨2⟩3 (ℓ∞^n branch) with no weakening.

## Nits
1. **Lamport structure (⟨1⟩1, ⟨1⟩4).** Neither has a ⟨2⟩ QED step. The conclusion of ⟨1⟩1 (cb defect ≤ 2/n)
   is the last sentence of ⟨2⟩2. The conclusion of ⟨1⟩4 is the last two sentences of ⟨2⟩3. Also, the fact
   "spectral projections of an element of C (or of ℓ∞^n) lie in C, by real polynomial interpolation" is
   proved inside ⟨1⟩4 ⟨2⟩2 but cited by ⟨1⟩5 ("As in step ⟨1⟩4") and by the QED. Promote it to its own
   claim, or add it to the ⟨1⟩3 claim.
2. **⟨1⟩3: the claim is vague and the assumption's scope is implicit.** "Admits a concrete corner
   representation" is not a checkable claim. State it as: dim_R J = n, and π: J → C ⊂ B(eH)_sa is an
   isometric, unital Jordan isomorphism that is also an order isomorphism. The "Suppose … s < 1/64" governs
   ⟨1⟩4, ⟨1⟩5 and the QED. Make it an explicit ASSUME (proof by contradiction) at level ⟨1⟩ so that its
   scope is visible.
3. **⟨1⟩3, rank lock.** "If x = Px and Ex = 0" should say x ∈ B(H)_sa, because the bound uses ‖·‖_sa.
   The same applies to the reverse direction. P preserves B(H)_sa because D is real. Say so, or cite ⟨1⟩2.
4. **⟨1⟩2.** "Real rank n" can be confused with the C*-algebra invariant of the same name. Say "its range on
   B(H)_sa has real dimension n". The identification with the dictionary's spectral idempotent is correct
   but no later step uses it; only P = AD⁻¹B is used. If you keep it, record the two facts it needs:
   (a) the dictionary's hypothesis η < 1/4 holds, since ‖Ψ²−Ψ‖ ≤ 2/n ≤ 1/128;
   (b) on the eigenvalue 1−1/m the binomial series is evaluated at 4λ(1−λ) = 4(m−1)/m² < 1, where
   (1−4λ(1−λ))^{-1/2} = 1/|2λ−1|.
   "By step ⟨1⟩1" should name ⟨1⟩1 ⟨2⟩2.
5. **⟨1⟩4 ⟨2⟩3, loose polarization.** Both Q(x±y) = f((x±y)^{[2]}) − (f(x±y))² lie in [0, 12r]·1 by
   ⟨2⟩2. Their difference therefore has sup norm ≤ 12r, so the bilinear error is ≤ 3r, not 6r. The 6r is
   valid. The sharper value gives (1−r)‖assoc‖ ≤ 12r and would allow a larger threshold. The stated 1/64
   is conservative: the argument needs only 25r < 1 and 2/(n−2) + s < 1.
6. **Dictionary (Rule 1).** Three terms in the statement and proof have no entry in `dictionary.tex`:
   "entanglement breaking", "trace adjoint" and "cb defect". "Cb defect" is easily read as
   ‖Φ²−Φ‖_cb from the existing entries. "Entanglement breaking" needs a definition: for example, of
   measure-and-prepare form X ↦ Σ_i Tr(F_i X) R_i with F_i, R_i ≥ 0, or equivalently a separable Choi
   matrix. This is for the orchestrator.
7. **Remark.** Tian's notation is the reverse of the node's. Tian's A: B(H) → C^m, A(X)_i = Tr(p_i X), is
   the node's B; Tian's B is the node's A; Tian's n is dim H, which is the node's m. The remark's
   translations of (1) and (3) are correct (checked). A parenthetical on the A/B swap would spare the
   reader a double take.

## Checked
- **Statement vs. dag/plan.** UCP, entanglement breaking, cb defect ≤ 2/n → 0, and distance ≥ 1/64 to
  *every* positive unital idempotent in ‖·‖_sa (hence in ‖·‖) for n ≥ 256. This is exactly the
  `dag.md` row and the ℓ∞^n branch of plan ⟨1⟩3 ⟨2⟩2–⟨2⟩3 (the associator bound forces commutativity,
  and n orthogonal projections need dimension ≥ n).
- **⟨1⟩1.** For unit vectors, ⟨pe_i, pe_j⟩ = δ_ij − 1/n and ⟨u_i, u_j⟩ = −1/m, and (m/n)Σq_i = 1_H.
  A(t) = p·diag(t)·p|_H = (m/n)Σt_i q_i. A and B are unital and CP: A is a compression of the
  *-homomorphism diag, and B is a direct sum of vector states. Ψ = AB is X ↦ Σ_i Tr(q_i X)(m/n)q_i, and
  its trace adjoint is Σ_i Tr((m/n)q_i ρ) q_i. This is measure-and-prepare (effects summing to 1,
  states q_i), so the map is entanglement breaking. D_ij = (m/n)|⟨u_i, u_j⟩|² equals m/n on the diagonal
  and 1/(mn) off it, so D = (1−1/m)I + (1/m)Π. The row ℓ¹ norms of I−D equal 2/n; this bounds the cb norm
  on ℓ∞^n at every matrix level and is attained at level one. Hence ‖Ψ²−Ψ‖_cb = ‖A(D−I)B‖_cb ≤ 2/n.
- **⟨1⟩2.** The Neumann series gives ‖D⁻¹−I‖_cb ≤ 2/(n−2); the exact value is 2(n−1)/(n(n−2)).
  P = AD⁻¹B is idempotent, with range A(Cⁿ) and kernel ker B, and P(B(H)_sa) = A(Rⁿ) has real
  dimension n. Ψ has eigenvalues 0, 1−1/m, 1. The scalar formula of the dictionary's P gives 0, 1, 1,
  so the two definitions of P agree.
- **⟨1⟩3.** ‖P−E‖_sa ≤ 2/254 + s < 1, and the injectivity argument works in both directions, so
  dim J = n. The use of s-corner matches its accepted statement: the support of t∘E, and an isometric
  unital Jordan embedding. The order identification is correct: for a unital isometry π, 0 ≤ a ≤ 1 iff
  ‖2a−1‖ ≤ 1 iff 0 ≤ π(a) ≤ e, and scaling gives the whole cone.
- **⟨1⟩4.** v = EA and f = B|_J are positive, unital and contractive (order-unit norms equal operator
  norms). On J, vf − I = E(Ψ−E)|_J, using x = Ex. On Rⁿ, fv − I = B(E−Ψ)A + D² − I with
  ‖D²−I‖ ≤ ‖D+I‖·‖D−I‖ = 4/n. This gives ‖fw‖ ≥ (1−s)‖w‖ ≥ (1−r)‖w‖.
  The Kadison identity T(a²) − b² = Σ_j(λ_j−b)T(h_j)(λ_j−b) was checked algebraically and numerically
  (error 4e−16). The chain f(x^{[2]}) − 2r ≤ fv((fx)²) ≤ (fx)² + r is correct (difference of squares
  ≤ 2‖vfx − x‖ ≤ 2s). The polarization identity β = ¼(Q(x+y) − Q(x−y)), the homogeneity factor 4, and
  the triple-product error 6r + 6r = 12r for each bracketing are all correct, giving
  (1−r)‖assoc‖ ≤ 24r.
- **⟨1⟩5.** If a ∈ C does not commute with b ∈ C, some spectral projection h of a fails to commute with b,
  and h ∈ C. Put u = 2h−e. Then u² = e; ubu = 2u∘(u∘b) − b (uses b = ebe); c = b − ubu ≠ 0, since
  ubu = b would give ub = bu; ucu = −c, hence uc = −cu and u∘c = 0. The associator of (u, u, z) is z,
  which has norm 1. ⟨1⟩4 then gives 1 ≤ 25r < 25/32, a contradiction.
- **QED.** The nonzero joint spectral projections of a basis of the commutative C lie in C (they are
  products of commuting elements, and there the Jordan product is the ordinary product). They are
  pairwise orthogonal and span C, so there are n of them on eH, which forces n ≤ dim eH ≤ n−1.
  Exact arithmetic at n = 256, s = 1/64: r = 1/32, 25r = 25/32, 2/(n−2) + s = 191/8128.
- **Remark vs. source.** Read `refs/tian-zenodo-22906336/tian-2026.txt`. Eqs. (9)–(12) are the same
  channel (Φ_n(X) = (n/(n+1))Σ Tr(p_i X) p_i in Tian's n = dim H). Thm 1.1 (1) gives
  2(n²−n−1)/n³, and (3) gives min{2/3, (n−1)/(n+1)} for UCP idempotents. Both are translated correctly
  with dim H = m.
- **Numerics** (`numpy`/`scipy`, n ∈ {4, 6, 9, 13, 20}):
  - Gram matrix, frame identity and D entries hold exactly; ‖I−D‖_∞ = 2/n.
  - The Choi matrix is PSD and PPT (min eigenvalue ~ −1e−15, rounding), and Ψ is unital.
  - Ψ² − Ψ = (Ω − Ψ)/m holds.
  - The cb defect was computed from the Choi trace-norm lower bound and the Tr₂|C_L| upper bound; the
    two coincide and equal Tian's 2(m²−m−1)/m³ (n = 20: 0.099431 ≤ 0.1).
  - The dictionary formula ½[I + (2Ψ−I)(I − 4(Ψ−Ψ²))^{-1/2}], via `fractional_matrix_power`, equals
    AD⁻¹B to ≤ 3e−15. It is idempotent with rank n, and the eigenvalues of Ψ are {0, 1−1/m, 1}.
  - ‖D⁻¹ − I‖_∞ = 2(n−1)/(n(n−2)) ≤ 2/(n−2).
  - Associator witness on 200 random (b, h) pairs in dimensions 2–8: all identities hold, and
    |‖assoc‖ − 1| ≤ 2e−15.
  - Illustration only, not evidence for the bound: at n = 256, the pinching onto the Löwdin-orthonormalized
    u_1, …, u_m has ‖(Ψ−E)(q_n)‖ = 0.992 ≫ 1/64.
- **Compilation.** `nodes/main.tex` was copied to scratch and compiled with `pdflatex`. There are no errors
  and no overfull boxes.
