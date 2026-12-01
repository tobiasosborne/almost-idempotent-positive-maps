# Referee Report: Spin-Factor Obstruction to N4

**Reviewer:** `neon-verify-spin`  
**Target under review:** [`plan/scratch/astra-jordan-toolkit/spin-obstruction.md`](/home/tobias/Projects/almost-idempotent-positive-maps/plan/scratch/astra-jordan-toolkit/spin-obstruction.md)  
**Independent verification script:** [`plan/scratch/neon-verify-spin/verify_spin.py`](/home/tobias/Projects/almost-idempotent-positive-maps/plan/scratch/neon-verify-spin/verify_spin.py)

## Verdict: **CORRECT**

Every step of the counterexample to target N4 in [`NORTHSTAR.md`](/home/tobias/Projects/almost-idempotent-positive-maps/NORTHSTAR.md) is mathematically valid and complete. For every integer $t \ge 3$, the construction yields a positive unital complex-linear map $\Phi : M_N \to M_N$ ($N = t \cdot 2^{t^2 - t}$) with
$$\|\Phi^2 - \Phi\|_{M_N \to M_N} \le \frac{2}{t}, \qquad \inf_{\substack{E : M_N \to M_N \text{ linear,}\\ E \ge 0,\ E(I)=I,\ E^2=E}} \|\Phi - E\|_{M_N \to M_N} \ge \inf \|\Phi - E\|_{(M_N)_{sa} \to (M_N)_{sa}} \ge \frac{1}{3},$$
where norms are induced by the spectral operator norm on $M_N(\mathbb{C})$, matching [`NORTHSTAR.md`](/home/tobias/Projects/almost-idempotent-positive-maps/NORTHSTAR.md). The auxiliary claims (N3 factorization errors at most $1/t$ on Hermitians, and Step 8 sharpness of the full N1 JB-axiom defect) are also correct.

No mathematical gaps or errors were found. A short list of optional expositional clarifications for publication polish is collected at the end.

---

## Step-by-Step Audit

### Step 1: Dimensions and spin factor $S_m$
- Parameters: for $t \ge 3$, $m = 2t^2 \ge 18$ is even, partitioned into $t$ disjoint index blocks $B_1, \dots, B_t$ of size $2t$. Letting $K_j = \{1,\dots,m\} \setminus B_j$ and $P_j$ be coordinate projection onto $K_j$, every coordinate belongs to $t-1$ sets $K_j$, so $\frac{1}{t}\sum_{j=1}^t P_j = c I$ with $c = 1 - 1/t \ge 2/3$.
- $h = m - 2t = 2t(t-1)$ is even, $d = 2^{h/2} = 2^{t^2-t}$, and $N = t d = t \cdot 2^{t^2-t}$. Since $2^{m/2} = 2^{t^2}$ and $t < 2^t$ for all $t \ge 1$, we have $N = (t/2^t)\, 2^{m/2} < 2^{m/2}$. (For $t=3$: $m=18$, $h=12$, $d=64$, $N=192 < 512 = 2^9$.)
- Citations to Hanche-Olsen–Størmer ([`refs/hos/joa-m.md`](/home/tobias/Projects/almost-idempotent-positive-maps/refs/hos/joa-m.md), 6.1.3 and 6.1.6): verified verbatim. On $S_m = \mathbb{R} \oplus \mathbb{R}^m$ with $(a,v)\circ(b,w) = (ab+\langle v,w\rangle, aw+bv)$, Lemma 6.1.3 establishes the JB-algebra structure with norm $\|(a,v)\| = |a| + |v|$, and 6.1.6 establishes the positive cone $S_m^+ = \{(a,v) : a \ge |v|\}$, matching the order-unit norm for unit $(1,0)$.

**Status:** Checked, exact.

---

### Step 2: Local channels $D$, $U$, positivity, $UD$, and complex extension $\Phi$
- **Clifford generators:** For $h = 2k$, the $2k$ Pauli strings $A_l = Z^{\otimes(l-1)} \otimes X \otimes I^{\otimes(k-l)}$ and $B_l = Z^{\otimes(l-1)} \otimes Y \otimes I^{\otimes(k-l)}$ ($1 \le l \le k$) on $\mathbb{C}^{2^k}$ are Hermitian, square to $I_d$, have normalized trace $\tau(\gamma) = \frac{1}{d}\operatorname{Tr}(\gamma) = 0$ (each contains an $X$ or $Y$ tensor factor), and pairwise anticommute: for $l = l'$, $X$ and $Y$ anticommute at slot $l$; for $l < l'$, slot $l$ pairs $\{X,Y\}$ with $Z$ (one minus sign) while slots $<l$ have $Z,Z$ and slots $>l$ have $I$ in the first string. Hence $\tau(\gamma_a \gamma_b) = -\tau(\gamma_b \gamma_a) = 0$ for $a \ne b$, giving $\tau(\gamma_a \gamma_b) = \delta_{ab}$.
- Writing $\gamma_{j,i}$ ($i \in K_j$) for the $h$ generators assigned to block $j$'s retained index set and $\gamma_j(v) = \sum_{i \in K_j} v_i \gamma_{j,i}$, anticommutation gives $\gamma_j(v)^2 = |P_j v|^2 I_d$ for all $v \in \mathbb{R}^m$, so $\|\gamma_j(v)\| = |P_j v| \le |v|$.
- **Positivity, unitality, contractivity of $D$:** $D(a,v) = \bigoplus_{j=1}^t (aI_d + \gamma_j(v))$ is $\mathbb{R}$-linear with $D(1,0) = I_N$. If $(a,v) \in S_m^+$ ($a \ge |v|$), then in each block $\|\gamma_j(v)\| = |P_j v| \le |v| \le a$, so $a I_d + \gamma_j(v) \ge 0$, hence $D(a,v) \ge 0$. Contractivity $\|D(a,v)\| = |a| + \max_j |P_j v| \le |a| + |v|$ holds immediately (and automatically for positive unital maps between order-unit spaces).
- **Positivity, unitality, contractivity of $U$ (checked in detail):**
  For $B \in (M_N)_{sa}$, each diagonal block $B_{jj} \in (M_d)_{sa}$ is Hermitian, so $(u_j(B_{jj}))_i = \tau(B_{jj}\gamma_{j,i}) \in \mathbb{R}$ for $i \in K_j$ (and $0$ otherwise). For $B = I_N$, $\tau(I_d) = 1$ and $\tau(\gamma_{j,i}) = 0$, so $U(I_N) = (1,0)$.
  If $B \ge 0$ in $M_N$ (even with arbitrary off-diagonal blocks), every diagonal block $C = B_{jj}$ satisfies $C \ge 0$. For any unit vector $v \in \mathbb{R}^m$,
  $$\langle u_j(C), v \rangle = \sum_{i \in K_j} \tau(C \gamma_{j,i}) v_i = \tau(C \gamma_j(v)).$$
  Because $\gamma_j(v)$ is Hermitian with $\|\gamma_j(v)\| = |P_j v| \le |v| = 1$, we have $I_d - \gamma_j(v) \ge 0$, hence
  $$\tau(C) - \tau(C \gamma_j(v)) = \tau\big(C^{1/2}(I_d - \gamma_j(v)) C^{1/2}\big) \ge 0.$$
  Taking $\sup_{|v|=1}$ gives $|u_j(C)| \le \tau(C)$ (note this is sharp, attained by $C = \frac{1}{2}(I_d + \gamma_j(v))$ for $|P_j v|=1$). Thus each $(\tau(B_{jj}), u_j(B_{jj})) \in S_m^+$, and convexity of the cone $S_m^+$ gives $U(B) \in S_m^+$. Contractivity on $(M_N)_{sa}$ follows from positivity and unitality: $\|B\| \le 1 \implies I_N \pm B \ge 0 \implies (1 \pm a, \pm v) \in S_m^+ \implies |a| + |v| \le 1$.
- **Composition $UD(a,v) = (a, cv)$:** Block $j$ of $D(a,v)$ is $aI_d + \sum_{r \in K_j} v_r \gamma_{j,r}$, which has normalized trace $a$, and for $i \in K_j$, $\tau((aI_d + \sum_{r \in K_j} v_r \gamma_{j,r})\gamma_{j,i}) = v_i$, so $u_j(D(a,v)_{jj}) = P_j v$. Averaging over $j=1,\dots,t$ yields $(a, \frac{1}{t}\sum_j P_j v) = (a, cv)$.
- **Complex-linear extension $\Phi$:** Every $X \in M_N$ decomposes uniquely as $X = A + iB$ with $A, B \in (M_N)_{sa}$; setting $\Phi(X) = DU(A) + i DU(B)$ defines the unique complex-linear extension. It is unital ($\Phi(I_N) = I_N$) and positive (since $X \ge 0 \implies X \in (M_N)_{sa} \implies \Phi(X) = DU(X) \ge 0$).

**Status:** Checked, exact.

---

### Step 3: Algebraic identity, full complex operator norm, and N3 errors
- **Identity $\Phi^2 - \Phi = -(\Phi - F)/t$:** Since $N = td$, the scalar coordinate of $U(B)$ is $\frac{1}{t}\sum_j \tau(B_{jj}) = \frac{1}{td}\operatorname{Tr}(B) = \tau_N(B)$, so $D(a,0) = \tau_N(B) I_N = F(B)$. For $B \in (M_N)_{sa}$ with $U(B) = (a, v)$,
  $$(\Phi^2 - \Phi)(B) = D(UD(a,v)) - D(a,v) = D(a, cv) - D(a, v) = D(0, (c-1)v) = -\frac{1}{t} D(0, v) = -\frac{1}{t}(\Phi - F)(B).$$
  Both sides are complex-linear on $M_N = (M_N)_{sa} + i(M_N)_{sa}$, so the identity holds on all of $M_N(\mathbb{C})$.
- **Full complex operator-norm bound (Russo–Dye proof):** Checked line by line.
  1. Let $\Psi : M_N \to M_N$ be linear, positive, and unital. Any unitary $V \in M_N$ has spectral decomposition $V = \sum_{i=1}^N \lambda_i e_i$ with $|\lambda_i| = 1$, $e_i \ge 0$, $\sum_i e_i = I_N$. Then $\Psi(e_i) \ge 0$ and $\sum_i \Psi(e_i) = I_N$, so $W : \mathbb{C}^N \to \bigoplus_{i=1}^N \mathbb{C}^N$, $Wx = (\Psi(e_i)^{1/2} x)_i$, satisfies $W^* W = \sum_i \Psi(e_i) = I_N$ (isometry). With the unitary $\Lambda = \operatorname{diag}(\lambda_i I_N)$, $W^* \Lambda W = \sum_i \lambda_i \Psi(e_i) = \Psi(V)$, giving $\|\Psi(V)\| \le \|W^*\| \|\Lambda\| \|W\| = 1$.
  2. Any contraction $X \in M_N$ ($\|X\| \le 1$) has SVD $X = U_1 \Sigma U_2^*$ with singular values $s_k \in [0,1]$. Writing $s_k = \frac{1}{2}(e^{i\arccos s_k} + e^{-i\arccos s_k})$ expresses $\Sigma$, and hence $X$, as the average of two unitaries. By linearity and triangle inequality, $\|\Psi(X)\| \le 1$. Since $\Psi(I_N) = I_N$, $\|\Psi\|_{M_N \to M_N} = 1$.
  3. Applying this to both $\Phi$ and $F$ gives $\|\Phi^2 - \Phi\|_{M_N \to M_N} = \frac{1}{t}\|\Phi - F\|_{M_N \to M_N} \le \frac{1}{t}(\|\Phi\| + \|F\|) = \frac{2}{t}$.
- **Lower bound $c/t$:** For a coordinate unit vector $e_1 \in \mathbb{R}^m$, $e_1 \in K_j$ for $t-1 \ge 2$ blocks and $e_1 \notin K_j$ for $1$ block, so $\|D(0, e_1)\| = \max_j |P_j e_1| = 1$. Since $F(D(0,e_1)) = 0$ and $\Phi(D(0,e_1)) = c D(0,e_1)$, $\|(\Phi^2 - \Phi)(D(0,e_1))\| = \frac{c}{t}$.
- **N3 product identity and bounds:** Polarization of $\gamma_j(v)^2 = |P_j v|^2 I_d$ gives $\gamma_j(v)\circ\gamma_j(w) = \langle P_j v, P_j w\rangle I_d$, so block $j$ of $D(a,v)\circ D(b,w)$ is $(ab + \langle P_j v, P_j w\rangle) I_d + \gamma_j(aw + bv)$. Applying $U$ averages $P_j$ to $c I$, giving $U(D(a,v)\circ D(b,w)) = (ab + c\langle v,w\rangle,\, c(aw+bv))$. The three N3 errors on Hermitians are:
  1. $\|DU - \Phi\|_{sa} = 0$;
  2. $\|(UD - I)(a,v)\|_{S_m} = \frac{1}{t}|v| \le \frac{1}{t}\|(a,v)\|_{S_m}$ (norm $1/t$);
  3. $\|U(D(a,v)\circ D(b,w)) - (a,v)\circ(b,w)\|_{S_m} = \frac{1}{t}(|\langle v,w\rangle| + |aw+bv|) \le \frac{1}{t}(|a|+|v|)(|b|+|w|)$ (norm $1/t$).

**Status:** Checked, exact.

---

### Step 4: Rank equality for a nearby positive unital projection $E$
- Since $UD(a,v) = (a, cv)$ with $c = 1 - 1/t > 0$, $UD$ is invertible with $(UD)^{-1}(a,v) = (a, c^{-1}v)$. In particular, $D$ is injective, so $Q = D(UD)^{-1}U$ is an $\mathbb{R}$-linear projection on $(M_N)_{sa}$ with range $D(S_m)$ of real dimension $m+1$.
- Distance $\|Q - \Phi\|_{sa}$: since $((UD)^{-1} - I)(a,v) = (0, (c^{-1}-1)v) = (0, \frac{1}{t-1}v)$ has operator norm $\frac{1}{t-1}$ on $S_m$, contractivity of $D$ and $U$ yields
  $$\|Q - \Phi\|_{sa} = \|D((UD)^{-1} - I)U\|_{sa} \le \frac{1}{t-1} \le \frac{1}{2} \qquad (t \ge 3).$$
  *(Note: Our numerics confirm that $\|Q - \Phi\|_{sa}$ genuinely exceeds $1/t$ for $t=3$—attaining $(1+\sqrt{2})/6 \approx 0.4024$—so the drafter's bound $1/(t-1) = 1/2$ and restriction $t \ge 3$ are sharp in structure and well chosen.)*
- Any positive linear projection $E : M_N \to M_N$ maps $(M_N)_{sa}$ into itself (via $A = A_+ - A_-$), so $E|_{sa}$ is an $\mathbb{R}$-linear projection on $(M_N)_{sa}$ with $\delta := \|E - \Phi\|_{sa} \le \|E - \Phi\|$.
- If $\delta < 1/3$, then $\|E - Q\|_{sa} \le \delta + \frac{1}{t-1} < \frac{1}{3} + \frac{1}{2} = \frac{5}{6} < 1$.
- If $x \in \operatorname{im}(Q)$ and $Ex = 0$, then $\|x\| = \|(Q-E)x\| \le \|Q-E\|_{sa}\|x\|$, forcing $x = 0$; symmetrically $Q|_{\operatorname{im}(E|_{sa})}$ is injective. Since both spaces are finite-dimensional, $\dim_{\mathbb{R}} \operatorname{im}(E|_{sa}) = \dim_{\mathbb{R}} \operatorname{im}(Q) = m + 1$.

**Status:** Checked, exact.

---

### Step 5: Effros–Størmer Theorem 1.4, Jordan rank $\le 2$, and HOS §2.9 classification
- **Verification of Effros–Størmer Theorem 1.4** against [`refs/effros-stormer-1979/ocr-pages/page-05.png`](/home/tobias/Projects/almost-idempotent-positive-maps/refs/effros-stormer-1979/ocr-pages/page-05.png) and [`page-06.png`](/home/tobias/Projects/almost-idempotent-positive-maps/refs/effros-stormer-1979/ocr-pages/page-06.png) (Math. Scand. 45, 1979, pp. 131–132):
  - Theorem 1.4 applies to any unital JC-algebra $A$ and any unital positive projection $P : A \to A$. Here $A = (M_N)_{sa}$ and $P = E|_{sa}$.
  - Theorem 1.4(1) proves $P(A) = J$ is a JC-algebra under the given vector operations, the product $r * s = P(r \circ s)$, and the **inherited norm** (explicitly shown on p. 132 via the isometry $(P(A)+N)/N \to P(A)$: $\|r+n\| \ge \|P(r+n)\| = \|r\| \ge \|r+N\|$). Its unit is $I_N$ since $E(I_N \circ r) = E(r) = r$.
  - Every JC-algebra is a JB-algebra ([`refs/hos/joa-m.md`](/home/tobias/Projects/almost-idempotent-positive-maps/refs/hos/joa-m.md), 3.1.4), hence satisfies $\|x * x\| = \|x\|^2$ and is formally real (3.3.8, or directly from $B(H)_{sa}$).
- **Trace/scalar lower bound on projections of $J$:**
  Let $p \in J$ be a nonzero idempotent ($p * p = p$, i.e. $E(p^2) = p$).
  - Since $p \in (M_N)_{sa}$, its ambient matrix square $p^2 \ge 0$, and positivity of $E$ gives $p = E(p^2) \ge 0$ in $M_N$.
  - Since $(J, *, \|\cdot\|)$ is a JB-algebra, $\|p\| = \|p * p\| = \|p\|^2$; with $p \ne 0$, $\|p\| = 1$.
  - Since $Ep = p$ and $\|E - \Phi\|_{sa} = \delta$, reverse triangle inequality gives $\|\Phi(p)\| \ge \|p\| - \|(E-\Phi)(p)\| \ge 1 - \delta$.
  - Contractivity of $D$ gives $1 - \delta \le \|DU(p)\| \le \|U(p)\|_{S_m}$.
  - Since $p \ge 0$ and $U$ is positive, $U(p) = (a, v) \in S_m^+$ satisfies $a \ge |v| \ge 0$, so $\|U(p)\|_{S_m} = a + |v| \le 2a$.
  - Thus $a \ge (1-\delta)/2 > 1/3$ for $\delta < 1/3$.
- **Impossibility of $\ge 3$ orthogonal idempotents summing to $I$:**
  If $p_1, p_2, p_3 \in J$ are nonzero pairwise orthogonal idempotents with $p_1 + p_2 + p_3 = I_N$, then $U(p_1) + U(p_2) + U(p_3) = U(I_N) = (1,0)$, so their scalar parts $a_1, a_2, a_3$ satisfy $1 = a_1 + a_2 + a_3 > 1/3 + 1/3 + 1/3 = 1$, a contradiction. If $p_1, \dots, p_r$ ($r \ge 3$) is any family of pairwise orthogonal nonzero idempotents summing to $I_N$, setting $q_1 = p_1$, $q_2 = p_2$, $q_3 = \sum_{i=3}^r p_i$ gives three nonzero orthogonal idempotents summing to $I_N$ (note $q_3 * q_3 = q_3$ by orthogonality, and $q_3 \ne 0$ because $p_3 * q_3 = p_3 \ne 0$).
- **Careful audit of the HOS §2.9 classification step** ([`refs/hos/joa-m.md`](/home/tobias/Projects/almost-idempotent-positive-maps/refs/hos/joa-m.md), 2.9.4, 2.9.6, 2.9.8):
  - Because $J$ is a finite-dimensional unital formally real Jordan algebra, HOS Theorem 2.9.6 decomposes $J$ as a direct sum of simple finite-dimensional formally real unital Jordan algebras:
    $$J \cong J_1 \oplus \cdots \oplus J_s,$$
    and (using Lemma 2.9.4(iii)) each simple summand $J_\alpha$ contains $n_\alpha \ge 1$ pairwise orthogonal minimal idempotents with sum $1_\alpha$.
  - Taking these together across all summands yields $r = \sum_{\alpha=1}^s n_\alpha$ pairwise orthogonal nonzero minimal idempotents in $J$ with sum $1_J = I_N$. By the preceding bound, $r = \sum_{\alpha=1}^s n_\alpha \le 2$.
  - Since $\dim_{\mathbb{R}} J = m + 1 = 2t^2 + 1 \ge 19 > 2$, we have $s \ge 1$. Checking **all** tuples $(n_1, \dots, n_s)$ of positive integers with $\sum_{\alpha=1}^s n_\alpha \le 2$:
    1. $s = 1,\ n_1 = 1$: HOS 2.9.6 gives $J \cong \mathbb{R}$, so $\dim_{\mathbb{R}} J = 1$ — impossible.
    2. $s = 2,\ n_1 = n_2 = 1$ (non-factor of rank $2$): HOS 2.9.6 gives $J_1 \cong \mathbb{R}$ and $J_2 \cong \mathbb{R}$, so $J \cong \mathbb{R} \oplus \mathbb{R}$ and $\dim_{\mathbb{R}} J = 2$ — impossible!
    3. $s = 1,\ n_1 = 2$: $J$ is **simple** and contains two minimal projections with sum $1$. By HOS Theorem 2.9.8, $J$ is a finite-dimensional spin factor $H \oplus \mathbb{R}1$.
    4. Any direct sum with a spin factor plus another summand (e.g. $S_k \oplus \mathbb{R}$ or $S_k \oplus S_{k'}$) has $\sum n_\alpha \ge 3$, already ruled out; any $H_n(\mathbb{R}/\mathbb{C}/\mathbb{H})$ for $n \ge 3$ or $H_3(\mathbb{O})$ has $n_\alpha \ge 3$, already ruled out.
  - Thus $J$ is necessarily a single spin factor of dimension $m+1$, hence $\dim H = m$ and $J \cong S_m$ (HOS 2.9.7 / 6.1.5).

**Status:** Checked, exact. The "dimension greater than two" hypothesis in the draft precisely eliminates both $\mathbb{R}$ and the non-factor $\mathbb{R} \oplus \mathbb{R}$.

---

### Step 6: Faithful corner via Effros–Størmer Lemma 1.2 and anticommuting symmetries
- **Verification of Effros–Størmer Lemma 1.2 and support discussion** against [`refs/effros-stormer-1979/ocr-pages/page-03.png`](/home/tobias/Projects/almost-idempotent-positive-maps/refs/effros-stormer-1979/ocr-pages/page-03.png) and [`page-04.png`](/home/tobias/Projects/almost-idempotent-positive-maps/refs/effros-stormer-1979/ocr-pages/page-04.png) (pp. 129–130):
  - $M = (M_N)_{sa}$ is finite-dimensional, hence weakly closed (a JW-algebra), and $P = E|_{sa}$ is automatically normal (ultraweakly continuous).
  - The support projection $e = I_N - f$ ($f$ maximal projection with $E(f) = 0$) satisfies $E(x) = E(exe)$ for all $x \in (M_N)_{sa}$ and $E(a) = 0 \iff eae = 0$ for $a \in (M_N)_+$. We verified Effros–Størmer's proofs of Lemma 1.1 and Lemma 1.2(1)–(3) line by line (noting only a harmless internal typo in Effros–Størmer p. 130 referring to Lemma 1.1 as "Lemma 2.1", and verifying that $P((ere)^2) = P(rer)$ holds because $e(rer)e = (ere)^2$).
  - $e \ne 0$ because $E(I_N) = I_N \ne 0$, so $V := e\mathbb{C}^N$ is a nonzero subspace of $\mathbb{C}^N$ with $1 \le \dim_{\mathbb{C}} V \le N$.
  - Lemma 1.2(2) gives $er = re$ for all $r \in J$; Lemma 1.2(3) gives $eE(z)e = eze$ for all $z \in [J]$ (in particular $z = r \circ s$ for $r, s \in J$).
- **Unital injective Jordan homomorphism $\pi : J \to (e M_N e)_{sa}$, $\pi(r) = ere$:**
  - Unital: $\pi(I_N) = e I_N e = e = I_V$.
  - Injective: if $r \in J$ and $ere = 0$, then $r = E(r) = E(ere) = 0$.
  - Jordan homomorphism from $(J, *)$ into $((e M_N e)_{sa}, \circ)$: for $r, s \in J$,
    $$\pi(r * s) = e E(r \circ s) e = e(r \circ s)e = \frac{1}{2} e(rs + sr)e = \frac{1}{2}(ere\cdot ese + ese\cdot ere) = \pi(r) \circ \pi(s),$$
    where the second equality is Lemma 1.2(3) and the fourth uses $er = re$, $es = se$, $e^2 = e$ (Lemma 1.2(2)).
- **From Jordan representation of $S_m$ to anticommuting Hermitian unitaries in $B(V)$:**
  Composing an isomorphism $\phi : S_m \xrightarrow{\sim} J$ (necessarily unital, as units are unique) with $\pi$ gives a unital injective Jordan homomorphism $\psi : S_m \to B(V)_{sa}$. Setting $\Gamma_a := \psi(0, e_a)|_V \in B(V)_{sa}$ for the standard orthonormal basis $e_1, \dots, e_m$ of $\mathbb{R}^m$:
  - $\Gamma_a$ is Hermitian on $V$;
  - $\Gamma_a^2 = \Gamma_a \circ \Gamma_a = \psi((0,e_a)\circ(0,e_a)) = \psi(1,0) = I_V$, so $\Gamma_a$ is a Hermitian unitary on $V$;
  - For $a \ne b$, $\frac{1}{2}(\Gamma_a \Gamma_b + \Gamma_b \Gamma_a) = \Gamma_a \circ \Gamma_b = \psi((0,e_a)\circ(0,e_b)) = \psi(0,0) = 0$, so $\Gamma_a \Gamma_b = -\Gamma_b \Gamma_a$ in the associative algebra $B(V)$.

**Status:** Checked, exact.

---

### Step 7: Representation-dimension bound $2^{m/2}$ and contradiction
- Since $m = 2t^2$ is even, $k := m/2 = t^2 \in \mathbb{Z}_{\ge 1}$. Define $S_l := i \Gamma_{2l-1}\Gamma_{2l} \in B(V)$ for $l = 1, \dots, k$.
  - Hermitian: $S_l^* = -i \Gamma_{2l}\Gamma_{2l-1} = i \Gamma_{2l-1}\Gamma_{2l} = S_l$.
  - Involution: $S_l^2 = -\Gamma_{2l-1}\Gamma_{2l}\Gamma_{2l-1}\Gamma_{2l} = \Gamma_{2l-1}^2 \Gamma_{2l}^2 = I_V$.
  - Pairwise commuting: for $l \ne l'$, the four indices are distinct, so moving both factors of $S_l$ past both factors of $S_{l'}$ gives $(-1)^4 = +1$, hence $S_l S_{l'} = S_{l'} S_l$.
- Simultaneous diagonalization decomposes $V = \bigoplus_{\varepsilon \in \{-1,+1\}^k} V_\varepsilon$.
- For each $l$, $\Gamma_{2l-1}$ is unitary, satisfies $\Gamma_{2l-1} S_l \Gamma_{2l-1} = -S_l$ and $\Gamma_{2l-1} S_{l'} \Gamma_{2l-1} = S_{l'}$ for $l' \ne l$, and therefore maps $V_\varepsilon$ bijectively onto $V_{\varepsilon'}$ where only sign $l$ is flipped.
- Since $V \ne \{0\}$, at least one $V_{\varepsilon^{(0)}} \ne \{0\}$, so all $2^k = 2^{m/2}$ joint eigenspaces have equal dimension $\ge 1$.
- Hence $N \ge \dim_{\mathbb{C}} V \ge 2^{m/2}$, contradicting $N = t \cdot 2^{(m-2t)/2} < 2^{m/2}$ from Step 1. (Note that for general $m$, the same pairing gives $\dim_{\mathbb{C}} V \ge 2^{\lfloor m/2 \rfloor}$; here $m$ is even.)
- Therefore no positive unital idempotent $E$ can satisfy $\|E - \Phi\|_{sa} < 1/3$, so $\inf \|\Phi - E\| \ge \inf \|\Phi - E\|_{sa} \ge 1/3$.

**Status:** Checked, exact.

---

### Step 8: Sharpness of the full N1 defect
- On $(M_N)_{sa} = D(S_m) \oplus \ker(U)$ (and its complexification), $\Phi$ is diagonalizable with eigenvalues $1$ on $\mathbb{R} I_N$, $c = 1 - 1/t$ on $D(0, \mathbb{R}^m)$, and $0$ on $\ker U$. For $t \ge 3$, $c \ge 2/3 > 1/2$, so $Q = D(UD)^{-1}U$ is indeed the spectral projection $\theta(2\Phi - 1)$ for the eigenvalues near $1$.
- For a coordinate unit vector $v = e_1$, $x = D(0, e_1)$ has $\|x\| = 1$, $x^2$ equals $I_d$ on $t-1$ blocks and $0$ on $1$ block, so $U(x^2) = (c, 0)$ and $Q(x^2) = c I_N$. Hence $|\|x \bullet x\| - \|x\|^2| = 1 - c = 1/t \ge \|\Phi^2 - \Phi\|/2$.
- Moreover, $Q(D(a,v)\circ D(b,w)) = D((UD)^{-1}U(D(a,v)\circ D(b,w))) = D(ab + c\langle v,w\rangle, aw+bv)$, which is isomorphic as an algebra to $S_m$ via $(a,v) \mapsto (a, \sqrt{c}\,v)$, so the Jordan identity holds with defect $0$ while the square-norm axiom fails by $1/t$.

**Status:** Checked, exact.

---

## Independent Numerical Verification

We wrote an independent script [`plan/scratch/neon-verify-spin/verify_spin.py`](/home/tobias/Projects/almost-idempotent-positive-maps/plan/scratch/neon-verify-spin/verify_spin.py) and ran it directly at **$t = 3$** ($m=18, h=12, d=64, N=192 < 512 = 2^9$ — completely feasible in dense arithmetic) as well as **$t = 2$** ($m=8, h=4, d=4, N=8 < 16 = 2^4$, where the full $64\times 64$ superoperator matrix and Choi matrix were also formed explicitly).

Key verified quantities:

| Check | $t=2$ ($N=8$, $2^{m/2}=16$) | $t=3$ ($N=192$, $2^{m/2}=512$) | Expected / Bound |
|---|---|---|---|
| $\max\|(\sum P_j)/t - c I\|$ | $0.00 \times 10^0$ | $1.11 \times 10^{-16}$ | $0$ |
| Clifford generators (Herm, $g^2=I$, $\tau=0$, anticomm, $\tau(g_a g_b)=\delta_{ab}$) | $0.00 \times 10^0$ | $0.00 \times 10^0$ | $0$ |
| $\max \|\gamma_j(v)^2 - |P_j v|^2 I\|$ | $3.55 \times 10^{-15}$ | $1.07 \times 10^{-14}$ | $0$ |
| $D(|v|,v)$ min eigenvalue / $\max \|D(x)\|/\|x\|$ | $5.09 \times 10^{-2}$ / $0.9822$ | $1.38 \times 10^{-1}$ / $0.9725$ | $\ge 0$ / $\le 1$ |
| $U$ positivity $\max(|u_j(C)| - \tau(C))$ on random PSD & rank-1; extremal state | $-3.72\times 10^{-6}$; $-5.55\times 10^{-17}$ | $-6.44\times 10^{-3}$; $0.00$ | $\le 0$; $0$ |
| Full $M_N$ PSD $\to \Phi(B)$ min eig | $8.59$ | $3.71 \times 10^2$ | $\ge 0$ |
| Exhaustive basis check ($9\times 9$ / $19\times 19$): $UD$ err; $U(D_x\circ D_y)$ err; $Q(D_x\circ D_y)$ err | $0$; $0$; $0$ | $1.11\times 10^{-16}$; $1.11\times 10^{-16}$; $1.11\times 10^{-16}$ | $0$ |
| Exhaustive N3 product error | $0.500000$ | $0.333333$ | $\le 1/t$ |
| Complex $\Phi^2 - \Phi = -(\Phi - F)/t$ error (non-Hermitian & adversarial $X \in M_N$) | $1.20 \times 10^{-17}$ | $2.33 \times 10^{-18}$ | $0$ |
| Russo–Dye unitary test ($\min\operatorname{eig} \Phi(e_i)$, $\|\sum \Phi(e_i)-I\|$, $\|\sum \lambda_i\Phi(e_i)-\Phi(V)\|$) | $5.52\times 10^{-2}$, $5.25\times 10^{-16}$, $7.39\times 10^{-16}$ (+ $W^*\Lambda W$ err $9.62\times 10^{-16}$) | $3.53\times 10^{-3}$, $5.49\times 10^{-15}$, $4.91\times 10^{-15}$ | $\ge 0$, $0$, $0$ |
| Adversarial complex search $\max \|(\Phi-F)(X)\|/\|X\|$ $\implies \|\Phi^2-\Phi\|$ | $0.500000 \implies 0.250000$ | $1.000000 \implies 0.333333$ | $\le 2.0 \implies \le 2/t$ |
| Coordinate vector $\|(\Phi^2-\Phi)(D(0,e_1))\|$ | $0.250000$ ($c/t$) | $0.222222$ ($c/t$) | $c/t$ |
| $Q^2=Q$ err; $\dim_{\mathbb{R}} D(S_m)$ | $0$; $9$ | $4.55\times 10^{-18}$; $19$ | $0$; $m+1$ |
| Observed $\max \|Q - \Phi\|_{sa}$ (incl. asymmetric Herm test at $t=3$) | $0.500000$ | $0.402369$ ($(1+\sqrt{2})/6$) | $\le 1/(t-1)$ |
| Step 8: $\|D(0,e_1)\|$; $\|Q(D(0,e_1)^2)-cI\|$; Jordan identity on $Q(x\circ y)$ | $1.0$; $0$; $1.49\times 10^{-14}$ | $1.0$; $1.11\times 10^{-16}$; $4.31\times 10^{-14}$ | $1$; $0$; $0$ |
| Non-faithful positive projection $E_2$ (support rank $d$): Lemma 1.2(2),(3) & $E(x)=E(exe)$ err; $\|\Phi-E_2\|_{sa}$ | $\le 1.11\times 10^{-16}$; $\ge 0.5000$ | $\le 4.16\times 10^{-17}$; $\ge 0.6667$ | $0$; $\ge 1/3$ |
| Step 7: $k=h/2$ involutions $i\gamma_{2l-1}\gamma_{2l}$ (herm, inv, comm, flip); all $2^k$ eigenspace dims | all err $0$; all $4$ dims $= 1$ | all err $0$; all $64$ dims $= 1$ | $0$; all $\ge 1$ |
| Full superoperator spectrum & Choi ($t=2$ only) | eigs $\{1^{(1)}, (1/2)^{(8)}, 0^{(55)}\}$, minpoly err $0$, $Q = \Phi((1+c)I-\Phi)/c$ err $0$, Choi min eig $-0.375 < 0$ (not CP) | — | confirms genuinely non-CP positive map |

---

## Minor Expositional Notes (Optional Polish, Not Gaps)

None of the following affect correctness; they are small clarifications that would make a final paper version completely self-contained:
1. **Step 2 notation:** Subscript the block generators as $\gamma_{j,i}$ ($i \in K_j$) to avoid overloading $\gamma_i$ across blocks and using $j$ for both block index and generator index in $\tau(\gamma_i\gamma_j) = \delta_{ij}$.
2. **Step 4 restriction:** Explicitly note in half a sentence that positivity forces $E$ to preserve $(M_N)_{sa}$, so $\|E|_{sa} - \Phi|_{sa}\|_{sa} \le \|E - \Phi\|$.
3. **Step 5 HOS citations & phrasing:** Note that HOS §2.9 does not use the terms "Jordan frame" or "rank" (it speaks directly of pairwise orthogonal minimal idempotents with sum $1$), cite HOS 3.3.8 for formal reality of JB-algebras and 6.1.5 for uniqueness of the spin factor of dimension $m+1$, and write out the one-line case split for $r = \sum_{\alpha=1}^s n_\alpha \le 2$ showing why $\dim J > 2$ rules out both $\mathbb{R}$ ($s=1, n_1=1$) and $\mathbb{R}\oplus\mathbb{R}$ ($s=2, n_1=n_2=1$).
4. **Step 6 corner check:** Explicitly add the one-line remarks that $e \ne 0$ (from $E(I) = I \ne 0$) and $eE(r\circ s)e = e(r\circ s)e = (ere)\circ(ese)$ (combining Lemma 1.2(3) and (2)).
