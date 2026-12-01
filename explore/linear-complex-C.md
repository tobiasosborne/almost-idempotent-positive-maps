# Realification and the retained diagonal

[STATUS] Research draft. Direct conditioning of the real-block construction fails on exact complex and quaternionic data. Sections 2–3 give the exact bias and an obstruction to replacing the conditioned columns by other positive real covariances. Section 5 gives a different construction using three directed matrix blocks. It yields a draft rank-uniform linear theorem for both fields and for sums.

Use the assumptions of §1 of `t3-repair-sums` and write $s=\eta+\rho+\delta\le10^{-12}$. For a matrix block let $F=\mathbb C$ or $\mathbb H$, $d=\dim_{\mathbb R}F$, $V=F^r$, $n=dr$. Give $V$ the real inner product $\operatorname{Re}(u^*w)$. Write $j$ for realification, an isometric Jordan embedding of $J_F=H_r(F)$ into $\mathrm{Sym}(V_{\mathbb R})$. In formulas involving operators on $V$ we identify elements of $J_F$ with their realifications.

### 1. Conditioning does not transfer the real sandwich

[EXACT IDENTITY] Take $G=\{\pm1,\pm i\}$ for $\mathbb C$ and $G=\{\pm1,\pm i,\pm j,\pm k\}$ for $\mathbb H$. For right multiplication $R_hu=uh$ set
$$
 E(A)=|G|^{-1}\sum_{h\in G}R_h^* A R_h .
$$
Orthogonality and invariance of the finite average make $E$ a positive unital projection onto the symmetric operators commuting with every $R_h$. These are exactly the right-$F$-linear hermitians since $G$ spans $F$ over $\mathbb R$. In particular $E$ has the same value as averaging over the circle or the unit quaternions. Both averages are the orthogonal projection onto this fixed space in the real trace inner product.

[COUNTEREXAMPLE] In every $F$-coordinate let $C$ fix the real axis and negate its orthogonal complement. Every real-axis projection averages to $I/d$ on its coordinate. Consequently
$$
 C^2=I,\qquad E(C)=(2/d-1)I,\qquad E(C^2)-E(C)^2=4(d-1)I/d^2 .
$$
Take exact data with $\Phi$ the positive unital projection onto $j(J_F)$ on the self-adjoint part of $M_n(\mathbb C)$. Explicitly first use $(X+X^{\mathsf T})/2$, then the group average above, both extended complex-linearly. Take $v=j$ and $P=\Phi$. The natural extension $vE$ has this order-one defect in the sandwich estimate of `t3-repair-sums` ⟨1⟩2 at outer argument $C$ and middle argument $I$. It also has a kernel. The signed decoder extended by $j$ satisfies $(jT)(vE)=jE$ instead of the real-envelope identity. Thus the real repair theorem has an unmet hypothesis even at $s=0$.

### 2. Exact calculation for the restricted real-anchor recipe

[EXACT IDENTITY] For vectors $z,a$ let $z\otimes_{\mathbb R}a$ act by $w\mapsto z\operatorname{Re}(a^*w)$. One has
$$
 E(z\otimes_{\mathbb R} a)= za^*/d .
$$
Indeed, the average is unchanged if inverses in $G$ are used instead of the elements, and $\sum_h h\operatorname{Re}(\bar h b)/|G|=b/d$ for every $b\in F$. For a real unit anchor $a$, set $Q_a=a\otimes_{\mathbb R}a$, $q_a=aa^*$, $p_a=I-q_a$. Write the singleton real lift with its retained diagonal as
$$
 A_a(w)=w\otimes_{\mathbb R}a+a\otimes_{\mathbb R}w
                  -\operatorname{Re}(a^*w)\,Q_a .
$$
Then $E(Q_a)=q_a/d$ and
$$
 d\,E(A_a(w))a=P_a w,\qquad
 P_a w=p_aw+a\operatorname{Re}(a^*w).
$$
Here $P_a$ is real orthogonal projection onto $V_a=\{w:a^*w\in\mathbb R\}$. In particular conditioning discards $d-1$ real components even on singleton terms. The following calculations use the exact data from §1, so $\Phi$ fixes all the conditioned sandwiches.

[ENCODER CALCULATION] Use the real signed permutation on $n$ coordinates from the real encoder. For each of the $n$ real coordinate anchors $a=e_j h_0$ ($h_0$ a real-coordinate basis unit of $F$), its column $w=j(x)^{1/2}Oa$ has real covariance $j(x)/n$. Consequently
$$
 \mathbb E[(P_aw)(P_aw)^*]
 =\frac1r\left[p_axp_a+
              \frac1d(p_axq_a+q_axp_a+q_axq_a)\right].
$$
Indeed, the covariance of $P_aw$ is $P_a j(x)P_a/n$; converting a real covariance to an $F$-valued outer-product expectation applies $dE$. Expand $P_a=p_a+Q_a$, use $E(Q_a)=q_a/d$ and $Q_a j(x)Q_a=(a^*xa)Q_a$. The mixed terms follow by moving fixed factors through $E$.

The conditioned real encoder on that singleton is $E(A_a(w))E(Q_a)E(A_a(w))=d^{-3}(P_aw)(P_aw)^*$. Summing over the $d$ real anchors on each $F$-coordinate, its unnormalized output is $d^{-2}M(x)$, where, with $p_j=I-e_je_j^*$ and $b=1-1/d$,
$$
 M(x)=(1-b)x+\frac b r\sum_{j=1}^r p_jxp_j,\qquad
 M(I)=(1-b/r)I .
$$
Thus the real derivative identity does not recover the model, even after normalization. For $r\ge2$ and $x=e_1e_2^*+e_2e_1^*$, the normalized coefficient is $(1-2b/r)/(1-b/r)$. Its error is exactly $b/(r-b)$ on this norm-one test.

[DECODER CALCULATION] For a fixed $a$, the real decoder with signed leg $vE$ and anchor state $a^*(\cdot)a$ has real output form $d^{-2}(P_a u)^*y(P_a u)$ on $v(y)$. Conditioning that output gives $d^{-2}E(P_a j(y)P_a)$, namely
$$
 d^{-2}\big[(1-b)y+b\,p_a y p_a\big].
$$
Its value on the unit, apart from $d^{-2}$, is $p_a+q_a/d$. Unit normalization fixes the two diagonal corners and multiplies the cross corner by $1/\sqrt d$. The single-anchor error is at least $1-1/\sqrt d$ for $r\ge2$. Averaging coordinate anchors before normalization instead gives the encoder's $M$ and the same $b/(r-b)$ test error. Precomposition with $\Phi$ leaves these tests unchanged. These calculations grant the exact anchor state and exact sandwich transfer on $J_F$ itself.

### 3. No positive decomposition through the surviving real columns

[OBSTRUCTION] Fix $r\ge2$. There is no identity decomposition
$$
 j(x)=\sum_\ell E(C_\ell(x)),\qquad x\in J_F,
$$
with each $C_\ell:J_F\to\mathrm{Sym}(V_{\mathbb R})$ positive real linear and its values supported on $V_{a_\ell}$ for a fixed unit anchor $a_\ell$. This covers positive covariances chosen separately at each anchor, beyond the signed-permutation construction. It also covers invertible unit normalization of a sum, since congruence by a positive invertible right-$F$-linear $g^{-1/2}$ commutes with $E$ and sends $V_a$ onto $V_{g^{1/2}a}$ (rescale the new anchor to unit norm).

1. For a summand put $S=j^{-1}EC_\ell$. Both $S$ and $I-S$ are positive as maps. For a primitive projection $p=uu^*$, $0\le S(p)\le p$ gives $S(p)=c(p)p$. By diagonalizing $S(I)$ in each frame decomposition of $I$, every unit vector is an eigenvector of $S(I)$. Hence $S(I)=cI$ and $S(p)=cp$ for every $p$, by looking at its coefficient in a frame containing $p$.
2. Suppress the summand index and write $a=a_\ell$. Since the identity conjugation occurs in $E$, positivity gives $0\le C(p)\le |G|\,E(C(p))$. Thus its real range lies in $uF\cap V_a$. Choose a unit $f\perp_F a$ and $u_t=(f+t a)/\sqrt{1+t^2}$ for real $t>0$. The intersection for $u_t$ is exactly $u_t\mathbb R$. By continuity $C(ff^*)$ is supported on $f\mathbb R$. Repeat with $f i$ in place of $f$. The projection $ff^*$ is unchanged, so $C(ff^*)$ is also supported on $f i\mathbb R$. The two real lines have zero intersection, hence $C(ff^*)=0$. Step 1 gives $c=0$ for every summand, a contradiction.
3. At each fixed $r$ the distance from the identity to the unital maps of this form is strictly positive even with unbounded numbers of anchors. To see this, normalize a nonzero summand by $\operatorname{Tr}_{\mathbb R} C(I)/n=1$. The set of such pairs $(a,C)$ is compact: positivity and the support condition are closed, the unit sphere is compact, and $\|C\|=\|C(I)\|\le n$. Taking $j^{-1}EC$ and then the convex hull preserves compactness in finite dimension. Unital sums are in this hull since $E$ preserves real trace. Step 2 excludes the identity from the entire hull. This argument supplies no rank-uniform numerical lower bound for optimized lifts.

[BOUNDARY] The obstruction applies to positive linear maps through these hyperplanes after averaging. The canonical inclusion $j$ and the conditional expectation from §1 give exact legs in the example. In particular the bias of §2 can be seen at $s=0$ and says nothing about a necessary N3 exponent.

### 4. An ambient transpose or amplification needs additional structure

[EXACT COUNTEREXAMPLE TO NAIVE AMPLIFICATION] Even a positive projection with a single complex matrix range need not admit positive entrywise $2$-amplification. On $M_{2r}(\mathbb C)$ write $A,B$ for the two diagonal blocks. Set $z=(A+B^{\mathsf T})/2$ and $\Phi(X)=z\oplus z^{\mathsf T}$. Positivity, unitality and idempotence follow directly. Its hermitian range has exact model $x\mapsto x\oplus x^{\mathsf T}$ with inherited Jordan product. On inputs supported on the second block, the first output block of $\mathrm{id}_2\otimes\Phi$ is half a partial transpose. With input $|\omega\rangle\langle\omega|$, $\omega=(e_1\otimes e_1+e_2\otimes e_2)/\sqrt2$ in a two-dimensional corner, that output block is $1/4$ times the flip, with eigenvalue $-1/4$ on the antisymmetric vector. Thus adding a two-coordinate auxiliary space by this recipe can already lose positivity at zero defect.

### 5. Bypassing the lost phase by three coordinate spaces

[DRAFT PROOF] Split $F^r=V_0\oplus V_1\oplus V_2$ with all three dimensions at least $m=\lfloor r/3\rfloor$ for $r\ge3$. Let $p_j$ be the three projections, encoded as spectral projections of one contraction $S$ with eigenvalues $-1,0,1$. Choose isometries $U_j:F^m\to V_j$ and put $U=\sum_j U_j/\sqrt3$. For a rectangular matrix $B:F^m\to F^r$ put
$$
 D=\sum_{j\bmod3}p_j B U_{j+1}^*,\qquad A=D+D^* .
$$
The three directed blocks of $D$ are disjoint from their reversals. Thus $D=\sum_j p_j A p_{j+1}$, $\|A\|\le2\|B\|$, and $DU=B/\sqrt3$. This allows a nonhermitian linear function of $A$ to recover every field component. The ambient version $\widehat D$ substitutes $v(S),v(A)$ in the same polynomial, using the three spectral interpolation polynomials for the $p_j$.

[DRAFT PROOF] The two sandwich polynomials $D Y D^*$ and $D^*Y D$ are fixed under word reversal in just three hermitian generators $S,A,Y$. Cohn's Theorem 4.2 expresses them as Jordan polynomials; their degree is at most 11. Finite Jordan words have linear projected transfer under the N3 hypotheses. In the induction the two controlled errors for a monomial discrepancy $h$ are $\|\Phi h\|=O(s)$ and $\|\Phi(h^2)\|=O(s)$. The final tilted-Kadison argument in the remark of `n1-holes` propagates the latter bound through multiplication by a range element. The two-error product is controlled by Cauchy–Schwarz. This gives linear transfer for both sandwiches. [Cohn, On homomorphic images of special Jordan algebras, Theorem 4.2](https://doi.org/10.4153/CJM-1954-026-9)

[DRAFT PROOF] For encoding take $B$ to be the first $m$ columns of $x^{1/2}O$ for a random signed field permutation and $q=UU^*$. Then $(3r/m)\mathbb E D q D^*=x$. The positive ambient formula uses $\widehat D$ and middle input $v_i(q)+(\delta/2)I$ before $\Phi$. Real column covariance gives linearity, and $3r/m\le15$ gives uniform error. For decoding use $m=1$, $B=u$, an anchor state for $U$, and middle input $X$. Since $DU=u/\sqrt3$, the positive quadratic form from $3\widehat D^* X\widehat D$, evaluated under the anchor state after $\Phi$ and averaged over the right units of $F$, recovers the full hermitian matrix on model inputs with linear error. Standard block assembly and unit normalization yield both legs. See the accompanying draft node for explicit estimates and details.
