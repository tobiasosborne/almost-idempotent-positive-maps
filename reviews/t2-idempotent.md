# Review of t2-idempotent — round 1
Verdict: FIX NEEDED

Reviewer: Claude Opus 5.5 (xhigh). Node read: `nodes/t2-idempotent.tex`, the restated version for the norm-only
class; older reviews of the ordered version are ignored. Dictionary version 1 (norm-only ε-JB-algebra). Dag
rows t2-idempotent, t2-class-unit and t2-frame-merge. Plan ⟨1⟩4⟨2⟩1. Dependency `nodes/t2-class-unit.tex` (reviewed
in parallel, ACCEPT). I also looked at how `explore/frame-coordinatise.md` uses "plan ⟨2⟩1".

**The mathematics of steps ⟨1⟩1–⟨1⟩3 is correct, and every constant is explicit and universal.** That covers
the topological existence of v, the norm-only exclusion of κ ≤ 0, the threshold ε ≤ 1/4, and the bound
max{‖p‖, ‖q‖, ‖e−2p‖} ≤ 1 + 4ε/3. The one gap is the statement's scope: what the node proves is narrower than
what the dag row and plan claim, and the declared dependency is never used.

## Gaps
1. **Statement versus dag row and plan: exact unit only; the approximate-unit case is neither proved nor stated.**
   - **What the node proves.** The statement assumes an *exact* unit (ex = x for all x). The idempotents it
     produces are exact for that product.
   - **What the dag row and plan claim.** The dag row reads "every norm-only ε-JB-algebra of dim > 1 (ε ≤ ε₀) has
     an exact nontrivial idempotent". In dictionary version 1 a norm-only algebra has an *approximate* unit. Plan
     ⟨1⟩4⟨2⟩1 is explicit: "(approximate unit allowed) contains an exact nontrivial idempotent of its own product".
   - **The dependency is unused.** t2-class-unit is listed "for reduction to an exact unit", but no step invokes
     it.
   - **Why the reduction does not close this by itself.** t2-class-unit changes the product to x⋆y = L_e⁻¹(xy)
     and the norm to ‖·‖/‖e‖. An exact idempotent of ⋆ is therefore *not* an exact idempotent of the original
     product.
   - **Why it matters downstream.** Corners have approximate units (plan ⟨1⟩1⟨2⟩2, ⟨1⟩4⟨2⟩2). t2-frame-merge
     ("an exact idempotent of a corner A_ii") and the ⟨2⟩1 / ⟨1⟩5 steps of `explore/frame-coordinatise.md` both
     take "an exact idempotent" inside such a corner. If the node were accepted with the current dag row, the dag
     would record a claim that has not been proved.
   - **Fix.** Add one step or corollary that carries out the reduction and states exactly what it yields. All of
     the following is immediate from t2-class-unit and this node. Let (A, ·, ‖·‖, e) be a norm-only ε-JB-algebra
     with dim A > 1 and ε ≤ 1/80, so that 20ε ≤ 1/4 and ε ≤ 1/8. Apply the node to (A, ⋆, ‖·‖/s), where s = ‖e‖.
     This gives p, q with p⋆p = p, q⋆q = q, p⋆q = 0 and p + q = e. Since xy = L_e(x⋆y) exactly, in the
     **original** product:
     - pq = 0 exactly, p + q = e;
     - p² = ep and q² = eq, hence ‖p² − p‖ ≤ ε‖p‖: p is an ε‖p‖-idempotent, not an exact one;
     - the norm bounds become s·[…], for example ‖r‖ ≤ (1+ε)(1 + 80ε/3); or sharper, using ‖e‖' = 1.

     Then either (a) the orchestrator restates the dag row and plan ⟨1⟩4⟨2⟩1 to say "exact for the exact-unit
     product ⋆; a δ-idempotent of the original product with pq = 0 exactly". Downstream already works with
     δ-idempotents (t2-peirce), so this should suffice; t2-frame-merge and the frame-coordinatise draft must be
     read against it. Or (b) the prover proves the stronger "exact idempotent of the original product" claim.
     That is genuinely harder: the equation p² = p is degenerate along the Peirce-½ directions, since
     2L_p − 1 is singular there, so the implicit function theorem does not apply directly. I recommend (a).

## Nits
1. **Dictionary terms (Rule 1).** "Exact unit" (ex = x for all x, with |‖e‖ − 1| ≤ ε still in force) and
   "nonscalar" (not in ℝe) are used but not defined in the dictionary or the node. Define them, or add them to
   the dictionary.
2. **Step ⟨1⟩2, κ ≠ 0.** The proof excludes κ < 0 and then says "Thus κ > 0". The case κ = 0 is excluded
   because ‖y²‖ = |κ|‖e‖ > 0. Say so in one clause.
3. **Step ⟨2⟩2, case dim V = 1.** Spell out that F(v) ∈ V ∩ v^⊥ = {0}, so F vanishes everywhere.
4. **Step ⟨2⟩2, the mod-2 transfer.** The argument is correct. To make "lift a triangulation" concrete, take a
   centrally symmetric triangulation of Sⁿ whose antipodal quotient is a simplicial complex. One example is the
   second barycentric subdivision of the boundary of the (n+1)-dimensional cross-polytope. Then c is simplicial
   and exactly 2-to-1 on top simplices. Alternatively, cite a textbook statement ("an even self-map of Sⁿ has
   even degree") after reading it locally. Do not cite it from memory.
5. **Sharper constants available.**
   - The proof actually gives ‖r‖ ≤ 1 + 7ε/6.
   - With ‖e‖ = 1, which is what t2-class-unit delivers, ‖s‖ ≤ (1−ε)^{-1/2}.
   - Existence needs only ε < 1/3; ε ≤ 1/4 is used only for the factor 4/3.

   Optional, but worth recording so that downstream thresholds are not over-tightened.
6. **Optional remark.** The Jordan-identity axiom is never used. The proof needs only bilinearity, commutativity,
   the exact unit, the square lower bound, the sum-of-squares axiom (to rule out κ < 0) and the product bound (for
   the lower bound on ‖r‖). Noting this makes clear which axioms the first idempotent rests on.

## Checked
- **⟨2⟩1.** F is continuous by finite-dimensional bilinearity. It is even because π((−v)²) = π(v²) and the term
  ⟨π(v²), −v⟩(−v) equals ⟨π(v²), v⟩v. It is tangent because ⟨F(v), v⟩ = ⟨π(v²), v⟩(1 − ⟨v, v⟩) = 0 on S.
- **⟨2⟩2.** I worked through the topological argument for n = dim V − 1 ≥ 1:
  - a nonvanishing F normalizes to an even f : S → S with f(v) ⊥ v;
  - cos t·v + sin t·f(v) stays on S, because f(v) ⊥ v and both are unit vectors, so f ≃ id and f_* = id on
    H_n(Sⁿ; ℤ/2) = ℤ/2;
  - evenness gives f = f̄∘c with f̄ continuous, c being a quotient map;
  - c_*[Sⁿ]₂ = 2[ℝPⁿ]₂ = 0, so f_* = 0, a contradiction.

  The argument is valid for every n ≥ 1, odd or even. Evenness is essential: v ↦ Jv on S¹ or S³ is a
  nonvanishing tangent field, but it is odd. The hypotheses are only that F is continuous, even and tangent;
  nothing algebraic is used.
- **QED⟨2⟩.** At a zero, π(v²) = βv with β = ⟨π(v²), v⟩, so v² − βv ∈ ℝe, that is v² = αe + βv. And v ∈ S ⊂ V
  with V ∩ ℝe = {0}, so v is nonscalar.
- **⟨1⟩2.** y = v − βe/2 gives y² = v² − βv + (β²/4)e = κe, using ev = v and e² = e (exact unit). y ≠ 0, so
  ‖y²‖ ≥ (1−ε)‖y‖² > 0.

  If κ < 0, then z = √(−κ)e satisfies z² = −y². The sum-of-squares axiom with (x, y) = (y, z) and the square lower
  bound for y and z give ‖y²‖ ≤ ε(‖y‖² + ‖z‖²) ≤ 2ε/(1−ε)·‖y²‖ (‖z²‖ = ‖y²‖). For ε ≤ 1/4 the coefficient is
  ≤ 2/3 < 1, a contradiction; in fact any ε < 1/3 suffices. This is the genuinely new norm-only argument, and it is
  correct.

  Sanity check: ℂ as a real algebra has κ < 0 for v = i, and it violates the sum-of-squares axiom unless ε ≥ 1/2
  (x = 1, y = i). This is consistent with the argument.
- **⟨1⟩3.** p² = (e + 2s + e)/4 = p, q² = q, pq = (e − s²)/4 = 0, and p + q = e. p, q ≠ 0 because s ≠ ±e.
  - ‖r‖ = ‖r²‖ ≤ (1+ε)‖r‖² gives ‖r‖ ≥ 1/(1+ε).
  - ‖e‖ = ‖s²‖ ≥ (1−ε)‖s‖² gives ‖s‖ ≤ √((1+ε)/(1−ε)) = √(1 + 2ε/(1−ε)) ≤ 1 + ε/(1−ε) ≤ 1 + 4ε/3 for ε ≤ 1/4.
  - ‖r‖ ≤ (1 + ε + 1 + 4ε/3)/2 ≤ 1 + 4ε/3.
  - ‖e − 2p‖ = ‖s‖.

  All verified, including at the endpoint ε = 1/4, where √(5/3) = 1.291 ≤ 4/3.
- **Numerics.**
  - Random algebras: least-squares search for zeros of F on 10 random unital commutative algebras for each
    dim V = 2,…,8 (random symmetric bilinear π(v²)). A zero was found every time, to a residual of 1e-15,
    including the cases where the sphere is odd-dimensional.
  - Perturbed spin factor: S₃ with exact unit, its product on V×V perturbed by a random term of size up to 0.2.
    The construction gives κ ≈ 1 > 0; p² = p and pq = 0 hold to optimizer precision; and ‖p‖, ‖q‖, ‖s‖ ≈ 0.99–1.02
    lie within the stated bounds.
- **Identity xy = L_e(x⋆y)**, used in Gap 1's fix: immediate from the definition of ⋆ in t2-class-unit. So
  p⋆q = 0 implies pq = 0, and p⋆p = p implies p² = ep.
