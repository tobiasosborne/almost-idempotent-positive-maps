# Review of t2-albert-reset-structural — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5 (xhigh). Under review: `explore/effective-B.md` §6 only ("A structural
replacement for the Albert cofactor bound", ⟨1⟩1–⟨1⟩5) and the row of the summary table that points to
it. Other sections of that file were not reviewed. The node it feeds is the accepted
`nodes/t2-reset-bijective.tex`. Its step 1 linear estimate is the target: for a normalized symmetric
B on J = H₃(𝕆), find T with Te = 0, ‖T‖ ≤ kb, ‖B+dT‖ ≤ kD, where b = ‖B‖ and D = D(B). §6 uses that
node's steps 2, 4, 5.1–5.2 and 7. I re-read them and re-derived the parts §6 relies on. The working-tree
edits to that node made during this review touch only its step 8 (the cofactor route that §6 replaces),
so they do not affect §6.

## Gaps
None. Every step of §6 checks, the constants are explicit, and nothing depends on the number of
blocks. The statement matches the dag row (k = 10³ for one Albert block, K = 10⁷ for all finite sums)
with no weakening. The items below are presentation nits, which should be fixed when §6 is transcribed
into a node file.

## Nits
N1. **Transcription.** §6 is explore markdown. Under CLAUDE.md, acceptance makes it citable only once
   it becomes a node (`nodes/t2-albert-reset-structural.tex`) in Lamport form. Each step should name
   the accepted step it borrows: ⟨1⟩5 uses t2-reset-bijective steps 2, 4, 5.1, 5.2 and 7. The local
   notation p_i, u_ij(c), h_ij and "edge ij" should be defined in the node or in `dictionary.tex`.
   The statement of t2-reset-bijective (K = 10^300003 with Albert blocks) and its dag row should then
   be amended to K = 10⁷ for all finite sums, with radius δ ≤ 10⁻¹⁸ and output 4096·10⁷ε. That
   amendment is the orchestrator's call.

N2. **⟨1⟩3, octonion convention.** The rules x(vℓ) = (vx)ℓ and (vℓ)x = (v x̄)ℓ hold for the
   Cayley–Dickson product (a+bℓ)(c+dℓ) = (ac − d̄b) + (da + b c̄)ℓ. State this convention. The
   conclusion, that the nucleus of 𝕆 is ℝ, does not depend on it. Also write out the one-line
   contradiction: (vj)i = −vk while v(ij) = vk, so v = 0.

N3. **⟨1⟩3, excluding det A = −1.** "For clarity, A in (13) has positive determinant. Otherwise …"
   reads oddly. Write it as an explicit contradiction: suppose det A = −1; compose with edge-12
   rotations so that A becomes conjugation; then B = C and B L_x B⁻¹ = L_x̄; conjugating the scalar
   operator Π = L_{e₁}⋯L_{e₇} by B flips its sign; contradiction. The argument itself is correct.

N4. **⟨1⟩1/⟨1⟩3, "product of exponentials exp[L_a,L_b]".** The SO(8) step uses four plane
   generators. Say whether they are applied as four successive exponentials or as one exponential of
   their sum. Both work: edge 12 is invariant under each generator, and the generators commute there,
   so either form acts on edge 12 by the normal-form rotation. In both cases the telescoping in ⟨1⟩5
   charges Σ|θ_k| ≤ 4π. Also note that the procedure produces ρ with ρg = id, so g = ρ⁻¹ is a product
   of the same exponentials with negated generators, at the same cost.

N5. **⟨1⟩5, invariance of C − dŨ.** State why this map is G-invariant. Every automorphism g fixes e
   and preserves tr (⟨1⟩1), so it commutes with Ũ, and therefore dŨ is invariant. On D₃ × D₃ we have
   dŨ = dU, because D₃ is a subalgebra and Ũ restricts to U on it. Only then does the 4D₀ bound on
   diagonal (x,x) transfer to all contractions.

N6. **⟨1⟩5, norm on D₃.** Step 5.1 of the accepted node uses that on D₃ the JB norm is the maximum of
   the coordinates, with C_i bounded by ‖C‖. For D₃ ⊂ H₃(𝕆) this holds because x = Σ x_i p_i with
   orthogonal idempotents p_i (HOS 3.2.4). Say so.

N7. **⟨1⟩2, small justifications.**
   - "By orthogonality": g(p₂)∘p₁ = 0 places g(p₂) in the Peirce-0 space of p₁, because the Peirce
     projections are polynomials in L_{p₁}.
   - The row identities use that the diagonal of the Jordan square equals that of the matrix
     square: (x²)_ii = x_ii² + Σ_{j≠i} |x_ij|².
   - The trace-one input comes from ⟨1⟩1.
   Each is one clause.

N8. **Slack (not an error).** 4·9π ≈ 113.1 ≤ 120 and 27·9π ≈ 763.4 ≤ 810. The final 122 and 818
   leave room under k = 10³. In 260 numerical decompositions the worst observed cost was 14.1,
   against the bound 9π ≈ 28.3.

## Checked

**Averaging group.** G is the full real automorphism group of H₃(𝕆), that is F₄, though §6 never needs
that name. Compactness is proved directly:
- Automorphisms are isometric, because ‖g(x)‖^{2ⁿ} = ‖g(x^{2ⁿ})‖ ≤ ‖g‖‖x‖^{2ⁿ}; apply this to g and
  to g⁻¹.
- G is a closed subgroup of the isometry group.

It is not a finite subgroup, and it need not be: the Haar average plus the convex-compact-set argument
of t2-reset-bijective step 4 needs only compactness and a uniform bound on the cost of each element.
Numerically, every exp(s[L_a,L_b]) preserved the JB norm (the spectral radius of L_x) and the trace.

**⟨1⟩1, trace invariance.** Tr L_x = 9 tr x was checked by hand from the Peirce blocks: L_{p_i} has
1 + 8·½ + 8·½ = 9, and the edge multipliers have zero diagonal blocks. It was also checked
numerically. Invariance then follows from L_{gx} = gL_xg⁻¹.

**⟨1⟩2, moving the frame (cost ≤ 3π).**
- D = [L_h, L_w] gives Dh = −w, Dw = h, D(p_i+p_j) = 0 and Dp_k = 0. On edge ij it acts by
  u_ij(x) ↦ ⟨c,x⟩h, and it maps edges ik and jk into each other. Checked by hand and numerically.
- ‖h_ij‖ = ‖u_ij(c)‖ = 1.
- For a trace-one idempotent: |p_ij|² + |p_ik|² = d_i(1−d_i), and |p_ij|² = d_i d_j by
  (i)+(j)−(k) with d_k = 1 − d_i − d_j (by hand). The (h,w)-vector then has length (d_i+d_j)/2, so
  a rotation of angle ≤ π gives d_j′ = 0 and kills row j.
- The (1,2) rotation keeps row 3 at zero, because it fixes p₁+p₂ and hence its Peirce spaces.
- The (2,3) rotation fixes p₁.

**⟨1⟩3, frame stabilizer (cost ≤ 4π + 2π).**
- The edge actions A, B, C are orthogonal.
- Relation (13): 2u₁₂(x)∘u₂₃(y) = u₁₃(xy), checked numerically, and C(xy) = A(x)B(y) holds for the
  computed frame-fixing automorphisms.
- The plane generator [L_{u₁₂(u)}, L_{u₁₂(v)}] acts on edge 12 by x ↦ ⟨v,x⟩u − ⟨u,x⟩v and fixes the
  p_i (by hand and numerically).
- The nucleus of 𝕆 is ℝ: the linear system has a one-dimensional solution space.
- Π = L_{e₁}⋯L_{e₇} = −I₈ in this convention, a nonzero real scalar, as claimed.
- exp(2π[L_{h₁₂}, L_{u₁₂(1)}]) acts as I on the diagonal and on edge 12, and as −I on edges 23 and 13.
  This matches the hand computation D u₂₃(x) = u₁₃(x)/2, D u₁₃(x) = −u₂₃(x)/2.
- The common fixed space of the three sign changes is exactly the diagonal (dimension 3).

**Full decomposition, numerically.** I ran ⟨1⟩2 → ⟨1⟩3 as an algorithm on 260 automorphisms, all
products of exponentials of random inner derivations. The first run had 200 of them. The second run
had 60: half were composed with the sign change, and the run also included the sign change itself
and a composite of π-swaps. In every case:
- the three rotations fixed the frame;
- det A = +1 and (13) held;
- a real-Schur plane decomposition of Aᵀ, applied through the edge-12 generators, made A = I;
- B = C = ±I followed (the − branch occurred 31 times);
- the 2π sign generator removed the minus sign;
- the result equalled I₂₇ to 1e−7.

The total cost never exceeded 14.1 < 9π.

**⟨1⟩4, diagonalization, permutations, signs.**
- At a maximizer of Σλ_i x_ii, the h-coefficient derivative is |x_ij|; x_kk and x_ii + x_jj are fixed
  because the rotation fixes p_k and p_i + p_j (by hand). So the orbit contains a diagonal element.
- The π-rotation swaps p_i and p_j (numerically), so G induces all of S₃ on D₃.
- The sign changes force C(D₃, D₃) ⊂ D₃.

**⟨1⟩5, constants.**
- Telescoping gB − B = Σ_i h_{i−1}(g_iB − B) is valid. Each term is bounded with the original b, D.
  Conjugation by an isometric automorphism preserves Te = 0 and the norms, and h(dT) = d(hTh⁻¹).
  So the per-exponential bounds 4c·b and 27c·D from t2-reset-bijective steps 2 and 4 add up to
  ‖T₀‖ ≤ 120b and residual ≤ 810D for total cost ≤ 9π < 30.
- ‖C‖ ≤ b, D(C) ≤ D and C(e,·) = 0 follow from isometry, equivariance of F and linearity.
- Step 5.1 transfers to D₃ verbatim. The coordinate identity
  F_C(s)y|_i = C_i(s,y) − C_i(q_i, sy) and the centring identity
  dU(x,y)_i = C_i(q_i, xy − x_iy − y_ix + x_iy_ie) were re-derived by hand. The form
  U = αI + β tr(·)e/3 follows from S₃-equivariance, and ‖Ũ‖ = ‖U‖ by diagonalization.
- Polarization gives 8D. Totals: ‖T‖ ≤ 122b and ‖B+dT‖ ≤ 818D, so k = 10³.
- Direct sums: step 7 of the accepted node, with per-summand k ≤ 10⁴ (matrix 10⁴, spin 5, Albert 10³),
  gives max(4+52k, 45+271k) = 2 710 045 < 10⁷. It works in the max norm, with no dependence on the
  number of blocks. Hence δ ≤ 10⁻⁴/K² = 10⁻¹⁸ and output 4096·10⁷ε, as stated.

**Stress test of the diagonal step.** By representation theory (S²J = 2·𝟏 ⊕ 2·𝟐𝟔 ⊕ 𝟑𝟐𝟒 under F₄),
the G-invariant normalized symmetric bilinear maps form a 2-parameter family:
C_{β,γ} = −3β xy + β(tr x·y + tr y·x) + γ tr x tr y e − (β+3γ) tr(xy) e.
- Only the β-line consists of coboundaries dŨ of equivariant Ũ. So the invariant C left by averaging
  need not be an equivariant coboundary, and the diagonal step 5.1 is genuinely needed.
- On four test points of this family I computed U by the 5.1 formula. The supremum of
  |(C−dU)(x,x)| over a 21³ grid of diagonal contractions was 0, 4, 2.8 and 4. Exact lower bounds for
  D(C) from diagonal sign/zero vectors were 0, 4, 2.8 and 4. Where D(C) > 0 the ratio is 1, against the claimed 4; the first case is 0 = 0.
- Random full-algebra contractions gave the same residuals, consistent with the invariance argument.

**Not checked numerically.** The complete inequality ‖B+dT‖ ≤ 818D for a random non-invariant B.
D(B) is a supremum over the unit ball of J and cannot be evaluated exactly, so a random test would
compare two lower bounds and prove nothing. The chain was checked step by step instead.

Scripts (session scratchpad, not durable):
`/tmp/claude-1000/-home-tobias-Projects-almost-idempotent-positive-maps/6b9ccba9-b403-4a4f-ac22-0468e28750fb/scratchpad/{albert.py,alb.py,decomp.py,decomp2.py,more.py}`.

## Note (orchestrator, after promotion)
This review read a markdown draft in explore/. The promoted node file (nodes/t2-albert-reset-structural.tex) was read in full by the extended end-to-end audit (audit/fable2.md or audit/muse2.md, verdict SOUND); no second review round is needed.
