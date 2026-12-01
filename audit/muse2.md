Verdict: SOUND

Auditor: `muse2` (muse-wonder-full-1.0, xhigh). Date: 2026-12-01.
Assigned part: [t2-effective.tex](/home/tobias/Projects/almost-idempotent-positive-maps/nodes/t2-effective.tex) (explicit threshold $\varepsilon_*=10^{-1105}$ for N2),
[t2-albert-reset-structural.tex](/home/tobias/Projects/almost-idempotent-positive-maps/nodes/t2-albert-reset-structural.tex) ($K=10^3$ on $H_3(\mathbb O)$, $10^7$ for sums),
[t3-albert-effective.tex](/home/tobias/Projects/almost-idempotent-positive-maps/nodes/t3-albert-effective.tex) (effective Albert exclusion, $\eta_*=10^{-1108}$),
and the amended constants in [t2-reset-bijective.tex](/home/tobias/Projects/almost-idempotent-positive-maps/nodes/t2-reset-bijective.tex) and
[t2-assembly.tex](/home/tobias/Projects/almost-idempotent-positive-maps/nodes/t2-assembly.tex) (see [constants-review.md](/home/tobias/Projects/almost-idempotent-positive-maps/audit/constants-review.md)).

I read the four assigned proofs in full, the statements (and the cited steps) of every node they use —
[t2-uniformity.tex](/home/tobias/Projects/almost-idempotent-positive-maps/nodes/t2-uniformity.tex),
[t2-links.tex](/home/tobias/Projects/almost-idempotent-positive-maps/nodes/t2-links.tex),
[t2-blocks.tex](/home/tobias/Projects/almost-idempotent-positive-maps/nodes/t2-blocks.tex),
[t2-peirce.tex](/home/tobias/Projects/almost-idempotent-positive-maps/nodes/t2-peirce.tex),
[t2-rank2.tex](/home/tobias/Projects/almost-idempotent-positive-maps/nodes/t2-rank2.tex),
[t2-idempotent.tex](/home/tobias/Projects/almost-idempotent-positive-maps/nodes/t2-idempotent.tex),
[t2-class-unit.tex](/home/tobias/Projects/almost-idempotent-positive-maps/nodes/t2-class-unit.tex),
[n1-holes.tex](/home/tobias/Projects/almost-idempotent-positive-maps/nodes/n1-holes.tex),
[t3-no-albert.tex](/home/tobias/Projects/almost-idempotent-positive-maps/nodes/t3-no-albert.tex) —
[dictionary.tex](/home/tobias/Projects/almost-idempotent-positive-maps/dictionary.tex), [dag.md](/home/tobias/Projects/almost-idempotent-positive-maps/dag.md), and the local literature in `refs/` for every external citation.
I re-derived the estimates by hand and re-ran every script the proofs cite.

**Result.** Every compactness/ultraproduct step of the earlier N2 proof is replaced by an explicit estimate with large slack,
no constant depends on rank, spin dimension or number of blocks, the two headline thresholds follow by exact rational arithmetic,
Glennie's identity is quoted and used correctly, and the propagated $K_{\max}=10^7$, $R_B=4096\cdot10^7$, $t_B=10^{-18}$ are consistent.
I found no wrong step. The findings below are citations and documentation nits only; there is no `FATAL`, `GAP` or `MISMATCH`, so there are no per-finding paragraphs of those classes.

Scope note: C-reset ([t2-reset-linf.tex](/home/tobias/Projects/almost-idempotent-positive-maps/nodes/t2-reset-linf.tex)), the matrix/spin parts of B-reset, and N1 are taken as accepted inputs.
I checked their statements and every interface the assigned nodes use (radii, exact vs. approximate unit, corner defects), and re-derived the B-reset steps the structural node borrows, but I did not re-audit those proofs end to end.
[t2-bounded-dim.tex](/home/tobias/Projects/almost-idempotent-positive-maps/nodes/t2-bounded-dim.tex) is not used by the effective chain at all (see Checked).

## Findings

| ID | Class | Node and step | Finding | How checked |
|---|---|---|---|---|
| M2-1 | CITATION | `t2-albert-reset-structural` header and ⟨1⟩1 | The node cites only HOS 3.2.4 (plus `t2-reset-bijective` steps). Garibaldi–Petersson–Racine is **not cited and not used**: the old cofactor proof needed central simplicity (GPR Cor. 8.5) and Schafer's principal theorem; the structural proof needs neither, since it generates the automorphism group directly. The parenthetical "(the compact group $F_4$)" in ⟨1⟩1 is stated without citation, but the name $F_4$ is never used — compactness, isometry and bounded generation are all proved inline. Either cite the identification or delete the name. | Read node header/body; `grep` for Garibaldi/Schafer over `nodes/` (no hits in current nodes); read GPR Cor. 8.5 in [gpr-fms-2023-e18.txt](/home/tobias/Projects/almost-idempotent-positive-maps/refs/garibaldi-petersson-racine/gpr-fms-2023-e18.txt) (line 879) to confirm what the deleted proof needed. |
| M2-2 | NIT | `dag.md` rows for the two reset nodes | The dag shows a 2-cycle: structural "depends on `t2-reset-bijective`", reset-bijective "depends on `t2-albert-reset-structural`". At step level this is acyclic (structural uses reset steps 1, 2, 4–7; reset ⟨1⟩8 uses only structural ⟨1⟩5, and none of steps 1, 2, 4–7 uses ⟨1⟩8), and both node headers say so, but the dag rows do not. Add "step-level, acyclic" to one row, as [constants-review.md](/home/tobias/Projects/almost-idempotent-positive-maps/audit/constants-review.md) §6 already suggested. | Compared both headers and step cross-references line by line. |
| M2-3 | NIT | `t2-effective` ⟨1⟩1, symbol rule | "Each letter $Q,H,T$ acts within $10^{33}t$ of its scalar times $V$" is asserted without derivation. It is true, but the $H$ case needs the factor $\lVert V\rVert<4\cdot10^7$: $\lVert HV-\sigma V\rVert\le\lVert H-F\rVert\lVert V\rVert+\lVert FV-\sigma V\rVert\le10^{25}t\cdot4\cdot10^7+4\cdot10^{15}t<10^{33}t$. The $Q,T$ cases are $\le10^{16}t$. One sentence would make the rule self-checking; the final bound $s=10^{50}t$ then has $\sim10^9$ slack. Several other one-line constants in ⟨1⟩1–⟨1⟩6 are similarly compressed but all re-derive with slack (see Checked). | Re-derived as in the cell; checked the word estimate $27\cdot20\cdot(1+320+320^2)10^{33}t\approx5\cdot10^{40}t\le s$ and discarded terms $27\cdot20\cdot320^3\cdot10^{17}t\ll s$. |
| M2-4 | NIT | `dag.md` row `t2-effective`; `t2-effective` ⟨1⟩8 | The dag says "certificate constant $M<10^{38}$". That bound alone gives only $\varepsilon_0\approx6.5\cdot10^{-1106}$ (safe round power $10^{-1106}$). The headline $10^{-1105}$ needs the exact verified $M=1000C=44499666465214834958528692850966528000\approx4.45\cdot10^{37}$, which gives $\varepsilon_0\approx1.46\cdot10^{-1105}$. The node ⟨1⟩8 states both numbers correctly; only the dag shorthand overstates what "$<10^{38}$" buys. | Exact `Fraction` recomputation of $\varepsilon_0=10^{-110}\tau/(20RD(M+1))$ for both $M$ values (see Checked). |
| M2-5 | NIT | `t2-albert-reset-structural` ⟨1⟩5⟨2⟩2 | "Apply `t2-reset-bijective`, step 5.1, to this diagonal algebra" cites a step proved inside a matrix block. The transfer is valid — for diagonal $s,y$ every word in $F_C(s)y$ stays in $D_3$ because $C(D_3,D_3)\subset D_3$, so $\Phi_i(F_C(s)y)=C_i(s,y)-C_i(q_i,sy)$ verbatim — but the node does not say this. One clause ("its proof uses only $C(D_3,D_3)\subset D_3$, permutation equivariance and $D(C)\le D$, all established above") would close it. | Re-derived the coordinate identity in $H_3(\mathbb O)$ from scratch (see Checked). |
| M2-6 | NIT | `scratch/effective-A2/albert.py`, `verify.py`; `summary/summary.tex` L118 | Two review nits (extra asserts in `albert.py`, seed comments in `verify.py`) exist only as uncommitted working-tree modifications (`git status`: `M` on both files; nodes themselves are clean). At HEAD, `albert.py` asserts only $|g_{13}|=1/27$ and relies on printed output for "no other entries". Commit the two files. Separately, the summary still says the explicit thresholds were "reviewed once, not audited" — update it to cite this audit if the verdict is accepted. | `git status`, `git diff` on both scripts; re-ran both versions' logic (asserts pass). |

## What I checked most carefully and found correct

### `t2-effective` — every limit argument is replaced (highest priority)

I listed every ultraproduct/compactness use in the three structure nodes and the merge, and matched each to its replacement.
No use is left, and (U1)–(U5) are never invoked in the effective chain — only the effective parts of `t2-uniformity` (corners, $\lVert Q_S\rVert\le320$, defect $Dh$, the finite-stage bound $\lVert g(T_{S})-Q_S\rVert\le27\cdot10^5bh$ in its step 4, and existence at the largest eligible size in step ⟨1⟩5) are cited.

| Earlier limit step | Effective replacement (all constants re-derived) |
|---|---|
| `t2-links` step 1: $\lVert F^2-F\rVert=o(1)$, rounded $H_{S,T}$ exist | ⟨1⟩1: $\lVert F^2-F\rVert\le10^{22}t$, $\lVert H-F\rVert\le10^{25}t$ via 27-term grid |
| `t2-links` step 2: dimension equalities via (U2) | ⟨1⟩1⟨2⟩2: explicit maps, both compositions within $3s,s$ of identity |
| `t2-links` step 4: $x^2=\lVert x\rVert^2(p+q)$ in limit | ⟨1⟩2 eq. (4): $\lVert x^2-\lVert x\rVert^2(p_i+p_j)\rVert\le l\lVert x\rVert^2$, $l=10^6s$ |
| `t2-links` step 5: transitivity via HOS 2.8.20 in limit | ⟨1⟩2⟨2⟩1 eq. (5): $\lVert B(x,B(x,y))-y\rVert\le200l$, bounded-below both ways |
| `t2-links` steps 6–7, QED: $H_l(K)$ via HOS 2.7.8/2.8.9 + dimension transfer | ⟨1⟩2⟨2⟩2 (Adams) + ⟨1⟩3 (tensor correction, HOS 2.2.6, associator $\le432\lambda<1$ excludes $\mathbb O$ for $l=4$) |
| `t2-uniformity` ⟨1⟩6: scalar singletons by contradiction (also `t2-assembly` ⟨1⟩1) | ⟨1⟩4⟨2⟩2: refined diagonal is a $10^4s$-inclusion via sign test (7) |
| `t2-assembly` ⟨1⟩2: binary merge by contradiction | ⟨1⟩4⟨2⟩3: merge defect $<1000s$, dictionary error $\le10^6s$ via (7) with $c=1/640$ |
| `t2-blocks` ⟨2⟩1–2: spin limit + ultraproduct rank test | ⟨1⟩5⟨2⟩1: $\lVert Q_1^C-Q_i|_C\rVert<10^9s<1$ forces rank 1; then `t2-rank2`, error $<5\cdot10^6s$ |
| `t2-blocks` ⟨2⟩3: triples via `t2-bounded-dim` compactness | ⟨1⟩5⟨2⟩2: explicit $G$, $\lVert G\rVert\le48$, table defect $\le10^4\lambda$, error $\le10^8\lambda$ |
| `t2-blocks` step 2: rank-one cut in ultraproduct | ⟨1⟩5⟨2⟩3: $\lVert c-a\rVert\le80s$ (Loring), $\lVert\alpha g(M)-Q_i\alpha\rVert\le2000s$ forces rank 1 |
| `t2-blocks` steps 3–4: $\gamma_g$ in exact limit (HOS 2.8.9), $[F_n]=F$ | ⟨1⟩7: 2545-row certificates bound $\lVert W_{bb'}\rVert\le Ms$ directly; no $\gamma_g$ needed |
| `t2-blocks` step 5: discarded old part in limit corners | ⟨1⟩6⟨2⟩2: $d_g$-commutator bound $\lVert\alpha(y)w(Z)\rVert<2\cdot10^{18}s$ |
| `t2-blocks` step 6, QED: isometry by successive squares + (U2) | ⟨1⟩6⟨2⟩1: sign test (7) gives dictionary error $\le16(\beta+t)$ from product defect alone |

**Grid and symbol calculus (⟨1⟩1).** $\lVert T_X\rVert\le2$, $\lVert f(T_X)\rVert\le56t$ from `t2-peirce` with $s_{\rm Peirce}=h+\delta\le t$;
$\lVert Q_X-g(T_X)\rVert\le27\cdot10^5bh+27d\le4\cdot10^6t$ (multiplier change $\le3d$ costs $\le27d$ since $g(z)=2z^2-z$, $\lVert T\rVert\le2$).
Polarisation (1) $\lVert[L_z,T]+2[T,L_{pz}]\rVert\le28h+8d$ and (2) $\lVert[T,L_z]\rVert\le36t\lVert z\rVert+16\lVert Tz-az\rVert$ ($|2a-1|=1$) re-derived;
$\lVert[T_i,T_j]\rVert\le100t$; resolvent commutators $2500^2\cdot100t/8<10^8t$ using the `t2-peirce` contour bound 2500.
The 27 products $V=P_1P_2P_3$ sum to $I$, $\lVert V\rVert<320^3$, $\lVert(T_i-a_i)V\rVert<10^{14}t$.
Discarded terms ($A=a_1+a_2+a_3\in\{3/2,2,5/2,3\}$, $f(A)\ge3/2$, divided difference $\le54\le60$): $\lVert V\rVert<10^{17}t$ — here $T_{1\cup2\cup3}=T_1+T_2+T_3$ exactly since $v$ is linear.
On retained terms ($A\le1$) the symbols $g(a_X),4a_Xa_Y$ are $0/1$: for disjoint $X,Y$, $a_X+a_Y\le A\le1$ excludes $(1,\tfrac12)$, leaving $4a_Xa_Y\in\{0,1\}$.
Hence $\lVert F^2-F\rVert\le10^{22}t$, $(2F-I)^2=I+4(F^2-F)$, $\lVert H-F\rVert\le10^{25}t$, $\lVert H\rVert\le17$.
Dimension rows: source symbols are disjoint indicators summing to the target ($g(a)=1\iff a=1$; $4ab=1\iff a=b=\tfrac12$ on the grid);
blocks $P_iPP_j-\delta_{ij}P_j$ and $P\sum P_iP-P$ have zero symbol and coefficient sums $\le4$.
Auxiliary words $(T_i-\tfrac12)H_{ij}$, $T_kH_{ij}$, $(I-Q_{S\cup T})Q_S$, $Q_TQ_S$, $T_TQ_S$, $(I-Q_{S\cup T})H_{S,T}$ all have zero symbol.
Empty/full sets are exact ($T_\varnothing=0$, $T_{[r]}=I$). Only **three** disjoint subsets ever appear, so no constant grows with $r$.

**Links (⟨1⟩2).** $\lVert ry-y\rVert\le70s$ from (2); quadratic coefficient of $J(p\pm x)$ gives $\lVert(T^2-T)y\rVert\le110s$,
$\lVert Ty-Q_iy\rVert\le230s$, $\lVert y-ap-cq\rVert\le530s$; $[L_x,L_y]p$ gives $|a-c|\le4\cdot10^4s$, $\lVert y-ar\rVert\le10^5s$,
$a<0$ excluded by the square-sum axiom ($z=\sqrt{-a}\,r$ would cancel $y$).
Fixing one endpoint per edge, $a(x)$ is the quadratic form of $(x,y)\mapsto$ (extraction of $Q_i(xy)$), positive definite since $a(x)\approx\lVert x\rVert^2$ on the sphere; (4) follows with $l=10^6s$.
Triangle: $\lVert(T_i-\tfrac12)z\rVert\le54s$, $\lVert B(x,y)-2xy\rVert\le1200s$ by (3); $[L_y,L_{x^2}]+2[L_x,L_{xy}]$ on $p_k$ gives $\lVert4x(xy)-y\rVert\le100l$, hence (5).
Both directions by relabelling give transitivity and equal dimensions; $B$ has no zero divisors. **No bound on $\dim E_{ij}$ is used** — two-vertex links of arbitrary dimension are allowed and handled later by `t2-rank2`.
Adams: $B(x_j,v)$ independent for unit $v$ gives $n-1$ tangent fields on $S^{n-1}$; Adams Thm. 1.1 (p. 603, local scan [adams.pdf](/home/tobias/Projects/almost-idempotent-positive-maps/refs/adams-1962/adams.pdf): "there do not exist $\rho(n)$ linearly independent vector fields", $n=(2a+1)2^{c+4d}$, $\rho=2^c+8d$) gives $n-1<\rho(n)$, i.e. $n\le\rho(n)$, forcing $d=a=0$, $n\in\{1,2,4,8\}$.
I enumerated $\rho$ for $n<65$: only $1,2,4,8$ satisfy $n-1<\rho(n)$.

**Triangle coordinates and $\mathbb O$-exclusion (⟨1⟩3).** $||B(x,y)|^2-1|\le51\cdot1000l\le u=10^5l$; testing $(e_i\pm e_j)/\sqrt2$ gives
$\lVert A_i^*A_j+A_j^*A_i\rVert\le2u$, $\lVert A_j+A_j^*\rVert\le6u$, $\lVert A_iA_j+A_jA_i\rVert\le26u$.
Corrections $X\mapsto(X+J_iXJ_i)/2$ are commuting contractions imposing anticommutation; with the corrected residual $32u+4d'$ (including $\lVert X_0-A_j\rVert\le3u$ on both sides) the displacement is $\le99u+12d'\le14d'$, $d'=100^{j-1}u$, $j\le8$ **because Adams already bounded $n$** — the induction length is not an unbounded dimension.
Polar factor of skew $S$ stays skew and anticommuting ($S^*S=-S^2$ commutes with earlier $J_i$); $|m(a,v)|=|a||v|$; distance $\lambda=10^{18}u$ by Cauchy–Schwarz ($\sqrt8\cdot100^8u\ll10^{18}u$).
On $Z$, $D_z^*D_z=|z|^2I$ polarised at $1$ gives $D_z+D_z^*=2\langle z,1\rangle I$, the quadratic equation, $D_z^2=D_{z^2}$, two-sided inverse $(2\langle z,1\rangle1-z)/|z|^2$:
a quadratic alternative real division algebra. HOS 2.2.6 ([joa-m.md](/home/tobias/Projects/almost-idempotent-positive-maps/refs/hos/joa-m.md) line 708: "Any quadratic, alternative real division algebra is isomorphic to either $\mathbb R,\mathbb C,\mathbb H$ or $\mathbb O$") applies; norm preservation follows from uniqueness of the constant in the monic quadratic equation for nonscalars.
Reverse products are within $2000l+2\lambda$ of $L_{\bar a},R_{\bar b}$ (unit multipliers orthogonal, inverse = adjoint = $L_{\bar a}$), matching doubled Hermitian products ($E_{12}(a)E_{23}(b)\!+\!{\rm rev}=E_{13}(ab)$, etc. — recomputed).
Fourth vertex: $\lVert ac\rVert\le150s$, full polarisation (16 signed terms $/16$) gives $\lVert[L_c,L_a]\rVert\le3000s$, hence (6);
$M',N',D'$ chain gives $\lVert[N',L_a]\rVert\le36\lambda$, $\lVert N'-R_v\rVert\le36\lambda$ ($v=N'1$), $\lVert[R_v,L_a]\rVert\le108\lambda$;
$c\mapsto N_0^{-1}N_c1$ has lower norm $\ge1/4$ (unit multipliers and inverses $\le2$), so every unit associator is $\le432\lambda$.
In Cayley–Dickson coordinates $(ij)\ell-i(j\ell)=2k\ell$ has norm 2 (recomputed in the `albert.py` table: $e_3e_4=e_7$, $e_1(e_2e_4)=-e_7$), and $432\lambda<1$ excludes dimension 8. Overlapping triangles/quadruples propagate this to all component sizes with one threshold.

**Sign test, Stage 1, merge (⟨1⟩4).** (7) re-derived: $C(x)\cong C({\rm Sp}\,x)$ by HOS 3.2.4 (line 2432), contractions are convex combinations of signs $z^2=1$,
$(1-v)\lVert w(z)\rVert^2\le\lVert w(1)\rVert+\beta$; lower bound from a spectral atom $xf=\pm f$: $(1+v)\lVert w(x)\rVert\lVert w(f)\rVert\ge\lVert w(f)\rVert-\beta$.
Stage 1: `t2-idempotent` splits the corner unit in the **corner** product; ambient error $\lVert u^2-u\rVert\le4t$ via corner/ambient comparison $Dh$;
$T(zu)$ both ways gives $\lVert v_0(a)u-a_iu\rVert\le500s$, product error $\le2100s$, atoms $\ge1/2$, dictionary error $\le10^4s<\tau$ contradicts maximality. No dependence on $r$.
Merge: cross product $\lVert ab\rVert\le110s$ for $a\in B_S,b\in B_T$ disjoint — valid **even with links**, since $B_T\subset A_0(p_S)$ and $A_1A_0=0$ exactly (links live in half-spaces, not corners);
product error $<1000s$, rough lower bound $1/640$ via $Q_S/Q_T$ recovery, (7) gives $\le10^6s<\tau$; bijectivity from ⟨1⟩1 since cross $E_{ij}=0$ between components. Same tolerance at every tree vertex.

**Initial blocks and anchor (⟨1⟩5).** Two vertices: $\lVert Q_Sp_i-p_i\rVert\le s$, corner square error $\le30s$, $L_p^C$ within $3t+2s$ of $T_i$ on $C$,
one-projection within $4\cdot10^6(31s)$ of $g(L_p^C)$, total $<10^9s$ from $Q_i|_C$ as maps $C\to A$ — rank $\le1$ by injectivity of $Q_i$ on that range (no nesting of ranges needed), rank $\ge1$ since $Q_iQ_{\{i,j\}}p_i\approx p_i$;
$L_{p'}^C=I-L_p^C$ exactly in the corner product ($p+p'=p_{\{i,j\}}$). `t2-rank2` applies with $h\le31s\le10^{-14}$, spin parameter $1+\dim E_{ij}$ arbitrary.
Three vertices: source components via $2L_{e_i}^2-L_{e_i}$, $4L_{e_i}L_{e_j}$ have norm $\le4$; target components $\le2\times$ source by (4); $\lVert G\rVert\le48$ is a sum over **6 fixed** components;
36-pair table defect $\le5760\lambda$ (same-edge polarisation of the quadratic coefficient $\le10^5s$, different edges $\le10\lambda$), corner defect $\le10^4\lambda$;
recovery of a $\ge1/6$ component through $Q_i/H_{ij}$ (disjoint symbols) gives $\lVert w(X)\rVert\ge1/5000$, (7) with $c=1/5000$ gives $\le10^8\lambda$; dimensions $3+3\dim_{\mathbb R}K$ from ⟨1⟩1.
Anchor: $\lVert a^2-a\rVert\le40s$; Loring Cor. 2.6 ([loring text](/home/tobias/Projects/almost-idempotent-positive-maps/refs/loring-1107.0500/loring-1107.0500v2.txt) lines 391–393: normal $\Rightarrow$ diagonal in $M_N(\mathbb C)$, Hermitian $\Rightarrow$ real diagonal) gives operator norm $=\max|\mu|$, $\min(|\mu|,|\mu-1|)\le2|\mu(\mu-1)|$, cut $\lVert c-a\rVert\le80s$;
$\lVert\alpha Mx-T_i\alpha x\rVert\le200s$, $\lVert\alpha g(M)-Q_i\alpha\rVert\le2000s<1-t$ forces compression rank 1 for **every $m$**.

**Whole column (⟨1⟩6).** Formula matches `t2-blocks` eq. (column) ($2\alpha(z)t+4\alpha(s')(\alpha(a)t)$ = $\alpha(z)\diamond t+s\diamond(\alpha(a)\diamond t)$), norm $<10^5$ from product bounds only.
Norm test: fixed $f_0$ has $\lVert w(f_0)\rVert\ge1-t-2s$; Householder symmetry $zfz=f_0$ over $\mathbb R,\mathbb C,\mathbb H$ (phase chosen so $\langle v_0,v\rangle\in\mathbb R_{\ge0}$) and Jordan identity $f_0=2z\circ(z\circ f)-f$ (i.e. $U_zf=zf z$) give $\lVert w(f)\rVert\ge1/12$ for every rank-one $f$; (7) then gives error $\le16(\beta+t)$. No successive-squares limit.
Reduction: $g'$ = anchors + one/two column lines has rank $3$–$5$ (padded using $m\ge3$); $f'={\rm ran}\,g'+x\,{\rm ran}\,g'$ has rank $\le10$; $y=x-f'xf'$ satisfies $g'y=yg'=0$ and $y\circ Z=0$ exactly.
$\lVert\alpha(c)-p\rVert\le170s$, $\lVert d_gt_0-t_0\rVert\le4\cdot10^4s$, $\lVert d_g^2-d_g\rVert\le1000s$ (rank of $g'$ never used beyond $\lVert\alpha(g'-c)\rVert\le2$, so the same estimate serves local ranks up to 10);
generalised commutator $\lVert[T,L_z]\rVert\le10^4s\lVert z\rVert+64\lVert Tz-az\rVert$ iterated twice ($N=64$) gives column residual $\le10^{16}s$ at $d_g$, discarded product $\le3\cdot10^{18}s$;
nine bilinear pieces give $\beta_{\rm whole}\le9\beta_{\rm loc}+10^{20}s$. Source decomposition (old/diagonal/column) is contractive in each piece uniformly in $m$.

**Certificates (⟨1⟩7).** Relators (8) at evaluated letters $\alpha(b),p_j,t_{ij}$ (norms $\le2$, **moving** unitary basis — all bounds unitary-invariant):
old residual $\le5t$, $\lVert q\alpha(b)\rVert\le440s$, $T^2$ via (4) $+\,170s$, half-products via grid, $(g+q)T-T$ via $4\cdot10^4s$; all $\le d_0=10^7s$.
Seeds: old$+q$ pairs $\le2d_0$; $T^2$, incident diagonals $\le2d_0$; $T$ with old edges at 0 are $0$ by definition of $V_{b_{in}(v)}=m(V_{b_{0i}(\bar v)},T)$ (conjugation matches: $m(b_{0i}(u),b_{0n}(1))=b_{in}(\bar u)$);
$T$ with disjoint old $b$: $\lVert zT\rVert\le16d_0+4(224h+192d_0)\approx1.6\cdot10^{10}s\le10^{14}s$ doubled — uses only $e_0,q$ relators, hence valid in subframes;
$(b_{01}(1),b_{1n}(v))$, $v\ne1$, is $0$ by definition, while $v=1$ is **not** seeded (it is the restoration difference, proved by rows).
I matched this classification to `verify.py:build_table` branch by branch (it conservatively charges $10^{14}$ where the true value is $0$ or $2d_0$).
Row soundness: (9) equals $8\sum_{\rm cyc}[L_a,L_{b\circ c}]v$ in ordinary products, and $\sum_{\rm cyc}[L_a,L_{b\circ c}]=\frac1{16}\sum_{\rm signs}s_1s_2s_3[L_s,L_{s^2}]$ (verified numerically in a random commutative algebra, diff. $10^{-14}$; doubled version diff. $10^{-13}$), so $\lVert(9)\rVert\le8\cdot\frac8{16}\cdot27\cdot128^4h=108\cdot128^4s$ with leaf norms $2,16,128$.
Substitution recursion $4(N_YE_X+128\lVert v_X\rVert_1E_Y)$ is the correct bilinear cost in that replacement order; inner residuals charged with $|{\rm coeff}|$, root residuals kept signed; division by $|c|\ne0$ with exact `Fraction` rounding up.
I re-ran [verify.py](/home/tobias/Projects/almost-idempotent-positive-maps/scratch/effective-A2/verify.py): output identical to [output.txt](/home/tobias/Projects/almost-idempotent-positive-maps/scratch/effective-A2/output.txt) — 2545 rows ($19{+}69{+}250{+}42{+}153{+}567{+}78{+}287{+}1080$),
$C=44499666465214834958528692850966528$, $M=1000C<10^{38}$. Soundness needs only this replay, not the search program.
I independently rebuilt the exact anticommutator table for $n=3$, $K=\mathbb H$ from explicit quaternion matrices: all 406 pairs match `verify.py`'s `tab` (0 mismatches), confirming its sign rule `times`.
Subframes $6\le n\le10$: a non-old pair involves $\le3$ old vertices besides anchors $0,1$; padding to 5 with smallest unused indices keeps anchors at $0,1$ after sorting; $V$-words, seeds and row auxiliaries restrict identically, and `verify.py` asserts restricted tables equal the rank-5 table (26,796 pairs at $n=10$, $\mathbb H$). Total $24=8\times3$ presentations.
Restoration: $G$ vs. $V$ differ only at $b_{0n}(1)$ by the certified residual $\le Cs$; input/output changes cost $(512+2+\tfrac12)Cs<1000Cs=Ms$.
Expansion: $\le231$ basis elements ($11+4\binom{11}2$), coordinates of contractions $\le1$, $\beta_{\rm loc}\le(231^2M+10^{21})s$, $\beta_{\rm whole}\le10^{23}(M+1)s$ — a sum over a **fixed** local basis, not over $m$.
The "Rational ideal certificates" remark (HOS 2.8.9–15 exact implication) is an alternative existence argument and is **not** used for the numerical $M$; I did not need it.

**Threshold arithmetic (⟨1⟩8, QED).** Independently recomputed with exact rationals ([thresholds.py](/home/tobias/Projects/almost-idempotent-positive-maps/scratch/t2-effective/thresholds.py) re-run, diff clean):
$R=10^{311}$, $\tau=5\cdot10^{-321}$, $t=20RD\varepsilon$, $s=10^{50}t$, $l=10^{56}t$, $u=10^{61}t$, $\lambda=10^{79}t$;
$\varepsilon_0=10^{-110}\tau/(20RD(M+1))\approx1.46\cdot10^{-1105}$ ($\log_{10}\approx-1104.835$), so $10^{-1105}<\varepsilon_0<10^{-1104}$;
at $\varepsilon=10^{-1105}$: $t\approx10^{-468.1}\le10^{-110}\tau/(M+1)$, $10^6s/\tau\approx10^{-91.8}$, $\beta_{\rm whole}/\tau\approx10^{-37.2}$, $16(\beta_{\rm whole}+t)<\tau$,
$bh,Dh,31s\le10^{-14}$ (Peirce/rank-2), $4\lVert F^2-F\rVert<1/2$, $14\cdot100^7u+u<1/2$, $432\lambda<1$, $10^4s,10^6s,5\cdot10^6s,10^8\lambda,130000Dh,RDh<\tau$, $2(R_Bh+\varepsilon)\le4t<t_B$, $\varepsilon\le1/8$, $Rh\le1/4$.
Induction over enlargements and merges reuses the **same** $t$-bound after each B-reset because every corner $B_S$ is taken in $A$ with defect $Dh$ (output $R_BDh\le t$; root output $R_Bh$) — no dependence on rank, block count or tree height. Final return to $A_0$ via `t2-assembly` ⟨1⟩3 costs $2(R_Bh+\varepsilon)<t_B$, then B-reset gives $R_B\varepsilon$. The $\varepsilon=0$ case is already exact in `t2-assembly`.

### `t2-albert-reset-structural` — $122b$ / $818D$, hence $10^3$ and $10^7$

**Group (⟨1⟩1).** Automorphisms are isometries by successive squares ($\|gx\|^{2^n}=\|g(x^{2^n})\|\le\|g\|\|x\|^{2^n}$, applied to $g,g^{-1}$);
$G$ is closed in the isometry group, hence compact. ${\rm Tr}_{\mathbb R}L_x=9\,{\rm tr}\,x$: $L_{p_i}$ contributes $1+8\cdot\tfrac12+8\cdot\tfrac12=9$, edge multipliers have zero diagonal blocks in the $3+3$ Peirce decomposition; $L_{gx}=gL_xg^{-1}$ gives trace invariance.
$[L_a,L_v]$ is a derivation (constant term of reset step 2), so $\exp(s[L_a,L_v])\in G$; cost $|s|\|a\|\|v\|$ matches the per-exponential bounds below ($\|V\|\le4cb$ from $[B_a,L_b]+[L_a,B_b]$, remainder $27cD$ from step 2, both linear in $c$).

**Frame move, cost $\le3\pi$ (⟨1⟩2).** $h^2=w^2=p_i+p_j$, $h\circ w=0$ give $Eh=-w$, $Ew=h$, $E(p_i+p_j)=Ep_k=0$ by pure Jordan computations (no associativity of $\mathbb O$ needed);
$\exp(sE)$ fixes $p_i+p_j$, hence commutes with $L_{p_i+p_j}$ and its Peirce-one projection.
Trace-one idempotent: $(p^2)_{ii}=d_i^2+|p_{ij}|^2+|p_{ik}|^2=d_i$ (Jordan square = matrix square on diagonals), so $|p_{ij}|^2=d_id_j$ by $(i)+(j)-(k)$;
$(h,w)$-vector $((d_i-d_j)/2,|p_{ij}|)$ has length $(d_i+d_j)/2$; rotating to $+h$ (angle $\le\pi$) makes $d_j'=0$, and the row identity kills row $j$.
Sequence $(1,3)$ then $(1,2)$ sends $g(p_1)$ to $p_1$ (second rotation preserves the $12$-block); $g(p_2)\circ p_1=0$ puts it in the Peirce-zero ($23$) block since Peirce projections are polynomials in $L_{p_1}$; a $(2,3)$-rotation fixing $p_1$ sends it to $p_2$; $e$ fixed gives $p_3$.

**Stabiliser, cost $\le4\pi+2\pi$ (⟨1⟩3).** Edge actions orthogonal via $u_{ij}(x)^2=|x|^2(p_i+p_j)$; $2u_{12}(x)\circ u_{23}(y)=u_{13}(xy)$ gives $A_3(xy)=A_1(x)A_2(y)$.
$[L_{u_{12}(u)},L_{u_{12}(v)}]$ fixes the frame ($u\perp v\Rightarrow$ both double products on $p_i$ vanish) and acts on edge 12 as $x\mapsto\langle v,x\rangle u-\langle u,x\rangle v$ from $u_{12}(u)\circ u_{12}(x)=\langle u,x\rangle(p_1+p_2)$;
real normal form gives $\le4$ plane rotations, $|\theta_j|\le\pi$, total $\le4\pi$ — implementing any prescribed $SO(8)$ action on edge 12 (other edges follow by automorphism property, which is all the argument needs).
Centraliser of left multiplications is $\mathbb R$: $S(y)=yc$, $x(yc)=(xy)c$; in $\mathbb H+\mathbb H\ell$ with $(a+b\ell)(r+s\ell)=(ar-\bar sb)+(sa+b\bar r)\ell$ one has $x(v\ell)=(vx)\ell$, $(v\ell)x=(v\bar x)\ell$ (recomputed), and $x=i,y=j$ gives $(vj)i=v(ij)$, i.e. $-vk=vk$, so $v=0$; then $x=\ell$, $y=i,j$ force $u\in\mathbb R$.
$\det A_1=-1$ excluded: conjugation $Q$ has $\det=(-1)^7=-1$, so $QA_1^{-1}\in SO(8)$ is implementable and reduces to $A_1=Q$, $A_2M_xA_2^{-1}=M_{\bar x}$;
$\Pi=M_{e_1}\cdots M_{e_7}$ ($M_{e_i}^2=-I$, anticommuting by alternativity/polarisation) commutes with each factor (six crossings), hence is a nonzero scalar by the centraliser step, but conjugation sends it to $(-1)^7\Pi=-\Pi$ — contradiction.
Thus $A_1=I$ is achievable, $A_2=A_3$ commutes with all $M_x$, orthogonality gives $\pm I$; $\exp(2\pi[L_{h_{12}},L_{u_{12}(1)}])$ ($Eu_{23}=u_{13}/2$, $Eu_{13}=-u_{23}/2$) fixes diagonal$+$edge 12 and negates edges 23,13, removing $-I$.
Total: $\rho g={\rm id}$ with cost $\le3\pi+4\pi+2\pi=9\pi$; $g=\rho^{-1}$ at the same cost. **Fixed dimension 27 throughout; no hidden dependence.**

**Diagonalisation (⟨1⟩4).** Maximising $\sum\lambda_ix_{ii}$ ($\lambda_i$ distinct) on the compact orbit: at a maximiser with $x_{ij}\ne0$, the aligned rotation has $\beta$-derivative $|x_{ij}|$ ($E$ kills $p_i+p_j$ component, $Eh=-w$, $Ew=h$, $Ew^\perp=0$), objective derivative $(\lambda_i-\lambda_j)|x_{ij}|\ne0$ — contradiction. Hence every orbit meets $D_3$.
$\pi$-rotations swap $p_i,p_j$ ($h\mapsto-h$); the three $2\pi$-signs negate complementary edge pairs, common fixed space exactly $D_3$.

**Averaging (⟨1⟩5).** Telescoping over prefixes (translations are isometries, preserve $Te=0$, commute with $d$): every $gB$ lies in
$B+\{dS:S e=0,\|S\|\le4(9\pi)b\}+\{R:\|R\|\le27(9\pi)D\}$ with $4\cdot9\pi\approx113.1\le120$, $27\cdot9\pi\approx763.4\le810$ (recomputed);
the set is compact convex (fixed finite-dimensional spaces — compactness gives existence of the average, **no constant**), Haar average $C$ is $G$-invariant, $\|C\|\le b$, $D(C)\le D$ by equivariance/linearity of $F$, $C(e,\cdot)=0$.
Diagonal: $C(D_3,D_3)\subset D_3$ by sign fixed space, permutation-equivariant by swaps; $\|z\|=\max|z_i|$ on $D_3$ (spectral values $z_i$, HOS 3.2.4); reset step 5.1 re-derived in $H_3(\mathbb O)$ as in M2-5 gives $U$, $\|U\|\le2b$ ($\lVert z-z_ie\rVert\le2\lVert z\rVert$), $\|C-dU\|_{D_3}\le4D$.
$S_3$-equivariance gives $\widetilde Ux=\alpha x+\beta({\rm tr}\,x)e/3$, $G$-equivariant by ⟨1⟩1, agreeing with $U$ on the subalgebra $D_3$ (so $d\widetilde U=dU$ there);
diagonalisation $+$ isometry gives $\|\widetilde U\|=\|U\|$ and quadratic bound $4D$ on all contractions; polarisation at $(x\pm y)/2$ gives $8D$.
Totals $\|T\|\le122b$, $\|B+dT\|\le818D<10^3$. QED via reset steps 5 ($10^4$ matrix), 6 ($5$ spin, $0$ scalar) and 7:
$k=10^4$, $\max\{4+52k,45+271k\}=2\,710\,045<10^7$ (recomputed), combined in the **maximum** norm — no sum over blocks.
Step-level acyclicity as in M2-2. No use of simplicity, separability, Schafer or GPR anywhere.

### `t3-albert-effective` — Glennie $G_8$, $\eta_1=10^{-70}$, $\delta_1=10^{-35}/8$, $\eta_*=10^{-1108}$

**Citation.** In [book.pdf](/home/tobias/Projects/almost-idempotent-positive-maps/refs/mccrimmon-taste/book.pdf) (McCrimmon, *A Taste of Jordan Algebras*, Springer 2004):
Def. B.5.2 (p. 469) defines $G_n=H_n(x,y,z)-H_n(y,x,z)$, $H_8=\{U_xU_yz,z,\{x,y\}\}-U_xU_yU_z(\{x,y\})$;
Thm. B.5.3 (p. 470) states $G_8$ vanishes in all special algebras but not on $H_3(\mathbb O)$, with $H_8$ reducing to the symmetric 8-tad $\{x,y,z,y,x,z,x,y\}$;
§B.5.2 (pp. 471–473) uses substitution $(1')$ $x=e_1-e_3$, $y=a[12]+b[13]+c[23]$, $z=1[12]+1[23]$ and gets $E_{13}G_8=2[a,b,c][13]$ (p. 473; text layer drops "$\ne$", rendered page has it).
McCrimmon's $\{x,y\}=U_{x,y}(1)=2x\bullet y$ (p. 1131 in text layer) is exactly the node's $[x,y]_+=2xy$; $U_xy=2x(xy)-x^2y$ and $\{a,b,c\}=2(a(bc)+c(ab)-b(ac))$ are the linear-Jordan forms.
I verified independently with free associative words: Jordan $U$ expands to $xyx$, triple to $abc+cba$, and $H(x,y,z)=xyzyxzxy+yxzxyzyx=H(y,x,z)$, so $G=0$ in every associative envelope — the node does not merely quote speciality, it checks it.
Coefficient sum recomputed: $U$ weight $3$, triple weight $6$, $[x,y]_+$ weight $2$ gives $H$ weight $6\cdot9\cdot2+54=162$, $G$ weight $324=2(6\cdot3^2\cdot2+3^3\cdot2)$ as claimed. Degree 8, homogeneous of multidegree $(3,3,2)$.

**Witness.** $x=e_1-e_3$, $y=(i[12]+j[13]+\ell[23])/3$, $z=(1[12]+1[23])/2$ are contractions (unit edges have norm 1 since $u^2=p_i+p_j$ is a nonzero idempotent; triangle inequality).
Unscaled $E_{13}$ entry $2((ij)\ell-i(j\ell))=4k\ell$; rescaling by $3^32^2=108$ gives $k\ell/27$.
I re-ran [albert.py](/home/tobias/Projects/almost-idempotent-positive-maps/scratch/effective-A2/albert.py) (exact `Fraction` arithmetic, output diff clean): $G$ has exactly the two entries $\pm1/27$ at $13/31$ in direction $e_7=k\ell$, and $G\circ G=(e_1+e_3)/729$, so $\|G\|=1/27$ by $\|G\|^2=\|G^2\|$.
I also verified its octonion table independently: norm-multiplicative and left-alternative on 200 random rational pairs, $e_1e_2=e_3$, $(e_3e_4)=e_7$, $e_1(e_2e_4)=-e_7$.
(McCrimmon's $E_{13}$ component alone would already give $\|G\|\ge1/108$ via $\|4L_{p_1}L_{p_3}\|\le4$, still contradicting the upper bound below; the script's full value is stronger than needed.)

**Transfer (A1)–(A5).** $|z|_\Phi=\|\Phi(z^*z)\|^{1/2}$ is a seminorm; left multiplication contractive by order ($z^*c^*cz\le\|c\|^2z^*z$).
Right bound re-derived: $Y=(I-h'^2)^{-1}$, $I\le\Phi Y\le(1+\frac43\|\Phi(h'^2)\|)I$; Kadison for the normalised positive unital $X\mapsto(\Phi Y)^{-1/2}\Phi(Y^{1/2}XY^{1/2})(\Phi Y)^{-1/2}$ at $Y^{-1/2}bY^{-1/2}$ gives $0\le\Phi(bh'^2b)\le Z_b+\frac43\|\Phi(h'^2)\|I$;
applying $\Phi$ with `n1-holes` step 1 ($\|\Phi Z_b\|\le9\eta$, $b$ a **range** contraction — hypothesis respected) and $\Phi^2\to\Phi$ at cost $\eta/4$, then rescaling, gives $|h'b|_\Phi^2\le40\eta\|h'\|^2+\frac43|h'|_\Phi^2$, hence (A2) with slack (true coefficients $\approx1.08$ and $3.2$ vs. claimed $2$ and $10$).
(A3) is `n1-holes` QED $s_\omega(h)\le12\sqrt\eta$ ($h=q_{(r+s)/2}-q_{(r-s)/2}$ up to sign) supremised over $\rho$. **No invariant-state eigenvalue enters.**
Recursion: $A_w,B_w$ hermitian contractions ($\|u\|/2\le1$ at leaves, contractivity of exact products), $B_v,B_{w'}$ are range contractions so (A2) applies;
$|E\circ E'|_\Phi\le e_v+e_{w'}$ by left multiplication in the two associative words (the two-hole term is handled, not dropped);
last term $(12\sqrt\eta$ by (A3) $+\ 2^{-k}\gamma$ by (A1), using $|{\cdot}|_\Phi\le\|\cdot\|$ on hermitians$)$;
total $e_w\le3(e_v+e_{w'})+52\sqrt\eta+\gamma\le100^k(\sqrt\eta+\gamma)$ ($6\cdot100^{k-1}+52\le100^k$ for $k\ge2$).
(A5) by homogeneity: $\sum c_wA_w=0$ in $B(H)_{sa}$, $\sum c_wB_w=2^{-k}u(G)$.
Contradiction: $|u(G)|_\Phi\ge\|\Phi u(G)\|\ge(1-4\eta)/54>1/100$ (Kadison $+$ $\|P-\Phi\|_{sa}\le4\eta$ for $\eta\le1/16$ from `n1-spectral`) vs.
$324\cdot2^8\cdot100^8\cdot2\cdot10^{-35}\approx1.66\cdot10^{-14}<10^{-12}$ (recomputed). Enormous slack: $\sqrt\eta+\gamma<2\cdot10^{-22}$ would already suffice.
**No condition on $u(1_F)$ is used**, so non-unital inclusions and summand restrictions $u=vi$, $i(x)=(x,0)$, are covered;
reverse direction $v=w^{-1}$ has error $\delta(1-\delta)^{-3}\le8\delta_1\le\gamma$ and norm bounds in $[1/2,2]$ (re-derived). Statement and $\delta_1=\gamma/8$ match `t3-no-albert` ⟨1⟩2/QED with $\gamma=10^{-35}$ now explicit; the old ultraproduct/Effros–Størmer proof is fully replaced.

**QED arithmetic.** $K=5+485R_B=19865600000005$ (recomputed);
$\min\{1/16,10^{-1105}/485,10^{-70},10^{-35}/(8\cdot485R_B),10^{-12}/K\}=10^{-1105}/485\approx2.06\cdot10^{-1108}>10^{-1108}$ (other terms $\approx6.3\cdot10^{-50}$, $5.0\cdot10^{-26}$ — exact comparisons in `thresholds.py`, re-run clean);
$485\eta\le\varepsilon_*$, $\delta=485R_B\eta\le\delta_1$, $s=\eta+\rho+\delta\le K\eta<(2000\cdot10^{65})^{-1}$ (the normalisation bound of `t3-linear-general` ⟨1⟩9, whose $K=10^{65}$ is a different constant from the local $K$ — notation collision across nodes, correctly distinguished in the proof by writing $2000\cdot10^{65}$);
$30000\cdot10^{65}s$ gives $3\cdot10^{69}(5+485R_B)\eta$ as stated; $200000^2K\eta_*<4$ gives slope $2/\sqrt{\eta_*}\ge C_{\rm loc}$ for `t3-theorem`. Interfaces with `t3-theorem` ⟨1⟩1 and `t3-linear-general` ⟨1⟩2 (identical five-term minimum) match exactly.

### Amended `t2-reset-bijective` / `t2-assembly` constants

Independently recomputed, agreeing with [constants-review.md](/home/tobias/Projects/almost-idempotent-positive-maps/audit/constants-review.md):
Albert $122=120+2$, $818=810+8$ ($9\pi\approx28.27<30$); $k=10^4$ (matrix $802/5408$, spin $5$, Albert $10^3$, scalar $0$);
$K=\max\{520004,2710045\}=2710045<10^7$; $t_B=10^{-4}/(10^7)^2=10^{-18}$; $R_B=4096\cdot10^7$; $R=\max(R_C,R_B)=10^{311}$ ($R_B\ll R_C$, so $b,D$ unchanged in value);
$\tau=\min(1/4,5\cdot10^{-321},5\cdot10^{-19})=5\cdot10^{-321}=t_C/2$ (now $t_C$-bound, still $<t_B$ as assembly ⟨2⟩1 needs).
Substitution validity: structural statement uses the **same** $P_t,L^t,F_B,D,dT$, normalisation $B(e,\cdot)=0$ and conclusion $(Te,\|T\|,\|B+dT\|)$ as reset step 1 sets up and steps ⟨1⟩9–⟨1⟩10 consume (only through $K\ge1$ and radius $10^{-4}/K^2$);
classification covers every finite-dimensional $J$ by HOS 2.9.6 via step ⟨1⟩7; deleted citations HOS 3.2.4/Schafer occur nowhere in the remaining reset text (grep-checked);
all downstream uses of $R_B$ are symbolic except the two correct numerics in `t3-theorem` ($C_{\rm loc}\approx8.91\cdot10^{11}$, $4/C_{\rm loc}^2\approx5.03\cdot10^{-24}$).
The closing remark now cites the superseded $10^{300003}$ bound to commit `2625df0` step 8 (closing constants-review nit N1), and `dag.md`/`summary` now carry the new values (closing its F1/F2). No stale $300003/600010/R_{\rm sp}$ remains in use in `nodes/`.

### Numerics run in this audit

Scratch: [scratch-muse2/](/home/tobias/Projects/almost-idempotent-positive-maps/audit/scratch-muse2/) (notes only; all scripts below are the repo's own or short inline checks described above).

- `python3 scratch/effective-A2/verify.py` — identical to saved `output.txt` (2545 rows, $C$ and $M$ as above).
- Independent anticommutator table from explicit quaternion matrices ($n=3$, $\mathbb H$): 406/406 pairs match.
- Polarisation identities (1), quadratic coefficient, full 16-term polarisation, doubled (9): max error $10^{-13}$ in a random commutative nonassociative algebra.
- `python3 scratch/t2-effective/thresholds.py` and independent exact-`Fraction` recomputation of $\varepsilon_0$, $t$, $s/\tau$, $\beta_{\rm whole}/\tau$, $\eta_*$ terms: all match.
- `python3 scratch/effective-A2/albert.py` — output diff clean; octonion table norm/alternativity on 200 random rational pairs; free-associative verification $G_8=0$ and coefficient sum $324$.
- Adams $\rho(n)$ enumeration for $n<65$; reset/N3 constant arithmetic ($2710045$, $19865600000005$, $1.66\cdot10^{-14}$).

I did not regenerate the certificates with `search.cpp` (the part-2 reviewer did, byte-identical): soundness of ⟨1⟩7 needs only the replay, which I re-ran and whose table I independently rebuilt for one presentation.
No files outside this report and `audit/scratch-muse2/` were modified; the two `M` scripts in `git status` predate this audit (see M2-6).
