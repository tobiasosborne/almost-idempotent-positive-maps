# Review of t2-blocks — round 1
Verdict: FIX NEEDED

Reviewer: Claude Opus 5.5 (effort xhigh). Node file as of commit 44fdac2. Dictionary v1, plan version 3
(final), step ⟨1⟩4⟨2⟩9.

Inputs used by the node and their status. Accepted: t2-rank2, t2-bounded-dim, t2-peirce, t2-idempotent.
Drafts: t2-uniformity, t2-links, and B-reset (explore/reset-bijective.md). So any acceptance of this node
holds only relative to those three drafts.

The mathematics is sound. I found no false step, no hidden m-dependence and no illegal ultraproduct
transfer (see Checked). The single gap is structural, but it concerns the node's central claim, so I do not
classify it as a nit.

## Gaps

1. **⟨1⟩2–⟨1⟩6 and the statement: the whole-column extension lemma is never stated.**
   - **What is wrong.** This lemma is the main content of the node. The plan's fallback table also
     treats it as a separate item ("whole-column extension"). Yet:
     - ⟨1⟩2's "claim" is "Set up the uniform extension".
     - "If it failed at arbitrarily small h" has no antecedent.
     - The contradiction is closed inside the proof of ⟨1⟩6 ("contradicting failure"). That step's
       stated claim is only that F is isometric.

     In a proof by contradiction over sequences, the quantifiers are the content. The reader has to
     reconstruct what "failure" means: which objects are arbitrary (A, S, j, α, i, t, the anchors), and
     whether the threshold covers every choice of anchors or only some. I could reconstruct it, and the
     argument works under the natural reading below. But rule 3 of CLAUDE.md requires each step to carry
     its claim, and t2-assembly and the summary need to cite a precise statement.
   - **Fix.** Put the lemma in the statement, or make it the claim of ⟨1⟩2. For example:

     > **Extension.** There is h_ext > 0, universal and non-effective (it depends only on the fixed
     > τ, R, D), with the following property. Suppose h ≤ h_ext, S is a subset of a component with
     > |S| = m ≥ 3, j is a vertex of the same component outside S, and α : H_m(K) → B_S is a unital
     > RDh-isomorphism. Then for every i ∈ S, every unit vector t ∈ E_{ij} and every unit vector
     > e_2 ⊥ e_1, the following hold:
     > - cutting α⁻¹(Q_S p_i) at 1/2 gives a rank-one projection; let e_1 span its range;
     > - the map F of ⟨1⟩4, built from these anchors, is a unital τ-isomorphism
     >   H_{m+1}(K) → B_{S∪{j}} with ‖F‖ < 10⁵.

     Then make ⟨1⟩2–⟨1⟩6 its proof, ending with an explicit QED step: a failing sequence (h_n → 0,
     arbitrary m_n and choices) contradicts the representative test plus the dimension count. That
     sentence is currently inside the proof of ⟨1⟩6.

     The present proof already covers "every choice". It never uses a special i, t or e_2, and the
     rank-one property of the cut-off is proved by the same contradiction.

     In the same place, also do the following:
     - Justify "Fix K ∈ {ℝ, ℂ, ℍ}": 𝕆 is excluded by t2-links, since S ∪ {j} lies in a component of
       size ≥ 4. Then dim_ℝ K = k follows from the bijectivity of α_n and the dimension formula
       dim B_S = m + C(m,2)·k.
     - Label the thresholds for sizes 3 and ≥ 4 as non-effective, as plan §5(3) requires wherever the
       result is stated. The size-two threshold is explicit: Dh ≤ 10⁻¹⁴ and 130000·Dh < τ.

## Nits

1. **Header and dag.** The header marks t2-idempotent "(draft)". dag.md has it accepted (round 2). The
   dag row's depends-on list omits t2-uniformity, t2-idempotent and t2-peirce, all of which the proof
   uses. This is for the orchestrator.
2. **⟨1⟩1⟨2⟩3, subsequence versus ultrafilter.** t2-bounded-dim ⟨1⟩1 passes to a subsequence
   (Arzelà–Ascoli). The identification with the corner ultraproduct and t2-links ⟨1⟩4 are stated along a
   free ultrafilter. Say once that the ultrafilter is taken on the index set of that subsequence, so that
   coordinate limits are ultralimits.
3. **⟨1⟩1⟨2⟩2.** Record that t2-peirce's hypotheses hold: ‖u‖ ≤ (1 − Dh)⁻¹ ≤ 2 and s = Dh ≤ 10⁻¹⁴.
   Also record why the ultraproduct of the finite ranges Q_a A equals the range of the limit projection:
   ‖Q_a‖ ≤ 320 (t2-peirce), and the range is computed by applying the projections to representatives.
   The fixed-dimension test of t2-links needs that identification.
4. **⟨1⟩4⟨2⟩1 and ⟨1⟩6, which product.** F_n is built with the ambient product. Its dictionary errors,
   which are what B-reset sees, are measured with the corner product of B_{S∪{j}} and the inherited norm.
   Say that t2-uniformity's comparison (corner product within Dh of ambient on the unit ball) makes both
   products induce the same limit product, so the representative test applies to the corner product.
5. **⟨1⟩4⟨2⟩1, norm count.** The term λp_{j_n} uses ‖p_{j_n}‖ ≤ 1 + Rh ≤ 2, from the diagonal's
   norm bound. This is not stated. The total 320·(2 + 2 + 16 + 256) = 88320 < 10⁵ is correct.
6. **⟨1⟩5⟨2⟩1, citation.** "On x_f, Z the result holds by Step 4 applied with f′" needs two things:
   - ⟨1⟩3 with g′ replaced by f′, whose rank lies between 3 and 2l, is constant along 𝒰, and
     contains both anchors;
   - the identity F = γ_f on U_{f′+q′}M from ⟨1⟩4.

   Cite both.
7. **⟨1⟩6.** ‖U_P‖ ≤ 3 is crude (U_P is a contraction for a projection in a JB-algebra). It is harmless.
8. **Statement, last sentence.** "In particular any reset model of an old matrix corner can be used in the
   extension step" is vague as written. Once the lemma of Gap 1 is stated, it can be dropped.

## Checked

- **Size one.** B_i is one-dimensional (t2-uniformity, maximality), and a ↦ a·p_i is multiplicative in
  the corner product, since p_i is its exact unit. The distortion is |‖p_i‖ − 1| ≤ Dh. Bijective, unital.
- **Size two.**
  - The limit corner U_{p+q}A_𝒰 is ℝp ⊕ ℝq ⊕ V (HOS 2.6.5). On V, t2-links ⟨1⟩3 gives
    x² = ‖x‖²(p + q). Also (p − q)² = p + q and (p − q)∘V = 0, so the limit is a spin algebra. The
    idempotent equation gives (a, v) ∈ {0, 1} or ½(1, w) with |w| = 1. For ½(1, w), the 1-eigenspace of
    L is ℝ(1, w) and the 0-eigenspace is ℝ(1, −w). Checked by hand.
  - t2-idempotent: exact unit, Dh ≤ 1/4, dim B_{ij} = 2 + dim E_{ij} ≥ 3. The bounds
    (1 + Dh)⁻¹ ≤ ‖u‖, ‖p − u‖ ≤ (1 − Dh)⁻¹ follow from the two square/product axioms. p − u is
    idempotent by exactness of the unit.
  - Polynomials: 2z² − 3z + 1 = (2z − 1)(z − 1) takes the values 1, 0, 0 at 0, ½, 1, and 2z² − z takes
    0, 0, 1. Hence [Q₁] = U_{[u]}, and similarly for Q₀.
  - t2-rank2 is applied with ε = Dh and δ = 0. It gives m = 1 + dim W, and dim W = dim B_{ij} − 2 =
    dim E_{ij} by t2-links. The result S_{1+dim E_{ij}} is uniform in the link dimension, and no map is
    lifted from the limit.
- **Size three.**
  - dim B_S = 3 + 3k ≤ 27, by t2-links (k ∈ {1, 2, 4, 8}). This also holds for 3-subsets of larger
    components.
  - The compactness maps v_n live on the fixed finite-dimensional domain J. Their induced map
    J → (B_S)_𝒰 is isometric and multiplicative. It is onto because the inverses are bounded and J is
    fixed: preimages have ultralimits in J.
  - J ≅ H_3(K), with dim K = k, comes from t2-links ⟨1⟩4. The limit mixed space has dimension k, by
    the fixed-dimension test.
  - Jordan isomorphisms between JB-algebras are isometric (successive squares).
- **t2-bounded-dim review, nit 5: handled.**
  - (a) The approximate-unit issue does not arise: B_S has exact unit p_S and defect ≤ Dh by
    t2-uniformity, and t2-bounded-dim is applied to B_S directly.
  - (b) No marked-element version is needed. The compactness output J is only identified abstractly,
    and K is named through the marked limit projections of t2-links ⟨1⟩4. Later steps never need the
    model's diagonal units to land on the p_i: ⟨1⟩2⟨2⟩1 re-chooses the anchors from α⁻¹(p) for
    whichever old model it receives. The node says so ("The unmarked compactness statement alone would
    not determine K"; "Step 2 chooses its anchors anew").
- **Anchor construction (⟨1⟩2⟨2⟩1).**
  - α⁻¹(p) is an idempotent of M_0. Its representatives α_n⁻¹(Q_{S_n} p_{i_n}) are Hermitian and
    bounded, with ‖x² − x‖ → 0 along 𝒰. Cutting the spectrum at ½ moves each eigenvalue by o(1).
  - Rank 0 would contradict p′ ≠ 0. Rank ≥ 2 would give two orthogonal norm-one projections in
    U_{p′}M_0 ≅ U_p A_𝒰 = ℝp, which is one-dimensional (t2-uniformity limit clause).
  - Hence rank 1 on a member of 𝒰.
- **Formula (⟨1⟩4), by hand.**
  - Take Z_b = Σ_{i≥2}(c_i e_{i,m+1} + c_i* e_{m+1,i}) and t′ = e_{1,m+1} + e_{m+1,1}. Then
    z = Z_b◇t′ = Σ_{i≥2}(c_i e_{i1} + c_i* e_{1i}), which is old, and z◇t′ = Z_b.
  - Take Z_p = c e_{1,m+1} + c* e_{m+1,1}. Then Z_p◇s′ = c e_{2,m+1} + c* e_{m+1,2}, and
    a = (Z_p◇s′)◇t′ = c e_{21} + c* e_{12}. Finally a◇t′ = c e_{2,m+1} + c* e_{m+1,2} and
    s′◇(a◇t′) = Z_p.
  - Coefficients return unchanged with left/right order respected, so this also holds over ℍ. The
    detour through s′ is necessary: Z_p◇t′ = (c + c*)e_{11} + … loses Im c.
- **Norm of F_n (⟨1⟩4⟨2⟩1).**
  - The compression x, the scalar λ and both column pieces have norm ≤ ‖X‖, since the self-adjoint
    column has norm equal to the length of its column vector, which is ≤ ‖X e_{m+1}‖.
  - Bounds: ‖z‖ ≤ 2, ‖a‖ ≤ 4, ‖α_n‖ ≤ 2, ‖s_n‖ ≤ 2, ‖t_n‖ = 1, doubled ambient product ≤ 4,
    ‖Q‖ ≤ 320 (t2-uniformity).
  - Total 88320 < 10⁵. No m appears anywhere.
  - Unitality is exact: p_S + p_j = v(1_{S∪{j}}) = p_{S∪{j}} and Q_{S∪{j}} p_{S∪{j}} = p_{S∪{j}}.
- **⟨1⟩3 against HOS** (refs/hos/joa-m.md: 2.8.9, 2.8.10, 2.8.11, 2.8.14, 2.8.15 (2.87)–(2.89), 2.8.16,
  2.8.18, 2.8.19, 2.7.8).
  - 2.8.10 needs only links t_j ∈ A_{1j} with t_j² = p_1 + p_j. The node prescribes α(e_{1i} + e_{i1})
    and t. Their squares are correct because α(d_1) = α(p′) = p and t² = p + q (t2-links).
  - Old symmetrized units: 2α(e_{1i} + e_{i1})∘α(e_{1j} + e_{j1}) = α(e_{ij} + e_{ji}).
  - Symmetries: s^large = s^old + q. I verified U_{σ+q}x = U_σ x for x ∈ U_g B, using q∘U_g B = 0,
    q∘σ = 0 and (σ + q)² = σ² + q. Hence U_π^large restricts to U_π^old for π ∈ S_l, and equivariant
    families restrict to equivariant families.
  - Evaluation on edge (1,2) maps both coefficient algebras onto the same A_{12} (2.8.15). Therefore
    restriction is bijective.
  - (2.88), (2.89) and the unit of 2.8.16 are respected, because l ≥ 3 supplies a third old index.
  - With source links e_{1j} + e_{j1}, the family c ↦ (c e_{ij} + c* e_{ji}) is a *-isomorphism
    K → R_source. I checked the product rule (2.89) by multiplying the matrices.
  - The composite K ≅ R_target, assembled by 2.8.19, gives γ_g. It agrees with α on old matrices and
    sends t′ ↦ t and q′ ↦ q.
- **⟨1⟩5, multiplicativity on all of M.**
  - Cases: old·old (α); old·q′ (zero on both sides); q′·q′; q′·column and column·column (one γ_g with
    rank l ∈ {3, 4, 5}, constant along 𝒰); old·column. Bilinearity covers everything else.
  - The old·column localization: (x − fxf)g = xg − fxg = 0, because fg = g and the range of xg lies
    in the range of f. So y = x − x_f lies in the corner of P′ − g′. I computed both matrix products of
    y∘Z and they vanish. On the target side, α(y) ∈ U_{P−g}B is orthogonal to F(Z) ∈ U_{g+q}B
    (HOS 2.6.3).
- **⟨1⟩6.** Recovery bound ‖X‖ ≤ (3 + 3 + 7)‖F(X)‖. F(Z) lies in Peirce-½ of P and of q, so U_P and
  U_q kill it. Successive squares then give isometry.
- **Every ultraproduct transfer.**
  1. The ranges of Q_a (⟨1⟩1⟨2⟩2) are ranges of explicit uniformly bounded projections, sent through the
     fixed-dimension test.
  2. The compactness maps (⟨1⟩1⟨2⟩3) are on the fixed domain J, with dim J ≤ 27.
  3. α (⟨1⟩2) is induced from the given bounded α_n and is not lifted. Surjectivity comes from bounded
     inverses.
  4. The anchors are finite-stage operations: cut-off and basis choice.
  5. γ_g (⟨1⟩3) is used only in the limit and never lifted.
  6. F_n (⟨1⟩4) is an explicit formula with norm < 10⁵ uniformly in m_n. It enters only through the
     representative test of t2-uniformity ⟨1⟩1⟨2⟩1. That test uses near-norming sequences and is valid
     for uniformly bounded maps on growing domains. The test is applied after F has been shown to be an
     isometric homomorphism on the whole of M = (H_{m_n+1}(K))_𝒰, not on a fixed finite piece.
  7. Surjectivity of F_n is a finite-stage integer dimension count (t2-links).

  No object on the unbounded domain H_{m_n}(K) is lifted out of the limit. **No transfer gap.**
- **Rule R and the reset conventions.**
  - B-reset is applied only to unital bijections onto corners B_S formed in A at p_S from the single
    diagonal:
    - the size 1–3 models are bijections;
    - F_n is injective (τ < 1) and onto because dim H_{m+1}(K) = (m+1) + C(m+1, 2)·k = dim B_{S∪{j}}.
  - No non-full inclusion of a non-commutative algebra is reset.
  - Unital in, unital out: Te = 0 in B-reset ⟨1⟩9.
  - Input radius: τ ≤ 10⁻⁴/K². Output: 4096K·Dh ≤ RDh, since B_S has defect ≤ Dh.
  - Each extension starts from an RDh model whatever its depth, so errors do not compound.
- **Statement against dag/plan.** It matches dag.md ("blocks of size 1, 2, 3, and larger by whole-column
  extension uniformly in m, then B-reset") and plan ⟨1⟩4⟨2⟩9 without weakening. It supplies what
  t2-assembly ⟨1⟩1 uses: each component has a unital bijection from its model onto B_I with error ≤ RDh.
- **Numerics** (numpy script in the session scratchpad, not kept in the repo). Setup:
  - Target: an exact H_{m+1}(K) with a random frame (random unitary over ℝ or ℂ, random symplectic
    unitary over ℍ via the 2×2 complex representation).
  - Old map α: a random Jordan isomorphism onto the corner. Over ℂ I tested both x ↦ VxV* and the
    transpose-type x ↦ V xᵀ V*.
  - t = a·ω·b* + h.c. with a random unit phase ω (a unit quaternion over ℍ).

  Results:
  - For m = 3, 5, 10, 20, 40, over ℝ, ℂ (both types) and ℍ, F is a unital isometric Jordan isomorphism
    to machine precision: multiplicative error ≤ 3·10⁻¹⁴, norm error ≤ 1.4·10⁻¹⁴ on 20 random pairs.
    This confirms that the formula transports quaternionic and anti-automorphic coefficient structure
    correctly.
  - With α perturbed by 10⁻³·(rank-one functional)·(random Hermitian), F's multiplicative error was
    (1–9)·10⁻⁴ and did not grow with m. This is a random, not worst-case, perturbation. It is only a
    sanity check, since the proof is by compactness and gives no rate.
