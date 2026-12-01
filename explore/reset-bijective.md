# Bijective error reset and the coarse structure problem

Research draft for plan ⟨1⟩4 ⟨2⟩4, pending independent review. The domain, target, unit, inclusion and norms are those of the dictionary. Juxtaposition below denotes the exact Jordan product, except inside explicitly associative matrix computations.

**[PROVED] Theorem.** Let a dictionary \(\delta\)-isomorphism \(v:J\to A\) be given from a finite-dimensional exact JB-algebra to an ordered or norm-only \(\varepsilon\)-JB-algebra. There is a \(4096K\varepsilon\)-isomorphism from the **same** \(J\) if \(\delta\le10^{-4}/K^2\). One may take \(K=10^4\) for a single classical matrix block, \(K=10^7\) for any supremum sum of classical matrix, scalar and spin blocks, and the explicit larger constant in §5 for sums also allowing Albert blocks. All ranks, spin dimensions and numbers of factors are unrestricted. Only the initial bijection identifies the entire target product with a perturbation on the domain.

## 1. The linear estimate to be proved

**[PROVED] ⟨1⟩1.** For a symmetric bilinear perturbation \(B\) with \(B(e,x)=0\), put \(b=\|B\|\). Work formally with \(t^2=0\) and product \(P_t(x,y)=xy+tB(x,y)\). Write \(L^t\) for its multiplication operators. Let \(F_B(x)y\) be the coefficient of \(t\) in \([L^t_x,L^t_{P_t(x,x)}]y\), and \(D=\sup_{\|x\|,\|y\|\le1}\|F_B(x)y\|\). Thus \(D\le6b\) by expanding the two terms, each with three product nodes. For a real linear \(T\) put
\[
 dT(x,y)=T(xy)-(Tx)y-x(Ty).
\]
The estimate needed is a \(T\) with \(Te=0,\ \|T\|\le Kb,\ \|B+dT\|\le KD\). In fact pushing \(P_t\) forward by \(I+tT\) changes its coefficient to \(B+dT\), by expansion using \((I+tT)^{-1}=I-tT\). Consequently \(F_{dT}=0\) by covariance of the identity and its vanishing on the exact product.

**[PROVED] ⟨1⟩2.** For \(a,b_1,c,z\) let \(H_t(a,b_1,c;z)\) denote the cyclic sum over the first three variables of
\[
 ((a b_1)z)c-(a b_1)(zc),
\]
with all products taken in \(P_t\). Its constant term is zero and its linear coefficient has norm at most \(13.5D\) on unit balls. Its diagonal is three times the Jordan defect. The signed polarization formula for a symmetric trilinear form divides the sum over eight signs by \(2^3 3!\); each signed input sum has norm at most three. This gives \(3\cdot27/6\) as claimed. In particular for \(E_t=[L^t_a,L^t_{b_1}]\), the linear coefficient in
\[
 E_t P_t(c,z)-P_t(E_t c,z)-P_t(c,E_t z)
\]
is bounded by \(27D\|a\|\|b_1\|\|c\|\|z\|\). Indeed the displayed expression equals \(H_t(a,c,z;b_1)-H_t(b_1,c,z;a)\): the products of two pairs cancel and the six nested products give the three indicated terms.

## 2. A matrix block of arbitrary rank

**[PROVED] ⟨1⟩3. Bounded generators of conjugations.** Take the compact group of conjugations on \(H_r(\mathbb F)\) by \(SO(r),U(r),Sp(r)\) respectively. Every group element is \(g=\exp E\) with \(E=\sum [L_{a_j},L_{b_j}]\) and \(\sum\|a_j\|\|b_j\|\le200\). Real scalars in the sum can be absorbed into the factors. In associative matrix notation \([L_a,L_b]x=[[a,b],x]/4\), so it suffices to express a skew-adjoint logarithm of the conjugating matrix (up to a central scalar) by ordinary commutators with total cost at most 50.

**[PROVED] ⟨2⟩1. Real case.** Use orthogonal rotation planes with angles \(|\theta|\le\pi\), pairing the minus-one lines (their number is even) and taking zero on fixed lines. The logarithm on each plane is a commutator of \(\operatorname{diag}(1,-1)\) with a symmetric off-diagonal matrix with entries \(\pm\theta/2\). Taking their direct sums costs at most \(\pi/2\).

**[PROVED] ⟨2⟩2. Complex case.** Diagonalize the unitary and subtract the mean of its principal angles, which leaves the conjugation action unchanged. The resulting angles sum to zero and have absolute values at most \(M=2\pi\). Reorder them so partial sums stay in \([-M,M]\), choosing an angle of opposite sign to the running sum when nonzero. A cyclic shift starting at a minimum then gives partial sums \(s_j\in[0,2M]\). For the weighted upper shift \(V_{j,j+1}=\sqrt{s_j}\) one has \([V,V^*]=\operatorname{diag}(\theta_j)\). Writing \(V=A+iC\) in Hermitian parts gives \(i[V,V^*]=2[A,C]\) with cost at most \(2\|V\|^2\le4M\).

**[PROVED] ⟨2⟩3. Quaternionic case.** A quaternionic unitary has an orthonormal quaternionic eigenbasis with right eigenvalues in a fixed complex slice: regard the right quaternionic space as complex, choose a complex eigenvector, remove its invariant quaternionic line by unitarity, and iterate. In this basis take logarithm \(\operatorname{diag}(i\theta_j)\) with \(|\theta_j|\le\pi\). On two coordinates put \(H(q)=\left(\begin{smallmatrix}0&q\\\bar q&0\end{smallmatrix}\right)\). The commutators \([H(1),H(i)]\) and \([H(j),H(k)]\) have diagonals \((-2i,2i)\) and \((-2i,-2i)\). Hence any prescribed two angles require coefficients of absolute value at most \(\pi/2\) each. Pair disjoint coordinates simultaneously in the two commutators, putting the coefficients in the second factors. For odd \(r\ge3\) include a second round pairing the leftover with a previous coordinate and prescribing zero increment on that previous coordinate. Total cost is at most \(2\pi\). Rank one is scalar. Unitary changes of basis in all three cases preserve the costs.

**[PROVED] ⟨1⟩4. Averaging modulo coordinate changes.** Set \(E_t=\sum[L^t_{a_j},L^t_{b_j}]=E+tV\). Then \(Ve=0\) by exact unitality and commutativity, and \(\|V\|\le800b\) by expanding the two compositions. Write \(g_s=\exp(sE)\), acting on bilinear maps by \(g_s B(x,y)=g_s(B(g_s^{-1}x,g_s^{-1}y))\), and on linear maps by conjugation. Each \(g_s\) is an isometric Jordan automorphism. Write \(E\cdot B\) for the derivative of this action at zero. By ⟨1⟩2 and ⟨1⟩3,
\[
 \|E\cdot B+dV\|\le5400D.
\]
Integration of \(g_s(E\cdot B)\) from zero to one gives \(gB-B\) and \(g_s(dV)=d(g_s V)\). Thus for every \(g\), \(gB\) belongs to the compact convex set
\[
 B+\{dT:Te=0,\ \|T\|\le800b\}+\{R:\|R\|\le5400D\}.
\]
Its Haar average \(C\) belongs to the same set. This only integrates the continuous orbit map. In particular there is one normalized \(T_0\) with \(\|T_0\|\le800b\) and \(\|B+dT_0-C\|\le5400D\). Equivariance and linearity of \(F\) imply \(D(C)\le D\), and \(\|C\|\le b\), \(C(e,\cdot)=0\).

**[PROVED] ⟨1⟩5. Invariant perturbations on a diagonal.** Write \(D_r\) for the real diagonal algebra. Its diagonal inputs have diagonal outputs under \(C\): sign changes in the group that fix the inputs distinguish each pair of indices. For \(SO(r)\), \(r\ge3\), use a minus sign at just one of the pair and at a third index. For the other two groups arbitrary real diagonal signs are available. The exceptional low-rank case \(H_2(\mathbb R)\) is covered by §3. Every permutation of the coordinates acts on the diagonal, including for \(SO(r)\) by correcting the determinant with a diagonal sign. Consequently \(C|_{D_r}\) is permutation equivariant.

**[PROVED] ⟨2⟩1.** For coordinate \(i\) let \(q_i=e-f_i\) be the unit on the other coordinates, and let \(s\) be zero at \(i\) and a sign everywhere else. Test \(F_C(s)y\) for diagonal \(y_i=0\), \(\|y\|\le1\). At coordinate \(i\), only the perturbations in the outer multiplications survive, since the exact multiplier in each other term vanishes there. As \(s^2=q_i\), this yields \(|C_i(y,s)-C_i(q_i,sy)|\le D\). Convex combinations replace \(s\) by any contraction vanishing at \(i\). Set
\[
 (Uz)_i=C_i(q_i,z-z_i e).
\]
Then \(Ue=0,\ \|U\|\le2b\). On contractions subtract \(x_i e,y_i e\) from the respective inputs. The two centered inputs have norm at most two and their product is \(xy-x_i y-y_i x+x_i y_i e\). Unital normalization therefore gives \(\|C-dU\|_{D_r\times D_r}\le4D\).

**[PROVED] ⟨2⟩2.** The formula for \(U\) commutes with permutations. Its matrix has constant diagonal and constant off-diagonal entries, so \(Uz=\alpha z+\beta\operatorname{tr}(z)e/r\). Extend by the identical formula to all Hermitian matrices (use the real part of the trace on quaternionic matrices, the sum of the diagonal entries). Spectral diagonalization preserves this trace and shows the extended operator has the same norm. Indeed every Hermitian matrix is diagonalized by the indicated group, with a sign adjustment on one column in the real case. For quaternionic Hermitians the complex eigenvector argument of ⟨1⟩3 gives real eigenvalues by self-adjointness. Thus the now invariant \(C-dU\) has norm at most \(4D\) on squares of contractions. Real polarization, with \(\|x\pm y\|\le2\), gives bilinear bound \(8D\). Together with ⟨1⟩4 this gives ⟨1⟩1 with \(T=T_0-U\), \(\|T\|\le802b\), \(\|B+dT\|\le5408D\).

## 3. Spin and scalar factors

**[PROVED] ⟨1⟩6.** A spin block satisfies the estimate of ⟨1⟩1 with \(K=5\). On pure vectors write \(B(x,y)=(h(x,y),H(x,y))\). Define
\[
 f(x)=\operatorname{tr} H(x,\cdot)/(m+1),\qquad
 \langle Sx,y\rangle=h(x,y)/2,\qquad T(a,x)=(f(x),Sx).
\]
The trace bound in Euclidean norm gives \(\|f\|\le b\), \(\|S\|\le b/2\). Then \(B+dT\) on pure vectors is \((0,V(x,y))\), where \(V=H-f(x)y-f(y)x\) has \(\operatorname{tr}V(x,\cdot)=0\). Other inputs follow by unital normalization. By ⟨1⟩1 its linearized identity still has bound \(D\). For unit vectors \(x,y\), put \(w=V(x,x)\). The coefficient in the Jordan commutator on \(y\) has vector part \(\langle w,y\rangle x-\langle x,y\rangle w\), since the unperturbed \(x^2=e\) is the unit. Testing perpendicular \(y\) gives \(\operatorname{dist}(w,\mathbb R x)\le D\).

**[PROVED] ⟨2⟩1.** Put \(c(x)=\langle V(x,x),x\rangle\) on the sphere. For orthonormal \(x,y\) the pairings of \(V(x\pm y,x\pm y)\) with \(x\mp y\) have absolute value at most \(2\sqrt2 D\) by the distance estimate. Adding and dividing by two gives
\[
 |2\langle V(x,y),y\rangle-c(x)|\le(2\sqrt2+1)D
\]
using \(|\langle V(y,y),x\rangle|\le D\). Sum over an orthonormal basis of \(x^\perp\). Trace zero gives \((m+1)|c(x)|\le4(m-1)D\), including \(m=1\) directly. Hence \(|V(x,x)|\le5D\). Polarization with the Euclidean parallelogram equality gives \(\|V\|\le5D\). The scalar block has zero normalized perturbation. For \(H_2(\mathbb R)\), the matrix with diagonal \(a+u,a-u\) and off-diagonal \(w\) gives the isometric spin coordinates \((a,(u,w))\), as seen by squaring the traceless part.

## 4. Simultaneous separation of direct summands

**[PROVED] ⟨1⟩7.** Suppose every summand has the linear estimate of ⟨1⟩1 with constant \(k\ge1\). Their supremum direct sum has that estimate with
\[
 K=\max\{4+52k,\ 45+271k\}.
\]
All projections onto subcollections of coordinates are contractions. We first construct one coordinate change to control the mixing of the blocks.

**[PROVED] ⟨2⟩1.** Fix an output block \(i\), its central unit \(p\), \(P=L_p\) and \(Q=I-P\). The sign \(2P-I\) is an isometry. Set \(h=-(2P-I)B(p,p)\), \(p_t=p+th\). Then \(P_t(p_t,p_t)=p_t\) because \((2P-I)^2=I\). Its multiplication operator is \(A_t=L^t_{p_t}=P+tV\), where \(V=L_h+B(p,\cdot)\) has norm at most \(2b\). We claim the coefficient of \(t\) in \([A_t,L^t_x]\) has norm at most \(9D\|x\|\).

**[PROVED] ⟨2⟩2.** Indeed the linear coefficient in the *ordinary* variable \(u\) of the Jordan commutator at \(p_t+uz\) is
\[
 [L^t_z,A_t]+2[A_t,L^t_{A_tz}]=[A_t,L^t_{(2A_t-I)z}].
\]
The coefficient of \(t\) in this expression on a contraction \(z\) has norm at most \(9D\): extract the coefficient of \(u\) in \(F_B(p+uz)\) by the half-difference at \(u=\pm1\), less \(F_B(z)\). The constant-product Jordan polynomial vanishes identically, including its directional derivatives, so the increment \(th\) in the base point contributes zero to this estimate. Given a contraction \(x\), take \(z=(2P-I)x\); the subscript \((2A_t-I)z\) now differs from \(x\) by a multiple of \(t\). This difference drops out of the coefficient because \([P,L_w]=0\) for every \(w\). This proves the claim of ⟨2⟩1.

**[PROVED] ⟨2⟩3.** Identify block \(i\) with \(PJ\), set \(U_i=PVQ\), and choose a norm-one functional \(\ell_i\) on \(PJ\) taking value one at \(p\). Define the \(i\)-th component of \(T_1\) by
\[
 (T_1x)_i=U_ix-\ell_i(Px)U_ie .
\]
Then \(T_1e=0\) and \(\|T_1\|\le4b\), since the output norm is the maximum. Write \(B'=B+dT_1\), so \(\|B'\|\le13b\). For any contractions \(x\in J,y\in QJ\), the \(P\)-component of the commutator coefficient in ⟨2⟩1 on \(y\) is exactly
\[
 U_i(xy)+PB(x,y)-(Px)(U_iy)=PB'(x,y).
\]
Here \(xy\in QJ\), \(Py=0\). Thus this component has norm at most \(9D\) whenever either argument is supported off block \(i\). For general inputs, subtract the restriction \(C_i(Px,Py)=PB'(Px,Py)\); the two terms \(PB'(x,Qy),PB'(Qx,Py)\) cost at most \(18D\) in total.

**[PROVED] ⟨2⟩4.** For \(z\in PJ\), \(C_i(p,z)=-PB'(e-p,z)\) has norm at most \(9D\|z\|\) because \(B'\) is normalized. Set \(\beta_i(x,y)=C_i(x-\ell_i(x)p,y-\ell_i(y)p)\) in \(PJ\). This normalization costs at most \(27D\) and \(\|\beta_i\|\le52b\). Write \(\beta\) for the blockwise product perturbation with these components. Then
\[
 \|B'-\beta\|\le45D,\qquad D(\beta_i)\le D(\beta)\le271D .
\]
Indeed \(D(B')=D\) and \(D(B'-\beta)\le6\|B'-\beta\|\). Use the block estimates on each \(\beta_i\), taking the direct sum \(T_2\) of the normalized corrections. The final change \(T_1+T_2\) has norm at most \((4+52k)b\) and residual at most \((45+271k)D\). This proves ⟨1⟩7. In particular §§2–3 give \(K=10^7\) for arbitrary sums of classical blocks, including the case of arbitrarily many scalar coordinates.

## 5. The fixed Albert block

**[CITED] ⟨1⟩8.** A finite-dimensional real Jordan algebra whose quotient by its radical is separable has a subalgebra complementary to that radical. This is the Jordan case of Schafer, *Standard algebras*, Theorem 4, equation (52); equations (1)–(4) there verify that commutative Jordan algebras are standard. [Theorem 4, pp. 215–216](https://msp.org/pjm/1969/29-1/pjm-v29-n1-p19-s.pdf)

**[PROVED] ⟨2⟩1.** For the Albert algebra \(J\), every normalized \(Z\) with \(F_Z=0\) equals \(dT\). Indeed \(J+tJ\) with product \(xy+t(Z(x,y)+xv+uy)\) on inputs \(x+tu,y+tv\) is an ordinary real Jordan algebra: the identity on base inputs has just the coefficient \(F_Z\), and the terms containing any radical input give directional derivatives of the exact identity. Its square-zero ideal \(tJ\) is the radical, since the quotient is simple. The quotient is separable: over any field extension of \(\mathbb R\), the multiplication operators of the three diagonal units still separate the six diagonal and off-diagonal Peirce components (their simultaneous eigenvalue lists are distinct). A nonzero ideal contains a nonzero component by polynomial projections. From a nonzero off-diagonal entry multiply by an element of the same off-diagonal space to obtain a nonzero multiple of \(p_i+p_j\), since the polar form of the octonion norm has the identity Gram matrix in the standard basis over the extension. Multiplication by \(p_i\) isolates \(p_i\). A diagonal component already supplies some \(p_i\). Its products generate both incident off-diagonal spaces, their squares give the other diagonal units, and these generate the rest. Thus simplicity survives scalar extension. By ⟨1⟩8 a section \(x\mapsto x+tTx\) exists. Its product law gives \(Z=dT\), and \(Z(e,e)=0\) gives \(Te=0\).

**[PROVED] ⟨2⟩2.** The following deliberately coarse estimates make the constant numerical. Use the 27 matrix-coordinate basis elements (the three diagonal units and the eight standard octonions in each off-diagonal position, completed by conjugation). Each has JB norm one by squaring and the square norm axiom. Every coefficient of \(x\) has modulus at most \(\|x\|\): the diagonal entries of \(x^2\) are sums of the squared row lengths, bounded by \(\|x\|^2\), since \(\|x\|^2e-x^2\) is positive and positive elements are squares, with nonnegative diagonal. Thus a bilinear tensor with maximum coefficient \(m\) has norm at most \(27^3m\), and a linear map at most \(27^2m\). Structure constants of the multiplication table belong to \(\tfrac12\mathbb Z\), directly from the octonion signed-unit multiplication table.

**[PROVED] ⟨2⟩3.** Use real coordinates for symmetric bilinear maps (one vector for each unordered input pair). Form the matrix \(M\) giving four times the coefficient of \(t\) in all polarized words \(H_t\) of ⟨1⟩2 on basis inputs, and four times the unit equations \(B(e,x)\) on basis inputs. It has at most \(27^2\cdot28/2<11000\) columns. Its kernel is precisely the normalized \(Z\) with \(F_Z=0\), by polarization. All entries are integers because each word coefficient uses exactly two exact multiplications. Their moduli are at most 200: one elementary bilinear tensor has norm at most two, and there are six words with three possible insertions each, giving at most \(4\cdot 6\cdot3\cdot2\) per entry. For normalized \(B\), \(\|MB\|_\infty\le54D\) in output coordinates by ⟨1⟩2.

**[PROVED] ⟨2⟩4.** Any consistent system \(Mx=y\) for an integer matrix of this size (column count below 11000, entries bounded by 200) admits a solution with maximum coefficient at most \(H\|y\|_\infty\), \(H=10^{100000}\). Choose a maximal nonsingular minor of order \(q\), set coordinates outside its columns zero and solve its rows. The chosen columns span the image and the chosen rows separate them. The determinant has absolute value at least one, and the row sums of the inverse are at most \(q!200^{q-1}<H\) by cofactors. Rank zero is immediate. Apply to \(y=MB\) to find \(B_0\in\ker M\) with \(\|B-B_0\|\le 27^3\cdot54HD\le 2\cdot10^6 HD\). By ⟨2⟩1 solve \(dT=-B_0\). The coordinate matrix of \(2d\) has integer entries of modulus at most 200 (three terms involving one exact product, elementary linear maps of norm at most one); it has \(27^2\) columns. Applying the same minor bound yields \(\|T\|\le2\cdot27^2 H\|B_0\|\), with \(Te=0\) automatic. Since \(D\le6b\), \(k=H^3\) suffices for the block estimate. With ⟨1⟩7 we can take \(K=10^{300003}\) for all finite-dimensional JB-algebras. The exceptional factor enters only through one fixed multiplication table.

## 6. From a linear correction to a dictionary isomorphism

**[PROVED] ⟨1⟩9.** The same iteration works under the dictionary's norm-only axioms with an approximate designated unit. In particular it applies to the exactly unital ordered target in the theorem. Let \(W:J\to A\) be a current unital bijection (meaning \(W(e)=e_A\)) with \(\|W\|,\|W^{-1}\|\le2\). Write \(xy+B(x,y)=W^{-1}((Wx)(Wy))\), \(b=\|B\|\le1/4\). Its actual Jordan defect on contractions is at most \(32\varepsilon\), by four input norms and one inverse norm. The terms of degrees two and three in \(B\) in the two Jordan words have total norm at most \(6b^2+2b^3\le8b^2\). Hence \(D(B)\le32\varepsilon+8b^2\).

**[PROVED] ⟨2⟩1. Normalization.** In an exactly unital target \(B(e,x)=0\). More generally \(\|B(e,x)\|\le4\varepsilon\|x\|\) by the norm-only unit inequality. Fix a norm-one functional \(\ell(e)=1\) on \(J\), and set \(B_0(x,y)=B(x-\ell(x)e,y-\ell(y)e)\). It is normalized, with
\[
 \|B_0\|\le4b,\qquad \|B-B_0\|\le12\varepsilon,\qquad
 D(B_0)\le104\varepsilon+8b^2 .
\]
Apply §§2–5 to \(B_0\) to obtain \(Te=0\), \(\|T\|\le4Kb\) and \(\|B+dT\|\le116K\varepsilon+8Kb^2\).

**[PROVED] ⟨2⟩2.** Set \(W'=W(I+T)^{-1}\) when \(4Kb\le1/2\). The new product error evaluated on \((I+T)x,(I+T)y\) is exactly
\[
 (B+dT)(x,y)+T B(x,y)-(Tx)(Ty).
\]
This follows by pushing forward the full product under \(I+T\). Both inverse input substitutions have norms at most two, so the new bilinear norm satisfies
\[
 b'\le464K\varepsilon+112K^2 b^2.
\]

**[PROVED] ⟨1⟩10. Iteration and norms.** Start at \(W=v\), \(b_0\le\delta/(1-\delta)\le2\delta\). Stop when \(b_j\le1024K\varepsilon\). Whenever a step is needed and \(b_j\le b_0\), the displayed recurrence gives \(b_{j+1}< b_j/2\) by \(K^2 b_j\le2\cdot10^{-4}\). Consequently the sum of errors at corrected steps is at most \(2b_0\). At every finite stage the map and its inverse have norms at most 1.01: inductively multiply the initial bounds \(1+\delta,(1-\delta)^{-1}\) by products of \((1-4Kb_j)^{-1}\le\exp(8Kb_j)\) and \(1+4Kb_j\le\exp(4Kb_j)\), respectively. The initial hypothesis gives \(16Kb_0\le0.0032\). This verifies throughout the assumptions in ⟨1⟩9 and ⟨2⟩2. For \(\varepsilon>0\) termination is finite. For \(\varepsilon=0\) and infinite iteration, the increments of \(W_j\) are summable by \(\|W_{j+1}-W_j\|\le1.01\cdot 8Kb_j\). The limit is a unital bijection by the uniform inverse bound and equal dimensions, and has zero product error.

**[PROVED] ⟨2⟩1. QED.** The final target-norm multiplicativity error is \(g\le1.01\cdot1024K\varepsilon\). Write \(m=\inf_{\|x\|=1}\|Wx\|,\ M=\|W\|\). Use the exact source square norm at vectors achieving the two extrema. The target square lower bound and product upper bound give
\[
 (1-\varepsilon)M^2\le M+g,\qquad m\le(1+\varepsilon)m^2+g .
\]
Dividing by \(M,m\) and using \(1/1.01\le m\le M\le1.01\) bounds both \(M-1\) and \(1-m\) by \(1.01(\varepsilon+g)\). These inequalities and the multiplicativity estimate give the stated \(4096K\varepsilon\)-isomorphism. The zero space, if allowed, is immediate. The proof also gives total displacement at most \(34K\delta\) in this bijective setting, since the increments sum to at most \(1.01\cdot8K\cdot2b_0\) and \(b_0\le2\delta\). Bijectivity was used before linearization, to transfer the *entire* multiplication tensor.

## 7. What remains of the coarse structure problem

**[PROVED] ⟨1⟩11. Equivalence at one fixed tolerance.** Fix the universal \(K\) of §5 and \(\tau=10^{-4}/K^2\). If some dimension-independent \(\varepsilon_0>0\) ensures that each target of defect at most \(\varepsilon_0\) admits a \(\tau\)-isomorphism from some finite-dimensional JB-algebra, ⟨1⟩10 proves N2 in that range. Conversely a uniform \(C\varepsilon\) theorem gives the coarse assertion on shrinking the threshold to ensure \(C\varepsilon\le\tau\). Thus the quantitative rate can be supplied *after* constructing a coarse global bijection. The initial fixed tolerance must lie within the radius of the reset being invoked.

**[PROVED] ⟨2⟩1. What compactness gives.** Along defects tending to zero, the Banach ultraproduct of the targets is a unital JB-algebra. Uniform boundedness makes the product descend, and the unit, square norm, contractivity and Jordan identity pass to the limit. The norm-only inequality on sums of squares gives the last JB axiom directly. In the ordered setting add \(\varepsilon\|x\|^2 e,\varepsilon\|y\|^2 e\) to the respective squares and use monotonicity on positive elements before passing to the limit. For bounded dimensions a hypothetical sequence of failures has constant dimension \(d\) on a subsequence. In unit-ball bases maximizing the absolute determinant, \(\|x\|_\infty\le\|x\|\le d\|x\|_\infty\) in coordinates (replace one column of the determinant for the first bound). Thus the ultraproduct itself has dimension \(d\): bounded coefficient sequences have ultralimits in \(\mathbb R^d\), and coordinate convergence is norm convergence along the ultrafilter. Lift a basis of this exact limit, with unit represented by the designated units. The resulting linear maps are unital and converge to an isometry and a product map uniformly on unit balls, by compactness of the fixed domain ball and boundedness of the finitely many basis lifts. Eventually along the ultrafilter they are injective, hence surjective by dimension. This gives a coarse threshold for each fixed \(d\), and therefore, by §6, the same linear coefficient \(4096K\) for each \(d\) **with a dimension-dependent threshold**.

**[PROVED] ⟨2⟩2. What would lift in growing dimension.** Suppose one supplies finite exact models \(J_n\) and uniformly bounded unital maps \(W_n:J_n\to A_n\), \(V_n:A_n\to J_n\), whose ultraproduct maps are inverse isometries, with the first multiplicative. Then all norm and product errors of \(W_n\), and both composition errors, tend to zero along the ultrafilter. For each supremum use a sequence of vectors (or pairs) within \(1/n\) of the finite-stage supremum. Once both compositions have error less than one they are invertible, so \(W_n\) is bijective. This proves coarse structure under this lifting hypothesis by contradiction along any proposed sequence of failures. Merely knowing that \((A_n)_{\mathcal U}\) is JB provides neither the \(J_n\) nor such representative maps. With unbounded dimensions a fixed finite list of lifted vectors cannot span the stages. Even for \(A_n=\ell_\infty^n\), any fixed \(d\) representatives have span of dimension at most \(d\) at each stage. The bounded-dimension proof controls each whole unit ball by a finite net in a *fixed* model.

**[PROVED] ⟨2⟩3. Error on frame coordinates.** On \(H_r(\mathbb R)\), \(r\) even, let \(s\) be diagonal with equally many signs of each kind. Set \(W(x)=x+\operatorname{tr}(sx)I/r\). This unital bijection has inverse \(x\mapsto x-\operatorname{tr}(sx)I/r\) because \(\operatorname{tr}(s)=0\). On every standard diagonal or symmetric off-diagonal matrix unit the displacement is at most \(1/r\). On \(s\) it gives \(s+I\) of norm two; the square error is \(I+2s\) of norm three. Even on this exact target, controlling the individual frame coordinates to vanishing tolerance does not certify a fixed small whole-ball error for the reconstruction. In this example the target already has the identity model. It exhibits the loss in converting estimates, without furnishing a counterexample to coarse existence.

**[GUESS] ⟨1⟩12. Remaining construction.** The coarse version removes the need to obtain a linear rate during coordinatization. It still needs one uniform construction testing full operator-norm balls, or a lifting theorem of the kind in ⟨2⟩2. In the proposed maximal-diagonal route, a nearly maximal copy of \(\ell_\infty^r\) inside a larger target can be proper. Reset at that step is outside the hypothesis of this note, even though reset of a bijective map onto an already modeled corner is covered. No dimension-free threshold for producing the first coarse model, or proof of its failure, is obtained here.
