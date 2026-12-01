# A linear rate for positive matrix factorization

**[Derived in this draft, pending review]** Under the model hypotheses of `nodes/t3-repair-sums.tex`, all three N3 errors are at most
$3\cdot10^{69}s$, where $s=\eta+\rho+\delta$. The estimate includes complex
and quaternionic blocks, uniformly in rank and number of blocks.
Substitution of the same N2 coefficient as in `nodes/t3-theorem.tex`
gives $3\cdot10^{69}(5+485R_B)\eta$ on its small-defect interval.
The large numerical constant keeps the polynomial estimates elementary.
Section 4 constructs the decoder first. Section 5 uses the same cyclic
rectangular matrices in the opposite sandwich to construct the encoder.

## 1. Tests against candidate obstructions

**[Derived, every model] ⟨1⟩1.** If the two composition errors of any
positive unital pair are at most $t$, then
$\|\Phi^2-\Phi\|_{sa}\le4t$. Indeed $F=\Delta\Upsilon$ has
$\|F^2-F\|_{sa}\le t$ by factoring through $\Upsilon\Delta-I$,
and $\|\Phi^2-F^2\|_{sa}\le2t$ by contractivity. The full induced
norm of a hermiticity-preserving map is at most twice its hermitian
norm by decomposition into real and imaginary parts. Thus for the
actual full defect $\eta$ the largest N3 error is always at least
$\eta/8$. Nonzero defects tending to zero occur already for
$\Phi=(1-a)I+aE$, $E$ the normalized trace projection on $M_2$,
as $\Phi^2-\Phi=-a(1-a)(I-E)$.

**[Derived, a perturbation test] ⟨1⟩2.** Suppose $G,B$ are exact positive
unital legs with $BG=I$ and $E=GB$ on the ambient space.
Put $d=\|\Phi-E\|_{sa}$. The pair $D=\Phi G$, $U=B\Phi$ has
\[
 \|DU-\Phi\|_{sa}\le 2d^2+\eta,\qquad
 \|UD-I\|\le d^2+2\eta .
\]
Indeed $\Phi^2-\Phi E\Phi=(\Phi-E)(I-E)(\Phi-E)$ and $\|I-E\|\le2$.
For the reverse estimate write $L=\Phi-E$. Since $BE=B$, $EG=G$,
$B(\Phi^2-\Phi)G=BLG+BL^2G$. Therefore
$\|B\Phi G-I\|\le\eta+d^2$ and $\|B\Phi^2G-B\Phi G\|\le\eta$.
The product error is at most three times the reverse estimate by
`t3-product-free`. In particular, even a family separated from the
chosen exact retract by order $\sqrt\eta$ cannot give the proposed
lower bound when $d=O(\sqrt\eta)$. This test applies with arbitrary
unital positive decorations $x\mapsto x\oplus N(x)$ and first-corner
compression, including choices of $N$ outside the CP class.
The identity/transpose mixtures are treated in `explore/adversary-n3.md`,
§2. The construction below does not require proximity to an exact retract.

## 2. Transfer of a fixed Jordan polynomial

**[Derived] ⟨1⟩3.** Let $J$ be the supplied special model, $P$ the spectral
projection, $v:J\to R$ its unital $\delta$-isomorphism, $T=v^{-1}P$,
and $\rho$ the spectral bound on $\|P-\Phi\|_{sa}$. Assume
$0<s\le10^{-12}$. The case $s=0$ has exact positive legs $v,T$
by `t3-repair-sums`, step ⟨1⟩7. We use its steps ⟨1⟩1–2 and the
accepted `n1-weighted-kadison`. Thus $\|v\|\le2$, $\|T\|\le1+2s$,
$Tv=I$, $vT=P$.

For an ambient hermitian $z$ put
\[
 n(z)=\|\Phi(z^2)\|^{1/2},\qquad
 b_s(z)=\|z\|+s^{-1}\|\Phi z\|+s^{-1/2}n(z).
\]
The seminorm $n$ is the supremum of the Hilbert seminorms from
$\lambda\Phi$ with $\lambda$ an ambient state. All three terms satisfy
the triangle inequality.

**[Derived] ⟨2⟩1.** If $c$ is a range contraction and $b_s(z)\le1$,
then $b_s(c\circ z)\le14$. The weighted Kadison bound gives
$\|\Phi(c\circ z)\|\le s+3\sqrt{\eta s}+4\eta\le8s$.
To propagate the square estimate, take $Y=(I-z^2/2)^{-1}$.
Then $I\le Y\le I+z^2$ and $\Phi Y\le (1+s)I$.
The positive unital map
$X\mapsto(\Phi Y)^{-1/2}\Phi(Y^{1/2}XY^{1/2})(\Phi Y)^{-1/2}$
satisfies Kadison's inequality on $Y^{-1/2}cY^{-1/2}$. After
conjugation this gives
\[
 \Phi(cY^{-1}c)\ge(\Phi c)(\Phi Y)^{-1}(\Phi c)
 \ge (\Phi c)^2-sI .
\]
Thus $\Phi(cz^2c)\le2(G(c)+sI)$ with
$G(c)=\Phi(c^2)-(\Phi c)^2\ge0$. Since $\|\Phi c-c\|\le\rho$,
$\|\Phi G(c)\|\le\eta+2\rho\le2s$. Apply $\Phi$ to the last upper
bound and change $\Phi^2$ back to $\Phi$ at cost $\eta$ to get
$\|\Phi(cz^2c)\|\le7s$. Finally
$(c\circ z)^2\le(cz^2c+zc^2z)/2$ and $zc^2z\le z^2$, so
$n(c\circ z)\le2\sqrt s$. Together with $\|c\circ z\|\le1$ these
estimates even give $b_s(c\circ z)\le11$.

**[Derived] ⟨2⟩2.** If $b_s(z),b_s(w)\le1$, then $b_s(z\circ w)\le3$.
For every state $\omega=\lambda\Phi$,
$|\omega(z\circ w)|\le\omega(z^2)^{1/2}\omega(w^2)^{1/2}\le s$.
Also $(z\circ w)^2\le(zw^2z+wz^2w)/2\le(z^2+w^2)/2$, and the
operator norm of $z\circ w$ is at most one.

**[Derived] ⟨2⟩3.** For model contractions $a,b$,
$b_s(v(a)\circ v(b)-v(a\circ b))\le70$.
For range contractions $c,d$, write $h=c\circ d-P(c\circ d)$.
Then $\|h\|\le3$, $\|\Phi h\|\le3\rho$ since $Ph=0$,
and $n(h)\le2(\sqrt{2s}+3\rho)$ by
`t3-repair-sums`, ⟨1⟩2, ⟨2⟩1 (Kadison on squares and polarization).
This gives $b_s(h)\le15$. Apply it to $v(a)/2,v(b)/2$, then add the
range error $P(v(a)\circ v(b))-v(a\circ b)$, of norm at most $\delta$.
Its $b_s$ norm is at most $\delta(1+s^{-1}+s^{-1/2})\le3$.

**[Derived] ⟨2⟩4.** For any Jordan monomial $m$ of length $k\ge1$
in model contractions $a_j$,
\[
 \|\Phi(m(v(a_j)))-v(m(a_j))\|\le3\cdot100^{k-1}s. \tag{1}
\]
Indeed for a pair $(a,X)$ of model and ambient hermitians, use
$M(a,X)=\|a\|+b_s(X-v(a))$. The three preceding steps and bilinearity
give
$M(a\circ b,X\circ Y)\le100M(a,X)M(b,Y)$: the four coefficients
of the product of the two sums can be bounded by $71,28,28,3$.
Initially $M(a_j,v(a_j))\le1$. At the end
$\|\Phi X-v(a)\|\le s b_s(X-v(a))+2\rho\|a\|\le3sM(a,X)$.
The constant monomial $1$ transfers exactly.

## 3. A cyclic matrix polynomial with three self-adjoint variables

**[Derived] ⟨1⟩4.** Write $w^*$ for reversal of a word in three
self-adjoint letters, and $[w]=w+w^*$. For $1\le k\le11$, every
$[w]$ of length $k$ is a real linear combination of length-$k$ Jordan
monomials with coefficient absolute sum at most $4000^k$.

**⟨2⟩1.** In lengths one and two use $[a]=2a$, $[ab]=2a\circ b$.
In length three use
$atb+bta=2((a\circ t)\circ b+(b\circ t)\circ a-(a\circ b)\circ t)$.
For the induction at length $k\ge4$, two moves on $[w]$ have sign
minus modulo explicitly represented Jordan polynomials. Rotation by
one position satisfies $[au]+[ua]=2a\circ[u]$. Exchanging endpoints
satisfies
\[
 [aub]+[bua]=a[u]b+b[u]a .
\]
The right side has the length-three representation just given with
$t=[u]$. Each move (also a reverse rotation) has an additive Jordan
term with coefficient sum at most $6\max_{j<k}4000^j$ by induction.

**⟨2⟩2.** At least two letter positions agree. Interchange these by
at most $2k-1$ adjacent transpositions, an odd number (move one letter
to the other position, then move the displaced one back). Each adjacent
swap can be effected by at most $k$ rotations, an endpoint exchange
and the inverse rotations. It therefore has sign minus. At the end
the word is unchanged and the total sign is minus, so twice $[w]$ is
the sum of the accumulated Jordan terms with signs. For $k\le11$ the
number of moves is at most $(2k-1)(2k+1)\le483$, and the asserted
bound follows after division by two. This real polynomial identity
holds in both the ambient complex matrix algebra and associative
quaternionic matrices with their adjoints.

**[Derived] ⟨1⟩5.** Let $p_1(t)=t(t-1)/2$, $p_2(t)=1-t^2$,
$p_3(t)=t(t+1)/2$, and interpret subscripts cyclically modulo three.
Put
\[
 Z(b,A)=\sum_{j=1}^3 p_j(b) A p_{j+1}(b).
\]
For hermitian $b,A,y$ in the model, with $\|b\|\le1$, put
$Z_0=Z(b,A)$, $\widehat Z=Z(v(b),v(A))$. Then
\[
 \begin{split}
 \|\Phi(\widehat Z^*v(y)\widehat Z)-v(Z_0^*yZ_0)\|
 &\le K s\,\|A\|^2\|y\|,\\
 \|\Phi(\widehat Z v(y)\widehat Z^*)-v(Z_0yZ_0^*)\|
 &\le K s\,\|A\|^2\|y\|,\qquad K=10^{65}. \tag{2}
 \end{split}
\]
Here and below matrix elements supported on one summand are extended
by zero. To interpret the polynomials globally, use any unital
special matrix realization of $J$, with ordinary associative products.
The final sandwich in (2) is in $J$ by ⟨1⟩4. On quaternionic blocks
the calculation agrees with ordinary quaternionic matrix multiplication
in its standard complex realization.

**⟨2⟩1.** Normalize $A,y$ to contractions by homogeneity. Each
sandwich polynomial is self-adjoint with real coefficients, has length
at most eleven and word coefficient absolute sum at most $25$
(the three $p_j$ have sums $1,2,1$). Replace each word by half its
reversal sum in the expansion, which leaves this polynomial unchanged.
Apply ⟨1⟩4 and (1) and sum. The cost is at most
$25\cdot3\cdot4000^{11}\cdot100^{10}s<10^{65}s$.
Moreover $\|\widehat Z\|\le150\|A\|$ since all three $p_j(v(b))$
have norm at most five and $\|v\|\le2$.

**[Derived] ⟨1⟩6.** In a matrix block $H_r(F)$, $F=\mathbb C$ or
$\mathbb H$, $r\ge3$, choose a partition of the coordinates into three
parts with orthogonal projections $P_j$ of ranks at least
$\lfloor r/3\rfloor$. Set $b=-P_1+P_3$. For $1\le m\le\lfloor r/3\rfloor$
take coordinate isometries $V_j:F^m\to P_j F^r$ and define
$V=(V_1+V_2+V_3)/\sqrt3$. For any right-$F$-linear rectangular
matrix $C:F^m\to F^r$ put
\[
 L=\sqrt3\sum_j P_j C V_{j+1}^*,\qquad A(C)=L+L^* .
\]
Then $A(C)$ is real linear in $C$, $\|A(C)\|\le2\sqrt3\|C\|$,
$Z(b,A(C))=L$, and $LV=C$. Indeed the three blocks defining $L$
have orthogonal initial and final subspaces, giving the norm estimate.
The $p_j(b)$ are the chosen coordinate projections in the selected
block. A directed three-cycle contains none of its reversed edges,
so applying $Z$ discards all the blocks of $L^*$ and retains $L$.
The identity $LV=C$ follows by $V_j^*V_k=\delta_{jk}I_m$.
On other summands $A=0$, so $Z_0=0$ there as well. This is the step
that retains every complex or quaternionic component of $C$.

## 4. A positive decoder first

**[Derived] ⟨1⟩7.** For block $i$ of rank $r\ge3$ as above there
is a positive map $T_i$ with $\|T_i-\pi_i T\|\le100Ks$.
Set $m=1$ and denote the unit column $V$ by $e$. The state
$f(y)=e^*y_i e$ gives a unital functional $fT$ of norm at most
$1+2s$. Normalizing the positive part of its trace density gives an
ambient state $\sigma$ with $\|\sigma-fT\|\le2s$, as in
`t3-repair-sums`, ⟨1⟩4. For a column $u$ let
$\widehat Z_u=Z(v(b),v(A(u)))$. Define $W_i(X)$ by
\[
 u^*W_i(X)u =
 \mathbb E_h\,\sigma\Phi(\widehat Z_{uh}^* X\widehat Z_{uh}), \tag{3}
\]
where $h$ is uniform over $\{\pm1,\pm i\}$ or over
$\{\pm1,\pm i,\pm j,\pm k\}$ according to the field.

**⟨2⟩1.** The right side is a real quadratic form in $u$, invariant
under these right scalar multiplications. Its symmetric real
representing operator commutes with the finite group, hence with the
real span of all its elements, which includes all right scalars.
It is therefore right-$F$-linear and hermitian, giving a unique
$W_i(X)$. The form is linear in hermitian $X$ and positive for $X\ge0$.
The operator bound in ⟨1⟩5 gives $\|W_i\|\le 150^2\cdot12$.

**⟨2⟩2.** For unit $u$ and a contraction $y$ in the whole model, (2)
costs at most $12Ks$ on $X=v(y)$. On the resulting
$v(Z_0^*yZ_0)$ the cost of replacing $\sigma$ by $fT$ is at most
$12s$, since $\|L\|\le\sqrt3$. The model evaluation is exactly
$(uh)^*y_i(uh)=u^*y_i u$ by $Le=uh$ and reality of the quadratic
form. Thus $\|W_i v-\pi_i\|\le(12K+12)s$.
Set $T_i=W_i\Phi$. Inserting $P=vT$ gives
$\|T_i-\pi_i T\|\le\|W_i\|\rho+\|W_iv-\pi_i\|\|T\|\le100Ks$.
The construction estimates arbitrary ambient inputs after this last
precomposition by $\Phi$.

## 5. The encoder from the same rectangular matrices

**[Derived] ⟨1⟩8.** For the same block there is a positive map $D_i$
with $\|D_i-v_i\|\le200Ks$, where $v_i$ is $v$ on the block extended
by zero. Set $m=\lfloor r/3\rfloor$, $q=VV^*$ and $\alpha=m/r\ge1/5$.
Let $O$ be the first $m$ columns of a uniform permutation matrix with
independent uniform phases from the group in (3) on the nonzero
entries. For an effect $x$ put $C=x^{1/2}O$ and use the notation
$\widehat Z_C=Z(v(b),v(A(C)))$. Define
\[
 D_i(x)=\alpha^{-1}\mathbb E_O
       \Phi\big(\widehat Z_C\,(v_i(q)+(\delta/2)I)\,\widehat Z_C^*\big).
 \tag{4}
\]
The middle is positive because $2q-1_J$ is a model contraction
(with $q$ extended by zero), and $v$ is unital of norm at most $1+\delta$.

**⟨2⟩1.** Formula (4) extends real linearly on $H_r(F)$. Every
entry of the integrand is a real quadratic polynomial in the coordinates
of $C$, since $b$ is fixed. With $d=\dim_{\mathbb R}F$, each column
of $O$ has real covariance $I_{dr}/(dr)$, by the uniform coordinate
and phase choices. Distinct columns have zero cross covariance by
independent signs. Therefore each column of $C$ has covariance
$x_{\mathbb R}/(dr)$, where the subscript denotes the matrix of the
right-linear operator in real coordinates. This is real linear in
$x$. These second moments give the claimed extension. Its positivity
follows from (4) on effects and scaling.

**⟨2⟩2.** For an effect $x$, $\|C\|\le1$. Dropping the scalar shift
costs at most $(\delta/2)150^2\cdot12$ before the factor
$\alpha^{-1}$. On the resulting sandwich (2) costs at most $12Ks$.
The model sandwich is $LqL^*=(LV)(LV)^*=CC^*$.
Since $\mathbb E OO^*=\alpha I$, the average is exactly $\alpha x$.
Thus the error on effects is bounded by
$5(12K+135000)s$. Subtract the positive and negative spectral parts
of a contraction to get $\|D_i-v_i\|\le200Ks$.

## 6. Assembly and rate

**[Derived, pending independent review] ⟨1⟩9.** Apply ⟨1⟩7–8 in all
complex and quaternionic blocks of rank at least three. In ranks at
most two use the small-rank trace estimates of `t3-repair-sums`,
steps ⟨1⟩3 and ⟨1⟩5, whose costs are at most $2000s$. Use step
⟨1⟩9 there for real matrix blocks, and its spin and scalar estimates
for the remaining factors. Thus in every block the unnormalized local
encoder and decoder errors are at most $200Ks$ and $100Ks$.

**⟨2⟩1.** Write $E_i=v(1_i)$. Form the positive maps
$D'(x)=\sum_i\Phi(E_i D_i(x_i) E_i)$ and $T'(X)=(T_i(X))_i$.
The maximum norm gives $\|T'-T\|\le100Ks$. Step ⟨1⟩6 of
`t3-repair-sums` gives $\sum_i\Phi(E_i^2)\le4I$ by random signs.
Replacing $D_i$ by $v_i$ inside the sum thus costs at most $800Ks$
in order on contractions. That same step's two independent sign
averages and polarized sandwich transfer give an additional $680s$
to compare with $v$. Hence $\|D'-v\|\le1000Ks$.

**⟨2⟩2.** If $s\le(2000K)^{-1}$, normalize at the units by sandwiching
with the inverse square roots of $D'(1),T'(1)$. The normalization estimate
of `t3-repair-sums`, ⟨1⟩6, adds at most three times each unit error.
This yields positive unital $\Delta,\Upsilon$ with distances at most
$4000Ks,400Ks$ from $v,T$. Inserting the signed legs, using
$Tv=I$, $vT=P$, $\|v\|,\|T\|\le2$ and $\|P-\Phi\|_{sa}\le\rho$,
bounds both composition errors by $10000Ks$. The product error is
at most $3\|\Upsilon\Delta-I\|$ by `t3-product-free`. For larger
$s$ use scalar-state legs on the supplied $J$ (or through $\mathbb R$
when the model is free). Contractivity gives all three errors at most
$2\le4000Ks$. The resulting bound is $30000Ks=3\cdot10^{69}s$.

**[Conclusion]** With the structure input used by `t3-theorem`, the
rate is linear in the actual defect. Step ⟨1⟩1 gives the matching
order of lower bound for every choice of factorization. The argument
uses neither a dimension-free approximation by an ambient positive
projection nor a choice of Petz weight. Its new ingredients are the
finite Jordan-word transfer and the directed three-cycle. Both are
used for the decoder and for the encoder.
