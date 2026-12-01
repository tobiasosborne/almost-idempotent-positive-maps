# Positive factorization through real symmetric matrices of arbitrary rank

[PROVED] **Draft theorem for plan ⟨1⟩5 ⟨2⟩4.** Let $J=H_r(\mathbb R)$, with the hypotheses of the question. Put $\rho=\frac32((1-4\eta)^{-1/2}-1)$ and $s=\eta+\rho+\delta$. For $s\le 10^{-8}$ there are positive unital real linear maps $\Delta:J\to B(H)_{sa}$ and $\Upsilon:B(H)_{sa}\to J$ satisfying
\[
 \|\Delta-D_0\|\le 2800\sqrt{s},\qquad
 \|\Upsilon-U_0\|_{sa}\le25200s,\qquad
 \max\{\|\Upsilon\Delta-I\|,\|\Delta\Upsilon-\Phi\|_{sa}\}\le 54000\sqrt{s}.
\]
All constants are independent of $r$ and $H$. Here and below a proof tag indicates an argument in this draft, not repository acceptance. The encoder has a square-root modulus and the decoder has a linear bound.

## 1. Transferring a symmetric sandwich

[PROVED] ⟨1⟩1. Write $v=D_0$, $U_0=v^{-1}P$. The dictionary bound gives $\|P-\Phi\|_{sa}\le\rho$, so $\|P\|_{sa}\le1+\rho$. By the definition of a $\delta$-isomorphism, $\|v\|\le1+\delta$, $\|U_0\|\le(1+\rho)/(1-\delta)\le1+2s$. Also $U_0v=I$, $vU_0=P$ since $P$ fixes its range. In the proof it suffices to assume $s\le1/8$ until the normalization steps. All ambient map norms below are on self-adjoint inputs.

[PROVED] ⟨1⟩2. For range contractions $a,b,c$, write $h(a,b)=a\circ b-P(a\circ b)$. Then
\[
 \|P(c\circ h(a,b))\|\le13s.
\]

[PROVED] ⟨2⟩1. For a range contraction $a$, set $G(a)=\Phi(a^2)-\Phi(a)^2$. Kadison and $a^2\le I$ give $0\le G(a)\le I$. Since $\|a-\Phi(a)\|\le\rho$, $\|a^2-\Phi(a)^2\|\le2\rho$. Consequently $\|\Phi G(a)\|\le\eta+2\rho\le2s$ by subtracting $\Phi(a^2)$ from $\Phi^2(a^2)$. Also $\|h(a,a)+G(a)\|\le3\rho$.

[PROVED] ⟨2⟩2. Set $N(z)=\|\Phi(z^2)\|^{1/2}$ for hermitian $z$. This is a seminorm, since it is the supremum of the quadratic seminorms $((\lambda\Phi)(z^2))^{1/2}$ for states $\lambda$. As $G(a)^2\le G(a)$, the previous step gives $N(h(a,a))\le\sqrt{2s}+3\rho$. Polarizing at $(a+b)/2,(a-b)/2$ gives $N(h(a,b))\le2(\sqrt{2s}+3\rho)$.

[PROVED] ⟨2⟩3. For each state $\lambda$ the real symmetric form
\[
 K(d,f)=\lambda\Phi\big(\Phi(d\circ f)-\Phi(d)\circ\Phi(f)\big)
\]
is positive semidefinite by Kadison on the diagonal. Thus $|K(c,h)|\le\sqrt{2s}\,N(h)$, using $K(c,c)\le2s$ from ⟨2⟩1 and $K(h,h)\le\|\Phi^2(h^2)\|\le N(h)^2$. Here $h=h(a,b)$ satisfies $Ph=0$ and $\|h\|\le3$, giving $\|\Phi h\|\le3\rho$. Replacing $P$ by $\Phi^2$ on $c\circ h$ costs at most $3(\rho+\eta)$. Evaluation at $\lambda$ now bounds $\|P(c\circ h)\|$ by $3(\rho+\eta)+3\rho+2\sqrt{2s}(\sqrt{2s}+3\rho)\le13s$, since $\sqrt{2s}\le1/2$.

[PROVED] ⟨1⟩3. For $a,b\in J$, one has the uniform estimate
\[
 \|\Phi(v(a)v(b)v(a))-v(aba)\|\le340s\,\|a\|^2\|b\|.
 \tag{1}
\]
It suffices by homogeneity to take contractions. Put $A=v(a), B=v(b)$. In both concrete algebras use $ABA=2A\circ(A\circ B)-B\circ A^2$. Replacing $\Phi$ by $P$ on the sandwich costs at most $8\rho$, since $\|A\|,\|B\|\le2$. Inside the two nested Jordan products under $P$ insert $P$ on the inner product. The cost with coefficients is at most $3\cdot8\cdot13s$ by ⟨1⟩2 and scaling. For each resulting term $P(v(d)\circ P(v(f)\circ v(g)))$ the distance to $v(d\circ(f\circ g))$ is at most $(1+\rho)(1+\delta)\delta+\delta\le5\delta$ on contractions by two applications of the multiplicativity assumption. Together the costs are at most $335s\le340s$.

## 2. A positive decoder from a single vector state

[PROVED] ⟨1⟩4. Fix a real unit coordinate vector $e$ and set $f(y)=e^t y e$. There is an ambient state $\sigma$ with $\|\sigma-fU_0\|\le2s$. Indeed $fU_0$ is unital with norm at most $1+2s$. For its hermitian trace density $Y$, $\operatorname{Tr}Y_-= (\|Y\|_1-1)/2\le s$. The normalized positive part of $Y$ differs from $Y$ by $2\operatorname{Tr}Y_-$ in trace norm.

[PROVED] ⟨1⟩5. For $u\in\mathbb R^r$ put $a_u=ue^t+eu^t-(e^tu)ee^t$. It is real symmetric, depends real linearly on $u$, satisfies $a_u e=u$, and $\|a_u\|\le3|u|$. Define $W:B(H)_{sa}\to J$ by
\[
 u^t W(X)u=\sigma\Phi\big(v(a_u) X v(a_u)\big).
\]
The right hand side is a real quadratic form in $u$, linear in $X$. Polarization therefore defines a real symmetric output. Positive inputs give nonnegative quadratic forms. We have $\|W\|\le36$ by $\|v\|\le2$. On replacing $X$ by $v(y)$, (1) costs at most $3060s|u|^2\|y\|$. On $v(a_u y a_u)$, replacing $\sigma$ by $f U_0$ costs at most $36s|u|^2\|y\|$. The resulting scalar is $u^t y u$. Thus $\|Wv-I\|\le3096s$.

[PROVED] ⟨1⟩6. The positive map $T=W\Phi$ is within $6300s$ of $U_0$: replacing $\Phi$ by $P$ costs at most $36\rho$ and $WP-U_0=(Wv-I)U_0$ costs at most $6192s$. For any positive map $L$ into self-adjoint matrices with $g=L(1)$ and $\|g-I\|=b\le1/2$, the map $L'=g^{-1/2}L(\cdot)g^{-1/2}$ is positive unital. It is contractive by the order bounds on an input contraction. Because $L=g^{1/2}L'g^{1/2}$, $\|L-L'\|\le(\|g^{1/2}\|+1)\|g^{1/2}-I\|\le3b$ by scalar spectral calculus. This works over the reals as well. Since $U_0$ is unital, normalizing $T$ gives the asserted $\Upsilon$.

## 3. A positive encoder from rectangular matrices

[PROVED] ⟨1⟩7. Suppose $s>0$ and $r\ge 1/\sqrt{s}$. Let $m=\lceil r\sqrt{s}\rceil$, $\alpha=m/r$, so $\sqrt{s}\le\alpha\le2\sqrt{s}$. Choose a uniformly random diagonal coordinate projection $q$ of rank $m$ and put $p=I-q$. Independently choose a uniformly random signed permutation matrix $O$ (uniform permutation and independent uniform signs). For each effect $x$ put
\[
 z=p x^{1/2} O q,\qquad a=z+z^t,\qquad
 L(x)=\alpha^{-1}\mathbb E\,\Phi\big(v(a)(v(q)+\tfrac\delta2 I)v(a)\big).
 \tag{2}
\]
This prescription extends to a positive real linear map on $J$.

[PROVED] ⟨2⟩1. Given $q$, the covariance $\mathbb E_O[z_{ij}z_{kl}]=(p x p)_{ik}q_{jl}/r$ follows by expanding the entries and using $\mathbb E O_{ab}O_{cd}=\delta_{ac}\delta_{bd}/r$. The latter identity follows from independent signs for different columns and the uniform location of the nonzero entry in a fixed column. The real and imaginary parts of every entry in (2) before averaging are homogeneous real quadratic polynomials in the $z_{ij}$ because $v$ is linear on symmetric matrices. Replacing its monomials by this covariance gives a linear formula in $x$ on all of $J$, agreeing with (2) on every effect. This proves linearity without choosing a square root on indefinite inputs.

[PROVED] ⟨2⟩2. The signed encoder satisfies $v(q)\ge-\delta I/2$ by applying its norm bound to $2q-I$. Hence the sandwich under $\Phi$ in (2) is positive. Positivity on effects and scaling prove positivity on the whole cone.

[PROVED] ⟨1⟩8. The map in (2) satisfies $\|L-v\|\le700\sqrt{s}$.

[PROVED] ⟨2⟩1. For an effect $x$, we have $z=pzq$, so $a$ is self-adjoint off diagonal and $\|a\|=\|z\|\le1$. Also $a q a=zz^t$. From (1) the unscaled integrand in (2) differs from $v(zz^t)$ by at most $340s+2\delta\le342s$. Given $q$, $\mathbb E_O[zz^t]=\alpha p x p$ by the covariance. Thus $\|L(x)-v(\mathbb E_q p x p)\|\le342s/\alpha$. For arbitrary self-adjoint contractions use the difference of the positive and negative parts, both effects, to obtain $684s/\alpha$.

[PROVED] ⟨2⟩2. For a contraction $x$, $\mathbb E_q (p x p)=x-2\alpha x+\mathbb E_q(qxq)$, since $\mathbb E q=\alpha I$. The last term has norm at most $\alpha$ by $-q\le qxq\le q$. Consequently $\|L-v\|\le684s/\alpha+6\alpha\le696\sqrt{s}$. As $v$ is unital and $s\le10^{-8}$, normalization by ⟨1⟩6 gives $\|\Delta-v\|\le2800\sqrt{s}$.

[PROVED] ⟨1⟩9. If $s>0$ and $r<1/\sqrt{s}$, use the normalized trace $\tau$ on $J$. The unital map $v$ satisfies $v(x)\ge-(\delta/2)\|x\|I$ for $x\ge0$, by the centered contraction $2x/\|x\|-I$ for $x\ne0$. Since $r\tau(x)\ge\|x\|$ there, $\Delta=(v+(r\delta/2)\tau(\cdot)I)/(1+r\delta/2)$ is positive unital. Its distance to $v$ is at most $(2+\delta)r\delta/2\le2\sqrt{s}$. If $s=0$, both original unital maps have norm one by ⟨1⟩1 and hence are positive by the same centered-contraction argument.

[PROVED] ⟨1⟩10. The positive unital maps are contractions. For the first composition insert $\Upsilon v$ between $\Upsilon\Delta$ and $U_0v=I$ to bound the error by $2800\sqrt{s}+2\cdot25200s$. For the second insert $v\Upsilon$ between $\Delta\Upsilon$ and $vU_0=P$ to obtain the same bound plus $\rho$. This proves the claimed $54000\sqrt{s}$. The square-root rate is universal in $\eta+\delta$ since $\rho=6\eta/[\sqrt{1-4\eta}(1+\sqrt{1-4\eta})]\le6\eta$ for $\eta\le1/8$. For parameters outside the small regime positive unital scalar-state legs always give errors at most two, by contractivity.

## 4. Limits of repair by mixing with a state

[PROVED] ⟨1⟩11. Even for a signed decoder from an exact projection on a complex matrix factor, a rank-independent relative bound by a single scalar state need not hold. Take $J=H_r(\mathbb C)$, $r\ge2$, $H=\mathbb C^r$, $\Phi=P=I$. Let $C$ be conjugation by the cyclic shift of the coordinate vectors, and let $U=(1+h)I-hC$ for $0<h<1/8$, where $I$ in this formula is the identity map. Use $v=U^{-1}$.

[PROVED] ⟨2⟩1. The geometric series $v=(1+h)^{-1}\sum_{k\ge0}(h/(1+h))^k C^k$ proves $v$ is positive unital contractive. Also $\|v-I\|\le2h$ from $v-I=v(I-U)$. It is bounded below by $1/(1+2h)\ge1-2h$. Expanding $v(a)\circ v(b)-a\circ b$ by changing one factor at a time gives error at most $4h\|a\|\|b\|$, and replacing $a\circ b$ by $v(a\circ b)$ costs at most $2h\|a\|\|b\|$. Thus this is a $6h$-isomorphism in the question, with $U=U_0\Phi$.

[PROVED] ⟨2⟩2. For each coordinate atom $p_i$, $U(p_i)$ takes value $-h$ on the next coordinate. For every state $\tau$ on the input some $\tau(p_i)\le1/r$. Positivity of $(1-t)U+t\tau(\cdot)I$ for $0\le t\le1$ requires $t\ge rh/(1+rh)$ by testing that atom and coordinate. In particular domination $U(x)\ge-c h\tau(x)I$ for all positive $x$ requires $c\ge r$. Absolute order error is at most $h$ on effects by $\|U\|\le1+2h$ and the centered-contraction bound. The example obstructs the scalar-state recipe only, since the identity legs solve this instance exactly.


[PROVED] ⟨2⟩3. The threshold is sharp for this scalar-state method. Choose the normalized trace, so $r\tau(x)\ge\|x\|$ on positive inputs. Since $U(x)\ge-h\|x\|I$, $t=rh/(1+rh)$ suffices.

[NUMERICS] The exhaustive signed-permutation check in `scratch/repair-matrix/check.py` compares (2) with the mean of $pxp$ for the identity model, one real $4\times4$ effect and $m=1,2$. The operator-norm discrepancies were below $7\cdot10^{-15}$. For $h=1/64$ and ranks $4,16,64,256$, the uniform-trace mixing thresholds were $0.058824,0.2,0.5,0.8$. The least eigenvalue on the test atom at each threshold had magnitude below $10^{-17}$.

[PROVED] **Scope.** The factorization proof uses real coordinates in ⟨1⟩5: the symmetric lift there sends $e$ to every real $u$, linearly in $u$. With a complex Hilbert space of model vectors, no hermitian lift can send $e$ to $i e$, since its expectation at $e$ must be real. Thus the same decoder formula does not extend verbatim. This draft establishes the universal modulus for a single real matrix factor. A linear encoder estimate, the other matrix families, and the assembly of arbitrary direct sums remain unresolved here.
