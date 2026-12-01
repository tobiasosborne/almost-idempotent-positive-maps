# Positive decoding through one spin factor

**[PROVED] Statement (draft for review).** Suppose $v:S_m\to R$ is a $\delta$-isomorphism in the dictionary and $0\le\eta,\delta\le1/32$. For the encoder $\Delta(a,x)=aI+B(x)$, $B(x)=v(0,x)/(1+\delta)$, there is a positive unital decoder $\Upsilon$ satisfying
\[
 \|\Upsilon\Delta-I\|\le79(\eta+\delta),\qquad
 \|\Delta\Upsilon-\Phi\|_{sa}\le102(\eta+\delta).
\]
The constants are independent of $m$ and $\dim H$. The proof uses only the unital norm distortion of $v$, the spectral projection estimate and positivity of $\Phi$. A separate example below shows that $U_0\Phi$ can have arbitrarily large vector-to-scalar ratio on a positive effect, even at $\delta=0$ and $m=3$.

## Construction and proof

**[PROVED] ⟨1⟩1. The endpoint functionals supply approximate eigenstates with nearly the same midpoint in every direction.** Set $T=v^{-1}P$, $r=\|P-\Phi\|_{sa}$ and $h=(1+r)/(1-\delta)-1$. Then $T1=(1,0)$, $Tv=I$, and $\|T\|\le1+h$ since $\|\Phi\|_{sa}=1$. Each $B(u)$ with $|u|=1$ is a Hermitian contraction, by the upper norm bound on $v$. Thus $\Delta$ is positive unital by the spin cone, and $\|\Delta-v\|\le\delta$.

**[PROVED] ⟨2⟩1.** Let $A$ be the trace density of the scalar part of $T$, and $A_\pm$ the densities of the two functionals $(a,x)\mapsto a\pm\langle u,x\rangle$ composed with $T$, for a fixed unit vector $u$. Use the ordinary unnormalized matrix trace throughout. Each density $Y$ among $A,A_+,A_-$ has trace one and $\|Y\|_1\le1+h$, by testing at the unit and at $\operatorname{sign}(Y)$. Write $\widehat Y=Y_+/\operatorname{Tr}Y_+$, where $Y_+$ denotes the positive part. Then $\|\widehat Y-Y\|_1=2\operatorname{Tr}Y_-\le h$, by the orthogonality of the positive and negative parts.

**[PROVED] ⟨2⟩2.** Fix the single density $\rho=\widehat A$ for the whole construction. For this $u$ put $\sigma_\pm=\widehat{A_\pm}$, $\mu=(\sigma_++\sigma_-)/2$, $B=B(u)$ and $e=h+\delta$. Since $(A_++A_-)/2=A$, the triangle inequality gives $\|\mu-\rho\|_1\le2h$. Since $TB=(0,u)/(1+\delta)$, we have
\[
 \operatorname{Tr}\sigma_\pm(I\mp B)\le e,\qquad
 |\operatorname{Tr}\rho B|\le h .
\]
Indeed $\operatorname{Tr}A_\pm B=\pm1/(1+\delta)$ and $\operatorname{Tr}AB=0$, and changing a density by trace norm $h$ changes its expectation of $B$ by at most $h$.

**[PROVED] ⟨1⟩2. The single density has large sandwich correlations in every direction.** For every unit $u$,
\[
 1-d\ \le\ \operatorname{Tr}\rho^{1/2}B(u)\rho^{1/2}B(u)\ \le\ 1,
 \qquad d=6e+10h .
\]

**[PROVED] ⟨2⟩1.** Write $F=2^{-1/2}[\sigma_+^{1/2}\ \sigma_-^{1/2}]:H\oplus H\to H$ and $J=\operatorname{diag}(I,-I)$ on its domain. Then $FF^*=\mu$. With $\|\cdot\|_2$ the Hilbert–Schmidt norm,
\[
 \|BF-FJ\|_2^2
 =\tfrac12\sum_\pm\operatorname{Tr}\sigma_\pm(B\mp I)^2\le2e,
 \qquad \operatorname{Tr}\mu(I-B^2)\le2e .
\]
Both bounds follow from the endpoint estimates and the scalar inequalities $(1\mp s)^2\le2(1\mp s)$ and $1-s^2\le2(1\mp s)$ for $|s|\le1$.

**[PROVED] ⟨2⟩2.** On $H\oplus(H\oplus H)$ take $Z=\left(\begin{smallmatrix}0&F\\F^*&0\end{smallmatrix}\right)$ and $W=\operatorname{diag}(B,J)$. In an eigenbasis of $Z$, the inequality $\big||s|-|t|\big|\le|s-t|$ gives $\|[W,|Z|]\|_2\le\|[W,Z]\|_2$ entry by entry. The upper block of $|Z|=(Z^2)^{1/2}$ is $\sqrt\mu$. The two off-diagonal blocks of $[W,Z]$ have the same Hilbert–Schmidt norm. Hence
\[
 \|[B,\sqrt\mu]\|_2^2\le2\|BF-FJ\|_2^2\le4e .
\]

**[PROVED] ⟨2⟩3.** For positive matrices $S,T'$ one has $\|\sqrt S-\sqrt{T'}\|_2^2\le\|S-T'\|_1$. To verify it let $C=\sqrt S$, $D=\sqrt{T'}$ and $G=C-D$. From $S-T'=CG+GD$ and cyclicity,
\[
 \|S-T'\|_1\ge\operatorname{Tr}\operatorname{sign}(G)(S-T')
 =\operatorname{Tr}|G|(C+D)\ge\operatorname{Tr}G^2.
\]
For the last inequality take an eigenbasis of $G$. On an eigenvector of eigenvalue $g$, the diagonal entry of $C+D$ is at least $|g|$ by positivity of $C,D$. Applying this estimate to $\mu,\rho$ and using $\|B\|\le1$ gives
\[
 \|[B,\sqrt\rho]\|_2\le2\sqrt e+2\sqrt{2h},
 \qquad \operatorname{Tr}\rho(I-B^2)\le2e+2h .
\]
The second inequality uses $0\le I-B^2\le I$ and the trace distance in ⟨1⟩1.

**[PROVED] ⟨2⟩4.** Expanding the commutator square gives the exact identity
\[
 1-\operatorname{Tr}\sqrt\rho B\sqrt\rho B
 =\operatorname{Tr}\rho(I-B^2)+\tfrac12\|[B,\sqrt\rho]\|_2^2 .
\]
The right side lies in $[0,6e+10h]$ by ⟨2⟩3 and $(a+b)^2\le2a^2+2b^2$. This proves ⟨1⟩2. In particular the square roots in the intermediate estimates do not enter the final rate.

**[PROVED] ⟨1⟩3. A positive unital map $L:B(H)_{sa}\to S_m$ recovers $\Delta$ to error $\epsilon=6\delta+18h$.** Set
\[
 \alpha(X)=\operatorname{Tr}\rho X,\qquad
 \langle u,\beta(X)\rangle=\operatorname{Tr}\sqrt\rho B(u)\sqrt\rho X,
 \qquad b=\beta(I),\qquad
 L(X)=\left(\alpha(X),\,\frac{\beta(X)-b\alpha(X)}{1+|b|}\right).
\]
All the formulas are real linear in $X$. Since $-\rho\le\sqrt\rho B(u)\sqrt\rho\le\rho$ for each unit $u$, $|\beta(X)|\le\alpha(X)$ for positive $X$. The triangle inequality proves positivity of $L$, and $L(I)=(1,0)$. Moreover $|b|\le h$ by ⟨1⟩1, and $\alpha(B(x))=\langle b,x\rangle$.

**[PROVED] ⟨2⟩1.** Define the real matrix $K$ by $Kx=\beta(B(x))$. It is symmetric, by trace cyclicity, and ⟨1⟩2 gives $\|K-I\|\le d$ in Euclidean operator norm by its quadratic form on the unit sphere. Consequently the vector part of $L(B(x))$ is $(K-bb^{\mathsf T})x/(1+|b|)$. Its difference from $x$ has Euclidean norm at most $(d+|b|+|b|^2)|x|/(1+|b|)\le(d+|b|)|x|$. Including the scalar part and using $L\Delta(1,0)=(1,0)$ gives $\|L\Delta-I\|\le d+2h=\epsilon$ in the spin norm.

**[PROVED] ⟨1⟩4. Compose with the original positive map.** Put $\Upsilon=L\Phi$ on the self-adjoint part. Both factors are positive unital contractions in order-unit norm. Since $P\Delta=\Delta$, we have
\[
 \|\Upsilon\Delta-I\|\le r+\epsilon .
\]
The range of $\Delta$ is $R$, and $\Delta^{-1}P=\operatorname{diag}(1,(1+\delta)I_m)T$ has norm at most $(1+\delta)(1+h)$. Therefore
\[
 \|\Delta\Upsilon-\Phi\|_{sa}
 \le\|(\Delta L-I)(\Phi-P)\|+\|\Delta(L\Delta-I)\Delta^{-1}P\|
 \le 2r+(1+\delta)(1+h)\epsilon .
\]
The signed decoder itself has been repaired at linear cost, since $\Upsilon-T=L(\Phi-P)+(Lv-I)T$ and $\|\Upsilon-T\|\le r+(\epsilon+\delta)(1+h)$.

**[PROVED] ⟨1⟩5. Constants and QED.** The dictionary gives $r\le\frac32((1-4\eta)^{-1/2}-1)\le4\eta$ for $\eta\le1/32$, by rationalization. Thus $h\le(32/31)(4\eta+\delta)$, $\epsilon\le75(\eta+\delta)$, and $(1+\delta)(1+h)\le(33/32)(1+1/8)(32/31)<5/4$. Substitution gives the stated $79$ and $102$. These calculations apply also at $\eta=\delta=0$. The proposed factorization theorem therefore has a complete draft proof for a single spin factor.

## Why rescaling the vector part of the signed decoder can fail

**[PROVED] ⟨1⟩6. Additive estimate.** If $(a_X,b_X)=T\Phi X$, then $|b_X|\le a_X+(h/2)\|X\|$ for $X\ge0$. Indeed $T\Phi$ is unital of norm at most $1+h$. For a nonzero effect of norm one, test $2X-I$ against each spin state $(a,b)\mapsto a+\langle u,b\rangle$. Its value after $T\Phi$ is at least $-(1+h)$, giving $a_X+\langle u,b_X\rangle\ge-h/2$. Minimize over $u$ and scale. The next steps exhibit the failure of any uniform relative estimate.

**[PROVED] ⟨1⟩7. Counterexample with an exact $S_3$ range model.** For any prescribed $0<\eta\le1/32$ and any $M>1$, there exist a positive unital map of defect at most $\eta$, an exact range isomorphism $v$ and a positive effect $X$ for which $a_X>0$ and $|b_X|>M a_X$.

**[PROVED] ⟨2⟩1.** Put $p=\eta/12$, $c=1-p$ and $\lambda=p+(1-p)c\in(1/2,1)$. Choose an integer $n$ such that $\lambda^{1-n}>M$. On $H=\bigoplus_{i=0}^n\mathbb C^2$, write $X_i$ for the diagonal $2\times2$ compressions of an arbitrary input $X$. Set $N_c(Y)=cY+(1-c)\operatorname{Tr}(Y)I_2/2$. Define $\Phi X$ to be block diagonal with blocks
\[
 (\Phi X)_i=(1-p)N_c(X_0)+pX_{\min(i+1,n)} .
\]
This is positive unital. Copying $X_0$ to every block defines a positive unital idempotent $E$. Even on complex inputs, $\|\Phi-E\|\le2(1-p)(1-c)+2p\le4p$ because normalized trace, compression and block copying are contractions. The same formulas give $\|\Phi\|=\|E\|=1$. Expanding $\Phi^2-E^2$ as $\Phi(\Phi-E)+(\Phi-E)E$ gives $\|\Phi^2-\Phi\|\le3\|\Phi-E\|\le\eta$.

**[PROVED] ⟨2⟩2.** Identify $M_2^{sa}$ with $S_3$ by $(a,x)\mapsto aI_2+\sum_j x_j\sigma_j$, where $\sigma_j$ are the three Pauli matrices. Their anticommutators are $2\delta_{ij}I_2$ and $\sum x_j\sigma_j$ has eigenvalues $\pm|x|$, giving the spin product and norm. On the block scalar coefficients $\Phi$ acts by $Q_p$ and on each of the three vector coefficients it acts by $\lambda Q_{p/\lambda}$, where
\[
 (Q_s f)_i=(1-s)f_0+s f_{\min(i+1,n)} .
\]
For $0<s<1$, $Q_s^n$ is a projection onto constants. Indeed in $n$ independent transitions that reset the index to zero with probability $1-s$ or advance by one up to $n$ with probability $s$, the final index is the number of consecutive advances since the last reset, capped at $n$. This is independent of the starting index. Constants are fixed, and $Q_s,Q_s^n$ commute. On the kernel of $Q_s^n$ the action of $Q_s$ is nilpotent. In particular $Q_s^n{\bf1}_{\{n\}}$ equals the constant $s^n$.

**[PROVED] ⟨2⟩3.** Off-diagonal input blocks are killed. On the block diagonal coefficients the dictionary spectral idempotent $P$ acts by $Q_p^n$ on scalars and $Q_{p/\lambda}^n$ on vectors. To see the spectral selection directly, the dictionary expression is the analytic function equal to $0$ near eigenvalue $0$ and $1$ near $1,\lambda>1/2$, since $1-4(z-z^2)=(2z-1)^2$ and the inverse square root takes the positive branch on these real spectral points. The constant germs also select these values on generalized eigenvectors. By ⟨2⟩2 the selected spaces are precisely the constant block coefficients. Hence copying one Hermitian qubit matrix into every block is an isometry $v:S_3\to R$. Constant blocks are closed under ordinary Jordan products and fixed by $P$, so the model has $\delta=0$.

**[PROVED] ⟨2⟩4 and QED.** Let $X$ vanish off block $n$, with $X_n=(I_2+\sigma_3)/2$. For this positive effect the constant block $P\Phi X$ has scalar part $a_X=p^n/2$ and vector part $b_X=\lambda(p/\lambda)^n e_3/2$, by ⟨2⟩2–3. Thus $|b_X|/a_X=\lambda^{1-n}>M$. The additive bound of ⟨1⟩6 is compatible with this ratio because $a_X$ is small. The common density and the composition in ⟨1⟩1–5 give a linear repair even for this family.
