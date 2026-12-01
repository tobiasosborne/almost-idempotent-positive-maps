# Effective thresholds at the block end of N2

Research draft. Tags refer to the status of the arguments in this note. Write $d=Rh$, $v=Dh$, $a=RDh$, and use $b,D,\tau$ from the accepted assembly. Thus $h,d\le v\le a$. Take rational reset constants, decreasing the input radii if necessary.

| Use | Result |
| --- | --- |
| Size one and size two | [accepted input + deduction §2] The scalar map has error at most $Dh$. In size two an explicit test gives both endpoint lines at the particular element $Q_{\{i,j\}}p_i$. This also covers unbounded spin dimension. |
| Size three | [deduction §4] A single finite real-algebraic decision problem in each of four dimensions gives a rational coarse radius and a coarse map. It allows arbitrary target norms. |
| Whole column | [deduction §5] A finite list of universal Jordan polynomial identities gives a computable linear product-error coefficient. The tests have bounded size even when $m$ grows. |
| Binary merge | [deduction §1] The accepted projected sum itself has dictionary error at most $5\cdot10^8RDh$ for $RDh\le10^{-12}$. |
| Exceptional reset | [deduction §6] Compact-group averaging also works on the Albert algebra. The classical direct-sum constant $10^7$ suffices. |

The tests use the upstream singleton, link-dimension and dimension-additivity conclusions as hypotheses. They do not assign a radius to those upstream conclusions. A computable rational bound is stronger than the qualitative compactness radius in the accepted proof. Numerical coefficients are given for the merge, the two-endpoint test and the Albert reset. No change to an accepted node is assumed.

## 1. Binary merge

**⟨1⟩1 [deduction].** Put $P=L_{p_S}$ for any nonempty $S$. On the smallness range $bh\le10^{-14}$, $\|P\|\le2$, $\|p_S\|\le2$. On $B_S$ we have $\|(P-I)x\|\le v\|x\|$. On the ambient algebra,
\[
 \|(I-Q_S)z\|\le2000(\|(P-I)z\|+3d\|z\|).
 \tag{1}
\]
Indeed the modified multiplier of the dictionary differs from $P$ by at most $3d$, and the localization and reduced inverse bounds are $10^5bh$ and $2000$ in accepted t2-peirce, steps 2.2–3. The full set has $P=Q_S=I$.

**⟨1⟩2 [deduction].** For $\lambda=0,1$, if $\|(P-\lambda)x\|\le u\|x\|$, then
\[
 \|[P,L_x]\|\le(36(h+d)+16u)\|x\|.
 \tag{2}
\]
The coefficient estimate in t2-peirce, step 1, bounds $[L_x,P]+2[P,L_{Px}]$ by $36(h+d)\|x\|$. Subtract $2[P,L_{(P-\lambda)x}]$ and use $|2\lambda-1|=1$. We use $\|L_z\|\le2\|z\|$.

**⟨1⟩3 [deduction].** If $S,T$ are disjoint, $x\in B_S$, $y\in B_T$, then
\[
 \|p_Tx\|\le500v\|x\|,\qquad
 \|xy\|\le10^4v\|x\|\|y\|.
 \tag{3}
\]
For unit $x$, set $z=p_Tx$. Use (2) at $P=L_{p_S}$ with $p_T$, where $\|Pp_T\|\le d$, to get $\|Pz-z\|\le 72(h+d)+16d+2v$. Here and below (2) in its homogeneous form allows the unnormalized residual. Using (2) with $x$ gives $\|Pz\|\le2(36(h+d)+16v)+2d$. Addition gives the first bound. Now $\|Py\|\le500v$ for unit $y$ by exchanging the sets. Apply (2) with $x$ and $y$ to $P(xy)$: using $x$ as multiplier gives norm at most $88v+1000v$, and using $y$ as multiplier gives distance from $xy$ at most $72v+8000v+2v$. Addition gives the asserted $10^4v$.

**⟨1⟩4 [deduction].** For $U=S\cup T$, (1), (3) and $L_{p_U}=P+L_{p_T}$ give $\|(Q_U-I)|_{B_S}\|,\|(Q_U-I)|_{B_T}\|\le1.1\cdot10^6v$. Let $w_0=u_S+u_T$ denote summation after the two given $a$-isomorphisms from the old models and put $w=Q_Uw_0$. With the maximum source norm, $\|w_0\|\le4$, $\|w-w_0\|\le5\cdot10^6v$, $\|w\|\le5$ when $a\le10^{-12}$. Also $P w_0(X,Y)$ differs from $u_S X$ by at most $1002v$ on the unit ball, and the interchanged estimate recovers $u_TY$. Thus $\|w(X,Y)\|\ge1/4$ on the source unit sphere, using $\|P\|\le2$ and $1-a$ for the larger input. The projection preserves the prescribed unit exactly. The dimension identity in t2-links makes the injective map onto for unions of distinct components.

**⟨1⟩5 [deduction].** The ambient defect of $w_0$ is at most $2a+8v+8\cdot10^4v$ by (3) and the two old corner comparisons. Changing $w_0$ to $w$ costs at most $(1+2(4+5))5\cdot10^6v$, and replacing the target ambient product by the corner product costs at most $25v$. Hence the product error $g$ of $w$ is at most $10^8 a$.

For any linear map of an exact JB source into a target with defect $v$, write $M,m_0$ for its norm and its minimum on the source unit sphere. Testing the maximum and minimum vectors and their squares gives
\[
 (1-v)M^2\le M+g,\qquad m_0\le(1+v)m_0^2+g .
 \tag{4}
\]
Indeed the square of a source unit vector has norm one. For $1/4\le m_0\le M\le5$, division gives $M-1\le5v+4g$ and $1-m_0\le5v+4g$. This bounds the dictionary error by $5\cdot10^8a$. In particular $a\le\min(10^{-12},\tau/10^9)$ suffices at every merge, independently of tree height.

## 2. Rank two with a specified approximate idempotent

**⟨1⟩1 [deduction].** For $U$ containing $i$, (1) and $\|p_Up_i-p_i\|\le d$ give $\|z_i-p_i\|\le14000d$ with $z_i=Q_Up_i$. Assume $v\le10^{-16}$, decreasing it further below. Then $\|z_i\|\le2$ (use $\|p_i\|\le1+d$). With the corner product $\bullet$, its idempotence defect is at most $5v$: the corner comparison costs $4v$ and the remaining difference is at most $(2(2+2)+1)14000d+d\le v$ since $D/R\ge 3.84\cdot10^{13}$. Put $G(t)=2t^2-t$. For the multiplier $T=L^{\bullet}_{z_i}$ in $B_U$, the endpoint projection at one differs from $G(T)$ by at most $3\cdot 11\cdot10^5(6v)$, by the three spectral localization estimates in t2-peirce applied with total defect $6v$, factoring $G(t)-G(\lambda)$ at each spectral center. The same calculation in the modified ambient product gives $\|Q_i-G(L_{p_i})\|\le 3\cdot 11\cdot10^5 bh+100d\le v$. Indeed $\|G(T')-G(P)\|\le(2(\|T'\|+\|P\|)+1)3d$ for the modified multiplier $T'$.

**⟨1⟩2 [deduction].** As maps from $B_U$ into $A$, $T$ differs from $L_{p_i}|_{B_U}$ by at most $2v+28000d\le3v$. Their squares differ by at most $3v(\|T\|+\|L_{p_i}\|)\le15v$ by inserting one intermediate multiplication on $B_U$. Thus the one-projection in $B_U$ differs from $Q_i|_{B_U}$ by less than $3\cdot10^7 v$. At $3\cdot10^7v<1$ its rank is at most one by injectivity of $Q_i$ on its range, if $B_i$ is scalar. Its rank is at least one: $Q_i p_i=p_i$, $\|Q_i\|\le320$, and $\|z_i-p_i\|\le14000d$ give $\|Q_i z_i\|\ge1-d-320\cdot14000d$. The same lower bound up to $6\cdot10^7v$ holds for the one-projection applied to $z_i$.

**⟨1⟩3 [deduction].** For $U=\{i,j\}$, $z_i+z_j=p_U$, hence $L^{\bullet}_{z_j}=I-T$. Its one-cluster is exactly the zero-cluster of $T$. Both endpoint dimensions are one, and t2-rank2 gives a $780000v$-isomorphism when $6v\le10^{-14}$. Shrinking $v$ to $\min(10^{-16},\tau/10^6)$ suffices. This avoids choosing and classifying an arbitrary idempotent of the two-vertex corner.

## 3. Computing coefficients of fixed Peirce and matrix identities

**⟨1⟩1 [deduction, certificate algorithm].** Use commutative nonassociative rational polynomials in a finite list of element symbols, one of which may be the ambient unit. Suppose a rational polynomial $W$ vanishes in every real unital Jordan algebra on every tuple satisfying a finite list of polynomial equations $r_i=0$. There is a terminating rational algorithm giving $C$ such that
\[
 \|W\|\le C(h+\max_i\|r_i\|)
 \tag{5}
\]
in any exactly unital working algebra of defect $h\le1$ on tuples of specified norm bounds $M_i\ge1$. The hypothesis here is **algebraic validity**, including on algebras with nilpotents. No identity relying on JB positivity may be passed to this algorithm as an algebraic identity.

Work in the free commutative nonassociative unital rational algebra. Enumerate polynomial substitutions in the Jordan word $J(u,v)=(u^2v)u-u^2(vu)$, together with the $r_i$, and multiply each such relation successively by arbitrary monomials with arbitrary bracketing along its path to the root. Take rational linear combinations, testing equality to $W$ by coefficient comparison. This enumerates the defining ideal. Indeed the quotient is the universal Jordan algebra on the specified relations. Scalar extension to $\mathbb R$ preserves both the Jordan identity (polarize in characteristic zero) and injectivity of rational vector spaces. Evaluating $W$ on the universal tuple after extension gives zero by hypothesis. This proves termination, even for an inconsistent nontrivial presentation (the zero algebra is allowed).

On each term of the certificate bound a monomial recursively by $2M_u M_v$ at a product and use the sum of absolute bounds for a polynomial. At a Jordan word use $h M_u^3 M_v$, and at a hypothesis use its supplied residual. Along the path of a relation multiply its bound by twice the sibling bound. Summing with absolute rational coefficients gives (5). Fix, for example, enumeration by increasing total binary encoding length with lexicographic ties. All searches below are finite in number. This method supplies computable coefficients with no search over Banach spaces or matrix ranks.

**⟨1⟩2 [deduction, input links].** Uniformly for unit $t\in E_{ij}$ and $p=p_i,q=p_j$, there is a coefficient computed by (5) such that
\[
 pt=t/2+O(d+h),\quad qt=t/2+O(d+h),\quad t^2=p+q+O(d+h).
 \tag{6}
\]
Here and below $O$ denotes a norm bound with coefficient given by the indicated operations. To spell out the computation, let $E=4L_pL_q$. The identities $E^2=E$, $(L_p-\frac12)E=(L_q-\frac12)E=0$ on an auxiliary unit-ball variable are algebraic for orthogonal idempotents, by the joint Peirce decomposition (accepted t2-links, step 1, using HOS (2.70)). Use (5) with relations $p^2-p,q^2-q,pq$, each of residual at most $d$. For $\|4(E^2-E)\|\le1/2$ the binomial estimate in t2-links gives $\|H-E\|\le4(2\|E\|+1)\|E^2-E\|$, with $\|E\|\le16$. Thus $t=Ht$ gives the first two relations. The algebraic Peirce rule gives $t^2=G(L_p)t^2+G(L_q)t^2$ under these two additional exact relations. Apply (5), then replace each $G$ by $Q$ with error at most $v$ per operator as in §2. Scalarity writes $Q_i t^2=A p$, $Q_j t^2=B q$ with $|A|,|B|\le 320(1+h)/(1-d)\le1000$ in our smallness range. Hence $t^2=A p+Bq+O(a)$. Expanding $[L_t,L_{t^2}]p$ with this substitution and the first two relations gives $(A-B)t/4+O(a)$, while the commutator is at most $2h$. All errors here can be computed by telescoping the displayed products with the norm bound $2$ (one can equivalently use (5) after collecting the scalar coefficients). Since $\|t\|=1$, this gives $|A-B|=O(a)$. The square bounds $1-h\le\|t^2\|\le1+h$ and $1-d\le\|p+q\|\le1+d$ now give $||A|-1|=O(a)$. The sign must be positive once these errors are $<1/10$ and $\|t^2-A(p+q)\|<1/10$, $d,h<1/100$: if $A<0$, the square of $\sqrt{-A}(p+q)$ cancels $A(p+q)$ up to $|A|d$. This violates the square-sum lower bound with left side $\|t^2\|\ge1-h$. These estimates give (6) with $O(a)$ in the last formula (and with $O(d+h)$ there as well, since $v=D h$ and $R,D$ are fixed). Numerical coefficients in the remainder of this note may instead be computed throughout in units of $a$.

Here is a numerical ledger in terms of just the returned polynomial certificates. Take $c_0\ge1$ bounding the errors for $E^2-E$ and the two half-eigenvector identities on $E$ in units of $a$. Impose $c_0a\le1/8$. Then $c_1=331c_0$ bounds the half-eigenvector errors on $t$ in the same units. Let $c_2$ be the certified coefficient of the square decomposition plus $4$, so $\|t^2-Ap-Bq\|\le c_2 a$. In $[L_t,L_{Ap+Bq}]p$, replacing $(Ap+Bq)p$ by $Ap$ costs at most $2000d$ before multiplying by $t$. Replacing $pt$ by $t/2$ and then $(Ap+Bq)t$ by $(A+B)t/2$ costs in total at most $10000c_1a$, including the analogous substitution in $A(pt)$. Changing $t^2$ to $Ap+Bq$ in the commutator costs at most $16c_2a$. Thus take $c_3=4(4002+10000c_1+16c_2)$ for $|A-B|/a$, $c_4=c_2+2c_3$ for $\|t^2-A(p+q)\|/a$, and $c_5=1001+c_4$ for $||A|-1|/a$ by the reverse triangle inequality. Requiring $(1+c_4+c_5)a\le1/100$ suffices for the sign test. The square estimate in (6) then has coefficient $c_4+2c_5$ in units of $a$.

**⟨1⟩3 [deduction].** For $p_U$ containing $i,j$, $L_{p_U}t=t+O(a)$. Apply (5) to $(p_U-p-q)t=0$ under the orthogonal idempotent relations for $p,q,p_U-p-q$ and the half-eigenvector relations in (6). The third idempotent is allowed to be zero. In exact algebras the mixed $p,q$-space is annihilated by that third idempotent. The hypotheses on the indicators have residual at most $d$ and their norms are at most two. Thus (1) gives $Q_Ut=t+O(a)$. These statements hold for every choice in the dictionary corner constructions.

## 4. A finite real-algebraic threshold for a triangle

**⟨1⟩1 [deduction].** Fix $k=1,2,4,8$, put $n=3+3k$, and let $J=H_3(K)$ for the corresponding standard coefficient algebra. Use the signed-unit multiplication table of $K$. Write $|x|=\max_i|x_i|$ in coordinates. Equip the target $B_U$, $|U|=3$, with an Auerbach basis, so $|x|\le\|x\|\le n|x|$. Such a basis is obtained by maximizing the absolute determinant of $n$ vectors in the norm unit ball: replacing a basis vector shows that every dual coordinate has norm at most one. Let $c$ denote its product table for the corner product, $e$ its unit, $z_i=Q_Up_i$, and $w_{ij}=Q_Ut_{ij}$ for a unit vector on each edge. All coordinates of this data are at most two in absolute value after reducing $a$ as in §3 (for $w$, use its distance to $t$). Every coefficient of $c$ has modulus at most two.

Use the following finite family $\mathcal D_n(s)$ of constraints, where all norms in this list are coordinate maxima. The product table is symmetric, $e$ is its exact unit, and all the data have the bounds just given.

1. For $|x|,|y|\le1$, $|J_c(x,y)|\le s$. For arbitrary $x,y$ impose
   \[
   |x|^2\le4n|x^2+y^2|+s(|x|^2+|y|^2).
   \tag{7}
   \]
2. Impose $\sum z_i=e$, $|z_i|\ge1/(2n)$, $|z_i^2-z_i|\le s$, $|z_i z_j|\le s$ for $i\ne j$. Each coordinate of $G(L_{z_i})u\wedge z_i$ has modulus at most $s$ for every coordinate basis vector $u$. The wedge denotes all $2$-by-$2$ minors of the two indicated columns.
3. For each of the three edges impose $|z_i w_{ij}-w_{ij}/2|,\ |z_j w_{ij}-w_{ij}/2|,\ |w_{ij}^2-z_i-z_j|\le s$.

There is a computable $C_n$ such that actual data satisfy $\mathcal D_n(C_n a)$. For the Jordan word use $n^4v$. For (7), the dictionary gives $(1-v)|x|^2\le n|x^2+y^2|+vn^2(|x|^2+|y|^2)$, so $2vn^2$ suffices for $s$. For item 2 use §2, step 1, bilinearity and the corner comparison for distinct products. For the wedge use the bound in §2 on $G(L_{z_i})-Q_i$ on $B_U$ (at most $34v$ by its polynomial comparison). The image of $Q_i$ is $\mathbb R p_i$ and for unit $u$ its coefficient is at most $320/(1-d)$. Replacing $p_i$ by $z_i$ thus gives distance at most $34v+640\cdot14000d$ from the indicated line. Each minor is bounded by four times this error. Item 3 follows by (6), §3 step 3 and the corner comparison. In each substitution $\|xy-x'y'\|\le2(\|x-x'\|\|y\|+\|x'\|\|y-y'\|)$ gives the coefficient to use. Taking the maximum of the resulting coefficients yields $C_n$.

**⟨1⟩2 [deduction].** Every point of $\mathcal D_n(0)$ is algebraically isomorphic to $J$. Its algebra is unital Jordan. Item 2 gives three nonzero orthogonal idempotents summing to the unit, with scalar one-corners because $G(L_{z_i})$ is the exact one-projection. Item 3 makes them strongly connected. Use algebraic coordinatization exactly as in accepted t2-links, step 6 (HOS 2.8.9–19). The coefficient algebra has scalar self-adjoint part. A mixed element $x\ne0$ squares to $A z_i+B z_j$ and the Jordan commutator gives $A=B$, as in §3. Equation (7) excludes $A=0$ by $y=0$ and $A<0$ by $y=\sqrt{-A}(z_i+z_j)$. Hence the coefficient algebra satisfies the positive scalar norm hypothesis of HOS 2.7.8, as checked in t2-links, step 6. The dimension fixes $K$. This establishes the marked identification without assuming that arbitrary products of dimension $n$ have that type.

**⟨1⟩3 [deduction, explicit decision problem].** Put $L=20n^4$, $\rho=\tau/(100Ln)$. In the standard matrix coordinates use $|z|$ also for the coordinate maximum on $J$. They satisfy $|z|\le\|z\|_J\le n|z|$; the basis elements have norm one and each coefficient is bounded by the JB norm (row-square argument of t2-reset-bijective, step 8.2, valid over all four fields). For input $s$, test the following sentence over the reals:
\[
 \forall (c,e,z,w)\in\mathcal D_n(s)\quad\exists W:\mathbb R^n\longrightarrow\mathbb R^n
\]
where $W$ is a real matrix, $W1_J=e$, and
\[
 \tfrac1{4n^2}|x|\le |Wx|\le 8n^2|x|,\qquad
 |c(Wx,Wy)-W(x\circ y)|\le\rho \quad(|x|,|y|\le1).
 \tag{8}
\]
The norm comparisons are imposed homogeneously. The sentence uses only polynomial equations and inequalities over the rationals, since coordinate maxima are finite. Real quantifier elimination decides it. For example, test $s=2^{-j}$ for $j=1,2,\ldots$ and use the first yes. Equivalently a single elimination retaining $s$ computes the feasible interval; rational dyadic bisection then suffices. The exact tables of $J$ have coefficients in $\frac12\mathbb Z$. The only external algorithm needed is the standard decision procedure for real closed fields. [Collins, real quantifier elimination](https://doi.org/10.1007/3-540-07407-4_17)

Here is why this procedure terminates. At an exact datum take any isomorphism $W$ from step 2. In target coordinate norm, (7) gives $|u^2|\ge |u|^2/(4n)$ and the table bound gives $|u^2|\le2n^2|u|^2$. Testing $W$ on extremizers of $|Wx|$ for $\|x\|_J=1$, as in (4), gives maximum $\le4n$ and minimum $\ge1/(2n^2)$. Thus $W$ satisfies the coordinate bounds in (8) with a factor of two to spare. Its product error is zero. At nearby data correct $W$ by $x\mapsto \ell(x)(e_{\rm new}-e_{\rm old})$ for a fixed coordinate functional with $\ell(1_J)=1$. All strict bounds persist by continuity on finite cubes, and the unit is now exact. A failure at every dyadic $s\downarrow0$ would have a coordinate-convergent subsequence of bad data since all entries lie in $[-2,2]$. Its limit belongs to $\mathcal D_n(0)$ (test each universal inequality at fixed arguments). The map just constructed works throughout a neighborhood of that limit. This proves termination of the specified decision procedure; compactness alone would not have specified any computable test.

**⟨1⟩4 [deduction].** For actual data with $C_n a\le s$, use any solution of (8). This is an explicit finite semialgebraic construction of the coarse map in the supplied coordinates (a sample point in the feasible set of matrices works, relative to the given real data). It has product error $g\le n\rho$, $m_0\ge1/(4n^3)\ge1/L$, and $M\le8n^3\le L$ for the genuine norms. By (4) both norm errors are at most $L(v+g)$. Taking $v\le\tau/(100L)$ gives a unital $\tau$-isomorphism. The B-reset now gives the accepted linear output. No presentation of the target norm by a semialgebraic function was used.

## 5. Whole-column extension with a computable linear coefficient

**⟨1⟩1 [deduction, rank test].** Write $P=p_S$, $q=p_j$, $p=p_i$ and put $r=\alpha^{-1}Q_Sp$. The source is associative Hermitian matrix type by the upstream dimension comparison in t2-blocks, step 2 ($k=1,2,4$ when a fourth vertex exists). By §2 and the given $a$-isomorphism, $\|r\|\le3$ and $\|r^2-r\|\le(5v+9a)/(1-a)\le20a$. For a real eigenvalue $\lambda$, its distance to $\{0,1\}$ is at most $2|\lambda^2-\lambda|$ (the farther endpoint is at distance at least $1/2$). Its cut $r'$ at $1/2$ therefore satisfies $\|r-r'\|\le40a$. In particular $\|\alpha(r')-p\|\le100a$. For $a\le10^{-12}$, $r'\ne0$.

For a source contraction $y$, in ambient product,
\[
 \|\alpha(r'\circ y)-p\,\alpha(y)\|\le a+4v+400a\le405a .
\]
Apply this twice using $\|r'\circ y\|\le1$ and $\|L_p\|\le2$. Thus $\|\alpha G(L_{r'})y-G(L_p)\alpha y\|\le 7\cdot405a$. By §2 the last polynomial may be replaced by $Q_i$ with additional error $\le2v$. On $r'H_m(K)r'$ this proves $\|\alpha y-Q_i\alpha y\|\le3000a\|y\|$. The lower bound for $\alpha$ forces $Q_i\alpha$ injective on that compression, whose dimension is consequently one. This proves rank one uniformly in the initial $i$, and permits every choice of the two anchors in the accepted formula.

**⟨1⟩2 [deduction, local algebraic presentation].** Write $\widehat F$ for the accepted formula before the outer $Q_{S\cup\{j\}}$. The following finite list of presentations suffices for all product tests, over each of $\mathbb R,\mathbb C,\mathbb H$. Use $3\le l\le10$, old matrix basis symbols $b_\nu$ of $H_l(K)$, their diagonal sum $g$, first diagonal $b_1$, and symbols $q,t,P$. Impose the following relations, as polynomials with rational coefficients:
\[
 b_\nu b_\mu=\textstyle\sum c^\sigma_{\nu\mu}b_\sigma,\quad
 q^2=q,\quad qb_\nu=0,\quad
 b_1t=qt=t/2,\quad t^2=b_1+q.
 \tag{9}
\]
Also impose $P^2=P$, $Pq=0$, $P b_\nu=b_\nu$. All these have residual $O(a)$, with computable coefficients. Indeed choose **any** rank-$l$ old projection containing both anchor vectors and a basis there starting with those anchors. Represent its $b_\nu$ by $\alpha$ of the actual matrix units with standard coefficients. They have norm at most two. The first relations cost $a+4v$, and $q b_\nu$ is bounded by $1000v$ by (3). The relations on $t$ follow from §3 and the substitution $b_1=\alpha(r')=p+O(a)$. The relations on $P$ follow from the reset diagonal, §1 step 1 and $b_\nu\in B_S$. No assertion about a small-dimensional *target* is being made.

For an input $X\in H_{l+1}(K)$ define the rational vector-valued polynomial $f_X$ by the unprojected column expression of t2-blocks with the old map given by $b_\nu$, $q$ its last unit, and $t$ its real first-to-last link. This is linear in $X$. For the standard real basis inputs all its coefficients are rational, including in the quaternionic case. Explicitly put $s'=e_{12}+e_{21}$, $t'=e_{1,l+1}+e_{l+1,1}$, $\diamond=2\circ$, and split the column as $Z_b+Z_p$ off and on the first old row. With $\beta$ the basis map from the old matrix space,
\[
 f_X=\beta(x)+\lambda q+\beta(Z_b\diamond t')\diamond t+
           \beta(s')\diamond\big(\beta((Z_p\diamond s')\diamond t')\diamond t\big).
 \tag{10}
\]

**⟨1⟩3 [deduction, universal identities].** For every real unital Jordan algebra satisfying (9) and the $P$ relations, and for all local inputs $X,Y$,
\[
 f_X f_Y=f_{X\circ Y},\qquad (P+q)f_X=f_X .
 \tag{11}
\]
For a further variable $y$ with $gy=qy=0$ we also have $y f_X=0$. These are algebraic assertions.

To verify them, the old basis map is a homomorphism. If it is zero, $b_1t=t/2$ gives $t=q=0$ and all $f_X$ vanish. Otherwise it is injective by simplicity of the old matrix algebra (multiplying by Peirce projections isolates a nonzero entry in an ideal, and its products give a diagonal unit and then all entries). Since $q$ annihilates the old matrices and $t$ is mixed for $b_1,q$, $q$ is nonzero and the old real star links together with $t$ are a coordinatizing star in the algebraic one-corner of $g+q$. In particular $gt=t/2$ since $g-b_1$ annihilates the mixed space. Apply the algebraic construction HOS 2.8.10–19 used in t2-blocks, step 3. Here the old copy may be a proper subalgebra of the old corner. For clarity, take the **full** old one-corner of $g$ and coordinatize it on the old star. Restriction of the larger coefficient families to the old ordered edges is a bijection onto the coefficient families of this full old corner: evaluation on $(1,2)$ in both cases is a bijection to the very same joint mixed space; the symmetries agree on old entries. It preserves product and involution by the old third index in HOS (2.88)–(2.89). The specified old matrix copy embeds its coefficient families into the full old families, by the same star symmetries, edge reversal and third-index product. Thus its coefficient algebra $K$ embeds into that of the enlarged corner, taking $1$ to the prescribed real family. Applying this coefficient embedding entrywise gives a homomorphism from $H_{l+1}(K)$ extending the old copy and taking $t',q'$ to $t,q$. The diagonal entries agree by the old-edge reconstruction in HOS 2.8.18. Formula (10) agrees with this homomorphism: the two doubled products move the other column entries to the first old column and back; the four moves on the first entry go through $(2,l+1),(2,1),(2,l+1),(1,l+1)$. Ordinary multiplication by real matrix units moves the entries and their adjoints without changing the coefficients. This proves the first identity. Since $P-g$ is an idempotent orthogonal to $g+q$, it annihilates its one-corner, which proves the second. Finally $(g+q)y=0$, so $y$ annihilates that same one-corner by the algebraic Peirce rule. The proof uses no norm, finite dimension or formal reality of the target; this point is needed to invoke (5).

**⟨1⟩4 [deduction, coefficient computation].** Run (5) for (11) on every ordered pair of standard basis inputs and every single basis input; run it also for $yf_X=0$ with the two extra relations. Take the maximum of the resulting estimates. For the last family take $\|y\|\le4$, $\|gy\|,\|qy\|\le2000a$ (verified below). Bounds for the other premises are those of step 2. Each polynomial search terminates by step 3. The matrix coordinate coefficients of contractions are at most one. A matrix space in this list has at most $11+4\binom{11}2=231$ basis elements. Multiplication by $231^2$ bounds the passage from basis tests to any two contractions. Denote the resulting coefficient, increased to at least one, by $C_0$. Thus the local product, support and remainder errors are at most $C_0a$. All tests involve only fixed rational tables.

Here are the global tests for the unprojected map.

* On two old inputs its product defect is at most $a+4v$; a scalar last diagonal and an old input have product at most $1000v$ by (3). The last diagonal square costs at most $d$.
* Any two column vectors together with the anchors span an old subspace of rank at most four. Extend it to rank at least three, and use (11). The same test includes a column and the last diagonal.
* For old $x$ and column $Z$, take $g'$ containing the anchors and that column vector, of rank between three and five. Let $f'$ project onto the sum of its range and $x$ of its range, of rank at most ten. Put $x_f=f'xf'$. Then $x_f$ is a contraction when $x$ is, and $(x-x_f)g'=g'(x-x_f)=0$. Write $y=\alpha(x-x_f)$, of norm at most four. For the **smaller** local test with $g=\alpha(g')$, $\|gy\|\le2a+8v$, by the old map and the corner comparison, and $\|qy\|\le2000v$ by (3). The last polynomial test gives $\|y\widehat F(Z)\|\le C_0a$. In the **larger** test multiplication of $x_f$ and $Z$ is respected within $C_0a$. Their source product is the same as $x\circ Z$. The fixed-coordinate formula on each compression equals the global formula on its inputs since both anchor vectors are present. This treats the unbounded-rank remainder explicitly.

Each of the three global components (old, last diagonal, full column) is a contraction on the source unit ball. Consequently their nine pair tests give unprojected product error at most $9(2000+2C_0)a$. The norm of $\widehat F$ is at most $276$ by the accepted column norm calculation. For each column, step 3 gives residual at most $C_0a$ for multiplication by $P+q$ minus identity; for an old image it is at most $1002v$ by (3) and §1 step 1, and for the last diagonal it is at most $d$ by the diagonal inclusion. Thus (1) gives
\[
 \|F-\widehat F\|\le B a,\qquad B=2000(C_0+2000+3\cdot276).
\]
Here $F=Q_{S\cup\{j\}}\widehat F$ is exactly the accepted map. Its norm is at most $M_*=10^5$, and its unit is exact, by t2-blocks, step 4. In the prescribed corner product its multiplicative error is bounded by $C_*a$, where one computable coefficient is
\[
 C_* = 9(2000+2C_0)+(1+2(M_*+276))B+M_*^2 .
 \tag{12}
\]
The three terms account respectively for unprojected multiplication, changing the map, and changing the target product.

**⟨1⟩5 [deduction, coarse lower norm].** A small product error in (12) also controls the norm distortion uniformly. Put $g_*=C_*a$. For any two source contractions $s,u$, replacing the three products in $U_su=2s(su)-s^2u$ gives
\[
 \|F(U_su)-U_{F(s)}F(u)\|\le E_*=3(1+2M_*)g_* .
\]
The target quadratic operator at $F(s)$ has norm at most $12M_*^2$, by its formula and the bound two on the corner product. Also $\|F(q')\|=\|Q_{S\cup\{j\}}q\|\ge1/2$ by §2. For every source rank-one projection $r_0$ there is a self-adjoint unitary $s$ with $U_s r_0=q'$: adjust the phase of a spanning unit vector so its inner product with the last unit vector is real, then reflect in the hyperplane perpendicular to their difference (use identity when the difference vanishes). The same reflection formula acts on right quaternionic vectors. If $E_*\le1/4$, we obtain $\|F(r_0)\|\ge1/(48M_*^2)$. For any source Hermitian $X$ of norm one, take a rank-one spectral subprojection for an eigenvalue of absolute value one. Then $U_{r_0}X=\pm r_0$. A second application of the quadratic estimate, with $E_*\le1/(96M_*^2)$, gives
\[
 \|F(X)\|\ge (1152 M_*^4)^{-1}.
\]
Thus (4) gives both norm errors at most $1152 M_*^4(v+g_*)$. For example, impose
\[
 a\le\frac{\tau}{10^5 M_*^4(1+C_*)}
\]
in addition to the upstream assumptions and the preliminary smallness tests in §§1–3. This implies all the numerical conditions in this step. The dimension identity in t2-links implies surjectivity. The bound applies to each reset independently of $m$ and the extension depth.

**Status.** Formula (12) defines a computable number by finite rational polynomial-identity searches. Neither those certificates nor the triangle quantifier eliminations have been numerically evaluated here. The exact proofs establish termination, and (5) verifies a returned coefficient using only expansion and rational arithmetic.

## 6. A structural replacement for the Albert cofactor bound

**⟨1⟩1 [deduction].** In $J=H_3(\mathbb O)$ let $p_i$ be the diagonal units and $u_{ij}(c)$ the self-adjoint matrix with ordered $(i,j)$ entry $c$. Let $G$ be the group of all real Jordan automorphisms. It is compact: each automorphism is isometric by successive squares applied to it and its inverse, and product preservation is a closed condition in the compact group of linear norm isometries. Write $\operatorname{tr} x$ for the sum of its diagonal entries. It is invariant since $\operatorname{Tr}_{\mathbb R} L_x=9\operatorname{tr}x$. To see this, $L_{p_i}$ has eigenvalue one on its diagonal line and $1/2$ on the two incident eight-dimensional edges; each edge multiplier has zero diagonal blocks on the six Peirce spaces. We prove that every $g\in G$ is a product of exponentials $\exp [L_a,L_b]$ with total $\sum\|a\|\|b\|\le9\pi<30$. Inner commutators are derivations by the polarized Jordan identity (the constant-term identity in t2-reset-bijective, step 2), hence all these exponentials are isometric automorphisms.

**⟨1⟩2 [deduction, moving the diagonal].** For $h_{ij}=p_i-p_j$ and $w=u_{ij}(c)$ with $|c|=1$, the generator $D=[L_{h_{ij}},L_w]$ satisfies $Dh_{ij}=-w$, $Dw=h_{ij}$ and $D(p_i+p_j)=0$. This follows from $w^2=h_{ij}^2=p_i+p_j$, $wh_{ij}=0$. Both generators have norm one as elements of $J$. Their exponential rotates the plane spanned by $h_{ij},w$ by the prescribed angle. It preserves the joint block decomposition for $p_i+p_j$ because it fixes that idempotent and is an automorphism. In particular its action on the two-by-two compression commutes with compression, and the remaining diagonal unit is fixed.

Let $p=g(p_1)$ have diagonal entries $d_i$. Its trace is one and idempotence gives
\[
 |p_{ij}|^2+|p_{ik}|^2=d_i(1-d_i),\qquad |p_{ij}|^2=d_id_j
\]
for distinct indices; the second formula follows by adding rows $i,j$, subtracting row $k$, and using the trace. In particular $0\le d_i\le1$. In the $(i,j)$ compression write $p$ as $(d_i+d_j)(p_i+p_j)/2+(d_i-d_j)h_{ij}/2+|p_{ij}|w$, choosing the phase of $w$ to match the entry (any unit when zero). The last two coefficients have Euclidean length $(d_i+d_j)/2$. One rotation of angle at most $\pi$ thus puts the full two-coordinate diagonal mass into $i$ and makes the $j$ diagonal zero. The row equations force the entire $j$ row and column of the transformed idempotent to vanish. Use pairs $(1,3),(1,2)$ to move $g(p_1)$ to $p_1$. The transformed $g(p_2)$ now belongs to the one-corner of $p_2+p_3$ by orthogonality. One further rotation in $(2,3)$ moves it to $p_2$ while fixing $p_1$. The third diagonal unit is then fixed as well. This costs at most $3\pi$.

**⟨1⟩3 [deduction, the frame stabilizer].** A frame-fixing automorphism acts on the three ordered edges $12,23,13$ by real orthogonal maps $A,B,C$ of $\mathbb O$, since $u_{ij}(x)^2=|x|^2(p_i+p_j)$. Doubling the product of successive edges gives
\[
 C(xy)=A(x)B(y).
 \tag{13}
\]
Every plane rotation on edge $12$ is implemented at cost its angle: for orthonormal octonions $u,v$ use $[L_{u_{12}(u)},L_{u_{12}(v)}]$. It fixes each diagonal unit and acts on that edge by $x\mapsto\langle v,x\rangle u-\langle u,x\rangle v$, by the same-edge product formula. Thus an arbitrary element of $SO(8)$ on this edge costs at most $4\pi$, using the real orthogonal two-plane normal form (pair minus-one lines).

For clarity, $A$ in (13) has positive determinant. Otherwise use the preceding rotations to change it to octonion conjugation, which has determinant $-1$. Then $B=C$ by (13) at $x=1$ and $B L_x B^{-1}=L_{\bar x}$ for **octonion left multiplication**. Here are the details excluding such an orthogonal $B$. Any endomorphism commuting with every octonion left multiplication has the form $y\mapsto yc$, by evaluating at $1$, with $x(yc)=(xy)c$. This forces $c$ real. Indeed write $c=u+v\ell$ in $\mathbb H+\mathbb H\ell$; the rules $x(v\ell)=(vx)\ell$ and $(v\ell)x=(v\bar x)\ell$ for $x,v\in\mathbb H$ give $(vj)i=v(ij)$ on using $x=i,y=j$. Hence $v=0$. Using $x=\ell$ and $y=i,j$ then forces $\bar u$ to commute with $i,j$, so $u$ is real. For seven orthonormal imaginary units the seven left multiplications square to $-I$ and anticommute. This follows by polarizing $L_x^2=L_{x^2}$ (alternativity). Their ordered product is invertible and commutes with all seven, hence with every left multiplication, and so is a nonzero real scalar operator. Conjugation by the proposed $B$ would change its sign, which is impossible.

We may now correct $A$ to $I$ at cost $4\pi$. Equation (13) yields $B=C$ commuting with every left multiplication, hence $B=C=\pm I$. The remaining minus sign is implemented at cost $2\pi$ by $\exp(2\pi[L_{h_{12}},L_{u_{12}(1)}])$. The generator rotates the $h_{12},u_{12}(1)$ plane with speed one and kills vectors on edge $12$ perpendicular to $u_{12}(1)$: their products with $h_{12}$ and $u_{12}(1)$ vanish. On edges $23,13$ it sends $u_{23}(x)\mapsto u_{13}(x)/2$, $u_{13}(x)\mapsto -u_{23}(x)/2$ by the doubled-edge product with real coefficient one. This proves the claimed total cost $3\pi+4\pi+2\pi$.

**⟨1⟩4 [deduction, diagonalization].** Every single $x$ is diagonal under $G$. On its compact orbit maximize $\sum \lambda_i x_{ii}$ for any fixed pairwise distinct real $\lambda_i$. If an entry $(i,j)$ at a maximizer were nonzero, choose $w$ aligned with it. In the rotation of step 2 the coefficient of $h_{ij}$ has derivative $|x_{ij}|$ at angle zero; the trace of the compression and the other diagonal entry are fixed. The resulting nonzero derivative contradicts maximality. On the diagonal, $G$ contains every permutation (rotations of angle $\pi$ at $h_{ij},u_{ij}(1)$ swap $p_i,p_j$). Its diagonal-pointwise stabilizer separates the off-diagonal entries by signs: the $2\pi$ rotation in step 3 fixes the edge of its own pair and negates the other two. Thus the fixed subspace of these sign changes is precisely the diagonal.

**⟨1⟩5 [deduction, constants].** Use $b_0=\|B_0\|$ and $D_0=D(B_0)$ for a symmetric unit-normalized perturbation in t2-reset-bijective, step 1 (these symbols here are independent of the working-corner coefficients). For one exponential of cost $c$, the argument in that node, steps 2 and 4, gives a correction killing the unit, of norm $\le4c b_0$, and residual $\le27c D_0$ between $B_0$ and its translate modulo a coboundary. For a product of exponentials, telescope the translates; isometric conjugation preserves the norms and commutes with the coboundary. Thus the two bounds add along the product. Averaging over $G$ as in step 4 gives a $G$-invariant $C$ and a $T_0$ killing the unit with
\[
 \|T_0\|\le120 b_0,\qquad
 \|B_0+dT_0-C\|\le810 D_0,\qquad \|C\|\le b_0,\quad D(C)\le D_0 .
\]
By step 4 above, $C$ maps diagonal input pairs to diagonal outputs and restricts there permutation-equivariantly. The diagonal calculation of accepted t2-reset-bijective, step 5.1, therefore applies verbatim to $D_3$. It gives $U$ killing the unit, $\|U\|\le2b_0$, with diagonal bilinear error $\|C-dU\|\le4D_0$. Permutation equivariance makes its extension $\widetilde U x=\alpha x+\beta(\operatorname{tr}x)e/3$ equivariant on the full algebra. Step 4 above gives $\|\widetilde U\|=\|U\|$ and the same $4D_0$ bound on every diagonal value $(x,x)$ of $C-d\widetilde U$ for $\|x\|\le1$. Real polarization doubles this bound for two unit inputs. Taking $T=T_0-\widetilde U$ gives
\[
 Te=0,\qquad \|T\|\le122 b_0,\qquad
 \|B_0+dT\|\le818D_0.
\]
Thus $k=10^3$ works for one Albert block. With the accepted classical and spin constants take $k=10^4$ before the direct-sum step. That step gives $\max(4+52k,45+271k)<10^7$. All subsequent steps of the accepted B-reset use only this constant. The resulting common radius is $10^{-18}$ and the common output coefficient is $4096\cdot10^7$, also for sums containing Albert blocks. This improvement alone does not determine the N2 threshold.

## Scope of the threshold

[Deduction] For use in the accepted assembly, intersect the listed working bounds in $h$ with those for the upstream diagonal and link steps and both resets, with the factor $h=20\varepsilon$ as there. The last three stages above impose only finitely many computable conditions independent of all ranks. The triangle construction gives a computable coarse radius; it makes no linear stability assertion before the reset. The accepted t3-theorem, step 1, also minimizes over $\eta_1$ and $\delta_1/(485R_B)$ from t3-no-albert. The improved exceptional **reset** constant does not supply those **exclusion** radii. A numerical value for the entire N2 or N3 interval is outside these deductions.
