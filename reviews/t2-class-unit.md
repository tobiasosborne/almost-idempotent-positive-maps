# Review of t2-class-unit — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5 (xhigh). Node read: `nodes/t2-class-unit.tex` (draft); dictionary version 1
(ordered and norm-only ε-JB-algebras, order-unit space as amended in 1451e8a, δ-isomorphism);
dag row t2-class-unit; plan ⟨1⟩3⟨2⟩3 and ⟨1⟩4. Source checked: `refs/kitaev-2405.02434/approximate_algebras.tex`,
Proposition `prop_unit` (printed as Proposition 4.1 in the PDF) and conditions (2.6)–(2.7).

The statement matches the dag row exactly and is stronger than the dictionary's remark (ordered ⊂ norm-only
with the *same* ε, not 2ε). Every step is correct and every constant is explicit and dimension-free.

## Gaps
None.

## Nits
1. **Step ⟨1⟩1, positivity of e.** The proof uses "e is a nonzero positive order unit", but the dictionary's
   order-unit-space entry does not say e ∈ V₊. (Without it the definition admits degenerate cases. For example,
   V = ℝ with e = −1 makes the infimum −∞.) One line makes this self-contained. Exact unitality and square
   positivity give e = e² ≥ −ε‖e‖²e, so (1+ε‖e‖²)e ≥ 0 and e ≥ 0. Alternatively, add "e ∈ V₊" to the dictionary
   entry; that is the orchestrator's call.
2. **Step ⟨1⟩1, order-unit norm is a norm and is attained.** "Closedness of the cone gives x²+y² ≤ re" is
   right. It uses the fact that the set of admissible λ is closed. Say so, and note that the order-unit norm is a
   genuine norm (proper cone plus the Archimedean property, HOS 1.2.1). That norm is what makes A a
   finite-dimensional Banach space, as the norm-only definition requires. It is standard but currently left implicit.
3. **QED, direction of the isomorphism.** Only old→new is stated. Downstream nodes will transfer results back
   from the exact-unit algebra to the original, so add that the inverse (identity new→old) is also a
   2ε-isomorphism. Its norm ratio is s ∈ [1−ε, 1+ε]. Its multiplication coefficient is
   ε(1+ε)s²/(1−ε) ≤ ε(1+ε)³/(1−ε) ≤ 1.63ε for ε ≤ 1/8 (checked below).
4. **Step ⟨1⟩5.** The actual constant is s³ + 6M³ ≤ (9/8)³ + 6(81/56)³ = 19.58. The proof says this. The
   "(ε > 0)" / weak-inequality sentence is unnecessary, because "≤ 19.6ε ≤ 20ε" covers ε = 0.
5. **Statement, part 1, "hence also 2ε".** Add the word "monotone": every norm-only axiom weakens as ε grows.
6. **Remark.** The citation (Kitaev Prop. 4.1, conditions (2.6)–(2.7)) is correct. It might be worth saying that
   Kitaev's construction differs: it replaces the unit by an exact idempotent J near I and inverts L_J, R_J on the
   inputs, whereas this node keeps e and rescales the norm. (For the orchestrator: plan ⟨1⟩3⟨2⟩3 says
   "analogue of Kitaev Prop. 5.1"; the source numbers it 4.1.)

## Checked
- **Ordered ⊂ norm-only, same ε (step ⟨1⟩1).** The bounds −ε‖x‖²e ≤ x² and x² = (x²+y²) − y² ≤ (r + ε‖y‖²)e
  give ‖x²‖ ≤ max(r + ε‖y‖², ε‖x‖²) ≤ r + εS. That is the sum-of-squares axiom with the same ε. ‖e‖ = 1 holds
  because (λ−1)e ≥ 0 with λ < 1 would put e in V₊ ∩ −V₊ = {0}. The unit axioms hold exactly. The product,
  square-lower and Jordan axioms are verbatim. The nonzero qualifier is needed and correctly justified: A = {0}
  has ‖e‖ = 0.
- **Exact unit (step ⟨1⟩2).** Bilinearity and commutativity are preserved by applying a linear map to the output,
  and e⋆x = L_e⁻¹L_e x = x. The Neumann bounds ‖L_e⁻¹‖ ≤ 1/(1−ε) and ‖L_e⁻¹ − id‖ ≤ ε/(1−ε) follow from
  ‖L_e − id‖ ≤ ε. Linear operator norms are invariant under the rescaling ‖·‖' = ‖·‖/s.
- **Scaling (step ⟨1⟩3).** Bilinear norms pick up a factor s: (‖B‖/s)/(‖x‖‖y‖/s²). So M = s(1+ε)/(1−ε) and
  d = εM. At ε = 1/8: M ≤ 81/56. Also M − 1 ≤ ε(3+ε)/(1−ε) ≤ 4ε, which holds whenever ε ≤ 1/5.
- **Square axioms (step ⟨1⟩4).** The rescaled lower bound is s(1−ε)(‖x‖')², and s(1−ε) − d ≥ 1 − 3.5ε + ε²
  ≥ 1 − 4ε. The rescaled sum-of-squares bound has coefficient sε, and applying the d-bound three times gives
  sε + 2d ≤ 4.02ε ≤ 5ε.
- **Jordan defect (step ⟨1⟩5).** I wrote out the telescoping explicitly for the monomial (x²y)x. The three
  differences are q(q(D(x,x),y),x), q(D(p(x,x),y),x) and D(p(p(x,x),y),x), each at most dM²‖x‖'³‖y‖'. The same
  holds for x²(yx). The old defect rescales to s³ε by homogeneity of degree four. Total s³ε + 6εM³ ≤ 19.58ε.
- **2ε-isomorphism (QED).** The identity fixes e. |1/s − 1| ≤ ε/(1−ε) ≤ 8ε/7. The multiplication error is
  ‖(L_e⁻¹ − id)(xy)‖/s ≤ ε(1+ε)/(s(1−ε)) ≤ (72/49)ε, using old input norms and the new output norm as the
  dictionary's δ-isomorphism requires.
- **Remark example.** ℝ with e = 1−ε satisfies all norm-only axioms with defect ε, and any unital map to a
  norm-one unit has norm at least 1/(1−ε). Correct.
- **Numerics.**
  - Constant grid (reviewer scratch script, not in the repo): every inequality of steps ⟨1⟩3–QED was checked on a grid over
    ε ∈ (0, 1/8] and s ∈ [1−ε, 1+ε]. All hold. The binding ones are M ≤ 81/56 and the 72/49 coefficient, both
    tight at ε = 1/8, s = 1−ε. Worst Jordan coefficient: 19.58.
  - Toy algebra (reviewer scratch script, not in the repo): the spin factor S₂ with norm |a| + |v|, product perturbed by a random
    symmetric bilinear map of size ε₀ ∈ {0.002, 0.01, 0.03}, and designated element e = (1,0,0) + O(ε₀).
    e⋆x = x holds to 1e-16. The values of ‖L_e⁻¹ − id‖, the multiplication error and the new product norm (taken
    as a supremum over extreme points of the ball) all lie within the stated bounds. For example, at ε₀ = 0.03 the
    multiplication error is 0.025 against a bound of 0.044, and the product norm is 1.048 against 1.12.
