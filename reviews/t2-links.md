# Review of t2-links — round 1
Reviewer: Claude Opus 5.5 (effort xhigh). Node file: `nodes/t2-links.tex` (draft, prover Astra).

Verdict: FIX NEEDED

The argument itself holds up, conditional on the draft `t2-uniformity`. That covers the rounding,
exact integer additivity through explicit near-inverse maps, transitivity through the scalar
limit corners and HOS 2.8.20, and the clique identification through HOS 2.8.9, 2.8.18 and
2.7.8. I found no step whose claim is false, and none of the ultraproduct transfers is illegitimate
(see "Checked"). All three gaps are in the **statement**. (1) It leaves out a hypothesis without
which two of its clauses are false. (2) It does not include results that later nodes cite. (3) One
clause is proved only in a remark after the QED, and that proof goes through an unproved lemma.
Each gap is cheap to fix.

## Gaps

1. **The maximal-diagonal hypothesis is missing from the statement, and two clauses are false
   without it.** The statement says only "in the setting of `t2-uniformity`". But `t2-uniformity`
   makes singleton corners scalar only under the extra clause "if $r$ is maximal among unital
   $\tau$-inclusions". The proof uses that clause in three places: in Step ⟨1⟩2⟨2⟩1 ("by
   scalarity of singletons"), in Step ⟨1⟩3 ("The limit singletons are scalar corners") and in
   Step ⟨1⟩4 ("The diagonal corners are scalar"). Without it the conclusions fail. Take the
   exact algebra $A=H_2(\mathbb R)\oplus H_2(\mathbb R)$ (so $h=0$), with the exact unital
   diagonal $p_1=(e_{11},e_{11})$, $p_2=(e_{22},0)$, $p_3=(0,e_{22})$. Then
   $\dim E_{12}=\dim E_{13}=1$ but $E_{23}=0$, so linking is not transitive. Also
   $\dim B_1=2\ne1$, so the formula $\dim B_S=|S|+\sum\dim E_{ij}$ fails. I checked this
   numerically. *Fix:* split the statement. (a) The two dimension identities, and
   $\dim E_{S,T}=\dim E_{T,S}$, hold for every unital $Rh$-diagonal; that part needs no
   maximality. (b) Transitivity, the sum formula for $\dim B_S$, the common link dimension and the
   restriction $k=8\Rightarrow$ size 3 hold for the reset of a diagonal of maximal size $r$, that
   is, when every singleton corner is scalar ($B_i=\mathbb R p_i$) by the last clause of
   `t2-uniformity`. Say which thresholds depend on the fixed $\tau,R$.

2. **The statement does not include results that `t2-blocks` and `t2-assembly` cite.** Those
   results appear only inside the proof, so the later nodes cite something no statement covers:
   - `t2-assembly` Step ⟨1⟩2 uses "the integer sum over absent cross edges in `t2-links`", that is,
     $\dim E_{S,T}=\sum_{i\in S,j\in T}\dim E_{ij}$. That is in Step ⟨1⟩2⟨2⟩1, not in the statement.
     The symmetry $\dim E_{S,T}=\dim E_{T,S}$ and $\dim B_S=|S|+\sum_{i<j\in S}\dim E_{ij}$ are
     likewise only in the proof.
   - `t2-blocks` Steps ⟨1⟩1⟨2⟩1 and ⟨1⟩2⟨2⟩1 use "`t2-links` gives $x^2=\norm x^2(p+q)$". This is the
     limit fact proved inside Step ⟨1⟩3: for scalar limit singletons $p\ne q$, every $x$ in the
     limit mixed space $\{pA_{\mathcal U}q\}$ satisfies $x^2=\norm x^2(p+q)$.
   - `t2-blocks` Step ⟨1⟩1⟨2⟩3 uses "the three-point identification of `t2-links` gives this
     particular $J\cong H_3(K)$". That is the limit part of Step ⟨1⟩4. It says: for pairwise-linked
     $l$-cliques ($l=3,4$), the limit corner $U_{\sum p_i}A_{\mathcal U}$ is isomorphic to
     $H_l(K)$, with $p_i\mapsto e_{ii}$ and $K\in\{\mathbb R,\mathbb C,\mathbb H,\mathbb O\}$
     ($\mathbb O$ only for $l=3$). Each limit mixed space is linearly isomorphic to $K$.
   - `t2-blocks` Step ⟨1⟩1⟨2⟩2 uses "the fixed-dimension test in `t2-links`". That is Step
     ⟨1⟩4⟨2⟩1, which is also not stated.
   - Also needed: the ultraproduct of $E_{S_n,T_n}$ equals the exact mixed space
     $\{[p_{S_n}]A_{\mathcal U}[p_{T_n}]\}$ (end of Step ⟨1⟩1).

   *Fix:* add these as numbered clauses of the statement, or as a second "limit facts" part. Make
   the dimension test and the limit facts separate ⟨1⟩-steps whose claims are exactly those
   clauses. At present the strong-connection fact sits inside the contradiction argument of
   Step ⟨1⟩3.

3. **The two-vertex clause is proved only in a remark after the QED, and that proof uses
   C-reset.** The statement says "A two-vertex component allows every positive integer link
   dimension". Its proof sits in a remark outside the structured proof. To show that $r=2$ is
   maximal in the exact spin factor $S_{k+1}$, the remark appeals to "At zero defect C-reset would
   turn any larger eligible diagonal into an exact one". But C-reset (`t2-reset-linf`) is a draft
   and the open lemma on the critical path. A claim about an exact algebra should not depend on
   it. *Fix:* move the clause into the proof as a ⟨1⟩-step and use the elementary argument
   instead.
   - Give $S_m$ the norm $|a|+|v|$, so that $(a,v)$ has spectral values $a\pm|v|$ and norm
     $\max|a\pm|v||$. Let $t(a,v)=a$, so $t(e)=1$.
   - A $\tau$-idempotent $p$ with $\norm p\ge1-\tau$ has both spectral values within $2\tau$ of
     $\{0,1\}$ (for $\tau\le1/8$), and at least one of them within $2\tau$ of $1$. Hence
     $t(p)\ge1/2-2\tau$.
   - Suppose $v:\ell_\infty^3\to S_m$ were a unital $\tau$-inclusion. Then
     $1=\sum_i t(v(1_i))\ge3/2-6\tau$, which is impossible for $\tau<1/12$. So $r=2$ is maximal,
     for every $\tau<1/12$, with no reset needed.

   The rest of the remark is correct: the mixed space of $(1,\pm w)/2$ is
   $\{(0,v):v\perp w\}$ of dimension $k$, and the exact diagonal is isometric and unital. I checked
   the ranks numerically for $S_2,S_3,S_5,S_9$.

## Nits

- **Lamport form.**
  - Steps ⟨1⟩1, ⟨1⟩3 and ⟨1⟩4 are phrased as actions ("Round $F$…", "Test transitivity…",
    "Identify each…"), not as claims. State each claim.
  - Step ⟨1⟩2⟨2⟩1 is a consequence of ⟨1⟩2, not a sub-step proving it. Step ⟨1⟩4⟨2⟩1 is a lemma
    used by the QED, not by ⟨1⟩4. Make both ⟨1⟩-steps (see Gap 2).
- **Non-effective threshold.** Advisor ruling (3) requires a non-effective threshold to be
  labelled as such wherever the result is stated. The statement says "sufficiently small
  universal defect"; add "(non-effective)".
- **Dictionary.**
  - Rule 1: the proposed entries here ($E_{S,T}$, $E_{ij}$, linking, component, link dimension)
    and those of `t2-uniformity` ($p_S$, $Q_S$, $B_S$, reset diagonal) are not in
    `dictionary.tex` v1. The orchestrator should add them before acceptance.
  - Define "component" (an equivalence class of linking). The statement uses the word without
    defining it.
- **Step ⟨1⟩1 bounds.**
  - State the bound $\norm F\le4(1+h)^2(1+Rh)^2$, which uses $\norm{p_S}\le1+Rh$ from the
    diagonal's norm bound.
  - State the explicit estimate $\norm{H_{S,T}-F}\le c\norm{F^2-F}$ for $4\norm{F^2-F}\le1/2$. Use
    $H-F=\tfrac12(2F-I)\bigl((I+X)^{-1/2}-I\bigr)$ with $X=4(F^2-F)$. "uniformly bounded" and
    "$o(1)$" are correct but cost nothing to make explicit.
- **Step ⟨1⟩2 justification.**
  - Name the principle used: for uniformly bounded maps between Banach spaces,
    $\norm{[T_n]}=\lim_{\mathcal U}\norm{T_n}$ (`t2-uniformity` Step ⟨1⟩1⟨2⟩1). Here it is applied
    between ranges of uniformly bounded idempotents.
  - Add the one-line identification: the ultraproduct of $\operatorname{ran}P_n$ is
    $\operatorname{ran}[P_n]$, since $[x_n]=[P_nx_n]$ and $[P_n][y_n]=[P_ny_n]$.
  - "maximum direct sum" should read "$\ell_\infty$-direct sum".
- **Step ⟨1⟩3.** Applying (2.68) needs $A_{pp}=\mathbb Rp$ in the limit. Cite where this comes
  from: `t2-uniformity` identifies the corner ultraproduct with $U_pA_{\mathcal U}$, and the
  finite corners are one-dimensional.
- **Step ⟨1⟩4.** "Step 3 makes this a strictly positive scalar" compresses an argument. Spell it
  out: under $\beta$, $x^2=\lambda(p_1+p_2)$ with $\lambda=\norm x^2>0$, and (2.97) gives
  $x^2=(cc^*)_{11}+(c^*c)_{22}$. Comparing $A_{22}$-components through the isomorphism
  $R_{sa}\to A_{22}$ of 2.8.18 gives $c^*c=\lambda1$. This is exactly as in the proof of HOS 2.9.6.
- **Statement wording.** Say that empty $S,T,W$ are allowed ($E=0$, $B_\varnothing=0$).
- **Header.** HOS 3.1.4 is also used: $\norm{x^2}=\norm x^2$, the square-sum inequality, and
  norm one for nonzero idempotents.
- **Inherited dependency.** Acceptance of this node is conditional on `t2-uniformity`, which is a
  draft in round 1. The facts inherited are:
  - (U1) the ultraproduct is a JB-algebra;
  - (U2) $[Q_{S_n}]=U_{[p_{S_n}]}$ for varying $r_n,S_n$, with $Q_\varnothing=0$ and
    $Q_{[r]}=I$;
  - (U3) scalar singleton corners under maximality;
  - (U4) the norm-transfer principle.

  Through `t2-uniformity` the node is also conditional on C-reset (`t2-reset-linf`). The summary
  should say so.

## Checked

- **Rounding (Step ⟨1⟩1).**
  - $(2F-I)^2=I+4(F^2-F)$, and all factors are power series in $F$, so they commute. Hence
    $G=(2F-I)(I+X)^{-1/2}$ satisfies $G^2=I$ and $H=(I+G)/2$ is idempotent. The binomial series
    converges for $\norm X<1$. Empty arguments give $F=0$ and then $H=0$.
  - In the limit, $p,q$ are orthogonal idempotents ($\norm{p_S^2-p_S}$ and $\norm{p_Sp_T}$ are at
    most $Rh$), and $1-p-q=[p_{\text{complement}}]$. By (2.70), $4L_pL_q$ acts as $4\cdot\tfrac12\cdot\tfrac12=1$
    on $A_{pq}$ and as $0$ on $A_{pp},A_{qq},A_{rr},A_{pr},A_{qr}$. So it is the Peirce projection
    onto $\{pAq\}$, and $\norm{F_n^2-F_n}\to0$ uniformly, by contradiction.
- **Exact integer additivity (Step ⟨1⟩2): how an approximate argument gives exact integers.**
  - The mechanism is not an iterated estimate. It uses explicit finite-stage maps $\Psi_n$
    (project the sum) and $\Theta_n$ (apply the source projections). In the limit they compose to
    the identity both ways.
  - I verified both limit compositions on the Peirce decomposition for $p,q,(w),$ rest:
    $U_p+U_q+4L_pL_q=I$ on $U_{p+q}A$, and $4L_{p+q}L_w=4L_pL_w+4L_qL_w$ is the projection onto
    $A_{pw}\oplus A_{qw}$.
  - By norm transfer the finite compositions are within $1/2$ of the identity on a member of
    $\mathcal U$. A Neumann series then makes $\Psi_n$ injective and surjective, so the dimensions
    are equal exactly.
  - The threshold is uniform over all $A$, $r$ and $S,T,W$, by the contradiction argument. So the
    identities hold simultaneously for all subsets in one algebra. Integer induction then gives
    $\dim E_{S,T}=\sum\dim E_{ij}$, using the symmetry $\dim E_{S,T}=\dim E_{T,S}$, and the formula
    for $\dim B_S$. Nothing approximate is iterated; I confirm the node's claim on this point.
- **Transitivity (Step ⟨1⟩3).**
  - The identity $[L_x,L_{x^2}]p=ax/2-(a+b)x/4=(a-b)x/4$ is correct. Then $|a|=\norm x^2$ via
    $\norm{p+q}=1$. Excluding $a<0$ uses the square-sum axiom (the same argument as HOS 2.9.4(iv)).
  - HOS 2.8.20 is valid in the corner $U_{p_1+p_2+p_3}A_{\mathcal U}$, because
    $\{p_iCp_j\}=\{p_iAp_j\}$ there.
  - Nonzero finite ranges on a member of $\mathcal U$ correspond exactly to a nonzero ultraproduct,
    by taking unit representatives.
  - Symmetry comes from $\dim E_{ij}=\dim E_{ji}$, and reflexivity holds by definition.
  - The threshold is uniform: one bad triple is chosen per $n$. The relation itself is
    qualitative; quantitative content (unit $t_n\in E_{ij}$ with $[t_n]^2=p+q$) is recovered in the
    limit, which is how `t2-blocks` uses it.
- **Clique identification (Step ⟨1⟩4).**
  - I read HOS 2.8.9 together with 2.8.15 ($x\mapsto x_{ij}$ is a linear isomorphism
    $R\to A_{ij}$), 2.8.18 ($A_{ii}\cong R_{sa}$, hence $R_{sa}=\mathbb R1$), 2.8.19 ($\beta$ maps
    $e_{ii}\mapsto p_i$ and Peirce components isomorphically) and (2.97).
  - The hypotheses of 2.7.8 are met: $R$ is a real $*$-algebra with $1$, $R_{sa}=\mathbb R1$,
    $x^*x\ne0$ for $x\ne0$, and $H_l(R)$ is Jordan with $l\ge3$. So $K$ is $\mathbb R$,
    $\mathbb C$, $\mathbb H$ or $\mathbb O$, and $\mathbb O$ is excluded for $l\ge4$ (2.7.6(i)
    associativity).
  - The limit mixed spaces have dimension $\dim K\le8$, even when $A_{\mathcal U}$ is
    infinite-dimensional.
- **Dimension test (Step ⟨1⟩4⟨2⟩1).**
  - Upper bound: Riesz-lemma vectors at distance at least $1/2$; their classes are independent by
    the last-nonzero-coefficient estimate $\ge|c_M|/2$.
  - Lower bound: a finite-stage relation normalised to maximum coefficient 1 has an ultralimit in
    the compact sphere of $\mathbb R^k$, giving a nonzero limit relation.
  - The case $k=0$ is covered. The argument is correct.
- **Common link dimension (QED).**
  - Components are cliques, because linking is an equivalence relation.
  - Adjacent edges lie in a triangle; disjoint edges are joined through adjacent ones.
  - Edges in components of size at least 4 lie in a quadruple, where $K\ne\mathbb O$ gives
    $k\in\{1,2,4\}$.
  - There are finitely many local tests, independent of $r$ and $\dim A$.
  - This matches plan ⟨1⟩4⟨2⟩8 and the brief's precision: $\{1,2,4,8\}$ only for size at least 3,
    $8$ only for size exactly 3, any $k$ in size 2.
- **Every ultraproduct transfer.** None is flagged. No map is constructed in the limit and lifted
  back, and nothing is lifted from an infinite-dimensional domain. There are five transfers:
  - (T1) $\norm{F_n^2-F_n}\to0$;
  - (T2) $\norm{\Theta_n\Psi_n-I}$ and $\norm{\Psi_n\Theta_n-I}\to0$;
  - (T3) a nonzero finite range is equivalent to a nonzero limit range;
  - (T4) the dimension test;
  - (T5) the contradiction arguments of Steps ⟨1⟩3–4 and the QED, which return only through T3
    and T4.

  T1 and T2 are over growing domains ($\dim A_n$ unbounded). But they test norms of **explicit,
  uniformly bounded finite-stage formulas** (polynomials in $L_{p_S}$, and the fixed
  idempotents $Q_S,H_{S,T}$), which plan ⟨2⟩6 permits. They are valid because
  $\norm{[T_n]}=\lim_{\mathcal U}\norm{T_n}$ holds for any uniformly bounded maps between
  Banach spaces, with near-norming vectors chosen at each stage. T4 transfers only coefficient
  vectors in a fixed $\mathbb R^k$ with $k\le9$.
- **Numerics** (python/numpy; script in the session scratchpad).
  - Real structure constants for $H_3$ and $H_4$ over $\mathbb R,\mathbb C,\mathbb H$, with the
    product perturbed by a random symmetric bilinear map of size $h\in\{0,10^{-3},10^{-2}\}$ and
    a perturbed unital diagonal (sum exactly $e$).
  - Results: $\norm{F^2-F}$ up to $5.5\cdot10^{-2}$; the rounded $H$ is idempotent to $10^{-15}$;
    $\dim E_{12}=1,2,4$; $\dim B_1=1$; $\dim B_{12}=2+\dim E_{12}$;
    $\dim E_{3,\{1,2\}}=\dim E_{31}+\dim E_{32}$ in every case.
  - Spin factors $S_m$, $m=2,3,5,9$: $\operatorname{rank}4L_pL_q=m-1$ for $p,q=(1,\pm w)/2$.
  - Non-maximal diagonal in $H_2(\mathbb R)\oplus H_2(\mathbb R)$: link dimensions
    $(1,1,0)$, which confirms Gap 1.
  - In $H_2(\mathbb R)$, $(e_{12}+e_{21})^2=e_{11}+e_{22}$.
- **Not re-reviewed.** `t2-uniformity` itself (in its own round 1); this review takes U1–U4
  above as inputs.

---

# Review of t2-links — round 2
Reviewer: Claude Opus 5.5 (effort xhigh). Node file: `nodes/t2-links.tex` (revised draft, prover Astra).

Verdict: ACCEPT

All three round-1 gaps are fixed.
- The statement is split into (a) any diagonal, (b) maximal size and (c) limit facts, with the
  maximality hypothesis exactly where it is needed.
- Every result that `t2-blocks` (current revision on disk) and `t2-assembly` cite from this node
  is now a clause of the statement.
- The two-vertex clause is a structured step with an elementary proof that does not use C-reset.

No step is false. No ultraproduct transfer is of a forbidden kind, and nothing regressed. The
companion node `t2-uniformity` is accepted in its own round 2, so the inherited facts (U1)–(U5)
are now covered.

## Round-1 gaps

1. **The maximal-diagonal hypothesis was missing — fixed.**
   - (a) covers any $Rh$-diagonal: the two dimension identities, symmetry, and the cross sum
     $\dim E_{S,T}=\sum_{i\in S,j\in T}\dim E_{ij}$, with a threshold depending only on $R$.
     None of these uses scalarity; Steps ⟨1⟩1–⟨1⟩3 (first display) prove them for any diagonal.
   - (b) begins "Suppose the given $Rh$-diagonal has size maximal among unital
     $\tau$-inclusions". Its threshold depends on $R,\tau$. Every use of scalar singletons is
     now under (b): ⟨1⟩3 (second display), ⟨1⟩4, ⟨1⟩5 and ⟨1⟩6.
   - The round-1 counterexample, a non-maximal exact diagonal in
     $H_2(\mathbb R)\oplus H_2(\mathbb R)$ with link dimensions $(1,1,0)$ and $\dim B_1=2$, is
     consistent with (a) and is excluded from (b). That is correct, since $r=3$ is not maximal
     there: $r=4$ is attainable.
   - The square identity and the clique identification in (c) are stated "in limits of (b)".
     The range identification and the dimension test are stated for (a). That matches what
     their proofs use.

2. **Results cited downstream were not in the statement — fixed.** Each item from round 1 is now
   in the statement.
   - The cross sum over pairs → (a), line 3. `t2-assembly` ⟨1⟩2 uses it with absent cross edges
     between different components. These edges are absent because linking means
     $E_{ij}\ne0$ and components are its classes.
   - The symmetry and $\dim B_S=|S|+\sum\dim E_{ij}$ → (a) and (b).
   - $x^2=\norm x^2(p+q)$ → (c). Cited by `t2-blocks` ⟨2⟩1 and ⟨1⟩2⟨2⟩1.
   - The three-point (and four-point) identification $U_{\sum p_i}A_{\mathcal U}\cong H_l(K)$,
     with $p_i\mapsto e_{ii}$ and mixed spaces $\cong K$ → (c). Cited by `t2-blocks` ⟨2⟩3.
   - The fixed-dimension test → (c). Cited by `t2-blocks` ⟨2⟩2.
   - $\prod_{\mathcal U}E_{S_n,T_n}=\{pA_{\mathcal U}q\}$ → (c).

   The revised `t2-blocks` also cites (b) for:
   - $k\in\{1,2,4\}$ when the component has size at least four;
   - the dimension formula $m+\binom m2k$;
   - scalar singleton corners.

   All three are in (b). Each of these facts is now its own ⟨1⟩-step: ⟨1⟩4 square identity,
   ⟨1⟩6 cliques, ⟨1⟩7 dimension test.

3. **The two-vertex clause was proved only in a remark, through C-reset — fixed** (now ⟨1⟩8;
   C-reset is no longer used). I checked every line.
   - $p_\pm=(1,\pm w)/2$ satisfy $p_\pm^2=p_\pm$, $p_+p_-=0$ and $p_++p_-=e$.
   - $\norm{ap_++bp_-}=\lvert a+b\rvert/2+\lvert a-b\rvert/2=\max(\lvert a\rvert,\lvert b\rvert)$,
     so the diagonal is exact, unital and isometric. It is an $Rh$-diagonal at $h=0$.
   - $4L_{p_+}L_{p_-}(b,v)=(0,v-\langle w,v\rangle w)$, which has rank $k$ in $S_{k+1}$. At
     $h=0$, $F^2=F$, so $H=F$.
   - Maximality: for a coordinate image $p=(a,v)$ of a unital $\tau$-inclusion, the spectral
     values $s=a\pm\lvert v\rvert$ satisfy $\lvert s(s-1)\rvert\le\norm{p^2-p}\le\tau$, and
     $\norm p=\max\lvert s\rvert\ge1-\tau$.
     - Each $s$ is within $2\tau$ of $\{0,1\}$.
     - The one of largest modulus is not within $2\tau$ of $0$, because $1-\tau>2\tau$. So it is
       within $2\tau$ of $1$.
     - Hence $t(p)=a\ge(1-2\tau-2\tau)/2=1/2-2\tau$.
     - Unitality gives $\sum_it(v(1_i))=t(e)=1$. So $r\ge3$ forces $1\ge3/2-6\tau$, which is
       impossible for $\tau<1/12$.
   - $\tau=\min(1/4,t_C/2,t_B/2)\le\tfrac12\cdot10^{-320}$ is far inside this range.
   - At $h=0$ the singleton corners are $U_{p_\pm}S_{k+1}=\mathbb Rp_\pm$, which is consistent
     with (b).

## Gaps

None.

## Nits

- **Dictionary (orchestrator, on acceptance).** Move the remark into `dictionary.tex`. It
  covers $F$, $H_{S,T}$, $E_{S,T}$, $E_{ij}$, linking, component and link dimension. "Component"
  is now defined (an equivalence class, when linking is one).
- **Step ⟨1⟩1.** "by testing operators on near-norming vectors as in `t2-uniformity`" could cite
  (U2) by name, as Step ⟨1⟩2 does.
- **(b), last sentence.** "Every positive integer link dimension occurs in a two-vertex component
  of an exact spin factor" would read better with "(the exact diagonal $p_\pm$ of ⟨1⟩8, which
  has maximal size)". The point is that the example satisfies the hypothesis of (b), not only
  the hypothesis of (a).
- **Spin-factor norm.** ⟨1⟩8 uses $\norm{(a,v)}=\max\lvert a\pm\lvert v\rvert\rvert$. This
  equals the dictionary's $\lvert a\rvert+\lvert v\rvert$; one clause saying so would help.

## Checked

- **Regressions.** The rounding (⟨1⟩1), exact integer additivity (⟨1⟩2), transitivity (⟨1⟩5),
  clique identification (⟨1⟩6) and dimension test (⟨1⟩7) are unchanged in substance from
  round 1, and I re-verified them.
  - The bound $\norm{(I+X)^{-1/2}-I}\le\norm X/(1-\norm X)\le2\norm X$ follows from
    $\lvert\binom{-1/2}{k}\rvert\le1$.
  - $H-F=\tfrac12(2F-I)((I+X)^{-1/2}-I)$ gives the displayed $4(2\norm F+1)\norm{F^2-F}$.
  - In the limit, $\Psi\Theta=U_p+U_q+4L_pL_q=I$ on $U_{p+q}A$, and $\Theta\Psi=I$ on the
    $\ell_\infty$-sum.
  - With $[L_x,L_{x^2}]p=(a-b)x/4$: $a=b$, $\lvert a\rvert=\norm x^2$, and $a<0$ is excluded by
    the square-sum axiom.
  - HOS 2.8.20: two present edges of a triangle share a vertex, so the third pair is strongly
    connected.
  - HOS 2.7.8: its hypotheses are met via $c^*c=\lambda1$ from (2.97) and 2.8.18.
- **Ultraproduct transfers.** All are of the allowed kind.
  - (T1) and (T2): norm tests (U2) on explicit polynomials in $L_{p_S}$ and on the fixed
    projections $Q_S$ and $H_{S,T}$, over growing domains, with nothing lifted.
  - (T3): nonzero finite range ⇔ nonzero limit range, via unit representatives.
  - (T4): the dimension test, which transfers only coefficient vectors in a fixed
    $\mathbb R^{k}$, $k\le 9$.
  - (T5): the contradiction arguments of ⟨1⟩5, ⟨1⟩6 and the QED, which return only through T3
    and T4.
  - ⟨1⟩8 involves no ultraproduct.
- **Thresholds.**
  - (a) depends only on $R$, through $b$, $D$ and the contradiction in ⟨1⟩1–⟨1⟩2.
  - (b) depends on $R$ and $\tau$, through Stage 1 and the contradictions in ⟨1⟩5 and the QED.
  - Both are labelled non-effective.
  - Only triples and quadruples are tested, so the threshold does not depend on the size of a
    component.
- **HOS.** I re-read 2.6.5 ((2.66)–(2.70)), 2.8.1, 2.8.9, 2.8.20 and 2.7.8 in
  `refs/hos/joa-m.md`.
- **Numerics** (`python3`; script `r2_spin.py` in the session scratchpad).
  - Minimizing $t(p)$ over spectral pairs allowed by the ⟨1⟩8 constraints:
    - $\tau=10^{-3}$: true minimum $0.4991$, bound $1/2-2\tau=0.498$;
    - $\tau=0.05$: $0.451$ against $0.40$;
    - $\tau\to1/12$: $0.4197$ against $1/3$.

    So the bound holds, and $3\min t>1$ throughout.
  - $\operatorname{rank}4L_{p_+}L_{p_-}=k$ for $k=1,2,3,5,8,11$, with $F^2=F$ to $10^{-16}$.
