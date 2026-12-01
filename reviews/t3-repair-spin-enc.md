# Review of t3-repair-spin-enc — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5. This replaces an earlier, unrecorded round-1 text in this file, which also
said ACCEPT and listed overlapping nits.

## Gaps
None. Every step of the main statement and of both remarks is correct with the stated constants. The
constants do not depend on `m`, `dim H` or `Φ`.

## Nits
1. **Leftover prompt text in the statement (lines 11–12).** "the requested bound $C(\eta+\delta)$" is
   not defined anywhere in the repo. Replace it with "the constant is $1$, independent of $m$ and
   $\dim H$", or drop the sentence.
2. **$\delta\ge0$ is used but not stated.** Step ⟨1⟩2 needs $1+\delta>0$. Since
   $\norm{v(1,0)}=\norm1=1$ and the upper bound gives $1\le1+\delta$, this is automatic for $H\ne0$.
   Say so in one clause, or write $\delta\ge0$ in the hypotheses.
3. **Hypotheses used are much weaker than those stated. Worth recording.** The main statement uses only
   three facts: $v$ is unital, $v$ maps into a real subspace of $\BHsa$, and
   $\norm{v(0,w)}\le(1+\delta)|w|$. It does not use multiplicativity, bijectivity, the lower norm bound,
   or anything about $\Phi$ beyond the existence of $R$. Saying so makes the node reusable for any
   unital map $S_m\to\BHsa$ of norm at most $1+\delta$, for example after a reset step.
4. **Scope: $J=S_m$ exactly, not a spin summand.** The rescaling works because the order unit maps to
   $1\in B(H)$, so the vector part only has to be dominated by multiples of $1$. If
   $J=S_m\oplus J'$, the vector part of the spin block would have to be dominated by the image of that
   block's unit, which is not $1$ and is not positive in general. This node does not cover that case.
   `plan.tex` ⟨1⟩5⟨2⟩4 ("Done for: … spin-factor encoder") and the summary should say "for $J$ a single
   spin factor", so nobody reads it as covering spin summands of a direct sum.
5. **Dependencies.** `dag.md` lists `t3-signed-legs`, while `\nodehead` lists only dictionary entries.
   The main statement needs neither node. Remark 1 uses $U_0=v^{-1}P$ from `t3-signed-legs` and the
   facts $P^2=P$ and $\norm{P-\Phi}_{sa}\le r$, which are dictionary entries but are proved in
   `n1-spectral`, still a draft. Put `t3-signed-legs` and `n1-spectral` in the header and mark them as
   needed only for Remark 1.
6. **Lamport format.**
   (a) Remark 1 proves five estimates in prose. If any later node cites them (the spin-decoder node
   probably will), turn the remark into a numbered statement with steps ⟨1⟩1–⟨1⟩4: the bound on
   $\norm{U_0}_{sa}$, the identity $U_0\Delta(a,w)=(a,w/(1+\delta))$, the two composition bounds, and
   the effect of an $s$-perturbation.
   (b) In Remark 2 the header of step ⟨1⟩2 holds an intermediate fact ($\sum_i|b_i|\ge1$) together
   with its proof. The fact the QED step needs, $\norm{T-S}\ge\sqrt h$, appears only at the end of the
   `\pf`. Put $\norm{T-S}\ge\sqrt h$ in the step header.
   (c) Cross-references read "step~1" or "Step~2"; use ⟨1⟩1 and ⟨1⟩2.
7. **Remark 2, closing sentence.** It would be sharper to state the inequality outright:
   $\operatorname{dist}(T,\text{positive unital})\ge\sqrt{(\norm T-1)/2}$, while $\norm T-1=2h\to0$. So no
   bound $C(\norm T-1)$ with $C$ universal can hold, and the best possible rate is no better than the
   square root. For calibration: $S(p_{j,\pm})=(h,\pm h e_j)$ attains $\sqrt{2h}$, so the lower bound
   is sharp up to a factor $\sqrt2$ (see Checked). Adding this would show the $\sqrt{\cdot}$ rate is
   the true one for this example.
8. Remark 1, "for every unit vector $w$", silently assumes $m\ge1$. This is harmless, but $S_0$ is
   allowed by the dictionary's wording.

## Checked
- **Definitions against the sources.** In `dictionary.tex` and HOS 6.1.3 and 6.1.6
  (`refs/hos/joa-m.md`), $S_m=\R\oplus\R^m$ has cone $a\ge|w|$, order unit $(1,0)$ and norm
  $|a|+|w|$. The $\delta$-isomorphism definition gives a unital map with a two-sided norm bound and a
  multiplicativity bound. The norm on $R$ is the operator norm. Kitaev's Prop. 3.1 (`prop_P`) gives
  only $O(\delta)$. The explicit $r_\eta$ follows from
  $P-\Phi=\tfrac12(2\Phi-I)[(I-4(\Phi-\Phi^2))^{-1/2}-I]$ and $\norm{2\Phi-I}\le3$, and it is the
  `n1-spectral` claim.
- **Step ⟨1⟩1.** This is the upper bound applied to $(0,w)$, whose spin norm is $|w|$. Correct.
- **Step ⟨1⟩2, positivity for every $m$.** $v(0,w)\in R\subset\BHsa$ is hermitian with norm at most
  $(1+\delta)|w|$. So $-|w|1\le v(0,w)/(1+\delta)\le|w|1$, and $\Delta(a,w)\ge(a-|w|)1\ge0$ on the
  cone. Nothing here depends on $m$ or $\dim H$. Also $\Delta(1,0)=1$.
- **QED.** Unitality gives $v(a,w)=a1+v(0,w)$. Then
  $\Delta-v=-\tfrac{\delta}{1+\delta}v(0,\cdot)$, so
  $\norm{(\Delta-v)(a,w)}\le\delta|w|\le\delta\norm{(a,w)}$. The extreme points of the unit ball of
  $S_m$ are $(\pm1,0)$ and $(0,u)$ with $|u|=1$, so exactly
  $\norm{\Delta-v}=\tfrac{\delta}{1+\delta}\sup_{|u|=1}\norm{v(0,u)}\le\delta$. The values lie in $R$
  because $1=v(1,0)\in R$. The statement matches the `dag.md` row and plan ⟨1⟩5⟨2⟩4 ("rescale vector
  part") with no weakening.
- **Remark 1.** $\norm{P}_{sa}\le1+r$ and $\norm{v^{-1}}\le(1-\delta)^{-1}$ give the bound on
  $\norm{U_0}_{sa}$. $P$ fixes $\Delta(a,w)=v(a,w/(1+\delta))\in R$, so
  $U_0\Delta(a,w)=(a,w/(1+\delta))$ and $\norm{U_0\Delta-I}=\delta/(1+\delta)$, with equality for
  $m\ge1$. $vU_0=P$ on $\BHsa$, since $v$ maps onto $R$. Then
  $\Delta U_0-\Phi=(\Delta-v)U_0+(P-\Phi)$ gives $r+\delta(1+r)/(1-\delta)$. $\norm\Delta=1$ follows
  from step ⟨1⟩1 and unitality, so an $s$-perturbation of $U_0$ adds at most $s$ to each bound. The
  cone reformulation $f(X)\ge|F(X)|\iff f(X)\ge\langle u,F(X)\rangle$ for all unit $u$ is correct. The
  remark leaves the decoder open, as it says.
- **Remark 2.** $T(1)=(2mh,0)=(1,0)$. A pair with equal signs contributes scalar $\pm2h$ and no vector
  part. An opposite pair contributes vector $\pm4he_j$. This gives
  $\norm{T(\sigma)}\le1+2h(2\sqrt k-k)\le1+2h$, with equality at $k=1$. The spin norm is convex, so
  sign vectors suffice. For positive unital $S$: $\sum|u_i|\le\sum a_i=1$, and $T$'s vector parts have
  total length $2m\cdot2h=2$, so $\sum|b_i|\ge1$. Rademacher orthogonality and Cauchy–Schwarz give
  $\max_\sigma|\sum\sigma_ib_i|\ge\sqrt h$, and the spin norm is at least the vector length.
  Precomposing with diagonal extraction keeps the norm and restricts competitors correctly. The remark
  says honestly that it does not model $T=v^{-1}P$, which matches the plan's "so the repair must use
  $\Phi$".
- **Numerics** (`numpy`/`scipy`, script in scratch, not committed):
  - Instances $(\dim H,m)\in\{(2,2),(4,3),(4,4),(8,6),(8,5)\}$. $\Phi$ mixes the trace projection onto a
    Clifford spin factor with a unitarily rotated transpose. That map is positive but not completely
    positive, with sampled $\eta$ up to $3\times10^{-2}$.
  - $P$ was computed by the spectral formula, with $P^2=P$ checked. $v=$ ($P\circ$ distorted Clifford
    embedding) plus a scalar shift $\langle c,w\rangle1$, $|c|=\epsilon$, which makes $v$ non-positive:
    $\lambda_{\min}v(1,u)$ reached $-0.27$.
  - $\delta$ is the maximum of the optimised vector-norm excess and the sampled norm and product
    defects. In every case $\lambda_{\min}\Delta(1,u)>0$ (2000 random $u$),
    $\max\norm{(\Delta-v)(0,u)}\le\delta$, and $U_0\Delta(a,w)=(a,w/(1+\delta))$ to $10^{-14}$.
  - Sampled $\norm{\Delta U_0-\Phi}_{sa}$ stayed well below $r+\delta(1+r)/(1-\delta)$.
  - Rescaling by $\delta'=\tfrac12\delta_{\rm vec}$ instead gave negative eigenvalues. So the rescaling
    must use the full vector-norm excess, as the statement does.
  - Remark 2 for $m=1,\dots,7$: exhaustive sign enumeration gives $\norm T=1+2h$ to machine precision.
    Random positive unital $S$ all had $\norm{T-S}\ge\sqrt h$. The explicit $S=(h,\pm he_j)$ gives
    exactly $\sqrt{2h}$.
- **Build.** A copy of `nodes/main.tex` compiled in scratch with no errors. The only warning from this
  file is the `T1/cmr/m/scit` font substitution, which comes from `\pf` inside the italic remark.
