# A spin-factor obstruction to linear error reset

**[PROVED] Statement (research draft).** For every integer $k\ge2$ there is a unital real-linear $\delta_k$-inclusion
\[
 v_k:S_{2k}\longrightarrow H_{2^{2k}}(\mathbb C),\qquad \delta_k=\pi/k^2,
\]
such that its distance in the order-unit map norm from the set of exact unital Jordan inclusions is between $1/k$ and $\pi/k$. In particular the requested estimate $\|v'-v\|\le K\delta$ fails already at $\varepsilon=0$, for every universal $K$. At an exact inclusion into the same target, the smallest norm of a right inverse of the normalized Jordan coboundary on its **own image** is at least $k/4$. For matrix targets we give an explicit right inverse with norm at most $2m+\sqrt m/2$ for a spin source $S_m$. Thus the worst-case growth in this class is linear in $m$.

**[CITED] Scope.** Kitaev, Lemma 8.2 and Corollary 8.3, obtains associative error reduction by correcting the given map. The Jordan existence question in the plan, ⟨1⟩4 ⟨2⟩4, asks for a $C\varepsilon$-inclusion. The additional displacement estimate in the present question specifies how close it must be to the original inclusion. The inclusion and norm conventions here are those of the dictionary.

## 1. A family of approximate spin inclusions

**[PROVED] ⟨1⟩1. Occupation operators.** On $H=(\mathbb C^2)^{\otimes k}$ use the basis $|b_1,\ldots,b_k\rangle$, $b_j\in\{0,1\}$. Let $N$ count the ones and $P=(-1)^N$. Let $c_j$ change $b_j=0$ to $1$, with sign $(-1)^{\sum_{l<j}b_l}$, and kill vectors with $b_j=1$. Put $c(x)=\sum x_j c_j$ for $x\in\mathbb R^k$, and $G(x)=c(x)+c(x)^*$. Then
\[
 G(x)^2=|x|^2 I,\quad \|c(x)\|\le |x|,\quad
 [N,G(x)]=c(x)-c(x)^*,\quad \|[N,G(x)]\|=|x|.
\]

**[PROVED] ⟨2⟩1. Verification.** At different sites reversing two allowed changes introduces one minus sign, whether the changes raise or lower the bits. If one order vanishes, both do. At a single site $c_j^2=0$ and $c_jc_j^*+c_j^*c_j=I$. Thus $c(x)^2=0$ and $c(x)c(x)^*+c(x)^*c(x)=|x|^2 I$. Positivity gives the norm bound for $c(x)$, and squaring $G(x)$ and $i(c(x)-c(x)^*)$ gives the other norm identities. Each nonzero change shifts $N$ by one, giving the commutator and $PG(x)=-G(x)P$.

**[PROVED] ⟨1⟩2. Construction.** Work in the exact JB-algebra $B(H\otimes H)_{sa}$ with its usual Jordan product. On the first and second factors write $N_A=N\otimes I$ and $N_B=I\otimes N$. For real $t$ define
\[
 A(x)=G(x)\otimes I,\qquad B(y)=P\otimes G(y),\qquad
 U_t=e^{itN_A N_B},\qquad B_t(y)=U_tB(y)U_t^*.
\]
Write $F_t(x,y)=A(x)+B_t(y)$ and $v_t(a,(x,y))=aI+F_t(x,y)$. At $t=0$ the two families anticommute, and $F_0(u)^2=|u|^2I$ for $u=(x,y)$ by ⟨1⟩1. The parity $P\otimes P$ anticommutes with $F_t(u)$ for every $t$, since $U_t$ preserves each occupation count. In particular $F_t(u)$ has symmetric spectrum.

**[PROVED] ⟨1⟩3. Uniform control of the full defect.** For $|t|<1$, $v_t$ is a $|t|$-inclusion. All bilinear norms below use the full spin unit ball.

**[PROVED] ⟨2⟩1. Mixed products.** Raising (lowering) the occupation in the second factor introduces a phase $e^{itN}$ ($e^{-itN}$) in the first factor. Hence
\[
 B_t(y)=P e^{itN}\otimes c(y)+P e^{-itN}\otimes c(y)^*.
\]
Writing $\{D,E\}=DE+ED$, anticommuting $G(x)$ past $P$ reduces $\{A(x),B_t(y)\}$ to two commutators with $e^{\pm itN}$. Integrating the conjugation derivative gives $\|[G(x),e^{\pm itN}]\|\le |t|\,\|[N,G(x)]\|$. By ⟨1⟩1,
\[
 \|\{A(x),B_t(y)\}\|\le 2|t|\,|x|\,|y|.
\]

**[PROVED] ⟨2⟩2. Bilinear and norm estimates.** Within each family the spin products are exact by ⟨1⟩1 and unitary conjugation. For $u=(x,y)$, $u'=(x',y')$, the norm of the product defect is at most
\[
 |t|(|x||y'|+|x'||y|)\le |t|\,|u|\,|u'|.
\]
Scalar inputs contribute zero by unitality. In particular $\|F_t(u)^2-|u|^2I\|\le |t||u|^2$. Thus $\sqrt{1-|t|}\,|u|\le\|F_t(u)\|\le\sqrt{1+|t|}\,|u|$. Spectral symmetry from ⟨1⟩2 gives $\|aI+F_t(u)\|=|a|+\|F_t(u)\|$, proving the dictionary's $1\pm |t|$ bounds. At $t=0$ this proves that $v_0$ is an exact isometric inclusion.

## 2. Distance from every exact solution

**[PROVED] ⟨1⟩4. A word identity detects the accumulated phase.** Write $A_i=A(e_i)$, $B_j=B(e_j)$, $A_*=A_1\cdots A_k$, $B_*=B_1\cdots B_k$, $B_{t,*}=U_tB_*U_t^*$ and $s=(-1)^{k^2}$. Let $\Omega$ be the all-zero basis vector of $H\otimes H$. Then
\[
 (A_*B_{t,*}-s B_{t,*}A_*)\Omega=(1-e^{it k^2})A_*B_*\Omega. \tag{1}
\]
Indeed $A_*$ flips every first-factor bit, and $B_*$ flips every second-factor bit, up to signs. If $B_{t,*}$ acts first, the first-factor count is zero. If it acts second, the counts move from $(k,0)$ to $(k,k)$, contributing $e^{it k^2}$. At $t=0$ moving $k$ generators past $k$ generators gives $s$. All factors in these words are unitaries.

**[PROVED] ⟨1⟩5. Distance estimate.** At any exact unital Jordan homomorphism $\rho$ the images of the $2k$ spin basis vectors are Hermitian unitaries, and the anticommutator between any two different images vanishes. The two words in (1), formed with $\rho$, therefore cancel. Changing every letter from $\rho$ to $v_t$ costs at most $2k\|\rho-v_t\|$ per word by telescoping products of unitaries. Consequently
\[
 \|\rho-v_t\|\ \ge\ |1-e^{it k^2}|/(4k).
\]
In the opposite direction, differentiation of $B_t(y)$ gives $\|\partial_t B_t(y)\|=\|[N_A N_B,B(y)]\|\le k|y|$ by ⟨1⟩1. Integration gives $\|v_t-v_0\|\le k|t|$. Taking $t=\pi/k^2$ proves both distance bounds in the statement. In particular the ratio of distance to the allowed inclusion error is at least $k/\pi$. The existence-only conclusion holds in this family, witnessed by $v_0$.

## 3. Conditioning of the linear equation

**[PROVED] ⟨1⟩6. Lower bound on exact coboundaries.** Normalize all correction cochains by $w(1)=0$ and let $d=d_{v_0}$ have the sign in the question. For $w=\partial_t v_t|_0$, the defect $v_t(p)\circ v_t(q)-v_t(p\circ q)$ has derivative $dw(p,q)$, so $\|dw\|\le1$ by ⟨1⟩3. Every solution of $dh=dw$ has $\|h\|\ge k/4$.

**[PROVED] ⟨2⟩1. Derivative test.** Let $L$ be the derivative at $v_0$ of the difference of the two words on the left of (1), viewed as a polynomial of the images of the generators and applied to $\Omega$. Each derivative replaces one of $2k$ unitary letters by a cochain value in each word, so $\|Lh\|\le4k\|h\|$. For $dz=0$ we have $Lz=0$. Indeed in the matrix algebra over the real dual numbers ($\lambda^2=0$), the perturbed generators $v_0(e_i)+\lambda z(e_i)$ anticommute in different coordinates: the coefficient of $\lambda$ in each anticommutator is $2dz(e_i,e_j)=0$. Swapping all letters thus proves the word identity coefficient by coefficient. But (1) gives $\|Lw\|=k^2$. Applying this test to $z=w-h$ proves the lower bound. This uses a derivative of actual unital near-inclusions and an element of $\operatorname{im}d$.

**[PROVED] ⟨1⟩7. Explicit linear solution operator on $\operatorname{im}d$ for any exact unital spin inclusion into a matrix target.** Write $\Gamma(x)=\sum_{i=1}^m x_i \Gamma_i$ for the image of the vector part. The $\Gamma_i$ are anticommuting Hermitian unitaries. For $r_i x=2x_i e_i-x$ we have $\Gamma(r_i x)=\Gamma_i\Gamma(x)\Gamma_i$. Extend $r_i$ by fixing the scalar. Let $T_i$ act on a cochain by applying $r_i$ to every argument and conjugating the output by $\Gamma_i$. Set $P_i=(I+T_i)/2$. These are commuting contractions: the $r_i$ commute, and the sign on reversing two $\Gamma_i$ disappears under conjugation. Covariance of the product gives $dP_i=P_i d$, with the appropriate cochain degree on either side.

**[PROVED] ⟨2⟩1. One averaging step.** For a normalized cochain $z$ with $g=dz$, use $U=\Gamma_i$, $Y=\Gamma(x)$, $H=z(e_i)$ and $K=z(x)$ on vector inputs. Then
\[
 (I-T_i)z(x)=\left[(HU-UH)/2,Y\right]+E_i(g)(x),
 \qquad
 E_i(g)(x)=Ug(e_i,x)+g(e_i,x)U-2x_i U g(e_i,e_i).
\]
Indeed $2g(e_i,x)=UK+KU+HY+YH$. Multiply by $U$ on the left, use $UY+YU=2x_i I$ and $UH+HU=g(e_i,e_i)$, and take Hermitian parts. Here $Ug(e_i,e_i)=g(e_i,e_i)U$. Extend $E_i(g)$ by zero on the scalar. Its norm is at most $4\|g\|$. The commutator term lies in $\ker d$ because the commutator with a fixed skew-Hermitian matrix differentiates each matrix product and hence its symmetrization.

**[PROVED] ⟨2⟩2. Recover the invariant part.** Given $g=dz$, put $g^{(0)}=g$, $g^{(i)}=P_i g^{(i-1)}$. Define $z^{(i)}$ by the same averaging starting at $z$. Then $dz^{(i)}=g^{(i)}$ and $T_i z^{(m)}=z^{(m)}$ for every $i$. In particular $z^{(m)}(e_i)$ commutes with $\Gamma_i$, so
\[
 z^{(m)}(e_i)=\tfrac12\Gamma_i g^{(m)}(e_i,e_i).
\]
By ⟨2⟩1, $z^{(i-1)}-z^{(i)}$ equals $E_i(g^{(i-1)})/2$ modulo $\ker d$. Telescoping gives the following normalized right inverse, written on vector inputs:
\[
 R(g)(x)=\tfrac12\sum_{i=1}^m x_i\Gamma_i g^{(m)}(e_i,e_i)
       +\tfrac12\sum_{i=1}^m E_i(g^{(i-1)})(x).
\]
It depends linearly on $g$ alone, and $dR(g)=g$ for $g\in\operatorname{im}d$. Cauchy–Schwarz bounds the first sum (with its prefactor) by $\sqrt m\,|x|\|g\|/2$. The second is bounded by $2m|x|\|g\|$ using contraction at each averaging step. The spin norm $|a|+|x|$ gives the asserted map norm.

**[PROVED] ⟨2⟩3. Dependence on $m$.** For even $m=2k$, ⟨1⟩6 gives the lower bound $m/8$ for the best right inverse in the exhibited target. For $m=2k+1$ one may append the generator $P\otimes P$ to $F_t$, since it anticommutes with all existing generators for every $t$. To see that the extended inclusion at $0$ is isometric, any unit vector in $\mathbb R^{2k+1}$ has a perpendicular unit vector whose Clifford image conjugates its image to its negative. The extra generator is fixed along the path and its mixed defects vanish exactly, so the derivative bound $\|dw\|\le1$ holds on the larger source. The same two words give the lower bound $\lfloor m/2\rfloor/4$ on the right-inverse norm. Together with ⟨1⟩7 this establishes the linear order of the worst-case constant.

**[PROVED] ⟨1⟩8. QED and scope of the obstruction.** Step ⟨1⟩5 rules out a Newton procedure that always resets the error with total displacement $O(\delta)$, regardless of its choice of correction. Step ⟨1⟩6 independently rules out the required dimension-free linear estimate even on exact coboundaries. Both failures occur for a single spin block and an exact special target. Neither requires an approximate Jordan identity or an accumulation of errors over direct sums. The example admits a reset of order $\sqrt{\delta_k}$ in displacement, by the explicit upper bound in ⟨1⟩5. Whether every coarse inclusion admits some $C\varepsilon$-inclusion without the displacement requirement remains open here, as do the separate estimates for classical matrix domains.
