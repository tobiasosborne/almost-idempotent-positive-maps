# Review of s-spin — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5 (prover: Astra). Read: `reviews/REVIEWER.md`, `NORTHSTAR.md`, `CLAUDE.md`,
`dictionary.tex`, `nodes/s-spin.tex`, `nodes/s-corner.tex` (accepted), the `dag.md` row, plan ⟨1⟩3,
and HOS 2.9.4, 2.9.6, 2.9.7 and 2.9.8. I read the HOS statements in the scanned book
(`refs/hos/hos-book.pdf`, book pp. 72–73), not only in the OCR file `joa-m.md`.

The statement matches the dag row. Every step checks. The constants are explicit: the distance
bound is 1/3 for every k ≥ 4, and the defect bound 2/n tends to 0. Neither depends on anything
except k. Only nits remain.

## Gaps
None.

## Nits
1. **⟨1⟩4⟨2⟩3 is not used.** No later step uses the product-error bound 3s + 3/n. Step ⟨1⟩5
   identifies (J,*) through the classification (HOS 2.9.6/2.9.8), and step ⟨1⟩6 uses only the abstract
   isomorphism S_m → J and the corner embedding. The step is correct (checked below), and the plan's
   "approximately isomorphic" points to it. Either delete it, or move it to a remark that says it is
   not needed for the contradiction. The heading of ⟨1⟩4 does not announce it either.
2. **⟨1⟩5⟨2⟩3 does not say that (J,*) is a Jordan algebra.** HOS 2.9.6 applies to Jordan algebras.
   The step lists "unital, finite-dimensional and formally real" but not the Jordan identity. That
   identity holds because the corner lemma makes π an injective Jordan homomorphism onto a Jordan
   subalgebra of B(eH_m)_sa, so J is a JC-algebra. Add one clause saying so.
3. **⟨1⟩4⟨2⟩1: the spectral-idempotent detour is optional.** The explicit projection
   P = D(UD)^{-1}U already gives ‖P − Φ_m‖_sa ≤ 1/(n−1) and range D(S_m). The dictionary's P is
   needed only to call this space "R". The identification is correct, but the dimension lock does not
   need it. If it is kept, say that k ≥ 4 (n ≥ 15) is used only here, for 2/n < 1/4, and for
   s + 1/(n−1) < 1. The obstruction itself would work for smaller k.
4. **Optional remark: Φ_m is not completely positive.** The Choi matrix has a negative eigenvalue:
   −0.61, −0.44 and −0.28 at k = 3, 4, 5. The node correctly claims only positivity. One sentence would
   separate this family from the UCP simplex family.
5. **⟨1⟩1⟨2⟩2: name the identity behind "Thus Tr_{H_m} B_i = 0".** The step relies on
   Tr_{H_m}(pXp) = Tr_K X − ξ*Xξ. It is immediate, but naming it makes the step self-contained.

## Checked
- **Pauli strings (⟨1⟩1⟨2⟩1).** G_{2j−1} and G_{2j} differ only at position j (X against Y). For
  j < l, position j is X or Y against Z, and positions j+1..l are I against Z, X or Y, which commute.
  So exactly one position anticommutes and distinct strings anticommute. Then G(v)² = |v|²I, and
  ‖B(v)‖ = ‖pG(v)p‖ ≤ |v|. Numerics at k = 3, 4, 5 (2000 random v): anticommutator error 0, and
  max ‖B(v)‖/|v| = 1.0000.
- **Gram formula (⟨1⟩1⟨2⟩2).** The expansion Tr(pG_ipG_j) = Tr(G_iG_j) − ξ*{G_i,G_j}ξ + (ξ*G_iξ)(ξ*G_jξ)
  is correct. It gives (2^k − 2)δ_ij, so τ(B_iB_j) = (1 − 1/n)δ_ij. Both ξ*G_iξ = 0 and Tr B_i = 0
  were confirmed numerically to machine precision.
- **Positivity (⟨1⟩2, ⟨1⟩3).**
  - D: a ≥ |v| gives aI + B(v) ≥ (a − |v|)I ≥ 0.
  - U: h^{1/2}B(v)h^{1/2} ≤ ‖B(v)‖h, and tracing gives |τ(hB(v))| ≤ |v|τh. The supremum over unit v
    puts U(h) in the cone.
  - Both maps are unital. Positive unital maps between order-unit spaces are contractions, and the
    norm |a| + |v| on S_m is the order-unit norm.
  - Φ_m is positive because the positive cone lies inside the hermitian matrices.
  - Numerics: the minimum eigenvalue of Φ_m(ψψ*) over 3000 random pure states is positive at
    k = 3, 4, 5. This agrees with Φ(ψψ*) = (I + B(u))/n, where |u| ≤ 1.
- **Defect (⟨1⟩3).** On hermitian inputs Φ² − Φ = D(UD − I)U, and (UD − I)(a,v) = (0, −v/n), so
  ‖Φ² − Φ‖_sa ≤ 1/n. Splitting into real and imaginary parts gives a full norm ≤ 2/n; this is valid
  and matches the dictionary's ‖L‖ ≤ 2‖L‖_sa.
  - Numerical lower estimates of ‖Φ² − Φ‖_sa (sampling hermitian unitaries): 0.122 at n = 7
    (bound 0.143), 0.062 at n = 15 (bound 0.067), 0.031 at n = 31 (bound 0.032). The 1/n bound is
    nearly sharp.
  - The full norm is at least the sa norm, so it is ≥ 0.062 at n = 15, below the bound 2/15. No
    violation anywhere.
- **Range dimension lock (⟨1⟩4⟨2⟩1–2).**
  - D(UD)^{-1}U is idempotent, with range D(S_m) (U is onto because UD is invertible) and kernel ker U.
  - Φ_m acts by 0, 1 and c on ker U, D(R⊕0) and D(0⊕R^m). On these spaces the binomial series gives
    θ(2λ − 1) = 0, 1, 1, because 4c(1 − c) < 4/n < 1 and c > 1/2.
  - Numerically at k = 4, the dictionary's spectral idempotent, computed from its binomial series,
    equals D(UD)^{-1}U to within 2e−16, with complex rank 9 = m + 1. Sampling gives
    ‖P − Φ‖_sa ≥ 0.024, consistent with the bound 1/(n−1) = 0.071.
  - The bound ‖P − Φ‖_sa ≤ ‖(UD)^{-1} − I‖ = 1/(n−1) is right. With s < 1/3 and n ≥ 15,
    ‖P − E‖_sa < 1/3 + 1/14 < 1, so both P|_J and E|_R are injective and dim J = m + 1.
  - The norm sandwich (1 − s)‖h‖ ≤ ‖DUh‖ ≤ ‖Uh‖ ≤ ‖h‖ for h ∈ J is correct. So U|_J is a unital
    bijection.
- **Product error (⟨1⟩4⟨2⟩3), unused but correct.**
  - ‖UE − U‖_sa ≤ s + 1/n, and swapping h, ℓ for DUh, DUℓ costs 2s.
  - The identity DUh∘DUℓ = D(Uh∘Uℓ) − A, with A = (u_v u_w* + u_w u_v*)/2, holds to 1e−15
    numerically at k = 3, 4, 5.
  - ‖A‖₁ ≤ |v||w| (here |u_v| = |v| because G(v)ξ ⊥ ξ). The final estimate
    (|aw + bv| + 2|v||w|)/n ≤ 2/n is correct.
- **Normalized trace > 1/3 forces Jordan rank ≤ 2 (⟨1⟩5⟨2⟩1–2).**
  - Here τ is the normalized trace on B(H_m), so the corner lemma applies with t∘E = τE.
  - For a nonzero idempotent b of (J,*), π(b) is a nonzero projection, so ‖b‖ = 1. Also
    b = E(b²) ≥ 0, so U(b) = (τb, v) with |v| ≤ τb.
  - Then 1 − s ≤ ‖Ub‖ = τb + |v| ≤ 2τb.
  - Members of a frame sum to I, so their traces sum to 1. Three members would give
    3(1 − s)/2 > 1, which is exactly where s < 1/3 enters. The argument does not need minimality, so
    it bounds every orthogonal decomposition of the unit.
- **HOS identification (⟨1⟩5⟨2⟩3).** I read the book statements on pp. 72–73.
  - 2.9.6: a finite-dimensional, formally real, unital Jordan algebra is a direct sum of simple ones.
    A simple one has n ≥ 1 pairwise orthogonal, strongly connected minimal idempotents with sum 1, and
    n = 1 gives R.
  - 2.9.8: a simple one with two minimal projections summing to 1 is a spin factor H ⊕ R1 with
    dim H ≥ 2.
  - Formal reality comes through π. Minimal idempotents of one summand stay minimal in the direct
    sum, so the union of the summands' frames is a frame.
  - Rank ≤ 2 leaves R, R⊕R, or a rank-two simple summand. dim J = 2k + 1 ≥ 9 rules out the first
    two. So J ≅ H ⊕ R1 with dim H = m, and an orthonormal basis gives J ≅ S_m as unital Jordan
    algebras (HOS 2.9.7 product = dictionary product).
- **Representation-dimension count (⟨1⟩6).**
  - The images C_i satisfy C_i∘C_j = δ_ij I_{eH}, because π is unital (π(I) = e).
  - T_j = iC_{2j−1}C_{2j} is hermitian with T_j² = I. The T_j commute (four sign changes).
  - C_{2j−1}T_jC_{2j−1} = −T_j, while C_{2j−1} commutes with T_l for l ≠ j. So the unitary C_{2j−1}
    maps the joint eigenspace with signs σ onto the one with σ_j flipped. Hence all 2^k joint
    eigenspaces have the same dimension, and dim eH_m ≥ 2^k > 2^k − 1 = dim H_m.
  - This matches the dictionary's 2^{⌊m/2⌋} with m = 2k.
- **QED.** ‖Φ − E‖ ≥ ‖Φ − E‖_sa because E and Φ both preserve hermitian matrices. The corner lemma
  is used exactly as stated in its accepted node.

Scripts: `/tmp/claude-1000/-home-tobias-Projects-almost-idempotent-positive-maps/f41ca202-f293-4ffb-8882-ffadbb19a53b/scratchpad/spin_check.py`
and `/tmp/claude-1000/-home-tobias-Projects-almost-idempotent-positive-maps/f41ca202-f293-4ffb-8882-ffadbb19a53b/scratchpad/spin_P.py`
(session scratchpad, not kept).
