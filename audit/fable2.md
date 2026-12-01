Verdict: SOUND

Auditor: `fable2` (Claude Fable 5.2). Date: 2026-12-01. Assigned part: `t3-linear-general` (proof read in
full, every estimate re-derived by hand), `t3-theorem-linear` (proof read in full), their interfaces with
`t2-assembly`, `t2-effective` (statement), `t3-albert-effective` (statement), `n1-jordan` and
`t3-signed-legs`, and the constants in the summary's "Main results at a glance".

I found no wrong step, no hidden dependence on the rank, the number of blocks or `dim H`, and no
interface mismatch. Cohn's Theorem 4.2 exists in `refs/cohn-1954/paper.pdf` (printed p. 259), is quoted
verbatim, and is applied exactly as stated: to reversal-invariant elements of the free associative
algebra over ℝ on three generators. All findings are documentation nits. There is no FATAL, GAP or
MISMATCH finding, so there are no per-finding paragraphs of those classes.

This verdict covers the assigned part only. The linear theorem also rests on `t3-repair-sums` steps
⟨1⟩1–⟨1⟩3, ⟨1⟩5, ⟨1⟩6 and ⟨1⟩9 (for small ranks, real blocks, spin factors and the assembly over blocks),
on `n1-weighted-kadison`, and on N2. I re-derived the pieces of `t3-repair-sums` that the new proof
quotes with numbers (⟨1⟩2⟨2⟩1, ⟨1⟩4⟨2⟩1, ⟨1⟩6) and relied on the earlier audit (`audit/fable.md`) for
⟨1⟩5 and ⟨1⟩9. `t2-effective` and `t3-albert-effective` were read at statement level only, as assigned;
the two explicit thresholds therefore remain "reviewed once, not audited".

## Findings

| ID | Class | Node and step | Finding | How checked |
|---|---|---|---|---|
| F1 | NIT | `dag.md` rows 49 and 61; `summary.tex` "How sure we are" | "Two independent linear proofs" overstates the independence. `t3-linear-general-alt` (`nodes/t3-repair-linear-complex-C.tex`) uses the same construction as `t3-linear-general`: the same polynomial `Σ_j f_j(S) A f_{j+1}(S)` on a directed three-cycle, the same encoder and decoder formulas, the same transfer mechanism (state-weighted Kadison plus Kadison for the map `X ↦ (ΦY)^{-1/2}Φ(Y^{1/2}XY^{1/2})(ΦY)^{-1/2}`), the same theorem of Cohn, and the same prover. It differs only in the bookkeeping of the transfer induction and in how the coefficients of the Jordan expression are bounded (Cramer's rule, giving `2^(10^8)`, instead of an explicit rewriting). It is a second write-up with a second review, not a second route. A flaw in the shared mechanism would hit both. I checked that mechanism by hand and numerically and found it correct, so the result stands; the wording should say "one construction, written up and reviewed twice". | Read both nodes side by side. |
| F2 | NIT | `reviews/t3-linear-general.md` (process) | The accepting review read `explore/linear-complex-B.md`, not `nodes/t3-linear-general.tex`. The node is a later transcription with changes: a statement block, the Cohn citation, the unused perturbation test removed, constants 14→11, 28→22, 25→25/2. The reviewer's numerical scripts were not saved. I read the `.tex` line by line; every changed constant is correct, and my scripts are saved in `audit/scratch-fable2/`. | Compared the two files; re-derived. |
| F3 | NIT | `t3-linear-general` statement; `t3-theorem-linear` statement; `t3-theorem`, `t2-assembly`, `t3-no-albert` | These statements still call the thresholds "non-effective" or "non-explicit" and define `η_*` as a five-term minimum. The explicit values (`ε_*=10^-1105`, `η_1=10^-70`, `δ_1=10^-35/8`, `η_*=10^-1108`) live only in `t2-effective` and `t3-albert-effective` ("one may take"). The logic is sound and I checked the arithmetic (below), but a reader of `t3-linear-general` alone does not find the number the summary quotes. | Recomputed the minimum. |
| F4 | NIT | `t3-linear-general` header and `dag.md` row 60 | Dependency lists do not match the proof. The header lists `t3-repair-matrix` and `t3-theorem-linear`, which the proof does not use. The dag row omits `n1-weighted-kadison`, `n1-spectral`, `t3-no-albert` and `t3-signed-legs`, which it does use. Also `t3-albert-effective` lists `t3-linear-general` as a dependency while `t3-linear-general` depends on `t3-no-albert`, whose constants `t3-albert-effective` makes explicit. This is not circular: steps ⟨1⟩1–⟨1⟩3 of `t3-albert-effective` (the Albert exclusion) do not use `t3-linear-general`; only its final corollary sentence does. Say so in the node. | Traced every citation in the proof. |
| F5 | NIT | `summary.tex`, "Main results at a glance", N3 | (i) `‖ΔΥ−Φ‖` is the norm on hermitian inputs; `Δ`, `Υ` are defined on hermitian matrices only. Say "on hermitian matrices". (ii) "This is optimal" refers to the power of `η`; the upper and lower constants differ by a factor of about `5·10^83`. Say "the rate is optimal". (iii) The glance paragraph does not say that `J` has no exceptional summand, which the node proves. | Read against the node statement. |
| F6 | NIT | `t3-linear-general` statement (a), general form | The hypothesis is `η<1/4`, while `n1-weighted-kadison`, `n1-spectral` and `t3-signed-legs` are stated for `η≤1/16`. Harmless: the construction is used only for `s≤(2000K)^{-1}=5·10^-69`, where `η≤s`; for larger `s` the proof takes scalar-state legs. One clause would make this visible. | Followed the case split in ⟨1⟩9⟨2⟩2. |
| F7 | NIT | `t3-linear-general` ⟨1⟩9 | The small-rank steps `t3-repair-sums` ⟨1⟩3⟨2⟩1 and ⟨1⟩5 are stated there under `r√s<1`. For `r≤2` and `s≤10^-12` this holds; say it. The same steps cover `H_2(ℂ)` and `H_2(ℍ)` at linear cost `rδ/2≤δ` (encoder) and `1000rs≤2000s` (decoder), as the node claims. | Re-derived both costs. |
| F8 | NIT | `t3-linear-general` ⟨1⟩4⟨2⟩2 and ⟨1⟩5⟨2⟩1 | Loose constants, all on the safe side. Two positions are interchanged by at most `2k−3` adjacent swaps, not `2k−1`. Running the node's own procedure without using any cancellation gives coefficient sums at most `1.9·10^8` on the length-11 sandwich words, against the bound `4000^11≈4·10^39`; with that, `K` could be about `10^30` instead of `10^65` (optional). | `audit/scratch-fable2/words.py`. |
| F9 | NIT | `t3-theorem-linear` | Superseded by `t3-linear-general` and correctly labelled a partial result. "Let `J` be a model given by N2" reads as if N2 returned a canonical model; it is a hypothesis on the shape of some N2 model. The proof is correct under that reading. | Read in full; compared with `t3-repair-sums` and `t3-repair-comm` statements. |

## What I checked most carefully and found correct

**`t3-linear-general`, lower bound ⟨1⟩1.** With `F=ΔΥ` and `t=max{e_H,e_J}`: `F²−F=Δ(ΥΔ−I)Υ` gives `t`,
`Φ²−F²=Φ(Φ−F)+(Φ−F)F` gives `2t`, `F−Φ` gives `t`; so `‖Φ²−Φ‖_sa≤4t`, and splitting `X=A+iB` gives
`8t` in the full norm. Uses only that positive unital maps are contractions for the order-unit norms.
No smallness, no spectral idempotent, no structure of `J`.

**Threshold and reduction to the model ⟨1⟩2.** `s=η+ρ+δ≤(1+4+485R_B)η`. The interface with N1 and N2
is the one already audited for `t3-theorem`: `n1-jordan` gives an ordered `485η`-algebra for
`η≤1/16`; `t2-class-unit` ⟨1⟩1 puts it in the norm-only class with the same defect and exact unit of
norm one; `t2-assembly` returns a unital bijection `v:J→R` with error `R_B·485η`; `t3-no-albert`
removes the Albert summand; `t3-signed-legs` gives `Tv=I`, `vT=P`.

**Transfer of Jordan monomials ⟨1⟩3 (the analytic core).**
- ⟨2⟩1. `‖Φ(c∘z)‖≤s+3√(ηs)+4η≤8s` from `n1-weighted-kadison` with `ω=λΦ`, `ω(z²)≤s`.
  `Y=(I−z²/2)^{-1}` satisfies `I≤Y≤I+z²` since `(1+t)(1−t/2)≥1` on `[0,1]`; `ΦY≤(1+s)I`. Kadison for
  the positive unital map `X↦(ΦY)^{-1/2}Φ(Y^{1/2}XY^{1/2})(ΦY)^{-1/2}` at `Y^{-1/2}cY^{-1/2}` gives
  `Φ(cY^{-1}c)≥Φc(ΦY)^{-1}Φc≥(Φc)²−s`. Hence `Φ(cz²c)≤2(G(c)+s)`, `‖ΦG(c)‖≤η+2ρ`,
  `‖Φ(cz²c)‖≤6s+η≤7s`. `(c∘z)²≤(cz²c+zc²z)/2` from `(a−a*)(a−a*)*≥0` with `a=cz`. Total `1+8+2=11`.
- ⟨2⟩2. State Cauchy–Schwarz and the same square inequality: `1+1+1=3`.
- ⟨2⟩3. `‖h‖≤3`, `‖Φh‖=‖(Φ−P)h‖≤3ρ`, `n(h)≤2(√(2s)+3ρ)` (re-derived from `G²≤G` and
  polarisation); `4·15+3≤70`.
- ⟨2⟩4. Expansion of `X∘Y−v(a∘b)` into four terms with coefficients `71, 22, 22, 3`, all at most
  `71`, so `M(a∘b,X∘Y)≤100M(a,X)M(b,Y)`; induction over the tree gives `100^(k−1)`; read-out
  `‖ΦX−v(a)‖≤s·b_s+2ρ‖a‖≤3sM`.
- Nothing here depends on `J` beyond `‖v‖≤2` and the product defect `δ`; no block or rank enters.

**Three-letter words ⟨1⟩4 and Cohn's theorem.**
- Citation. `refs/cohn-1954/paper.pdf`, §2–§4. `A_0` is the free associative algebra on the generators
  over a field of characteristic not two (no unit); `J_0` is the Jordan subalgebra generated by the
  generators; "reversible" means fixed by the involution that reverses words and fixes letters (§3).
  Theorem 4.2, p. 259: "If the number of free generators is less than four then every reversible
  element is in J_0." The node quotes this verbatim and applies it to `[w]=w+w^*` for words in three
  letters, over ℝ. It then evaluates the resulting free-algebra identity in two associative algebras:
  `B(H)` and an associative envelope of the special model `J`. Nothing stronger is used. In
  particular the polynomials `p_j(b)` are expanded into powers of the single letter `b`, so the
  letters are exactly `b, A, y`; every word contains `A` twice and `y` once, so there is no constant
  term and the missing unit of `A_0` does not matter. Scholium 4.3 (pp. 259–260) is quoted correctly.
- The explicit calculation ⟨2⟩1–⟨2⟩2 is self-contained and correct: the length-three identity, the
  rotation `[au]+[ua]=2a∘[u]`, the endpoint exchange `[aub]+[bua]=a[u]b+b[u]a`, the sign of an adjacent
  swap (`2p+1` moves), and the pigeonhole step. So the coefficient bound `4000^k` does not rest on the
  citation, and homogeneity (length-`k` monomials) is built in.
- Exact computation (`audit/scratch-fable2/words.py`): I implemented the procedure with Jordan
  operations only, modulo the prime 998244353 on random symmetric `8×8` matrices, and compared with
  `w+w^*` computed associatively. Result: no failure for all `3^k` words, `k≤8`, and for all 81 words
  occurring in `Z^*yZ` and `ZyZ^*` (lengths 3 to 11). Largest number of moves 111 (bound 483).

**Sandwich transfer ⟨1⟩5.** `Z^*yZ` and `ZyZ^*` are reversal-invariant, of length at most 11, with word
coefficient sum `5²=25`. Cost `(25/2)·4000^11·3·100^10 s≈1.6·10^61 s<10^65 s`. `‖p_j(v(b))‖≤3` (the node
uses 5), `‖Ẑ‖≤150‖A‖`.

**Three-cycle ⟨1⟩6.** `p_j(b)=P_j` inside the block and `p_2(b)=1` on the other summands, but every term
of `Z_0` contains `A`, which vanishes there. `L` has blocks `(1,2),(2,3),(3,1)`, `L^*` has
`(2,1),(3,2),(1,3)`, so `Z(b,L+L^*)=L`. `‖L‖≤√3‖C‖`, `LV=C`. With two parts instead of three the
reversed edge would be kept; three is the minimum.

**Decoder ⟨1⟩7 (positivity, unitality, uniformity).** The form (3) is a real quadratic form in `u`,
positive for `X≥0`, invariant under the unit group, so it is a hermitian `F`-matrix; `‖W_i‖≤150²·12`.
For a contraction `y` of the whole model (all blocks): cost `12Ks` from (2), `12s` for `σ→fT`, and
`f(L^*y_iL)=(uh)^*y_i(uh)=u^*y_iu`. `T_i=W_iΦ` is positive; `‖T_i−π_iT‖≤‖W_i‖ρ+(12K+12)s(1+2s)`.
There is one anchor vector and no average over anchors, so no `1/r` term (the obstruction recorded in
`t3-repair-sums`, last remark, is avoided because `Le=uh` recovers the whole column).

**Encoder ⟨1⟩8.** Middle factor `v_i(q)+(δ/2)I≥0` from `‖v(2q−1)‖≤1+δ`. Column covariance
`x_ℝ/(dr)`, zero cross-covariance, so the average is real linear in `x` and positive on the cone.
`LqL^*=CC^*`, `𝔼OO^*=αI`, `α=⌊r/3⌋/r≥1/5` (minimum at `r=5`). Error on effects
`5(12K+135000)s`, on contractions twice that, below `200Ks`. The bound is per sample with `‖C‖≤1`, so
neither `m` nor `r` enters.

**Assembly ⟨1⟩9.** `Σ_iΦ(E_i²)=𝔼Φ(v(Σε_ie_i)²)≤4I`, so replacing `D_i` by `v_i` costs `800Ks` in order
with no sum over blocks bounded by the triangle inequality. The two-sign average gives `680s`. Decoder
by the maximum norm. Normalisation `≤3b`: `‖Δ−v‖≤4000Ks`, `‖Υ−T‖≤400Ks`. `e_J≤4800Ks`,
`e_H≤4800Ks+ρ`, `e_∘≤3e_J` by `t3-product-free`; all below `30000Ks`. `Υ=LΦ` with
`L=U_{g^{-1/2}}W` positive unital, `g=W(I)`. Case split: `s=0` (exact legs, `Φ=P`), `0<s≤(2000K)^{-1}`
(construction), larger `s` (scalar-state legs, error `2≤4000Ks`).

**Quaternionic case.** The model computations take place in `M_r(ℍ)`, an associative real
`*`-algebra; the free-algebra identity over ℝ applies. The unit group `{±1,±i,±j,±k}` spans ℍ, so
the averaged form (3) is right-ℍ-linear. `f(y)=e^*y_ie` is real for hermitian `y`, and
`h̄(u^*y_iu)h=u^*y_iu`. Column covariance `I_{4r}/(4r)`. Checked numerically (below).

**`t3-theorem-linear`.** Threshold, `δ=485R_Bη`, `s≤Kη≤10^-12`; the bound `11000000s` is the last
sentence of the statement of `t3-repair-sums`; the commutative case is the statement of
`t3-repair-comm` (`84(η+δ)`, any `η<1/4`). Correct.

**Constants in the summary's "Main results at a glance".**
- N1: `485η` for `η≤1/16`, `P` within `4η`: statements of `n1-jordan`, `n1-spectral`.
- N2: `ε_*=10^-1105`, `C=4096·10^7`: statement of `t2-effective`.
- N3: `η_*=min{1/16, 10^-1105/485, 10^-70, 10^-35/(8·485R_B), 10^-12/K}` with `K=5+485R_B=19865600000005`.
  The second term is `2.06·10^-1108`, the fourth `6.3·10^-50`, the fifth `5.0·10^-26`; so
  `η_*=10^-1105/485>10^-1108`. At `η≤10^-1108`: `s≤Kη<2·10^-1095<(2000·10^65)^{-1}`, so the
  construction (not the scalar fallback) applies, and the bound is `30000·10^65·Kη=3·10^69·Kη`,
  `3·10^69·K=5.96·10^82`. Lower bound `η/8`: ⟨1⟩1. All four displayed numbers follow from the nodes.

## Numerical experiments (scripts in `audit/scratch-fable2/`)

1. `words.py` — exact check of ⟨1⟩4, described above.
2. `e2e.py`, `sweep.py` — end-to-end test of formulas (3) and (4). Ambient space a direct sum of
   `ℂ^{2r_i}`; `E_0` an exact positive unital projection onto `J=⊕H_{r_i}(F_i)` (partial trace for
   complex blocks; `X↦(X+𝒥X^T𝒥^*)/2` for quaternionic blocks, which is positive but not completely
   positive); `Φ=(1−a)E_0+aΨ` with `Ψ` half transpose-conjugation, half measure-and-prepare;
   `P` the spectral idempotent (matrix sign function); `v=P∘((1+h)id−h·Ad_S)|_J`, which is not
   positive (`v(q)` has a negative eigenvalue of order `h`); `T=v^{-1}P`. Encoder and decoder built
   literally from (3), (4), assembled with the `E_i` sandwiches and normalised. Norms are lower bounds
   from an alternating local maximisation over symmetries; `δ` is three times a sampled lower bound.
   Results, all divided by `s=η+ρ+δ`:

   | Family | `‖D_i−v_i‖` | `‖T_i−π_iT‖` | `e_J` | `e_H` | product |
   |---|---|---|---|---|---|
   | `H_r(ℂ)`, `r=3,4,5,6,7,9,12`, `a=h=10^-3` | 1.21–1.43 | 0.31–0.38 | 1.75–1.92 | 1.60–1.81 | 2.03–2.45 |
   | `H_r(ℍ)`, `r=3,4,5,6,8`, `a=h=10^-3` | 1.36–1.41 | 0.34–0.40 | 1.88–1.94 | 1.72–1.80 | 2.11–2.24 |
   | `H_6(ℂ)`, `a=h=10^-2,…,10^-5` | 1.21–1.35 | 0.32–0.36 | 1.64–1.87 | 1.50–1.73 | 1.89–2.26 |
   | `H_5(ℍ)`, `a=h=10^-2,…,10^-5` | 1.37–1.43 | 0.35–0.41 | 1.71–1.91 | 1.57–1.76 | 1.85–2.16 |
   | `H_3(ℂ)⊕H_3(ℍ)`; `H_4(ℂ)⊕H_3(ℂ)⊕H_3(ℍ)`; `H_4(ℍ)⊕H_3(ℍ)`; `H_3(ℂ)^{⊕4}` | 1.27–1.32 | 0.26–0.33 | 1.67–1.76 | 1.58–1.63 | 2.11–2.36 |

   The ratios do not grow with the rank or the number of blocks and are constant over four decades
   of the defect (a square-root rate would grow by `√10` per decade). In every run `Δ` and `Υ` are
   unital to `10^-14` and map 300 random minimal projections to positive matrices, and the larger
   composition error is 10 to 16 times `‖Φ²−Φ‖`, consistent with the lower bound `1/8`. On the family
   used against the earlier recipes in `t3-repair-sums` ⟨1⟩8 (`Φ=E_0`, `h=r^-2`), for
   `r=4,6,8,12` the encoder error is 1.7 to 2.3 times the estimated `δ` (about `14h`) and the decoder
   error 0.45 to 0.57 times it, with no growth in `r`; the earlier recipes have error at least
   `1/(2r)`, that is `r/16` times `δ=8h`. At these small ranks the absolute errors are still
   comparable, so this test shows the scaling in `δ`, not a separation.
3. `transfer.py` — the transfer estimate (1) on random Jordan monomials of length 2 to 11 in three
   letters, with `η,ρ,δ>0`: largest observed `‖Φ(m(v(a)))−v(m(a))‖/s` is 0.92 (node bound
   `3·100^(k−1)`). The seminorm steps ⟨2⟩1–⟨2⟩3 on "hole" elements: ratios at most 1.00, 0.013 and
   0.29 against the bounds 11, 3 and 70.

The numerics test the formulas and the scaling on small ranks (`r≤12`); they do not replace the proof
of uniformity, which I checked by hand.

## Coverage limits

- `t2-effective` and `t3-albert-effective`: statements only, as assigned. I checked that their stated
  values are what the summary quotes and that they are used under their stated hypotheses, not that
  they are proved.
- `t3-repair-sums` ⟨1⟩5 (trace decoder for spin and small-rank blocks) and ⟨1⟩9 (real matrix blocks)
  are used at the linear rate by ⟨1⟩9 of `t3-linear-general`. I did not re-audit them; `audit/fable.md`
  did and found them correct.
- The second write-up `t3-repair-linear-complex-C` was read for comparison, not audited.
