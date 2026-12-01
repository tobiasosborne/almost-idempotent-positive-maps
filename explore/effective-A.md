# Effective thresholds for the reset-diagonal argument

**[Proved here, research draft]** The link classification, the initial blocks and the binary merge have numerical bounds. For the whole-column step, Section 7 gives a terminating rational algorithm for a sufficient constant and a formula for $\varepsilon_*$. The certificate cost has not been evaluated. These exploratory proofs await review.

## Compactness audit

| Accepted proof location | What the limit supplies | Status and replacement |
|---|---|---|
| Uniformity Steps 1 and 4 (U1–U5) | Exact JB limit, norm and lower norm tests, identification of ranges and modified products, finite basis lifts, maximum norm for orthogonal sums | **[Input]** The general limit statements have no finite accuracy parameter. The actual tests that used them appear below. Corner construction and comparison were already numerical. |
| Uniformity Step 5 | The refined diagonal on a varying coordinate algebra passes the inclusion test | **[Made effective]** $10^4s$ by testing signs and a maximizing atom, Section 4. |
| Links Step 1 | Almost idempotence of the mixed operator, hence dictionary rounding | **[Made effective]** Error at most $10^{22}t$, Section 1. Range identification in the exact limit then follows by taking representatives. |
| Links Steps 2–3 | Two-sided inverse tests for splitting both the one-corner and mixed spaces, plus symmetry | **[Made effective]** Composition errors at most $3s$. Pair-sum formulas use integer induction, Section 1. |
| Links Steps 4–5 | Positive square coefficient and strong connection on mixed spaces. Two incident edges force the third (HOS 2.8.20) | **[Made effective]** Equations (4) and (5) for the dictionary ranges. |
| Links Steps 6–7 and QED | HOS 2.8.9 and 2.7.8 in exact triples and quadruples, finite dimension transfer, overlap of cliques | **[Made effective]** Nonsingular triangle multiplication, Adams' sphere theorem and a quantitative associator test, Sections 2–3. The finite-dimension ultraproduct lemma itself remains an exact statement. Step 8's spin examples were already numerical. |
| Blocks Step 1, sizes one and two | For size two, spin structure in the limit forces rank one at both extremes of an arbitrary corner idempotent | **[Made effective]** Use $Q_{\{i,j\}}p_i$ in t2-rank2 and compare spectral projections directly. Size one already has error $Dh$. Section 5. |
| Blocks Step 1, size three | Bounded-dimensional compactness and ultraproduct identification select the model and a unital bijection | **[Made effective]** Tensor coordinates and the six-component product table give error $10^8\lambda$, Sections 3 and 5. |
| Blocks Step 2 | Rank-one cut for every old anchor, classical coefficient algebra | **[Made effective]** Polynomial compression and the quartet result, Section 5. |
| Blocks Steps 3–4 | Anchored extension on bounded old rank and agreement with the column formula | **[Made effective algorithmically]** Exact algebraic implication gives rational ideal-membership certificates, Section 7. The formula, unitality and $10^5$ norm bound were already explicit. **[Hard numerically]** Certificate degree and cost have not been evaluated. |
| Blocks Step 5 | Products of columns and of an old element with a column on a varying source. The unsupported old part annihilates the column | **[Made effective]** Compress to old rank at most ten and bound the discarded product. Then apply the local certificates, Sections 6–7. |
| Blocks Step 6 and QED | Isometry, multiplicativity and bijectivity for the full formula | **[Made effective]** Reflections and the sign test (7) control the norm. Surjectivity follows from the dimension formula. The only unevaluated coefficient is in the product test. |
| Assembly Step 2 | The projected sum of two reset maps is nearly multiplicative and has nearly the maximum norm | **[Made effective]** Error at most $10^6s$ with dimension equality, Section 4. Repetition and the final change of unit need no further transfer. |

## 1. Three disjoint subsets suffice for the dimension identities [proved here]

Use the constants of uniformity, put $d=Rh$, and take $t=RDh$ as a common upper bound for $bh,Dh,d,h+d$. For links (a) alone one can instead use $t=bh$ throughout this section. Below take $t\le10^{-110}$, and put $s=10^{50}t$. All products without a subscript use the working algebra. Write $T_X=L_{p_X}$ for its ambient multiplier, including for the empty and full sets. The accepted one-idempotent bounds give
$$
 \|T_X\|\le2,\quad \|f(T_X)\|\le56t,\quad
 \|Q_X-g(T_X)\|\le 4\cdot10^6t,
 \qquad f(z)=2z^3-3z^2+z,\quad g(z)=2z^2-z.
$$
Indeed uniformity Step 4 compares the dictionary projection with $g$ of the modified multiplier within $27\cdot10^5bh$. Changing the multiplier by at most $3d$ costs at most $27d$. Empty and full sets satisfy this comparison exactly.

**Simultaneous estimates.** For $p=p_X$, write $T=L_p$. Polarizing $J(v)=[L_v,L_{v^2}]$ by taking the half-difference of $J(p+z),J(p-z)$ and subtracting $J(z)$ gives, on unit $z$,
$$
 \|[L_z,T]+2[T,L_{pz}]\|\le 28h+8d .
 \tag{1}
$$
Here replacing $p^2$ by $p$ costs $8d$. Thus for disjoint blocks $i,j$, $\|[T_i,T_j]\|\le100t$ by $\|p_ip_j\|\le d$. Also for $a=0,1$,
$$
 \|[T,L_z]\|\le 36t\|z\|+16\|Tz-az\|.                 \tag{2}
$$
The three ambient Riesz projections $P_i(a)$ at $a=0,1/2,1$ satisfy the bounds 320 and $10^5t$ of t2-peirce. Commuting $T_j$ through one resolvent of $T_i$ gives two resolvents of norm at most 2500 and one commutator. Integration on the contour of radius $1/8$ bounds $\|[T_j,P_i(a)]\|\le10^8t$.

For three disjoint blocks (pad by empty blocks if necessary) let
$V=P_1(a_1)P_2(a_2)P_3(a_3)$. The 27 ordered products sum to $I$ by distributivity. They need not be projections. Each has norm $<4\cdot10^7$. Moving $T_i$ past at most two preceding factors gives
$$
 \|(T_i-a_i)V\|\le (2\cdot10^8+10^5)320^2t<10^{14}t .
$$
For $A=a_1+a_2+a_3>1$, put $T=T_{1\cup2\cup3}$; then $A\ge3/2$, $f(A)\ge 3/2$. The divided difference of $f$ at $T,A$ has norm at most 60 $(\|T\|\le2,A\le3)$. Consequently $\|V\|\le(56t\|V\|+60\cdot3\cdot10^{14}t)/f(A)<10^{17}t$. Call these the discarded terms.

On the other terms, for a union $X$ of blocks put $a_X=\sum_{i\in I_X}a_i$ for the selected positions $I_X$. The operator $T_X$ acts on $V$ within $3\cdot10^{14}t$ of $a_X V$. The operators $Q_X,F_{X,Y}=4T_XT_Y$ for disjoint unions act within $10^{16}t$ of their symbols $g(a_X)V,4a_Xa_YV$, by the preceding polynomial estimate and one telescoping product. Both symbols are 0 or 1. It follows that $\|F^2-F\|\le10^{22}t$: sum over the 27 terms, using $\|F\|\le16$, error at most $18\cdot10^{16}t$ per retained term, and at most $272\cdot10^{17}t$ per discarded term. The dictionary binomial series now converges and defines a projection $H$, since $(2F-I)^2=I+4(F^2-F)$. Summing the geometric majorant gives
$$
 \|H-F\|\le4(2\|F\|+1)\|F^2-F\|\le 10^{25}t,\qquad \|H\|\le17. \tag{3}
$$

Here is a rule for checking all the comparisons below. On retained terms each letter $Q,H,T$ acts within $10^{33}t$ of its indicated scalar times $V$. For words of length at most three in these letters, all retained scalars have modulus at most one. Replacing from right to left costs at most $(1+320+320^2)10^{33}t$. On discarded terms a word costs at most $320^3\cdot10^{17}t$. Hence any linear combination of such words (including $I$) with coefficient absolute sum at most 20, whose scalar symbol vanishes on the retained terms, has operator norm at most $s$. This estimate applies to every order of multiplication and all dictionary choices of functionals.

**Rank comparisons.** Use source list $P_1,\ldots,P_n$ and target $P$ as follows.

| Source list | Target |
|---|---|
| $Q_S,Q_T,H_{S,T}$ | $Q_{S\cup T}$ |
| $H_{S,W},H_{T,W}$ | $H_{S\cup T,W}$ |
| $H_{S,T}$ | $H_{T,S}$ |

In each row the source symbols are disjoint indicators summing to the target symbol. Indeed $g(a)=1$ exactly at $a=1$, and $4ab=1$ exactly at $a=b=1/2$ on this grid. Use the direct sum with maximum norm. Send the tuple to $P\sum x_i$ and send $y\in PA$ back to $(P_i y)_i$. One composition has blocks $P_iPP_j-\delta_{ij}P_j$ after subtracting the identity on the source ranges; the other differs from the identity by $P\sum P_iP-P$ on the target. Each displayed difference has zero symbol. The rule bounds the two norm errors by $3s$ and $s$. Inverting both compositions proves the two dimension equalities and symmetry. Integer induction in the two set variables gives both pair-sum formulas of links Steps 2–3, with singleton dimensions retained unless scalarity has been established. This includes all empty cases.

We will use the same rule for $(T_i-1/2)H_{ij},T_kH_{ij}$ for a third disjoint block $k$, for $(I-Q_{S\cup T})Q_S,Q_T Q_S,T_T Q_S$, and for $(I-Q_{S\cup T})H_{S,T}$; each has norm at most $s$. For a nonsymmetric pair fix one ordering per edge for operations around a triangle. The same residual estimates hold in the reverse ordering.

## 2. Link squares and multiplication on triangles [proved here]

Assume the singleton corners are scalar. Below $x\in E_{ij}$ has ambient norm one, $p=p_i,q=p_j,r=p+q,y=x^2$. We have $\|px-x/2\|,\|qx-x/2\|\le s$. Equation (2) at $r$ gives $\|[L_r,L_x]\|\le36t+32s$, hence $\|ry-y\|\le70s$. At $p$, taking the half-sum of $J(p+x),J(p-x)$ minus $J(p)$ bounds the quadratic coefficient $[T,L_y]+2[L_x,L_{px}]$ by $35h$. Replacing $px$ by $x/2$ costs $16s$. Evaluation at $p$ yields $\|(T^2-T)y\|\le 2(35h+16s)+4d\le110s$. Thus $\|Ty-Q_i y\|\le 230s$, by $T-g(T)=2(T-T^2)$; the polynomial comparison costs at most $8\cdot10^6t$. The same holds at $q$.

Write $Q_i y=ap,Q_j y=cq$. Since $\|p\|,\|q\|\ge1-d$ and $\|Ty\|\le 2(1+h)$, both coefficients have modulus at most 4. In particular
$$
 \|y-ap-cq\|\le 530s .
$$
Write $v=ap+cq$. In $[L_x,L_y]p$ replace $y$ by $v$ at cost at most $8\|p\|530s$. Now $vp$ is within $8d$ of $ap$, and $vx$ within $8s$ of $(a+c)x/2$. Consequently $x(vp)$ is within $16d+4s$ of $ax/2$, and $v(xp)$ within $2\|v\|s+4s$ of $(a+c)x/4$. Since $\|[L_x,L_y]p\|\le2h$, this gives $|a-c|\le 4\cdot10^4s$. Therefore $\|y-ar\|\le10^5s$ and $\big||a|-1\big|\le 2\cdot10^5s$ by the square bounds and $1-d\le\|r\|\le1+d$. If $a<0$, take $z=\sqrt{-a}\,r$. Then $\|y+z^2\|\le10^5s+4d$; the square-sum axiom implies $1-h\le10^5s+4d+h(1+4\|r\|^2)$, impossible. The coefficient $a$ is a quadratic form in $x$, by linear extraction on $Q_i A$. By homogeneity it defines a positive definite inner product norm $|x|=\sqrt{a(x)}$ on this edge. With $l=10^6s$ we have
$$
 \big||x|^2-\|x\|^2\big|\le l\|x\|^2,\qquad
 \|x^2-\|x\|^2(p_i+p_j)\|\le l\|x\|^2 .               \tag{4}
$$
This holds for the actual dictionary range. A zero range forces $\|4T_iT_j\|\le10^{25}t$ by (3). A nonzero range contains a unit witness to (4).

**Triangles.** For ambient unit $x\in E_{ij},y\in E_{jk}$ put $z=xy$, and $B(x,y)=2H_{ik}z$ using the fixed ordering for each unordered edge. By (2) and $\|T_i y\|\le s$, commuting $T_i$ past $L_y$ gives $\|(T_i-1/2)z\|\le54s$. The same holds at $k$. Hence $\|F_{ik}z-z\|\le4(2+1/2)54s$ in either ordering, and $\|B(x,y)-2xy\|\le1200s$ by (3). This estimate also holds for any other pair of incident edges by relabeling.

The half-difference of $J(x+y),J(x-y)$ minus $J(y)$ bounds $[L_y,L_{x^2}]+2[L_x,L_z]$ by $9h$. Apply to $p_k$. Replacing $x^2$ by $r$ costs $16l$ by (4). Since $rp_k$ has norm at most $d$, $yp_k$ is within $s$ of $y/2$, and $ry$ within $2s$ of $y/2$, the first commutator is within $16l+2d+3s$ of $-y/4$. The second, with its factor two, is within $216s+8s$ of $xz$, since $p_k z\simeq z/2$ with the above $54s$ error and $\|p_kx\|\le s$. Thus $\|4x(xy)-y\|\le100l$. Applying the estimate for $B-2(\cdot)$ twice costs at most $1200s(5+4)$, since the first $B$ has norm at most 5. We get
$$
 \|B(x,B(x,y))-y\|\le200l .                           \tag{5}
$$
Fix a unit $x$; (5) gives a bounded-below map from the second edge to the third, and in the reverse direction as well. This proves transitivity, and equality of dimensions around each triangle by finite dimensionality. For unit $x,y$, $B(x,y)\ne0$, hence the bilinear product of the three equal-dimensional spaces has no zero divisors. No dimension bound on the inputs was used.

For common dimension $n$, fix a basis $x_1,\ldots,x_n$ on the first edge, and identify the third with the second using the inverse of $B(x_1,\cdot)$. For every unit $v$ in the second edge the images of $B(x_j,v)$ are independent, with first image $v$. Orthogonal projection of the last $n-1$ to $v^\perp$ gives $n-1$ everywhere independent continuous tangent fields. Adams' Theorem 1.1 therefore gives $n\le\rho(n)$; writing $n=(2u+1)2^{4a+b}$, $0\le b\le3$, one has $\rho(n)=8a+2^b$. For $a\ge1$ this is strictly less than $2^{4a+b}$, by induction from $a=1$. This leaves $1,2,4,8$. The exact topological theorem here acts directly on a finite-stage bilinear map, with no stability constant. [Adams, *Vector Fields on Spheres*, Theorem 1.1](https://www.math.ens.psl.eu/~benoist/refs/Adams.pdf)

## 3. Triangle coordinates and exclusion of dimension eight on four vertices [proved here]

The following calculation adapts the tensor argument in the exploratory t2-coord-rigidity to the dictionary spaces. We include the estimates so that no assertion from that draft is an input. Use the Euclidean norms from (4). In these norms $\|B\|\le5$ (the ambient bound is actually $2(1+h)+1200s$). Homogeneity in (5), followed by changing $\|x\|^2$ to $|x|^2$, gives
$$
 |B(x,B(x,y))-|x|^2 y|\le 1000l\, |x|^2 |y|.
$$
For unit $x,y$ put $w=B(x,y)$. Then $B(w,y)$ and $B(w,x)$ differ from $x,y$ by at most $1000l$. Apply the displayed estimate with $w,y$ and replace $B(w,y)$ by $x$ in its left side. This gives
$$
 \big||B(x,y)|^2-1\big|\le (25+25+1)1000l\le u,\qquad u=10^5l .
$$
Thus all unit multipliers and their inverses have norm at most two.

**Correcting the tensor.** Denote the three Euclidean spaces by $U,V,Z$, in the order $12,23,13$. In an orthonormal basis of $U$ write $B(a,v)=\sum a_j A_jv$. Identify $Z$ isometrically with $V$ by the inverse polar factor of $A_1$. We have $\|A_1-I\|\le u$, $\|A_j^*A_j-I\|\le u$. Testing $(e_i\pm e_j)/\sqrt2$ gives $\|A_i^*A_j+A_j^*A_i\|\le2u$. At $i=1$ this gives $\|A_j+A_j^*\|\le6u$ for $j>1$. Thus for distinct $i,j>1$, $\|A_iA_j+A_jA_i\|\le26u$.

Replace $A_1$ by $I$. Inductively replace $A_j$ by a skew orthogonal $J_j$ anticommuting with the earlier $J_i$ ($2\le i<j$), at cost at most $100^ju$. To verify the induction, let $d'=100^{j-1}u$. Take the skew part and apply all maps $X\mapsto (X+J_iXJ_i)/2$. They are commuting contractions, also commuting with taking the skew part, and impose anticommutation with $J_i$. The total displacement is bounded by the sum of residuals at $A_j$ by telescoping. This is at most $3u+(j-2)(26u+4d')/2<14d'$ since $j\le8$. The resulting $S$ has singular values within $14d'+u<1/2$ of one. Its polar factor $J_j$ is skew and retains all anticommutations since $S^*S=-S^2$ commutes with the earlier $J_i$. Polar correction costs at most $14d'+u$, as required. The resulting tensor $m$ satisfies $|m(a,v)|=|a||v|$ by expanding $(a_1I+\sum_{j>1}a_jJ_j)^*(a_1I+\sum_{j>1}a_jJ_j)$. Its distance to $B$ is at most $\lambda=10^{18}u$ by Cauchy–Schwarz.

For unit $a_0,v_0$, the maps $R(a)=m(a,v_0)$ and $L(v)=m(a_0,v)$ are onto isometries. On $Z$ the multiplication $m(R^{-1}z,L^{-1}w)$ has unit $m(a_0,v_0)$ and multiplicative Euclidean norm. For its left multiplier $D_z$, polarizing $D_z^*D_z=|z|^2I$ against the unit gives $D_z+D_z^*=2\langle z,1\rangle I$. Thus $D_z^2-2\langle z,1\rangle D_z+|z|^2 I=0$. Evaluating at the unit gives the same quadratic equation for $z$ and hence $D_z^2=D_{z^2}$. The identical argument for right multipliers gives right alternativity. For nonzero $z$, its quadratic equation gives the two-sided inverse $(2\langle z,1\rangle 1-z)/|z|^2$. HOS Theorem 2.2.6 applies to this quadratic alternative real division algebra. Its isomorphism to $K=\mathbb R,\mathbb C,\mathbb H,\mathbb O$ preserves the norm since the constant in the monic quadratic equation of a nonscalar is unique, and $1$ has norm one. Composing with $R,L$ gives Euclidean coordinates on the three edges with forward $B$ within $\lambda$ of $ab$. For unit $a$, the reverse multiplier is within $2000l$ of the inverse forward multiplier by (5) in Euclidean norms. The latter is within $2\lambda$ of multiplication by $\bar a$ on the left, by the inverse difference formula. Likewise the other reverse product is within $3\lambda$ of right multiplication by $\bar b$ (increase $2000l$ into the slack). These are precisely the three ordered-edge products of doubled Hermitian matrix multiplication, with the upper-triangular orientation $12,23,13$.

**The fourth vertex.** Let $a,b,c$ be successive edge vectors on $12,23,34$. In Euclidean norms,
$$
 |B(B(a,b),c)-B(a,B(b,c))|\le \lambda |a||b||c|.       \tag{6}
$$
Here are the commutator estimates. Use ambient contractions first, $r=p_1+p_2$, $T=L_r$. Section 1 gives $\|Ta-a\|\le2s,\ \|Tc\|\le s$ (use the blocks $r,3,4$ for the second). Equation (2) bounds $\|[T,L_a]\|,\|[T,L_c]\|$ by $70s$. Commuting $T$ in $T(ac)$ first past $L_a$ and then past $L_c$ bounds $\|ac\|\le150s$. The fully polarized $J$ gives
$$
 \|[L_r,L_{ac}]+[L_a,L_{rc}]+[L_c,L_{ra}]\|\le100h .
$$
Sum $J(\pm r\pm a\pm c)$ against the product of the three signs and divide by 16. Using $\|L_z\|\le2\|z\|$ and the three preceding residuals yields $\|[L_c,L_a]\|\le3000s$. Replacing each nested $B$ by its nested ambient product times four costs at most $1200s(5+4)$ on ambient contractions as in (5). The difference of the two remaining terms is $4[L_c,L_a]b$. Converting all norms via (4) costs less than a factor two. These estimates imply (6).

In the coordinates already fixed on triangle $123$, denote the multipliers by $a$ from $23$ to $13$ and $24$ to $14$ by $A_a,D_a$. Denote the multipliers by $c$ from $13$ to $14$ and $23$ to $24$ by $M_c,N_c$. For unit entries, all four maps and their inverses have norm at most two. By (6), $\|M_cA_a-D_aN_c\|\le\lambda$. Fix a unit $c_0$ and use a subscript $0$ for its maps. Put $M'=M_0^{-1}M_c,\ N'=N_0^{-1}N_c,\ D'=M_0^{-1}D_aN_0$. Then $\|D'-A_a\|\le2\lambda$ and $\|M'A_a-A_aN'\|\le10\lambda$. Replacing $A_a$ by the exact $K$-multiplier $L_a$ costs at most $8\lambda$. At $a=1$ we get $\|M'-N'\|\le18\lambda$, hence $\|[N',L_a]\|\le36\lambda$. Evaluating at 1 gives $\|N'-R_v\|\le36\lambda$ for $v=N'1$. Therefore $\|[R_v,L_a]\|\le108\lambda$. The linear map $c\mapsto N_0^{-1}N_c1$ has lower norm at least $1/4$ on the sphere and equal source and target dimensions. This bounds every unit associator in $K$ by $432\lambda$. In Cayley–Dickson coordinates $(a,b)(c,d)=(ac-\bar d b,da+b\bar c)$ the quaternion units $i,j$ and doubling unit $\ell$ satisfy $(ij)\ell-i(j\ell)=2k\ell$. Since $432\lambda<1$, dimension eight is excluded. Applying these triangle and quadruple conclusions to overlapping edges gives the finite-stage classification of link dimensions uniformly over component size. The exact two-vertex examples in links Step 8 require no transfer.

## 4. A norm test, maximality, and merging [proved here]

**Norm test.** Let $w:J\to C$ preserve the unit, with dictionary product error $\beta$, target defect $v\le1/4$, and $\|w(f)\|\ge c>0$ for every nonzero spectral projection of the source elements under consideration. For finite-dimensional exact JB $J$,
$$
 \|w\|\le\sqrt{(1+v+\beta)/(1-v)},\qquad
 \inf_{\|x\|=1}\|w(x)\|\ge(1-\beta/c)/(1+v).           \tag{7}
$$
Indeed, the one-generated unital source algebra with inherited norm is a finite real supremum algebra by HOS 3.2.4. Every contraction is a convex combination of sign vectors there. For each sign $z$, $z^2=1$ and $(1-v)\|w(z)\|^2\le \|w(1)\|+\beta$. For a unit $x$ take a spectral atom $f$ for an eigenvalue $\mu=\pm1$; $xf=\mu f$ gives $(1+v)\|w(x)\|\|w(f)\|\ge\|w(f)\|-\beta$. The same lower proof uses any norm-one projection with $xf=\pm f$. In particular a rough lower bound for $w$ suffices for (7).

**Stage 1.** Suppose a singleton corner is nonscalar. By t2-idempotent, split its unit $p=u+u'$ in its exact-unit corner into nonzero orthogonal idempotents, both of norm between $1/2$ and 2. Put $w(a,b)=v_0(a)+(b-a_i)u$ where $v_0$ denotes the diagonal inclusion. Then $w$ is unital. In ambient product $\|u^2-u\|\le4t$. For $T=L_p$ the grid rule gives $\|Tu-u\|\le2s$. For $\|a\|_\infty\le1$ let $z=v_0(a-a_i e_i)$, so $\|z\|\le2,\ \|Tz\|\le d$. Compute $T(zu)$ both ways by (2). In the expression $L_z Tu+[T,L_z]u$ it differs from $zu$ by at most $8s+2(72t+16d)$. In the expression $L_u Tz+[T,L_u]z$ it has norm at most $4d+2(72t+32s)$. Thus $\|v_0(a)u-a_i u\|\le500s$. Expanding $w(a,b)w(a',b')$ as a quadratic polynomial in $b-a_i,b'-a'_i$ gives product error at most $d+4(500s)+16t\le2100s$. All coordinate atoms have norm at least $1/2$ (they are the unsplit atoms, $u,u'$). The sign test and the lower test of (7) on a maximizing coordinate give dictionary error at most $10^4s$. For $10^4s<\tau$ this contradicts maximality. C-reset at the largest eligible size remains the accepted effective input. The splitting step has no dependence on that size.

**Assembly.** For disjoint unions of components write $P=Q_{S\cup T}$. For $a\in B_S,b\in B_T$ of norm at most one, the grid rule gives $\|T_S a-a\|,\|T_S b\|\le s$. Applying (2) with $a$ and $b$ and computing $T_S(ab)$ both ways, as above, gives $\|ab\|\le 2(36t+16s)+4s\le110s$. Also $\|Pa-a\|,\|Pb-b\|,\|Q_S b\|,\|Q_Ta\|\le s$. For the given $t$-isomorphisms $u,v$, put $G(x,y)=u(x)+v(y)$ and $w=PG$. On the maximum unit ball $\|G\|\le4,\ \|w-G\|\le4s,\ \|w\|\le5$. In ambient multiplication the two unmixed errors for $G$ are each at most $t+4t$, by its source errors and corner-product comparison. The two mixed errors are each at most $440s$. Thus the dictionary product error of $w$ for the enlarged corner is at most
$$
 10t+880s+2(4+5)4s+4s+25t<1000s.
$$
The unit is exact by the dictionary. If the maximizing component is $x$, then $\|Q_S w(x,y)-u(x)\|\le320(4s)+2s$ on the unit ball, so $\|w(x,y)\|\ge1/640$ for maximum norm one; use $Q_T$ in the other case. Applying (7) with $c=1/640$ gives dictionary error at most $10^6s$. Section 1 adds dimensions exactly since all cross links vanish. Thus $10^6s<\tau$ suffices for the asserted bijection. Each binary merge has this same tolerance.

## 5. Initial blocks and the rank-one cut [proved here]

**Two vertices.** Put $C=B_{\{i,j\}}$ and $P=Q_{\{i,j\}}$. Use $p=Pp_i$ in the accepted t2-rank2, which allows an approximate idempotent. This choice avoids the arbitrary idempotent whose two extreme spectral ranks are tested in the accepted blocks proof. For any $i\in S$, $\|Q_S p_i-p_i\|\le s$ because $\|T_Sp_i-p_i\|\le d$, $g(1)=1$, and $\|Q_S-g(T_S)\|\le4\cdot10^6t$. In particular $p$ and its complement $p'=Pp_j$ are within $s$ of their namesakes. The corner product comparison gives $\|p^2-p\|_C\le30s$: changing the multiplication costs $9t$, changing its two inputs back to $p_i$ costs at most $10s$, and $\|p_i^2-p_i\|\le d$. The same holds for $p'$. The *notation* $\|p^2-p\|_C$ here uses the product of $C$ and the inherited norm.

On vectors in $C$, multiplication by $p$ in $C$ differs from $T_i$ by at most $3t+2s$. Applying the polynomial $g$ costs at most $20(3t+2s)$ on that subspace: compare the second powers by inserting $T_i L_p^C$ and use $\|L_p^C\|\le4$. The one-projection of $L_p^C$ is within $4\cdot10^6(31s)$ of $g(L_p^C)$ by the three spectral estimates of t2-peirce (factor $g(z)-g(a)$ at each spectral center; here $\|L_p^C\|\le 3$). Thus its difference from $Q_i|_C$, as maps into the ambient space, has norm less than $10^9s<1$. This forces rank at most one by injectivity of $Q_i$ on that spectral range. It has rank at least one: $Q_i p$ is within $320s$ of $p_i$, and $\|p\|\le 2$ (use $\|p_i\|\le1+d$). Apply the same proof at $p'$. Since $L_{p'}^C=I_C-L_p^C$, the one-projection there is the zero-cluster projection at $p$. Both ranks are one. Now t2-rank2 gives an error at most $130000(31s)$ for the spin isomorphism; its parameter is $1+\dim E_{ij}$ by Section 1. This proves recognition with $5\cdot10^6s<\tau$. The threshold applies to arbitrary link dimension. A scalar component uses its exact unit and has error at most $Dh$.

**Three vertices.** Use the three coordinate isometries of Section 3 on $12,23,13$. Map a Hermitian matrix $X\in H_3(K)$ to the sum $G(X)$ of its three real diagonal entries times $p_i$ and its three upper entries in their edge spaces via the inverse isometries. Set $w=Q_{123}G$. It preserves the unit. Each of the six source components of a contraction has norm at most 4: a diagonal component is obtained by $2L_{e_i}^2-L_{e_i}$, an edge component by $4L_{e_i}L_{e_j}$. These identities follow immediately by multiplying a Hermitian matrix by a real diagonal unit; the norm on a pure edge is the coefficient length by squaring. Each target component has norm at most twice its source norm by (4) and $\|p_i\|\le2$. Thus $\|G\|\le48,\ \|w-G\|\le48s$ by the grid rule on blocks $1,2,3$.

Check the multiplication table in ambient norm for components of source norm one. Two diagonal components have error at most $d$. A diagonal and an edge have error at most $2s$ by the grid rule (the required eigenvalue is $0$ or $1/2$). On the same edge the model product is $\langle x,y\rangle(p_i+p_j)$. The square comparison with the *quadratic coefficient* in Section 2 is $\|z^2-|z|^2(p_i+p_j)\|\le10^5s\|z\|^2$. Polarizing at $x+y,x-y$ and using (4) and the Euclidean parallelogram law costs at most $2\cdot10^5s$ on the Euclidean unit balls. Finally for two different edges, their doubled product differs by at most $1200s\|x\|\|y\|$ from $B(x,y)$, and Section 3 identifies $B$ with the required forward or reverse coefficient product within $3\lambda$ in Euclidean norm. This gives ambient error at most $10\lambda$ in every entry of the table. Summing at most $36$ pairs, each with component norms at most $4$, bounds the ambient bilinear defect of $G$ by $5760\lambda$. For $w$ in the corner product, changing the inputs costs at most $2(48+49)48s$, changing the output costs $48s$, and changing the product costs $49^2t$. Its defect is at most $10^4\lambda$.

For a unit source vector one component has norm at least $1/6$. The corresponding $Q_i$ or $H_{ij}$, of norm at most 320, applied to $G(X)$ recovers its target component within $48s$. Indeed its symbol and the other five support symbols are disjoint, and the recovered component is fixed by its own projection. Applying it to $w(X)$ costs at most another $320\cdot48s$. Each component map has lower norm at least $1/2$, so $\|w(X)\|\ge 1/5000$. Equation (7) now gives a dictionary error at most $10^8\lambda$. Section 1 gives equality of source and target dimensions $3+3\dim_\mathbb R K$. Thus $10^8\lambda<\tau$ gives precisely the required triple isomorphism, with all constants independent of the ambient dimension. This replaces the second, bounded-dimensional compactness argument as well as identifying which exact model occurs.

**Old anchor for the column.** Assume the old isomorphism $\alpha:H_m(K)\to B_S$ has reset error at most $t$. Dimension counting as in blocks Step 2 and the quartet conclusion already force the classical $K$ when another vertex is available. Put $b=Q_Sp_i$, $a=\alpha^{-1}b$. As in the preceding two-vertex proof $\|b-p_i\|\le s$, its corner square error is at most $30s$, and $\|a\|\le3$. Hence $\|a^2-a\|\le (30s+9t)/(1-t)\le 40s$. For each spectral value $\mu$ of $a$, $\min(|\mu|,|\mu-1|)\le2|\mu(\mu-1)|$. The cut $c=1_{[1/2,\infty)}(a)$ satisfies $\|c-a\|\le80s$ in operator norm. It is nonzero since $\|\alpha a\|\ge1-d-s$ and $\|\alpha\|\le1+t$. Working on the old source, put $M=L_c$. Its norm is at most one. For each contraction $x$,
$$
 \|\alpha Mx - T_i\alpha x\| \le
 (1+t)80s+3t+3(1+t)t+2(1+t)s \le 200s.
$$
The terms replace $c$ by $a$, move $\alpha$ through the old product, compare the corner and ambient product, and replace $b$ by $p_i$. A second multiplication costs at most $600s$ in comparing $\alpha M^2$ with $T_i^2\alpha$. Thus $\|\alpha g(M)-Q_i\alpha\|\le 2000s$. The exact $g(M)$ is matrix compression by $c$ (expand $2L_c^2-L_c$), and $Q_i$ has rank one. On the compression range $\alpha$ has lower norm $1-t$, so $Q_i\alpha$ is injective there. Compression by a rank-$r$ projection fixes at least $r$ independent diagonal units. Therefore $c$ has rank one. This works for every anchor and all $m$.

## 6. The whole-column test

**[Input, already effective]** The map in blocks Step 4 is completely explicit. With $x$ the old compression, $a,z$ the two old coefficient matrices, $s'_{12}$ the old real anchor and $t_{ij}$ the chosen unit link, it is
$$
 Q_{S+j}\left(\alpha(x)+\mu p_j+2\alpha(z)t_{ij}
             +4\alpha(s'_{12})(\alpha(a)t_{ij})\right).
$$
Explicitly, write the source column as $Z_b+Z_p$, where $Z_p$ uses just the first old row and its adjoint. For the real symmetric first-to-last unit $t^\prime$ and first-to-second unit $s^\prime$, put $z=Z_b\diamond t^\prime$ and $a=(Z_p\diamond s^\prime)\diamond t^\prime$, with $X\diamond Y=2(X\circ Y)$ in the source. The bound $320(2+2+16+256)<10^5$, and exact preservation of the unit, use only product bounds. Neither needs a compactness argument.

**[Hard for direct coordinate estimates]** The estimate needed is a bound for the bilinear defect of this particular map on the whole operator-norm unit ball. An arbitrary good bijection from a model of a small target corner does not automatically agree with the given $\alpha$ and the specified $t_{ij}$. Blocks Step 3 uses HOS 2.8.10–19 to arrange **both** agreements. The rank-three construction above chooses its three edge isometries separately. It supplies no anchored extension in ranks four through eleven. In particular it cannot simply be substituted for $\gamma_g$ in blocks Step 4.

**[Sketch]** For two column inputs the right span of their coefficient vectors, two anchors and one spare vector has rank at most five. For an old Hermitian $x$ acting on a column, adjoin the image under $x$ of that span, giving rank at most ten. In the exact source the remaining old compression annihilates the column. To transfer this argument quantitatively one needs (i) estimates for corners of the *moving* projections $\alpha(g')$ and for their orthogonal complements, (ii) an anchored comparison on those bounded-rank sources with errors uniform over all unit anchors, and (iii) a bound on the product of the discarded old part with the reconstructed target column. These ranks concern supports on the source side. A bound on the dimension of the entire ambient target, or a decomposition of $m$ columns with an error on each, does not follow. One route to (ii) is a quantitative version of the star-unit reconstruction in HOS 2.8.10–19. Section 7 obtains the anchored estimate by a rational certificate search.

**[Proved here, conditional norm test]** Once the product defect $\beta$ of the displayed formula is bounded, its nearly isometric conclusion needs no additional compactness. Write $w$ for the formula and $C$ for its target, of defect $v\le t$. Take a fixed old rank-one projection $f_0$. On the old space $w=Q_{S+j}\alpha$, hence $\|w(f_0)\|\ge1-t-2s$ by the grid rule. For $\beta+v\le10^{-3}$, the sign part of (7), independent of any lower bound, gives $\|w\|\le2$. For any rank-one $f$ there is a Hermitian unitary symmetry $z$ with $zf z=f_0$ (choose unit spanning vectors with real nonnegative inner product by changing phase, and use reflection in their difference, or the identity if they coincide). This works over each classical $K$. Write $\circ$ for target multiplication in the next estimate. In the source $f_0=2z(zf)-f$, with Jordan products in this expression. Therefore
$$
 \|w(f_0)-[2w(z)\circ(w(z)\circ w(f))-w(f)]\|
 \le 2\beta+2(1+v)\|w(z)\|\beta\le7\beta .
$$
It follows that $\|w(f)\|\ge(1-t-2s-7\beta)/(1+8(1+v)^2)\ge1/12$. Every source contraction of norm one has a maximizing rank-one eigenprojection, so (7) gives dictionary error at most $16(\beta+t)$. With $16(\beta+t)<\tau$ dimension equality from Section 1 makes the map onto, as in blocks QED. This removes the separate successive-squares/infimum transfer in blocks Step 6. It remains at this point to estimate multiplicativity.

### Quantitative reduction to the bounded-rank anchored product test [proved here]

The discarded old part in Step 5 can in fact be estimated without constructing a new corner. The following supplies (iii) above and specifies exactly which tests are left. Write $q=p_j$, $p=p_i$ and $t_0=t_{ij}$. Let $g'$ be an old source projection containing the anchor lines and the coefficient vector(s) of one or two columns, and write $d_g=\alpha(g')+q$. All projections used here are ordinary Hermitian source projections. We need only the ambient multipliers at $d_g$, at $r=p+q$, and at $p_S+q$.

For arbitrary disjoint sets the binary cross estimate of Section 4, $\|xy\|\le110s\|x\|\|y\|$ on their one-corners, holds even when there are links; the proof used only their disjoint support symbols. In particular every $\alpha(y)$ times $q$ costs at most $440s\|y\|$. On the old source unit ball,
$$
 \|\alpha(x)\alpha(y)-\alpha(xy)\|\le t+4t=5t.
$$
This compares directly to the ambient product. Put $c$ equal to the old rank-one cut. The cut estimate gives $\|\alpha(c)-p\|\le 170s$. Let $k=\alpha(g'-c)$, so $\|k\|\le2$, $\|pk\|\le 4(170s)+5t$ since $c(g'-c)=0$. Thus $\|rk\|\le1200s$. We have $\|rt_0-t_0\|\le2s$. Commuting $T_r$ past the two multipliers using (2) bounds $\|kt_0\|\le 3\cdot10^4s$: the two errors from commutators are bounded by $(72t+16\cdot1200s)$ and $2(36t+32s)$, and the two residual terms by $8s+2400s$. Consequently
$$
 \|d_g t_0-t_0\|\le4\cdot10^4s .
$$
Here $\alpha(c)+q$ differs from $r$ by at most $170s$. Also $\|d_g^2-d_g\|\le 1000s$ using the two preceding product estimates and $\|q^2-q\|\le d$. For old $y=g'yg'$ of norm at most one, $\|(L_{d_g}-I)\alpha(y)\|\le 500s$ by the same estimates. If instead $g'y=yg'=0$, then $\|L_{d_g}\alpha(y)\|\le500s$.

For clarity, the following crude arithmetic bound handles the products in the column formula. For $\|d_0\|\le4$, $\|d_0^2-d_0\|\le1000s$ let $T=L_{d_0}$. The half-difference proof of (1) on unit $z$ costs at most $126h+8(1000s)$, and replacing $Tz$ by $az$ for $a=0,1$ costs at most $64\|Tz-az\|$. Thus
$$
 \|[T,L_z]\|\le10^4s\|z\|+64\|Tz-az\|.
$$
If two inputs have norms at most $N\ge1$ and one-eigenvalue residuals at most $E$, their doubled product has residual at most $2(10^4s N^2+66NE)$ by commuting $T$ past the first multiplier. In the unprojected formula for a pure unit column the three old inputs $\alpha(z),\alpha(a),\alpha(s')$ have norms at most $8$ and lie in the image of the $g'$ compression (the source doubled products only move between the anchors, the new line and the given column). Their residuals at $d_g$ are at most $2000s$. The other input $t_0$ has residual $4\cdot10^4s$. At $p_S+q$ all four inputs satisfy the same bounds: on old inputs use the grid's one- and zero-symbol estimates, and on $t_0$ use the three blocks $i,S-i,j$. The norms of operands in the formula are at most 64 including intermediate products (the inner doubled product costs at most $4\cdot8$). Applying the residual bound twice with $N=64$, starting at $4\cdot10^4s$, and adding the two summands gives at most $10^{14}s$ at either multiplier. The unprojected column $Z_*$ has norm at most $10^3$ by the product bounds.

Since $Q_{S+j}$ differs by at most $4\cdot10^6t$ from $g(L_{p_S+q})$, and $g(z)-1=(2z+1)(z-1)$, the actual $w(Z)$ differs from $Z_*$ by at most $10^{15}s$. Thus $w(Z)$ has one-eigenvalue residual at $d_g$ at most $10^{16}s$. Also $\|w(Z)\|\le 10^3+1$. For a unit old $y$ with $g'y=yg'=0$, compute $T(\alpha(y)w(Z))$ in both orders using the last commutator bound with $T=L_{d_g}$. The difference gives
$$
 \|\alpha(y)w(Z)\|
 \le(2\|\alpha(y)\|+64\|\alpha(y)\|)10^{16}s
  +(2+64)\|w(Z)\|500s+2\cdot10^4s\|\alpha(y)\|\|w(Z)\|
 < 2\cdot10^{18}s .
$$
The old input actually maps to $Q_{S+j}\alpha(y)$ within $2s$ of $\alpha(y)$, and the enlarged corner product costs at most $t\|w(y)\|\|w(Z)\|$ more. Thus the corner product has norm at most $3\cdot10^{18}s$.

For a general old contraction $x$ put $f'$ equal to the projection onto $\operatorname{ran}g'+x\operatorname{ran}g'$. Then $x-f'xf'$ has norm at most two and is supported orthogonally to $g'$. Its source product with $Z$ is exactly zero and the preceding bound pays at most $6\cdot10^{18}s$ for the discarded target product. Thus it suffices to test the **given formula**, with its original target, on products of inputs from compressions of old rank $3$ through $10$ plus the new line. For two old inputs anywhere, the product defect is at most $100s$ by the estimate $5t$ above, $\|(I-Q_{S+j})\alpha\|\le2s$ and the enlarged corner comparison. An old input and the last diagonal have defect at most $10^3s$ by the binary cross estimate and $Q_{S+j}q=q+O(s)$ with error at most $2s$ by the grid rule. Two last diagonals or a last diagonal and a column already fit one of the bounded-rank tests. Bilinearity applied to old part, last diagonal and column (each contractive in the source) adds at most nine such errors. In particular, if the anchored tests have defect $\beta_{\rm loc}$ on the unit balls, the full defect is at most $9\beta_{\rm loc}+10^{20}s$. Section 7 bounds $\beta_{\rm loc}$ with the prescribed $\alpha,t_{ij}$ and varying ambient target.

## 7. A terminating algorithm for the remaining column constant [proved here, unevaluated]

The distinction between algebraic and normed targets matters for effectivity. The anchored **product** test follows from identities valid in arbitrary real Jordan algebras. This permits rational certificate search. A compactness theorem for approximate finite-dimensional normed algebras alone would not justify that search.

**Finite presentations.** For $3\le n\le10$ and $K=\mathbb R,\mathbb C,\mathbb H$, use the usual rational multiplication and conjugation tables of the real coordinate basis of $K$. Write $\mathcal B_n$ for the basis of $H_n(K)$ consisting of diagonal units and upper single-entry Hermitians with a coordinate basis element in the indicated position. Use formal letters $u_b$ for $b\in\mathcal B_n$, and $q,T$ for the last diagonal and the unit link. Extend $u$ rational-linearly on rational matrices. Put $e_i=u_{e_{ii}}$, $g=\sum_{i=1}^n e_i$. Work in the free **commutative, nonassociative** rational algebra, initially without a unit. The finite relators are
$$
 u_bu_{b'}-u_{b\circ b'},\quad qu_b,\quad q^2-q,\quad
 T^2-e_1-q,\quad e_1T-T/2,\quad qT-T/2,\quad (g+q)T-T.
 \tag{8}
$$
In the local test take a basis in the old support with its prescribed two anchors first. Evaluate the letters at $\alpha(b),p_j,t_{ij}$. They have norm at most two. The old product residual is at most $5t$, and $\|q\alpha(b)\|\le440s$. For $T^2-e_1-q$ use (4) and $\|\alpha(c)-p_i\|\le170s$. For the two half-products use the grid bound and the same cut comparison. For the last relator use the $4\cdot10^4s$ estimate at $d_g$ in Section 6, with the old support of this local test as $g'$. Thus every relator has norm at most $10^7s$. This uniform estimate applies to a moving orthonormal basis over each classical $K$.

Let $G_n(X)$ be the *unprojected* column formula on this presentation, with $u$ applied to its old matrices and $q,T$ in their designated positions. Its coefficients are rational on $\mathcal B_{n+1}$, since both anchors have real unit entries. The finitely many test polynomials are
$$
 W_{bb'}=G_n(b)G_n(b')-G_n(b\circ b')\qquad (b,b'\in\mathcal B_{n+1}).
$$

**Exact algebraic implication.** In any real Jordan algebra in which (8) holds, every $W_{bb'}$ vanishes. To see this, $g+q$ is an idempotent and all the letters belong to its one-eigenspace by (8). This is a Jordan algebra with unit $g+q$ by the ordinary algebraic Peirce rules (HOS 2.6.2–5; one can adjoin a unit to the ambient algebra). If any $e_i$ vanishes, the relation $e_i u_{ij}=u_{ij}/2$ for the real symmetric unit forces $u_{ij}=0$ and its square forces $e_j=0$. All old letters vanish since $g$ acts as their unit. The relations $e_1T=T/2$ and $T^2=e_1+q$ force $T=q=0$ too. If $q=0$, the same argument starts at $qT=T/2$. All test words vanish in these cases.

Otherwise the old diagonal units and $q$ form a nonzero orthogonal frame in this corner. Use as star links the old real $1i$ units and $T$ on the new edge. The two half-eigenvalue relations, the Peirce rules and the square relation in (8) say precisely that $T$ is an admissible star link. The other links are admissible by the old table. HOS 2.8.9–11 coordinatize the corner as $H_{n+1}(L)$ for a possibly larger coefficient algebra $L$, taking these particular units to the standard real units. The image of the old $H_n(K)$ lies in its leading $n$ by $n$ corner. The old map need not be onto that corner. Here is why the prescribed old coefficients nevertheless extend.

On an ordered old edge write the upper coefficient of the image of $a e_{ij}+\bar a e_{ji}$, in the orientation $(i,j)$, as $\phi_{ij}(a)\in L$. This is an edge element because multiplication by the old diagonal units is preserved. The real symmetric units everywhere in the old block are standard: those off the chosen star are twice a product of two star units. The old map intertwines every real old transposition symmetry via its quadratic operator (a polynomial in the product). In the big corner add $q$ to the old transposition symmetry; its quadratic operator agrees on the old one-corner because $q$ annihilates it. In matrix coordinates these real symmetries permute ordered entries with no coefficient change, by HOS 2.8.13–15, or by multiplying real permutation matrices. Consequently all $\phi_{ij}$ are the same map $\phi$. Reversing the ordered edge gives $\phi(\bar a)=\phi(a)^*$. Each real unit gives $\phi(1)=1$. On three distinct old vertices the doubled product on $ij,jk$ gives the entry $ab$ on $ik$, hence $\phi(ab)=\phi(a)\phi(b)$ by HOS (2.89). There are three old vertices even at the initial extension. Diagonals are real, so applying $\phi$ to every entry now defines a Jordan homomorphism on $H_{n+1}(K)$ agreeing with the old map, taking the new diagonal to $q$ and the real $1,n+1$ unit to $T$. The formula $G_n$ equals this homomorphism: on columns off the first row the symmetric anchor takes the last column to the first old column and back by two doubled products; the first-row coefficient returns by the four moves $1\text{-last},2\text{-last},2\text{-}1,2\text{-last},1\text{-last}$. These identities follow by multiplying by the real units in the source, preserving the coefficient and its adjoint in the two ordered positions. Thus $W_{bb'}=0$ as claimed. This implication uses no norm, dimension restriction, positivity, maximality or assertion that a normed map has an inverse.

**Computing a certificate and its cost.** The following algorithm specifies a positive integer $M\ge1$ independent of any tolerance or algebra. It can use exact arithmetic only.

1. For each $(n,K)$ enumerate the relators (8) and every polynomial $j(P,V)=P(P^2V)-P^2(PV)$ with $P,V$ arbitrary rational polynomials in the letters. Enumerate also each of these rows multiplied successively, with indicated parentheses, by any finite list of commutative bracketed monomials. Include the empty list. Dovetail all choices, for instance by increasing total binary encoding length and lexicographic order within a length. Normalize polynomial sums by expanding on sorted unordered binary trees.
2. Keep finite rows in enumeration order and solve by rational Gaussian elimination for each test polynomial as a linear combination of rows, stopping when every test is represented. A row is a finite polynomial, so each finite membership check uses just the union of its monomial supports, including the test. For a deterministic choice use the first independent rows and set free coefficients to zero.
3. For an evaluated word bound its norm recursively by $N(b)=2$ on letters and $N(UV)=2N(U)N(V)$, extending by the coefficient absolute sum on expanded polynomials. Give a primitive row (8) cost $10^7$, and a row $j(P,V)$ cost $N(P)^3N(V)$. On multiplying a row by a monomial $m$, multiply its cost by $2N(m)$. For every certificate take the sum of row costs times absolute rational coefficients. Take $M$ to be the ceiling of the largest of 1 and all these sums for the 24 presentations.

To prove termination, the rational span of all enumerated rows is exactly an ideal: it contains the primitive rows and is closed under multiplication by every monomial, hence every polynomial. Quotient by it. This quotient is a rational Jordan algebra satisfying (8). Its scalar extension to the reals is a real Jordan algebra: polarization of the Jordan identity over the infinite field $\mathbb Q$ gives the multilinear identities, which persist under scalar extension. The natural map of the rational quotient into its real scalar extension is injective (extend any rational vector-space basis). The exact implication just proved therefore kills each test polynomial in the rational quotient. This means membership in the ordinary **algebraic span**, so each certificate uses finitely many rows with rational coefficients. The stipulated finite elimination will find it. This proves termination without a degree bound, and without testing inequalities in an unknown Banach norm. For soundness on the working algebra, the Jordan defect bounds the evaluation of $j(P,V)$ by $hN(P)^3N(V)\le sN(P)^3N(V)$; bilinearity propagates the costs of contextual multiplication exactly as in step 3. Thus
$$
 \|W_{bb'}\|\le Ms.
$$

**Quantitative column bound.** There are at most $11+4\binom{11}2=231$ basis elements in the enlarged local source. Every real coordinate of a classical Hermitian contraction is at most one by testing a matrix entry on unit vectors. Expanding both inputs bounds the local ambient defect of $G_n$ by $231^2 M s$. To pass to the actual formula, the difference between $G_n$ and $w$ on a local contraction is at most $2\cdot10^{15}s$: use the pure column projection estimate in Section 6, the grid estimate on its old input and the estimate on $q$. Both map norms are less than $10^4$ there by the bounds on the three summands. Replacing the two factors, the output and the corner product therefore gives
$$
 \beta_{\rm loc}\le(231^2 M+10^{21})s,\qquad
 \beta_{\rm whole}\le10^{23}(M+1)s .
$$
This is linear in the working defect, uniformly in $m$, with an algorithmically specified coefficient. The norm and bijectivity conclusions now follow from Section 6. The algorithm has no asserted practical running time. The search has not been run. A numerical upper bound for $M$ would require explicit certificates or a bound on their degree and coefficients.

**A computable N2 threshold.** With the accepted universal reset radii and coefficients, put $R=\max(1,R_C,R_B)$, $D=2\cdot10^{11}(1+192R)$, and $\tau=\min(1/4,t_C/2,t_B/2)$. One sufficient choice is
$$
 \boxed{\displaystyle
 \varepsilon_*=\frac{10^{-110}\tau}{20RD(M+1)} .}
$$
Indeed $h=20\varepsilon$ gives $t=RDh\le10^{-110}\tau/(M+1)$. In the preceding estimates $s=10^{50}t$, $l=10^6s$, $u=10^5l$ and $\lambda=10^{18}u$. Then $10^8\lambda<\tau$ and $16(\beta_{\rm whole}+t)<\tau$; these dominate all preliminary tolerances. The binary resets use the same test at every node. In the last change of unit $2(R_Bh+\varepsilon)\le4t<t_B$ and $\varepsilon\le1/8$, so the accepted original-target B-reset applies. This preserves the accepted output coefficient $R_B$. For the universal accepted inputs take $t_C=10^{-320}, R_C=10^{311}, t_B=10^{-4}/K_0^2,R_B=4096K_0$ with $K_0=10^{300003}$. The formula with the terminating algorithm is an effective rational number; an evaluated numerical sufficient exponent for the general column step is still missing.

**N3 scope [input].** In t3-theorem Step 1, $\eta_*$ also takes the minimum with $\eta_1$ and $\delta_1/(485R_B)$ from t3-no-albert. That node uses a separate Effros–Størmer ultraproduct exclusion. Making N2 computable supplies the $\varepsilon_*/485$ term. An effective N3 threshold additionally requires effective Albert-exclusion inputs.
