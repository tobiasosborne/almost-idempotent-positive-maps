# Review of t2-uniformity — round 1
Verdict: FIX NEEDED

Summary. I found no mathematical error. Every ultraproduct transfer in this node is legitimate.
Each one either tests an explicitly defined finite-stage sequence through the norm formula, or
identifies the limit of explicit operators. Nothing whose domain dimension grows is lifted from
the limit. The corner construction and the Stage 1 maximality argument are correct, and the
constants are explicit and dimension-free. The verdict is FIX NEEDED because the *statement* is
not yet citable. It omits its smallness hypothesis. It does not state the uniformity principle,
which the dag row promises and which `t2-links`, `t2-blocks` and `t2-assembly` already cite as
"the representative test" and "the successive-squares calculation there". It defines `B_S` only
by reference to the proof, through a non-canonical choice. One Stage 1 step lacks its
justification. All four gaps are fixes of a few lines each.

## Gaps

1. **Statement: the smallness hypothesis is missing from the corner clauses.**
   Step ⟨1⟩2 assumes `d = Rh ≤ 1/4`, `h + 8d ≤ 1` and `bh ≤ 10^{-14}`. The last of these is
   needed for `t2-peirce` (`s = bh ≤ 10^{-14}`). The statement says only "Given a unital
   Rh-diagonal, every nonempty B_S has …". Without the hypothesis, `B_S` is not even defined,
   because the contour projections need `56s < 1/256`.
   *Fix:* add "assume `bh ≤ 10^{-14}`" to the corner clauses. It implies the other two
   conditions, since `R ≤ b/192`. For the Stage 1 clause, label the threshold *non-effective*,
   as it comes from compactness (advisor ruling 3).

2. **Statement: the uniformity principle is not stated, although the dag row and the downstream
   nodes rely on it.** The dag row lists "uniformity principle (ultraproduct, transfers only
   explicit bounded formulas / fixed finite-dim domains)" as this node's content. In the node it
   appears only inside proof step ⟨1⟩1⟨2⟩1, in compressed form. Downstream nodes cite
   proof-internal facts:
   - `t2-links` ⟨1⟩1: "testing operators on near-norming vectors as in t2-uniformity";
   - `t2-assembly` ⟨1⟩2: "the representative test" and "the successive-squares calculation
     there";
   - `t2-blocks` ⟨2⟩1: "the localization bounds … as in t2-uniformity".

   *Fix:* add a numbered part (U) to the statement, roughly as follows.
   - (U0) **Definition of a vanishing-defect limit:** a free ultrafilter `U`, exactly unital
     norm-only `h_n`-algebras `A_n` with `h_n → 0`, unital `Rh_n`-inclusions
     `v_n: ℓ_∞^{r_n} → A_n` with `r_n` arbitrary, subsets `S_n`, and the norm ultraproduct
     `A_U`.
   - (U1) `A_U` is a unital JB-algebra (HOS 3.1.4).
   - (U2) **Norm test.** For uniformly bounded linear or bilinear `T_n`,
     `‖[T_n]‖ = lim_U ‖T_n‖`. On nonzero domains,
     `inf_{‖x‖=1} ‖[T_n]x‖ = lim_U inf_{‖x‖=1} ‖T_n x‖`. Consequently, explicit uniformly
     bounded unital maps `w_n: J_n → A_n` (or into `B_{S_n}` with its own product), from exact
     JB-algebras `J_n` of *any, possibly growing* dimension, whose induced map on `∏_U J_n` is
     an isometric homomorphism, are `τ`-inclusions on a member of `U`.
   - (U3) **Basis lift, fixed finite-dimensional domain only.** A unital linear map from a fixed
     finite-dimensional `J` into `A_U`, or into `U_P A_U`, is induced by uniformly bounded
     unital `w_n: J → A_n`, or `→ B_{S_n}` by applying `Q_{S_n}` to the representatives.
   - (U4) The range of `[Q_n]` for uniformly bounded projections `Q_n` is `∏_U Q_n A_n`.
   - (U5) **Orthogonal corners (exact JB-algebras).** For pairwise orthogonal idempotents
     `P_1, …, P_k` with sum `1` and `x_i ∈ U_{P_i} A`, the sum map is a homomorphism and
     `‖Σ x_i‖ = max ‖x_i‖`. This is currently proved inside ⟨1⟩3⟨2⟩1.

   State explicitly that no map with a growing domain is ever obtained by lifting. Only (U2),
   explicit sequences, and (U3), fixed domains, transfer anything back. In (U2), "bounded
   inverses" (⟨1⟩1⟨2⟩1, last test) must be "uniformly bounded inverses".

3. **Definition of `B_S`, `Q_S` and the corner product is not self-contained, and it depends on
   a non-canonical choice.** The proposed dictionary entry says "with the subset-dependent
   product specified in the proof", which does not meet dictionary rule 1. The construction
   depends on a Hahn–Banach functional `l_S`, so the subspace `B_S` is not canonical.
   `t2-links` uses `dim B_S` (the rank of `Q_S`) and `Q_{S∪T}` as fixed objects.

   *Fix:* define the corner in the statement and in the dictionary. For proper nonempty `S`,
   fix once a functional `l_S` with `l_S(e) = 0`, `l_S(p_S) = 1` and
   `‖l_S‖ ≤ 2/(1−d)`, and set:
   - `m_S(x,y) = xy − l_S(x) l_S(y)(p_S² − p_S)`;
   - `Q_S` = the Riesz projection of `L^{m_S}_{p_S}` on the radius-1/8 circle about `1`;
   - `B_S = Q_S A`, with the norm of `A`;
   - `x ⋄_S y = (L*_{p_S})^{-1} Q_S m_S(x,y)`;
   - `Q_∅ = 0`; `Q_{[r]} = I` with the product of `A`.

   Then say that every claim holds for every admissible `l_S`. For downstream dimension counts,
   either fix the choice once per `S`, or add the following one-step lemma: `rank Q_S` does not
   depend on `l_S`. Its proof: the products `m_t = xy − t·l(x)l(y)(p²−p)`, `t ∈ [0,1]`, all
   have exact unit `e`, defect `≤ bh`, and `‖m_t(p,p) − p‖ = (1−t)‖p² − p‖ ≤ d`. So
   `t2-peirce` applies to every `t` with `s ≤ (b+R)h`. The contour stays in the resolvent set,
   the Riesz projection is norm-continuous in `t`, and its rank is therefore constant. So
   `dim B_S` equals the rank of the original-product one-projection at `p_S`. The terms
   "Rh-diagonal" and "reset diagonal" (a unital `Rh`-inclusion `ℓ_∞^r → A`), `D_r = ℓ_∞^r(ℝ)`
   and "scalar corner" (`B_i = ℝp_i`) also need dictionary entries.

4. **⟨1⟩3⟨2⟩1: the membership of the three limit terms in orthogonal corners is asserted
   without justification.** This is the crux of the multiplicativity of the enlarged map. The
   missing lines are as follows; each is easy.
   - `[v_n]` is a Jordan homomorphism on `∏_U ℓ_∞^{r_n}`.
   - `z̃_n · 1_{i_n} = 0`, so `[v_n(z̃_n)] ∘ P = 0` with `P = [p_{i_n}]`. Hence
     `[v_n(z̃_n)] ∈ A_0(P) = U_{1−P} A_U` (HOS 2.6.2).
   - `[u] ∘ P = [u ⋄ p_{i_n}] = [u]`, and the same holds for `[w]`.
   - `[u] ∘ [w] = 0` and `[u] + [w] = P`. So `1−P`, `[u]` and `[w]` are pairwise orthogonal
     idempotents with sum `1`, and HOS 2.6.5 (2.66) applies.

   Also say which ultraproduct the isometry is tested on. It is `∏_U ℓ_∞^{r_n+1}`, with norm
   `max(lim‖z̃_n‖, |a|, |c|)`.

## Nits

- **Header.** It calls `t2-class-unit` and `t2-idempotent` "drafts", and ⟨1⟩3 says "the draft
  t2-idempotent". Both are accepted; update the header and ⟨1⟩3.
- **Dependence on C-reset (record it honestly).** As stated, every clause is proved for *any*
  given unital `Rh`-inclusion. `t2-reset-linf` is used only for the *existence* of such a
  diagonal at the maximal `r`. Say so in the statement. When this node is accepted, the dag row
  and the summary should say: "corners and maximality proved; existence of the Stage 1 diagonal
  is conditional on C-reset, which is a draft".
- **τ.** The plan uses the same `τ` throughout Stages 1–4, with `τ ≤ δ0` for B-reset as well.
  `t2-assembly` sets `τ = min(1/4, t_C/2, t_B/2)`. Fix `τ` the same way here, rather than
  "within the C-reset input radius" only.
- **Lamport structure.**
  - ⟨1⟩2's claim is "make the partial sum idempotent", but its sub-steps ⟨2⟩1 (corner
    construction) and ⟨2⟩2 (limit identification) are separate claims, not parts of it.
  - ⟨1⟩1⟨2⟩1 is a separate lemma.
  - The QED step proves only the maximality clause.
  - Suggested order: ⟨1⟩1 ultraproduct and tests; ⟨1⟩2 modified product; ⟨1⟩3 corner with exact
    unit `p_S` and its constants; ⟨1⟩4 limit identification; ⟨1⟩5 maximality; then a QED that
    names which step gives which clause.
- **⟨1⟩2⟨2⟩2.** Write out the one-line estimate. With `g(z) = 2z² − z` and
  `T_n = L^{m}_{p_n}`:
  `‖g(T_n) − Q_1‖ ≤ Σ_a ‖(2T_n + 2a − 1)(T_n − a)Q_a‖ ≤ 3·9·10^5·bh_n`, using
  `g(0) = g(1/2) = 0` and `g(1) = 1`. Also `‖g(L_{p_n}) − g(T_n)‖ = O(d)`. Hence
  `[Q_{S_n}] = g(L_p) = U_p`, since `p² = p` (HOS 2.6.2).
- **⟨1⟩2⟨2⟩1, `u = p`.** The step relies on the internals of the `t2-peirce` proof ("the
  contraction … is already fixed"). It is cleaner to say: `p` satisfies `p*p = p` and
  `‖p − b‖ = 0 ≤ ρ`, which is all that `t2-peirce` ⟨1⟩4⟨2⟩2 and ⟨1⟩5 use. Equivalently,
  `G(p) = p`, and the fixed point in the ball is unique because the Lipschitz constant is
  `≤ 1/2`.
- **⟨1⟩3⟨2⟩1 notation.** "(z,a,c) with z̃ the other r_n−1 coordinates of z" reads as
  `z ∈ ℓ_∞^{r_n}`. Write `z ∈ ℓ_∞([r_n] ∖ {i_n})`, so that the domain is visibly
  `ℓ_∞^{r_n+1}` and the map is injective.
- **⟨1⟩1⟨2⟩1.** "Surjectivity can then follow from a finite-stage dimension equality" is vague.
  Either state the exact test or drop it, since this node does not use it.
- **Statement wording.** "exactly unital norm-only algebra A of defect h and unit norm one"
  should be "a norm-only h-JB-algebra with exact unit e, ‖e‖ = 1", in dictionary terms.
  `Q_S` (subsets) collides visually with `t2-peirce`'s `Q_a` (`a ∈ {0, 1/2, 1}`). A remark
  would do.

## Checked

- **⟨1⟩2, modified product `m`.**
  - `dist(p_S, ℝe) ≥ (1−d)/2`: `p_S − ae = v(1_S − a1)` and `‖1_S − a1‖_∞ ≥ 1/2` for proper
    nonempty `S`.
  - Hahn–Banach on `A/ℝe` gives `‖l‖ ≤ 2/(1−d)`.
  - `c ≤ ‖l‖²·d ≤ (64/9)d ≤ 8d` for `d ≤ 1/4`.
  - `m` is commutative, `m(e,x) = x` (because `l(e) = 0`), and `m(p,p) = p`.
  - Product and square bounds: defect `h + c`. Square-sum inequality: `h + 2c`. Jordan words:
    I recomputed the telescoping, which gives `≤ 4c + 4c + (1+h)²c ≤ 12c` per word, so
    `h + 24c` in total, and `h + 24c ≤ (1 + 192R)h = bh`.
- **⟨1⟩2⟨2⟩1, corner construction.**
  - The hypotheses of `t2-peirce` hold for `(A, m)`: exact unit, `‖e‖ = 1`, `δ = 0`,
    `‖p‖ ≤ 1 + d ≤ 2`, `s = bh ≤ 10^{-14}`.
  - `L^m_p p = p` gives `Q_S p = p`.
  - `G(p) = 2p − Q_S m(p,p) = p`, so the contraction's fixed point is `u = p` and the corner
    has exact unit `p_S`.
  - Corner defect `2·10^{11}·bh = Dh`. Distance to the original product
    `7·10^9·bh + 8Rh ≤ Dh`.
  - `‖Q_S‖ ≤ 320`. `B_S ≠ 0` since `‖p_S‖ ≥ 1 − d`.
  - The full set gives `A`, and the empty set gives `0`.
  - All constants are explicit and dimension-free (`D ≈ 3.8·10^{324}` with `R = 10^{311}`).
- **Rule R.** Every corner is formed directly in `A` at `p_S = v(1_S)`, the image of the
  current reset inclusion, for every `S`. There are no corners of corners; in ⟨1⟩3,
  `t2-idempotent` only produces elements `u_n, w_n`, and the enlarged map goes back into `A`.
- **Resets.** The only reset used is C-reset, applied once to a unital `τ`-inclusion of
  `ℓ_∞^r`, unital in and unital out (`v(1) = e`), with `τ` within the C-reset radius. B-reset is
  not used. The corner unit is exactly `p_S`, consistent with "unital out = the corner's unit".
- **⟨1⟩1 ultraproduct.** Products descend under the uniform bound. In the limit the unit is
  exact with norm 1, the product is contractive, `‖x²‖ = ‖x‖²` holds, the square-sum inequality
  holds and the Jordan identity holds exactly. This is a unital JB-algebra by HOS 3.1.4, which I
  checked in `refs/hos`: Jordan Banach algebra plus (i) and (ii).
- **⟨1⟩1⟨2⟩1 tests.**
  - `‖[T_n]‖ = lim_U ‖T_n‖` (near-norming unit vectors), and the same for bilinear maps.
  - The lower bound on spheres via near minimizers needs nonzero domains.
  - Hence explicit unital maps inducing an isometric homomorphism are `τ`-inclusions on a
    member of `U`. This is valid for domains of growing dimension, because nothing is lifted.
  - The basis lift on a fixed finite-dimensional domain is correct: the coordinate functionals
    are bounded, and the ultraproduct of a constant finite-dimensional `J` is `J`.
- **⟨1⟩2⟨2⟩2, limit identification.**
  - `(T_n − a)Q_a = O(10^5·bh_n)` and `‖L_{p_n} − L^m_{p_n}‖ ≤ ‖l‖d → 0`.
  - With `g(z) = 2z² − z`, `[Q_{S_n}] = g(L_p) = U_p` (HOS 2.6.2: `U_p = 2T_p² − T_p` is the
    projection on `A_1`).
  - The range of `[Q_n]` is `∏_U B_{S_n}`.
  - The corner products differ from the ambient product by `Dh_n → 0`, so the limit identifies
    with `U_P A_U` as an algebra.
  - No lifting is involved, so this is valid for corners of unbounded dimension.
- **⟨1⟩3, maximality.**
  - A maximal `r` exists: the scalar map gives `r ≥ 1`, and injectivity gives `r ≤ dim A`.
  - `t2-idempotent` (accepted) applies to `(B_{i_n}, ⋄)`, which has an exact unit, defect
    `≤ Dh_n ≤ 1/4` and dimension `> 1`. This is the exact-unit form, as A8 requires.
  - Norm bounds `(1 ± Dh)^{-1}`, so `‖[u]‖ = ‖[w]‖ = 1`.
  - The enlarged map is explicit at every finite stage on the growing domain `ℓ_∞^{r_n+1}`,
    unital (`e − p_{i_n} + u_n + w_n = e`, including when the complement is empty) and
    uniformly bounded. Its induced map is a homomorphism by HOS 2.6.5 (2.66), once gap 4 is
    filled.
  - Isometry: the successive-squares argument holds, with `‖Σ x_i^{(2^a)}‖ ≤ k·max‖x_i‖^{2^a}`,
    `x_i = U_{P_i}(Σ x_j)` and `‖U_P‖ ≤ 3`. Taking `2^a`-th roots gives the maximum.
  - The norm test then gives a unital `τ`-inclusion of `ℓ_∞^{r_n+1}` on a member of `U`,
    contradicting maximality. The threshold depends only on `τ` and `R`, and is non-effective.
- **Numerics** (`python3`, in the scratchpad). I perturbed `H_3(ℝ)` by an exact-unit-preserving
  bilinear term of size `10^{-3}`, and the diagonal by `10^{-3}`. For `S = {1,2}`:
  - `‖p² − p‖ ≈ 2.3·10^{-3}`;
  - after the modification, `m(p,p) = p` to `10^{-18}` and `m(e,·) = id`;
  - the spectrum of `L^m_p` clusters at `0`, `1/2` and `1`;
  - `rank Q_1 = 3 = dim H_2(ℝ)`, `Q_1 p = p`, and `‖Q_1 − U_{p_0}‖ ≈ 1.8·10^{-3}`;
  - the corner product `(L*_p)^{-1}(Q_1 m)` has exact unit `p` (to `10^{-19}`) and lies within
    `2·10^{-3}` of the ambient product.

  This agrees with ⟨1⟩2 and ⟨2⟩1.

---

# Review of t2-uniformity — round 2
Reviewer: Claude Opus 5.5 (effort xhigh). Node file: `nodes/t2-uniformity.tex` (revised draft, prover Astra).

Verdict: ACCEPT

All four round-1 gaps are fixed. No mathematical error remains, and none was introduced by the
revision. Every ultraproduct transfer is still one of the two allowed kinds: a norm test on
explicit, uniformly bounded finite-stage formulas, or a basis lift from a fixed finite-dimensional
domain. Every fact that `t2-links`, `t2-blocks` (the current revision on disk) and `t2-assembly`
cite from this node now appears in its statement. What remains is the nits below; the first one
is bookkeeping that the orchestrator must do when the node is accepted.

## Round-1 gaps

1. **The smallness hypothesis was missing — fixed.** The corner clause now reads "Given any
   $Rh$-diagonal with $bh\le10^{-14}$". Step ⟨1⟩2 derives $d=Rh\le1/4$ and $h+8d\le1$ from this,
   which is correct because $R\le b/192$. The Stage 1 clause is labelled "a non-effective
   universal threshold depending only on $R,\tau$". The proposed definition is made only "when
   $bh\le10^{-14}$", so $B_S$ is never used outside the range where it is defined.

2. **The uniformity principle was not stated — fixed.** Clauses (U1)–(U5) are now in the
   statement, essentially as requested.
   - (U2) says "uniformly bounded inverses".
   - (U4) says explicitly "For varying domains (U2) tests given representatives. Only fixed
     finite-dimensional domains are lifted."
   - (U5) is stated for pairwise orthogonal idempotents that need not sum to $1$. Its proof
     adjoins the complement, uses (2.66) and (2.69), and then the successive-squares argument.
     I re-derived it: $\norm{\sum x_i}^{2^a}\le k\max\norm{x_i}^{2^a}$, and
     $\max\norm{x_i}^{2^a}\le3\norm{\sum x_i}^{2^a}$ by $x_i=U_{P_i}\sum_jx_j$. Taking roots
     gives equality.
   - (U3) now contains the Lagrange-polynomial transfer of the three `t2-peirce` spectral
     projections. That is the "localization bounds as in t2-uniformity" that `t2-blocks` cites.

3. **$B_S$, $Q_S$ and the corner product were not self-contained, and depended on a non-canonical
   choice — fixed.** The proposed dictionary remark now defines all of these explicitly, given a
   fixed admissible functional $l_S$ ($l_S(e)=0$, $l_S(p_S)=1$, $\norm{l_S}\le2/(1-d)$):
   - $m_S$;
   - $T_S=m_S(p_S,\cdot)$;
   - $Q_S$, the Riesz projection on the radius-$1/8$ circle about $1$;
   - $B_S=Q_SA$ with the inherited norm;
   - $*$, $L^*_{p_S}$ and $\diamond_S$;
   - the conventions for $\varnothing$ and $[r]$.

   This is exactly the `t2-peirce` construction with $u=p_S$. Since $\delta=0$, we have
   $b=Q_Sp_S=p_S$ and $p_S*p_S=p_S$. `t2-peirce` ⟨2⟩2–⟨2⟩3 use only $u*u=u$ and
   $\norm{u-b}\le\rho$, so their bounds hold with $u=p_S$. $L^*_{p_S}$ is invertible on $B_S$
   because $\norm{L^*_{p_S}-I_B}\le\alpha<1/2$.

   **Choice independence** (Step ⟨1⟩3). The argument is correct.
   - The interpolation $l_t=(1-t)l+tl'$ of two admissible functionals is admissible, by
     convexity of the norm bound.
   - Each $m_t$ satisfies $m_t(p,p)=p$ exactly and has defect at most $h+24\norm{l_t}^2d\le bh$.
     So `t2-peirce` applies for every $t$ with $s=bh\le10^{-14}$, and the contour
     $\lvert z-1\rvert=1/8$ lies in the resolvent set (spectrum within the open discs, ⟨2⟩1 there).
   - $T_t x=px-l_t(x)(p^2-p)$ is affine in $t$. The resolvent is therefore jointly continuous
     on the compact contour, $Q_t$ is norm-continuous, and its trace, which equals the rank of
     the complexification and hence the real rank, is a continuous integer.
   - So $\dim B_S$ is choice-independent. In particular "scalar singleton corner"
     ($\dim B_i=1$) is a choice-free notion, which is what Stage 1, `t2-links`(b) and the
     dimension counts downstream need.
   - The subspace $B_S$ itself is still not canonical; it moves by $O(d)$ between choices (see
     the numerics). Fixing $l_S$ once per $S$, as the remark does, is enough for every
     downstream use.

4. **The three limit terms in ⟨1⟩3⟨2⟩1 were placed in orthogonal corners without proof — fixed**
   (now ⟨1⟩5⟨2⟩1). The added lines are all correct.
   - $[v_n]$ is a Jordan homomorphism (U1), and $\widetilde z\,1_{i_n}=0$. So
     $[v_n(\widetilde z_n)]\circ P=0$, and the first term lies in $\ker L_P=A_0(P)=U_{1-P}A_{\mathcal U}$.
     I checked HOS 2.6.2: $U_{p^\perp}$ is the projection onto $A_0$.
   - The corner products converge to the ambient product (U3). The `t2-idempotent` relations
     $u_n\diamond u_n=u_n$, $u_n\diamond w_n=0$ and $u_n+w_n=p_{i_n}$ therefore give $u^2=u$,
     $uw=0$ and $u+w=P$. Hence $Pu=u$ and $Pw=w$.
   - So $1-P$, $u$, $w$ are pairwise orthogonal idempotents with sum $1$. $u$ and $w$ are
     nonzero because their norms are at least $(1+Dh_n)^{-1}$.
   - The norm bounds are right. The lower bound $(1+Dh)^{-1}$ comes from the product bound and
     the upper bound $(1-Dh)^{-1}$ from the lower square bound, both applied to $x=x\diamond x$.
     The upper bound is in fact sharper than the $1+\tfrac43\varepsilon$ in the `t2-idempotent`
     statement.
   - The domain is now written as $z\in\ell_\infty([r_n]\setminus\{i_n\})$. The input norm on
     $\prod_{\mathcal U}D_{r_n+1}$ is $\max(\lim\norm{z_n},|a|,|c|)$, as required.
   - (U5) then gives an isometric homomorphism, and (U2) gives a unital $\tau$-inclusion of size
     $r_n+1$ on a member of $\mathcal U$, which contradicts maximality.

## Gaps

None.

## Nits

- **Dictionary (orchestrator, on acceptance).** The two "Proposed dictionary entry" remarks have
  not yet been moved into `dictionary.tex`, and CLAUDE.md rule 1 requires that. The remark in
  this node covers $D_r$, reset ($Rh$-) diagonal, $p_S$, $l_S$, $m_S$, $T_S$, $Q_S$, $B_S$, $*$,
  $\diamond_S$ and scalar singleton corner; the remark in `t2-links` covers its own entries. Also
  record the choice-independence of $\dim B_S$, and the fact that $\dim B_i=1$ is what "scalar"
  means.
- **C-reset is now accepted.** "Existence … is conditional on C-reset" (in the statement) and
  "Assuming C-reset" (in ⟨1⟩5) can now say "is supplied by C-reset (`t2-reset-linf`, accepted;
  $R\ge10^{311}$, $t_C=10^{-320}$)". The use is legitimate: C-reset's input radius
  $\tau\le t_C/2$ is respected, and C-reset preserves unitality.
- **(U3), last sentence.** Say that the sequence of algebras in which `t2-peirce` is applied may
  be the $A_n$ or the corners $(B_{S_n},\diamond_{S_n})$, with the limit operator taken in
  $A_{\mathcal U}$ or in $U_PA_{\mathcal U}$ respectively. `t2-blocks` ⟨2⟩2 uses the corner
  version. Step ⟨1⟩4's proof already covers both cases, because it needs only
  $[T_n]=L_{\text{limit}}$, and the first sentence of (U3) gives that.
- **Order and forward references.**
  - The remark uses $b$ before the statement defines it.
  - ⟨1⟩1⟨2⟩2 cites "Step 4 below". This is not circular, because Step 4 does not use ⟨2⟩2, but
    a parenthetical saying so would help.
- **dag row.** It says "defect ≤ Dε". The node gives $Dh$ in working units, which is $20D\varepsilon$
  in original units (end of ⟨1⟩3). Align the row with the node.
- **Notation.** $Q_S$ (indexed by subsets) and `t2-peirce`'s $Q_a$ (indexed by $a\in\{0,1/2,1\}$)
  still collide visually. One sentence would settle it.

## Checked

- **Regressions.** Steps ⟨1⟩2 (modified product, $c\le8d$, defect $h+24c\le bh$), ⟨1⟩3 (corner
  constants $2\cdot10^{11}bh=Dh$; distance $7\cdot10^9bh+8Rh\le Dh$; $\norm{Q_S}\le320$; full
  and empty sets) and ⟨1⟩4 (explicit polynomial comparison) are unchanged in substance from
  round 1. I re-verified them:
  - $T_S-L_{p_S}=-l_S(\cdot)(p_S^2-p_S)$, so $\norm{T_S-L_{p_S}}\le\norm{l_S}Rh$.
  - $g(z)-g(a)=(z-a)(2z+2a-1)$ with $\norm{2T+(2a-1)I}\le5$.
  - The three Lagrange polynomials on $\{0,1/2,1\}$ are $2z^2-3z+1$, $4z-4z^2$ and $2z^2-z$.
  - $[g(T_n)]=2L_P^2-L_P=U_P$ since $P^2=P$.

  Nothing was lost in the restructuring. The Lamport structure is now claim-per-step, and the
  QED names which step proves which clause.
- **(U2) lower-bound test.** "≤": take near-minimizers at each stage. "≥": renormalize the
  representatives of a unit class, so that $\norm{T_nx_n}\ge m_n\norm{x_n}$. Valid on nonzero
  domains of any dimension. The bilinear defect
  $M_n(x,y)=w_n(x)w_n(y)-w_n(xy)$ is uniformly bounded and induces $0$, so its norm tends to $0$
  along $\mathcal U$.
- **Ultraproduct transfers (complete list).**
  - (U2) tests explicit sequences: the $T_n$; the defects of $w_n$; the enlarged map of ⟨1⟩5.
  - (U3) tests explicit polynomials in $T_{S_n}$.
  - (U4) lifts only from a fixed finite-dimensional $J$, with coordinate functionals bounded on
    $J$.
  - ⟨1⟩5 builds the enlarged map at every finite stage from $v_n,u_n,w_n$, on the growing
    domain $\ell_\infty^{r_n+1}$; nothing is lifted.

  No map with a growing domain is obtained from the limit.
- **Citations from downstream nodes.** Every citation resolves to a stated clause.
  - `t2-assembly`:
    - "Form all $B_S$" → Corners/remark;
    - "each product and norm identified" → (U3);
    - "successive-squares calculation there" → (U5);
    - "representative test" → (U2);
    - $\norm{Q}\le320$ and the exact unit $p_{S\cup T}$ → Corners.
  - `t2-blocks` (revision on disk):
    - (U2)–(U3) for $\alpha$ and the $F_{S,j}$;
    - (U3) for the corner spectral projections in ⟨2⟩2;
    - Corners for the $Dh$ product comparison and $\norm Q\le320$;
    - (U3) together with `t2-links`(b) for scalar singleton limits.
- **HOS.** I re-read 2.6.2 ($U_p,2U_{p,p^\perp},U_{p^\perp}$ are the Peirce projections), 2.6.3
  and 2.6.5 ((2.66), (2.69), (2.70)) in `refs/hos/joa-m.md`.
- **Numerics** (`python3`; script `r2_choice.py` in the session scratchpad).
  - Setup: $H_3(\mathbb R)$ with a unit-preserving symmetric perturbation of size $10^{-3}$, and
    a perturbed unital diagonal with $\norm{p^2-p}\approx1.1\cdot10^{-3}$ for $S=\{1,2\}$.
  - Four different admissible functionals $l(x)=\operatorname{tr}(Wx)$: trace-free $W$, with
    $l(p)=1$ and dual (trace) norm $\approx1.999\le2/(1-d)$.
  - Each gives $m(p,p)=p$ to $10^{-16}$, $Q_Sp=p$ to $10^{-15}$, and
    $\operatorname{rank}Q_S=3=\dim H_2(\mathbb R)$.
  - Along the linear interpolation between two of them (21 points) the rank stays 3.
  - The projections themselves differ by up to $3\cdot10^{-3}$. This confirms that the
    dimension is choice-independent while the subspace is not.
