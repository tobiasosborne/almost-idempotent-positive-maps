# Review of t2-assembly — round 1
Verdict: ACCEPT

Scope. This verdict covers only the reduction in `nodes/t2-assembly.tex`: N2 follows from its
inputs. **N2 itself is not proved.** It is proved only once every input listed under "What N2 is
conditional on" below is accepted. Reviewer: Claude Opus 5.5 (prover Astra).

## Gaps
None. Every step's claim is true and is justified from the cited inputs. The points below are
presentation and bookkeeping. Nits 1–3 should still be fixed before the summary quotes the node.

## Nits
1. **Statement, hypotheses.** The statement says "plan version 2" (the plan is now version 3,
   final). It also says "assume the class and exact-unit first-idempotent lemmas", but
   `t2-class-unit` and `t2-idempotent` are now accepted, so they are no longer assumptions. List the
   real hypotheses instead: C-reset, B-reset, and the drafts `t2-uniformity`, `t2-links` and
   `t2-blocks`. The `dag.md` row lists only t2-blocks and the two resets under "depends on", but
   ⟨1⟩2 uses `t2-uniformity` (corner limits, representative test) and `t2-links` (dimension
   additivity, E_{S,T}=0) directly. Add both, plus `t2-class-unit` (used in ⟨1⟩1 and ⟨1⟩3).
2. **Lamport structure.** The binary-tree argument is numbered ⟨2⟩1 inside ⟨1⟩2, but it is not
   part of the proof of ⟨1⟩2: it is a separate step that uses ⟨1⟩2. Make it ⟨1⟩3 with an explicit
   invariant: *every tree vertex S carries a unital bijective RDh-isomorphism J_S → B_S, with
   J_S = ⊕_{I⊆S} J_I.* Then renumber the return-to-A_0 step as ⟨1⟩4.
3. **The claim of ⟨1⟩2 needs its quantifiers.** "A uniform positive threshold for merging" leaves
   "merging" undefined. State it as follows. There is h₂ > 0, depending only on R, D and τ, such
   that for every h ≤ h₂, every A, every maximal reset diagonal, every pair S, T of disjoint
   nonempty unions of components, every pair of exact finite-dimensional J_S, J_T, and every pair
   of unital bijective RDh-isomorphisms u : J_S → B_S, v : J_T → B_T, the map w is a bijective
   τ-isomorphism J_S ⊕_∞ J_T → B_{S∪T}. Here the errors of w are measured in B_{S∪T}'s own
   (modified) product and its inherited norm, which is what B-reset needs. The proof already does
   all of this: the corner products agree with the ambient one in the limit by the Dh comparison
   in t2-uniformity, E_{S_n,T_n} = 0 at each stage, and injectivity (from the lower norm bound)
   plus equal dimensions gives a bijection. But the claim should say it.
4. **Name the reset constants.** Give t_B explicitly: with K = 10^300003, t_B = 10⁻⁴K⁻² =
   10^-600010. Note that B-reset's output and radius are monotone in K, so the worst K serves every
   source J; that is what makes one universal pair (R_B, t_B) legitimate for sources with or
   without Albert summands. Also give R_C and t_C: 10^311 and 10^-320 from `t2-reset-linf`, or the
   values of `t2-reset-linf-alt` if that draft is used instead. These enter only D and ε_*, never
   the final constant.
5. **QED.** The phrase "any small target-defect thresholds in the reset inputs, at defect Dh" is
   too vague. C-reset is applied in A at defect h, not Dh. Its draft's proof needs a working
   Jordan defect ≤ 10^-300. B-reset as drafted needs no target-defect threshold beyond its input
   radius. Say also where RDh < τ is used: it gives RDh ≤ 1/4 for the bound ‖α_n‖ ≤ 2 in t2-blocks
   ⟨1⟩4. "Half the minimum" is unnecessary, since every condition is monotone in ε.
6. **⟨1⟩3.** "Onto the entire original A_0 (the full corner)" is misleading: A_0 is the whole
   algebra, whose designated element e is only an approximate unit. B-reset handles that case
   (explore/reset-bijective.md §6 ⟨2⟩1, ‖B(e,x)‖ ≤ 4ε‖x‖); cite it. The bound on the first term
   also uses ‖L_e‖ ≤ 1+ε, which is not named; only ‖L_e − I‖ ≤ ε is. Worth a sentence: without the
   final reset, f is already a 2(20R_B+1)ε-isomorphism into A_0. The last reset only improves the
   constant to R_B.

## Checked
- **⟨1⟩1 setup.** R, τ, b and D agree with `t2-uniformity` and `t2-blocks`. τ = min(1/4, t_C/2,
  t_B/2) satisfies the plan's precision τ ≤ δ₀ for both resets. B_{[r]} = A and Q_{[r]} = I,
  per t2-uniformity ⟨2⟩1.
- **⟨1⟩2 merge (the item asked about).** Every claim checked:
  - Unit: Q_{S∪T}(p_S+p_T) = Q_{S∪T}p_{S∪T} = p_{S∪T}, by linearity of the diagonal and
    Q_S p_S = p_S.
  - Norm: ‖w‖ ≤ 320 · 2(1+RDh) in the max norm.
  - Limit: [u_n] is isometric. It is multiplicative for the ambient product, because the error
    is ≤ RDh_n + Dh_n(1+RDh_n)² → 0. It is onto U_{[p_S]}A_𝒰 by bounded inverses and the corner
    identification in t2-uniformity.
  - [p_S] ⊥ [p_T]. Products across the two orthogonal corners vanish. The sum of the two corners
    has max norm, by successive squares in the exact limit. It lies in U_{[p_S]+[p_T]}A_𝒰, where
    U_{[p_S]+[p_T]} = [Q_{S∪T}] acts as the identity.
  - Hence [w_n] is an isometric homomorphism, and the representative test gives a τ-inclusion
    on a member of 𝒰.
  - Bijectivity: S, T are unions of components, so all cross links vanish. t2-links ⟨2⟩1 then
    gives dim E_{S,T} = Σ dim E_ij = 0, so dim B_{S∪T} = dim B_S + dim B_T = dim J_S + dim J_T.
    An injective map between spaces of equal dimension is bijective, so B-reset applies.
- **No depth dependence (the item asked about).** The merge threshold needs only input error
  ≤ RDh → 0 along the failure sequence. Its quantifiers range over all admissible S, T, u, v at
  once. B-reset's output, 4096K·(target defect), depends only on the target's defect, not on the
  input error δ. Every B_{S∪T} is formed directly in A with defect ≤ Dh. So each vertex returns
  to R_B·Dh ≤ RDh. I looked for a per-level factor in the norms (‖u‖ ≤ 1+RDh each time), the
  radius (τ is fixed) and the corner defects, and found none. No closeness to the previous map
  is used (Rule R(3)).
- **Root.** B_{[r]} = A has defect h, so the root reset gives R_B h. This also holds with a
  single component, since t2-blocks' last reset then lands in B_{[r]} = A.
- **⟨1⟩3, return to (A_0, original product, original norm) (the item asked about).**
  - The identity f(x)f(y) − f(xy) = L_e(f(x)⋆f(y) − f(xy)) + (L_e − I)f(xy) is correct.
  - The bounds hold: norm distortion ≤ ε + (1+ε)ρ, and product error
    ≤ a((1+ε)ρ + ε(1+ρ)) ≤ 2(ρ+ε) for ε ≤ 1/8.
  - f(1_J) = e is the designated element of A_0, so f is unital in the dictionary sense. A
    B-reset into A_0 at defect ε then gives R_B ε.
  - Numerics (script in the reviewer's session scratchpad, which may be cleared:
    `/tmp/claude-1000/-home-tobias-Projects-almost-idempotent-positive-maps/d5b3e257-19e5-4a82-af8e-1a00d60d2c5b/scratchpad/step3.py`;
    300 random trials): random commutative perturbations of
    ℓ_∞³ with approximate unit e, ε taken as max(‖L_e − I‖, ‖L_e‖ − 1, |‖e‖ − 1|), and random
    unital f. Exact operator norms on ℓ_∞ (vertex sup; lower bound by a linear program over the
    faces of the cube). Both bounds hold in every trial, the worst ratio of actual to bound is
    0.998, so they are essentially sharp, and both stay ≤ 2(ρ+ε).
- **Threshold (the item asked about).** ε_* is universal and non-effective. It comes from the
  fixed-tolerance contradiction arguments:
  - t2-uniformity ⟨1⟩3 (a maximal diagonal has scalar singleton corners) and ⟨2⟩2 (corner
    limits);
  - t2-links: ‖F² − F‖ = o(1) for the rounding, the dimension identities, transitivity, and the
    3/4-clique identification;
  - t2-blocks: testing the rank-two hypotheses, the size-3 case via the d = 27 compactness of
    t2-bounded-dim, and the whole-column extension;
  - the merge, ⟨1⟩2 here.
  Each such argument has a fixed tolerance τ and fixed R, D. None depends on rank, dimension,
  number of components or tree depth.
- **Ultraproduct transfers (the item asked about).** In this node there is exactly one: w_n on
  the growing domain J_{S_n} ⊕ J_{T_n}. It is an explicit, uniformly bounded formula in the
  finite-stage data (u_n, v_n, Q_{S∪T}). The limit is used only to evaluate ultralimits of norms
  and infima of these explicit maps (near-maximisers and near-minimisers, t2-uniformity ⟨2⟩1).
  Surjectivity comes from a finite-stage integer dimension count. Nothing is lifted out of the
  infinite-dimensional limit, so there is no gap. Spot-check of the inputs: the transfers I read
  in t2-uniformity, t2-links and t2-blocks are either explicit formulas (the enlarged diagonal,
  H_{S,T}, the extension formula F_n) or on a fixed domain (dimension ≤ 27, the 3/4-cliques).
  Their own reviews decide them.
- **Plan precisions.** Every reset is unital in and unital out. B-reset is used only on
  bijections onto a corner or onto A or A_0, at input τ ≤ t_B/2. The only non-bijective reset is
  C-reset on the maximal diagonal (t2-uniformity ⟨1⟩3). No displacement estimate is used.
- **Statement against `dag.md` and the plan.** Matches ⟨1⟩4⟨2⟩10. The final constant is R_B ≤ R
  (the plan says Rε), with no weakening. The non-effective threshold is labelled, as advisor
  ruling (3) requires. Every term is from dictionary v1; the "δ-isomorphism" does not require
  positivity.

## What N2 is conditional on (precisely)
The node gives: there is a universal, non-effective ε_* > 0 such that every finite-dimensional
norm-only ε-JB-algebra with ε ≤ ε_* is R_B ε-isomorphic to a finite ℓ_∞-sum of ℝ, spin factors,
H_m(ℝ/ℂ/ℍ) and H₃(𝕆). R_B = 4096·10^300003; this also covers the ordered class through
t2-class-unit. It holds only if all of the following are accepted:
1. **C-reset**, `t2-reset-linf`. Draft, no review yet. Plan status open, high risk; this is the
   critical lemma. An independent second draft is `t2-reset-linf-alt` (explore/creset-exact.md).
   It is used once, unital, on the maximal diagonal in A. R_C enters only D and ε_*.
2. **B-reset**, `t2-reset-bijective`. It exists only as `explore/reset-bijective.md`: there is no
   `nodes/t2-reset-bijective.tex` and it has not been reviewed. It is used at every block, every
   merge, the root and the return to A_0, and its R_B is the final constant. Its Albert part (§5,
   K = 10^300003) cites Schafer, *Standard algebras*, Thm. 4, which is **not in `refs/`**, against
   the references rule in CLAUDE.md. Without §5, B-reset covers only sums of classical, spin and
   scalar blocks (K = 10^7), and N2 would not cover algebras with an exceptional summand.
3. **`t2-uniformity`, `t2-links`, `t2-blocks`**: drafts in round-1 review. They carry all of
   ε_*'s non-effectivity apart from ⟨1⟩2 here.
4. Already accepted: `t2-class-unit`, `t2-idempotent`, `t2-peirce`, `t2-rank2`, `t2-bounded-dim`.
   Literature: HOS 2.6.3–5, 2.7.8, 2.8.1, 2.8.9–20 and 3.1.4 (in refs/hos), used through items 1–3.
