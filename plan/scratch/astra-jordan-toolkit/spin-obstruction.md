# A spin-factor obstruction to N4

**[PROVED]** Draft counterexample, pending independent review. For each integer $t\ge3$ there is a unital positive complex-linear $\Phi:M_N\to M_N$ such that
\[
  \|\Phi^2-\Phi\|\le 2/t,\qquad
  \inf_{E^2=E,\ E\ {\rm positive,\ unital}}\|\Phi-E\|\ge 1/3 .
\]
In fact the distance bound already holds on Hermitian inputs. The example admits a positive spin-factor factorization with all the errors in N3 at most $1/t$ on Hermitian inputs.

1. **Dimensions.** Take $m=2t^2$, partition its coordinate indices into $t$ sets of size $2t$, and let $P_j$ be the orthogonal projection in $\mathbb R^m$ deleting set $j$. Thus $\sum P_j/t=c I$, where $c=1-1/t$. Put $h=m-2t$, $d=2^{h/2}$ and $N=td<2^{m/2}$. Let $S_m=\mathbb R\oplus\mathbb R^m$ have spin product $(a,v)\circ(b,w)=(ab+\langle v,w\rangle,aw+bv)$, cone $a\ge |v|$, and norm $|a|+|v|$. [CITED] Hanche-Olsen–Størmer (HOS), 6.1.3 and 6.1.6.

2. **Local channels.** On $\mathbb C^d$ choose $h$ anticommuting Hermitian unitaries $\gamma_i$ for each retained index set. Explicitly for $h=2k$ take the $2k$ Pauli strings $Z^{\otimes(l-1)}\otimes X\otimes I^{\otimes(k-l)}$ and the same expression with $Y$ in position $l$, for $1\le l\le k$. The first position at which the strings anticommute gives the single minus sign. They have normalized trace zero and $\tau(\gamma_i\gamma_j)=\delta_{ij}$. Write $\gamma_j(v)$ for the corresponding real linear combination on the retained indices, so $\gamma_j(v)^2=|P_jv|^2 I$.

   On Hermitians define
   \[
   D(a,v)=\bigoplus_j(aI+\gamma_j(v)),\qquad
   U(B)=\frac1t\sum_j\big(\tau(B_{jj}),u_j(B_{jj})\big),
   \]
   where the $i$ coordinate of $u_j(C)$ is $\tau(C\gamma_i)$ at retained indices and zero elsewhere. $D$ is positive by the square identity. For $C\ge0$, duality against Euclidean unit vectors and $\|\gamma_j(v)\|\le1$ give $|u_j(C)|\le\tau(C)$. Thus $U$ is positive. Both maps are unital and contractive on Hermitians. Orthogonality of Pauli strings gives $UD(a,v)=(a,cv)$. Let $\Phi$ be the unique complex-linear extension of $DU$. It is positive and unital, as positivity only tests Hermitian matrices.

3. **Defects.** With $F(B)=\tau_N(B)I$, the preceding identity gives $\Phi^2-\Phi=-(\Phi-F)/t$, first on Hermitians and hence complex-linearly. Both maps have full complex operator norm one. For completeness, on any unitary $V=\sum\lambda_i e_i$, a unital positive map $\Psi$ takes $V$ to the compression of the unitary $\operatorname{diag}(\lambda_i I)$ by the isometry $x\mapsto(\Psi(e_i)^{1/2}x)_i$. Any matrix contraction is the average of two unitaries by singular value decomposition and the scalar identity $s=(e^{i\arccos s}+e^{-i\arccos s})/2$. This proves the claimed bound in the norm of NORTHSTAR. Moreover
   \[
     U(D(a,v)\circ D(b,w))=(ab+c\langle v,w\rangle,\ c(aw+bv)).
   \]
   This gives the three N3 estimates $0,1/t,1/t$ respectively. Testing $\Phi^2-\Phi$ on $D(0,v)$ for a coordinate unit vector gives norm $c/t$, hence the defect is comparable to $1/t$.

4. **The rank of a nearby projection.** Work over the reals on Hermitian inputs. The projection $Q=D(UD)^{-1}U$ has range $D(S_m)$, of dimension $m+1$. Its distance to $\Phi$ is at most $(1/c-1)=1/(t-1)$ by contractivity of the two maps. If $E$ is a positive unital projection within distance $\delta<1/3$ of $\Phi$ on Hermitians, then $\|E-Q\|<1$. The restriction of either projection to the other's image is injective, since $Qx=x$ and $Ex=0$ imply $\|x\|\le\|Q-E\|\|x\|$, and conversely. Hence their real ranks agree.

5. **The Jordan rank.** [CITED] Effros–Størmer Theorem 1.4 makes $J=\operatorname{im}E|_{sa}$ a JC-algebra in its inherited norm and the product $E(x\circ y)$. Its unit is $I$. If $p$ is a nonzero projection of $J$, then $p=E(p^2)\ge0$ in the ambient matrix order, and $\|p\|=1$ by the JB square norm. Since $p=Ep$,
   \[
   1-\delta\le\|\Phi p\|=\|DU p\|\le\|U p\|.
   \]
   The positive spin element $U p=(a,v)$ satisfies $\|U p\|\le2a$. Thus $a\ge(1-\delta)/2>1/3$. Three nonzero orthogonal Jordan idempotents with sum $I$ are impossible, since their scalar coefficients under $U$ add up to one. Any Jordan frame of size at least three would yield such a partition by grouping its members. By [CITED] HOS 2.9.4, 2.9.6 and 2.9.8 a finite-dimensional JB-algebra of rank at most two and dimension greater than two is a single spin factor. It follows that $J$ is isomorphic to $S_m$.

6. **Faithful corner of the prescribed dimension.** The JC-algebra conclusion alone allows arbitrary representation dimension. Use [CITED] Effros–Størmer Lemma 1.2(2),(3) and its support discussion: if $e$ is the support of $E$, range elements commute with $e$, $eE(z)e=eze$ on the generated Jordan algebra, and $E(x)=E(exe)$. Thus $r\mapsto ere$ is a unital injective Jordan homomorphism of $J$ into $(eM_N e)_{sa}$ (unit $e$). A spin basis therefore gives $m$ anticommuting Hermitian unitaries on the nonzero space $e\mathbb C^N$.

7. **Dimension contradiction.** Pair these generators and form the $m/2$ commuting Hermitian involutions $i\gamma_{2l-1}\gamma_{2l}$. Their joint sign eigenspaces decompose $e\mathbb C^N$. Conjugation by the unitary $\gamma_{2l-1}$, or its action on vectors, flips exactly sign $l$ and preserves the other signs. From one nonzero joint eigenspace all $2^{m/2}$ must be nonzero. This gives $N\ge2^{m/2}$, contradicting step 1. Consequently $\delta\ge1/3$.

8. **Sharpness of the full N1 defect.** Here $Q$ is the spectral projection for the cluster of eigenvalues $1,c$ near one (for $t\ge3$), since $\Phi$ vanishes on $\ker U$ and acts on $D(S_m)$ as $UD$ in these coordinates. For a coordinate unit vector $v$, $x=D(0,v)$ has norm one and $Q(x^2)=c I$. Thus the lower square-norm axiom costs at least $1/t\ge\|\Phi^2-\Phi\|/2$. This example has exact Jordan compressed product in the coordinates $D$, with the Euclidean form scaled by $c$. The lower bound concerns the entire axiom list, not the Jordan identity alone.

References: [Effros–Størmer, pp. 129–132](https://www.mscand.dk/article/download/11830/9846), [Hanche-Olsen–Størmer, §§2.9 and 6.1](https://hanche.folk.ntnu.no/joa/).
