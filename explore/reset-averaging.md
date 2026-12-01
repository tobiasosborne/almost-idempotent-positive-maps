# Error reset for spin domains

**[PROVED]** Research draft, pending review. Sections 1–2 obstruct a dimension-independent right inverse for the proposed correction, already for inclusions from spin factors into exact complex matrix algebras. Section 3 gives an intrinsic trace correction and a dimension-independent reset for a bijective spin map into an arbitrary dictionary target. Section 4 treats existence for exact complex matrix targets without a proximity requirement. Section 5 gives the corresponding infinitesimal lower bound, and §6 proves reset for a single vector generator in an arbitrary target. The existence assertion for a proper inclusion in a general approximate target remains open here.

## 1. What a change of averaging measure can repair

**⟨1⟩1 [CITED]** Kitaev, Lemma 8.2, equations labelled finite_diag and g1_calc, uses a unitary average to construct a central, product-normalized tensor of projective norm one. Associativity turns its contraction on a multiplicativity defect into the identity. His iteration gives a homomorphism in an exact target at distance proportional to the starting defect. Corollary 8.3 only requires existence of the improved inclusion. [Local source, Lemma 8.2](../refs/kitaev-2405.02434/approximate_algebras.tex)

**⟨1⟩2 [PROVED]** For \(m\ge2\) the *only* tensor in \(S_m\otimes S_m\) satisfying Jordan centrality \((L_x\otimes I)D=(I\otimes L_x)D\) and Jordan product normalization \(\pi(D)=e\) is
\[
D=(e\otimes e+\textstyle\sum_i u_i\otimes u_i)/(m+1)
\]
for any orthonormal vector basis. Indeed identify the tensor with a matrix \(T\) via the Euclidean scalar-plus-vector basis. Each \(L_{u_i}\) exchanges \(e,u_i\) and kills their orthogonal complement, so centrality means commutation with all \(L_{u_i}\). The ranges of their squares intersect in \(\mathbb Re\), hence \(Te=ce\), and \(Tu_i=L_{u_i}Te=cu_i\). Normalization gives \(c=1/(m+1)\).

**⟨1⟩3 [PROVED]** Contraction of this tensor by iterated left multiplication gives the identity on the scalar line and \(2I/(m+1)\) on vectors. Indeed \(L_{u_i}^2(a,x)=(a,\langle u_i,x\rangle u_i)\). Its inverse on vector outputs therefore has norm \((m+1)/2\). For the actual rescaling \(v(a,x)=(a,(1+s)x)\) the defect \(g=v(xy)-v(x)v(y)\) on vectors is \(-(2s+s^2)\langle x,y\rangle e\). The copied correction \(\sum v(D_1)g(D_2,x)\) equals \(-(1+s)(2s+s^2)x/(m+1)\). Applying the linearized defect to this correction returns \(2g/(m+1)\) to first order. Step ⟨1⟩2 excludes a change of measure that preserves both tensor conditions and changes that coefficient.

## 2. A lower bound against *any* local correction

**⟨1⟩4 [PROVED]** For every \(n\ge2\) there is a dictionary \(\delta_n\)-inclusion
\[
 v_n:S_{2n}\longrightarrow H_{2^{2n}}(\mathbb C),\qquad \delta_n=\pi/n^2,
\]
at distance at least \(1/(2n)\) from every exact unital Jordan homomorphism. The multiplicativity bound holds on the full product of unit balls. In particular any uniform linear-distance analogue of Kitaev's Lemma 8.2 fails, including one based on the full compact automorphism group.

**⟨2⟩1 [PROVED]** On \(2n\) qubits let \(C_j=Z_1\cdots Z_{j-1} X_j\), \(D_j=Z_1\cdots Z_{j-1}Y_j\), where \(X,Y,Z\) are the usual Hermitian Pauli matrices (\(XY=iZ\)). These \(4n\) Hermitian unitaries anticommute pairwise because at the first differing active site the factors anticommute. Divide the sites into \(P=\{1,\ldots,n\}\) and \(Q=\{n+1,\ldots,2n\}\). Set
\[
 B=n^{-1}\sum_{j\in Q}Z_j,\qquad t=\pi/(2n),\qquad
 A_j=\cos(tB)C_j+\sin(tB)D_j\ (j\in P),\qquad A_j=C_j\ (j\in Q).
\]
The two functions of \(B\) commute with all the \(P\)-site strings, and their squares sum to \(I\). It follows that within either set the \(A_j\) form an exact family of anticommuting Hermitian unitaries. Define \(v_n(a,x)=aI+A(x)\), where \(A(x)=\sum x_jA_j\).

**⟨2⟩2 [PROVED]** For \(y\) supported on \(Q\), write \(C(y)=\sum y_j C_j\), and likewise \(D(y)\). Then \([B,C(y)]=2i D(y)/n\) and \(\|D(y)\|=|y|\) by anticommutation. Integrating the derivative of \(e^{isB}C(y)e^{i(t-s)B}\) gives \(\|[e^{\pm itB},C(y)]\|\le 2t|y|/n\). The same holds for the cosine and sine separately. For \(x\) supported on \(P\), both \(C(x)\) and \(D(x)\) anticommute with \(C(y)\) and have norm \(|x|\). Thus the mixed Jordan product has norm at most \(2t|x||y|/n\), by the two commutator bounds and the factor \(1/2\) in the Jordan product. The like-set products are exact. Cauchy–Schwarz on the two block lengths now bounds the full bilinear defect by \((2t/n)|x||y|\). Scalar inputs contribute zero defect.

**⟨2⟩3 [PROVED]** The grading \(\prod_j Z_j\) anticommutes with \(A(x)\), so its spectrum is symmetric and \(\|aI+A(x)\|=|a|+\|A(x)\|\). Step ⟨2⟩2 gives \(\|A(x)^2-|x|^2I\|\le\delta_n |x|^2\). Taking square roots gives the dictionary norm distortion at most \(\delta_n\), since \(0\le\delta_n<1\). The unit is exact.

**⟨2⟩4 [PROVED]** Write \(W_P=\prod_{j\in P}A_j\) and \(W_Q=\prod_{j\in Q}A_j\), in ascending index order, and set \(\sigma=(-1)^{n^2}\). Then
\[
 \|W_P W_Q-\sigma W_Q W_P\|=2.
\]
To see this, apply both words to the all-zero computational basis state. An undressed string flips its own bit with the sign from its preceding \(Z\)'s. At an initially zero \(P\)-bit, the dressed flip has the additional phase \(e^{itb}\), where \(b\) is the eigenvalue of \(B\), because \(X|0\rangle=|1\rangle\) and \(Y|0\rangle=i|1\rangle\). Each \(P\)-bit is flipped once, and \(b=-1\) if the \(Q\)-flips have already occurred, \(+1\) otherwise. The undressed words differ by precisely \(\sigma\), by anticommutation. After including \(\sigma\), the two dressed outputs therefore differ by phases \(e^{-int}\) and \(e^{int}\) on the same unit vector. Their difference has norm 2. The triangle inequality gives the matching upper bound.

**⟨2⟩5 [PROVED]** An exact unital homomorphism \(h\) sends the vector basis to Hermitian unitaries which anticommute, so its corresponding signed word difference vanishes. Replacing the \(2n\) unitary factors in either word one at a time changes that word by at most \(2n\|v_n-h\|\). By ⟨2⟩4, \(2\le4n\|v_n-h\|\), proving ⟨1⟩4.

**⟨1⟩5 [PROVED]** Even a single step moving at most \(K\delta_n\) and reducing the defect to \(K\delta_n^2\) is impossible for every fixed \(K\) and all sufficiently large \(n\). Indeed, each new basis matrix is within \(d=K\delta_n\) of the old one and has norm at most \(1+d\). For each word telescoping costs at most \(2nd(1+d)^{2n-1}\). In the new tuple swap the \(P\)-factors past the \(Q\)-factors one pair at a time. The anticommutator per pair costs at most \(2K\delta_n^2\), so the entire new signed difference costs at most \(2n^2 K\delta_n^2(1+d)^{2n-2}\). The sum of both telescoping bounds and this swap bound tends to zero, contradicting ⟨2⟩4. Consequently a dimension-independent cochain solution with \(\|w\|\le K\delta\) and residual \(O(\delta^2+\varepsilon)\) for actual defects, in the indicated order-unit operator norms, cannot exist. Adding \(w\) only incurs the additional quadratic term \(w(x)w(y)\).

**⟨1⟩6 [PROVED]** This obstruction concerns proximity to the given map. Taking the undressed \(C_j\) themselves gives an exact isometric inclusion into the very same target, by their anticommutation and grading. Thus ⟨1⟩4 is compatible with the existential reset in the question.

## 3. A dimension-independent trace correction for bijective spin maps

**⟨1⟩7 [PROVED]** If \(v:S_m\to A\) is a bijective dictionary \(\delta\)-inclusion, \(\delta\le10^{-3}\), into an arbitrary \(\varepsilon\)-JB-algebra, then there is a \(41000\varepsilon\)-isomorphism \(S_m\to A\). This holds for every \(m\ge1\). The trace below is the normalized ordinary trace of multiplication on the underlying real space of \(A\). All Euclidean vector norms and traces in the proof refer to coordinates in the given spin domain.

**⟨2⟩1 [PROVED]** Transfer the product to \(S_m\) via \(v\). Its difference from the spin product in bilinear norm is at most \(k=\delta/(1-\delta)\), by the norm of \(v^{-1}\). On pure vectors write the product as \((q_0(x,y),B_0(x,y))\), so \(\|q_0-\langle\cdot,\cdot\rangle\|,\|B_0\|\le k\). Set
\[
 f(x)=(m+1)^{-1}\operatorname{tr}(y\mapsto B_0(x,y)),\qquad R(a,x)=v(a-f(x),x).
\]
Since the absolute trace is at most \(m\) times the Euclidean operator norm, \(\|f\|\le k\). The trace of left multiplication by \(v(0,x)\) equals \((m+1)f(x)\), as its scalar-to-scalar entry is zero. Thus \(R(0,x)\) spans, as \(x\) varies, the intrinsic hyperplane of elements whose multiplication operator has zero trace. Both \(R,R^{-1}\) have norm bounded by 2, using the original spin norm, the two dictionary bounds for \(v\), and the bound \(1+k\) for the shear and its inverse.

**⟨2⟩2 [PROVED]** Write the vector-vector product in the \(R\) coordinates as \((q(x,y),B(x,y))\). Exact unitality and the coordinate change give
\[
 B(x,y)=B_0(x,y)-f(x)y-f(y)x,\qquad
 q(x,y)=q_0(x,y)+f(x)f(y)+f(B(x,y)).
\]
In particular \(\|B\|\le3k\) and \(\|q-\langle\cdot,\cdot\rangle\|\le h=k+4k^2\). For each \(x\), \(\operatorname{tr} B(x,\cdot)=0\), either by ⟨2⟩1 or by taking the trace of the displayed formula. This choice removes the radial vector products \(f(x)y+f(y)x\).

**⟨2⟩3 [PROVED]** Put \(\sigma=\sup_{|x|=1}\operatorname{dist}(B(x,x),\mathbb Rx)\). Then
\[
 \sigma\le32\varepsilon+(2h+2\|B\|^2)\|B\|.
\]
Indeed take unit vectors \(x,y\), and write \(w=B(x,x)\). The scalar part of \(x^2\) multiplies by a scalar operator. The Jordan inequality in the dictionary gives \(\|[L_x,L_w]y\|\le32\varepsilon\) in the \(R\) coordinates since \(\|R\|,\|R^{-1}\|\le2\). Here \(x,w,y\) denote pure vectors and the product is the transferred one. The vector component of this commutator is
\[
 q(w,y)x-q(x,y)w+B(x,B(w,y))-B(w,B(x,y)).
\]
Its difference from \(\langle w,y\rangle x-\langle x,y\rangle w\) has norm at most \((2h+2\|B\|^2)|w|\). If \(w\) has a nonzero component perpendicular to \(x\), take \(y\) in the direction of that component. This gives the claimed inequality, including the zero-component case.

**⟨2⟩4 [PROVED]** A symmetric bilinear vector product \(B\) on a Euclidean space with \(\operatorname{tr}B(x,\cdot)=0\) satisfies \(\|B\|\le5\sigma\). Put \(b(x)=\langle B(x,x),x\rangle\) for unit \(x\). For orthonormal \(x,y\), pairing \(B(x\pm y,x\pm y)\) with \(x\mp y\) has absolute value at most \(2\sqrt2\sigma\). Add the two pairings and divide by two to obtain
\[
 |2\langle B(x,y),y\rangle-b(x)|\le (2\sqrt2+1)\sigma\le4\sigma,
\]
because \(|\langle B(y,y),x\rangle|\le\sigma\). Sum over an orthonormal basis of \(x^\perp\). The trace condition gives \((m+1)|b(x)|\le4(m-1)\sigma\). Hence \(|B(x,x)|\le5\sigma\). This also holds for \(m=1\), where the trace condition forces \(B=0\). Polarization and \(|x+y|^2+|x-y|^2=4\) for unit \(x,y\) give the asserted bilinear bound.

**⟨2⟩5 [PROVED]** Combining ⟨2⟩3–4 yields \(\|B\|\le320\varepsilon\), since \(5(2h+18k^2)<1/2\) for \(k\le1/999\). Write \(q(x,y)=\langle Hx,y\rangle\). Then \(H\) is positive definite with \(\|H-I\|\le h\), so \(T=H^{-1/2}\) and its inverse both have norm at most 2. Define \(u(a,x)=R(a,Tx)\). This unital bijection and its inverse have norm at most 4. Scalar products of vector inputs are now exactly correct. The vector residual is \(R(0,B(Tx,Ty))\), giving product defect at most \(\eta=2560\varepsilon\) on the spin unit balls.

**⟨2⟩6 [PROVED]** Put \(M=\|u\|\) and \(N=\|u^{-1}\|\), both at least one by unitality. The lower square-norm inequality in \(A\) and ⟨2⟩5 give \((1-\varepsilon)M^2\le M+\eta\). Therefore \(M-1\le4\varepsilon+\eta\). In the other direction the inverse has product defect at most \(N^3\eta\), by composing the defect of \(u\) with the inverse in both arguments and the output. The exact square norm in \(S_m\) and the upper product bound in \(A\) give \(N^2\le N(1+\varepsilon)+N^3\eta\). Thus \(N-1\le\varepsilon+16\eta\). Since \(1/N\ge1-(N-1)\), these give the claimed two-sided distortion with constant 41000 and prove ⟨1⟩7.

**⟨1⟩8 [PROVED]** Bijectivity was used to write the entire product of two trial vectors in scalar-plus-vector coordinates in ⟨2⟩1. A proper spin copy in a matrix algebra can have a defect transverse to this coordinate space. The word estimate ⟨1⟩5 shows that a uniform small correction eliminating such defects to second order would already fail in exact targets.

## 4. Existence for exact complex matrix targets

**⟨1⟩9 [PROVED]** For \(m\ge2\), a unital real linear map \(v:S_m\to H_N(\mathbb C)\) with product defect \(\delta<1\) implies the existence of an exact isometric unital Jordan inclusion \(S_m\to H_N(\mathbb C)\). The same holds for any finite direct sum of such targets, uniformly in the number of summands.

**⟨2⟩1 [PROVED]** For \(x\in\mathbb R^m\) of length one, \(\|v(0,x)^2-I\|\le\delta<1\). Hence the vector images form a real \(m\)-dimensional space of Hermitian matrices in which every nonzero matrix is invertible. This applies independently after projection to each target summand because the product and unit are coordinatewise.

**⟨2⟩2 [CITED]** Adams, Lax and Phillips, *On matrices whose real linear combinations are nonsingular*, Theorem 1 (the complex Hermitian formula \(C_H(N)\)), bounds this dimension by \(2\nu_2(N)+1\), where \(\nu_2(N)\) denotes the exponent of two in \(N\). [Original paper, Theorem 1](https://doi.org/10.1090/S0002-9939-1965-0179183-6)

**⟨2⟩3 [PROVED]** Thus \(2^{\lfloor m/2\rfloor}\mid N\). On \(l=\lfloor m/2\rfloor\) qubits use the \(2l\) Pauli strings \(C_j,D_j\) of §2, and for odd \(m\) add \(\prod_{j=1}^l Z_j\), which anticommutes with them all. Repeat this representation in identical diagonal blocks to size \(N\). The image \(G(x)\) of a vector squares to \(|x|^2 I\); when \(x\ne0\), the image of a perpendicular unit vector anticommutes with \(G(x)\), giving both spectral signs. Hence \(aI+G(x)\) has exactly the spin norm. Polarization gives exact products. Stacking the resulting maps for different summands preserves the norm and product and proves ⟨1⟩9.

## 5. Consequence for linearized Jordan cohomology

**⟨1⟩10 [PROVED]** At an exact matrix representation the least possible norm of a preimage under the linearized product-defect operator can exceed the norm of the coboundary by a factor \(n/4\). This gives a dimension-dependent lower bound even on the range of that operator.

**⟨2⟩1 [PROVED]** Use §2 with \(t\) variable and denote the undressed representation by \(\rho=v(0)\), where here \(v(t)\) denotes the whole map at parameter \(t\). Put \(z=v'(0)\); it vanishes on the unit. Define \(Fz(x,y)=\rho(x)\circ z(y)+z(x)\circ\rho(y)-z(xy)\). Step ⟨1⟩4, substep ⟨2⟩2, bounds the full product defect by \(2|t|/n\). Differentiating at zero therefore gives \(\|Fz\|\le2/n\).

**⟨2⟩2 [PROVED]** Let \(D\) denote the derivative at \(\rho\) of the signed word difference used in §2. Telescoping the product rule gives \(\|Dd\|\le4n\|d\|\) for any variation \(d\). If \(Fd=0\), the first-order anticommutator of each mixed pair vanishes because the corresponding source product is zero. Swapping the two sets of factors via adjacent transpositions writes the signed word difference as a sum of products containing one mixed anticommutator in each term. At \(\rho\) each anticommutator and its derivative along \(d\) vanish, hence \(Dd=0\).

**⟨2⟩3 [PROVED]** On the all-zero basis state the signed word difference for \(v(t)\) is \(e^{-int}-e^{int}\) times a fixed unit vector by §2. Thus \(\|Dz\|\ge2n\). Every solution of \(Fw=Fz\) satisfies \(Dw=Dz\) by ⟨2⟩2, whence \(\|w\|\ge1/2\). Together with ⟨2⟩1 this proves ⟨1⟩10. The argument applies to nonlinear choices of preimages as well.

**⟨1⟩11 [PROVED]** The trace proof of §3 extends to proper images which are closed under the target product: with the induced cone, product and order-unit norm such an image satisfies all the same dictionary axioms. Indeed each order inequality is inherited, the image contains the order unit, and its order-unit norm is precisely the restricted norm. Applying ⟨1⟩7 to this image proves a \(41000\varepsilon\)-inclusion. Without product closure or other structure, the lower bounds of §§2 and 5 obstruct the local inverse, while the topological argument of §4 requires a matrix realization with the indicated product. Neither establishes the existential reset for an arbitrary target, the uniform matrix-source cases, or their assembly.

## 6. The one-vector case in arbitrary targets

**⟨1⟩12 [PROVED]** Every \(\delta\)-inclusion \(S_1\to A\), \(\delta\le10^{-3}\), into an arbitrary dictionary target improves to a \(130\varepsilon\)-inclusion. No closure assumption on its two-dimensional image is needed.

**⟨2⟩1 [PROVED]** Write \(s=(0,1)\), \(z=v(s)\), \(E=z^2-e\), and \(d=\|E\|\le\delta\). It suffices to treat \(\varepsilon\le1\), since otherwise the original map suffices. Replace \(z\) by \(z'=z-(zE)/2\). As long as \(\|z\|\le2\), the movement is at most \(2d\) and
\[
 \|(z')^2-e\|\le16\varepsilon+10d^2 .
\]
Indeed \((z')^2-e=E-z(zE)+(zE)^2/4\). The commutator \([L_{z^2},L_z]z=E+E^2-z(zE)\) has norm at most \(\varepsilon\|z\|^4\) by the Jordan inequality. The terms \(E^2\) and \((zE)^2/4\) have norms bounded by \(2d^2\) and \(8d^2\), respectively.

**⟨2⟩2 [PROVED]** Make the replacement while \(d>64\varepsilon\). Each such step reduces \(d\) by at least a factor two by ⟨2⟩1 and \(d\le10^{-3}\). The total movement is at most \(4\delta\), so \(\|z\|\le1+5\delta<2\) throughout, validating the induction. For positive \(\varepsilon\) there are finitely many steps. For \(\varepsilon=0\) the resulting Cauchy sequence converges to an exact symmetry, unless it terminates earlier at one. With \(z_*\) the result, the unital linear map \(u(a,x)=ae+xz_*\) has product defect \(d_*\le64\varepsilon\), since the unit is exact and there is only one vector direction. Also \(\|u-v\|\le4\delta\), so \((1-5\delta)\|x\|\le\|u(x)\|\le(1+5\delta)\|x\|\).

**⟨2⟩3 [PROVED]** As in ⟨1⟩7, substep ⟨2⟩6, the upper square-norm estimate for \(\|u\|\) gives \(\|u\|-1\le 2\varepsilon+d_*\). For the lower bound choose \(p=(e\pm s)/2\) so \(xp=\lambda p\) with \(|\lambda|=\|x\|\), using the explicit spin product. Then \(\|p\|=1\), \(\|u(p)\|\ge1-5\delta\), and
\[
 (1+\varepsilon)\|u(x)\|\|u(p)\|\ge |\lambda|\|u(p)\|-d_*\|x\|.
\]
This gives \(\|u(x)\|\ge(1-\varepsilon-2d_*)\|x\|\) and proves ⟨1⟩12.
