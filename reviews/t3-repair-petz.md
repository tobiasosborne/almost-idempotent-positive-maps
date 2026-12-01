# Review of t3-repair-petz — round 1
Verdict: ACCEPT

Reviewer: Claude Opus 5.5 (effort xhigh). Prover: Astra.

Scope of the acceptance: one spin factor $J=S_m$, as in `t3-repair-spin-enc` (not a spin summand of a direct
sum). The third error ($99h$; $96h$ for the bare pair; $102$ in Remark 2) is the $3t$ bound of
`t3-product-free`, which is still a draft. Those three numbers stand or fall with that node. Everything else
in the node is proved here from accepted inputs: `n1-spectral` and the dictionary for $P$, and
`t3-repair-spin-enc`, which step ⟨1⟩1 re-proves anyway.

## Gaps
None. Every step is correct with the stated constants. No step uses $m$ or $\dim H$. The Gram bound is proved
one unit direction $u$ at a time (steps ⟨1⟩4–⟨1⟩7), and every constant depends only on $h$. There is no
hidden $\sqrt m$ or $m$ factor.

## Nits
1. **Dependencies disagree.** `dag.md` lists `t3-signed-legs`; `\nodehead` lists `t3-repair-spin-enc` and
   `t3-product-free`. The node does not need `t3-signed-legs`: step ⟨1⟩1 re-derives $T\Delta$, $vT=P$ and
   $\|T\|$. It does need `t3-product-free` (draft) for the third error, and the dictionary facts about $P$
   proved in `n1-spectral` (accepted). Make the DAG row list `t3-repair-spin-enc, t3-product-free,
   n1-spectral`, and mark the third error as conditional until `t3-product-free` is accepted.
2. **The invariance of $W$ is proved but never used.** $\|\Phi^*W-W\|_1\le\eta$ (step ⟨1⟩3) plays no role in
   steps ⟨1⟩4–QED. The properties that do the work are exact balance, $\Delta^*(W)=e$, which comes from
   choosing $\lambda$ with $\lambda\Phi(s_u)=0$, and closeness $\|W-f\|_1\le3r$ to the density of $\tau T$.
   The DAG row and plan ⟨1⟩5⟨2⟩4 describe $W$ as "approximately invariant", and that is misleading:
   `explore/repair-petz.md` ⟨1⟩2 has an exactly invariant $W$ whose Gram matrix degenerates. Describe $W$
   as "$W=\Phi^*(\lambda)$ with $\lambda\Phi(s_u)=0$ for all $u$ (exact balance)". This matters for anyone
   trying to transfer the method to matrix blocks.
3. **Step ⟨1⟩2 / ⟨1⟩3, choice of $\lambda$.** State that $\lambda$ is a state of $B(H)$ (a density $\rho$),
   that $W=\Phi^*(\rho)$, and that $\lambda$ is in general not unique. Every bound holds for every such
   choice. The proof already implies this, but the statement reads as if $W$ were canonical.
4. **Step ⟨1⟩7⟨2⟩2, last sentence.** "with equality of the zero bounds for $h=0$" is awkward. Write instead:
   $(\sqrt6+\sqrt{10})^2=16+4\sqrt{15}<32$, so $1-K_W(a,a)\le32h$ for all $h\ge0$.
5. **Step ⟨1⟩8 heading.** It says "two asserted norm estimates", but the step proves three things: the Gram
   sandwich, $\|L\Delta-I\|\le32h$ and $\|L-T\|_{sa}\le9\sqrt h$. The upper bound $G\le I_m$ uses
   $\|s_u\|\le1$ from step ⟨1⟩1 together with step ⟨1⟩5, so name step ⟨1⟩1 there as well.
6. **Lamport format.** Step ⟨1⟩3 bundles three claims (the marginal, the invariance and $\|W-f\|_1$) with one
   joint proof. Step ⟨1⟩7 has sub-steps but no ⟨2⟩ QED; the assembly sits inside the proof of ⟨2⟩2. These
   are acceptable, but splitting them would make later citations exact.
7. **Constants in plan and DAG are stale.** Plan ⟨1⟩5⟨2⟩4 quotes $79(\eta+\delta)$ and $102(\eta+\delta)$
   from `explore/repair-spin-decoder.md`. This node proves $42h,33h,99h$ with $h=r+\delta$, and
   $h\le4\eta+\delta$ for $\eta\le1/32$ (the remark; I checked that $r\le3.31\eta$ there). In $\eta$ and
   $\delta$ this reads $168\eta+42\delta$, and so on. Both are linear. Quote the node's form, in terms of $h$,
   in the plan and the summary.
8. **Scope wording.** As with `t3-repair-spin-enc`, the encoder sends the spin unit to $1\in B(H)$. The node
   therefore covers a single spin factor $J=S_m$, not a spin summand of a direct sum. The summary should
   say "for $J$ a single spin factor".
9. **Bare pair.** The bare pair's rate is $\sqrt h$, not linear. That fits plan ⟨1⟩5⟨2⟩4 (compose with
   $\Phi$) and council A9/C5. It is worth one sentence saying that the bare $L$ is *not* the decoder used
   downstream.

## Checked
**By hand, every step:**
- ⟨1⟩1: $\|s_u\|\le|u|$; $\Delta$ is positive by the spin cone; $T\Delta(t,u)=(t,u/(1+\delta))$ (this uses
  $P|_R=I$ and $v(e)=1$); $\|T\|_{sa}\le(1+r)/(1-\delta)\le1+\tfrac{16}{15}h\le9/8$; $\|\Delta-v\|\le\delta$.
- ⟨1⟩2: $\|I+s_u-v(1,u)\|\le\delta$, so $\lambda_{\max}(s_u)\ge1-3\delta$ and
  $\lambda_{\max}\Phi(s_u)\ge1-3\delta-r>0$. The support function of the compact convex set
  $\{(\lambda'\Phi(s_{e_i}))_i\}$ at $u$ is $\lambda_{\max}\Phi(s_u)>0$. Strict separation would make it
  negative somewhere, so the set contains $0$. Correct.
- ⟨1⟩3: this is how $\Delta^*(W)=e$ exactly. $W=\Phi^*(\rho)$ is a density, and
  $\Delta^*(W)=(\operatorname{tr}W,(\operatorname{tr}Ws_{e_i})_i)=(1,(\lambda\Phi(s_{e_i}))_i)=e$. The
  invariance bound follows from $\operatorname{tr}((\Phi^*W-W)X)=\lambda(\Phi^2X-\Phi X)$. Next,
  $(\lambda v-\tau)(t,u)=(1+\delta)\lambda((P-\Phi)s_u)$ has dual spin norm at most $(1+\delta)r$, so
  $\|W-f\|_1\le r+(1+\delta)r\|T\|\le2.2r\le3r$.
- ⟨1⟩4: the functionals $t\pm\langle u,w\rangle$ are spin states, so $f\pm b$ have trace $1$ and trace norm
  at most $\|T\|$. The repair $Y_+/\operatorname{tr}Y_+$ costs exactly $2\operatorname{tr}Y_-=\|Y\|_1-1$.
  The half sum and half difference give $-B\le Z\le B$, $\|B-W\|_1\le5h$ and
  $\operatorname{tr}Zs_u\ge1/(1+\delta)-2h\ge1-3h$.
- ⟨1⟩5: $K_D(a,a)=\sum\sqrt{d_id_j}|a_{ij}|^2\le\operatorname{tr}Da^2\le\|a\|^2$, and $K_D$ is the
  Hilbert–Schmidt pairing of $D^{1/4}aD^{1/4}$. It is symmetric, real and positive semidefinite.
- ⟨1⟩6: $Z$ lives on $\operatorname{supp}B$ (both $B\pm Z\ge0$ vanish on $\ker B$), and
  $c=B^{-1/2}ZB^{-1/2}$ satisfies $-\Pi\le c\le\Pi$. Cauchy–Schwarz gives $K_B(a,a)\ge(1-3h)^2\ge1-6h$, and
  $K_B(c-a,c-a)\le1-2(1-3h)+1=6h$.
- ⟨1⟩7: I re-proved the Powers–Størmer type inequality $\|\sqrt B-\sqrt W\|_2^2\le\|B-W\|_1$ (the
  $\operatorname{sign}F$ test and the diagonal bound $(X+Y)_{ii}\ge|F_{ii}|$). Next,
  $Q(C)=\sum(1-a_ia_j)|C_{ij}|^2$ is a positive semidefinite quadratic form on hermitian matrices with
  $Q\le2\|\cdot\|_2^2$, and $Q(\sqrt D)=1-K_D(a,a)$. The triangle inequality gives
  $\sqrt{1-K_W}\le\sqrt{6h}+\sqrt{10h}$, and $(\sqrt6+\sqrt{10})^2\approx31.5<32$.
- ⟨1⟩8: $\Delta^*$ is positive by self-duality of the spin cone under $tt'+\langle u,u'\rangle$, and
  $U_e=2L_e^2-L_e=I$, so $L$ is positive and unital. With balance, $L\Delta(t,w)=(t,Gw)$. The spin norm of
  $(0,(G-I)w)$ is at most $\|G-I\|\,|w|$, so $\|L\Delta-I\|\le32h$. For $\|L-T\|_{sa}$:
  $3r+2h+\sqrt{6h}+2\sqrt{5h}\le(3/4+6.92)\sqrt h<9\sqrt h$, using $h\le\sqrt h/4$.
- QED: $d=\|\Phi-\Delta T\|\le r+\delta\|T\|\le9h/8$. Then
  $\|\Delta L\Phi-\Phi\|\le2d+32h\|T\|\le38.25h\le42h$, and
  $\|L\Phi\Delta-I\|\le\|L(\Phi-P)\Delta\|+\|L\Delta-I\|\le r+32h\le33h$. The third bound is
  $3\cdot33h=99h$ via `t3-product-free`. I also checked that node's argument: Kadison, the sandwich
  $-2t\le Q\le t$ and polarization to $3t$ all look right, but this is not a formal review of it. Bare pair:
  $9\sqrt h+9h/8\le10\sqrt h$, and $3\cdot32h=96h$.
- Remark 1 (Pauli): $v(t,u)=(t,(1-d)u)$ has product error exactly $(2d-d^2)\langle u,w\rangle$ and lower norm
  factor $1-d$. Hence $G\le(1-d)^2/(1+\delta)^2<1$, so the dependence on $\delta$ is genuine.
- Remark 2 (any positive unital $D$ with $k=r+\delta+a$): I re-derived
  $\|\Phi(s_u)-v(0,u)\|\le a+r(1+\delta)$, $\lambda_{\max}\Phi(s_u)>0$, $\|W-f\|_1\le3k$,
  $\operatorname{tr}Zs_u\ge1-3k$, $\|\Phi D-D\|\le2a+r(1+\delta)\le2k$, and the constants $42,34,102$.

**Numerics** (scratch scripts `petz.py`, `analyze.py`, `famA.py`, `famB.py`, `famB2.py`, `famC.py`, `pauli.py` in the
session scratchpad; not committed. A longer run of the last family with $m=3,4,6$ hit its time limit before printing, so only $m=5,7$ are recorded). For each example I computed $P$ from the dictionary formula and took
$v=P\circ(\text{exact spin embedding})$. I estimated $\delta$ (upper norm, lower norm, product error) and
$r=\|P-\Phi\|_{sa}$ by optimisation, which gives lower estimates and so makes the test of the stated bounds
harder. I found $\lambda$ by Frank–Wolfe on $\{\rho:\operatorname{tr}\rho\Phi(s_{e_i})=0\}$ from two random
starts, with residual below $10^{-13}$, and set $W=\Phi^*(\rho)$. I then computed $G$ exactly and gave
optimised lower estimates of the three errors and of $\|L-T\|_{sa}$. Results, as multiples of $h$ (or of
$\sqrt h$ for the bare pair):

| family | $m$ | $\dim H$ | $h$ | $(1-\lambda_{\min}G)/h$ (≤32) | $e_1/h$ (≤42) | $e_2/h$ (≤33) | $e_3/h$ (≤99) | $\|L-T\|/\sqrt h$ (≤9) |
|---|---|---|---|---|---|---|---|---|
| chain (`repair-spin-decoder` ⟨1⟩7), nb=2..5 | 3 | 6–12 | 0.025–0.096 | 0.06–0.35 | 0.75–0.93 | 0.46–0.78 | 0.46–0.78 | ≤0.17 |
| Pauli remark, $d=0.005,0.01,0.03$ | 3 | 2 | 0.010–0.059 | 2.7–2.95 | 2.7–2.95 | 2.7–2.95 | 2.7–2.95 | ≤0.47 |
| `s-spin` compression ± random positive (incl. transpose) perturbation, $k=2,3,4$ | 4, 6, 8 | 3, 7, 15 | 0.10–0.72 | 0.89–1.73 | 0.6–0.92 | 1.07–2.34 | 1.07–2.34 | ≤0.62 |
| exact spin embedding $\mathbb C^{2^k}\oplus\mathbb C^3$ with a pure-state tail block, $\Phi=(1-\epsilon)jT+\epsilon\Psi$ ($\Psi$ random: half unital channel, half transpose), $\epsilon=0.02$ | 5, 7 | 11, 19 | 0.040 | 0.80, 0.86 | 0.74, 0.64 | 1.42, 1.43 | 1.42, 1.43 | 0.09 |

Every stated bound held with a wide margin in every run. In the $m=7$ row the computed
$\|\Phi^*W-W\|_1=0.027$ is larger than the sampled $\eta\approx0.026$. This is not a violation. The identity
$\operatorname{tr}((\Phi^*W-W)X)=\lambda((\Phi^2-\Phi)X)$ makes $\|\Phi^*W-W\|_1$ itself a lower bound for
$\eta$, so the sampled $\eta$ was simply an underestimate. The $s$-spin rows with $k\le3$ lie outside the
hypothesis $h\le1/16$, and the bounds held there too. In every run $W$ was exactly balanced to round-off and
satisfied $\|\Phi^*W-W\|_1\le\eta$. No dependence on $m$ appeared from $m=3$ to $m=8$. The Pauli rows show a
Gram defect of about $3h$ coming purely from $\delta$, which confirms Remark 1. The constant 32 is at most
about ten times too large.
