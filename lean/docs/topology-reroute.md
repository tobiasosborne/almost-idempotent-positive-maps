# Two topology-free steps for effective N2

Both replacements preserve the numerical statements of the two nodes. For the first idempotent, the relevant even field comes from a homogeneous **quadratic polynomial**. An odd-dimensional real matrix supplies its eigenline after a deformation. For the triangle, correct **three** imaginary multipliers. Their product is a symmetric involution. Evaluation at a vector in its larger eigenspace forces the remaining parameter space to fit in the smaller eigenspace.

## A. A real eigenline for the projected square

**Lemma.** Let $Q:V\to V$ have real homogeneous quadratic coordinate polynomials, with $1\le d=\dim V<\infty$. There are a Euclidean unit vector $v$ and a real $b$ such that $Q(v)=bv$. The value $b=0$ is allowed. This is also the real case of Lyubich and Tsukerman's Theorem 2.2, since every odd-degree real polynomial has a real root. The following proof uses finite matrices, the real implicit function theorem, the odd-degree root property and compactness of the unit sphere. [Lyubich and Tsukerman, *Idempotents in nonassociative algebras and eigenvectors of quadratic operators*](https://arxiv.org/pdf/1403.4623)

**1. Deform from coordinate squaring.** In real coordinates let $D_i(x)=x_i^2$, $Q_t=(1-t)D+tQ$ and $f_{t,i}(x)=Q_{t,i}(x)-x_i$. At $t=0$ the solutions of $f_t(x)=0$ are the Boolean vertices $c\in\{0,1\}^d$. At each vertex the derivative in $x$ is diagonal with entries $2c_i-1=\pm1$. The implicit function theorem supplies real continuous solution branches $x_c(t)$ on a common interval about zero, since there are finitely many vertices. The origin branch is identically zero. We use the branches only on this initial interval.

**2. Construct matrices rational in one parameter.** In the vector space of polynomials of total degree at most $d+1$, retain every squarefree monomial. For each other monomial $x^\alpha$, choose the first $i$ with $\alpha_i\ge2$ and replace that monomial by the single column
$$
                 x^{\alpha-2e_i}f_{t,i}(x).
$$
At zero the column is $x^\alpha-x^{\alpha-e_i}$. In degree order the coefficient matrix is triangular with diagonal one. Its determinant is a polynomial nonzero at zero, so these columns give a basis except at finitely many real parameters. Let $R_t$ extract the squarefree part in this basis, discarding the replacement columns. Its entries are rational functions of $t$, regular at zero. For every root $x$ of $f_t$ we have $(R_t p)(x)=p(x)$, since the discarded columns vanish there.

Let $H$ be the span of the $2^d$ squarefree monomials and let $M_i p=R_t(x_i p)$ on $H$. The degree bound includes every product used to define these matrices. Since zero is always a root, $M_i$ takes the subspace $H_0=\{p\in H:p(0)=0\}$ into itself. Write $M_i$ also for these restrictions. Their size is the **odd** number $k=2^d-1$.

**3. Verify the matrix identities on an interval and extend them algebraically.** Evaluate $H$ on the $2^d$ branches. At zero its matrix, indexed by subsets $S,T$, has entries $1_{S\subseteq T}$. Ordering by cardinality makes it triangular with ones on the diagonal. Its determinant stays nonzero on a smaller interval. Restricting to $H_0$ gives an isomorphism by evaluation on the nonzero-vertex branches. In these coordinates $M_i$ is diagonal, with entries $x_{c,i}(t)$, by the evaluation property in step 2. Consequently
$$
               [M_i,M_j]=0,\qquad Q_{t,i}(M_1,\ldots,M_d)=M_i .
$$
Each entry of each identity is rational in $t$. Clear denominators and use that a real polynomial vanishing on an interval is zero. The identities therefore hold everywhere the matrices are defined. This argument justifies the use of truncated multiplication even if the original quadratic equations have infinitely many solutions.

**4. Recover a nonzero real solution at every parameter outside a finite set.** Put $g=\sum_{i=1}^d2^{i-1}x_i\in H_0$ and $M=\sum_i2^{i-1}M_i$. At $t=0$, evaluation identifies $M$ with the diagonal matrix with entries $1,\ldots,k$ and $g$ with the vector of the same entries. Hence both $M$ and the matrix of columns $g,Mg,\ldots,M^{k-1}g$ are invertible. For the second matrix the evaluation determinant is a Vandermonde determinant times $1\cdots k$. Both determinants are rational functions nonzero at zero. Exclude their finitely many zeros and the poles already encountered.

At each remaining real $t$, $M$ has a real eigenvalue $r$ by odd degree of its characteristic polynomial, and $r\ne0$ by invertibility. Take a nonzero real eigenvector $w$. Every $M_i$ is a polynomial in $M$. Indeed, expand $M_i g=h_i(M)g$ in the column basis just constructed. Commutation gives $M_i M^j g=h_i(M)M^j g$ on that entire basis. Thus $M_iw=a_iw$ for real $a_i=h_i(r)$. Applying the identities of step 3 to $w$ gives $Q_t(a)=a$. Also $\sum_i2^{i-1}a_i=r\ne0$, so $a\ne0$.

**5. Pass to the requested map.** Choose good parameters $t_j\to1$, fixed points $a_j\ne0$ as above, and $v_j=a_j/|a_j|$. Along a subsequence $v_j\to v$ with $|v|=1$. Homogeneity gives
$$
           Q_{t_j}(v_j)=\langle Q_{t_j}(v_j),v_j\rangle v_j .
$$
Passing to the limit gives $Q(v)=\langle Q(v),v\rangle v$, including the case $Q(v)=0$. No boundedness of the unnormalized fixed points or continuation of a real branch up to $t=1$ is required.

**Insertion and constants.** In `t2-idempotent` ⟨1⟩1 use a complement $V$ of $\mathbb{R}e$ and $Q(v)=\pi(v^2)$, with $\ker\pi=\mathbb{R}e$. The lemma gives a nonscalar $v$ with $v^2=\alpha e+bv$. This proves the existing `existsQuadratic` signature, even for an arbitrary real bilinear product. Steps ⟨1⟩2–4 then apply verbatim. In particular $y=v-be/2$ has $y^2=\kappa e$. The square lower bound excludes zero, and cancellation against $(\sqrt{-\kappa}\,e)^2$ for negative $\kappa$ would give $1\le2\varepsilon/(1-\varepsilon)\le2/3$. Thus $s=y/\sqrt\kappa$ and $(e\pm s)/2$ give the required splitting. The thresholds $1/4$ and $1/80$, the norm estimates, and the factor $20$ for the normalized product all carry over. The exponential matrix size enters only this qualitative existence proof. [FirstIdempotent.lean](../AlmostIdempotent/Approx/FirstIdempotent.lean) · [t2-idempotent](../../nodes/t2-idempotent.tex) · [t2-class-unit](../../nodes/t2-class-unit.tex)

The main formalization work is step 3, in particular treating the reduction matrices as rational functions before specializing. A direct extremum of $\langle Q(v),v\rangle$ would give the gradient of the fully symmetrized cubic tensor. The projected product supplies symmetry in its two inputs only. The matrix proof works with exactly this input. The generic count $2^d-1$ also follows from the tensor eigenpair count at tensor order three. Steps 2–5 avoid having to formalize that enumerative theorem or to assume genericity at the target. [Cartwright and Sturmfels, Theorem 1.2](https://arxiv.org/pdf/1004.4953)

## B. A dimension test from three corrected multipliers

**Input and order of steps.** Keep `t2-effective` ⟨1⟩2 through ⟨2⟩1, including (4), (5), and equality of the three positive edge dimensions $n$. Move the opening paragraph of ⟨1⟩3 ahead of the Adams step. In the Euclidean norms (4) it gives, for the tensor $B:U\times V\to Z$,
$$
       \bigl||B(a,v)|^2-|a|^2|v|^2\bigr|\le u|a|^2|v|^2,
       \qquad u=10^5 l=10^{11}s=10^{61}t .
$$
To check the order, the Euclidean reverse-product residual from (5) is $1000l|a|^2|v|$ on every ordering, and $\|B\|\le5$. For unit $a,v$ put $w=B(a,v)$. Both $B(w,v)-a$ and $B(w,a)-v$ have length at most $1000l$. Compare $B(w,B(w,v))$ first to $|w|^2v$ and then to $v$ through $B(w,a)$. The total error is at most $(25+25+1)1000l\le u$. Only cancellation, relabeling and (4) enter here. The node's preliminary $t\le10^{-110}$ already gives $u\le10^{-49}$. [t2-effective, equations (4)–(5) and steps 2–3](../../nodes/t2-effective.tex)

**1. Relations for arbitrary orthogonal parameters.** Choose an orthonormal basis $e_1,\ldots,e_n$ in $U$. Identify $Z$ with $V$ by the inverse of the orthogonal polar factor of $B(e_1,\cdot)$, and let $A(a)$ be the resulting multiplier on $V$. Then $A$ is linear, $\|A(e_1)-I\|\le u$, and for each unit $a$,
$$
 \|A(a)^*A(a)-I\|\le u,\qquad \|A(a)\|\le2,\qquad
 |A(a)v|\ge\sqrt{1-u}\,|v|.
$$
For orthonormal $a,b$, testing $(a\pm b)/\sqrt2$ and subtracting gives $\|A(a)^*A(b)+A(b)^*A(a)\|\le2u$. Taking $b=e_1$ gives $\|A(a)+A(a)^*\|\le6u$ on its unit orthogonal complement. Consequently for every orthonormal $a,b\perp e_1$,
$$
           \|A(a)A(b)+A(b)A(a)\|\le 2u+2(6u)(2)=26u .
$$
This estimate applies directly to a unit linear combination of all the unused basis vectors.

**2. Correct a prefix.** For $j=2,\ldots,\min(4,n)$ use the polar induction of ⟨1⟩3 ⟨2⟩1. It produces pairwise anticommuting skew orthogonal $J_j$ with $\|J_j-A(e_j)\|\le100^j u$. Here is the local estimate so that the use before bounding $n$ is explicit. Write $d'=100^{j-1}u$. Taking the skew part costs $3u$. Each earlier $J_i$ has anticommutator with this skew part bounded by $32u+4d'$. Project onto anticommutation with $J_i$ by $X\mapsto(X+J_iXJ_i)/2$. These contractions commute, since the two signs from interchanging $J_i,J_k$ cancel, and preserve skewness. Telescoping costs at most $(j-2)(32u+4d')/2$ beyond taking the skew part. Even for $j\le8$ the resulting $S$ differs from $A(e_j)$ by at most $14d'$. Its singular values lie within $14d'+u<1/2$ of one. Its orthogonal polar factor is skew because $S$ commutes with $S^*S=-S^2$, and anticommutes with each $J_i$ because $S^*S$ commutes with them. The polar displacement costs at most $14d'+u$, giving the claimed induction bound. These estimates count corrected generators, independently of the size of their matrices.

**3. Bound the total dimension.** For $n\ge5$, form $K=J_2J_3J_4$. Reversing the three factors gives three interchanges, which cancel the three adjoint signs. Thus $K^*=K$. Orthogonality then gives $K^2=I$. Take a unit $v$ in the larger of its two eigenspaces $V_\sigma$, allowing ties and a zero smaller eigenspace. Put $W=\operatorname{span}(e_1,e_2,e_3,e_4)^\perp\subset U$. For **each unit** $a\in W$, the anticommutator of $A(a)$ with each $J_j$ has norm at most
$$
            \delta=(26+4\cdot100^4)u .
$$
Indeed, substitute $J_j$ for $A(e_j)$ in step 1 and use $2\|A(a)\|\le4$. Moving through the three orthogonal factors gives $\|K A(a)+A(a)K\|\le3\delta$. With $P_\sigma=(I+\sigma K)/2$,
$$
 |P_\sigma A(a)v|\le 3\delta/2,\qquad
 |P_{-\sigma} A(a)v|\ge\sqrt{1-u}-3\delta/2>1/2 .
$$
The displayed numerical inequality holds already for $u\le10^{-10}$, hence throughout the node's range. Thus $a\mapsto P_{-\sigma}A(a)v$ is a real linear injection from $W$ into the smaller eigenspace. It follows that $n-4\le\dim V_{-\sigma}\le n/2$, hence $n\le8$. The case $n\le4$ needs no such test.

**4. Get the precise list before calling the existing correction lemma.** Whenever $n\ge3$, $J_2,J_3$ are already available. For any unit $z$, the four vectors $z,J_2z,J_3z,J_2J_3z$ are orthonormal. Their pairwise inner products vanish since the relative products of the four operators are skew for distinct operators. Their span is invariant under both generators by their squares and anticommutation. The orthogonal complement is invariant by skewness. Split off such four-planes until the complement is zero, proving $4\mid n$. Together with $0<n\le8$ this gives $n\in\{1,2,4,8\}$. This also rules out $n=3$ without forming $J_4$.

**Downstream constants and interfaces.** Use this list in ⟨1⟩3 ⟨2⟩1 and finish the node's correction up to $j=n$. The same initial $J_j$ can be retained, or the correction can be started afresh on the original tensor. Cauchy–Schwarz bounds the bilinear change by $\sqrt n\,100^n u\le10^{18}u=\lambda$, including the replacement of $A(e_1)$ by $I$. Expanding the squared norm using the Clifford relations gives $|m(a,v)|=|a||v|$ for the corrected tensor. The node's two isometries then give a product with a unit and HOS 2.2.6 identifies the coefficient algebra. The reverse-product error $3\lambda$, the four-vertex test $432\lambda<1$, and the reset tests all use their existing budgets. In particular the statements retain $\varepsilon_*=10^{-1105}$ and $R_B=4096\cdot10^7$. The dimension argument itself also applies at $u=0$. [t2-effective, steps 3–8](../../nodes/t2-effective.tex) · [HOS, Theorem 2.2.6](../../refs/hos/joa-m.md#L708)

The delicate point is the lower bound on the projected evaluation for **all** $a\in W$ of norm one. Summing errors on a basis of $W$ loses dimension independence. Polarizing the bilinear estimate at $a$ itself supplies the uniform bound. The hypotheses `hu`, `hs`, and `hb` of `correctTriangle` already suffice for this dimension test on a nonzero Euclidean space, since `polarSmall` is $14\cdot100^7$. Apply it to prove `triangleDimensions` and use the existing `correctTriangle` signature with the resulting membership proof. The separate `divisionDimensions` declaration assumes only nonsingularity of an arbitrary bilinear tensor. The argument here establishes the N2 triangle statement under the Euclidean estimate actually proved for its tensor. The stronger standalone declaration would need its own proof if retained as a project deliverable. The two-vertex spin case has no triangle and permits arbitrary edge dimension. [Composition.lean](../AlmostIdempotent/Structure/Composition.lean) · [Links.lean](../AlmostIdempotent/Structure/Links.lean) · [EstimateConstants.lean](../AlmostIdempotent/Approx/EstimateConstants.lean)

**Why averaging all generators does not directly give this estimate.** Operator-norm stability theorems for finite groups start with small multiplicative defect for group elements. Assigning ordered words of length up to $n-1$ to the signed Clifford group only gives a generator-relation bound here. Even after making individual generators orthogonal, rewriting a concatenation by swaps can charge order $n^2$ errors. This estimate gives no fixed small threshold as $n$ grows. In normalized Hilbert–Schmidt norm one must also account for the possible change of representation dimension. The three-generator proof needs neither a global approximate representation nor an estimate on those long words. Similarly, running the original polar induction through an unbounded $j=n$ would require $14\cdot100^{n-1}u+u<1/2$. The eigenspace argument supplies the missing bound before that induction is used on every generator. [Gowers and Hatami, *Inverse and stability theorems for approximate representations of finite groups*](https://arxiv.org/abs/1510.04085)
