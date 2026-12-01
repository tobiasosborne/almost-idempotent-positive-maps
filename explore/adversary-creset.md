# Adversary for the commutative reset

**[Open]** No counterexample to plan v2, ⟨1⟩4⟨2⟩5. The estimates below use the real norms and bilinear defect of dictionary v1, allow a proper image, and do not assume an order on the target. “Explored” denotes an argument in this note, pending review.

## A missing dimension and a nearly isometric simplex

**[Explored — failed attack]** Let $P$ be an orthogonal projection of rank less than $n$ on $\mathbb C^n$. Write $D_x=\operatorname{diag}(x)$ and $v(x)=PD_xP|_{P\mathbb C^n}$. Suppose $\|v(e_i)\|\ge1-t$ for every coordinate vector $e_i$, with $0\le t<1$. For the ordinary matrix Jordan product the **uniform square defect is at least $(1-t)^2$**. This remains a lower bound of $(1-t)^2-\gamma$ if the target product changes by at most $\gamma$ in bilinear operator norm.

1. For a uniform random sign vector $s$, $\mathbb E_s D_sPD_s=\operatorname{diag}(P_{ii})$. Each $P_{ii}=\|Pe_i\|^2=\|v(e_i)\|\ge1-t$. Testing on a unit vector in the kernel of $P$ gives $\sup_s\|P-D_sPD_s\|\ge1-t$.
2. In the splitting given by $P$, the commutator of $P$ with the self-adjoint $D_s$ has norm $\|(I-P)D_sP\|$. This is also $\|P-D_sPD_s\|$, by multiplication by $D_s$. Exactly
   $$
   v(1)-v(s)^2=PD_s(I-P)D_sP|_{P\mathbb C^n}.
   $$
   Its norm is the square of the preceding quantity. The perturbation estimate follows from $\|v(s)\|\le1$.
3. In the regular simplex take $P=I-uu^*$, $u=n^{-1/2}(1,\ldots,1)$. Every unit $x$ has some $|x_i|=1$. Testing $v(x)$ on $Pe_i/\|Pe_i\|$ gives $\|v(x)\|\ge1-2/n$, since this vector puts mass $1-1/n$ on coordinate $i$ (take $n\ge2$). Every coordinate-pair defect has norm at most $1/n$, by inserting $uu^*$ between the two diagonal matrix units, then symmetrizing. Yet for even $n$ a balanced sign gives $D_su\perp u$ and square defect exactly one. Even the *average operator* $\mathbb E_s[v(1)-v(s)^2]=P/n$ misses this defect. The hypothesis on the incoming map fails before any question of resetting it arises.

## Exact frames and twisting matrix products

**[Explored — norm distortion bound]** Suppose $w:\ell_\infty^n\to A$ is an injective algebra homomorphism, with any image of the unit and $\varepsilon<1$. Then
$$
 (1+\varepsilon)^{-1}\|x\|_\infty\le\|w(x)\|
 \le(1-\varepsilon)^{-1}\|x\|_\infty.
$$
For the lower bound choose $|x_i|=\|x\|_\infty$, use $w(x)w(e_i)=x_iw(e_i)$, and cancel $\|w(e_i)\|>0$. For the upper bound put $p=w(1)$. The square-norm axiom at $p^2=p$ gives $\|p\|\le(1-\varepsilon)^{-1}$. Every sign $s$ satisfies $w(s)^2=p$, giving the same upper bound for $\|w(s)\|$. The cube is their convex hull. At $\varepsilon\le1/2$ the same map is a $2\varepsilon$-inclusion.

**[Explored — structure-coefficient twists]** On hermitian $m\times m$ matrices with operator norm consider any hermiticity-preserving product of the form
$$
 (X\star Y)_{ij}=\tfrac12\sum_k c_{ikj}(X_{ik}Y_{kj}+Y_{ik}X_{kj}).
$$
Assume the dictionary axioms. The product and square-norm tests at $E_{ii}$ give $1-\varepsilon\le|c_{iii}|\le1+\varepsilon$. The vectors $E_{ii}/c_{iii}$ are hermitian, exact, mutually orthogonal idempotents. Every rank $n\le m$ therefore has a $2\varepsilon$-inclusion for $\varepsilon\le1/2$, regardless of the number or size of the twists on mixed indices. The same argument applies to a direct sum of such frames. An over-rank incoming map $n>m$ would require a separate argument. The compression estimate above addresses that case only for the specified maps and product perturbations.

**[Explored — spin targets]** Keep the spin-factor norm $\|(\lambda,h)\|=|\lambda|+\|h\|_2$ but allow an arbitrary product. Write $|\cdot|_2$ for the Hilbert sum norm on $\mathbb R\oplus H$. Then $|a|_2\le\|a\|\le\sqrt2|a|_2$. For any $t$-inclusion, Rademacher signs give
$$
 n(1-t)^2/2\ \le\ \sum_i|v(e_i)|_2^2
 =\mathbb E_s|v(s)|_2^2\ \le\ (1+t)^2.
$$
Thus $t\le1/10$ implies $n\le2$, even with arbitrary spin dimension. More generally, if $|a|_2\le\|a\|\le D|a|_2$ for a Hilbert norm, then $n\le D^2(1+t)^2/(1-t)^2$. Twisting the product alone cannot hide growing commutative rank in the norm of a single spin factor.

## Multiplication leaking into a complementary summand

**[Explored — failed attack]** Suppose the target norm splits as $A=D\oplus_\infty F$ with $D=\ell_\infty^n$, and the $D$-component of the product of two elements of $D$ is the usual coordinatewise product. The $F$-component $T(x,y)$ may involve every pair of coordinates. Suppose $F$ contains a contraction $f$ such that
$$
 \|\pi_F((0,f)(0,z))-z\|\le\kappa\|z\|\qquad(z\in F).
$$
Then the **full bilinear norm** of $T$ is at most $\varepsilon+\kappa$. In particular the isometric inclusion of $D$ has that dictionary error, regardless of mixed products or $\dim F$.

For contractions $x,y$ with $T(x,y)\ne0$, set $z=T(x,y)/\|T(x,y)\|$. Each of $(x,\pm f)$ and $(y,\pm z)$ is a contraction. Multiply using equal signs, take the $F$-component, and average the two products. Bilinearity cancels both mixed terms. This gives
$$
 \|T(x,y)+\pi_F((0,f)(0,z))\|\le1+\varepsilon,\qquad
 1+\|T(x,y)\|=\|T(x,y)+z\|\le1+\varepsilon+\kappa.
$$
For example a balanced sign $s$ and a unit vector $z_0\in F$ give a coupling $T(x,y)=c\,n^{-2}\langle s,x\rangle\langle s,y\rangle z_0$. Each coordinate-pair leak has norm $c/n^2$ and $T(1,y)=0$, yet the preceding test forces $c\le\varepsilon+\kappa$. This blocks an accumulation mechanism even if it is invisible to the unit test. The max-norm splitting and the condition on $f$ are additional hypotheses. An arbitrary complementary subspace of a matrix Jordan algebra need not have either property.

## A lower bound against every replacement

**[Explored — sharp linear example]** Fix $m>n$, $0<\varepsilon\le1/4$. Equip $\mathbb R^m$ with coordinatewise product, its usual unit, and norm $(1+\varepsilon)\|\cdot\|_\infty$. This is a norm-only $\varepsilon$-JB-algebra: the product and square ratios are $1/(1+\varepsilon)$, square monotonicity is exact, and the unit has norm $1+\varepsilon$. Among all possibly non-unital inclusions of $\ell_\infty^n$, the optimal dictionary error is
$$
 \sqrt{1+\varepsilon}-1.
$$

1. Set $c=1+\varepsilon$. Scaling the canonical coordinate injection by $1/\sqrt c$ gives both upper norm distortion and bilinear defect $\sqrt c-1$. Its image is proper.
2. Consider any $\delta$-inclusion with $\delta<\sqrt c-1$ and put $p=w(e_1)$, $b=\|p\|_\infty$. Then $1/2<(1-\delta)/c\le b\le(1+\delta)/c<1$. At an extremal coordinate, $|p_i^2-p_i|\ge b(1-b)$. Since $b(1-b)$ decreases on $[1/2,1]$,
   $$
   \delta\ge c b(1-b)\ge (1+\delta)(\varepsilon-\delta)/c.
   $$
   Thus $\delta^2+2\delta\ge\varepsilon$, contradicting the choice of $\delta$. This applies to every linear replacement and every $n$. Sending $\varepsilon$ to zero while $n$ grows forces $R\ge1/2$, but yields no divergent ratio.

## Fixed rank via one generator

**[Explored — rank-dependent restriction]** For each $n$ there are explicit $t_n>0$ and $R_n<\infty$ such that a $t_n$-inclusion $\ell_\infty^n\to A$ gives an $R_n\varepsilon$-inclusion. Both constants are independent of $\dim A$. A unital input permits a unital output. The proof uses polynomials in a single element of the whole algebra. It never takes a corner.

**⟨1⟩1. A finite polynomial calculus.** Assume $\varepsilon\le1/2$. Form the algebraic unitization $\mathbb R1\oplus A$ with sum norm and the usual product extending that of $A$; the distinguished approximate unit of $A$ plays no role here. Its product bound is at most $2$. Its Jordan defect is still at most $\varepsilon$: the scalar parts drop out of $[L_{x^2},L_x]y$, and the commutator kills $1$. Write $a^0=1$, $a^k=a a^{k-1}$, and $f[a]=\sum f_k a^k$. For $\|a\|\le2$, write $|f|_b=\sum_k |f_k|b^k$. Then
$$
 \|f[a]\|\le |f|_4,\qquad
 \|f[a]g[a]-(fg)[a]\|\le\varepsilon |f|_{80}|g|_{80}.
$$

1. Temporarily double the sum norm, making multiplication contractive and the Jordan defect at most $\varepsilon$. Set $u=a/4$, so $\|u\|\le1$ in the doubled norm. For positive $i,j$ we claim $\|u^iu^j-u^{i+j}\|\le20^{i+j}\varepsilon$. Use induction on $m=i+j$. For $m\le3$ the equality is exact. For $m\ge4$ put $T_j=u^ju^{m-j}$, $b=20^{m-1}$.
2. Polarize the cubic operator $J(x)=[L_{x^2},L_x]$. The coefficient of $t$ in $J(u+tw)$ equals $(J(u+w)-J(u-w))/2-J(w)$ and has norm $\le9\varepsilon$ for $\|w\|\le1$. Apply $[L_{u^2},L_w]+2[L_{uw},L_u]$ to $z=u^{m-k-2}$ with $w=u^k$, $1\le k\le m-3$. Replacing $wz$, $u^2z$, and $(uw)z$ by the corresponding lower powers costs at most $4b\varepsilon$ by induction and contractivity. This yields
   $$
   \|T_2-T_k+2T_{k+1}-2T_1\|\le(9+4b)\varepsilon=:d.
   $$
   Taking $k=1$ gives $\|T_2-T_1\|\le d/3$. The recurrence gives $\|T_{k+1}-T_1\|\le(\|T_k-T_1\|+4d/3)/2$. All these distances are at most $4d/3\le20^m\varepsilon$, and $T_{m-1}=T_1$. This proves the claim. Rescaling and summing termwise gives the displayed bounds; multiplication by a constant is exact.
3. For use below take an expression $E$ in the variable $X$, scalar constants, addition and multiplication, with multiplication parenthesized. Write $\bar E$ for its ordinary scalar polynomial. Define bounds $M(E),D(E)$ as follows. A scalar $c$ has $(M,D)=(\max(1,|c|),0)$ and $X$ has $(80,0)$. For a sum add both bounds. For a product of expressions with bounds $(M_1,D_1),(M_2,D_2)$ take
   $$
   M=2M_1M_2,\qquad D=2D_1M_2+2M_1D_2+M_1M_2.
   $$
   Negative signs are multiplication by $-1$. Then $|\bar E|_{80},\|E(a)\|\le M(E)$ and $\|E(a)-\bar E[a]\|\le D(E)\varepsilon$ by induction using the preceding product estimate. In particular two expressions with the same ordinary polynomial differ by at most the sum of their $D$ bounds times $\varepsilon$. Use left powers for the evaluation of every polynomial in these expressions.

**⟨1⟩2. Encode all coordinates, including the missing support.** Put $\lambda_j=j/n$ for $0\le j\le n$, $P(X)=\prod_{j=0}^n(X-\lambda_j)$, and let $l_j$ be the Lagrange basis at these nodes. Put
$$
 Q=\sum_{j=0}^n l_j/P'(\lambda_j),\qquad g=X-QP,\qquad
 h=P(g)/P^2,\qquad h_{ij}=(l_i l_j-\delta_{ij}l_i)/P
 \quad(1\le i,j\le n).
$$
These are polynomials. Indeed $g(\lambda_j)=\lambda_j$ and $g'(\lambda_j)=0$, giving the double roots required for $h$. Each numerator for $h_{ij}$ vanishes at all nodes. The polynomials $P,g,l_i$ ($i\ge1$ for $l_i$) vanish at zero. Thus their evaluations lie in $A$ when the argument lies in $A$. This is the use of the extra node $\lambda_0$.

**⟨1⟩3. Quantitative iteration.** Define $K$ as the maximum of the following finite list, over all $1\le i,j\le n$ where relevant.

- $4,|P|_4,|l_i|_4,\sum_k k|(l_i)_k|4^{k-1},2|Q|_4,4|h|_4,2|h_{ij}|_4$.
- The sum of the two $D$ bounds in each line below. Brackets mean left-power polynomial evaluation as in ⟨1⟩1. Thus the formulas specify finite expression trees, including for polynomial composition.
  $$
  \begin{array}{ll}
  P[X-Q[X]P[X]], & (P[X]P[X])h[X],\\
  l_i[X]l_j[X]-\delta_{ij}l_i[X], & P[X]h_{ij}[X].
  \end{array}
  $$

Set $t_n=1/(100 n K^3)$, $B=n^2K(4K+1)$ and $R_n=100(1+B)$. If $B\varepsilon\ge1/8$ or $\varepsilon>1/2$, the input itself suffices. Otherwise start at $a_0=v((\lambda_1,\dots,\lambda_n))$. Its norm is at most $1+t_n$. For any polynomial $f$ vanishing at zero,
$$
 \|f[a_0]-v(f((\lambda_i)_{i=1}^n))\|\le |f|_4t_n.
$$
Here $f$ in the domain is applied coordinatewise. For the $k$th power the error is bounded recursively by four times the preceding error plus $t_n$, using the product bound and the input defect. In particular $r_0=\|P[a_0]\|\le Kt_n$.

1. Given $a$ with $\|a\|\le2$ and $r=\|P[a]\|$, set $a'=a-Q[a]P[a]$ in $A$. The first expression identity gives
   $$
   \|a'-a\|\le Kr,\qquad \|P[a']\|\le Kr^2+K\varepsilon.
   $$
   The latter uses $\|(P[a]P[a])h[a]\|\le4r^2|h|_4$. The expression bound only requires $\|a\|\le2$ at the argument before the step.
2. While $r>4K\varepsilon$ we have $r'\le r/2$, since $Kr_0\le1/4$. The sum of all displacements is bounded by $2Kr_0$, keeping every iterate of norm $\le1+t_n+2K^2t_n<2$. For positive $\varepsilon$ the iteration stops with $r\le4K\varepsilon$. For zero $\varepsilon$ use the norm limit, which has $r=0$ by continuity. Call the resulting element $a$.
3. Put $p_i=l_i[a]$. On the ball of radius two the difference of $k$th powers is bounded by $k4^{k-1}$ times the distance, by induction using the product bound. Hence
   $$
   \|p_i-v(e_i)\|\le Kt_n+2K^3t_n\le 3K^3t_n,\qquad
   \|p_ip_j-\delta_{ij}p_i\|\le K\varepsilon+Kr\le K(4K+1)\varepsilon.
   $$
   The last inequality uses the second expression identity.

**⟨1⟩4. Convert to dictionary error.** Define $w(x)=\sum x_i p_i$, $p=w(1)$. Then $\|p_i\|\ge1/2$, $\|w-v\|\le3nK^3t_n\le0.03$, and the bilinear defect of $w$ is at most $\beta=B\varepsilon$. To obtain a linear-error norm bound, apply the square-norm axiom to $p$, then to $w(s)$ for signs $s$. We get
$$
 (1-\varepsilon)\|p\|^2\le\|p\|+\beta,\qquad
 (1-\varepsilon)\|w(s)\|^2\le\|p\|+\beta.
$$
The first implies $\|p\|\le(1+\beta)/(1-\varepsilon)$ (divide by $\|p\|$ if it exceeds one). The second gives the same upper bound for $\|w(s)\|$ since $1+2\beta\le(1+\beta)^2$. By convexity $\|w\|\le1+2(\varepsilon+\beta)$. For $\|x\|_\infty=|x_i|=1$, $\|w(x)p_i-x_ip_i\|\le\beta$ gives $(1+\varepsilon)\|w(x)\|\ge1-2\beta$. These are the required norm inequalities for a non-unital inclusion.

If $v(1)=e$ is prescribed, let $d=e-p$, of norm $\le0.03$. Expanding $d^2$ gives $\|d^2-d\|\le\beta+(\|e\|+2\|p\|)\varepsilon\le\beta+6\varepsilon$ using the approximate-unit axiom, $\|p\|\le\|w-v\|+\|v\|<2$, and $\|e\|\le1+\varepsilon$. Since $\|d^2\|\le2\|d\|^2$, this yields $\|d\|\le2\beta+12\varepsilon$. Replace $w(x)$ by $w(x)+x_1d$. The norm inequalities change by at most $\|d\|$ and the bilinear defect by at most $(4\|w\|+2\|d\|+1)\|d\|$. Using $\|w\|\le1+t_n+0.03<1.04$, this coefficient is below $6$. The resulting errors are bounded by $R_n\varepsilon$.

**[Open — remaining adversarial regime]** The fixed-rank argument requires all spectral labels to be distinguished by one polynomial. On the chosen grid $|P'(0)|^{-1}=n^n/n!$ already diverges. The calculus gives neither a fixed input tolerance nor a uniform output coefficient for growing rank. An unresolved candidate would need a proper approximate frame for which no alternative rank-$n$ frame has linear error. Defects from many coordinates must survive in that alternative-frame lower bound while all sign-pair tests on the original map still pass at the incoming tolerance.
