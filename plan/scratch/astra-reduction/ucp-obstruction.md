# A fixed-distance obstruction even for UCP maps with vanishing cb defect

**[PROVED]** Draft argument. For every $k=2^m\ge32$ there is a unital completely positive, normalized-trace-preserving $F:M_{k(k-1)}\to M_{k(k-1)}$ with $\|F^2-F\|_{\rm cb}\le2/(k-1)$ and $\|(F-E)|_{sa}\|>1/10$ for every positive unital idempotent $E$. In particular the nearby-idempotent question posed after Theorem 1.2 in Kitaev's introduction has a negative answer even in ordinary comparison norm.

1. Let $G=(\mathbb Z/2)^m$ index the standard basis of $K=\mathbb C^k$ and put $q_i=|i\rangle\langle i|$, $b_i=I-q_i$, $K_i=b_i K$. The ambient space is $H=\bigoplus_{i\in G}K_i$, with block inclusions on $H$ understood; $j_i:K_i\to K$ is the inclusion in $K$. Define
   \[
   A(x)=\bigoplus_i j_i^*xj_i,\qquad
   M(y)=(k-1)^{-1}\sum_i j_i y_{ii} j_i^*,\qquad F=AM .
   \]
   Both legs are CP by their formulas, and unital because $\sum_i b_i=(k-1)I$. For normalized traces $t_K,t_H$, we have $t_H A=t_K$ and $t_K M=t_H$ by summing block traces. In particular $t_H F=t_H$.
2. With $D(x)=\sum q_i x q_i$,
   \[
   MA(x)=\tfrac1{k-1}\sum_i b_i x b_i=x+(D(x)-x)/(k-1).
   \]
   Thus $\|F^2-F\|_{\rm cb}=\|A(MA-I)M\|_{\rm cb}\le 2/(k-1)$, since $A,M,D$ are UCP.
3. For each nonzero $g\in G$ let $s_g|i\rangle=|i+g\rangle$. It is a Hermitian unitary with zero diagonal. Set $x_g=A(s_g)$. On block $K_i$ the compression of $s_g$ kills $|i+g\rangle$ and permutes all the remaining basis vectors of $K_i$. Thus $x_g^2=I-p_g$, with $p_g$ the projection onto $\bigoplus_i\mathbb C|i+g\rangle\subset H$. The projections $(p_g)_{g\ne0}$ are orthogonal with sum $I_H$. By the definition of $M$, $M(p_g)=I_K/(k-1)$, since $i\mapsto i+g$ is a permutation of $G$. Consequently
   \[
   Fx_g=(1-1/(k-1))x_g,\quad F(x_g^2)=(1-1/(k-1))I,\quad \|x_g\|=1 .
   \]
4. Let $E$ be any positive unital idempotent, $\delta=\|(F-E)|_{sa}\|$, and let $e$ support the density matrix for $t_HE$. Since $t_HE(1-e)=0$ and $t_HF=t_H$, $1-t_H(e)\le\delta$. For every fixed Hermitian $r=Er$, Kadison gives $h=E(r^2)-r^2\ge0$. Idempotence gives $E(h)=0$, so $t_HE(h)=0$. Positivity of $h$ implies $he=0$ (write the density as $\rho$ and use $\operatorname{Tr}\rho h=\|h^{1/2}\rho^{1/2}\|_2^2$).
5. For $r=E(x_g)$, $\alpha=\delta+1/(k-1)$ gives $\|r-x_g\|\le\alpha$. The Hermitians are contractions, so $\|r^2-x_g^2\|\le2\alpha$. Thus $\|E(r^2)-I\|\le2\alpha+\delta+1/(k-1)=3\alpha$. The identity $r^2e=E(r^2)e$ implies $\|p_g e\|=\|(I-x_g^2)e\|\le5\alpha$. Therefore $p_g e p_g\le25\alpha^2 p_g$. Summing normalized traces and using step 4 yields $1-\delta\le25(\delta+1/(k-1))^2$. If $k\ge32$ and $\delta\le1/10$ this gives $0.9\le25(0.1+1/31)^2<0.44$, a contradiction.
6. The third factorization estimate also follows directly, in cb matrix-level bilinear norm. The difference $MA(xy)-M(AxAy)$ equals $(k-1)^{-1}\sum_i b_i x q_i y b_i$. The row operator with entries $b_i x q_i$ has norm $\le2\|x\|$, since it is the difference of the rows with entries $xq_i$ and $q_i x q_i$, each of norm $\le\|x\|$ by orthogonality of the $q_i$. Likewise the column with entries $q_i y b_i$ has norm $\le2\|y\|$. Use step 2 on $xy$ to obtain $\|M(AxAy)-xy\|\le6\|x\|\|y\|/(k-1)$. The proof is identical at every amplification after tensoring the projections by identities. Step 3 gives $\|F^2-F\|\ge(1-1/(k-1))/(k-1)$, so these are genuinely linear-in-defect estimates. QED.
