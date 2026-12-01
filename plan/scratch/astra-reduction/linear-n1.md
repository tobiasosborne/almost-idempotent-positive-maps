# A linear bound for the projected Jordan product

**[PROVED]** Draft proof. On self-adjoint matrix contractions use $F=\Phi$, $P=\theta(2F-I)$, $R=P(V)$, $\circ$ for the ambient Jordan product and $\bullet=P\circ(\text{ambient product})$ on $R$. For $\eta\le1/8$ the unit and commutativity axioms are exact, and the product norm, square norm, square positivity, and Jordan identity have defects $O(\eta)$. More generally, each *fixed* polynomial identity of special Jordan algebras has defect $O_{\rm polynomial}(\eta)$ on the unit ball of $R$. No bound uniform in polynomial degree is asserted.

1. With $S=2F-I$, the binomial series gives $P=(I+S(S^2)^{-1/2})/2$, $P^2=P$, $P1=1$. Indeed $S^2=I+4(F^2-F)$ and the inverse square root commutes with $S$. Positive unital maps contract the self-adjoint norm by order. Hence $\|P-F\|\le(3/2)((1-4\eta)^{-1/2}-1)\le5\eta$ (the convex scalar bound follows by the chord on $[0,1/8]$). In particular all range contractions $b$ obey $\|F(b)-b\|\le5\eta$. The order-unit cone of $R$ is inherited. $\|a\bullet b\|\le(1+5\eta)\|a\|\|b\|$. On contractions, $P(a^2)\ge F(a)^2-5\eta I\ge a^2-15\eta I$ by Kadison and the difference-of-squares bound. It follows that $P(a^2)\ge-15\eta I$ and $\|P(a^2)\|\ge\|a\|^2-15\eta$. Exact unit and commutativity follow from $P|_R=I$.
2. Call a bounded family of Hermitians $h$ negligible here if $\|Ph\|=O(\eta)$ and $\|F(h^2)\|=O(\eta)$, with constants uniform over the chosen unit-ball inputs, dimensions and maps. All subsequent estimates are for bounded elements. Constants depend only on previous bounds on norms and on the two displayed quantities divided by $\eta$. Bounded scalar multiples and finite sums are allowed since $(h+h')^2\le2h^2+2h'^2$.
3. For bounded $r\in R$, $q=P(r^2)-r^2$ is negligible. Indeed $Pq=0$, $q\ge-c\eta I$ by step 1 with scaling. Put $z=q+c\eta I$. Then $0\le z\le C I$, $\|Fz\|\le\|(F-P)q\|+c\eta=O(\eta)$, so $z^2\le C z$ gives $\|F(z^2)\|=O(\eta)$. Now use $q^2\le2z^2+2(c\eta)^2 I$. Polarizing at $r+s,r-s$ shows that every bounded range-product difference $P(r\circ s)-r\circ s$ is negligible.
4. If $b\in R$ is bounded and $h$ negligible, then $\|P(b\circ h)\|=O(\eta)$. Details: for a state $\rho$ set $\omega=\rho F$. Kadison gives
   \[
   \omega((Px)^2)\le\omega(x^2)+C\eta\|x\|^2.
   \]
   Indeed replace $Px$ by $Fx$ at cost $O(\eta)\|x\|^2$, apply $(Fx)^2\le F(x^2)$, then replace $F^2$ by $F$. Put $n=h-Ph$. Then $Pn=0$, $\|n\|=O(1)$ and $\omega(n^2)=O(\eta)$ since $n^2\le2h^2+2(Ph)^2$. Apply the displayed estimate to $x=b+n$ and $x=b-n$. Both have $Px=b$. Expanding both squares gives $2|\omega(b\circ n)|\le\omega(n^2)+C'\eta=O(\eta)$. Take the supremum over $\rho$, replace $F$ by $P$ at cost $O(\eta)$, and restore $Ph$ using $\|Ph\|=O(\eta)$. This strengthens the first-insertion estimate only for negligible inputs.
5. The square estimate for $b\circ h$ uses a weighted Kadison inequality. For every $y>0$ invertible,
   \[
   F(b y^{-1}b)\ \ge\ F(b)F(y)^{-1}F(b).
   \]
   In fact $F(y)>0$ invertible and $x\mapsto F(y)^{-1/2}F(y^{1/2}x y^{1/2})F(y)^{-1/2}$ is positive unital. Apply Kadison to $x=y^{-1/2}b y^{-1/2}$ and conjugate back. This proof works for arbitrary positive maps under our hypotheses.
   
   Rescale $h$ by a fixed constant so $\|h\|\le1/2$ and let $y=(I-h^2)^{-1}$. Then $I\le y\le I+(4/3)h^2$, whence $0\le I-F(y)^{-1}\le(4/3)\|F(h^2)\| I$. Rearranging the weighted inequality gives
   \[
   0\le F(b h^2 b)
   \le D_F(b)+(4/3)\|F(h^2)\|\,\|b\|^2 I,\qquad
   D_F(b)=F(b^2)-F(b)^2\ge0 .
   \]
   Since $b$ lies in the range of $P$, $\|F(D_F(b))\|=O(\eta)$: replace $F^2(b^2)$ by $F(b^2)$ and $F(F(b)^2)$ by $F(b^2)$, using $\|F(b)-b\|=O(\eta)$. Apply $F$ to the last display and use $\|F^2(bh^2b)-F(bh^2b)\|=O(\eta)$. Thus $\|F(b h^2 b)\|=O(\eta)$. Finally
   \[
   (b\circ h)^2\le (b h^2 b+h b^2 h)/2,\qquad h b^2 h\le\|b\|^2 h^2 ,
   \]
   the first inequality being convexity of $X^*X$ for $X=bh,hb$. This proves $\|F((b\circ h)^2)\|=O(\eta)$. Undoing the fixed rescaling only changes numerical constants. Together with step 4, multiplication by a bounded range element preserves negligibility.
6. If $h,n$ are both negligible then $h\circ n$ is negligible. For $\|P(h\circ n)\|$ use Cauchy–Schwarz for every $\rho F$ on the two factors, then $\|P-F\|\le5\eta$. For the square use $(h\circ n)^2\le(h n^2 h+n h^2 n)/2\le(\|n\|^2 h^2+\|h\|^2 n^2)/2$.
7. For any fixed bracketed Jordan word on range contractions, its ambient evaluation equals its $\bullet$-evaluation plus a negligible element. This holds for variables with zero residual. If the two child evaluations are $r+h$ and $s+n$, with $r,s\in R$ and $h,n$ negligible, the parent residual is
   \[
   (r\circ s-P(r\circ s))+h\circ s+r\circ n+h\circ n .
   \]
   Steps 2–6 apply to all four terms. Each intermediate norm is bounded independently of dimension since the tree is fixed and $\|P\|\le2$. Now apply $P$ to an exact special identity evaluated in the ambient matrix algebra, and use $\|P h\|=O(\eta)$ on each residual. For the degree-four Jordan identity this proves a universal $C\eta$ bound. Rescaling gives $C\eta\|a\|^3\|b\|$. The same reasoning applies to each fixed special identity.
8. Sharpness for the package including square norm: in the spin family in the companion note, writing $F=AM$ and $u=1-1/k$, the spectral projection is $P=A(MA)^{-1}M$. Indeed $F$ has eigenvalues $1,u,0$ on scalars in the range, vectors in the range, and $\ker M$, respectively. For $x_i=A(0,e_i)$ one has $\|x_i\|=1$ and $P(x_i^2)=u I$. Thus square norm has defect $1/k\ge \|F^2-F\|/2$. This gives no matching lower bound for the isolated Jordan identity: in these examples the projected product actually is Jordan, with the vector dot product rescaled by $u$.
