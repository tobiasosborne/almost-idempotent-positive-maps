# C-reset by approximate operator commutation and finite partitions

**[Explored theorem, independent and unreviewed.]** There are universal $\tau>0$ and $R<\infty$ with the following property. Every $\tau$-inclusion $v:\ell_\infty^n(\mathbb R)\to A$ into a norm-only $\varepsilon$-JB-algebra has a replacement $R\varepsilon$-inclusion. This includes corner inclusions and preserves unitality when prescribed. The proof gives a one-step product defect $O(d^2+\varepsilon)$ with displacement $O(d)$ for unital maps of product defect $d$ and norm at most 5. The constants for an auxiliary calculation on at most twelve atoms are non-effective. The norm on every coordinate algebra below is the sup norm.

## The associator estimate and its scope

**⟨1⟩1 [Explored.]** For a $\delta$-inclusion with $\delta,\varepsilon\le1$, disjoint sets $S,T$ satisfy
\[
  \|[L_{v(1_S)},L_{v(1_T)}]\|\le72\varepsilon+48\delta.
\]
For arbitrary contractions $x,y$ the same estimate holds with a factor 16.

**⟨2⟩1.** Put $p=v(1_S)$, $q=v(1_T)$ and $J(a)=[L_{a^2},L_a]$. The coefficient of $t$ in $J(p+tq)$ is $B=[L_{p^2},L_q]+2[L_{pq},L_p]$. It equals $(J(p+q)-J(p-q))/2-J(q)$. The Jordan axiom and $\|p\|,\|q\|\le2$ give $\|B\|\le72\varepsilon$. Since $\|p^2-p\|,\|pq\|\le\delta$ and $\|L_a\|\le2\|a\|$, the two replacements cost at most $16\delta+32\delta$. This is the approximate version of the argument using (2.63) in HOS Lemma 2.5.5.

**⟨2⟩2.** By bilinearity and convexity it suffices to test sign vectors. The joint sign partition has at most four atoms. Expand both signs in its indicators. Equal-atom commutators vanish and the others have the disjoint-set bound.

**⟨2⟩3 [Limitation.]** In particular one may interchange the two image elements on the *outside* of $v(x)(b\,v(y))$, at cost $O(\varepsilon+\delta)\|b\|$. Kitaev, Lemma 8.2, also replaces $v(x)(v(s)b)$ by $v(xs)b$. In the exact diagonal inclusion into $H_2(\mathbb R)$ take $x=s=(1,0)$ and let $b$ have zero diagonal and both off-diagonal entries $t$. Then $(L_{v(x)}L_{v(s)}-L_{v(xs)})b=-b/4$. The same first-order loss occurs when $b$ is an actual multiplicativity defect and $s$ is a sign. Write $p,q$ for the two diagonal matrix units, $u$ for the symmetric off-diagonal matrix with entries 1, and take $v_t(z)=z_1p+z_2q+t z_1u$. This is an $O(t)$-inclusion as $t$ decreases to zero, by expanding the bounded perturbation of the exact inclusion. For $x=s=(1,-1)$, $y=(0,1)$, one has $g(s,y)=-tu/2$. Here $L_{p-q}u=0$ and $v_t(xs)=1+tu$, so $(L_{v_t(x)}L_{v_t(s)}-L_{v_t(xs)})g(s,y)=tu/2+O(t^2)$. Thus the interchange estimate cannot justify this reassociation term by term. The correction below accounts for the simultaneous Peirce spaces on which two diagonal projections both act by $1/2$.

## A bounded linear correction

**⟨1⟩2 [Explored.]** Write $D=\mathbb R^N$ and suppose first that $V:D\to A$ satisfies $V(1)=e$, $\|V\|\le5$ and $\varepsilon\le1$. No lower norm bound is needed here. Set
\[
 m_x=L_{V(x)},\qquad g(x,y)=V(xy)-V(x)V(y),\qquad d=\|g\|,\qquad
 F_h(x,y)=m_xh(y)+m_yh(x)-h(xy).
\]
For a partition $\mathcal B$ of the coordinates let $D_{\mathcal B}$ be the functions constant on its atoms. Write $a_I=1_I$, and $x_I$ for the value on $I$. On this subalgebra define
\[
 T_{\mathcal B}(x)=\sum_{I\in\mathcal B}x_I(2m_{a_I}-I_A)g(a_I,a_I),
 \qquad W_{\mathcal B}(x)=T_{\mathcal B}(x)-m_xT_{\mathcal B}(1).
 \tag{1}
\]
Here $I_A$ is the identity operator. Each $\|T_{\mathcal B}\|\le21d$ and $\|W_{\mathcal B}\|\le231d$.

*Proof.* Take independent uniform signs $r,s$ on the atoms. The two sums in $T_{\mathcal B}$, before their coefficients $2,-1$, are $\mathbb E\,m_r g(s,rsx)$ and $\mathbb E\,g(s,sx)$. Expanding and using the second moments of the independent signs proves these identities. Now $\|m_r\|\le10$. This is the part of Kitaev's diagonal averaging that survives without any reassociation.

**⟨1⟩3 [Explored, fixed finite calculation.]** There is an absolute $C\ge1$ such that for every partition with at most twelve atoms, $0\le d\le1$, and contractions $x,y\in D_{\mathcal B}$,
\[
 \|g(x,y)-F_{W_{\mathcal B}}(x,y)\|\le C(d^2+\varepsilon).
 \tag{2}
\]
One may use any $d\le1$ bounding the restricted defect. There is no assumption on the dimension of $A$.

**⟨2⟩1.** Suppose the ratio in (2) is unbounded, and choose a sequence with ratios tending to infinity. A zero value of $d$ gives zero residual. By ⟨1⟩2 the residual is bounded by $(1+21\cdot231)d$, so $\rho_j=d_j+\varepsilon_j/d_j$ tends to zero. Pass to a subsequence with a fixed number $k\le12$ of atoms and identify the restricted domains with $B=\mathbb R^k$. Because the residual is bilinear and the cube is the convex hull of its signs, we may take $x,y$ to be signs and pass to a subsequence on which they too are fixed.

**⟨2⟩2.** Form the real vector space $M$ of bounded sequences $b_j\in A_j$ modulo those with $\|b_j\|=O(\rho_j)$. Use the algebraic quotient, without completing or closing the denominator. The operators $m_x$ on $M$ induced by $L_{V_j(x)}$ are well defined. So are the elements $f(x,y)=[g_j(x,y)/d_j]$. Give $E=B\oplus M$ the product
\[
 (x,b)(y,c)=(xy,m_xc+m_yb-f(x,y)).
 \tag{3}
\]
This is a unital Jordan algebra with square-zero ideal $0\oplus M$ and quotient $B$.

*Justification.* Use the same product on $B\oplus A_j$ with $f_j=g_j/d_j$. Its multiplication norms are bounded independently of $j$ in the sum norm. The map $\Psi_j(x,b)=V_j(x)+d_j b$ satisfies the exact identity
\[
 \Psi_j(x,b)\Psi_j(y,c)-\Psi_j((x,b)(y,c))=d_j^2bc.
\]
For any fixed parenthesized word on bounded arguments its evaluation followed by $\Psi_j$ differs by $O(d_j^2)$ from evaluation on the $\Psi_j$ images. This follows by induction on the word, using bounded multiplication. The two words of the Jordan identity have the same first coordinate. Their second-coordinate difference is therefore $O((\varepsilon_j+d_j^2)/d_j)=O(\rho_j)$ by the target Jordan axiom. For the unit $(1,0)$ use $\|m_1-I_{A_j}\|\le\varepsilon_j$ and $\|g_j(1,x)\|\le5\varepsilon_j\|x\|$. All these errors vanish in the stated algebraic quotient.

**⟨2⟩3.** The quotient map $E\to B$ has a unital Jordan section.

*Justification.* Lift the first coordinate idempotent to any $b\in E$. Write $z=b^2-b\in M$. Then $(L_b^2-L_b)z=0$, since $[L_b,L_z]b=0$ by the Jordan identity and $z^2=0$. Hence $b'=b+(I-2L_b)z$ is idempotent, by squaring and using $M^2=0$. In the Peirce zero space of $b'$, the map onto the complementary coordinate algebra is surjective. Indeed $U_{1-b'}=2L_{1-b'}^2-L_{1-b'}$ projects onto this space and commutes with passage to the quotient. The space is a unital Jordan algebra with unit $1-b'$ (HOS (2.62), (2.64)–(2.65), Lemma 2.6.3). Repeat inside it, using its remaining unit as the final lift. This constructs orthogonal lifts with sum 1. This recursion is only in the exact algebraic extension of a domain of size at most twelve. It makes no approximate corners in $A_j$.

**⟨2⟩4.** Write the section as $(x,h(x))$. Then $h(1)=0$ and $F_h=f$ by (3). Formula (1), now evaluated with $f$ in place of $g$, gives an element-valued map $W$ satisfying $F_W=f$.

*Justification.* Multiplication on $M$ by the lift of $a_i$ equals $m_{a_i}$, since $M^2=0$. By HOS (2.63)–(2.65), these operators commute for orthogonal lifts, are diagonalizable with eigenvalues $0,1/2,1$, and sum to the identity. Decompose $M$ into their simultaneous eigenspaces (equivalently HOS Theorem 2.6.5). On each one either $m_x=x_a$ for a single index or $m_x=(x_a+x_b)/2$ for two distinct indices. In the first case, $(2m_{a_i}-I)f(a_i,a_i)=(2m_{a_i}-I)^2h(a_i)=h(a_i)$ for all $i$. Thus $W=h$ on this component. In the second case the same equality holds away from $a,b$, and the square factor kills both $h(a_a)$ and $h(a_b)$. Using $h(1)=0$ gives, on this component,
\[
 h(x)-W(x)=\tfrac12(x_a-x_b)\big(h(a_a)-h(a_b)\big).
\]
The functional $x\mapsto x_a-x_b$ obeys the derivation identity for $m_x=(x_a+x_b)/2$, by expanding $x_a y_a-x_b y_b$. Hence $F_{h-W}=0$ in both cases.

**⟨2⟩5.** The formula for $W$ in ⟨2⟩4 has exactly $k$ terms. Its value is the class of $W_{\mathcal B,j}/d_j$. The equality $F_W=f$ says precisely that the residual divided by $d_j$ is $O(\rho_j)$, contradicting ⟨2⟩1. This establishes (2). In particular $C$ may be defined as the maximum of 1 and the supremum of the ratios in (2) with positive denominator.

## Passing from twelve atoms to arbitrarily many

**⟨1⟩4 [Explored.]** Let $\mathcal S$ be the singleton partition and $W=W_{\mathcal S}$. Then
\[
 \|g-F_W\|\le9C(d^2+\varepsilon).
 \tag{4}
\]

**⟨2⟩1.** Fix sign vectors $x,y$ and their joint sign partition $\mathcal P$, with at most four atoms. For $K=1,2,3$ color all coordinates independently and uniformly with $K$ colors. Let $\mathcal B$ be the partition by joint sign atom and color, discarding empty cells. It has at most $4K\le12$ atoms and contains $x,y,xy$ as cell-constant functions. Its residual in (2) has the claimed bound before and after averaging over colors.

**⟨2⟩2.** The expected residual on $x,y$ is a vector-valued polynomial $P(1/K)$ of degree at most two, whose constant term is $g(x,y)-F_W(x,y)$. To see this, expand each $g(a_I,a_I)$ in (1) over pairs of singleton indicators and each $m_{a_I}g(a_I,a_I)$ over triples. The outer $m_x,m_y,m_{xy}$ are fixed. A tuple contributes only when its indices belong to one atom of $\mathcal P$. If it does, and there are $s$ distinct indices, its probability of lying in a single cell of $\mathcal B$ is $(1/K)^{s-1}$. The factor $x_I$ (or $y_I$, $(xy)_I$, or $1$) is fixed on that atom. Thus the constant terms keep precisely the tuples of equal indices, giving the singleton formula. This is an exact finite-sum identity at each $N$.

**⟨2⟩3.** Quadratic interpolation gives $P(0)=P(1)/2-4P(1/2)+9P(1/3)/2$. The absolute coefficients sum to 9, so (2) gives (4) on signs. Extend by bilinearity and convexity. This step transfers only the explicit bounded formula (1). In particular, no copy of an unbounded-rank coordinate domain is lifted from a limit.

## Iteration and the sup norm

**⟨1⟩5 [Explored.]** There is a unit-preserving update $V'=V+H$ with $\|H\|\le252d$ and product defect at most $K_0(d^2+\varepsilon)$, where $K_0=9C+130000$.

*Proof.* Choose a coordinate evaluation $\lambda$ and put $H(x)=W(x)-\lambda(x)W(1)$. Since $W(1)=(I-m_1)T_{\mathcal S}(1)$, the change costs at most $21d\varepsilon$ in map norm, and at most $441d\varepsilon$ in $F$. Thus $H(1)=0$. Expand the new defect as $g-F_H-H(x)H(y)$ and use (4), $d\le1$, and $2\cdot252^2+441<130000$.

**⟨1⟩6 [Explored.]** Take $R=8K_0+5$ and $\tau=\min\{1/20000,1/(48K_0)\}$. If $R\varepsilon\ge\tau$, the original inclusion already meets the conclusion. Otherwise $\varepsilon\le\tau$. For unital input start with $V=v$. For corner input adjoin an extra domain coordinate and set
\[
 V(x,t)=v(x-t1)+te .
\]
This sends the augmented unit to $e$ and restricts to $v$ on $(x,0)$. Its norm is at most $2(1+\tau)+(1+\varepsilon)<4$. Its defect $d_0$ is at most $4\tau+4(1+\tau)\varepsilon+(1+\varepsilon)\varepsilon\le12\tau$. Indeed on the two shifted variables the old defect costs $4\tau$, the two unit cross terms cost at most $4(1+\tau)\varepsilon$, and the final term costs $\|e^2-e\|$. The same bounds hold in the unital case.

**⟨2⟩1.** While $d>4K_0\varepsilon$ apply ⟨1⟩5. Since $d_0\le1/(4K_0)$ the new defect is at most $d/2$. Total displacement is at most $504d_0\le6048\tau$, so throughout $\|V\|\le5$ and the restriction to the original coordinates has minimum norm on the unit sphere at least $1-\tau-6048\tau>1/2$. This also verifies inductively the hypotheses of every update. If $\varepsilon>0$ the iteration stops after finitely many steps. If $\varepsilon=0$ take the map-norm limit, whose defect is zero by continuity.

**⟨2⟩2.** For the final restricted map $u$, let $b=\|u\|$ and $a=\inf_{\|x\|=1}\|u(x)\|$. Its defect is $d\le4K_0\varepsilon$. The dictionary square inequalities and $\|x^2\|=1$ on the unit sphere give
\[
 (1-\varepsilon)b^2\le b+d,\qquad a-d\le(1+\varepsilon)a^2.
\]
The first uses $\|u(x)^2\|\ge(1-\varepsilon)\|u(x)\|^2$, the second uses $\|u(x)^2\|\le(1+\varepsilon)\|u(x)\|^2$; in both cases compare with $u(x^2)$. This is the real-coordinate version of Kitaev, Proposition 8.1. As $1/2<a\le b\le5$, the second inequality gives $1-a\le 5\varepsilon+2d$. If $b\ge1$ the first gives $b-1\le5\varepsilon+d$. These are simultaneous estimates for all linear combinations of the coordinate images, with no factor depending on $n$.

**⟨1⟩7 [QED, explored.]** Step ⟨1⟩6 gives norm distortion at most $(8K_0+5)\varepsilon$, product defect at most $4K_0\varepsilon$, and the prescribed unit in the unital case. The only non-effective number is the fixed-domain constant from (2). The order and the monotonicity-of-squares axiom are unnecessary for this argument.
