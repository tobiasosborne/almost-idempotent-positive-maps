# Referee report (`neon-verify-simplex`): Simplex-frame N4 obstruction

**Target audited:** [astra-adversary.md](/home/tobias/Projects/almost-idempotent-positive-maps/plan/drafts/astra-adversary.md) — section *"A stronger N4 obstruction already among entanglement-breaking channels"* (lines 27–52), together with the carrier/corner-representation argument it invokes (line 21), the idempotent range-dimension argument (line 22), and the spectral-decomposition proof of Kadison's inequality (line 129).

## Verdict: **CORRECT**

Every step of the proof is mathematically sound, all constants and inequalities check out (several with comfortable slack), all literature citations match the referenced texts, and independent numerical checks match the analytical formulas to machine precision ($\le 3\times 10^{-14}$ up to $n=256$).

In particular, the obstruction **also applies to UCP idempotents** (in cb-norm, full operator norm, and self-adjoint norm) and **resolves Kitaev's open question negatively** ([approximate_algebras.tex:390](/home/tobias/Projects/almost-idempotent-positive-maps/refs/kitaev-2405.02434/approximate_algebras.tex:390)).

---

## Step-by-step verification

### 1. Construction, UCP-ness, and entanglement-breaking property (lines 29–34)

- Let $n = m + 1 \ge 256$, $u = \frac{1}{\sqrt{n}}(1,\dots,1)^T \in \mathbb{C}^n$, $p = I_n - u u^*$ projecting $\mathbb{C}^n$ onto $K := p\mathbb{C}^n \cong \mathbb{C}^m$, and $\psi_i = p e_i / \sqrt{m/n} \in K$ for $1 \le i \le n$.
- **Frame inner products:**
  $$\langle p e_i, p e_j \rangle = \langle e_i, (I_n - uu^*) e_j \rangle = \delta_{ij} - \frac{1}{n}.$$
  Dividing by $m/n = (n-1)/n$ yields
  $$\|\psi_i\|_2^2 = 1, \qquad \langle \psi_i, \psi_j \rangle = -\frac{1}{m} \quad (i \ne j), \qquad \sum_{i=1}^n |\psi_i\rangle\langle\psi_i| = \frac{n}{m} I_K.$$
- **$A$ is UCP:** Identifying $M_m = B(K)$ via an isometry $V : \mathbb{C}^m \to \mathbb{C}^n$ with $V^*V = I_m$ and $VV^* = p$, we have
  $$A(x) = V^* \operatorname{diag}(x) V = \frac{m}{n}\sum_{i=1}^n x_i |\psi_i\rangle\langle\psi_i|.$$
  Since $x \mapsto \operatorname{diag}(x)$ is a unital $*$-homomorphism and $X \mapsto V^*XV$ is UCP, $A : \mathbb{C}^n \to M_m$ is UCP (with $A(1) = V^* I_n V = I_m$).
- **$B$ is UCP:** Each coordinate $T \mapsto \langle \psi_i, T \psi_i \rangle$ is a vector state ($\|\psi_i\|_2 = 1$), hence UCP into $\mathbb{C}$; their direct sum $B : M_m \to \mathbb{C}^n$ is UCP (with $B(I_m) = (1,\dots,1)$).
- **$\Psi = AB$ is UCP and entanglement-breaking:** $\Psi$ is a composition of UCP maps factoring through the commutative C\*-algebra $\mathbb{C}^n$, explicitly
  $$\Psi(T) = \frac{m}{n}\sum_{i=1}^n \langle \psi_i, T \psi_i \rangle |\psi_i\rangle\langle\psi_i|.$$
  Its Hilbert–Schmidt adjoint equals $\Psi$ itself ($\Psi^* = \Psi$), so $\Psi$ is in fact a unital, trace-preserving, Hilbert–Schmidt self-adjoint, measure-and-prepare (entanglement-breaking) quantum channel.

### 2. Matrix $D = BA$ and cb-defect bound (lines 34–35)

- For $1 \le i, j \le n$,
  $$D_{ij} = (BA)_{ij} = \langle \psi_i, A(e_j)\psi_i \rangle = \frac{m}{n}|\langle \psi_i, \psi_j \rangle|^2 = \begin{cases} \dfrac{m}{n}, & i = j, \\[6pt] \dfrac{1}{mn}, & i \ne j. \end{cases}$$
  Row sums are $\frac{m}{n} + m\cdot\frac{1}{mn} = \frac{m+1}{n} = 1$, so $D$ is doubly stochastic. Equivalently, with $P_u = uu^*$,
  $$D = \left(1 - \frac{1}{m}\right) I_n + \frac{1}{m} P_u = P_u + \frac{m-1}{m}(I_n - P_u).$$
- **Exact cb-norm $\|I - D\|_{cb} = 2/n$:** Viewing $I - D$ as a linear map on $\ell_\infty^n$, for any matrix level $k \ge 1$ and $X = (X_1,\dots,X_n) \in M_k \otimes \ell_\infty^n \cong \ell_\infty^n(M_k)$ with $\max_j \|X_j\|_{M_k} \le 1$, the triangle inequality in $M_k$ gives
  $$\left\|\sum_{j=1}^n (I-D)_{ij} X_j\right\|_{M_k} \le \sum_{j=1}^n |(I-D)_{ij}| = \frac{1}{n} + m\cdot\frac{1}{mn} = \frac{2}{n}.$$
  Equality is attained at $k = 1$ on $x = (1, -1, \dots, -1) \in \ell_\infty^n(\mathbb{R})$, where $((I-D)x)_1 = \frac{1}{n} + \frac{1}{n} = \frac{2}{n}$. Thus $\|I-D\|_{cb} = \|I-D\| = \|I-D\|_{sa} = 2/n$.
- **Defect bound:** Since $A, B$ are UCP, $\|A\|_{cb} = \|B\|_{cb} = 1$, so
  $$\|\Psi^2 - \Psi\|_{cb} = \|A(D - I)B\|_{cb} \le \|A\|_{cb}\|D - I\|_{cb}\|B\|_{cb} = \frac{2}{n}.$$
- **Independent tightness check:** Using $A P_u B(T) = \tau(T) I_m$ (where $\tau = \operatorname{Tr}/m$), one obtains the exact superoperator identity
  $$\Psi^2 - \Psi = \frac{1}{m}\big(\tau(\cdot)I_m - \Psi\big).$$
  Testing the self-adjoint contraction $T = 2|\psi_1\rangle\langle\psi_1| - I_m$ gives $\|(\Psi^2 - \Psi)(T)\| = \frac{2(m-1)^2}{m^3} = \frac{2(n-2)^2}{(n-1)^3}$, showing that $2/n$ is asymptotically sharp even in $\|\cdot\|_{sa}$.

### 3. Spectral idempotent $P = AD^{-1}B$, $\|P - \Psi\|_{sa}$, and $\dim_\mathbb{R} J = n$ (line 39 & line 22)

- Since $\|I - D\|_{cb} = 2/n < 1$ for $n \ge 3$ (alternatively, $D$ has eigenvalues $1$ with multiplicity $1$ and $\frac{m-1}{m} > 0$ with multiplicity $m = n-1$), $D$ is invertible with
  $$D^{-1} = \sum_{k=0}^\infty (I - D)^k = I + \frac{1}{m-1}(I - P_u) = I + \frac{m}{m-1}(I - D).$$
- **Idempotence and rank:** $P = A D^{-1} B$ satisfies $P^2 = A D^{-1} (BA) D^{-1} B = P$ and maps $(M_m)_{sa}$ into $(M_m)_{sa}$. Since $P|_{(M_m)_{sa}}$ factors through $\mathbb{R}^n$ and $B P A|_{\mathbb{R}^n} = D|_{\mathbb{R}^n}$ is invertible, $\dim_\mathbb{R} P(M_m)_{sa} = n$ (and $\operatorname{rank}_\mathbb{C} P = n$). Moreover, for $n \ge 4$ the nonzero eigenvalues of $\Psi$ are $1$ and $\frac{n-2}{n-1} > \frac{1}{2}$, so $P$ coincides with Kitaev's spectral projection $\theta(2\Psi - I)$.
- **Distance $\|P - \Psi\|_{sa}$:** By the Neumann series,
  $$\|P - \Psi\|_{sa} \le \|P - \Psi\|_{cb} = \|A(D^{-1}-I)B\|_{cb} \le \sum_{k=1}^\infty \left(\frac{2}{n}\right)^k = \frac{2}{n-2}.$$
  (The exact closed form gives $\|D^{-1}-I\|_{cb} = \frac{2(n-1)}{n(n-2)} < \frac{2}{n-2}$, and $P - \Psi = \frac{1}{m-1}(\Psi - \tau(\cdot)I_m)$ attains $\frac{2(m-1)}{m^2}$ on $T = 2|\psi_1\rangle\langle\psi_1| - I_m$.)
- **Dimension of $J = E(M_m)_{sa}$:** For any positive unital idempotent $E$ on $M_m$ with $s = \|\Psi - E\|_{sa} < 1/64$ and $n \ge 256$,
  $$\|P - E\|_{sa} \le \frac{2}{n-2} + s < \frac{2}{254} + \frac{1}{64} < 0.024 < 1.$$
  Because $E$ is positive it preserves $(M_m)_{sa}$, so $P$ and $E$ are two real-linear idempotents on $(M_m)_{sa}$ with $\|P - E\|_{sa} < 1$. If $x \in \operatorname{im}(P)$ satisfies $Ex = 0$, then $\|x\| = \|(P-E)x\| \le \|P-E\|_{sa}\|x\|$, forcing $x = 0$; symmetrically $P|_{\operatorname{im}(E)}$ is injective. Hence $\dim_\mathbb{R} J = \dim_\mathbb{R} P(M_m)_{sa} = n$.

### 4. Corner-representation lemma for arbitrary positive unital idempotents $E$ (line 21; cf. Effros–Størmer 1979)

Every step of the finite-dimensional carrier proof in line 21 checks out without requiring complete positivity, decomposability, or trace preservation of $E$:

1. Put $\omega = \tau \circ E$, where $\tau = \operatorname{Tr}/m$. Then $\omega$ is a state invariant under $E$ ($\omega \circ E = \tau \circ E^2 = \omega$), with density matrix $D_\omega \ge 0$, $\operatorname{Tr}(D_\omega) = 1$, and nonzero support projection $e = \operatorname{supp}(D_\omega) \in M_m$. Clearly $D_\omega = e D_\omega e$ and $\omega$ is faithful on $e M_m e$.
2. Since $1 - e \ge 0$, $E(1-e) \ge 0$ and $\tau(E(1-e)) = \omega(1-e) = 0$; faithfulness of $\tau$ gives $E(1-e) = 0$.
3. For every state $\rho$ on $M_m$, $\phi := \rho \circ E$ is a state with $\phi(1-e) = \rho(E(1-e)) = 0$, so its density $D_\phi$ satisfies $(1-e)D_\phi(1-e) = 0$, hence $D_\phi = e D_\phi e$, hence $\phi(x) = \phi(exe)$ for all $x \in M_m$. Because states separate $M_m$, $E(x) = E(exe)$ for all $x \in M_m$.
4. For $a \in J = E(M_m)_{sa}$, we have $a = Ea = E(eae)$ with $eae$ self-adjoint. Kadison's inequality for positive unital maps on self-adjoints gives $a^2 = E(eae)^2 \le E((eae)^2)$. Since $ea^2e - (eae)^2 = ea(1-e)ae = ((1-e)ae)^*((1-e)ae) \ge 0$, applying $\omega$ and using $\omega \circ E = \omega$ and $\omega(ea^2e) = \omega(a^2)$ yields
   $$\omega(a^2) \le \omega(E((eae)^2)) = \omega((eae)^2) \le \omega(ea^2e) = \omega(a^2).$$
   Equality gives $\omega(ea(1-e)ae) = 0$; faithfulness of $\omega$ on $e M_m e$ implies $ea(1-e)ae = 0$, hence $(1-e)ae = 0$, hence $ae = eae = ea$ ($a$ reduces $e$).
5. Likewise $E(a^2) - a^2 \ge 0$ (by Kadison on $a = Ea$) has $\omega(E(a^2) - a^2) = \omega(a^2) - \omega(a^2) = 0$, so its positive compression $e(E(a^2) - a^2)e \in e M_m e$ vanishes by faithfulness of $\omega$ on the corner. Using $ae = ea$,
   $$e E(a^2) e = e a^2 e = (eae)^2.$$
6. Define $\pi : J \to e(M_m)_{sa}e \cong B(e\mathbb{C}^m)_{sa}$ by $\pi(a) = eae$, and endow $J$ with the projected product $a \bullet b := E(a \circ b)$. Step 5 gives $\pi(a \bullet a) = \pi(a)^2$; real polarization gives $\pi(a \bullet b) = \pi(a) \circ \pi(b)$ for all $a, b \in J$.
7. Since $a = E(eae)$ and positive unital maps are contractions on self-adjoints, $\|eae\| \le \|a\| = \|E(eae)\| \le \|eae\|$, so $\pi$ is isometric (hence injective) and unital ($\pi(I_m) = e = I_{e\mathbb{C}^m}$). Thus $\pi(J)$ is a concrete unital JC-algebra on the nonzero corner $e\mathbb{C}^m$, and $(J, \bullet)$ automatically inherits the Jordan algebra axioms via $\pi$.
8. Because $a \ge 0 \implies eae \ge 0$ and $eae \ge 0 \implies a = E(eae) \ge 0$, $\pi$ is an order isomorphism for the inherited cone $J \cap (M_m)_+$ (which coincides with the Jordan square cone of $\pi(J)$ by finite-dimensional polynomial functional calculus).

**Comparison with Effros–Størmer (1979):** This matches [Effros–Størmer, Lemma 1.2 (2)–(3), Theorem 1.4, Corollary 1.5](/home/tobias/Projects/almost-idempotent-positive-maps/refs/effros-stormer-1979/ocr-pages/page-03.txt) specialized to $M = (M_m)_{sa}$, where the support projection $e$ of $E$ equals the support of $\tau \circ E$ and $r \mapsto ere$ identifies $(E(M), *)$ isometrically with the corner JW-subalgebra $e E(M) e$. The draft's proof is completely self-contained and avoids even needing Lemma 1.3 separately.

### 5. Associativity of $J$: approximate inverse, Kadison sandwich, and uniform associator witness (lines 40–50)

- **Step 2 (line 40):** $v = EA : \ell_\infty^n(\mathbb{R}) \to J$ and $f = B|_J : J \to \ell_\infty^n(\mathbb{R})$ are positive unital contractions (in the inherited cone and operator norm of $J$, which match those of $\pi(J)$).
  - For $x \in J$: $Ex = x$, so $vfx - x = EABx - E^2x = E(\Psi - E)x$, hence $\|vfx - x\| \le \|E\|_{sa}\|\Psi - E\|_{sa}\|x\| \le s\|x\|$.
  - On $\ell_\infty^n(\mathbb{R})$: $fv - I = BEA - I = B(E - \Psi)A + BABA - I = B(E - \Psi)A + D^2 - I$. Since $\|D\| = 1$, $\|D^2 - I\| \le \|D + I\|\|D - I\| \le 2 \cdot \frac{2}{n} = \frac{4}{n}$ (exact value: $\frac{2(2m-1)}{mn} < \frac{4}{n}$). Thus $\|fv - I\| \le s + \frac{4}{n} =: r$.
  - For $n \ge 256$ and $s < 1/64$, $r = s + \frac{4}{n} < \frac{1}{64} + \frac{4}{256} = \frac{1}{32}$ (strictness at $n = 256$ comes from $s < 1/64$, exactly as noted).
  - For all $x \in J$: $\|x\| \le \|vfx\| + \|vfx - x\| \le \|fx\| + r\|x\| \implies \|fx\| \ge (1 - r)\|x\|$.
- **Step 3 (lines 41–49):** Let $x, y, z \in J$ be contractions ($\|x\|, \|y\|, \|z\| \le 1$). Writing squares and products in their respective algebras ($J$ with $\bullet$, and $\ell_\infty^n(\mathbb{R})$ pointwise):
  - **Both Kadison inequalities hold:** Via the isometric order-preserving unital Jordan isomorphism $\pi : J \xrightarrow{\sim} \pi(J) \subseteq B(e\mathbb{C}^m)_{sa}$, both $f \circ \pi^{-1} : \pi(J) \to \ell_\infty^n(\mathbb{R}) \subseteq B(\mathbb{C}^n)_{sa}$ and $\pi \circ v : \ell_\infty^n(\mathbb{R}) \to \pi(J) \subseteq B(e\mathbb{C}^m)_{sa}$ are positive unital maps from a finite-dimensional concrete unital JC-algebra into a concrete $B(K)_{sa}$. For any single element $a$ in the domain, its spectral projections $p_i$ are real polynomials in $a$ (by Lagrange interpolation) and hence lie in the domain JC-algebra; as verified in line 129, $V\xi = (T(p_i)^{1/2}\xi)_i$ is an isometry satisfying $T(a^j) = V^*\operatorname{diag}(\lambda_i^j)V$ for $j = 1, 2$, yielding $T(a)^2 \le T(a^2)$. Pulling back by $\pi$ gives $(fx)^2 \le f(x^2)$ in $\ell_\infty^n(\mathbb{R})$ and $(vfx)^2 \le v((fx)^2)$ in $J$.
  - **Lower square bound:** With $w = vfx \in J$, $\|w\| \le 1$ and $\|w - x\| \le r$. In $B(e\mathbb{C}^m)_{sa}$, $\|\pi(w)^2 - \pi(x)^2\| = \|\pi(w)(\pi(w)-\pi(x)) + (\pi(w)-\pi(x))\pi(x)\| \le 2r$, hence $\pi(w)^2 \ge \pi(x)^2 - 2r e$, so $(vfx)^2 \ge x^2 - 2r 1_J$ in $J$.
  - **Square defect $\le 3r$:** Applying positive unital $f$ to $v((fx)^2) \ge x^2 - 2r 1_J$ yields $f(v((fx)^2)) \ge f(x^2) - 2r 1$. Since $\|(fx)^2\|_\infty \le 1$ and $\|fv - I\| \le r$, we have $f(v((fx)^2)) \le (fx)^2 + r 1$. Combining with $(fx)^2 \le f(x^2)$ gives $0 \le f(x^2) - (fx)^2 \le 3r 1$, so $\|f(x^2) - (fx)^2\|_\infty \le 3r$.
  - **Polarization $\le 6r$:** Writing $B(x,y) = f(x \bullet y) - fx\,fy = \frac{1}{4}\big(B(x+y, x+y) - B(x-y, x-y)\big)$ with $\|x \pm y\| \le 2$ gives $\|B(x, y)\|_\infty \le \frac{1}{4}(3r \cdot 4 + 3r \cdot 4) = 6r$. (In fact, since $B(u,u) \ge 0$, one even has $\|B(x,y)\|_\infty \le 3r$, so $6r$ has a factor-of-2 margin.)
  - **Associator bound $\le 24r$:** Since $\|x \bullet y\| = \|\pi(x)\circ\pi(y)\| \le \|x\|\|y\| \le 1$ and similarly $\|y \bullet z\| \le 1$, expanding
    $$f((x \bullet y)\bullet z - x \bullet (y \bullet z)) = \big[f((x\bullet y)\bullet z) - f(x\bullet y)fz\big] + \big[f(x\bullet y) - fx\,fy\big]fz - \big[f(x\bullet(y\bullet z)) - fx\,f(y\bullet z)\big] - fx\big[f(y\bullet z) - fy\,fz\big]$$
    using associativity $(fx\,fy)fz = fx(fy\,fz)$ in $\ell_\infty^n(\mathbb{R})$ and $\|fx\|_\infty, \|fz\|_\infty \le 1$ yields $\|f((x\bullet y)\bullet z - x\bullet(y\bullet z))\|_\infty \le 4 \cdot 6r = 24r$. Combining with $\|f(w)\|_\infty \ge (1-r)\|w\|$ yields
    $$(1 - r)\|(x \bullet y)\bullet z - x \bullet (y \bullet z)\| \le 24r.$$
- **Step 4 (line 50) — Uniform associator witness:**
  - $\pi(J) \subseteq B(e\mathbb{C}^m)_{sa}$ is a finite-dimensional concrete unital JC-algebra, hence formally real ($\sum a_i^2 = 0 \implies a_i^2 = 0 \implies a_i = 0$).
  - By Hanche-Olsen–Størmer ([joa-m.md:2254-2282](/home/tobias/Projects/almost-idempotent-positive-maps/refs/hos/joa-m.md:2254-2282), Thms. 2.9.6 and 2.9.8), $\pi(J)$ is an algebraic direct sum of simple summands from $\{\mathbb{R},\ \text{spin factors }\mathbb{R}\oplus\mathbb{R}^d\ (d\ge 2),\ H_r(\mathbb{R}),\ H_r(\mathbb{C}),\ H_r(\mathbb{H})\ (r\ge 3),\ H_3(\mathbb{O})\}$.
  - $H_3(\mathbb{O})$ cannot occur as a summand of $\pi(J)$ because $\pi(J) \subseteq B(e\mathbb{C}^m)_{sa}$ is special, whereas $H_3(\mathbb{O})$ is exceptional ([joa-m.md:1856](/home/tobias/Projects/almost-idempotent-positive-maps/refs/hos/joa-m.md:1856), Cor. 2.8.5). *(Side note: even $H_3(\mathbb{O})$ contains $H_3(\mathbb{R})$ and hence also admits the same norm-1 associator witness.)*
  - If $J$ is nonassociative, at least one simple summand $A_\ell$ is nonscalar (otherwise $J \cong \mathbb{R}^k$ is associative). Extending by $0$ on the other summands:
    - If $A_\ell \cong \mathbb{R} \oplus \mathbb{R}^d$ ($d \ge 2$), take orthogonal unit vectors $u, w \in \mathbb{R}^d$ and set $x = y = (0, u)$, $z = (0, w)$. Then $x^2 = z^2 = c_\ell$ (the unit of $A_\ell$), $x^2 \circ z = z$, and $x \circ z = 0$.
    - If $A_\ell \cong H_r(\mathbb{F})$ ($r \ge 3$, $\mathbb{F} \in \{\mathbb{R}, \mathbb{C}, \mathbb{H}\}$), take $x = y = e_{11} - e_{22}$ and $z = e_{12} + e_{21}$. Then $x^2 = z^2 = e_{11} + e_{22}$, $x^2 \circ z = z$, and $x \circ z = 0$.
  - **Norm check:** In both cases, $p := x^2 = z^2$ is a nonzero idempotent in the concrete JC-algebra $\pi(J) \subseteq B(e\mathbb{C}^m)_{sa}$, i.e., a nonzero orthogonal projection on $e\mathbb{C}^m$, so $\|p\| = 1$. By the C\*-identity on self-adjoints, $\|x\|^2 = \|x^2\| = \|p\| = 1$ and $\|z\|^2 = \|z^2\| = \|p\| = 1$, hence $\|x\| = \|y\| = \|z\| = 1$ directly in the operator norm of $\pi(J)$ (and hence of $J$). The associator is $(x \circ y) \circ z - x \circ (y \circ z) = x^2 \circ z - x \circ (x \circ z) = z$, which has norm $1$.
  - Step 3 therefore gives $1 - r \le 24r$, i.e. $r \ge 1/25$, contradicting $r < 1/32$.
  - Hence $J$ is associative, so every simple summand is $\mathbb{R}$, and since $\dim_\mathbb{R} J = n$ we get $J \cong \mathbb{R}^n$.

### 6. Final projection count in $e\mathbb{C}^m$ (line 50)

- Under the Jordan isomorphism $\mathbb{R}^n \cong \pi(J) \subseteq B(e\mathbb{C}^m)_{sa}$, the $n$ standard coordinate idempotents map to $n$ nonzero orthogonal projections $q_1, \dots, q_n \in B(e\mathbb{C}^m)_{sa}$ with $q_i \circ q_j = 0$ for $i \ne j$.
- Compressing $q_i q_j + q_j q_i = 0$ on both sides by $q_i$ (using $q_i^2 = q_i$) gives $2 q_i q_j q_i = 2 (q_j q_i)^*(q_j q_i) = 0$, hence $q_j q_i = 0$.
- Thus $\operatorname{ran}(q_1), \dots, \operatorname{ran}(q_n)$ are $n$ pairwise orthogonal nonzero subspaces of $e\mathbb{C}^m$, forcing $\dim_\mathbb{C}(e\mathbb{C}^m) \ge n = m + 1$, contradicting $e\mathbb{C}^m \subseteq \mathbb{C}^m$.
- *(Note: even more directly, for any associative concrete JC-algebra $\pi(J) \subseteq B(e\mathbb{C}^m)_{sa}$, $0 = (a \circ a) \circ c - a \circ (a \circ c) = \frac{1}{4}[a,[a,c]]$ for self-adjoint $a, c$ implies $[a, c] = 0$, so $\pi(J)$ is simultaneously diagonalizable on $e\mathbb{C}^m$, immediately giving $n = \dim_\mathbb{R}\pi(J) \le \dim_\mathbb{C}(e\mathbb{C}^m) \le m$.)*

---

## Applicability to UCP idempotents and Kitaev's open question

**Yes, the obstruction applies immediately to UCP idempotents.** Every idempotent UCP map $E : M_m \to M_m$ is a positive unital idempotent, and for every linear map $\Lambda$ on $M_m$,
$$\|\Lambda\|_{cb} \ge \|\Lambda\| \ge \|\Lambda\|_{sa}.$$
Therefore, for all $n = m + 1 \ge 256$, the entanglement-breaking UCP map $\Psi_n : M_{n-1} \to M_{n-1}$ satisfies $\|\Psi_n^2 - \Psi_n\|_{cb} \le 2/n$, yet
$$\inf_{E^2 = E,\ E\text{ UCP}} \|\Psi_n - E\|_{cb} \;\ge\; \inf_{E^2 = E,\ E\text{ UCP}} \|\Psi_n - E\| \;\ge\; \inf_{E^2 = E,\ E\text{ positive unital}} \|\Psi_n - E\|_{sa} \;\ge\; \frac{1}{64}.$$
Since $2/n \to 0$ as $n \to \infty$, this **answers Kitaev's open question** ([approximate_algebras.tex:390](/home/tobias/Projects/almost-idempotent-positive-maps/refs/kitaev-2405.02434/approximate_algebras.tex:390)) **in the negative**: no dimension-free modulus $\delta(\eta) \to 0$ exists for approximating $\eta$-idempotent UCP maps by idempotent UCP maps (nor even by positive unital idempotents), in either cb-norm or operator norm.

---

## Independent numerical verification

Scripts saved under `plan/scratch/neon-verify-simplex/`:
- [verify_simplex.py](/home/tobias/Projects/almost-idempotent-positive-maps/plan/scratch/neon-verify-simplex/verify_simplex.py): constructs the simplex frame via exact Helmert orthonormal basis for $\{1\}^\perp \subset \mathbb{R}^n$, builds $A, B, \Psi, D, P$ for $n = 3, 4, 8, 16, 64, 256$, checks frame Gram/tightness, unitality, Choi PSD (for $n \le 16$), superoperator rank and spectrum (for $n \le 16$), exact row-sum norms of $I-D$, $D^2-I$, $D^{-1}-I$, witness and random-input evaluations of $\Psi^2 - \Psi$ and $P - \Psi$, $k = m$ matrix-amplified witnesses, non-positivity of $P$ for $n \ge 4$, and the Step 4 associator witnesses.
- [verify_details.py](/home/tobias/Projects/almost-idempotent-positive-maps/plan/scratch/neon-verify-simplex/verify_details.py): verifies the exact identities $\Psi^2 - \Psi = \frac{1}{m}(\tau(\cdot)I_m - \Psi)$ and $P - \Psi = \frac{1}{m-1}(\Psi - \tau(\cdot)I_m)$, tests the corner-representation lemma on a concrete non-CP, non-trace-preserving idempotent on $M_5$ with proper support $\operatorname{rank}(e) = 3 < 5$, and measures concrete rank-$n$ idempotents (both non-CP $H_2(\mathbb{R}) \oplus \mathbb{R}$ at $n=4$ and UCP $M_2(\mathbb{C}) \oplus \mathbb{C}^2$ at $n=6$) against $\Psi_n$.

### Key numerical results

| $n$ | $m$ | $\max\|D - D_{\text{exact}}\|_\infty$ | $\|I-D\|_{cb}$ ($2/n$) | $\|(\Psi^2-\Psi)(T_{\text{wit}})\|$ (theory $\frac{2(m-1)^2}{m^3}$) | $\|D^{-1}-I\|_{cb}$ (bound $\frac{2}{n-2}$) | $\|(P-\Psi)(T_{\text{wit}})\|$ (theory $\frac{2(m-1)}{m^2}$) | $\lambda_{\min}(P(\lvert\phi\rangle\langle\phi\rvert))$ |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 3 | 2 | $4.44\times 10^{-16}$ | $0.6666666667$ | $0.2500000000$ | $1.3333333333$ ($2.000000$) | $0.5000000000$ | $0.00\times 10^0$* |
| 4 | 3 | $5.55\times 10^{-16}$ | $0.5000000000$ | $0.2962962963$ | $0.7500000000$ ($1.000000$) | $0.4444444444$ | $-6.20\times 10^{-2}$ |
| 8 | 7 | $4.44\times 10^{-16}$ | $0.2500000000$ | $0.2099125364$ | $0.2916666667$ ($0.333333$) | $0.2448979592$ | $-1.93\times 10^{-2}$ |
| 16 | 15 | $5.55\times 10^{-16}$ | $0.1250000000$ | $0.1161481481$ | $0.1339285714$ ($0.142857$) | $0.1244444444$ | $-4.40\times 10^{-3}$ |
| 64 | 63 | $9.99\times 10^{-16}$ | $0.0312500000$ | $0.0307462197$ | $0.0317540323$ ($0.032258$) | $0.0312421265$ | $-2.52\times 10^{-4}$ |
| 256 | 255 | $1.33\times 10^{-15}$ | $0.0078125000$ | $0.0077817431$ | $0.0078432579$ ($0.007874$) | $0.0078123799$ | $-1.54\times 10^{-5}$ |

\*At $n = 3, m = 2$, the 3 simplex projections span all of $H_2(\mathbb{R})$ and $P(T) = \frac{1}{2}(T + T^T)$ happens to be a positive (non-CP) unital idempotent at distance $1/2$ from $\Psi_3$; for all $n \ge 4$, $P$ is strictly non-positive.

Additional checks passed:
- Exact superoperator rank $\operatorname{rank}(P) = \operatorname{rank}(\Psi) = n$, idempotence $\|P^2 - P\|_F \le 7.8\times 10^{-16}$, and Choi matrix $\lambda_{\min}(J(\Psi)) \ge -1.1\times 10^{-15}$ (PSD) for $n = 3, 4, 8, 16$.
- Exact identities $\Psi^2 - \Psi = \frac{1}{m}(\tau(\cdot)I_m - \Psi)$ and $P - \Psi = \frac{1}{m-1}(\Psi - \tau(\cdot)I_m)$ matched to $\le 7.9\times 10^{-15}$ across all $n \le 256$.
- Random self-adjoint, complex, and $k=m$ matrix-amplified contractions all satisfied $\|(\Psi^2-\Psi)(X)\| \le 2/n$ and $\|(P-\Psi)(X)\| \le 2/(n-2)$.
- Corner-representation lemma verified to $0.00$ (machine precision) on a non-CP, non-TP positive unital idempotent on $M_5$ with proper support projection $\operatorname{rank}(e) = 3$.
- Step 4 associator witnesses verified to $1.000000000000$ in spin factors, $H_3(\mathbb{C}) \oplus \mathbb{R}$, and $H_3(\mathbb{H}) \hookrightarrow H_6(\mathbb{C})$.

---

## Minor exposition polish notes (not mathematical gaps)

When promoting this to a standalone theorem/proof node:
1. Clarify $H = \mathbb{C}^n$ explicitly in line 29 (in the preceding spin section $H$ denoted $(\mathbb{C}^2)^{\otimes k}$).
2. In Step 4, add the one-line justification that the associator witnesses satisfy $\|x\| = \|z\| = 1$ in the concrete JC-algebra $\pi(J) \subseteq B(e\mathbb{C}^m)_{sa}$ directly via the C\*-identity $\|x\|^2 = \|z\|^2 = \|p\| = 1$, where $p = x^2 = z^2$ is a nonzero orthogonal projection ($c_\ell$ in a spin block, $e_{11} + e_{22}$ in a matrix block).
3. In Step 1 / line 21, it is helpful (though immediate) to note $e \ne 0$ because $\operatorname{Tr}(D_\omega) = 1$, and that $\|D^2 - I\| \le \|D + I\|\|D - I\| \le 4/n$.
4. Note optionally that polarization with $f(u^2) - (fu)^2 \ge 0$ tightens $6r$ to $3r$ and $24r$ to $12r$ (allowing $s \ge 1/13 - O(1/n)$ asymptotically), though the draft's $1/64$ for $n \ge 256$ is already completely valid and clean.
