# Does N3 require square-root error?

**[Open]** No family forcing square-root error is established here. Write
$e(\Phi)$ for the infimum of the maximum of the three dictionary errors
over all positive unital legs and finite-dimensional JB models. Ordinary
induced norms below are on self-adjoint inputs unless specified.

## A quadratic estimate near an exact factorization

**[Derived]** Suppose $E=DB$ and $BD=I_J$ for positive unital legs, and
$\|\Phi-E\|\le a$, $\|\Phi^2-\Phi\|\le\eta$. Then
$e(\Phi)\le 3(2\eta+a^2)$. In particular, even a sharp
$\sqrt\eta$ distance to an exactly split projection is compatible with
linear N3 error.

1. Put $A=\Phi-E$, $F=\Phi^2-\Phi$. We have
   $F=EA+AE-A+A^2$. Sandwiching by $B,D$ gives
   $BFD=BAD+BA^2D$, so $\|BAD\|\le\eta+a^2$.
2. Take $\Delta=\Phi D$, $\Upsilon=B\Phi$. The forward difference is
   $\Phi E\Phi-\Phi=F-A(I-E)A$, of norm at most $\eta+2a^2$.
   The reverse difference is $BFD+BAD$, of norm at most $2\eta+a^2$.
3. The accepted product estimate (t3-product-free) bounds the third
   error by three times the reverse error. This gives the stated maximum.

**[Consequence]** For an exact positive unital projection $E$ on matrices
one may take its range with the projected Jordan product, inclusion for
$D$ and $E$ with restricted codomain for $B$ (dictionary and the
exact-defect case of N1). Thus a family forcing $c\sqrt\eta$ needs
distance at least $\sqrt{c\sqrt\eta/3-2\eta}$ from every such projection
when the radicand is positive. Hiding a transpose or another positive twist
in a perturbation of size $O(\sqrt\eta)$ of an exact projection cannot work.

## Coherent orientation labels on six or eight dimensions

**[Derived, fixed-encoder optimum and every-model lower bound]** Take
$r=3$ or $4$, $H=\mathbb C^2\otimes\mathbb C^r$ and $0<p<1/8$.
Write $T$ for ordinary transpose and $D(x)=x\oplus T(x)$ on
$J=H_r(\mathbb C)$. This is a unital isometric Jordan embedding.
For a real tag density $h$ put $C_h(X)=\sum_{ij} h_{ji}X_{ij}$ on block
matrices. It is positive unital by diagonalizing $h$ and using vector
compressions. Let
\[
 h_+(b)=\begin{pmatrix}1-b&c\\ c&b\end{pmatrix},\qquad
 h_-(b)=\begin{pmatrix}b&c\\ c&1-b\end{pmatrix},\qquad
 U_b=(C_{h_+(b)}+T C_{h_-(b)})/2 .
\]
Here $c=\sqrt{p(1-p)}/2$ is fixed as $b$ varies; $b=p$ and $b=p/2$
both give positive densities since $c^2\le b(1-b)$. Put $\Phi=D U_p$,
using the complex-linear extensions for the full map. Set
$S_b=(1-b)I+bT$. Then $U_bD=S_b$. The square-root-sized coherence
really occurs in the ambient map: on the off-diagonal tag Pauli $X$
tensored with $I_r$, the output is $2cI$, whereas setting $c=0$ gives
zero.

1. **[Derived, full defect]** With $B(X)=(X_{11}+T X_{22})/2$,
   $(I-T)U_p=(1-2p)(I-T)B$. This follows by cancellation of the two
   equal off-diagonal tag coefficients. Thus
   $\Phi^2-\Phi=-p(1-2p)D(I-T)B$ and its **full** norm is exactly
   $\eta=2p(1-2p)$. The upper bound follows from contractivity of
   $B,D,T$ on full matrices (each is a sum, direct sum or composition
   of compressions and transposes with the indicated weights).
   For equality test $D(y)$ with $y=i(E_{12}-E_{21})$, since $BD=I$.
2. **[Derived, exact optimization over all decoders for this $J,D$]**
   The minimum of the maximum of the dictionary errors is exactly $p$.
   For an arbitrary decoder $V$, testing the forward and reverse errors on
   $D(y)$ and $y$ bounds $\|S_p-I\|=2p$ by their sum, since $D$ is
   isometric. Conversely take $V=U_{p/2}$. The reverse error is $p$;
   the product error equals the reverse error since $D$ preserves Jordan
   products and $x=x\circ1$. For the forward error, $U_{p/2}-U_p$
   is $p(I-T)(X_{11}-X_{22})/4$ on $X$, of norm at most $p$,
   attained on $D(y)$. This positive decoder preserves the entire
   coherent off-diagonal coefficient.
3. **[Derived, all intermediate algebras]** In fact
   \[
       p\,\frac{2(1-3p)}{2-3p}\ \le\ e(\Phi)\ \le\ p .
   \]
   For any competing legs $D',V$ with maximum error $t\le p$, set
   $z=D(y)$ and $w=Vz$. Since $\Phi z=(1-2p)z$, positivity and
   unitality give $\|w\|\ge1-2p-t\ge1-3p$ by forward accuracy and
   contractivity of $D'$. Moreover
   $2p\|w\|\le\|(I-VD')w\|+\|V(D'V-\Phi)z\|
                  \le t(1+\|w\|)$.
   This proves the claimed lower bound, which also holds for $t>p$.
   Consequently $e(\Phi)/\eta\to1/2$. This tests all JB-algebras
   directly and leaves no square-root lower bound for this twist.
4. **[Failed attack, pure nonorthogonal labels]** One can maximize the
   coherence by setting $c=\sqrt{p(1-p)}$. Both tag states are now
   pure, with vector overlap $2\sqrt{p(1-p)}$. The decoder of step 2
   at $b=p/2$ loses positivity. Nevertheless the original $U_p$
   has forward error zero, reverse and product errors $2p$, and the
   defect calculation in step 1 still holds. A positivity obstruction
   for one attempted improvement of a decoder misses the target rate.

**[Numerical check]** The script
[scratch/adversary-sqrt/tag_decoder.py](../scratch/adversary-sqrt/tag_decoder.py)
minimizes the two matrix-witness errors in the one-parameter decoder
family under tag positivity. For both $\dim H=6$ and $8$, at
$p=0.1,0.01,0.001$ it returned $b=p/2$ and error $p$ to the shown
precision. The optimum over unrestricted positive decoders follows from
step 2, independently of this scalar optimization.

## Positive factorization of the spectral rank

**[Derived, reduction of the all-model quantifier]** Write $P$ for the
spectral idempotent, $R=\operatorname{ran}P$, $m=\dim_{\mathbb R}R$,
and $\rho=\|P-\Phi\|\le4\eta$ for $\eta\le1/16$. Suppose
$D,U$ are positive unital and $\dim_{\mathbb R}J=m$. If
$\|DU-\Phi\|\le b$ and $k=b+\rho<1$, then
\[
  \|UD-I_J\|\le k/(1-k),\qquad
  e(\Phi)\le\max\{b,3k/(1-k)\}.
\]
Indeed $\|Ux\|\ge(1-k)\|x\|$ on $R$, since
$\|(DU-I)x\|\le k\|x\|$. Thus $U|_R$ is bijective by equality
of dimensions. For $w=Ux$ with $x\in R$,
$(UD-I)w=U(DU-I)x$. The bound follows using the norm of the inverse
and the product estimate. In particular any exact positive unital
factorization through a JB-algebra of this dimension has all three
errors $O(\eta)$, with the original legs. The individual encoding
maps and decoding maps may include arbitrary positive matrix maps.

**[Derived, converse dimension constraint]** If both composition errors
are at most $t<1$ and $\rho+t+t/(1-t)<1$, then necessarily $\dim J=m$.
Indeed $Q=D(UD)^{-1}U$ is a projection of rank $\dim J$ with
$\|Q-P\|\le\rho+t+t/(1-t)$. Each projection is injective on the
other's range when their difference has norm less than one. In particular,
a putative $c\sqrt\eta$ lower bound requires a comparable lower bound
already for the *forward* distance to positive unital factorizations of
dimension $m$. Precisely, every such forward error $b$ must satisfy
$b\ge c\sqrt\eta/(3+c\sqrt\eta)-\rho$ when $c\sqrt\eta<1$,
by the preceding inequality. This permits testing cone factorization
without controlling the reverse leg of every competitor.

## Mixtures with no common matrix corner

**[Derived, uniform linear bound]** If $E,F$ are any two positive
unital idempotents on the ambient matrix algebra and
$\Phi=(1-t)E+tF$, then $e(\Phi)\le9\|\Phi^2-\Phi\|_{sa}$. Their
ranges can have different models, different supports, or different
orientations. The hypotheses permit $\|E-F\|$ of order one.

1. Interchange $E,F$ so $0\le t\le1/2$. Factor $E=DB$, $BD=I$ as
   above. Put $K=(E-F)^2$. As linear operators,
   $\Phi^2-\Phi=-t(1-t)K$, $EKE=E-EFE$ and $FKF=F-FEF$.
2. With $\Delta=\Phi D$, $\Upsilon=B\Phi$, the forward difference
   is $-t(1-t)K+t^2(FEF-F)$ by expansion. Hence its norm is at most
   $t\|K\|\le2\|\Phi^2-\Phi\|$.
3. The reverse difference is $(2t-t^2)B(F-E)D=-(2t-t^2)BKD$.
   For $t>0$ its norm is at most
   $(2-t)\|\Phi^2-\Phi\|/(1-t)\le3\|\Phi^2-\Phi\|$.
   At $t=0$ the two legs are exact. Apply the product estimate.
   Thus even a nearly idempotent mixture of distant projections onto
   incompatible graph embeddings fails to force square-root error.

## Partial transpose and symmetric reduction maps

**[Derived, noisy partial transpose]** Let $d\ge2$,
$\Gamma=I\otimes T$ on $M_d\otimes M_d$, and
$F(X)=\operatorname{Tr}(X)I/d^2$. Suppose
$\Phi=(1-a-b)I+a\Gamma+bF$ is positive, where $a,b\ge0$,
$a+b\le1$, and $\|\Phi^2-\Phi\|\le\eta\le1/32$.
Then $e(\Phi)\le4\eta$ uniformly in $d$.

1. For $z=(|11\rangle+|22\rangle)/\sqrt2$, evaluate $\Phi(zz^*)$
   on $(|12\rangle-|21\rangle)/\sqrt2$. The identity term contributes
   zero, the partial transpose $-a/2$, and the scalar term $b/d^2$.
   Hence $a\le2b/d^2$. In particular adding a nonzero weight of partial
   transpose to the identity without the scalar term fails positivity.
2. On the trace-zero, $\Gamma$-even and $\Gamma$-odd subspaces the
   eigenvalues are $1-b$ and $1-b-2a$. The even subspace is nonzero,
   so $b(1-b)\le\eta$. If $b\le1/2$ then $b\le2\eta$ and
   both eigenvalues exceed $1/2$ since $a\le b/2$. If $b>1/2$ then
   $1-b\le2\eta$ and $|1-b-2a|\le1-b$ since $a\le1-b$.
   The spectral idempotent is therefore $I$ in the first case and $F$
   in the second, by diagonalizing the commuting involution and trace
   projection in the dictionary formula. Both split positively, with
   exact reverse and product and forward error at most $4\eta$.

**[Derived, transpose and Breuer–Hall symmetry classes]** On $M_n$ let
$F$ be normalized trace onto scalars and $S$ be ordinary transpose or
$S(X)=JX^{\mathsf T}J^*$ with the standard real unitary skew-symmetric
symplectic matrix $J$ (even $n$). Every positive unital map in the real
linear span of $I,S,F$ has $e(\Phi)\le4\eta$ for $\eta\le1/32$.
This includes the normalized map $(nF-I-S)/(n-2)$ for symplectic
$S$, $n>2$, and positive unital combinations in that span.

1. The commuting involution $S$ and projection $F$ give three joint
   subspaces: scalars, even traceless matrices and odd matrices.
   The spectral idempotent is $I$, $F$, $(I+S)/2$, or
   $P_*=F+(I-S)/2$, since the scalar eigenvalue is one and each of the
   other two scalar eigenvalues is rounded to zero or one. Repeated
   eigenvalues and zero-dimensional subspaces only duplicate cases.
2. The first three projections are positive. For $n\ge3$, choose
   a rank-one $q$ orthogonal to $S(q)$: for transpose take the vector
   $(e_1+i e_2)/\sqrt2$, and for symplectic transpose a coordinate
   vector. The expectation of $P_*q$ in the range of $S(q)$ is
   $1/n-1/2\le-1/6$. Thus $P_*$ is at distance at least $1/6$ from
   every positive map, exceeding $4\eta$. For $n=2$,
   $P_*q=I/2+(q-S(q))/2\ge0$ for every rank-one $q$, so $P_*$
   itself is positive by spectral decomposition. Dimension one is
   immediate. In all cases the feasible spectral projection is
   positive, so take its exact range legs at forward cost $4\eta$.

## Restrictions on possible counterexamples

**[Derived, rank window]** Assume the N2 model and smallness regime in
t3-theorem and t3-repair-sums, with $s=\eta+\rho+\delta\le K\eta$,
$K=5+485R_B$. For each complex or quaternionic matrix summand of rank
$r$, one can choose local positive legs with errors (before unit
normalization) at most
\[
  200000\min\{rs,\ s+1/r\}
\]
from the corresponding signed legs. This statement concerns any rank,
including $r$ on either side of $1/\sqrt s$.

1. For the $rs$ branch use the trace shift in t3-repair-sums
   step $\langle1\rangle3$ and the state/trace decoder in
   step $\langle1\rangle5$. In the latter proof (4) and the quadratic
   estimates preceding its last inequality are independent of $r$.
   The final estimate there is at most $1000rs$ whenever $rs\le1$;
   for $rs>1$ a state times the unit gives a bound of $1+\|T\|<3$.
2. For large $r$ use the complementary-anchor decoder in
   step $\langle1\rangle4$. Its estimate
   $4\rho+(344s+3/r)(1+2s)$ uses only $r\ge2$.
   For the encoder, in the Bernoulli construction of step
   $\langle1\rangle9$ omit the diagonal term: with
   $B=x^{1/2}O$ put $A_q=(1_i-q)Bq+qB^*(1_i-q)$.
   Use the field-specific phases and real covariance of step
   $\langle1\rangle3$ to obtain positive real-linear $L_q$ by the
   same sandwich formula. For every $q$, $\|A_q\|\le1$ on effects.
   The difference between $L_q(x)$ and
   $\mathbb E_O v_i(A_q q A_q)$ is at most $342s$ by (1).
   The expectation of this difference for a Bernoulli subset of
   density $t$ is a polynomial of degree at most five vanishing at
   zero. The interpolation bound of step $\langle1\rangle9$ gives
   a norm bound $75\cdot342s$ on its derivative at zero, i.e. on
   the sum of singleton differences.
3. For a singleton $q_j$, $A_{q_j}e_j=(1_i-q_j)Be_j$. The column
   second moment is $x/r$ by averaging $O$, over either field.
   Summing gives the mean model output
   $(1-2/r)x+\operatorname{diag}(x)/r$. Its distance to $x$ is
   at most $3/r$ on contractions. Thus $\sum_j L_{q_j}$ is positive
   linear of distance at most $2\cdot75\cdot342s+6/r$ from $v_i$,
   by passing from effects to contractions and using $\|v_i\|\le2$.
   For rank one the $rs$ branch suffices in the displayed bound.
4. For real, scalar and spin blocks use the linear repair in
   t3-repair-sums. With the convention $\max\varnothing=0$, put
   $b=206000\max\{s,\max_{r}\min(rs,s+1/r)\}$, the inner maximum
   taken over complex and quaternionic ranks. The two unnormalized
   assembled distances are at most $4b+680s$ and $b$ by its step
   $\langle1\rangle6$. For $s$ sufficiently small each is below $1/2$,
   since $\min(rs,s+1/r)\le s+\sqrt s$ for every $r$. Normalization
   multiplies each distance by at most four. The reverse error is then
   at most $4(4b+680s)+4(1+\delta)b$, the forward error is bounded by
   this plus $\rho$ (using the signed factorization and contractivity
   of the repaired decoder), and the product costs at most three times
   the reverse bound. In particular $e(\Phi)\le100b$ in this regime.
5. Consequently a family satisfying $e(\Phi)\ge c\sqrt\eta$ as
   $\eta\downarrow0$ must have **some complex or quaternionic block of
   rank comparable to $1/\sqrt\eta$** in each such N2 model. Indeed
   with $d=c/(100\cdot206000)$ and $K\eta\le(d/2)\sqrt\eta$,
   some rank has $rs\ge d\sqrt\eta$ and $s+1/r\ge d\sqrt\eta$,
   hence $d/(K\sqrt\eta)\le r\le2/(d\sqrt\eta)$.
   It follows, for example, that a single complex matrix model with
   $r\sqrt\eta\to\infty$ also cannot attain the square-root rate.
   This rules out a fixed ambient dimension even without the explicit
   dimension-dependent trace repair on both legs.

**[Failed attack, count of distinguishable frame outcomes]** Another
proposed obstruction would put a full frame of $n$ outcomes into an
ambient space of dimension $n-1$, then use the trace budget of a POVM.
Already the signed N2 model forces
$n(1-16(\eta+\delta))\le\dim H$ for $\eta+\delta<1/32$.
In fact take the restriction of $v$ to the coordinate algebra of any
frame in $J$. Steps $\langle1\rangle3$–$\langle1\rangle4$ of
t3-repair-comm use only the product and norm bounds on this restriction,
and its unitality. They give a positive unital map from this coordinate
algebra within $15(\eta+\delta)$ of $v$ there. Its atom effects have
norm at least $1-\delta-15(\eta+\delta)$; their ordinary traces sum
to $\dim H$. Hence the bound. A deficit of one frame outcome cannot
give a square-root lower bound merely by comparing $1/n$ to $\eta$.

**[Comparison with stochastic rounding]** The sharp four-state family
in the proof of Theorem 1 of
[the stochastic paper](../refs/aism-paper/main.tex) has
$Q_\lambda=A_\lambda M_\lambda$ and
$\|M_\lambda A_\lambda-I\|=2\lambda^2$.
The distance at least $\lambda$ from a stochastic idempotent exploits
the equality of certain rows of any competing idempotent. Positive
legs only have to recover the two intermediate coordinates approximately,
which these very matrices do within $2\lambda^2$; the product estimate
gives $6\lambda^2$. The coherent orientation example above likewise
has a visible amplitude of order $\sqrt p$ but loses only order $p$ on
a transpose-odd observable. The every-model witness measures that loss.

**[Open]** The outstanding case includes a complex or quaternionic
summand in the critical rank window and approximate spectral ranges
with no known forward positive factorization of the spectral rank.
None of the bounds here either constructs the required lower bound
there or excludes it.
