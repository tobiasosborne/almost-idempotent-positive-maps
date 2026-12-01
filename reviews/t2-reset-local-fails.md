# Review of t2-reset-local-fails — round 1
Verdict: FIX NEEDED

Reviewed: `explore/reset-linearise.md` (as it stands on 2026-12-01), against the `dag.md` row,
`plan/plan.tex` ⟨1⟩4⟨2⟩4, `dictionary.tex` (δ-inclusion, spin factor), and Kitaev's local source
`refs/kitaev-2405.02434/approximate_algebras.tex` (Lemma `lem_approx` = 8.2, Corollary
`cor_improvement` = 8.3).

The construction, the defect bound, the word identity, the telescoping argument, the derivative
argument and the explicit right inverse are all correct; I checked each by hand and numerically
(below). There is one real error: the **stated distance lower bound 1/k is wrong by a factor 2.**
The proof gives 1/(2k), and numerically 1/k is in fact *false* at k = 2. The qualitative
conclusion (no reset with displacement O(δ)) is unaffected.

## Gaps

1. **Statement, ⟨1⟩5, ⟨1⟩8 and the dag row: the lower bound "≥ 1/k" does not follow, and is false
   for k = 2.**
   ⟨1⟩5 proves ‖ρ − v_t‖ ≥ |1 − e^{itk²}|/(4k). At t = π/k² this is |1 − e^{iπ}|/(4k) = 2/(4k) =
   **1/(2k)**, not 1/k. The statement ("between 1/k and π/k") and the dag row ("at distance ≥ 1/k")
   overstate this. It is not merely a slack constant: for k = 2 I found an exact unital Jordan
   inclusion ρ = Ad(W)∘v_0 (W unitary on C^16, Clifford relations exact to 3·10⁻¹⁴) with
   ‖v_t − ρ‖ ≈ 0.4008, and a rigorous net bound (cube-boundary grid of 74 088 directions on S³,
   covering radius ≤ 0.0866, Lipschitz constant = the norm itself) gives ‖v_t − ρ‖ ≤ 0.439 < 1/2 = 1/k.
   So "≥ 1/k" fails at k = 2, while the proved 1/(2k) = 0.25 is consistent.
   The same factor propagates: "the ratio of distance to the allowed inclusion error is at least
   k/π" must read **k/(2π)**, and the √δ remark becomes: displacement in this family is between
   √δ_k/(2√π) and √π·√δ_k.
   *Fix:* replace 1/k by 1/(2k) in the statement, in ⟨1⟩5 ("Taking t = π/k² proves both distance
   bounds") and in the dag row; replace k/π by k/(2π). (A sharper lower bound would need a new
   argument; the word/telescoping argument as written cannot give better than 1/(2k), since each
   of the two words contributes 2k letter changes.)

2. **Statement and dag row: scope of "Θ(m)" must name the target class.**
   The upper bound 2m + √m/2 (⟨1⟩7) is proved only for exact unital spin inclusions into
   *complex hermitian matrix* targets B(K)_sa (it uses the associative products UK, KU and
   conjugation by Γ_i). The lower bound is for one particular target H_{4^k}(ℂ). The dag row says
   "the linearised (coboundary) right inverse has norm Θ(m) on S_m" with no target restriction;
   for general (exact or ε-) JB targets no upper bound is proved.
   *Fix:* say "Θ(m), worst case over exact unital spin inclusions S_m → B(K)_sa, K finite-
   dimensional complex" in the statement and the dag row.

## Nits

1. ⟨1⟩6 uses "d = d_{v_0} with the sign in the question" — the question is not in the repo. Define
   it: dz(p,q) = v_0(p)∘z(q) + z(p)∘v_0(q) − z(p∘q) (this is the sign that makes dw the
   t-derivative of the defect v_t(p)∘v_t(q) − v_t(p∘q), which is what ⟨1⟩6 uses). The Jordan
   coboundary, the order-unit map norm of a linear map (sup over the spin unit ball |a|+|x| ≤ 1,
   operator norm on the target) and the bilinear norm of a 2-cochain are not in `dictionary.tex`;
   add them there when the node is transcribed to `nodes/t2-reset-local-fails.tex` (rule 1).
2. ⟨1⟩6: ‖dw‖ ≤ 1 is true but loose; numerically ‖dw‖ = 1/2 for k = 2, 3 (the anticommutator
   bound 2|t||x||y| in ⟨1⟩3⟨2⟩1 is loose by a factor 2, sampled sup ≈ 0.49–0.50 of it). Using 1/2
   would double the right-inverse lower bound to k/2. Not required.
3. ⟨2⟩3 (odd m): the remark in ⟨1⟩6 that the lower bound "uses a derivative of actual unital
   near-inclusions" is not proved for the extended family at t ≠ 0 (the spectral-symmetry argument
   of ⟨1⟩3 uses P⊗P, which is now one of the generators). It is not needed — only ‖dw‖ ≤ 1 and
   w ∈ C¹ are used — so either drop the remark for odd m or prove the norm bounds.
4. ⟨1⟩1: "‖c(x)‖ ≤ |x|" is in fact an equality; harmless.
5. ⟨1⟩5: say explicitly that the letters v_t(e_i) (A_i and U_tB_jU_t*) are hermitian unitaries, so
   the telescoping bound applies on both sides.
6. ⟨1⟩2 to ⟨1⟩3: t = π/k² < 1 needs k ≥ 2 (π/4 < 1); stated in the hypothesis "k ≥ 2" but worth
   pointing to in ⟨1⟩3.
7. Lamport format: ⟨1⟩6 and ⟨1⟩7 carry their arguments in prose inside ⟨2⟩ steps; when
   transcribing, split ⟨1⟩7⟨2⟩1 into the identity, the hermitian-part step, and the ker d step.

## Checked

By hand:
- ⟨1⟩1: Jordan–Wigner relations, G(x)² = |x|²I, [N,G(x)] = c(x) − c(x)*, ‖[N,G(x)]‖ = |x|
  (via (i(c − c*))² = cc* + c*c), PG = −GP.
- ⟨1⟩2: A(x) and B(y) anticommute; F_0(u)² = |u|²I; P⊗P commutes with the diagonal U_t and
  anticommutes with A(x), B_t(y), so spec F_t(u) is symmetric.
- ⟨1⟩3⟨2⟩1: U_t(P⊗c_j)U_t* = Pe^{itN}⊗c_j (phase e^{it(n(n'+1) − nn')} = e^{itn});
  {A(x), B_t(y)} = P[e^{±itN}, G(x)] ⊗ c^{(*)}(y); ‖[G, e^{itN}]‖ ≤ |t|‖[N,G]‖.
- ⟨1⟩3⟨2⟩2: the Jordan defect is A(x)∘B_t(y') + A(x')∘B_t(y) (the within-family products are
  exact and scalars cancel), bounded by |t|(|x||y'| + |x'||y|) ≤ |t||u||u'| ≤ |t|‖p‖‖q‖ in the
  spin norm; ‖aI + F‖ = |a| + ‖F‖ by spectral symmetry; √(1 ± |t|) lies within 1 ± |t|. So v_t is
  a |t|-inclusion in the dictionary's sense (unital, real linear, both norm bounds, product
  defect), into the exact JB-algebra B(H⊗H)_sa = H_{4^k}(ℂ).
- ⟨1⟩4: identity (1), including the k² anticommutation sign s and the phase e^{itk²} from the
  (k,0) → (k,k) move; ‖A_*B_*Ω‖ = 1.
- ⟨1⟩5: any unital Jordan homomorphism ρ sends e_i to anticommuting hermitian unitaries (only
  e_i∘e_j = δ_ij·1 is used, so injectivity/isometry of ρ is not needed); the two ρ-words cancel;
  telescoping gives 4k‖ρ − v_t‖ ≥ |1 − e^{itk²}| → **1/(2k)** at t = π/k² (Gap 1).
  Upper bound: ∂_tB_t(y) = U_t i[N⊗N, P⊗G(y)]U_t*, and [N⊗N, P⊗G(y)] = PN ⊗ [N,G(y)] has norm
  ≤ k|y|; so ‖v_t − v_0‖ ≤ k|t| = π/k, and v_0 is an exact isometric inclusion.
- ⟨1⟩6: d(∂_tv_t|₀) is the derivative of the defect, so ‖dw‖ ≤ 1. Over the dual numbers,
  dz = 0 on pairs e_i, e_j (i ≠ j, where e_i∘e_j = 0, so no normalisation needed) makes the
  perturbed generators anticommute exactly, so the λ-coefficient Lz of W_1 − sW_2 vanishes;
  ‖Lh‖ ≤ 4k max_i‖h(e_i)‖; ‖Lw‖ = k². Hence every h with dh = dw has ‖h‖ ≥ k/4, and any right
  inverse on im d has norm ≥ k/4.
- ⟨1⟩7: Γ_iΓ(x)Γ_i = Γ(r_ix); T_i are commuting isometric involutions (the sign from reversing
  Γ_iΓ_j cancels under conjugation); dT_i = T_id. The identity of ⟨2⟩1 re-derived in full:
  (I − T_i)z(x) = 2Ug(e_i,x) − 2x_i g(e_i,e_i)U − UHY + YUH before taking hermitian parts, then
  [(HU − UH)/2, Y] + E_i(g)(x) after (using U g(e_i,e_i) = g(e_i,e_i)U). The commutator cochain
  is an inner derivation, so lies in ker d. ⟨2⟩2: z^{(m)}(e_i) commutes with Γ_i and equals
  ½Γ_i g^{(m)}(e_i,e_i); the telescoped R satisfies dR(g) = g on im d with
  ‖R‖ ≤ 2m + √m/2.
- ⟨2⟩3: P⊗P extends the exact Clifford system; the extended inclusion at 0 is isometric;
  dw vanishes on pairs involving the extra generator (∂_tB_t anticommutes with P⊗P); the bound
  ⌊m/2⌋/4 follows.
- Scope: Kitaev Lemma 8.2 (`lem_approx`) does include the displacement bound
  ‖ṽ(X) − v(X)‖ ≤ O(δ)‖X‖; Corollary 8.3 (`cor_improvement`) is existence-only. The node shows the
  Jordan analogue of Lemma 8.2 fails (with ε = 0 the "Cε-inclusion" must be exact, and v_0 shows
  one exists); it does not touch the analogue of Corollary 8.3. **The existence-only reset
  (plan ⟨1⟩4⟨2⟩4) remains open, as the node says**: the example is consistent with it (v_0 is an
  exact inclusion at distance Θ(√δ_k)), and neither the distance bound nor the linearised
  bound excludes a non-local or √δ-displacement reset. No conflict with the bijective spin reset
  or the Lorentz-cone-target drafts in the t2-reset row (here the target is H_{4^k}(ℂ), not a
  spin factor, and v is far from bijective).

Numerically (python3/numpy/scipy, scripts in the session scratchpad), k = 2 and k = 3, t = π/k²:
- ⟨1⟩1 identities, the B_t formula, parity anticommutation: errors ≤ 5·10⁻¹⁶.
- ‖{A(x),B_t(y)}‖/(2|t||x||y|): sampled max 0.487 (k=2), 0.497 (k=3) — bound holds, loose ×2.
- Sup of the product defect over unit u, u' (Nelder–Mead, 15 starts): 0.383 (k=2, |t| = 0.785),
  0.174 (k=3, |t| = 0.349) — within |t|.
- ‖F_t(u)‖ over unit u ∈ [1.022, 1.176] (k=2) and [1.012, 1.083] (k=3), inside
  [√(1−t), √(1+t)]; spectral asymmetry ≤ 3·10⁻¹⁵; ‖aI + F‖ = |a| + ‖F‖ on 50 random samples.
- Word identity (1): error ≤ 10⁻¹⁷, ‖lhs‖ = 2.
- ‖v_t − v_0‖: 1.414 (k=2, bound π/2 = 1.571), 1.000 (k=3, bound π/3 = 1.047).
- Distance to exact inclusions, k = 2: Riemannian descent over W ∈ U(16) for ρ = Ad(W)∘v_0
  (all unital Jordan homs S_4 → M_16 are of this form, since the complex Clifford algebra Cl_4 ≅ M_4
  has one irrep): best ‖v_t − ρ‖ ≈ 0.4008, rigorous net upper bound 0.439. Proved lower bound
  1/(2k) = 0.25; claimed 1/k = 0.5 is violated (Gap 1).
- Distance, k = 3: inconclusive. The search starting at v_0 stalled at 1.0 (degenerate top
  eigenvalue, so the smoothed gradient is zero), and the other starts hit the 50-minute time
  limit with no result. Gap 1 does not depend on this, since k = 2 already refutes 1/k and the
  1/(2k) bound is proved for every k.
- Coboundary, k = 2: d computed as a real 3840 × 1280 matrix; dim ker d = 240 = 256 − 16
  (inner derivations modulo the commutant M_4); max ‖Lz‖ over an orthonormal basis of ker d =
  6·10⁻¹⁵; ‖Lw‖ = 4 = k²; the least-Frobenius solution h of dh = dw has max_i‖h(e_i)‖ = 0.500 =
  k/4 exactly, so the bound k/4 is attained for k = 2 in the max_i‖h(e_i)‖ sense.
- Coboundary, k = 3: ‖Lw‖ = 9 = k²; ‖Lz‖ ≤ 3·10⁻¹⁵ on random inner derivations;
  ‖Lh‖/max_i‖h(e_i)‖ ≤ 1.97 on random h (bound 4k = 12); sampled ‖dw‖ ≈ 0.4999 (Nit 2).
- Right inverse R of ⟨1⟩7, k = 2, 3: ‖dR(g) − g‖ ≤ 4·10⁻¹⁵ for random g = dz;
  ‖Rg‖/‖g‖ ≈ 0.75–0.89 (bound 9 resp. 13.2); R(dw) has norm 1.0 (k=2) and 1.5 (k=3), consistent
  with the lower bound k/4 (0.5, 0.75).
