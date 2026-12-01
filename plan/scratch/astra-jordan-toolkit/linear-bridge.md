# A linear Kadison bridge for the compressed Jordan identity

**[PROVED]** Draft proof, pending independent review. Write $P=\widetilde\Phi$, $A=\operatorname{im}P|_{sa}$, $x\circ y=(xy+yx)/2$, $x\bullet y=P(x\circ y)$. All operators in the estimates are Hermitian. In this scratch proof $C$ can change between displays. Every occurrence uses only scalar arithmetic on absolute constants, with $\eta\le1/16$. We normalize inputs to norm at most one, and use homogeneity at the end.

1. For $S=2\Phi-I$, $S^2=I+4(\Phi^2-\Phi)$. The real binomial series defining $R=(S^2)^{-1/2}$ commutes with $S$. Then $P=(I+SR)/2$ is a real unital projection and $\|P-\Phi\|\le(3/2)((1-4\eta)^{-1/2}-1)\le 5\eta$ on the self-adjoint part (the final constant follows by convexity using the endpoints). Unit and commutativity of the range product are exact. $\|P\|\le 1+5\eta$.

2. Kadison's inequality on Hermitians follows here directly. For $x=\sum_j t_j e_j$, write $F_j=\Phi(e_j)\ge0$, $Vh=(F_j^{1/2}h)_j$, $D=\operatorname{diag}(t_j I)$. Then $V^*V=I$ and $\Phi(x^2)-\Phi(x)^2=V^*D(I-VV^*)DV\ge0$. For any state $\rho$ put $\omega=\rho\Phi$, $s(z)=\sqrt{\omega(z^2)}$. Thus
   \[
       s(Pz)^2\le s(z)^2+C\eta\|z\|^2. \tag{1}
   \]
   Indeed replace $Pz$ by $\Phi z$ in the left square at cost $C\eta\|z\|^2$, apply Kadison, then $\rho\Phi^2(z^2)\le\omega(z^2)+\eta\|z\|^2$.

3. If $b=Pb$ is a contraction and $Pn=0$, apply (1) to $b+t n$, using $P(b+t n)=b$ and $\|b+t n\|^2\le2(1+t^2\|n\|^2)$. Choosing the worse sign of $t$, and minimizing the resulting $t^2$ term plus the constant term after division by $|t|$, gives
   \[
    |\omega(b\circ n)|\le C\sqrt\eta\big(s(n)+\sqrt\eta\|n\|\big).
   \]
   In particular, for any Hermitian $z$, with no range condition on $z$,
   \[
   |\omega(b\circ z)|\le C\big(\|Pz\|+\sqrt\eta\,s(z)+\eta\|z\|\big). \tag{2}
   \]
   Use $n=z-Pz$, $s(n)\le s(z)+\|Pz\|$. The mixed Schwarz estimate $|\omega(u\circ v)|\le s(u)s(v)$ follows from the real positive quadratic form $s^2$. The term $s(n)$ retained in (2) is essential.

4. **Propagation of small positive elements through a range sandwich.** Let $0\le Z\le I$ and $\|\Phi Z\|\le C_0\eta$ for an absolute $C_0$. Then $s(Z)^2\le \omega(Z)\le C_0\eta$ for every state considered. In particular $\|P Z\|=O(\eta)$. Applying (2) to $Z$, taking the supremum over $\rho$, and using $P=\Phi+O(\eta)$, yields $\|P(b\circ Z)\|=O(\eta)$ for every range contraction $b$.

   For any range contraction $r$, put $q_r=P(r^2)-r^2$. Kadison and $\|\Phi r-r\|=O(\eta)$ give $q_r\ge-C\eta I$. Since $Pq_r=0$, $\|\Phi q_r\|=O(\eta)$. Therefore $q_r+C\eta I$ is a bounded positive element of small $\Phi$-image. From $Y^2\le\|Y\|Y$ for $Y=q_r+C\eta I$ obtain $s(q_r)=O(\sqrt\eta)$. It follows that
   \[
   |\omega(b^2\circ Z)|\le |\omega(P(b^2)\circ Z)|+s(q_b)s(Z)=O(\eta).
   \]
   The first term uses (2) with the bounded range element $P(b^2)$ in place of $b$.

   Fix $\rho$ and set $T=\omega(b Z b)\ge0$. By the triangle inequality for $x\mapsto\omega(x^*x)^{1/2}$, applied to $bZ$ and $Zb$,
   \[
     s(b\circ Z)\le\tfrac12\{s(Z)+\sqrt T\},
   \]
   since $Zb^2 Z\le Z^2$ and $bZ^2 b\le b Z b$. In the associative ambient matrix algebra $b Z b=2 b\circ(b\circ Z)-b^2\circ Z$. Apply (2) to $z=b\circ Z$, using $\|Pz\|=O(\eta)$ from the start of step 4, to obtain
   \[
       0\le T\le C\eta+C\sqrt\eta\sqrt T .
   \]
   Completing the square gives $T=O(\eta)$, uniformly in $\rho$. In particular $s(b\circ Z)=O(\sqrt\eta)$. Scaling handles any fixed upper bound on $\|Z\|$.

5. Apply step 4 to $Z=q_r+C\eta I$, then subtract the scalar shift. Polarize $q_r$ on normalized inputs to obtain $h_{r,s}=r\circ s-P(r\circ s)$. For $r,s,b,u\in A$ in the unit ball,
   \[
     s(h_{r,s})=O(\sqrt\eta),\quad
     \|P(b\circ h_{r,s})\|=O(\eta),\quad s(b\circ h_{r,s})=O(\sqrt\eta).
   \]
   Here $s(\cdot)$ means the seminorm regardless of the choice of the subscript letter $s$ in $h_{r,s}$. Formula (2), first for $z=b\circ h_{r,s}$ then the supremum and $P=\Phi+O(\eta)$, gives
   \[
     \|P(u\circ(b\circ h_{r,s}))\|=O(\eta).
   \]
   For any pair of holes $h,k$, $\|P(h\circ k)\|=O(\eta)$ by mixed Schwarz. These statements also hold for universally bounded inputs, by multilinearity.

6. Expand $((a\bullet a)\bullet b)\bullet a$. Removing the inner projection on $P(a^2)\circ b$ costs $P(h_{P(a^2),b}\circ a)=O(\eta)$. Removing the one on $a^2$ costs $P((h_{a,a}\circ b)\circ a)=O(\eta)$. In $(a\bullet a)\bullet(b\bullet a)$, replace $P(a^2)$ and $P(b\circ a)$ by their ambient arguments. Each new term is a product of one hole with a bounded range element or a product of two holes, under the outer $P$, so the total cost is $O(\eta)$. The ambient Jordan identity cancels the leading terms. This proves the claimed homogeneous estimate $C\eta\|a\|^3\|b\|$.

7. For a range contraction $a$, $P(a^2)\ge a^2-O(\eta)I$ by step 4. Testing at a top eigenvector of $a^2$ gives the square norm lower bound, and the same order inequality gives near positivity. The product norm follows from step 1. This verifies all four proposed approximate JB axioms at $O(\eta)$.
