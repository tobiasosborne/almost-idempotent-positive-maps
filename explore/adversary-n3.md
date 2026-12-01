# Adversary for positive JB factorization

**[Open]** No counterexample to N3. The strongest attack on a signed decoder below excludes **every power-law repair estimate** based on its norm alone. It does not yield a positive almost-idempotent with this obstruction. Two candidate families do admit linear-error factorizations: arbitrary stochastic mixtures of identity and transpose between matrix blocks, and maps factoring positively through a classical system. Neither result assumes N2.

Norms below are on self-adjoint inputs. The full defect bound implies the self-adjoint bound used here. $K,\eta_K$ are the universal constants of Theorem 3 in the local *Almost-Idempotent Stochastic Maps via Kitaev Factorization*, `refs/aism-paper/main.tex`. We use its stochastic descent estimates labelled F2 and F3 in the source. All other estimates below have direct proofs.

## 1. A necessary test against every choice of model

**[Derived] ⟨1⟩1.** Let $P$ be the dictionary spectral idempotent, $R=\operatorname{ran}P$, and $r=\|P-\Phi\|$. Suppose both composition errors for $D=\Delta,\ U=\Upsilon$ are at most $t<1$. Write $T=UD$ and $s=r+t+t/(1-t)$. If $s<1$, then $\dim J=\dim R$, and $U|_R:R\to J$ is a positive unital bijection with
\[
 (1-r-t)\|x\|\le\|Ux\|\le\|x\| .
\]
In particular this positive almost-isometry on the inherited order must have a positive unital extension to the ambient matrices.

*Proof.* The Neumann series gives $\|T^{-1}-I\|\le t/(1-t)$. Thus $D$ is injective and $Q=DT^{-1}U$ is a unital projection onto $D(J)$ with $\|P-Q\|\le s$, by contractivity of the legs. On $R\cap\ker Q$ and $D(J)\cap\ker P$, the difference of projections acts as the identity up to sign. Both intersections vanish for $s<1$, giving equality of dimensions by the two injections. On $R$, $\|DUx-x\|\le(r+t)\|x\|$, giving the displayed inequalities and bijectivity. The inverse $T^{-1}$ can be signed even for a two-state stochastic $T$, so this construction supplies no positive idempotent on the ambient algebra. ∎

**[Derived] ⟨1⟩2.** A frame of $q$ idempotents in any feasible $J$ requires $q(1-t)\le\dim H$. For each nonzero frame member $p_i$, the effect $D p_i$ is positive with $\|D p_i\|\ge\|UDp_i\|\ge1-t$. Its unnormalized trace is at least $1-t$. Summing and using $\sum_i Dp_i=I_H$ gives the bound. A trace or rank obstruction must identify a lower bound for the frame size of *every* feasible range model.

**[Failed attack, compressed spin] ⟨1⟩3.** In `nodes/s-spin.tex`, steps ⟨1⟩1–3, the compressed Clifford matrices give positive unital $D,U$ through $S_{2k}$ with $DU=\Phi$ and $UD(a,v)=(a,(1-1/(2^k-1))v)$. Thus the reverse error is exactly $1/(2^k-1)$ even though $S_{2k}$ has no faithful representation on the given hyperplane. Exact representation dimension cannot replace the frame bound in ⟨1⟩2.

## 2. Inconsistent transpose choices across arbitrarily many matrix blocks

**[Derived, restricted theorem] ⟨1⟩4.** Let $B=\bigoplus_{i=1}^m H_d(\mathbb C)$, with the maximum operator norm. On this space let
\[
 (Lx)_i=\sum_j (a_{ij}x_j+b_{ij}x_j^{\mathsf T}),\qquad
 a,b\ge0\ \text{entrywise},\qquad \sum_j(a_{ij}+b_{ij})=1 .
\]
No consistency of signs around cycles is assumed. Suppose $\|L^2-L\|\le\eta$, $2\eta\le\eta_K$, $2K\eta\le 1/128$. Then $L$ has positive unital legs through a direct sum of real and complex Hermitian matrix factors, with both composition errors at most $48K\eta$. The same bounds hold for the map on $M_{md}$ obtained by extracting the diagonal blocks, applying $L$, and including its output. They are uniform in $m,d$. Simultaneous changes of matrix coordinates in each block preserve the conclusion by conjugation.

**⟨2⟩1. Detect the defect on the two sheets.** For $d\ge2$ let
\[
 C=\begin{pmatrix}a&b\\ b&a\end{pmatrix}
\]
on $\ell_\infty^{2m}$ and let $\tau$ swap its two sheets. Then $C$ is stochastic, $C\tau=\tau C$, and $\|C^2-C\|\le 2\eta$. Indeed, write the diagonal and off-diagonal blocks of $C^2-C$ as $c,e$. Correspondingly $L^2-L$ has coefficients $c_{ij}x_j+e_{ij}x_j^{\mathsf T}$. For a fixed row $i$, testing signed copies of $I_d$ gives $\sum_j|c_{ij}+e_{ij}|\le\eta$. Testing signed copies of $\mathrm i(E_{12}-E_{21})$, a norm-one Hermitian matrix negated by transpose, gives $\sum_j|c_{ij}-e_{ij}|\le\eta$. The row sum of $C^2-C$ is $\sum_j(|c_{ij}|+|e_{ij}|)$ in absolute-value norm, bounded by the sum of those two tests. For $d=1$ the ordinary stochastic factorization of $a+b$ applies directly.

**⟨2⟩2. Make the stochastic factorization equivariant.** Put $\kappa=2K\eta$. Theorem 3 and F2–F3 give stochastic $A:\ell_\infty^k\to\ell_\infty^{2m}$ and $M:\ell_\infty^{2m}\to\ell_\infty^k$ with
\[
 \|AM-C\|\le\kappa,\qquad \|CA-A\|\le2\kappa,\qquad
 \|MA-I\|\le3\kappa/(1-3\kappa)\le4\kappa .
\]
In particular $\|MC-M\|\le5\kappa$, by inserting $MAM$. The stochastic matrix $S=M\tau A$ obeys $\|S^2-I\|\le7\kappa$: replace the middle $AM$ by $C$ at cost $\kappa$, commute $\tau$ through $C$, and bound $\|MCA-I\|\le 2\kappa+4\kappa$.

For clarity, any stochastic $S$ with $u=\|S^2-I\|<1/2$ lies within $2u$ of a permutation involution $\sigma$. Each diagonal entry $(S^2)_{ii}\ge1-u/2>1/2$ makes $F_i=\{j:S_{ji}>1/2\}$ nonempty. The $k$ disjoint nonempty sets $F_i$ partition the $k$ indices into singletons $j(i)$. Since $(S^2)_{ii}=\sum_j S_{ij}S_{ji}$, the mass outside $j(i)$ in row $i$ is at most $2(1-(S^2)_{ii})\le u$. Hence $S_{i,j(i)}>1/2$, giving $j(j(i))=i$ and the asserted row-norm estimate.

Take $\sigma$ so $\|S-\sigma\|\le14\kappa$. Since $\|\tau A-AS\|\le3\kappa$ (insert $C\tau A$) and $\|M\tau-SM\|\le6\kappa$ (insert $M\tau C$), the stochastic maps
\[
 A'=(A+\tau A\sigma)/2,\qquad M'=(M+\sigma M\tau)/2
\]
intertwine the permutations exactly, with $\|A'-A\|\le8.5\kappa$ and $\|M'-M\|\le10\kappa$. Telescoping products of contractions gives $\|A'M'-C\|,\|M'A'-I\|\le24\kappa$.

**⟨2⟩3. Recover positive matrix-valued legs.** Apply these scalar matrices to tuples of elements of $H_d(\mathbb C)$. A stochastic map gives a unital positive map and row absolute sums still bound the amplified norm, by the triangle inequality. The fixed tuples for the operation “permute by $\tau$ and transpose every entry” are exactly $(x,x^{\mathsf T})$, isometrically order-isomorphic to $B$. On them $C$ acts as $L$. The analogous fixed tuples for $\sigma$ form a JB-algebra $J$ with coordinatewise Jordan product. Each two-cycle gives a copy of $H_d(\mathbb C)$ via $z\mapsto(z,z^{\mathsf T})$, and each fixed point gives $H_d(\mathbb R)$. Equivariance allows restriction of $A',M'$ to these tuples and gives the two asserted bounds. For the ambient block map, compose the legs with block inclusion and block extraction. Extraction after inclusion is the identity. ∎

**[Scope]** This treats a fixed transpose per block in compatible local coordinates and arbitrary scalar edge weights. General edge-dependent unitary conjugations and indecomposable positive matrix maps need a different argument.

## 3. Classical intermediate spaces, including noncommuting preparations

**[Derived, restricted theorem] ⟨1⟩5.** Suppose $\Phi=DV$ with positive unital $V:B(H)_{sa}\to\ell_\infty^n$ and $D:\ell_\infty^n\to B(H)_{sa}$. Under the smallness conditions of ⟨1⟩4 there are positive unital legs through a commutative JB-algebra with both errors at most $(16K+1)\eta$. The given $VD$ can be far from the identity. No model or completely bounded defect estimate for $\Phi$ is needed.

**⟨2⟩1.** Set $C=VD$, $F=C^2$. Then $\|C^3-C^2\|=\|V(\Phi^2-\Phi)D\|\le\eta$. Multiplication by $C$ and telescoping give $\|F^2-F\|\le2\eta$. Apply F2–F3 to $F$ to get stochastic $A,M$ as above with $\|AM-F\|\le\kappa,\ \|FA-A\|\le2\kappa,\ \|MA-I\|\le4\kappa$, where $\kappa=2K\eta$.

**⟨2⟩2.** Take $\Delta=DA,\ \Upsilon=MV$. Since $DFV=\Phi^3$, the forward error is at most $\kappa+2\eta$. Also $\|CA-A\|\le\|C(A-FA)\|+\|(CF-F)A\|+\|FA-A\|\le4\kappa+\eta$. The reverse error $\|MCA-I\|$ is at most $8\kappa+\eta$, giving the stated bound since $K\ge1$. ∎

**[Derived, every-model obstruction to a nonclassical intermediate] ⟨1⟩6.** Under the exact classical factorization hypothesis $\Phi=DV$ of ⟨1⟩5, *every* N3 competitor with both errors $t<1/6$ has commutative $J$.

**⟨2⟩1.** If the identity on $S_2$ is approximated by a positive unital composition through $\ell_\infty^k$, its error is at least $1/2$. In the first leg the $i$th coordinate is a state $(a,v)\mapsto a+\langle w_i,v\rangle$ with $|w_i|\le1$. In the second leg the coordinate atoms are sent to $(s_i,u_i)$ with $|u_i|\le s_i$ and $\sum_i s_i=1$. The vector-to-vector part $G=\sum_i u_iw_i^\mathsf T$ has $\operatorname{tr}G\le1$. Thus $\|I_2-G\|_{2\to2}\ge|\operatorname{tr}(I_2-G)|/2\ge1/2$. Testing spin inputs $(0,v)$ gives the same lower bound for the composition error.

**⟨2⟩2.** Every nonclassical finite-dimensional JB-algebra in the dictionary classification has $S_2$ as a positive unital retract. For a spin factor of vector dimension at least two, use an orthogonal two-plane and its projection. For $H_r(\mathbb F)$ of rank $r\ge2$ (including the Albert case $r=3$), take the real part of its leading $2$-by-$2$ corner. This is positive because the real leading block of a square $x^2$ is the real Gram matrix of the first two rows of Hermitian $x$, using $\langle z,w\rangle=\operatorname{Re}(z\bar w)$ entrywise. Its unital positive section sends $b\in H_2(\mathbb R)$ to $b\oplus(\operatorname{tr}(b)/2)I_{r-2}$; for $b\ge0$ this is the square of a real block-diagonal matrix. The order-unit identification $S_2\cong H_2(\mathbb R)$ sends $(a,(u,v))$ to the matrix with diagonal $(a+u,a-u)$ and both off-diagonals $v$. For a direct sum use the indicated nonclassical summand, sending all other output components of the section to the scalar state $a$ times their units. Projection back to that summand gives the retraction.

**⟨2⟩3.** For arbitrary competing legs $\Delta,\Upsilon$, let $T=\Upsilon\Delta$. Then $\Upsilon D V\Delta$ is within $t$ of $T^2$ and $\|T^2-I\|\le2t$. If $J$ had a nonclassical summand, composition with the two contractions of ⟨2⟩2 would approximate $I_{S_2}$ through a classical space at cost $3t$, contradicting ⟨2⟩1. ∎

**[Consequence, simplex family]** For the $n$-vertex simplex map on $H=\mathbb C^{n-1}$ of `nodes/s-simplex.tex`, steps ⟨1⟩1–2 give $\Phi=DV$, $\dim R=n$ and $r\le2/(n-2)$. For $n\ge256$ and $t<1/6$, ⟨1⟩1 and ⟨1⟩6 force $J=\ell_\infty^n$, so ⟨1⟩2 forces $t\ge1/n$. The same lower bound holds trivially for $t\ge1/6$. The simplex legs in that node attain $t=2/n$. Thus the obstruction applies to every model but vanishes at the same rate as the explicit factorization errors.

## 4. A stronger adversary for signed decoder repair

**[Derived, lower bound on repair from the norm alone] ⟨1⟩7.** For every $0<c\le1/2$ and integer $m\ge4/c^2$, put $N=2^m$. There is a unital real linear $T:(M_N)_{sa}\to S_m$ such that
\[
  \|T\|-1\le 2c^2\exp[-1/(2c^2)],\qquad
  \inf_{V\ {\rm positive,\ unital}}\|T-V\|\ge c/2 .
\]
In particular no bound $C(\|T\|-1)^\alpha$ with fixed $C,\alpha>0$ works for generic signed maps of this type.

**⟨2⟩1.** Identify the diagonal coordinates with $\epsilon\in\{-1,1\}^m$ and write $\mathbb E$ for the uniform average. On these coordinates set $Tf=(\mathbb E f,c\mathbb E[f\epsilon])$, and precompose with diagonal extraction. This fixes the unit. By the spin norm and sign duality, $\|T\|=\sup_{|w|=1}\mathbb E|1+c\langle w,\epsilon\rangle|$: maximize the scalar sign and the unit-vector pairing, use symmetry, then maximize over $|f|\le1$. For $Z=\langle w,\epsilon\rangle$, independence gives $\mathbb E e^{uZ}=\prod_j\cosh(uw_j)\le e^{u^2/2}$ by the power series. Markov's inequality at $u=z$ gives $\mathbb P(Z\ge z)\le e^{-z^2/2}$ for $z\ge0$. Since $\mathbb E Z=0$ and $Z$ is symmetric,
\[
 \mathbb E|1+cZ|-1
 =2c\int_{1/c}^\infty \mathbb P(Z>z)\,dz
 \le 2c^2 e^{-1/(2c^2)} .
\]
The integral bound uses $1\le cz$ on its domain.

**⟨2⟩2.** Write $V(1_\epsilon)=(a_\epsilon,u_\epsilon)$ on the diagonal atoms, with $\sum_\epsilon|u_\epsilon|\le\sum_\epsilon a_\epsilon=1$ by positivity and unitality. For the input $f_j(\epsilon)=\epsilon_j$, $Tf_j=(0,c e_j)$. The average over $j$ of the $j$th vector component of $Vf_j$ is at most
\[
 m^{-1}\sum_\epsilon\langle \epsilon,u_\epsilon\rangle\le m^{-1/2}.
\]
Some such sign input therefore witnesses $\|T-V\|\ge c-m^{-1/2}\ge c/2$. The trivial positive map $f\mapsto(\mathbb E f,0)$ is within $c$, since $\sup_{|w|=1}\mathbb E|\langle w,\epsilon\rangle|\le1$. ∎

**[Failed attack on N3]** The reciprocal signal in this example is too small. For *any* positive unital $D:S_m\to(M_N)_{sa}$ and unit vector $v$, the diagonal entries of $D(0,v)$ have modulus at most one, so the vector part of $TD(0,v)$ has length at most $c$ by the same Cauchy–Schwarz estimate. Consequently $\|TD-I\|\ge1-c$. Even allowing signed $D$ of norm $1+o(1)$ only changes $c$ to $(1+o(1))c$. This also explains why using this $T$ directly in the signed-legs identity $TD_0=I$ fails. Its distance from positive maps tends to zero and the estimate constrains no rate for N3 itself.

## 5. Matrix graphs and the outstanding test

**[Derived, graph with a visible matrix corner] ⟨1⟩8.** Let $J=H_d(\mathbb C)$ and $W:J\to H_p(\mathbb C)$ be any positive unital map, including a transpose or an indecomposable positive map. The graph inclusion $G(x)=x\oplus W(x)$ has a positive unital left inverse $B$ given by leading-corner compression. If
\[
  \|(I-GB)\Phi\|\le u,\qquad \|\Phi G-G\|\le v,
\]
then $\Delta=G,\ \Upsilon=B\Phi$ are positive unital with composition errors at most $u,v$ respectively. This follows by subtraction and $BG=I$. In particular if the spectral range is exactly $G(J)$ one may take $u=2r,\ v=r$, since $GBP=P$ and $PG=G$. The same proof allows any number of transient graph outputs or different matrix summands in a block-diagonal core with block extraction for $B$. Contractivity of $GB$ keeps the bound independent of their number. An exact unit-preserving Jordan representation in the transient outputs is unnecessary.

**[Open, remaining obstruction]** None of the arguments treats a general almost matrix range with no visible positive left inverse, no classical factorization and edge maps outside the identity/transpose family. Arbitrary signed near-isometries of that range, by themselves, do not constrain every competing decoder. A negative example would need to defeat the extendible positive range bijection of ⟨1⟩1 for every JB model, or violate another necessary condition for the two legs simultaneously. No such family, or universal repair for it, is established here.
