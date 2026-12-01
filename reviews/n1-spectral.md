# Review of n1-spectral — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5 (different model from the prover, GPT-6.2 Astra). Independent re-review;
it replaces an earlier untracked round-1 file with the same verdict, which is kept outside the repo.

## Gaps
None. Every step is true as stated, and each justification is enough for a reader who knows the
dictionary. The items below are presentation points, not missing arguments.

## Nits
1. **Inherited order in step ⟨1⟩3.** The sentence "for $a\in R$ and $\lambda\ge0$, the spectral
   theorem gives $-\lambda1\le a\le\lambda1$ exactly when $\norm a\le\lambda$" is a statement about
   the *ambient* order. It transfers to the inherited order because $1,a\in R$ gives
   $\lambda1\pm a\in R$, so $\lambda1\pm a\in R_+$ if and only if $\lambda1\pm a\ge0$ in $\BH$.
   One clause, or a citation of HOS Lemma 1.2.4 (a subspace containing the order unit, with the
   intersected cone, is an order-unit space), makes this explicit. The same remark covers the
   QED sentence "the first inequality … holds in $R$ because its order is inherited".
2. **"Archimedean" (dictionary, not this node).** The dictionary's order-unit-space entry puts
   "(Archimedean)" after the *order-unit* condition. HOS 1.2.1 defines Archimedean as
   "$na\le e$ for all $n$ implies $a\le0$". Step ⟨1⟩3 proves both the order-unit property and the
   Archimedean property in the form "$a+t1\ge0$ for all $t>0$ implies $a\ge0$", which is equivalent
   to HOS's (put $a\mapsto -a$, $t=1/n$). So the node is correct under either reading. The
   dictionary wording should still be fixed.
3. **Interface for downstream nodes.** `nodes/n1-jordan.tex` step ⟨2⟩1 cites
   "$P(r^2)\ge r^2-3\delta1$ in n1-spectral". That is the second inequality of step ⟨1⟩5, not
   part of the statement. Downstream nodes also use $\norm{\Phi}_{sa}\le1$, $\norm{P}_{sa}\le1+r$
   and $\norm{\Phi a-a}\le r\norm a$ for $a\in R$. Suggest adding to the statement:
   "for $a\in R$: $P(a^2)\ge\Phi(a^2)-r\norm a^2 1$ and $P(a^2)\ge a^2-3r\norm a^2\,1$ in the
   order of $\BHsa$, with $r=\norm{P-\Phi}_{sa}$". Then other nodes can cite the statement only.
4. **Step ⟨2⟩2, hermiticity of $S-I$.** Step ⟨1⟩2 uses that $S-I$ (not only $P$) preserves
   $\BHsa$. Step ⟨2⟩2 covers this ("all real polynomials in $\Phi$ and their norm limits"), but
   naming $S$ there would make the later citation exact. The reason those norm limits preserve
   $\BHsa$ should also be stated in a word: map-norm convergence gives pointwise convergence, and
   $\BHsa$ is closed.
5. **Step ⟨2⟩1, Cauchy product.** A one-line expansion would help: absolute convergence gives
   $S^2=\sum_n\bigl(\sum_{j+k=n}c_jc_k\bigr)D^n=\sum_nD^n$, because $(1-t)^{-1/2}$ squared is
   $(1-t)^{-1}$, and $(I-D)\sum_nD^n=I$ by telescoping, since $\norm{D^n}\le(1/4)^n\to0$. As
   written ("the scalar identity gives the claimed map identity") it is correct but terse.
6. **Threshold.** The constant $4$ in $r\le4\eta$ actually holds up to
   $\eta=(1-s_*^2)/4\approx0.0807$, where $s_*=(\sqrt7-1)/2$ solves $s+s^2=3/2$. The choice
   $\eta_0=1/16$ is safe and leaves $1-12\eta\ge1/4>0$. A remark is optional; no change needed.
7. **Header.** The *Depends on* line could add the dictionary entries "order-unit space",
   "Jordan product" and "$\varepsilon$-JB-algebra", all of which the statement or proof uses.
   $\BH_+$ in step ⟨1⟩3 is not a dictionary symbol. Writing "$R\cap\{x\in\BHsa:x\ge0\}$" avoids it.

## Checked
- **Match with `dag.md` and the plan.** The dag.md row lists $P^2=P$, $P1=1$, the bound
  $\norm{P-\Phi}_{sa}\le\tfrac32((1-4\eta)^{-1/2}-1)$, and the three non-Jordan axioms at $O(\eta)$.
  Plan ⟨1⟩2⟨2⟩1 says the same. The node proves all of it, with explicit constants
  $4,12,4$ and an explicit threshold $\eta_0=1/16$. Nothing is weakened. The hypothesis is the
  dictionary's: $\norm{\Phi^2-\Phi}\le\eta$ in the full induced norm on $\BH$.
- **Agreement with the dictionary and Kitaev.** The node's $P=(I+XS)/2$ with
  $S=\sum c_kD^k=(I-D)^{-1/2}$ is exactly the dictionary's
  $\tfrac12[I+(2\Phi-I)(I-4(\Phi-\Phi^2))^{-1/2}]$. It is also Kitaev's $\theta(2\Phi-I)$ with
  $\operatorname{sgn}(X)=X(X^2)^{-1/2}$. I read Prop. 3.1 (`\label{prop_P}`) and the preceding
  Taylor-series bound (`Taylor_simple_bound`) in `refs/kitaev-2405.02434/approximate_algebras.tex`.
  The node only needs Kitaev's setting (a Banach algebra and an absolutely convergent binomial
  series) and is otherwise self-contained.
- **Convergence of the binomial series (step ⟨1⟩1).** The Banach algebra is the complex-linear
  maps on $\BH$ with the norm induced by the operator norm. This norm is submultiplicative and
  $\norm I=1$. $X^2=4\Phi^2-4\Phi+I$, so $D=I-X^2=4(\Phi-\Phi^2)$ and
  $\norm D\le4\eta\le1/4<1$. I checked $c_k=4^{-k}\binom{2k}{k}=(-1)^k\binom{-1/2}{k}>0$ for
  $k\le30$, and $\sum c_kt^k=(1-t)^{-1/2}$ at $t=1/4$ to machine precision. Majorization by
  $\sum c_k\norm D^k=(1-\norm D)^{-1/2}$ is valid because $\norm{D^k}\le\norm D^k$.
  $S$ commutes with $X$ because $D$ is a polynomial in $X$. Then $(XS)^2=X^2S^2=(I-D)S^2=I$, so
  $P^2=P$. $D(1)=4(1-1)=0$ and $X(1)=1$ give $S(1)=1$ and $P(1)=1$. The partial sums are real
  polynomials in $\Phi$, so they preserve $\BHsa$, and their limits do too. No diagonalisability of
  $\Phi$ is used.
- **The bound on $\norm{P-\Phi}_{sa}$ (step ⟨1⟩2).** The identity
  $P-\Phi=\tfrac12(I+XS-2\Phi)=\tfrac12(XS-X)=\tfrac12X(S-I)$ holds. The bound
  $\norm{S-I}\le\sum_{k\ge1}c_k\norm D^k\le(1-4\eta)^{-1/2}-1$ holds because the coefficients are
  positive, so the sum increases with $\norm D$. $\norm\Phi_{sa}\le1$ follows directly from
  positivity and unitality applied to $-\norm h1\le h\le\norm h1$, with no Russo–Dye needed. So
  $\norm X_{sa}\le3$. Since $S-I$ maps $\BHsa$ into itself, $\norm{X(S-I)}_{sa}\le
  \norm X_{sa}\norm{S-I}_{sa}\le3\norm{S-I}$. That gives
  $r\le\tfrac32((1-4\eta)^{-1/2}-1)$.
  The algebra $\tfrac32(s^{-1}-1)=\tfrac32(1-s^2)/(s(1+s))=6\eta/(s+s^2)$ is correct. At
  $s\ge\sqrt3/2$, $s+s^2\ge\sqrt3/2+3/4\approx1.616\ge3/2$. On a grid of $2\cdot10^5$ points in
  $(0,1/16]$, the largest ratio $\tfrac32((1-4\eta)^{-1/2}-1)/\eta$ is $3.71281$, at
  $\eta=1/16$. Its closed form is $16(\sqrt3-3/2)$, and it is below $4$.
- **Order-unit structure (step ⟨1⟩3).** $R$ is a real subspace of $\BHsa$ with $1=P(1)\in R$. Its
  cone $R\cap\{x\ge0\}$ is closed, convex and proper, and contains $1$. For hermitian $a$,
  $\inf\{\lambda\ge0:-\lambda1\le a\le\lambda1\}=\max|\mathrm{spec}\,a|=\norm a$. With nit 1, this
  holds in the inherited order. **So the order-unit norm on $R$ equals the operator norm**, and
  the three axioms are measured in the right norm. The Archimedean property follows from closedness
  of the cone. This agrees with HOS 1.2.1 and 1.2.4 (read in `refs/hos/joa-m.md`).
- **Constant 4 for the product bound (step ⟨1⟩4).** $a\circ b$ is hermitian and
  $\norm{a\circ b}\le\tfrac12(\norm{ab}+\norm{ba})\le\norm a\norm b$. Also
  $\norm P_{sa}\le\norm\Phi_{sa}+r\le1+r\le1+4\eta$. Unitality holds:
  $1\bullet a=P(a)=a$ for $a\in R$, by $P^2=P$. The product is bilinear, commutative, and maps
  into $R$.
- **Constants 12 and 4 for the square axioms (steps ⟨1⟩5 and QED).** $(P-\Phi)(a^2)$ is hermitian
  with norm at most $r\norm a^2$, which gives $P(a^2)\ge\Phi(a^2)-r\norm a^21\ge-r\norm a^21$.
  Kadison's inequality $\Phi(a^2)\ge\Phi(a)^2$ holds for positive unital maps and hermitian $a$, as
  in the dictionary entry. Write $b=\Phi a$. Then $b-a=-(P-\Phi)a$, so $\norm{b-a}\le r\norm a$, and
  $\norm b\le\norm a$. The identity $b^2-a^2=b(b-a)+(b-a)a$ checks. The difference is hermitian
  with norm at most $2r\norm a^2$. So $P(a^2)\ge a^2-3r\norm a^21$.
  For the square-norm bound, take a unit vector $\xi$ with $a^2\xi=\norm a^2\xi$. Then
  $\norm{P(a^2)}\ge\langle\xi,P(a^2)\xi\rangle\ge(1-3r)\norm a^2\ge(1-12\eta)\norm a^2$.
  Square positivity is $a\bullet a\ge-r\norm a^21\ge-4\eta\norm a^21$, in $R$'s order by nit 1.
  All constants are absolute numbers, independent of $\dim H$ and $\Phi$. $C=12$ covers all
  three.
- **Compilation.** `nodes/n1-spectral.tex` compiles standalone with `nodes/macros.tex`
  (pdflatex, no errors or warnings).
- **Numerics** (python3/numpy/scipy; the script is not in the repo). I tested 17 positive unital
  maps, most of them not completely positive:
  - $(1-t)\tfrac12(X+X^T)+t\,UX^TU^*$ for random unitary $U$, with $d=2,3,4$ and
    $t\in\{0.002,0.01,0.03\}$;
  - the compression of $M_4$ onto the span of $1$ and five anticommuting symmetries (a spin factor),
    mixed with depolarising noise and the transpose, and also with its vector part shrunk by
    $c\in\{0.99,0.97\}$;
  - a near-idempotent stochastic map on the diagonal of $M_3$;
  - $\tfrac12(X+X^T)$ mixed with the unital Choi map on $M_3$.

  The lower estimates of $\eta$ range from $0.003$ to $0.09$; the last case lies outside the
  hypothesis $\eta\le1/16$. Method:
  - $P$ was computed from the binomial series and cross-checked against $(I+\mathrm{signm}(X))/2$,
    agreeing to $2\cdot10^{-13}$.
  - Full map norms were estimated from below by alternating maximisation over unitaries; the
    norm is the supremum over unitaries, by Russo–Dye. The $sa$-norms were estimated over
    hermitian involutions. The optimiser returns $\norm{T-\mathrm{id}}=2$ exactly for the
    transpose $T$ on $M_2$ and $M_3$.
  - These are local-optimisation lower bounds, not certificates.

  Results, with every ratio taken against the *lower* estimate of $\eta$, which is the
  conservative choice:
  - $\norm{P^2-P}\le5\cdot10^{-16}$, $\norm{P1-1}\le7\cdot10^{-16}$; $P$ maps hermitian to
    hermitian to $3\cdot10^{-16}$; the identity $P-\Phi=X(S-I)/2$ holds to $2\cdot10^{-16}$.
  - $r/\eta\in[1.00,1.08]$, against the proved $3.71$ and the stated $4$.
    $r\le\tfrac32((1-4\eta)^{-1/2}-1)$ in every case, and
    $\norm{S-I}\le(1-\norm D)^{-1/2}-1$ in every case.
  - $\norm\Phi_{sa}=1$. $\norm X_{sa}$ reaches $2.98$ for the stochastic map, so the
    factor $3$ in step ⟨1⟩2 is essentially sharp.
  - On $R$ I tested random elements, the images under $P$ of rank-one projections and
    symmetries, and Nelder–Mead minimisers. The worst observed constants were:
    - product: $(\norm{a\bullet b}-1)/\eta\le0.06$, against $4$;
    - square norm: $(1-\norm{a\bullet a})/\eta\le0.93$, against $12$;
    - square positivity: $-\lambda_{\min}(a\bullet a)/\eta\le0.26$, against $4$.
  - Both inequalities of step ⟨1⟩5 hold even with $r$ replaced by its lower estimate, which is
    a stronger test; the smallest eigenvalue of $P(a^2)-a^2+3r\norm a^2 1$ is positive in
    every case. Kadison's inequality was never violated.

  Zero violations. The stated constants are generous; n1-sharp shows that defects of order
  $\eta/2$ do occur, so only the linear order is tight. Generous constants are not a defect.
