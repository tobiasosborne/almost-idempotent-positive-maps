# The diagonal loss in phase-averaged positive repair

[PROVED] In the complex retained-diagonal construction the derivative costs
\(O(s)\). Even with exact sandwich transfer its normalized model map loses
\(1/(2r-1)\) on an off-diagonal test. More generally, any unital mixture of
phase-averaged real-linear Hermitian column lifts has error at least
\((r-\sqrt{(r-1)^2+1})/(r+1)\) at the identity model, for \(r\ge2\).
This bound is sharp and applies to either leg and to their composition.
For an explicit family with \(\eta\asymp r^{-2}\) it forces a composition
error of order at least \(\sqrt\eta\) for these recipes (⟨2⟩6).
The claims tagged [PROVED] are calculations in this draft.

### 1. Covariance of a retained diagonal

[CITED] Write \(T=v^{-1}P\), \(\rho=\frac32((1-4\eta)^{-1/2}-1)\) and
\(s=\eta+\rho+\delta\). Work at \(s\le10^{-12}\). Write \(v_i\) for the
restriction to a matrix block, \(1_i\) for its unit, and \(\pi_i\) for the
coordinate map on the whole model. The signed identities are \(Tv=I\),
\(vT=P\), with \(\|v\|\le1+\delta\) and \(\|T\|\le1+2s\). The sandwich
estimate has error \(340s\|a\|^2\|b\|\), including for \(a\) supported on
one summand and \(b\) arbitrary. All map norms below are on hermitians.
[Positive repair theorem, steps ⟨1⟩1–2](../nodes/t3-repair-sums.tex)

[PROVED] **⟨1⟩1.** Let \(B=x^{1/2}O\) for an effect \(x\), with \(O\)
a uniform permutation bearing independent fourth-root phases. Write
\(e=e_j\), \(h=ee^*\), \(p=1_i-h\), \(z=Be\). Retain the real part of the
selected diagonal with coefficient \(c\in\mathbb R\). The singleton column
becomes \(w=pz+c e\operatorname{Re}(e^*z)\). Since
\(\mathbb E zz^*=x/r\) and \(\mathbb E zz^{\mathsf T}=0\),
\[
 r\mathbb E ww^*=pxp+\tfrac c2(pxh+hxp)+\tfrac{c^2}2 hxh .
\]
Indeed the phase of a column has zero second moment and unit modulus.
For the cross term expand \(\operatorname{Re}(z_j)=(z_j+\bar z_j)/2\);
its mean square in the diagonal term is \(\mathbb E|z_j|^2/2\).
Uniform circle phases give the identical formula. Matching the cross term
at one anchor requires \(c=2\), while matching the diagonal requires
\(c^2=2\).

[PROVED] **⟨1⟩2.** Let \(D\) denote pinching in the coordinate basis.
Summing the singleton covariances gives
\[
 M_c(x)=\left(1+\frac{c-2}{r}\right)x+
         \frac{1-c+c^2/2}{r}D(x),\qquad
 M_c(1_i)=g_c1_i,\qquad g_c=1+\frac{c^2/2-1}{r}.
\]
This follows from \(\sum h=1_i\) and \(\sum hxh=D(x)\). For \(r\ge2\),
\(g_c>0\). The normalized map differs from the identity by
\[
 \frac{1-c+c^2/2}{r-1+c^2/2}(D-I).
\]
The numerator is \((1+(c-1)^2)/2\). In particular \(c=1\) gives the error
\(1/(2r-1)\) on \(e_1e_2^*+e_2e_1^*\), even for \(v=\Phi=I\).
The unit test alone would miss this error after normalization.

[PROVED] **⟨1⟩3.** For \(c=1\) the positive encoder from singleton
extraction satisfies
\[
 \|D_i-v_i M_1\|\le206000s .
\]
Specifically, for a coordinate projection \(q\), set \(p_q=1_i-q\),
\(A_q=p_q Bq+qB^*p_q+q\operatorname{Re}\operatorname{diag}(B)\), and
\[
 L_q(x)=\mathbb E_O\Phi\big(v_i(A_q)(v_i(q)+\delta I/2)v_i(A_q)\big),
 \qquad D_i=\sum_j L_{e_je_j^*}.
\]
The centered contraction test on \(2q-1_J\) makes the middle factor
positive. Conditional on the column positions the independent phases
kill all cross-column second moments. The unconditional real covariance
of each column is the realification of \(x/(2r)\). Thus every entry of
the averaged quadratic expression is real linear in \(x\); positivity on
effects gives a positive linear extension. The off-diagonal part of
\(A_q\) has norm at most one by its rectangular form, and its diagonal
part has norm at most one. For each \(q\), the difference
\(L_q(x)-\mathbb E_O v_i(A_q q A_q)\) has norm at most \(1368s\) on
effects, using the sandwich estimate and \(\|v\|\le2\). Select the indices
of \(q\) independently with probability \(t\). The expected difference
is a polynomial in \(t\) of degree at most five, zero at zero, because
\(A_q\) has degree at most two in the indicator variables. Its derivative
at zero sums its singleton values; interpolation at \(0,1/5,\ldots,1\)
bounds the derivative by \(75\cdot1368s\) (the magnitudes of the nonzero-node
coefficients are \(5\binom5j/j\)). Subtract the positive and negative
parts of a contraction to get the claimed constant. The model derivative
is exactly \(v_iM_1\) by ⟨1⟩1–2. In particular the loss after this
calculation is a model term of size \(1/r\); no division by the Bernoulli
probability appears.

[PROVED] **⟨1⟩4.** For \(F=\mathbb H\) the same calculation with
\(d=4\) and uniform phases \(\{\pm1,\pm i,\pm j,\pm k\}\) gives cross
coefficient \(c/d\) and diagonal coefficient \(c^2/d\) in ⟨1⟩1.
Indeed \(\mathbb E_g g\operatorname{Re}(ag)=\bar a/d\) and
\(\mathbb E_g(\operatorname{Re}(ag))^2=|a|^2/d\) by expansion in
the real orthonormal basis. Apply these to a column \(z=z_0g\) and
average over the column positions. Thus in ⟨1⟩2 the coefficient of
\(D(x)/r\) becomes \(1-2c/d+c^2/d\), with
\(g_c=1+(c^2/d-1)/r\). At \(c=1\) the normalized off-diagonal error
is \(3/(4r-3)\). The real case has \(d=1\), where \(c=1\) recovers the
whole covariance.

### 2. Decoder with the retained diagonal

[PROVED] **⟨1⟩5.** The same \(M_1\) is the comparison map for the
phase-averaged decoder. At each coordinate \(e\) let
\(f_e(y)=e^*y_i e\), and choose an ambient state \(\sigma_e\) at distance
at most \(2s\) from \(f_e T\). This follows by normalizing the positive
part of its trace-one density, since \(\|f_eT\|\le1+2s\). Write
\[
 A_e(u)=(pu)e^*+e(pu)^*+\operatorname{Re}(e^*u)h,
 \quad
 u^*W_e(X)u=\mathbb E_\zeta
 \sigma_e\Phi\big(v_i(A_e(u\zeta))Xv_i(A_e(u\zeta))\big).
\]
Fourth-root phases make the real quadratic form invariant under
multiplication by \(i\), hence it represents a complex Hermitian matrix.
The map \(W_e\) is positive. Since \(\|A_e(u)\|\le2|u|\), sandwich
transfer followed by state replacement gives error at most
\((340+4)4s|u|^2\|y\|\) when \(X=v(y)\). The model value is the average
of \((A_e(u\zeta)e)^*y_i(A_e(u\zeta)e)\). Its generating column has the
covariance in ⟨1⟩1 with \(x=uu^*\) and the factor \(r\) omitted.
Thus \(W=r^{-1}\sum_e W_e\) satisfies
\[
 \|Wv-M_1\pi_i\|\le1376s,\qquad \|W\|\le16 .
\]
Here \(M_1\) is self-adjoint for the trace pairing. Inserting \(WP=WvT\)
gives a positive \(W\Phi\) within \(16\rho+1376s(1+2s)\) of
\(M_1\pi_iT\). Unit normalization of \(W\Phi\) is implemented after \(W\)
because \(\Phi(1)=1\), so the normalized decoder has the requested \(L\Phi\)
form. At the identity model its exact normalized action is \(M_1/g_1\).

[CITED] **⟨1⟩6.** The other available low-rank construction costs
\(O(rs)\) for either leg. Combining that estimate with
\(O(s+1/r)\) from ⟨1⟩2–5 gives \(O(\sqrt s)\) where \(r\) is of order
\(s^{-1/2}\). The loss differs from the \(s/\alpha\) transfer cost of the
unmodified rectangular encoder. The accepted example at step ⟨1⟩8
bounds the errors of two particular encoder recipes, while its identity
legs solve that instance exactly.
[Positive repair theorem, steps ⟨1⟩3, 5, 8–9](../nodes/t3-repair-sums.tex)

### 3. Sharp lower bound for real-linear Hermitian column lifts

[PROVED] **⟨1⟩7.** At the exact complex identity model, consider the
following class. Choose a positive mixture of unit anchors \(e\) and
real-linear maps \(R:\mathbb C^r\to\mathbb C^r\) with
\(e^*Ru\in\mathbb R\) for every \(u\). Form a map on \(p_u=uu^*\) by
summing \(\mathbb E_\zeta R(\zeta u)R(\zeta u)^*\), with fourth-root
phases. Denote the resulting map by \(M\), and take \(N=M\) or its
ordinary trace adjoint \(N=M^*\), with \(N\) unital. For \(r\ge2\),
the smallest possible \(\|N-I\|_{sa}\) in this class is exactly
\[
 b_r=\frac{r-\sqrt{(r-1)^2+1}}{r+1}
     =\frac{2(r-1)}{(r+1)(r+\sqrt{(r-1)^2+1})}.
 \tag{1}
\]
In particular \(rb_r\to1\). Arbitrary random choices of basis, anchors
and real-linear lifts are allowed inside the mixture. The hypothesis on
\(R\) is automatic for \(R(u)=A(u)e\) with \(A(u)\) Hermitian. Conversely
every such \(R\) is realized by
\(A(u)=(Ru)e^*+e(Ru)^*-(e^*Ru)ee^*\).
Output normalization by a positive invertible sandwich preserves the
class: for \(M\) it replaces \(R\) by \(G^{-1/2}R\) and its anchor by
\(G^{1/2}e/|G^{1/2}e|\); for \(M^*\) it precomposes \(R\) by \(G^{-1/2}\).

[PROVED] **⟨2⟩1.** There are unique complex matrices \(S,B\) with
\(Ru=Su+B\bar u\), by taking the complex-linear and conjugate-linear
parts of \(R\). In any orthonormal basis with first vector \(e\), the
reality condition gives \(B_{1j}=\overline{S_{1j}}\). Phase averaging
kills the mixed terms, so \(M(x)\) is a positive mixture of
\(SxS^*+Bx^{\mathsf T}B^*\). Absorb the weights into the sums below
(or read sums as integrals). Write \(E=\|S\|_2^2+\|B\|_2^2\) per term,
with unnormalized Hilbert–Schmidt norms. Then \(\sum E=r\), since either
\(M\) is unital or it preserves trace.

[PROVED] **⟨2⟩2.** For a uniform complex unit vector \(u\), put
\(\ell=\mathbb E_u\operatorname{Tr}((I-p_u)M(p_u))\). Each summand
contributes to \(r(r+1)\ell\) the quantity
\[
 K=r\|S\|_2^2-|\operatorname{Tr}S|^2
       +r\|B\|_2^2-\sum_{ij} B_{ij}\overline{B_{ji}} .
\]
Indeed \(\mathbb E p_u=I/r\) and the two pairings in the fourth moment
give
\(r(r+1)\mathbb E|u^*Su|^2=\|S\|_2^2+|\operatorname{Tr}S|^2\)
and
\(r(r+1)\mathbb E|u^*B\bar u|^2=\|B\|_2^2+\sum B_{ij}\bar B_{ji}\).
For either choice of \(N\),
\(\mathbb E_u(1-u^*N(p_u)u)=\ell\), since \(\sum E=r\) and
\(\operatorname{Tr}(p_u M^*(p_u))=\operatorname{Tr}(p_u M(p_u))\).
Testing the contraction \(2p_u-I\) in the unit vector \(u\), and using
unitality, gives \(\|N-I\|_{sa}\ge2\ell\).
[Haar moment formula, Harrow, Proposition 6, Eq. (7)](https://arxiv.org/pdf/1308.6595#page=5)

[PROVED] **⟨2⟩3.** Put \(k=r-1\), \(h=ee^*\), \(a=S_{11}\),
\(b=(\operatorname{Tr}S-a)/k\), and
\(S'=S-ah-b(I-h)\). This is an orthogonal decomposition for the
Hilbert–Schmidt norm. In this basis \(B_{11}=\bar a\), so
\(d_B=\|B\|_2^2-|a|^2\ge0\). Cauchy–Schwarz bounds the last sum in
\(K\) above by \(\|B\|_2^2\). Consequently
\[
 \begin{split}
 K&\ge k(|a-b|^2+|a|^2)+r\|S'\|_2^2+k d_B,\\
 E&=2|a|^2+k|b|^2+\|S'\|_2^2+d_B .
 \end{split}
\]
The lower eigenvalue of the first quadratic form in \(a,b\) relative
to the second is \(\mu=(r-\sqrt{(r-1)^2+1})/2\): the characteristic
equation is \(2(k-\mu)(1-\mu)=k\). Since \(\mu\le k\), \(K\ge\mu E\)
for every summand. Summing and applying ⟨2⟩2 proves the lower bound (1).

[PROVED] **⟨2⟩4.** For equality take \(b=1,\ a=1-\mu\),
\(S=ah+I-h,\ B=\bar a h\) in the basis starting at \(e\).
These choices give the lower eigenvector, \(S'=0,\ d_B=0\), and \(B\)
symmetric. They are exactly the column rule in ⟨1⟩1 with
\(c=2(1-\mu)\). Sum over a basis, normalize by \(g_c\), and average over
unitarily rotated bases. This gives a self-adjoint unital map with
\(2\ell=b_r\). To see that the norm test is sharp, the averaged pinching
sends \(x\) to \((x+\operatorname{Tr}(x)I)/(r+1)\), by the same fourth
moment. Thus the averaged \(N-I\) is \(t(\operatorname{Tr}(\cdot)I/r-I)\)
for some \(t\ge0\), with \(\ell=t(1-1/r)\). The norm of the last
parenthesis is \(2(1-1/r)\): in an eigenbasis of a contraction, each
eigenvalue differs from its mean by at most that amount, and \(2p_u-I\)
attains the bound. This proves equality in (1).

[PROVED] **⟨2⟩5.** The same bound applies to the *composition* of two
unital maps from this class, including adjoint choices. In fact the anchor
condition is equivalent to \(R\) having deficient real rank: every real
hyperplane of \(\mathbb C^r\) has equation \(\operatorname{Im}(e^*z)=0\)
for some unit \(e\). The real adjoint of \(u\mapsto Su+B\bar u\) is
\(u\mapsto S^*u+B^{\mathsf T}\bar u\); its phase average gives exactly
the trace adjoint of the original averaged map and its rank is unchanged.
Composition on either side by \(x\mapsto CxC^*\) or
\(x\mapsto Cx^{\mathsf T}C^*\) replaces \(R\) on pure inputs by its
composition with \(u\mapsto Cu\) or \(u\mapsto C\bar u\) on that side.
Conjugation permutes the four phases, and composition preserves rank
deficiency. Positive sums of these operations also preserve the class.
All maps in ⟨2⟩1 decompose into such operations, proving the claim.

[PROVED] **⟨2⟩6.** There is an almost-idempotent family with nonzero
defect on which every pair of unital legs in this class has ambient
composition error \(\Omega(\sqrt\eta)\). Set
\(\Phi_t=(1-t)I+tE_0\) on \(M_r(\mathbb C)\), where
\(E_0(x)=\operatorname{Tr}(x)I/r\) and \(t=r^{-2}\), \(r\ge3\).
Its spectral projection is \(P=I\) since the two eigenvalues
are \(1,1-t>1/2\); take \(v=T=I\) on hermitians. In full induced norm
\[
 t(1-t)\le\eta=\|\Phi_t^2-\Phi_t\|
   =t(1-t)\|I-E_0\|\le2t .
\]
For the lower bound test a traceless hermitian contraction of norm one.
By ⟨2⟩5 and the triangle inequality the ambient composition error is at
least \(b_r-2/r^2\), asymptotic to \(1/r\). This includes precomposition
of the decoder or postcomposition of the encoder by \(\Phi_t\):
\(E_0\) has Kraus matrices \(e_j e_k^*/\sqrt r\), so ⟨2⟩5 applies.
For the explicit singleton recipes with \(\delta=0\) the encoder at this
model is precisely a column mixture followed by \(\Phi_t\). In the
decoder a state composed with \(\Phi_t\) can be resolved into vector
states \(f_g\); every column \(A_e(u)g\) still satisfies the reality
condition at \(g\). This also covers its final unit normalization.
For unrestricted positive legs on this very family, \(\Delta=I\),
\(L=I\), \(\Upsilon=\Phi_t\) give ambient error zero and the other two
errors at most \(2t\).

[PROVED] **⟨1⟩8.** Multiplying each column by a phase depending on its
own diagonal can give an exact Hermitian column pointwise, but its real
second moments cannot depend linearly on the rank-one input. Indeed,
suppose \(w\) has covariance \(\mathbb E ww^*=p_u\) and \(e_1^*w\) is
real. The rank-one covariance forces \(w=\alpha u\) almost surely with
\(\mathbb E|\alpha|^2=1\). If \(u_1=t e^{i\theta}\ne0\), then
\(\alpha e^{i\theta}\) is real, so the real covariance is the outer
product of the real vector representing \(e^{-i\theta}u\) with itself.
Take \(u=(te^{i\theta},\sqrt{1-t^2},0,\ldots)\). As \(t\downarrow0\)
all \(p_u\) have the same limit. The real covariances for \(\theta=0\)
and \(\theta=\pi/2\) tend to projections on orthogonal real axes.
A linear real covariance extension would be continuous. The obstruction
is to the covariance argument for linearity; an individual choice of
\(v,\Phi\) could discard the discontinuous coordinates.

### 4. Weights and the remaining factorization question

[CITED] **⟨1⟩9.** For a positive supplied encoder, a Petz decoder need
not belong to the class in ⟨1⟩7. A faithful weight chosen using only
\(\Phi=I\) can have order-one recovery error for an encoder with
\(\delta=6t\to0\). For \(\Gamma=(1-t)I+tN_0\) on \(H_r(\mathbb C)\)
with \(N_0\) positive unital, the adaptive density
\(w=\sum_{j\ge0}2^{-j-1}(N_{0*})^j(I/r)\) gives a positive unital
Petz decoder with error \(\|L\Gamma-I\|\le8t\).
[Petz calculations, ⟨1⟩3–4](repair-petz.md)

[PROVED] **⟨1⟩10.** The same \(8t\) bound applies to positive unital
encoders \(\Delta:H_r(\mathbb C)\to B(H)_{sa}\) admitting an isometry
\(V:\mathbb C^r\to H\) for which \(\Gamma(x)=V^*\Delta(x)V=(1-t)x+tN_0(x)\)
as above, \(t<1\). Use ordinary traces. For the ambient weight \(W=VwV^*\)
one has \(\sqrt W=V\sqrt wV^*\) and
\(\Delta_*(VDV^*)=\Gamma_*(D)\). Thus the whitened Petz map is exactly
\(L_\Gamma(V^*XV)\), and its marginal is faithful because
\(\Gamma_*(w)\ge(1-t)w>0\). This proves the claimed bound even with
singular ambient weight. More generally, if
\(a=\|\Delta-v\|\), \(b=\|L\Delta-I\|\) in a single-block model, then
the positive unital \(\Upsilon=L\Phi\) satisfies
\[
 \|\Upsilon-T\|\le \rho+(a+b)(1+2s)
\]
by inserting \(LP=LvT\). The two composition errors are at most
\(a+(1+\delta)\|\Upsilon-T\|+\rho\), using the signed identities from
section 1. The accepted product estimate bounds the third by three
times the model composition error. The existence of the stated corner
or of an \(O(s)\)-accurate adaptive weight for a general supplied
complex encoder remains open here.
[Product estimate](../nodes/t3-product-free.tex)

[PROVED] **Scope.** The lower bound (1) holds at \(\Phi=v=I\), which itself
admits exact identity legs. The nonzero-defect family in ⟨2⟩6 separates the error of the
phase-averaged recipes from the attainable error using general positive legs. A counterexample
to linear N3 would require a lower bound over *all* positive unital
factorizations and all permitted models for the same positive maps
\(\Phi\). This calculation leaves that question open.
