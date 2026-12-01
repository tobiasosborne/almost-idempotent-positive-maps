# Adversary report on norm-only N2

**[PROVED] Partial result.** There is an absolute $a_0>0$ such that a norm-only $\varepsilon$-JB-algebra whose ordinary associator has norm at most $a_0$, with $\varepsilon\le a_0$, is $2500\varepsilon$-isomorphic to a real coordinate algebra. The threshold obtained here is non-effective. The linear rate is in the **Jordan axioms' error alone**, even if the ordinary associator was only known to be small by a fixed constant. The proof is in §4. All proof tags in this report refer to the arguments here, pending review.

**[GUESS] General N2 remains open.** Write $d(A)$ for the infimum of dictionary errors over unital linear bijections from exact finite-dimensional JB-algebras to $A$. To refute the linear assertion one needs $d(A_k)/\varepsilon_k\to\infty$ as $\varepsilon_k\downarrow0$. To refute every modulus one needs $\liminf_k d(A_k)>0$ along such a sequence. A lower bound on the motion of a prescribed embedding measures a different infimum.

## 1. Spin deformations and changes of norm

**[PROVED] ⟨1⟩1. A change of norm on a fixed JB product cannot cause either failure.** Suppose the product and designated unit are exactly those of a finite-dimensional JB-algebra $J$. Write $N$ for the candidate norm and $s$ for the JB norm. Iterating the upper and lower square estimates on the successive squares of $x$ gives
\[
 (1-\varepsilon)^{1-2^{-j}}N(x)\le N(x^{2^j})^{2^{-j}}
 \le(1+\varepsilon)^{1-2^{-j}}N(x).
\]
Equivalence of the two norms in this one finite dimension and the exact JB square identity make the middle term converge to $s(x)$. The identity is a $\varepsilon/(1-\varepsilon)$-isomorphism for $\varepsilon<1$.

**[PROVED] ⟨1⟩2. Arbitrary product on the exact spin Banach space.** On $\mathbb R\oplus_1 H$, $H$ a real Hilbert space, take the designated approximate unit $e=(1,0)$. For $\varepsilon\le1/100$, the identity from the standard spin factor has multiplicative defect at most $25\varepsilon$, uniformly in $\dim H$. This covers simultaneous deformations in all vector directions.

**[PROVED] ⟨2⟩1. Estimate a vector square.** For $u=(0,h)$, $|h|=1$, write $u^2=(q,w)$ and $b=|w|$. Contractivity gives $|q|+b\le1+\varepsilon$. Both $\|e\pm u\|=2$, and the unit errors in $(e\pm u)^2=e+u^2\pm2u+R_\pm$ are at most $3\varepsilon$. Thus
\[
 4-7\varepsilon\le |1+q|+\tfrac12(|2h+w|+|2h-w|)
 \le 1+q+2\varepsilon+2+b^2/4 .
\]
The last bound uses $q\ge-1-\varepsilon$ and the mean-square estimate in $H$. It gives $q\ge1-9\varepsilon-b^2/4$. Since $q\le1+\varepsilon-b$, we have $b(1-b/4)\le10\varepsilon$, so $b\le14\varepsilon$ and $q\ge1-10\varepsilon$. In particular $\|u^2-e\|\le24\varepsilon$.

**[PROVED] ⟨2⟩2. Polarize.** For general vector inputs the diagonal error is at most $24\varepsilon |h|^2$. Polarization and $|h+k|^2+|h-k|^2=4$ on unit vectors give the same bilinear bound. The scalar-scalar and scalar-vector errors are bounded by $\varepsilon$ by the approximate unit axiom. Expand and use the $\ell_1$ sum norm.

## 2. Turning the bad spin inclusion into an algebra

**[PROVED] ⟨1⟩3. The image alone has an intrinsic spin model.** If $v:S_m\to H_D(\mathbb C)$ is a dictionary $\delta$-inclusion, equip its image with the inherited operator norm and a product $u\bullet w=P(u\circ w)$, for a linear projection $P$ onto the image. Then $v$ is a bijection onto the candidate with the dictionary norm bounds and multiplicative error at most $\|P\|\delta$, because $Pv=v$. For the exact transported product the multiplicative error vanishes. In particular the ambient word test of [the spin reset draft, steps ⟨1⟩4–5](reset-linearise.md) cannot itself lower-bound $d(A)$ for either construction. An upper estimate in terms of $\delta$ alone would not exclude a smaller *actual* axiom defect. For precision, the displayed word bound in step ⟨1⟩5 of the reset draft gives $|1-e^{itk^2}|/(4k)=1/(2k)$ at $t=\pi/k^2$. The stated $1/k$ needs an additional argument. The $1/(2k)$ bound already rules out linear displacement.

**[PROVED] ⟨1⟩4. Exact intrinsic product for a specific projection in the reset example.** Use the notation $F_t(u)=A(x)+B_t(y)$ of that draft, $u=(x,y)$, $D=4^k$. Use the trace-orthogonal projection onto $\mathbb R I+F_t(\mathbb R^{2k})$. Every generator is odd for conjugation by total parity, so products of two vector images have zero projection onto the vector span. The normalized trace of $F_t(u)^2$ is $|u|^2$. Indeed the pure squares are $|x|^2I$ and $|y|^2I$. The mixed product flips one occupation bit in each tensor factor and has zero diagonal. Polarizing gives exactly the transported spin product. For $|t|<1$ the inclusion is injective by the square estimate of the reset construction. Step ⟨1⟩1 now gives $d(A)\le\varepsilon/(1-\varepsilon)$ for the *actual* norm-only error whenever $\varepsilon<1$. This addresses even a potential defect much smaller than the inclusion error.

**[PROVED] ⟨1⟩5. Attaching a faithful column incurs a fixed Jordan defect.** A way to make the representation visible to the multiplication is to attach a full off-diagonal column. Let $V\subset H_D(\mathbb C)$ contain $I$, let $r=\dim_\mathbb R V$, and let $P:H_D(\mathbb C)\to V$ be **any** real linear projection. Take the hermitian block matrices
\[
 \begin{pmatrix}a&h\\ h^*&b\end{pmatrix},
 \qquad a\in V,\ h\in\mathbb C^D,\ b\in\mathbb R ,
\]
with operator norm. Multiply by symmetrizing and applying $P$ to the top left block. Then every dictionary error satisfies
\[
 \varepsilon\ \ge\ \frac{D^2-r}{4D(D+1)} .
\]

**[PROVED] ⟨2⟩1. Test the column against the last diagonal projection.** For a unit column $h$ let $X$ have only the off-diagonal blocks $h,h^*$ and let $Y$ be the last diagonal projection. Both have norm one. The square of $X$ is $\operatorname{diag}(P(hh^*),1)$, $X\bullet Y=X/2$, and $X^2\bullet Y=Y$. The upper-right column of $(X^2\bullet Y)\bullet X-X^2\bullet(Y\bullet X)$ is $(I-P(hh^*))h/4$. Its inner product with $h$ is $(1-\operatorname{Tr}(hh^*P(hh^*)))/4$.

**[PROVED] ⟨2⟩2. Average without assuming $P$ positive or orthogonal.** For a Haar unit vector, $Q=hh^*$ has moments $\mathbb E[Q_{ij}Q_{lm}]=(\delta_{ij}\delta_{lm}+\delta_{im}\delta_{jl})/[D(D+1)]$. For example take a standard complex Gaussian $g$ and divide by its length. Its angular and radial parts are independent. Independence of its entries, $\mathbb E|g_i|^2=1$ and $\mathbb E|g_i|^4=2$ give the numerator before normalization and $\mathbb E|g|^4=D(D+1)$. In a real trace-orthonormal hermitian basis $E_j$ this gives
\[
 \mathbb E\,\operatorname{Tr}(QP(Q))
 =\frac{\operatorname{Tr}(P(I))+\sum_j\operatorname{Tr}(E_j P(E_j))}
 {D(D+1)}
 =\frac{D+r}{D(D+1)} .
\]
The sum is the real operator trace of the idempotent $P$. The worst column is at least as bad as the mean, proving the bound. For the reset spin spaces $r=2k+1$ and $D=4^k$, this tends to $1/4$. A split extension by a nonzero square-zero module fails even earlier, since a unit vector in the module violates the lower square bound for $\varepsilon<1$.

## 3. Twisted sums and sparse matrix products

**[PROVED] ⟨1⟩6. Twists between fibers cannot hide in a given maximum norm.** Take $A=\bigoplus_{\infty,i}J_i$ with the canonical maximum norm and designated global unit, the tuple of units. Write $\iota_i,\pi_i$ for insertion and extraction at $i$. Suppose the candidate commutative bilinear product $M$ satisfies the dictionary product bound and
\[
 \|\pi_iM(\iota_i x,\iota_i y)-x\circ_i y\|\le\tau\|x\|\|y\|
\]
for each fiber. If each fiber's unit ball is the convex hull of its symmetries, the identity from the product model has error at most $9\varepsilon+13\tau$. This includes scalar and spin fibers and real or complex hermitian matrix fibers, by expanding a diagonal contraction as a convex combination of diagonal signs (for a spin element, use its two spectral values $a\pm|v|$). The constant is independent of the number and size of fibers.

**[PROVED] ⟨2⟩1. Test a symmetry at a single fiber.** Fix a symmetry $s$ at $i$, and contractions $u,v$ supported on the complement, allowing support on *all* other fibers. The four outputs
\[
 Z_{\sigma\rho}=\pi_i M(\iota_i s+\sigma u,\iota_i s+\rho v),\qquad \sigma,\rho=\pm1 ,
\]
are bounded in norm by $1+\varepsilon$. Their mean is within $\tau$ of the fiber unit $1_i$. In the canonical order of the model fiber, each is at most $(1+\varepsilon)1_i$. Subtracting the other three from four times the mean bounds each below by $(1-4\tau-3\varepsilon)1_i$. Hence $\|Z_{\sigma\rho}-1_i\|\le4\tau+3\varepsilon$. The three signed averages against $\sigma,\rho,\sigma\rho$ bound each mixed term and the complement-complement term by $4\tau+3\varepsilon$. Convex combinations replace the symmetry by any single-fiber contraction in the mixed terms. Expand both inputs into the $i$ and complementary components and add the local error $\tau$. The stated claim follows by taking the maximum over $i$. Unknown global norm geometry or unknown diagonal products are genuine extra freedoms in more general twist attempts.

**[PROVED] ⟨1⟩7. A single missing link suffices for a sparse matrix obstruction to the axioms.** On a graph with every diagonal retained, take the real symmetric matrices supported on edges and diagonals, with operator norm and the Jordan product followed by entrywise deletion of nonedges. A graph that is not a disjoint union of cliques has an induced path $1$–$2$–$3$ (use a shortest path between nonadjacent vertices in a component). Put $a=E_{12}+E_{21}$, $b=E_{23}+E_{32}$, $x=a+b$, $y=a$. In the compressed product $x^2=\operatorname{diag}(1,2,1)$, $xy=\operatorname{diag}(1,1,0)$ and $x^2y=3a/2$ on the three vertices. Thus $(x^2y)x-x^2(yx)=\operatorname{diag}(1/2,-1/2,0)$. Since $\|x\|=\sqrt2$, $\|y\|=1$, this costs at least $1/(4\sqrt2)$, even for one missing edge in a large component. A disjoint union of cliques is already an exact direct sum of real symmetric matrix algebras.

## 4. Small ordinary associator forces a linear coordinate model

**[PROVED] ⟨1⟩8. A coarse model from complexification.** Put $\alpha(A)=\sup\|(xy)z-x(yz)\|$ on real contractions. For every fixed $\gamma>0$ there is an absolute threshold $a(\gamma)>0$ such that $\max(\alpha(A),\varepsilon)\le a(\gamma)$ implies a dictionary $\gamma$-isomorphism $\ell_\infty^n(\mathbb R)\to A$, $n=\dim_\mathbb R A$.

**[PROVED] ⟨2⟩1. A genuine complex norm before taking limits.** Complexify the product bilinearly, put $(x+iy)^*=x-iy$, and set
\[
 M(x+iy)=\max_{\theta\in[0,2\pi]}\|x\cos\theta+y\sin\theta\|.
\]
This is a norm by the real triangle inequality and rotation of the circle. It extends the real norm, is invariant under $*$, and lies between $\max(\|x\|,\|y\|)$ and $\|x\|+\|y\|$. The $*$-multiplication identity holds exactly by real commutativity.

**[PROVED] ⟨2⟩2. Uniform transfer of the approximate complex axioms.** Otherwise take a sequence contradicting ⟨1⟩8 with $\alpha,\varepsilon\to0$, and form its real Banach ultraproduct along a free ultrafilter $\mathcal U$. Bounded sequences modulo those whose norms have ultralimit zero carry the induced product by uniform boundedness. The dictionary inequalities pass to the limit, giving a unital JB-algebra. The extra bound $\alpha\to0$ gives associativity. **[CITED]** Hanche-Olsen–Størmer, *Jordan Operator Algebras*, Thm. 3.2.2 identifies it isometrically and algebraically with $C(K,\mathbb R)$ for compact $K$. Its complexification with the norm $M$ is $C(K,\mathbb C)$, since the supremum over $K$ and the supremum over angles commute. This complexification is the complex Banach ultraproduct of the coordinate complexifications. Indeed the real and imaginary parts are bounded precisely when the complex sequence is bounded, and the maximum over angles commutes with the ultralimit by a finite angle net and the uniform Lipschitz bound $\|x\|+\|y\|$.

**[PROVED] ⟨2⟩3. Apply the associative stability theorem exactly where its hypotheses hold.** The coordinate complexifications satisfy the hypotheses of Kitaev's Definition 2.1 with errors $\kappa_n\to_{\mathcal U}0$. For each of the product bound, ordinary associator, lower bound on $z^*z$, and approximate unit bounds, any error bounded away from zero on a set in $\mathcal U$ supplies unit-ball witnesses there and contradicts the exact axiom in $C(K,\mathbb C)$. The involution identities already hold in each coordinate. **[CITED]** Kitaev, Thm. 2.3 and Def. 2.2, gives complex-linear, $*$-preserving bijections from exact finite-dimensional $C^*$-algebras to these spaces with isomorphism errors $\delta_n=O(\kappa_n)$ for $\mathcal U$-almost all $n$. [Kitaev, arXiv:2405.02434v2](https://arxiv.org/abs/2405.02434v2)

**[PROVED] ⟨2⟩4. Return to the real models and the dictionary unit.** Commutativity of the target bounds every source commutator on contractions by $2\delta_n/(1-\delta_n)$. A noncommutative finite-dimensional $C^*$-algebra has a matrix block of size at least two, where $E_{11}-E_{22}$ and $E_{12}+E_{21}$ have commutator of norm two. Thus the source is a coordinate algebra for $\mathcal U$-almost all $n$. Its hermitian part maps bijectively to $A_n$ with the original real norm. For the restricted map $v$, correct Kitaev's approximate preservation of the unit by $w(x)=v(x)+x_1(e-v(1))$. This changes the map by at most $\delta_n$, preserves invertibility for $2\delta_n<1$, and changes the product error by at most $\delta_n+(1+\varepsilon)(2(1+\delta_n)\delta_n+\delta_n^2)$. This contradicts the assumed absence of $\gamma$-isomorphisms.

**[PROVED] ⟨1⟩9. Improve a coarse coordinate model using only the Jordan identity.** Take $\gamma=10^{-4}$ in ⟨1⟩8. Pull the norm and product back to $\mathbb R^n$, with designated unit $1$. Write $m(x,y)=xy$ for pointwise multiplication and $M=m+T$ for the candidate product. In this step $|\cdot|$ denotes the sup norm, $N$ the pulled-back norm, and $b=\|T\|_{\infty,\infty\to\infty}$. Initially $b\le\gamma/(1-\gamma)<10^{-3}$. We work while $\tfrac12|\cdot|\le N\le2|\cdot|$ and $b\le10^{-3}$.

**[PROVED] ⟨2⟩1. A sign test for the linearized Jordan identity.** Fix coordinate $i$ and put $p_i=E_{ii}$ in diagonal coordinates (the $i$th basis vector), $q_i=1-p_i$. Take $s_i=0$ and all other entries of $s$ equal to $\pm1$, and take $y_i=0$, $|y|\le1$. In the Jordan word
\[
 M(x,M(M(x,x),y))-M(M(x,x),M(x,y))
\]
at $x=s$, the terms linear in $T$, in coordinate $i$, reduce to
\[
 T_i(s,y)-T_i(q_i,sy).
\]
Indeed $s^2=q_i$ pointwise and $q_i y=y$. Every other first-order insertion is multiplied at $i$ by $s_i$, $(s^2)_i$ or $(sy)_i$. The constant term cancels, and the terms of order at least two in the two three-product words cost at most $2(3b^2+b^3)\le8b^2$. The full word has sup norm at most $32\varepsilon$ by norm equivalence. Taking convex combinations of the sign vectors in the face $x_i=0$ yields
\[
 |T_i(x,y)-T_i(q_i,xy)|\le 32\varepsilon+8b^2
 \quad(x_i=y_i=0,\ |x|,|y|\le1).
\]

**[PROVED] ⟨2⟩2. A simultaneous correction on all coordinates.** Set $h_i(z)=T_i(q_i,z-z_i1)$. Then $h(1)=0$, $\|h\|\le2b$. For general contractions put $u=x-x_i1$, $v=y-y_i1$. Their norms are at most two and $u_i=v_i=0$. The approximate unit gives $|T(1,z)|\le4\varepsilon |z|$. Replacing $T_i(x,y)$ by $T_i(u,v)$ thus costs at most $12\varepsilon$. Since
\[
 T_i(q_i,uv)=h_i(xy)-x_i h_i(y)-y_i h_i(x),
\]
the sign test shows $\|T(x,y)+xh(y)+yh(x)-h(xy)\|_\infty\le140\varepsilon+32b^2$. This uses the whole unit balls and the maximum over coordinates, with no sum over $i$.

**[PROVED] ⟨2⟩3. Iterate without spending a factor per coordinate.** Change coordinates by $I+h$. The resulting product $(I+h)^{-1}M((I+h)x,(I+h)y)$ differs from $m$ by
\[
 b'\le(1-2b)^{-1}\big(140\varepsilon+32b^2+4b^2+4b^2+4b^3\big)
 \le200\varepsilon+60b^2.
\]
The three additional terms bound $h(x)h(y)$ and the one- and two-$h$ insertions into $T$. While $b>500\varepsilon$, the result is at most $0.46b$. Starting at $b<10^{-3}$, the sum of all $\|h\|$ is less than $0.004$. The product of the upper stretch factors is at most $\exp(0.004)$ and the product of the lower stretch factors is at least $1-0.004$. Thus the working norm equivalence persists from its initial $1\pm\gamma$ bounds. All coordinate changes fix $1$. For $\varepsilon>0$ this reaches $b\le500\varepsilon$ in finite time. At $\varepsilon=0$ the same iteration converges in operator norm to an invertible unit-fixing change of coordinates with $b=0$, by summability of the increments and the uniform inverse bound.

**[PROVED] ⟨2⟩4. Recover the norm to linear accuracy.** For every sign vector $s$, $M(s,s)=1+T(s,s)$, hence $N(s)^2\le(1+\varepsilon+2b)/(1-\varepsilon)$. Convexity yields the resulting upper norm bound on the entire cube. For $|x|=1$, choose $i$ with $|x_i|=1$. The product with $p_i$ gives
\[
 (1+\varepsilon)N(x)N(p_i)\ge N(M(x,p_i))\ge N(p_i)-2b.
\]
As $N(p_i)\ge1/2$, the lower bound is $(1-4b)/(1+\varepsilon)$. Product error measured in $N$ is at most $2b$. With $b\le500\varepsilon$ and $\varepsilon\le10^{-4}$ these estimates give the claimed $2500\varepsilon$-isomorphism. Use $a_0=\min(10^{-4},a(10^{-4}))$.

**[PROVED] ⟨1⟩10. Limitation of the associative route.** All dictionary products are exactly commutative. A large ordinary associator is compatible with every axiom. In an exact spin factor of vector dimension at least two, orthogonal unit vectors $u,v$ satisfy $(u^2)v-u(uv)=v$. The complexification with the bilinear extension of this product still has associator norm at least one, so Kitaev's approximate associativity hypothesis fails. The small-associator reduction supplies no associative envelope for candidates in that regime.

## 5. Distance to the set of exact Jordan products

**[PROVED] ⟨1⟩11. An exact Jordan product suffices, even without an a priori algebraic unit or JB model.** If the ordinary Jordan identity holds exactly in a norm-only $\varepsilon$-JB-algebra, then $d(A)\le6\varepsilon$ for $\varepsilon\le1/100$.

**[PROVED] ⟨2⟩1. Real spectrum in every singly generated algebra.** Form the algebraic Jordan unitization $B=\mathbb R1\oplus A$. Adjoining the scalar identity preserves the Jordan identity, as $[L_{x+t1},L_{(x+t1)^2}]=[L_x,L_{x^2}]$, with the latter commutator zero also on $1$. Write $\lambda:B\to\mathbb R$ for the scalar quotient. If $b^2=0$ then $\lambda(b)=0$, so $b\in A$ and the lower square bound gives $b=0$. **[CITED]** HOS 2.4.5 gives power associativity. For $b\in B$, the unital associative algebra $\mathbb R[b]$ is $\mathbb R[t]/(f)$ for the minimal polynomial $f$. A repeated irreducible factor would give a nonzero square-zero element (use the Chinese remainder decomposition). Thus it is a product of copies of $\mathbb R$ and $\mathbb C$. A complex factor would give $j,p$ with $j^2=-p$, $p^2=p\ne0$, both supported on that factor. Applying $\lambda$ forces $\lambda(j)=\lambda(p)=0$. In $A$ the dictionary two-square inequality and lower square bound then give
\[
 \|p\|\le\varepsilon(\|p\|^2+\|j\|^2)\le\tfrac{2\varepsilon}{1-\varepsilon}\|p\|,
\]
impossible for $\varepsilon<1/3$. Consequently every $b$ is a real linear combination of nonzero orthogonal idempotents from its singly generated algebra.

**[PROVED] ⟨2⟩2. Formal reality in the unitization.** For a nonzero idempotent $p$, $\operatorname{Tr}_B L_p>0$. Indeed the Peirce eigenvalues are $0,1/2,1$ and $L_p p=p$ (**[CITED]** HOS 2.6.2). The preceding decomposition $b=\sum_j t_j p_j$ now gives $\operatorname{Tr}_B L_{b^2}=\sum_j t_j^2\operatorname{Tr}_B L_{p_j}>0$ for every nonzero $b$. Applying this linear trace functional to a vanishing sum of squares proves formal reality. **[CITED]** HOS Thm. 2.9.6 gives a direct sum of unital simple algebras for $B$. Its ideal $A$ is a sum of some of these summands, since multiplication by their units extracts the individual coordinates. In particular $A$ has an algebraic unit $p$ and a canonical JB norm $s$ by HOS Cor. 3.1.7.

**[PROVED] ⟨2⟩3. Respect the designated unit.** Step ⟨1⟩1 gives $(1-\varepsilon)N\le s\le(1+\varepsilon)N$ for the original norm $N$. Also $N(e-p)=N(ep-p)\le\varepsilon N(p)\le\varepsilon/(1-\varepsilon)$. Choose $f$ of $s$-dual norm one with $f(p)=1$, and take $v(x)=x+f(x)(e-p)$. The perturbation of the identity has $s$-to-$N$ norm at most $\varepsilon/(1-\varepsilon)$, so $v$ is invertible and distorts $s$ by at most $3\varepsilon$. For $s$-contractions the change in the product defect from inserting $h=v-I$ is at most
\[
 (1+\varepsilon)(2\varepsilon+\varepsilon^2)/(1-\varepsilon)^2
 +\varepsilon/(1-\varepsilon)<6\varepsilon
\]
for $0<\varepsilon\le1/100$. At zero the identity works.

**[PROVED] ⟨1⟩12. What an intrinsic lower bound would have to detect.** Let $\beta(A)$ be the infimum, in the bilinear norm of $A$, of the distance from its product to **any** exact commutative Jordan product on its real vector space; no norm or unit requirements on the competing product. Then
\[
 \beta(A)\le\frac{d(A)}{(1-d(A))^2}\quad(d(A)<1),\qquad
 d(A)\le10(\varepsilon+2\beta(A))\quad(\varepsilon+2\beta(A)<1/100).
\]
For the first inequality transport the exact product through a dictionary bijection of error $\delta$ and use $\|v^{-1}\|\le(1-\delta)^{-1}$. For the second, a product change of size $t$ makes the new product a norm-only $(\varepsilon+2t)$-algebra if it satisfies the exact Jordan identity. The two sides of the two-square inequality cost at most $2t(\|x\|^2+\|y\|^2)$ in total, the unit error increases by at most $(1+\varepsilon)t$, and the other norm bounds each cost at most $t$. Apply ⟨1⟩11 with $\varepsilon'=\varepsilon+2t$. Returning to the original product costs at most $t(1+6\varepsilon')^2$ on model contractions. Take $t\downarrow\beta(A)$. Thus either proposed counterexample must already be far at the relevant scale from the real algebraic set of Jordan multiplication tensors in the *original bilinear norm*.

## 6. Ultraproduct test for a spin limit

**[PROVED] ⟨1⟩13. A single spin factor in the ultralimit precludes a fixed distance gap.** Let $\varepsilon_n\to0$, and suppose a real Banach ultraproduct $A_{\mathcal U}$ of the candidates is isometrically and unitally Jordan-isomorphic to a spin factor $\mathbb R\oplus_1 H$, with $H\ne0$ allowed infinite-dimensional. Then $d(A_n)\to_{\mathcal U}0$ with spin models. This conclusion requires no globally identified coordinates on the candidate spaces.

**[PROVED] ⟨2⟩1. Lift the scalar coordinate.** Represent a pure unit spin vector $s=(0,h)$ by a bounded sequence $s_n$. The distance from $e_n$ to $\mathbb R s_n$ tends to one along $\mathcal U$, because the corresponding distance in the spin factor is one. In taking these infima coefficients can be bounded uniformly on a set in $\mathcal U$, as $\|s_n\|\to_{\mathcal U}1$. Choose real functionals $f_n(e_n)=1$, $f_n(s_n)=0$, $\|f_n\|\le2$ there by Hahn–Banach. Put $U_s=2L_s^2-L_{s^2}$ and set $g_n=f_n\circ(I+U_{s_n})/2$. In the spin limit $(I+U_s)/2$ projects $(a,v)$ onto $(a,\langle h,v\rangle h)$. Thus $g_n$ induces exactly the scalar coordinate, $g_n(e_n)\to_{\mathcal U}1$, and $\ell_n=g_n/g_n(e_n)$ is uniformly bounded and has $\ell_n(e_n)=1$ on a set in $\mathcal U$.

**[PROVED] ⟨2⟩2. Lift the Hilbert structure and product.** Set $V_n=\ker\ell_n$ and $G_n(u,v)=\ell_n(uv)$ there. Uniformly for unit $u\in V_n$, $G_n(u,u)=1+o_{\mathcal U}(1)$ and $\|u^2-G_n(u,u)e_n\|=o_{\mathcal U}(1)$. Otherwise a sequence of witnesses would give a pure unit vector with an incorrect square in the spin limit. In particular $G_n$ is positive definite for $\mathcal U$-almost all $n$, defining an actual finite-dimensional Hilbert space. Polarization gives uniform bilinear error $o_{\mathcal U}(1)$ on its unit ball. The map $(a,u)\mapsto ae_n+u$ from its spin algebra onto $A_n$ is a unital bijection. Its multiplicative defect tends to zero by the bilinear estimate and the approximate unit bounds. Its norm error tends to zero too: if $|a_n|+\sqrt{G_n(u_n,u_n)}=1$, the ultralimit is a scalar plus a pure vector of spin norm exactly one. This proves the claim without choosing a basis for a growing Hilbert space.

**[PROVED] Scope.** A sequence with $\varepsilon_n\to0$ and $d(A_n)\ge c>0$ has exact JB ultraproducts by the transfer in ⟨1⟩8. None of its free ultraproducts can be associative (then $\alpha(A_n)\to_{\mathcal U}0$ by unit-ball witnesses), or a single spin factor (⟨1⟩13). The general lifting step would have to produce a bijection on each whole finite-dimensional unit ball. Exact Jordan identities in the ultraproduct supply only the limiting algebra. The results here leave both the linear bound and the existence of a universal modulus open for unrestricted norm-only algebras.
