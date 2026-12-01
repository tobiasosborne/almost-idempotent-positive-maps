# Review of t2-bounded-dim — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5 (effort xhigh). Node file as of commit df6dd1f. Dictionary as of commit 1451e8a,
which restates the Archimedean condition on order-unit spaces. The cone is still closed and proper,
which is all the ordered clause uses, so nothing below is affected.

The statement is a labelled partial result: the modulus depends on the dimension and is not explicit,
as plan §5(3) permits. It matches the dag row ("[F2a] dim ≤ d ⇒ ω_d(ε)-isomorphic to a JB-algebra
(compactness), norm-only class; partial result") with no weakening. The ordered clause is an addition.

## Gaps
None.

## Nits
1. **QED, ordered modulus.** The first paragraph of `t2-class-unit` (its step ⟨1⟩1) gives norm-only defect
   ε, not 2ε, for a nonzero ordered ε-JB-algebra. So ω_d(ε) is enough. ω_d(2ε) is correct because
   ω_d is nondecreasing, but it is looser than it needs to be. Also note that the node uses only that first
   paragraph of `t2-class-unit`, not the part that makes the unit exact. I checked that paragraph
   independently (see Checked); it is correct.
2. **⟨1⟩4, "dictionary error".** `b(A)` is the infimum of "dictionary errors", but that term is not
   defined. State it once: the dictionary error of `v` is the least δ for which `v` is a δ-isomorphism,
   i.e. max{sup_{‖x‖=1} |‖v x‖ − 1|, sup_{‖x‖=‖y‖=1} ‖v(x)v(y) − v(xy)‖}. For a fixed map this least
   δ is attained, because the conditions are closed in δ.
3. **⟨1⟩2, Jordan identity.** HOS 2.4.1 (2.30) writes the identity as a∘(b∘a²) = (a∘b)∘a². The
   dictionary writes it as (x²y)x = x²(yx). The two forms are equivalent once commutativity holds. Say
   so in one clause where the node says "precisely the conditions of HOS Definitions 3.1.3–3.1.4".
4. **⟨1⟩4, ω_d(0) = 0.** "Step ⟨1⟩2 applied at zero defect" is roundabout. Say directly that the
   axioms with zero defect are the JB axioms: the product bound with x = y gives ‖x²‖ ≤ ‖x‖², and
   together with the square bound this gives equality; ex = x and ‖e‖ = 1 hold exactly. So the
   identity map is a 0-isomorphism.
5. **Advisory for later use (not a gap here).** The dag says `t2-coord-rigidity` will identify rank-three
   corners "via bounded-dim with H₃(𝕂)". That use needs more than this node gives:
   - The corner is only approximately unital, with a δ-idempotent as its unit, so its defect must be
     re-estimated before this node applies.
   - Naming *which* J it is, and matching a given near-frame p₁, p₂, p₃ to the diagonal idempotents
     of J, needs a version with marked elements.

   The same compactness proof gives such a version: carry the marked elements along as extra
   convergent data in ⟨1⟩1. The prover of `t2-coord-rigidity` should state the marked version as its own
   step, not cite this statement as it stands.

## Checked
- **HOS Definitions 3.1.3–3.1.4.** Read from the scanned PDF (book pp. 75–76), not only the markdown
  extraction. A Jordan Banach algebra is a real Jordan algebra (2.4.1: commutative, (2.30)) with a
  complete norm and ‖a∘b‖ ≤ ‖a‖‖b‖. A JB-algebra adds (i) ‖a²‖ = ‖a‖² and (ii) ‖a²‖ ≤ ‖a² + b²‖.
  The norm-only axioms at ε = 0 give all of these:
  - the product bound;
  - ‖x²‖ ≥ ‖x‖² from the square bound, and ‖x²‖ ≤ ‖x‖² from the product bound with y = x;
  - ‖x²‖ ≤ ‖x² + y²‖ exactly, since the ε(‖x‖² + ‖y‖²) term vanishes;
  - exact commutativity and the Jordan identity;
  - ex = x and ‖e‖ = 1;
  - completeness, from finite dimension.

  The converse needs the algebra to be nonzero, which the node says: ‖e‖ = ‖e‖² gives ‖e‖ ∈ {0, 1}.
- **⟨2⟩1 (Auerbach normalisation).** Replacing b_i by x multiplies the determinant by the i-th coordinate
  c_i of x. Maximality then gives |c_i| ≤ 1 on the unit ball, which is ‖x‖_∞ ≤ N(x). The triangle
  inequality with N(b_i) ≤ 1 gives N(x) ≤ ‖x‖_1. The maximum exists and is positive, since the ball is
  compact and contains a basis. Checked numerically on 30 random symmetric polytope norms on ℝ³, with the
  maximum taken over all triples of vertices: max ‖c‖_∞/N = 0.9996 and max N/‖c‖_1 = 1.0000.
- **⟨2⟩2 (limits).** The N_n are 1-Lipschitz for ‖·‖_1 and at most 1 on its compact unit ball, so
  Arzelà–Ascoli applies. The limit is a seminorm squeezed between ‖·‖_∞ and ‖·‖_1, hence a norm.
  Homogeneity gives uniform convergence on bounded sets. Product coefficients satisfy
  |coord(b_i b_j)| ≤ N_n(b_i b_j) ≤ 1 + ε_n, and the coordinates of e_n are at most N_n(e_n) ≤ 1 + ε_n.
  There are finitely many bounded coefficients, so Bolzano–Weierstrass gives a convergent subsequence.
- **⟨1⟩2 (passage to the limit).** For fixed x, y, the nested products under M_n converge coefficientwise
  to those under M. Also N_n(z_n) → N(z), since |N_n(z_n) − N(z)| ≤ ‖z_n − z‖_1 + sup over a bounded
  set of |N_n − N|. Each ε_n-defect inequality therefore passes to the limit at defect 0. This includes
  ex = x, from ‖e_n x − x‖ ≤ ε_n‖x‖, and N(e) = 1.
- **⟨1⟩3 (comparison maps).** v_n x = x + f(x)(e_n − e) with f(e) = 1 gives v_n e = e_n exactly, so
  v_n is unital in the dictionary's sense. It is a bijection for large n, since v_n → I. The norm error
  is at most ‖(v_n − I)x‖_1 + sup_{N(x)=1} |N_n − N| → 0; the set {N = 1} is ‖·‖_1-bounded because
  ‖x‖_1 ≤ m‖x‖_∞ ≤ m N(x). The multiplicative error is controlled by the coefficients of the bilinear map
  M_n(v_n·, v_n·) − v_n M(·,·), which tend to 0, together with ‖x‖_∞ ≤ N(x) ≤ 1 and N_n ≤ ‖·‖_1.
  The approximate unit is handled correctly: the limit e is an exact unit of norm 1, and the
  comparison map sends it exactly to e_n. Numerically, on the spin factor S_2 with a 1/n commutative
  bilinear perturbation and e_n = e + O(1/n), the norm and multiplicative errors were
  (0.31, 1.04), (0.037, 0.10), (0.0037, 0.010) and (0.00038, 0.00098) for n = 10, 10², 10³, 10⁴. They
  decay like 1/n, as expected.
- **⟨1⟩4 (finiteness and the modulus).** For the fallback map v(x) = x₁e_A + Th from ℓ_∞^m:
  - it is unital and bijective when e_A ≠ 0;
  - its norm is ‖v‖ ≤ (1 + t) + ½ · 2 = K, using ‖h‖_∞ ≤ 2‖x‖_∞ and ‖e_A‖ ≤ 1 + t;
  - its multiplicative error is at most (1 + t)K² + K;
  - that number is at least K ≥ 2 > 1, so it also covers both norm conditions (the lower one holds
    trivially).

  Numerically, into S_2 with t = 0: multiplicative error 2.80 and norm ratio 1.99, against the bounds
  6 and K = 2. ω_d(t) = t + sup b(A) is finite and nondecreasing, and the slack t makes the infimum
  attainable within ω_d(t). The proof by contradiction that ω_d(t) → 0 correctly uses that
  ⟨1⟩1–⟨1⟩3 apply to every sequence with ε_n → 0, through a subsequence. For ε < 1, ‖e_A‖ ≥ 1 − ε > 0
  puts A in the class with e_A ≠ 0, which also rules out dim A = 0.
- **Remark.** ℝ with zero product, e = 0 and ε = 1 satisfies every norm-only axiom: ‖ex − x‖ = |x| ≤ |x|
  and |‖e‖ − 1| = 1 ≤ 1. A bijection cannot send a nonzero unit to 0. So the hypothesis e_A ≠ 0 is
  needed.
- **Ordered clause, via `t2-class-unit` ⟨1⟩1.** Re-derived independently:
  - the closed cone gives x² + y² ≤ ‖x² + y²‖e;
  - subtracting y² ≥ −ε‖y‖²e, together with x² ≥ −ε‖x‖²e, gives ‖x²‖ ≤ ‖x² + y²‖ + ε(‖x‖² + ‖y‖²);
  - properness of the cone and e ≠ 0 give ‖e‖ = 1;
  - ex = x exactly, and the other three axioms are shared with the norm-only class.

  So a nonzero ordered ε-JB-algebra is a norm-only ε-JB-algebra with e_A ≠ 0. ⟨1⟩4 then applies for
  every ε ≥ 0, and the same product, norm and unit make the map a δ-isomorphism in the dictionary sense.
  This clause is sound even though `t2-class-unit` is still in review, because it rests only on the step
  re-derived here.
- **Lamport structure.** Steps are numbered and justified by earlier steps and named references, and there
  is a QED step. No constant is claimed to be universal. The title and the remark label the result partial
  and non-effective.

Scripts: `/tmp/claude-1000/-home-tobias-Projects-almost-idempotent-positive-maps/09ea0603-fda8-4cac-a94d-359b2e445b04/scratchpad/bd_check.py`
and `bd_check2.py` in the same folder.
