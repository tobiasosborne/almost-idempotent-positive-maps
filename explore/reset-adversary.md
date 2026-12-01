# Testing the JB error-reset lemma

[CITED] The reset question is in `plan/plan.tex` ⟨1⟩4 ⟨2⟩4. All defects and norms below use `dictionary.tex`, section “Approximate objects.” Kitaev's Lemma 8.2 and Corollary 8.3 in §8 of the local source prove error reduction for approximate associative C*-algebras.

## An obstruction to exact orthogonalization and a lower bound on the reset rate

[PROVED] **⟨1⟩1.** There are arbitrarily small ε-JB perturbations of the three-coordinate algebra which admit a linear-in-ε isomorphism from it but contain no three nonzero mutually orthogonal idempotents. Every inclusion from the three-coordinate algebra into its perturbed target has defect at least ε/952.

[PROVED] **⟨2⟩1. Construction.** On the usual ordered space of real triples with unit $e=(1,1,1)$ and supremum norm, let $f_i$ be the coordinate idempotents for pointwise multiplication and set
$$
 x*y=xy+t(x_1-x_2)(y_1-y_2)f_3,\qquad 0<t\le1/4.
$$
The perturbation has bilinear norm $d=4t$ and annihilates the unit. The product bound is $1+d$. Each square lies within $d\|x\|^2$ of the pointwise square, which is positive and has norm $\|x\|^2$. Both monomials in the Jordan identity contain three products. On unit inputs each differs from the original monomial by at most $(1+d)^3-1$, by expanding in the perturbation. Thus $\varepsilon=14d=56t$ suffices for all four axioms. The identity map has inclusion defect at most $d$.

[PROVED] **⟨2⟩2. Failure of the proposed frame.** Three nonzero orthogonal idempotents would be linearly independent (multiply a linear relation by each idempotent). Their multiplication table on that basis would make the whole algebra associative. In fact $(f_1*f_2)*f_3=-tf_3$ and $f_1*(f_2*f_3)=0$. This rules out even a frame far from the original coordinate vectors.

[PROVED] **⟨2⟩3. Quantitative lower bound.** For a $b$-inclusion $w$ with $b\le1/4$, surjectivity follows from equality of dimensions and $\|w^{-1}\|\le4/3$. For three domain contractions $x,y,z$, the two bracketings of $w(x),w(y),w(z)$ each differ from $w(xyz)$ by at most $b((1+d)(1+b)+1)$. Trilinearity and the inverse bound give target associator norm at most $7(4/3)^3 b<17b$. Step ⟨2⟩2 gives norm at least $t$. For $b>1/4$ the same conclusion $b\ge t/17$ is immediate. Substitution of $\varepsilon=56t$ finishes ⟨1⟩1.

## Simultaneous reset from an arbitrary number of scalar blocks

[PROVED] **Statement.** Suppose $J=\ell_\infty^N(\mathbb R)$ and $v:J\to A$ is a **bijective** $\delta$-inclusion into any dictionary $\varepsilon$-JB algebra. For $\delta\le10^{-4}$ there is a unital $C\varepsilon$-isomorphism with $C=1000$, independently of $N$ and the order on $A$.

[PROVED] **⟨1⟩1. One correction.** Write $W:J\to A$ for a unital linear bijection with $\|W\|,\|W^{-1}\|\le2$. Transport the target product to $P(x,y)=xy+B(x,y)$ on $J$, where $xy$ denotes pointwise multiplication and $b=\|B\|\le1/4$. Thus $B(e,\cdot)=0$. The norm of the transported Jordan defect on contractions is at most $32\varepsilon$, by applying $W^{-1}$ to the defect in $A$. We construct a new $W'=W(I+T)$.

[PROVED] **⟨2⟩1. Component equation.** Fix $i$ and use the ideal $I_i=\{x:x_i=0\}$ with unit $q_i=e-f_i$. For contractions $x,y\in I_i$, the $i$-th coordinate of the part of the Jordan defect linear in $B$ is
$$
 B_i(x^2 y,x)-B_i(x^2,yx).
$$
Indeed, a perturbation at an inner multiplication followed by an outer pointwise multiplication contributes zero at $i$, since the other outer factor vanishes there. The term of degree zero vanishes by associativity. The terms of degrees two and three in the two bracketings have combined norm at most $6b^2+2b^3\le8b^2$. Consequently the displayed difference has absolute value at most $D=32\varepsilon+8b^2$.

[PROVED] **⟨2⟩2. Uniform solution.** If $s_i=0$ and all other coordinates of $s$ are signs, $s^2=q_i$. The component equation yields $|B_i(y,s)-B_i(q_i,sy)|\le D$ for contractions $y\in I_i$. Every contraction of $I_i$ is a convex combination of these $s$. Thus the same bound holds with any contraction of $I_i$ in place of $s$. Set
$$
 (Tz)_i=B_i(q_i,z-z_i e).
$$
Then $T e=0$, $\|T\|\le 2b$. Writing $u=x-x_i e$ and $h=y-y_i e$, both of norm at most two on unit inputs, gives $B_i(x,y)=B_i(u,h)$ and
$$
 (T(xy)-xT(y)-yT(x))_i=(T(uh))_i=B_i(q_i,uh).
$$
Hence $\|B(x,y)+xT(y)+yT(x)-T(xy)\|\le4D$ for contractions. The use of all signs costs no factor of $N$.

[PROVED] **⟨2⟩3. Remainder.** The product defect after changing variables is $(I+T)^{-1}$ applied to $P((I+T)x,(I+T)y)-(I+T)(xy)$. Beyond the expression just bounded, the terms are $(Tx)(Ty)$, $B(Tx,y)$, $B(x,Ty)$ and $B(Tx,Ty)$, of combined norm at most $9b^2$ for $b\le1/4$. Since $\|(I+T)^{-1}\|\le2$, the new transported defect satisfies
$$
 b'\le 256\varepsilon+82b^2.
$$

[PROVED] **⟨1⟩2. Iteration.** Start with $W_0=v$ and $b_0\le\delta/(1-\delta)<1/4000$. Stop when $b_j\le600\varepsilon$. Otherwise $256\varepsilon+82b_j^2<b_j/2$ as long as $b_j\le1/4000$. In particular the sum of all defects to which a correction is applied is at most $2b_0$. Multiplying the bounds $1+2b_j\le\exp(2b_j)$ and $(1-2b_j)^{-1}\le\exp(4b_j)$ shows inductively that $\|W_j\|\le(1+\delta)\exp(4b_0)<1.01$ and $\|W_j^{-1}\|\le(1-\delta)^{-1}\exp(8b_0)<1.01$. This validates the bound two used above. For $\varepsilon>0$ the stopping criterion is reached in finitely many steps. For $\varepsilon=0$ the corrections have summable norms because $\|W_{j+1}-W_j\|\le1.01\cdot2b_j$. Their limit is unital, has the same two norm bounds and has zero product defect by continuity.

[PROVED] **⟨1⟩3. Norm reset.** For the resulting $W$ the multiplicativity defect in the target norm is $g\le1.01\cdot600\varepsilon=606\varepsilon$. Put $M=\sup_{\|x\|=1}\|Wx\|$ and $m=\inf_{\|x\|=1}\|Wx\|$, so $1/1.01\le m\le1\le M\le1.01$ by unitality and ⟨1⟩2. Every norm-one $x$ has $\|x^2\|=1$. The target square lower bound and product upper bound yield $(1-\varepsilon)M^2\le M+g$ and $m\le (1+\varepsilon)m^2+g$ by using extremizers. Thus $M-1\le (g+\varepsilon M^2)/M$ and $1-m\le(g+\varepsilon m^2)/m$, both below $1000\varepsilon$ for $\varepsilon>0$, and zero for $\varepsilon=0$. Together with ⟨1⟩2 this proves the statement.

[PROVED] **Scope of the calculation.** Bijectivity lets us express the full error as a function with scalar coordinates in $J$. For a proper inclusion the error can have components outside the image. Step ⟨2⟩1, which uses vanishing of the outer pointwise multiplier in coordinate $i$, supplies no equations for such components.

## Proper inclusions into targets with the usual matrix order

[PROVED] **Statement.** Suppose the underlying ordered space and unit of $A$ are those of $H_r(\mathbb F)$ for $\mathbb F=\mathbb R,\mathbb C$ or $\mathbb H$, or of a finite supremum direct sum of these spaces. Its product $*$ may be any dictionary $\varepsilon$-JB product. It differs from the canonical Jordan product by at most $99\varepsilon$ in bilinear norm. Every $10^{-4}$-inclusion of $\ell_\infty^N$ into such an $A$ resets to a $100\varepsilon$-inclusion for all $N$. The unit and order identification is an extra hypothesis.

[PROVED] **⟨1⟩1. Symmetries.** Write $H(x,y)=x*y-x\circ y$. For a canonical symmetry $s$ ($s^2=e$), set $R=(1+\varepsilon)e-s*s\ge0$, by the product norm bound. On a $+1$ eigenspace of $s$, square positivity for $e-s$ gives $s*s\ge(1-4\varepsilon)e$ as a compression to that eigenspace. Indeed $(e-s)*(e-s)=e-2s+s*s\ge-4\varepsilon e$. The $-1$ eigenspace has the same estimate using $e+s$. Thus each diagonal compression of $R$ has norm at most $5\varepsilon$. In every matrix block, decompose a unit vector $h=h_++h_-$ into eigenspaces. Then
$$
 \|R^{1/2}h\|^2\le 5\varepsilon(\|h_+\|+\|h_-\|)^2\le10\varepsilon.
$$
This argument also holds for quaternionic Hermitian matrices, using their positive square root. Hence $0\le R\le10\varepsilon e$, which gives $\|H(s,s)\|\le9\varepsilon$.

[PROVED] **⟨1⟩2. Products.** For any canonical projection $p$ use $s=2p-e$ and $H(e,\cdot)=0$ to obtain $\|H(p,p)\|\le a=9\varepsilon/4$. For orthogonal projections $p,q$, expanding $H(p+q,p+q)$ gives $\|H(p,q)\|\le3a/2$. For commuting projections put $r=pq$. Expanding $H(r+(p-r),r+(q-r))$ gives at most $a+3(3a/2)=11a/2$, since $r,p-r,q-r$ are mutually orthogonal. For any Hermitian contraction $x$, diagonalize it blockwise. The positive contraction $(x+e)/2$ is a convex combination of commuting spectral projections (integrate its projections above thresholds from zero to one). Unitality and the commuting estimate now give $\|H(x,x)\|\le22a$. Real polarization on unit inputs gives $\|H\|\le44a=99\varepsilon$.

[PROVED] **⟨1⟩3. Ranks of subset images.** If $\varepsilon\ge10^{-6}$ the initial inclusion suffices. Otherwise put $d=10^{-4}+99\varepsilon(1+10^{-4})^2<0.00021$. For each subset $S$ of the $N$ coordinates put $a_S=v(1_S)$. Step ⟨1⟩2 and approximate multiplicativity give $\|a_S^2-a_S\|\le d$ for the canonical square. For every eigenvalue $t$, one of $|t|,|1-t|$ is at least $1/2$ and their product is at most $d$. Rounding at $1/2$ gives a canonical projection $P_S$ with $\|P_S-a_S\|\le2d$. For disjoint $S,T$, linearity gives $\|P_S+P_T-P_{S\cup T}\|\le h=6d<1/4$.

[PROVED] **⟨2⟩1. Rank addition in each matrix block.** For projections $P,Q,R$ with $\|P+Q-R\|\le h$, compression of $P+Q\le(1+h)e$ by $P$ yields $\|PQ\|\le\sqrt h$. The map $D:(u,w)\mapsto u+w$ from $\operatorname{ran}P\oplus\operatorname{ran}Q$ satisfies $D^*D\ge(1-\sqrt h)I>I/2$, since its off-diagonal part has norm $\|PQ\|$. Thus $DD^*=P+Q$ has exactly $\operatorname{rank}P+\operatorname{rank}Q$ eigenvalues above $1/2$. It has exactly $\operatorname{rank}R$ such eigenvalues as well: on $\operatorname{ran}R$ its quadratic form is $\ge1-h$ on unit vectors, and on $\ker R$ it is $\le h$. Dimension counting against the spectral subspaces proves the assertion over each of the three fields.

[PROVED] **⟨1⟩4. Assemble an inclusion.** $P_{\{i\}}$ is nonzero in some block, since $\|a_{\{i\}}\|\ge1-10^{-4}>2d$. Step ⟨2⟩1, applied successively to disjoint subsets, shows that in each block the ranks assigned to the singletons sum exactly to its full rank ($P_{\{1,\ldots,N\}}=e$). Split an orthonormal basis of that block into groups of these cardinalities. Sending each coordinate vector to the resulting projection in each block defines a unital canonical isometric Jordan embedding, since every coordinate occurs. Its defect for $*$ is at most $99\varepsilon$ by ⟨1⟩2. The projections used here concern the **canonical** product. The example in the first section shows why exact orthogonality for $*$ cannot be required.

## Spin targets and the limit of polar correction

[PROVED] **⟨1⟩1. Fixed Lorentz cone, arbitrary product.** Suppose the order-unit space of $A$ is $\mathbb R\oplus\mathbb R^n$ with the dictionary spin cone and unit; only its product is deformed. It differs by at most $9\varepsilon$ from the canonical spin product. Indeed, for a unit vector $u$, write $(0,u)*(0,u)=(c,b)$. Contractivity up to $\varepsilon$ gives $|c|+|b|\le1+\varepsilon$. Square positivity on $(1,\pm u)$ gives
$$
 |b\pm2u|\le1+c+4\varepsilon.
$$
The average of the two left sides is at least two by the triangle inequality. Hence $1-4\varepsilon\le c\le1+\varepsilon$ and $|b|\le5\varepsilon$. The error on the square is at most $9\varepsilon$. Polarization on two unit vectors incurs no extra factor because $|u+v|^2+|u-v|^2=4$. Unitality cancels every term involving scalars.

[PROVED] **⟨1⟩2. Spin-domain reset.** Given a $\delta$-inclusion $S_m\to A$ for $\delta<1$, write it as $(a,u)\mapsto(a+\lambda(u),Tu)$. For unit $u$, testing $(-\lambda(u),u)$ and $(0,u)$ gives
$$
 (1-\delta)(1+|\lambda(u)|)\le |Tu|\le1+\delta-|\lambda(u)|.
$$
Thus $T$ has singular values in $[1-\delta,1+\delta]$, and $\|\lambda\|\le2\delta/(2-\delta)$. The polar isometry $Q=T(T^*T)^{-1/2}$ satisfies $\|Q-T\|\le\delta$ by singular value decomposition. The map $(a,u)\mapsto(a,Qu)$ is isometric and has product defect at most $9\varepsilon$ by ⟨1⟩1. This includes perturbations spread across arbitrarily many directions.

[PROVED] **⟨1⟩3. Failure of domain-side polar normalization in an arbitrary target.** Take the exact target $A=H_4(\mathbb R)$ and write
$$
 G(u)=\begin{pmatrix}u_1&u_2\\u_2&-u_1\end{pmatrix},
 \qquad T_t(u)=\operatorname{diag}((1+t)G(u),(1-t)G(u)),\quad 0<t<1.
$$
The unital map $(a,u)\mapsto aI+T_t(u)$ is a $(2t+t^2)$-inclusion of $S_2$: its norm on each input is $|a|+(1+t)|u|$, and the square identity $G(u)^2=|u|^2 I$ polarizes to give the asserted product bound. Under the normalized trace inner product $T_t^*T_t=(1+t^2)I$. Trace polar normalization leaves square error $2t/(1+t^2)$ on every unit vector, although $\varepsilon=0$. More generally no invertible linear change on the input vector space can make these squares scalar, since their two block values have the fixed unequal ratio $(1+t)^2/(1-t)^2$. Replacing $T_t$ by $T_0$ gives an exact embedding. Thus moving the image subspace can be essential for a spin-domain reset.

## Remaining question

[GUESS] The unrestricted reset lemma remains open here. A possible next step is a simultaneous correction for the components of the multiplicative error outside the image of a proper inclusion. It would have to control mixed products between distinct blocks on the whole unit ball, uniformly in the number of blocks.
