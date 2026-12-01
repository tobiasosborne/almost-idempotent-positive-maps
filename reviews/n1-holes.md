# Review of n1-holes — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5 (the prover was GPT-6.2 Astra). I read NORTHSTAR.md, CLAUDE.md,
dictionary.tex, nodes/n1-spectral.tex (accepted), nodes/n1-weighted-kadison.tex (reviewed in
parallel, ACCEPT), this node, the consumer nodes/n1-jordan.tex, plan ⟨1⟩2⟨2⟩2–⟨2⟩3, and the
disputed draft plan/drafts/astra-n3n4.md §3.

**Summary of the disputed point.** The O(η) claim is correct. I checked every line by hand. In
the regime where the two rates differ, the numerics show ‖P(b∘h)‖ ∝ η, not √η. They also show why
the √η draft is not sharp. Its general estimate for a range element times an *arbitrary* kernel
element, ‖P(u∘n)‖ = O(√η), is itself sharp: it is attained at order √η. Holes, however, are
special kernel elements. They are differences of the operators q_a, which lie within 12η of the
Kadison defects Z_a ≥ 0. For y = b∘Z_a, both ‖Φy‖ = O(η) and s_ω(y) = O(√η) hold. The weighted
Kadison estimate then multiplies √η by s_ω(y) = O(√η), which gives η. The node's diagnosis in its
remark ("loses the second small factor") is accurate.

## Gaps
None. Every step is true. The self-bounding inequality is derived correctly, and it bounds the
right quantity separately for each ρ. Every constant checks out. The statement matches the dag
row and what n1-jordan consumes.

## Nits
1. **Step ⟨1⟩4 has no explicit claim.** Write it as: for range contractions a, b, u,
   ‖P(b∘q_a)‖ ≤ 39η and ‖P(u∘(b∘q_a))‖ ≤ 70η. "The one- and two-multiplier bounds" is shorthand.
2. **Step ⟨1⟩3 structure.** The \pf under ⟨2⟩3 proves the second assertion of ⟨1⟩3
   (‖Φ(u∘y)‖ ≤ 53η), not the claim of ⟨2⟩3, which is already proved in its own sentence. Make it a
   separate ⟨2⟩4 or a QED step of ⟨1⟩3. Similarly, ⟨2⟩2 under ⟨1⟩1 proves ‖q_a‖ ≤ 5/4, which is not
   part of its claim.
3. **Step ⟨1⟩2, first sentence.** "s_ω(Z) ≤ 3√η since Z² ≤ Z" also uses
   ω(Z) = ρ(ΦZ) ≤ ‖ΦZ‖ ≤ 9η. Say so.
4. **Third bound not consumed.** n1-jordan uses only C₁ = 78 and C₂ = 140. It bounds the hole–hole
   term P(h_{a,a}∘h_{a,b}) itself, by 52η in its step ⟨1⟩2, through a different route (the
   quadratic spectral inequality). The bound 165η is correct but redundant. Either keep it and
   say that n1-jordan does not use it, or let n1-jordan cite it (its own 52η is sharper).
5. **The remark asserts things about unreviewed drafts.** It says the astra-n3n4 bound "is valid"
   and that the alternatives in astra-jordanise, astra-adversary, astra-jordan-toolkit and
   astra-reduction "work". These claims are not part of the proof and have not been reviewed. Under
   CLAUDE.md ("never write that something is proved unless … accepted"), label the remark as the
   prover's commentary. I spot-checked the astra-reduction paragraph and its steps are correct:
   - The normalized map X ↦ Φ(Y)^{-1/2}Φ(Y^{1/2}XY^{1/2})Φ(Y)^{-1/2} is positive and unital.
     Kadison's inequality for it at w = Y^{-1/2}bY^{-1/2} gives Φ(b)Φ(Y)^{-1}Φ(b) ≤ Φ(bY^{-1}b).
   - 1/(1−x) ≤ 1 + 4x/3 for x ≤ 1/4.
   - (b∘h)² ≤ (bh²b + hb²h)/2, because (x+x*)² ≤ 2(xx* + x*x).
6. **Dependencies.** The dag row lists only n1-weighted-kadison. The node also cites n1-spectral
   directly (δ ≤ 4η and ‖P‖_sa ≤ 1+δ). Add it to the row.
7. **Notation δ versus r.** This is the same point as nit 4 of the n1-weighted-kadison review.
   Here r denotes a range contraction, while n1-spectral uses r for ‖P−Φ‖_sa.

## Checked
**By hand, line by line.**
- *Preamble.* s_ω(x) = ω(x*x)^{1/2} is a seminorm on all of B(H): ω = ρΦ is a positive,
  hence *-preserving, functional, so Cauchy–Schwarz holds. For hermitian x, y,
  ω(x∘y) = Re ω(xy), so |ω(x∘y)| ≤ s_ω(x)s_ω(y). For hermitian x,
  ‖Φx‖ = sup_ρ |ω(x)|.
- *⟨1⟩1.*
  - 0 ≤ Z_a ≤ Φ(a²) ≤ 1 by Kadison's inequality on the hermitian a, the only use of Kadison
    in this node.
  - ΦZ_a = (Φ²−Φ)(a²) + Φ(a²−(Φa)²) has norm ≤ η + 2δ ≤ 9η.
  - q_a − Z_a = (P−Φ)(a²) + (Φa)² − a² has norm ≤ 3δ ≤ 12η.
  - Z_a² ≤ Z_a gives s_ω(Z_a) ≤ 3√η. The triangle inequality and s_ω(x) ≤ ‖x‖ then give
    s_ω(q_a) ≤ 3√η + 12η ≤ 6√η, since √η ≤ 1/4.
  - −3δ ≤ q_a ≤ P(a²) ≤ 1+δ gives ‖q_a‖ ≤ 5/4.
- *⟨1⟩2.*
  - The weighted estimate in its ‖Φz‖ form at z = Z gives 9η + 3√η·3√η + 4η = 22η for every ρ,
    so ‖Φ(b∘Z)‖ ≤ 22η.
  - Write b² = P(b²) − q_b. The term with P(b²)/‖P(b²)‖ is a range contraction term, bounded by
    (5/4)·22η = 27.5η.
  - The term with q_b is bounded by s_ω(q_b)s_ω(Z) ≤ 18η. Total 45.5η ≤ 46η.
- *⟨1⟩3 — the key step.*
  - The identity 2b∘(b∘Z) = b²∘Z + bZb holds (expand: 4b∘(b∘Z) = b²Z + 2bZb + Zb²), so
    bZb = 2b∘y − b²∘Z.
  - The triangle inequality applied to 2y = bZ + Zb, which are non-hermitian, uses only the
    seminorm property, not any Schwarz inequality for Φ. The squared seminorms are
    ω(Zb²Z) ≤ ω(Z²) (from b² ≤ 1) and ω(bZ²b) ≤ ω(bZb) = T (from Z² ≤ Z, conjugated by b).
    Both order inequalities are conjugations of valid operator inequalities, evaluated under the
    positive ω.
  - Hence s_ω(y) ≤ (3√η + √T)/2, and the weighted estimate at z = y gives
    |ω(b∘y)| ≤ 26η + (9/2)η + (3/2)√(ηT).
  - Doubling and adding 46η gives T ≤ 107η + 3√(ηT). Every term is computed for the same ρ.
    T(ρ) is a finite number in [0,1], so there is no circularity: AM–GM,
    3√(ηT) ≤ T/2 + 9η/2, gives T ≤ 223η for each ρ. The supremum is taken only afterwards.
  - T is the right quantity: it is exactly what controls s_ω(Zb), the one half of s_ω(y) that
    is not already small.
  - Since √223 < 15, s_ω(y) ≤ 9√η. Applying the weighted estimate with u gives
    22 + 4 + 27 = 53.
- *⟨1⟩4.* Exchanging Z_a for q_a costs ≤ 12η: Φ is a contraction on hermitians and Jordan
  products with contractions are contractions. Exchanging the outer Φ for P costs ≤ δ·5/4 = 5η.
  This gives 22+12+5 = 39 and 53+12+5 = 70.
- *QED.*
  - Real polarization: q_{(r−s)/2} − q_{(r+s)/2} = r∘s − P(r∘s) = h, and (r±s)/2 are range
    contractions. This gives 2·39 = 78 and 2·70 = 140.
  - s_ω(h) ≤ 12√η, and ‖h‖ ≤ 1 + 5/4 = 9/4. Hence ‖P(h∘k)‖ ≤ 144η + 4(81/16)η = 164.25η ≤ 165η.
  - The scaling clause follows from multilinearity: the bound for P(b∘h_{r,s}) is trilinear in
    (b, r, s), and the other two are 4-linear.
- *Interface with n1-jordan.* Its remark consumes C₁ = 78 and C₂ = 140, which match. Its terms are:
  - P(h_{p,b}∘a), P(p∘h_{a,b}) and P(h_{a,a}∘v). Here p = P(a²) and v = P(a∘b) have norm
    ≤ 5/4, so these are covered by the scaling clause.
  - P((h_{a,a}∘b)∘a) = P(a∘(b∘h_{a,a})). This is the nested bound with u = a.

  n1-jordan's total (15/4)·78 + 140 + 52 = 484.5 ≤ 485 is consistent. The 165η bound is not
  consumed (nit 4).

**Numerics** (python3/numpy/scipy; scripts in the reviewer's scratchpad, reproducible from the
description below). All test maps are exactly positive and unital, and none is completely
positive.

Base positive idempotents E with nonzero holes:
- (A) M₄, H = C²⊕C²: E(X) = a ⊕ (0.8aᵀ + 0.1 tr(a)·1), where a is the top-left 2×2 block of X.
  The smallest eigenvalue of its Choi matrix is −0.7.
- (B) M₃, H = C²⊕C: E(X) = s ⊕ ⟨e|s|e⟩, with s = (a+aᵀ)/2 and e ∝ (1, 0.5+0.3i). Choi minimum
  −0.5.
- (C) M₆, H = C⁴⊕C²: a spin-factor compression. The top 4×4 block is projected in trace onto
  span{1, γ₁,…,γ₅}, where the γᵢ are five anticommuting symmetries. Then
  v = t1 + Σxᵢγᵢ ↦ v ⊕ (t1 + 0.6(x₁σx + x₂σy + x₃σz)). Choi minimum −0.5.

*Where the two rates differ.* Generic perturbations have η ∝ t, and then O(η) and O(√η) cannot be
told apart. So I used positive unital families that are tangent to the idempotents:
- Φ_t = N^{-1/2}[(1+tC)* E((1+tB)* X (1+tB)) (1+tC)] N^{-1/2}, with N the image of 1 and B, C
  random block-off-diagonal (C = 0 in half the trials);
- E∘Ad(e^{tG}) and Ad(e^{tG})∘E, with G anti-hermitian and off-diagonal.

For these families η ∝ t². An O(η) bound on holes then means ‖P(b∘h)‖ ∝ t², and an O(√η) bound
means ∝ t. In the table, η is computed for t = 0.04, 0.02, 0.01 and 0.005, with r, s, b, u and n
the worst of 150 random tuples. For each base, the exponent is the same in every trial; the
"(control)" rows are the non-positive check described below. The ratio column gives the observed
‖P(b∘h)‖/η, constant in t.

| family | trials | η ∝ | ‖P(b∘h)‖ ∝ | ‖P(u∘(b∘h))‖ ∝ | ‖P(u∘n)‖, n ∈ ker P ∝ | ‖P(b∘h)‖/η |
|---|---|---|---|---|---|---|
| (A) M₄ | 4 | t^2.00 | t^2.00 | t² | t^1.00 | 0.15–0.18 |
| (B) M₃ | 4 | t^2.00 | t^2.00 | t² | t^1.00 | 0.34–0.50 |
| (C) spin, M₆ | 2 | t^2.00 | t^2.00 | t² | t^1.00 | 0.31–0.33 |
| (A) M₄ (control) | 1 | t^2.00 | **t^0.99** | — | — | 2.4 → 19.6 |
| (B) M₃ (control) | 1 | t^2.00 | **t^0.99** | — | — | 3.9 → 32.2 |

- The ratios ‖P(u∘(b∘h))‖/η are constant, between 0.08 and 0.32.
- ‖P(u∘n)‖/√η is constant, between 0.36 and 1.06. So the general kernel estimate of astra-n3n4
  §3 is attained at order √η; only holes are doubly small.
- With r, s, b, u, n and ρ optimized by Nelder–Mead and Powell (family E∘Ad(e^{tG}) on (A) at
  t = 0.2, 0.1, 0.05):
  - ‖P(b∘h)‖/η = 0.37, 0.36, 0.36;
  - sup_ρ T/η = 1.87, 1.95, 1.92;
  - sup_ρ ω(h²)/η = 0.09;
  - ‖P(u∘n)‖/√η = 1.335, 1.332, 1.330, so ‖P(u∘n)‖/η doubles each time t halves.
- **Control.** Replace the positive family by E + tL, with L tangent (it maps the range of E into
  the kernel and the kernel into the range, and L(1) = 0) but *not* positivity-preserving. The
  negativity on pure inputs is of order t. Then η ∝ t² still, but ‖P(b∘h)‖ ∝ t^0.99, so
  ‖P(b∘h)‖/η grows like 1/t (rows marked "control"). The test therefore detects a √η rate when
  one is present. It also shows that exact positivity, through Kadison's inequality, is what
  removes the first-order term. η came from the cheap Choi-splitting upper bound in these scaling
  runs and from an optimized lower bound in the optimized runs; the two agree within 2%.

*Every inequality of the chain, at moderate η.* I tested six maps
(1−t)·E′∘Ad(V) + t·Ψ, where E′ is a unitarily conjugated copy of (A), (B) or (C), V is a random
near-identity unitary, and Ψ is a random decomposable positive unital map (containing a
transpose). Their η lies between 4.8·10⁻³ and 3.8·10⁻². Each had a certified upper bound
≤ 1/16 from Choi splitting. I sampled 60 random tuples per map. Here η is an optimized *lower*
bound on ‖Φ²−Φ‖, so the ratios are conservative.

| quantity | stated bound | largest observed / η (or /√η, or absolute) |
|---|---|---|
| ‖ΦZ_a‖ | 9η | 1.54 |
| ‖q_a−Z_a‖ | 12η | 1.57 |
| ‖q_a‖ | 5/4 | 0.97 |
| sup s_ω(q_a) | 6√η | 0.82 |
| ‖Φ(b∘Z_a)‖ | 22η | 1.16 |
| sup_ρ \|ω(b²∘Z_a)\| | 46η | 1.15 |
| sup_ρ T | 223η | 1.15 |
| ‖Φ(u∘(b∘Z_a))‖ | 53η | 1.06 |
| ‖P(b∘q_a)‖ | 39η | 0.35 |
| ‖P(u∘(b∘q_a))‖ | 70η | 0.41 |
| ‖P(b∘h)‖ | 78η | 0.19 |
| ‖P(u∘(b∘h))‖ | 140η | 0.31 |
| ‖P(h∘k)‖ | 165η | 0.21 |
| ‖h‖ | 9/4 | 0.77 |
| δ (sampled lower bound) | 4η | 0.96 |

No inequality was violated. The constants are loose by one to two orders of magnitude, which is
harmless.
