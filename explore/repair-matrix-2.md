# Positive repair for complex and quaternionic matrix factors

Research draft for plan ⟨1⟩5 ⟨2⟩4. Tags describe arguments in this file. Repository review is pending.

[PROVED] **⟨1⟩1. Setup.** Use the dictionary spectral idempotent and let
$v:J\to R$ be the given unital $\delta$-isomorphism. Write $T=v^{-1}P$,
$\rho=\frac32((1-4\eta)^{-1/2}-1)$ and $s=\eta+\rho+\delta$.
For $s\le 1/8$, $Tv=I$, $vT=P$, $\|v\|\le1+\delta$ and
$\|T\|\le(1+\rho)/(1-\delta)\le1+2s$. These follow from $P|_R=I$,
the dictionary bound $\|P-\Phi\|_{sa}\le\rho$ and the two norm bounds on $v$.

[PROVED] **Draft theorem.** Suppose $J$ is any finite direct sum of
$H_r(F)$, $F=\mathbb R,\mathbb C,\mathbb H$, spin factors and real scalar blocks
(split each $\ell_\infty$ into scalars). For $s\le 10^{-12}$ there are positive unital
legs with both signed-leg distances and all three dictionary errors at most
$200000\sqrt{s}$. No bound on ranks, spin dimensions or the number of blocks
is used. The result is conditional on the supplied global $v$. All norms of
maps below are on self-adjoint inputs. The last section addresses sharpness
for the rectangular construction. Section ⟨1⟩9 gives a different encoder with
linear cost for real matrix blocks, and hence a linear theorem for arbitrary
sums of real matrix, spin and scalar blocks.

### Transfer of a sandwich

[PROVED] **⟨1⟩2.** For $a,b\in J$, with $U_a b=2a\circ(a\circ b)-a^2\circ b$,
\[
 \|\Phi(v(a)v(b)v(a))-v(U_a b)\|\le 340s\|a\|^2\|b\|. \tag{1}
\]
Here $U_a b=aba$ on the matrix blocks, including the quaternionic ones by
associativity. We give the transfer argument to specify what is required of $\Phi$.

[PROVED] ⟨2⟩1. For range contractions $A,B,C$ let
$h(A,B)=A\circ B-P(A\circ B)$ and $G(A)=\Phi(A^2)-\Phi(A)^2$.
Kadison gives $0\le G(A)\le I$; $\|A-\Phi A\|\le\rho$ gives
$\|\Phi G(A)\|\le\eta+2\rho\le 2s$ by subtracting $\Phi(A^2)$
from $\Phi^2(A^2)$. Also $\|h(A,A)+G(A)\|\le3\rho$.
The seminorm $N(Z)=\|\Phi(Z^2)\|^{1/2}$ is the supremum of the real
quadratic seminorms from the states $\lambda\Phi$. Thus $G(A)^2\le G(A)$
and polarization at $(A\pm B)/2$ give
$N(h(A,B))\le 2(\sqrt{2s}+3\rho)$.

[PROVED] ⟨2⟩2. For a state $\lambda$, the real form
$K(X,Y)=\lambda\Phi(\Phi(X\circ Y)-\Phi X\circ\Phi Y)$ is positive
semidefinite by Kadison. We have $K(C,C)\le2s$ and
$K(h,h)\le\|\Phi^2(h^2)\|\le N(h)^2$. Also $Ph=0$,
$\|h\|\le3$, and hence $\|\Phi h\|\le3\rho$. Replacing $P$ by
$\Phi^2$ on $C\circ h$ costs at most $3(\rho+\eta)$.
Cauchy–Schwarz for $K$ followed by a supremum over $\lambda$ yields
$\|P(C\circ h)\|\le3(\rho+\eta)+3\rho+
2\sqrt{2s}(\sqrt{2s}+3\rho)\le13s$.

[PROVED] ⟨2⟩3. Scale to model contractions. Expand the ambient sandwich
by the same $U$ identity. Replacing the outer $\Phi$ by $P$ costs at most
$8\rho$, since $\|v\|\le2$. Inserting $P$ at each inner Jordan product
costs in total at most $3\cdot8\cdot13s$ by ⟨2⟩2 and homogeneity.
Each of the resulting nested products differs from the corresponding
$v$-image by at most $(1+\rho)(1+\delta)\delta+\delta\le5\delta$,
using the stipulated product estimate twice. The sum is bounded by (1).

### Local encoders on individual blocks

[PROVED] **⟨1⟩3.** Write $e_i$ for the central unit of block $i$ and
$v_i$ for $v$ on that block, extended into $J$ by zero before applying $v$.
There are positive maps $D_i$ with $\|D_i-v_i\|\le700\sqrt{s}$.
These maps need not preserve units. For $x\ge0$ in a block,
$v_i(x)\ge-(\delta/2)\|x\|I$, by testing $v$ on
$2x/\|x\|-1_J$ for $x\ne0$.

[PROVED] ⟨2⟩1. In a matrix block use $\tau=\operatorname{Re}\operatorname{Tr}/r$.
If $r\sqrt{s}<1$, put $D_i(x)=v_i(x)+(r\delta/2)\tau(x)I$.
This works by $r\tau(x)\ge\|x\|$ on positives, at cost $\le\sqrt{s}/2$
when $s>0$. For a spin block the scalar part $\tau(a,w)=a$ satisfies
$2\tau(x)\ge\|x\|$ on positives, so $D_i=v_i+\delta\tau(\cdot)I$
works at cost $\delta$. These formulas include scalar blocks.

[PROVED] ⟨2⟩2. In a matrix block with $r\sqrt{s}\ge1$ put
$m=\lceil r\sqrt{s}\rceil$, $\alpha=m/r$. Choose a uniform coordinate
projection $q$ of rank $m$, $p=1_i-q$, and independently a uniform
permutation matrix whose nonzero entries are independently uniform in
$\{\pm1\}$, $\{\pm1,\pm i\}$ or $\{\pm1,\pm i,\pm j,\pm k\}$,
respectively. Call the latter matrix $O$. On effects set
\[
 z=p x^{1/2}Oq,\qquad A=z+z^*,\qquad
 D_i(x)=\alpha^{-1}\mathbb E\Phi\big(v_i(A)
       (v_i(q)+\tfrac\delta2 I)v_i(A)\big).                  \tag{2}
\]
The middle factor is positive by ⟨1⟩3. We verify real linearity, in
particular the quaternionic covariance.

[PROVED] ⟨3⟩1. Regard $F^r$ as a real Euclidean space with inner product
$\operatorname{Re}(u^*w)$, and denote the real matrix of a right
$F$-linear operator $M$ by $M_{\mathbb R}$. Each column of $O$ is
uniform over the signed real orthonormal coordinate basis of this space,
of real dimension $dr$, $d=\dim_{\mathbb R}F$. Distinct columns have
zero cross covariance by their independent signs conditional on their
positions. Given $q$, a selected column of $z$ therefore has real
covariance $(pxp)_{\mathbb R}/(dr)$, by the real matrix identity
$M_{\mathbb R}M_{\mathbb R}^{\mathsf T}=(MM^*)_{\mathbb R}$ for
$M=px^{1/2}$. The other columns vanish. Every ambient entry before
averaging in (2) is a real quadratic polynomial in the real coordinates
of $z$ (componentwise for complex entries). Its expectation is consequently
real linear in $x$, which defines the extension to all of the block.
Positivity on effects gives positivity on its cone.

[PROVED] ⟨3⟩2. Since $z=pzq$, $\|A\|=\|z\|\le1$ and $AqA=zz^*$.
Conditionally $\mathbb E_O OqO^*=\alpha 1_i$ by permutations, so
$\mathbb E_O zz^*=\alpha pxp$. Equation (1) and the shift in (2)
cost at most $342s$ before division by $\alpha$. On contractions, take
the difference of the two spectral parts, at cost $684s/\alpha$.
Finally $\mathbb E_q pxp=x-2\alpha x+\mathbb E_q qxq$ with
$\|\mathbb E_q qxq\|\le\alpha$ by order. Thus
$\|D_i-v_i\|\le684s/\alpha+6\alpha\le696\sqrt{s}$.

### Decoding a matrix block

[PROVED] **⟨1⟩4.** For each matrix block there is a positive map $T_i$
with $\|T_i-\pi_i T\|\le 10000\sqrt{s}$, where $\pi_i$ is coordinate
projection. The estimates below compare with the whole signed leg,
including inputs from all the other blocks.

[PROVED] ⟨2⟩1. For any state $f$ of $J$, $fT$ is unital of norm at most
$1+2s$. A state on the ambient space differs from it by at most $2s$:
the hermitian density $Y$ of $fT$ has trace one, and replacing it by
$Y_+/\operatorname{Tr}Y_+$ changes the trace norm by
$2\operatorname{Tr}Y_- =\|Y\|_1-1\le2s$.

[PROVED] ⟨2⟩2. For $r\sqrt{s}\ge1$, take each real coordinate unit vector
$e$ in the block in turn, set $p_e=1_i-ee^*$ and let $\sigma_e$ be the
state from ⟨2⟩1 for $f(y)=e^*y_i e$. For $u\in F^r$ set
$A_e(u)=(p_e u)e^*+e(p_e u)^*$. It is real linear,
$\|A_e(u)\|=|p_e u|$, and $A_e(u)e=p_e u$. Define $W_e(X)$ by
\[
 u^*W_e(X)u=\mathbb E_h\ \sigma_e\Phi\big(v_i(A_e(uh))Xv_i(A_e(uh))\big),
                                                               \tag{3}
\]
where $h$ is uniform over the finite group of units used in (2).
The real quadratic form in (3) is invariant under right multiplication
by that group. Its real symmetric representing operator commutes with
each right multiplication, since these are orthogonal. They span all
right scalar multiplications over $\mathbb R$, so the operator is right
$F$-linear, hence represented by a hermitian matrix over $F$. This proves
existence, uniqueness and real linearity. Positivity follows by testing
all $u$, and $\|W_e\|\le4$. On $X=v(y)$, (1) costs $340s|u|^2\|y\|$;
replacing $\sigma_e$ by $fT$ on the resulting $v$-image costs at most
$4s|u|^2\|y\|$. The resulting quadratic form is $u^*p_e y_i p_e u$,
since conjugation fixes real scalars.

[PROVED] ⟨2⟩3. Put $W=r^{-1}\sum_e W_e$. For contractions $y$,
$r^{-1}\sum_e p_e y_i p_e=(1-2/r)y_i+\operatorname{diag}(y_i)/r$,
at distance at most $3/r$ from $y_i$. Hence $T_i=W\Phi$ is positive
and $\|T_i-\pi_i T\|\le4\rho+(344s+3/r)(1+2s)$ by inserting $WP=WvT$.
This gives the asserted bound at large rank. A different construction
for small rank follows.

[PROVED] **⟨1⟩5. Trace-state construction for small matrix blocks and
all spin blocks.** Let $k=r$ for a small matrix block and $k=2$ for a
spin block. Use its trace state $\tau$ from ⟨1⟩3, and write
$f=\tau\pi_i$. Take the density $D$ of the state approximating $fT$
in ⟨1⟩4, ⟨2⟩1. We claim
\[
 \|[\sqrt D,v(y)]\|_2\le24\sqrt{s}\|y\|\qquad(y\in J),       \tag{4}
\]
in the unnormalized Hilbert–Schmidt norm. This estimate uses positive
endpoint states, including when a block carries zero weight.

[PROVED] ⟨2⟩1. First let $y$ be a symmetry ($y^2=1_J$), and put
$B=v(y)/(1+\delta)$. The two spectral projections of $y_i$ are
$p_\pm=(1_i\pm y_i)/2$. The positive functionals
$x\mapsto\tau(p_\pm\circ x_i)$ sum to $f$, have weights
$t_\pm=\tau(p_\pm)$ and take values $\pm t_\pm$ on $y$.
For matrices this follows by diagonalizing $p_\pm$ and cyclicity of
the real trace; for spins it follows directly from
$\tau((a,w)\circ(b,z))=ab+w\cdot z$ and $a\ge|w|, b\ge|z|$
on positives. Normalize the nonzero functionals to states and use ⟨1⟩4,
⟨2⟩1 to obtain densities $D_\pm$ within $2s$ of their composites with
$T$. Omit zero-weight terms throughout. Thus
$\mu=\sum t_\pm D_\pm$ satisfies $\|\mu-D\|_1\le4s$, and
$\operatorname{Tr}D_\pm(I\mp B)\le\delta+2s\le3s$ since $Tv(y)=y$.

[PROVED] ⟨2⟩2. Form the block row $F=[\sqrt{t_+D_+},\sqrt{t_-D_-}]$
and the sign operator $S$ on its columns. Then $FF^*=\mu$ and
$\|BF-FS\|_2^2\le6s$ by $(B\mp I)^2\le2(I\mp B)$.
For $Z=\left(\begin{smallmatrix}0&F\\F^*&0\end{smallmatrix}\right)$,
$V=\operatorname{diag}(B,S)$, taking matrix entries in an eigenbasis of
$Z$ gives $\|[V,|Z|]\|_2\le\|[V,Z]\|_2$, by the scalar
Lipschitz bound for absolute value. Its upper diagonal block yields
$\|[B,\sqrt\mu]\|_2^2\le2\|BF-FS\|_2^2\le12s$.
For positive $M,N$ put $G=\sqrt M-\sqrt N$. Cyclicity gives
$\|M-N\|_1\ge\operatorname{Tr}\operatorname{sign}(G)(M-N)
=\operatorname{Tr}|G|(\sqrt M+\sqrt N)\ge\operatorname{Tr}G^2$;
in an eigenvector of $G$ of eigenvalue $g$, the diagonal of
$\sqrt M+\sqrt N$ is at least $|g|$. Hence
$\|[B,\sqrt D]\|_2\le(\sqrt{12}+4)\sqrt{s}$. Multiplying by
$1+\delta$ gives (4) for symmetries. Each contraction is a convex
combination of symmetries by taking random signs on its spectral
projections with means equal to its eigenvalues. In a direct sum take
the choices in all blocks together. Spin spectral projections for a
nonzero vector part are $(1,\pm w/|w|)/2$. Linearity proves (4).

[PROVED] ⟨2⟩3. For model contractions $a,y$ we have
\[
 |\operatorname{Tr}(\sqrt D v(a)\sqrt D v(y))- f(a\circ y)|\le300s .
                                                               \tag{5}
\]
Indeed replacing the first trace by $\operatorname{Tr}D(v(a)\circ v(y))$
costs at most $\tfrac12\|[\sqrt D,v(a)]\|_2\|[\sqrt D,v(y)]\|_2$
by expansion and trace cyclicity, hence at most $288s$.
Replacing $D$ by $fT$ on this Jordan product costs at most $8s$.
Finally $T(v(a)\circ v(y))=v^{-1}P(v(a)\circ v(y))$ differs from
$a\circ y$ by at most $\delta/(1-\delta)\le2s$.

[PROVED] ⟨2⟩4. Define $W(X)$ in the block by the real trace pairing
\[
 \tau(b\circ W(X))=\operatorname{Tr}\big(\sqrt D D_i(b)\sqrt D X\big).
                                                               \tag{6}
\]
The left pairing is an inner product, explicitly the normalized real
trace pairing or $ab+w\cdot z$ on a spin block. For a primitive matrix
projection $b=uu^*$, $|u|=1$, the normalized evaluation
$k\tau(b\circ z)=u^*zu$; for a spin endpoint $b=(1,w)/2$, $|w|=1$,
it is $z_0+w\cdot z_{\rm vec}$. These evaluations detect positivity
and norm by the spectral theorem or spin norm. Thus (6) and
positivity of $D_i$ give positivity of $W$. Write
$D_i(b)=v_i(b)+c\tau(b)I$, with $c=r\delta/2$ or $c=\delta$,
respectively. Since $\tau(b)=1/k$, evaluation of (6) at $v(y)$
and (5) give
$\|Wv-\pi_i\|\le 300ks+2c\le302ks$. Here the correction contributes
$c|\operatorname{Tr}Dv(y)|\le2c\|y\|$, after multiplying by $k$.
Since $v$ is unital, $\|W\|=\|W(I)\|\le1+302ks$, by order.
Set $T_i=W\Phi$. Inserting $WP=WvT$ gives
$\|T_i-\pi_iT\|\le(1+302ks)\rho+302ks(1+2s)\le1000ks$.
Since $ks\le\sqrt{s}$ for the small ranks and for $k=2$ in our regime,
this concludes the proof of the local decoding bound, including spin
blocks. The zero-dimensional spin vector part can simply be treated
as a scalar block.

### Assembly and the three errors

[PROVED] **⟨1⟩6.** Set $E_i=v(e_i)$, and define the positive maps
\[
 D'(x)=\sum_i\Phi(E_i D_i(x_i) E_i),\qquad T'(X)=(T_i(X))_i .
\]
The maximum norm on the target of $T'$ gives
$\|T'-T\|\le10000\sqrt{s}$. For the encoder, first replace each
$D_i(x_i)$ in $D'(x)$ by $v_i(x_i)$, for a contraction $x$.
The order error in either direction is at most
$700\sqrt{s}\sum_i\Phi(E_i^2)\le2800\sqrt{s}I$:
the sum equals $\mathbb E\Phi(v(\sum_i\epsilon_i e_i)^2)$ for independent
uniform signs $\epsilon_i$, and each square is at most $4I$.

[PROVED] ⟨2⟩1. Polarizing (1) at $(a\pm c)/2$ shows that
$\Phi((v(a)v(b)v(c)+v(c)v(b)v(a))/2)$ is within $680s$ of
$v((U_{(a+c)/2}-U_{(a-c)/2})b)$ for contractions $a,b,c$.
For two independent sign vectors $\epsilon,\theta$, take
$a=\sum_i\epsilon_i e_i$, $c=\sum_i\theta_i e_i$,
$b=(\epsilon_i\theta_i x_i)_i$. The model expression inside $v$ is
exactly $x$, since $U$ on central scalars is multiplication by their
squares. The expected ambient expression is
$\sum_i\Phi(E_i v_i(x_i)E_i)$, since the sign average keeps just the
three coincident indices. Hence $\|D'-v\|\le2800\sqrt{s}+680s
\le3500\sqrt{s}$. This use of $\Phi$ requires no ambient orthogonality
of the $E_i$.

[PROVED] ⟨2⟩2. For a positive map $L$ into the ambient algebra or $J$,
with $g=L(1)$ and $b=\|g-1\|\le1/2$, normalize by $U_{g^{-1/2}}L$.
On matrices this is conjugation. On spin blocks one may also implement
it in complex hermitian matrices: on $(\mathbb C^2)^{\otimes m}$ take
$\gamma_j=Z^{\otimes(j-1)}\otimes X\otimes I^{\otimes(m-j)}$
for the Pauli $Z,X$. They square to $I$, anticommute in pairs, and are
traceless. Hence $(a,w)\mapsto aI+\sum_j w_j\gamma_j$ preserves the
product, norm and cone (the vector part has eigenvalues $\pm|w|$ for
$w\ne0$). Spectral functions of a single element and symmetric
sandwiches lie in the block by spectral decomposition and the $U$
identity. Thus normalization gives a positive unital contraction $L'$
and $L=U_{g^{1/2}}L'$. Subtracting the two factors in the sandwich
one at a time gives $\|L-L'\|\le(1+\|g^{1/2}\|)\|g^{1/2}-1\|\le3b$
by scalar spectral calculus. Apply this to $D',T'$ (the respective $b$
are at most $3500\sqrt{s}$ and $10000\sqrt{s}$). The resulting
$\Delta,\Upsilon$ satisfy
\[
 \|\Delta-v\|\le14000\sqrt{s},\qquad
 \|\Upsilon-T\|\le40000\sqrt{s}.
\]

[PROVED] **⟨1⟩7. QED.** Inserting $\Upsilon v$ and $v\Upsilon$,
respectively, in the two compositions and using ⟨1⟩1 and contractivity
bounds the first inverse error by $14000\sqrt{s}+(1+\delta)40000\sqrt{s}
\le55000\sqrt{s}$ and the ambient composition error by this plus $\rho$.
For completeness, a positive unital map $S$ between these algebras
satisfies Kadison on hermitians: for a spectral sum $z=\sum t_j p_j$,
$S(z^2)-(Sz)^2=\sum_j U_{Sz-t_j1} S(p_j)\ge0$ by expansion.
Positivity of $U$ follows by matrix sandwiches, using the realization
above for spin blocks. Write $M=\Upsilon\Delta$ and $t=\|M-I\|$.
Then $(Mz)^2\le\Upsilon((\Delta z)^2)\le M(z^2)$, so after subtracting
$z^2$ the difference is order-bounded between $-2t\|z\|^2 1$ and
$t\|z\|^2 1$. Polarize at $(x\pm y)/2$ to obtain $3t$ on unit inputs.
This gives the stated $200000\sqrt{s}$ bound. For $s=0$ the two signed
legs are unital contractions and positive by the centered contraction
test, so the conclusions hold exactly. Rationalization gives
$\rho=6\eta/[\sqrt{1-4\eta}(1+\sqrt{1-4\eta})]\le6\eta$
for $\eta\le1/8$, hence the rate is $O(\sqrt{\eta+\delta})$ near zero.
Away from zero the three factorization errors are at most two using
any positive unital scalar-state legs.

### Sharpness for the rectangular encoder

[PROVED] **⟨1⟩8.** For arbitrarily large even $r$ there are exact positive
projections and signed models with $s=8/r^2$ for which every choice
$1\le m<r$ in (2), after unit normalization, has distance at least
$1/(2r)$ from $v$. The normalized scalar-state alternative in the
real-matrix draft also has distance of order $1/r$ even if its mixing
weight is optimized subject to positivity. Thus allowing an adaptive
choice between these recipes cannot give a uniform linear encoder
estimate. This is a lower bound for the recipes.

[PROVED] ⟨2⟩1. Use $J=B(\mathbb C^r)_{sa}$, $P=\Phi=I$ and $h=r^{-2}$.
Let $S$ be diagonal with equally many $+1,-1$, $C(x)=SxS$,
$v=(1+h)I-hC$, where $I$ here denotes the identity map.
It is unital, bijective (its Schur multiplier coefficients $d_{ij}$
equal $1$ or $1+2h$ according as the two signs agree or differ),
and $\|v-I\|\le2h$. The product defect is at most
$2h(1+2h)+2h+2h\le8h$ by changing one factor at a time and then
the output product. Thus $\delta=8h$ is admissible and $\eta=0$.
Choose two distinct equal-sign coordinates $a,b$ and let
$x=e_a e_b^*+e_b e_a^*$, a unit input fixed by $v$.

[PROVED] ⟨2⟩2. In (2), put $c=\delta/2$, and write $Z_{ij}=d_{ij}z_{ij}$.
Since $v(q)=q$, the integrand is $(1+c)ZZ^*+cZ^*Z$.
For any hermitian input $y$, conditional on $q$ its first term before
the factor $1+c$ has entries
\[
 (\mathbb E_O ZZ^*)_{il}
 =\mathbf1_{i,l\notin q}\,y_{il}\,r^{-1}\sum_{j\in q}d_{ij}d_{lj}.
\]
This follows from the one-column covariance for effects and then by
linearity. The second expectation is diagonal by independent column
signs, with entries depending only on the diagonal of $y$ (expand
$\sum_i |Z_{ij}|^2$). For $y=I$ the averaged output $g$ is diagonal
and scalar, by permutation symmetry within the two sign classes and by
exchange of the classes. Its scalar value is at least
$(1+c)(1-\alpha)$ after division by $\alpha$, since $d_{ij}\ge1$.
For $y=x$ only the two indicated off-diagonal entries survive. Each is
bounded above, after division by $\alpha$, by
$(1+c)(1+2h)^2(1-\alpha)(r-m-1)/(r-1)$, using the probability that
both indices miss $q$. Hence the normalized coefficient is at most
$(1+2h)^2(1-m/(r-1))$. Its distance from one is at least
$1/(r-1)-5h\ge1/(2r)$ for even $r\ge12$.

[PROVED] ⟨2⟩3. For completeness consider $(1-t)v+t\omega(\cdot)I$
with any state $\omega$ and $0\le t\le1$. Pair opposite-sign basis
vectors $e_j,e_l$ and take both unit vectors $(e_j\pm e_l)/\sqrt2$
in each pair. The resulting $r$ rank-one projections form an orthonormal
basis resolution of the unit and $C$ interchanges the two in each pair.
Some atom $p$ has $\omega(p)\le1/r$ and on its partner $v(p)$ takes
value $-h$. Positivity forces $t\ge rh/(1+rh)=1/(r+1)$.
On $x$ from ⟨2⟩1 the distance to $v$ is at least $t$, since $x$ has
eigenvalues $\pm1$ and its distance from every scalar is at least one.
Conversely the uniform trace at $t=rh/(1+rh)$ suffices, since
$v(y)\ge-h\|y\|I$ and $r\tau(y)\ge\|y\|$ for $y\ge0$; its distance
from $v$ is at most $(2+2h)t$. The identity legs solve this instance
exactly and are within $2h$ of
the corresponding signed legs (for $v^{-1}$ use its Schur multipliers
or its geometric series in $C$). The example leaves open a uniform
linear encoder estimate for other constructions.

### A linear encoder after changing the real-matrix construction

[PROVED] **⟨1⟩9.** For $F=\mathbb R$ the local encoder error in ⟨1⟩3
can be improved to $206000s$ at every rank. The two changes to (2) are
to retain the selected diagonal entries and to extract the singleton
terms by differentiation. Differentiation is used to bound a sum of
positive maps.

[PROVED] ⟨2⟩1. On a real matrix block and an effect $x$, put
$B=x^{1/2}O$, with $O$ a uniform signed permutation. For a coordinate
projection $q$ and $p=1_i-q$, put
\[
 A_q=pBq+qB^{\mathsf T}p+q\operatorname{diag}(B),\qquad
 L_q(x)=\mathbb E_O\Phi(v_i(A_q)(v_i(q)+\tfrac\delta2 I)v_i(A_q)).
\]
The off-diagonal part has norm at most one and the diagonal part also
has norm at most one. For fixed $q$, every entry of $A_q$ is real
linear in $B$. Each column of $B$ has covariance $x/r$ and distinct
columns have zero cross covariance as in ⟨1⟩3. Thus $L_q$ extends to
a positive real linear map. For a singleton $q=e_je_j^{\mathsf T}$,
$A_qe_j=Be_j$, including its diagonal coordinate. Consequently
$\sum_{j=1}^r\mathbb E_O A_{e_je_j^{\mathsf T}}e_je_j^{\mathsf T}
 A_{e_je_j^{\mathsf T}}=x$ since the columns of $B$ give $BB^{\mathsf T}=x$.

[PROVED] ⟨2⟩2. Select each diagonal index of $q$ independently with
probability $t\in[0,1]$ and let
\[
 F_x(t)=\mathbb E_q\big[L_q(x)-\mathbb E_O v_i(A_qqA_q)\big].
\]
For each $q$ the norm of the bracket is at most
$340s\cdot4+8\delta\le1368s$ by (1), so this holds for $F_x(t)$
throughout the interval. Its entries are polynomials of degree at most
five. Indeed $A_q$ has degree at most two in the diagonal indicator
variables, and the middle factor has degree at most one in both terms.
Reduce each positive power of an indicator to that indicator, then
replace each square-free monomial of degree $k$ by its expectation
$t^k$. Also $F_x(0)=0$.

[PROVED] ⟨2⟩3. Interpolation at $0,1/5,\ldots,1$ bounds
$\|F'_x(0)\|\le75\sup_t\|F_x(t)\|$. Indeed the derivative coefficient
for the $j$th node, $j>0$, has absolute value
$5\binom5j/j$ by differentiating its Lagrange basis product at zero;
their sum is below $75$. The zeroth coefficient multiplies zero.
Differentiating the Bernoulli subset probabilities at zero keeps the
sum of the singleton brackets (the empty bracket vanishes). By ⟨2⟩1
this yields
\[
 \left\|\sum_j L_{e_je_j^{\mathsf T}}(x)-v_i(x)\right\|
 \le 75\cdot1368s
\]
on effects. The sum is positive and real linear, and the difference
bound on contractions is at most twice this, below $206000s$.

[PROVED] ⟨2⟩4. On a real block (3) can use one $e$ and the lift
$A(u)=ue^{\mathsf T}+eu^{\mathsf T}-(e^{\mathsf T}u)ee^{\mathsf T}$
without projecting $u$. Its norm is at most $3|u|$ and $A(u)e=u$.
The same proof gives $\|Wv-\pi_i\|\le9\cdot344s$ and $\|W\|\le36$,
so $\|W\Phi-\pi_i T\|\le36\rho+3096s(1+2s)\le6300s$.
With ⟨1⟩5 for spins ($k=2$), the assembly in ⟨1⟩6–7 gives linear
bounds for every sum of real matrix, spin and scalar blocks. Explicitly
the unnormalized encoder costs at most $(4\cdot206000+680)s$, the
unnormalized decoder at most $6300s$. Normalization costs at most a
factor four on each distance; inserting these in ⟨1⟩7 bounds all three
errors by $11000000s$ for $s\le10^{-12}$.

[PROVED] **Limit of the retained-diagonal formula.** Over $\mathbb C$
or $\mathbb H$, a self-adjoint matrix has real diagonal. For instance
$Be_j=e_j i$ cannot be the $j$th column of any self-adjoint $A_q$.
Replacing the diagonal by its real part in ⟨1⟩9, ⟨2⟩1 fails even with
$x=I$: with the permutation fixing $j$ and its nonzero phase equal to
$i$, the purported column becomes zero. Thus the exact singleton
identity in that argument loses positive diagonal mass on averaging
at $x=I$. The complex and quaternionic estimates above are square-root
bounds for both legs. A rank-uniform linear decoder over these fields,
and a linear encoder outside the two recipes covered by ⟨1⟩8, remain
open in this draft.


[PROVED] **Limit of the complementary-corner decoder.** Even with
$Phi=v=I$ on $H_r(mathbb C)$, on model inputs (3) gives exactly
$p_e y p_e$ at each anchor. Averaging the anchors gives
$(1-2/r)y+operatorname{diag}(y)/r$, whose value on $I$ is
$(1-1/r)I$. For $rge2$ its unital normalization shrinks an
off-diagonal matrix unit pair by $(r-2)/(r-1)$, an error of $1/(r-1)$.
Thus the $1/r$ term in ⟨1⟩4, ⟨2⟩3 is intrinsic to that formula even
with exact sandwich transfer. This identifies the obstruction when
seeking a linear-rate decoder by that route.
