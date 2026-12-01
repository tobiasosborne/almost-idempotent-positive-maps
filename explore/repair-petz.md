# Petz recovery for a supplied range model

Tags refer to the arguments in this research draft. The spin node is ready for review.

## One spin factor

**[PROVED IN DRAFT, ⟨1⟩1]** Let $r=\|P-\Phi\|_{sa}$ and $h=r+\delta\le1/16$. For the encoder $\Delta(t,u)=tI+s_u$ of the spin encoder node, there is a state $W=\Phi^*(\lambda)$ with
\[
  \|\Phi^*W-W\|_1\le\eta,\qquad
  \Delta^*(W)=e,\qquad (1-32h)I_m\le G\le I_m.
\]
Use ordinary ambient trace and the normalized spectral trace $\tau(t,u)=t$ on the spin factor. The Gram inequalities are in quadratic-form order. The normalized Petz map $L$ itself has $\|L\Delta-I\|\le32h$ and $\|L-v^{-1}P\|_{sa}\le9\sqrt h$. The three errors for the bare pair are at most $10\sqrt h,32h,96h$. Precomposing with $\Phi$ gives all three factorization errors at most $42h,33h,99h$, respectively. For $\eta\le1/32$, $h\le4\eta+\delta$. For any other supplied positive unital spin encoder $D$, the same Gram and bare-decoder bounds hold with $h=r+\delta+\|D-v\|$; the three composition and product constants become $42,34,102$. See the [node proof](../nodes/t3-repair-petz.tex).

**[PROVED IN DRAFT, ⟨2⟩1] Choice of weight.** For every unit $u$, the largest eigenvalue of $\Phi(s_u)$ is at least $1-3\delta-r$. This follows by comparing $I+s_u$ to $v(1,u)$ and $\Phi(s_u)$ to $s_u$. Hence the compact convex set of vectors $(\lambda\Phi(s_{e_i}))_i$, for ambient states $\lambda$, contains the origin by separation. Choose a preimage of zero. The resulting $W$ has the required marginal, and its invariance defect is that of $\lambda(\Phi^2-\Phi)$. This choice works even when $W$ has a kernel. The formula only inverts the marginal on the spin algebra.

**[PROVED IN DRAFT, ⟨2⟩2] Positivity and the Gram estimate.** The trace pairing makes the spin cone self-dual. This gives positivity of $\Delta^*$, and $L(I)=e$ since $\sigma=e$. More generally a faithful marginal gives unitality by $U_{\sigma^{-1/2}}\sigma=e$ and positivity by the positive quadratic representation (a matrix sandwich for a special model). With a singular marginal, the inverse in the stated formula requires an additional choice of extension away from its support. We use the trace pairing throughout.

Write $T=v^{-1}P=(f,b)$ using trace densities for scalar functionals. We have $\|W-f\|_1\le3r$. In direction $u$, normalize the positive parts of $f\pm b_u$ to densities. Their mean $B$ and half difference $Z$ satisfy $-B\le Z\le B$, $\|B-W\|_1\le5h$ and $\operatorname{Tr}Zs_u\ge1-3h$. This use of two states and weighted Cauchy–Schwarz follows the allowed [council calculation](../council/scratch-astra/spin-decoder.md). For $K_B(a,c)=\operatorname{Tr}\sqrt B a\sqrt B c$, apply Cauchy–Schwarz with $c=B^{-1/2}ZB^{-1/2}$ on the support. It gives $1-K_B(s_u,s_u)\le6h$. For $a=s_u$ the square root of
\[
   Q_a(C)=\operatorname{Tr}C^2-\operatorname{Tr}CaCa
\]
is a seminorm bounded by $\sqrt2\|C\|_2$ on hermitian matrices. Applying its triangle inequality to $\sqrt B$ and $\sqrt W$ transfers the *square root* of the defect, at cost $\sqrt{2\|B-W\|_1}$. Squaring gives $1-K_W(s_u,s_u)\le32h$. Exact balance now gives $L\Delta(t,w)=(t,Gw)$. The dependence on $\delta$ is necessary even at $\eta=0$ for the supplied encoder, as the Pauli example in the node shows.

**[COUNTEREXAMPLE, ⟨1⟩2] Iterating from the ambient trace can miss the spin Gram bound even at zero defect.** Identify $S_3$ with the Pauli realization of $(M_2)_{sa}$. On $H=\mathbb C^2\oplus\mathbb C^N$ put $j(x)=x\oplus x_{11}I_N$, let $T$ extract the upper $2\times2$ corner and set $\Phi=jT$. These maps are positive unital and $Tj=I$, so $\Phi$ is idempotent. Taking $v=\Delta=j$ gives $\delta=0$, since the upper corner recovers all products of two encoded elements and $j$ is isometric. The first adjoint iterate of $I/(N+2)$ is $W=\operatorname{diag}(N+1,1,0,\ldots,0)/(N+2)$ and all later iterates equal $W$. For the off-diagonal Pauli symmetry $x$,
\[
   K_W(j(x),j(x))=2\sqrt{N+1}/(N+2)\longrightarrow0 .
\]
Here the *normalized* Petz decoder still extracts the upper corner exactly: the marginal on that corner is invertible and whitening cancels its two square-root factors. Thus the raw Gram lower bound needs a suitable marginal. Choosing $W=(I_2/2)\oplus0$ gives exact balance and $G=I_3$.

## Complex matrix factors

**[COUNTEREXAMPLE, ⟨1⟩3] A weight chosen solely from $\Phi$ has no uniform Petz recovery modulus.** Let $J=(M_n)_{sa}$, $H=\mathbb C^n$ and $\Phi=P=I$. Given $0<t<1/12$ and a rank-one projection $p$, set
\[
   v(x)=\Delta(x)=(1-t)x+t\operatorname{Tr}(px)I .
\]
This is positive unital and invertible by its action on the scalar line and the kernel of $\operatorname{Tr}(p\,\cdot)$. It is a $6t$-isomorphism: $\|\Delta-I\|\le2t$ gives the lower norm bound, and replacing the two factors and then the product costs at most $6t\|x\|\|y\|$. In this section $\Delta_*$ denotes the adjoint for ordinary traces and $\sigma_0=\Delta_*(W)=(1-t)W+tp$. Using normalized model trace multiplies both adjoint and marginal by $n$ and leaves the normalized Petz formula unchanged.

**[CALCULATION, ⟨2⟩1]** Fix any faithful $W$ chosen from $\Phi$ alone. Choose $p$ on a least-weight eigenvector, $Wp=wp$, so $w\le1/n$. On testing $p$ in that vector, the bare Petz decoder gives
\[
   \operatorname{Tr}(pL(p))=\frac{w}{(1-t)w+t},\qquad
   \operatorname{Tr}(pL\Delta(p))=t+(1-t)\frac{w}{(1-t)w+t}
       \le t+\frac{1-t}{1-t+nt}.
\]
Indeed $\Delta_*(\sqrt W p\sqrt W)=wp$, and $L(I)=I$. Taking $t=1/k$, $n=k^2$ shows recovery error at least $1-o(1)$. For a singular prescribed weight the same choice has $w=0$ and gives the same obstruction if the marginal is invertible; when its kernel remains nontrivial the proposed formula is undefined. In particular every adjoint iterate of the ambient tracial density fails on this example since $\Phi=I$. One can also take $\Phi=(1-t)I+tE$, where $E(x)=\operatorname{Tr}(x)I/n$. On $\ker E$ the eigenvalue $1-t$ rounds to one, so $P=I$. The defect is $t(1-t)\|I-E\|\le2t$, and testing a traceless symmetry for even $n$ gives a lower bound $t(1-t)$. The ambient tracial weight remains fixed, while the same encoder gives the same failed recovery test. Thus the failure persists with comparable model and idempotence errors.

**[CALCULATION, ⟨2⟩2]** The normalized positive part of the signed density of $\tau T$, with $T=v^{-1}$ and $\tau=\operatorname{Tr}/n$, also fails. This signed density is $(I/n-tp)/(1-t)$ by inversion of $\Delta_*$. If $nt>1$, its repaired density is $W=(I-p)/(n-1)$, with $\Delta_*(W)$ faithful. Since $\sqrt W\Delta(p)\sqrt W=tW$, $L\Delta(p)=tI$. In fact no weight can reproduce the balanced-spin argument here: $n\Delta_*(W)\ge ntp$ for every $W$, so even a rank-independent upper bound on the normalized marginal fails along this sequence.

**[PROVED IN DRAFT, ⟨1⟩4] Uniform adaptive recovery for convex perturbations of the identity.** The preceding example admits a successful weight chosen using the encoder. More generally, suppose $H=\mathbb C^n$, $\Phi=I$ and $\Delta=(1-t)I+tN$ for a positive unital $N$ and $0\le t<1$. Set
\[
  W=\sum_{j=0}^\infty 2^{-j-1}(N_*)^j(I/n).
\]
The summands have trace masses $2^{-j-1}$, so this is a density with $W\ge I/(2n)$. It satisfies $N_*(W)=2W-I/n$, commuting with $W$ and bounded above by $2W$. Consequently $(1-t)W\le\sigma_0\le(1+t)W$. Write
\[
  L(X)=A X A+M(X),\qquad A=\sqrt{1-t}\,\sigma_0^{-1/2}\sqrt W ,
\]
where $M$ is positive by the adjoint formula. Commutation gives $0\le A\le I$ and $A^2\ge(1-t)I/(1+t)$. Unitality gives $\|M\|_{sa}=\|I-A^2\|\le2t/(1+t)$. Since $\|AXA-X\|\le2\|I-A\|\|X\|$, we have $\|L-I\|_{sa}\le6t/(1+t)$ and $\|L\Delta-I\|\le8t$, uniformly in $n$. In the preceding example $N_*(W)=p$ for every density, so the prescription simply gives $W=(I/n+p)/2$.

**[OPEN, ⟨1⟩5]** For arbitrary supplied complex matrix encoders the unresolved question is existence of an encoder-dependent weight, allowing a nontracial marginal. An equivalent scalar test makes the remaining uniformity requirement precise. Use ordinary traces, take $\sigma_0=\Delta_*(W)>0$, and for each rank-one $p$ form
\[
   F_W(p)=\operatorname{Tr}\!\left(\sqrt W\,\Delta(p)\sqrt W\,
                 \Delta(\sigma_0^{-1/2}p\sigma_0^{-1/2})\right).
\]
This equals $\operatorname{Tr}(pL\Delta(p))$ by cycling and adjunction. If $\epsilon=\sup_p(1-F_W(p))$, then
\[
   \epsilon\le\|L\Delta-I\|_{sa}\le2\sqrt\epsilon .
\]
For the lower bound test the input and output functional at $p$. For the upper bound the state $\rho_p=(L\Delta)_*(p)$ satisfies $\|\rho_p-p\|_1\le2\sqrt{1-\operatorname{Tr}(\rho_p p)}$. To see this, decompose $\rho_p$ spectrally; for pure $q$, diagonalizing $q-p$ on their two-dimensional span gives $\|q-p\|_1=2\sqrt{1-\operatorname{Tr}(qp)}$. Use convexity of the norm and concavity of the square root, then take the supremum over pure output tests. A uniform lower estimate on $\inf_p F_W(p)$ for some approximately invariant $W$ would therefore suffice. The trace Gram argument estimates absolute errors in normalized trace; a rank-one test has mass $1/n$ in that trace. Steps ⟨1⟩3–4 show both the failure of fixed balancing and the role of an adaptive weight. The general existence question remains open here.
