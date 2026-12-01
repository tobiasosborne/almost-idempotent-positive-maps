# Review of t3-linear-general — round 1
Verdict: ACCEPT

Proof reviewed: `explore/linear-complex-B.md` (markdown, as of commit 34242d7). Claims checked
against the dag row: (1) positive unital legs for every finite sum of scalar, spin, real, complex
and quaternionic matrix blocks, with all three factorization errors at most
`3·10^69 s`, `s = η+ρ+δ`, uniformly in ranks, number of blocks and `dim H`, hence
`3·10^69(5+485R_B)η` on the small-defect interval of `t3-theorem`; (2) for every positive
unital `Φ`, every model `J` and every positive unital pair, the larger composition error is at
least `‖Φ²−Φ‖/8`. Both claims hold as stated. I found no mathematical gap. Everything below is
presentation.

## Gaps
None.

## Nits
1. **Statement block (do this when transcribing to `nodes/t3-linear-general.tex`).** The draft
   has no formal statement. Write one with the hypotheses of `t3-repair-sums` (positive unital
   `Φ`, `η<1/4`; `J` a finite sum of `H_r(F)`, spin and scalar blocks; `v` a unital
   `δ`-isomorphism), the conclusion `≤ 30000K s` with `K=10^65` for all `s`, and the corollary.
   Copy the corollary from `t3-theorem-linear` ⟨1⟩1–⟨1⟩3 (same `η_*`,
   `δ=485R_Bη`, `s≤(5+485R_B)η`), replacing `C'` by `3·10^69(5+485R_B)` and dropping
   the block-shape hypothesis. Keep the conditional status on N2 exactly as `t3-theorem` states
   it. The dag row should also list as dependencies `n1-weighted-kadison` (used in ⟨2⟩1),
   `t3-product-free` (product error), `n1-spectral`, and `t3-no-albert` (through the special
   realization in ⟨1⟩5).
2. ⟨1⟩3⟨2⟩1: the headline says `b_s(c∘z) ≤ 14`, but the proof gives 11. Either is fine, since
   ⟨2⟩4 uses 14.
3. ⟨1⟩5⟨2⟩1: the cost drops the factor `1/2` from replacing `w` by `[w]/2`, and the true total
   is about `3.2·10^61 s`. This is conservative and harmless.
4. ⟨1⟩9 (complex/quaternionic blocks of rank ≤ 2): the cited step `t3-repair-sums` ⟨1⟩3⟨2⟩1
   states its cost as `√s/2`. The linear bound actually used is `‖(rδ/2)τ(x)I‖ ≤ rδ/2 ≤ δ`
   for `r ≤ 2`, so state that. Alternatively, note that `H_2(ℂ)` and `H_2(ℍ)` are spin factors.
5. ⟨1⟩2 is not used anywhere. Its last two sentences ("arbitrary unital positive decorations
   `x ↦ x⊕N(x)` … outside the CP class") are asserted without proof. Delete ⟨1⟩2 from the node
   or move it to an informal remark. Its displayed estimates are correct: I checked
   `Φ²−ΦEΦ=(Φ−E)(I−E)(Φ−E)` and `B(Φ²−Φ)G=BLG+BL²G`.
6. ⟨1⟩9⟨2⟩2: the phrase "(or through ℝ when the model is free)" is unclear. Scalar-state legs
   `x↦f(x)I`, `X↦λ(X)1_J` work for the supplied `J`, so say only that.
7. ⟨1⟩4 is the classical reversibility of the free special Jordan algebra on three generators
   (Cohn; I recall this from memory and did not check a source, so do not cite it without
   reading one). The proof given is self-contained and needs no citation. It is worth one
   sentence that the statement fails for four letters: `abcd+dcba` is not a Jordan polynomial,
   and the pigeonhole step in ⟨2⟩2 is exactly where four distinct letters break it. This
   explains why the construction must use exactly the three letters `b, A, y`, and why a
   fourth independent letter (a second `b`, a second rectangular input) would not be allowed.
8. Lamport form: add an explicit QED step. In ⟨1⟩7 write out `e=(e_{a_1}+e_{a_2}+e_{a_3})/√3`
   and the one-line check `V_{j+1}^*e=1/√3`, hence `Le=uh`.
9. ⟨1⟩1 / Conclusion: "matching order" should read "the linear rate is optimal up to universal
   constants". The constants differ by a factor of about `10^70`. Also say that the lower bound
   needs no smallness, no spectral projection and no Jordan structure on `J`, only that
   `Δ`, `Υ`, `Φ` are contractive on hermitian inputs.
10. The uniformity statement should also name `dim H`, not only the ranks and the number of
    blocks.

## Checked
**Lower bound ⟨1⟩1 (complete).** `F=ΔΥ`. `F²−F=Δ(ΥΔ−I)Υ` gives `≤t`.
`Φ²−F²=Φ(Φ−F)+(Φ−F)F` gives `≤2t`. Together with `‖F−Φ‖_sa≤t`, this gives
`‖Φ²−Φ‖_sa≤4t`. `Φ²−Φ` preserves hermiticity, so the full norm is at most twice the hermitian
norm (split `X=A+iB`). Hence `η≤8t` for every `Φ`, every `J` and every positive unital pair. The
example `Φ=(1−a)I+aE` gives `Φ²−Φ=−a(1−a)(I−E)` (verified).

**Section 2, transfer of Jordan monomials.**
- `n` is the supremum of the Hilbert seminorms `(λΦ(z²))^{1/2}`.
- ⟨2⟩1:
  - The weighted Kadison bound (hypothesis `η≤1/16` holds since `s≤10^{-12}`) gives `≤8s`.
  - `Y=(I−z²/2)^{-1}` satisfies `I≤Y≤I+z²` because `(1−t/2)^{-1}≤1+t` on `[0,1]`.
  - `Ψ=U_{(ΦY)^{-1/2}}Φ U_{Y^{1/2}}` is positive and unital, and Kadison at
    `Y^{-1/2}cY^{-1/2}` gives `Φ(cY^{-1}c) ≥ Φc(ΦY)^{-1}Φc ≥ (Φc)²−s`.
  - `cY^{-1}c=c²−cz²c/2`, and `Φ²(cz²c)≤6s` leads to `Φ(cz²c)≤7s`.
  - `(X+X^*)²≤2(XX^*+X^*X)` gives `n(c∘z)≤2√s`.
- ⟨2⟩2: Cauchy–Schwarz for `λΦ(z∘w)`.
- ⟨2⟩3: `N(h)≤2(√2s+3ρ)` from `t3-repair-sums` ⟨1⟩2⟨2⟩1, which gives `b_s(h)≤15`, then 60+3≤70.
- ⟨2⟩4: the coefficients 71, 28, 28, 3 come from expanding
  `X∘Y−v(a∘b)=[v(a)∘v(b)−v(a∘b)]+v(a)∘y+x∘v(b)+x∘y`, using `‖v(a)‖≤2‖a‖` and homogeneity of
  the seminorm `b_s`. Final read-out: `s·b_s+2ρ‖a‖≤3sM`.
- Every ambient expression is hermitian, and `Φ` is applied only once, at the end.

**Section 3, three-letter words.**
- Hand check of the length-3 identity `atb+bta=2((a∘t)∘b+(b∘t)∘a−(a∘b)∘t)`, of the rotation
  identity `[au]+[ua]=2a∘[u]` and of the endpoint exchange `[aub]+[bua]=a[u]b+b[u]a`.
- An adjacent swap at position `p` is `p` rotations, one exchange and `p` inverse rotations,
  sign `(−1)^{2p+1}=−1`. A transposition of two equal letters is an odd number of adjacent swaps.
- Count `(2k−1)(2k+1)≤483` for `k≤11`. Bound `483·6/2·4000^{k−1}<4000^k`.
- **Numerics:** I implemented exactly this reduction in the free associative algebra.
  - The identity `[w]=` (computed Jordan polynomial) holds for **all** `3^k` words with
    `k≤7`, for the longest sandwich words (`bbAbbybbAbb`, length 11), and for random words of
    lengths 8–11.
  - The coefficient sums are far below `4000^k`. The maximum is `1.4·10^{11}` at `k=11`, against
    `4.2·10^{39}`.
- ⟨1⟩5:
  - `p_j` are the Lagrange projections at `−1,0,1`.
  - `Z^*yZ` and `ZyZ^*` are reversal-symmetric with word coefficient sum 25 and length ≤ 11.
  - The identity is a free-algebra identity, so it holds in `B(H)` and in the associative
    realization of the special `J`, including `M_r(ℍ)` in its complex realization.
  - The result lies in `J` because it is a Jordan polynomial.
  - `‖p_j(v(b))‖≤5` and `‖Ẑ‖≤150‖A‖`.
- ⟨1⟩6:
  - `P_jL^*P_{j+1}=0` because the reversed edges of a directed 3-cycle are not edges.
  - Hence `Z(b,A(C))=L`, `LV=C` and `‖L‖≤√3‖C‖`.
  - Numerically `Z_0=L` and `LV=C` hold to machine precision for `r=4,6` (uneven parts),
    complex and quaternionic.

**Decoder ⟨1⟩7.**
- The quadratic form is real; it is invariant under the unit group `{±1,±i}` or
  `{±1,±i,±j,±k}`, whose real span is all right scalars. So its representing operator is right
  `F`-linear and symmetric, hence a hermitian `F`-matrix. Numerically the commutator with right
  multiplication by `i, j, k` is `≤2·10^{-16}`.
- Positive and linear in `X`, with `‖W_i‖≤270000` independent of `r`.
- Model read-out: `fT v(Z_0^*yZ_0) = (uh)^*y_i(uh) = u^*y_iu`.
- Cost `12Ks+12s`, then `T_i=W_iΦ` gives `≤‖W_i‖ρ+(12K+12)s(1+2s)≤100Ks`.
- The decoder has the form `L∘Φ`, and `‖ΔΥ−Φ‖_sa` is controlled through
  `(Δ−v)Υ+v(Υ−T)+(P−Φ)`, with `‖W_i(Φ−P)‖≤‖W_i‖ρ`.
- No averaging over anchors, so no `1/r` loss. This is the obstruction recorded in
  `t3-repair-sums`, remark "complementary-corner decoder", and it is avoided.

**Encoder ⟨1⟩8.**
- The middle factor is positive.
- `O` has column covariance `I_{dr}/(dr)` and zero cross-covariance (independent mean-zero
  phases). So `𝔼_O` of a quadratic form in `C=x^{1/2}O` is real linear in `x`, and positivity
  passes from the effects to the cone.
- `LqL^*=CC^*` and `𝔼OO^*=αI`, with `α=⌊r/3⌋/r≥1/5`.
- Each sample's error is bounded with `‖C‖≤1` for the whole `C`, so there is no factor `m`.
- **Numerics:** the covariance formula agrees with exact enumeration of all permutations and
  phases in (4) to `2·10^{-15}` (`H_6(ℂ)`, `H_6(ℍ)`, `H_4(ℂ)`).
- The recipe differs from both recipes ruled out in `t3-repair-sums` ⟨1⟩8. It is not the
  complementary-corner rectangle `p x^{1/2}Oq`, and not scalar-state mixing. It recovers all
  of `x`, not `pxp`.

**Assembly ⟨1⟩9.**
- `Σ_iΦ(E_i²)≤4I`, 800Ks+680s, normalization `≤3b`.
- `‖Δ−v‖≤4000Ks`, `‖Υ−T‖≤400Ks`.
- `‖ΥΔ−I‖≤4000Ks+400Ks(1+δ)`, `‖ΔΥ−Φ‖_sa≤4800Ks+ρ`, product error `≤3·4401Ks`.
- Scalar legs when `s>(2000K)^{-1}`, because then `2<4000Ks`.
- Final bound `30000K s`. With N2, `s=η+ρ+δ≤(1+4+485R_B)η`.
- The small-rank, real, spin and scalar inputs are linear by `t3-repair-sums` ⟨1⟩3, ⟨1⟩5, ⟨1⟩9.
- That file changed on disk during this review. The diff is wording and dependency-list
  changes, and the steps used here are unchanged in substance.

**End-to-end numerics.**
- Setup: `Φ=E∘((1−a)id+aΨ)∘E` with `Ψ=Ad_W∘transpose` (positive, not CP), `E` the projection
  onto `H_r(F)`. `v=(1+h)id−h·Ad_U` with `U` random unitary (quaternionic unitary for ℍ),
  `δ=4h(1+h)+2h`, `s=4a+δ`.
- Encoder and decoder built exactly as in (3), (4), then normalized at the units.
- The three errors, on random symmetries and the unit, divided by `s`:

| Case | `‖ΥΔ−I‖/s` | `‖ΔΥ−Φ‖/s` | product/s |
|---|---|---|---|
| ℂ, `r=3,6,9,12` | 1.3–1.6 | 1.2–1.3 | 2.0–2.2 |
| ℍ, `r=3,6,9` | 1.3–1.4 | 0.84–0.96 | 2.1–2.4 |

- For `r=6` and `a=h=10^{-2},…,10^{-5}` the ratios stay constant across four decades
  (a square-root rate would grow by `√10` per decade). This holds for both ℂ and ℍ.
- Images of random positive inputs under `Δ` and `Υ` are positive.
- Unnormalized encoder and decoder with `Φ=E` (so `η=ρ=0`):

| Family | Ranks | encoder err/δ | decoder err/δ |
|---|---|---|---|
| random `Ad_U`, ℂ | 3–15 | 3.2–3.4 | 1.6–1.9 |
| transpose, ℂ | 3–15 | 1.84 | 0.67 |
| random `Ad_U`, ℍ | 3–12 | 2.7–3.2 | 1.2–1.8 |
| obstruction family `v=(1+h)id−h·Ad_S`, `h=r^{-2}`, ℂ | 3–36 | 1.75–2.8 | 0.58–0.69 (`r≤18`) |
| same obstruction family, ℍ | 3–12 | 1.77–2.8 | 0.58–0.66 |

- The obstruction family is the one in `t3-repair-sums` ⟨1⟩8. On it the absolute encoder
  error `≈14/r²` drops below the old recipe's floor `1/(2r)` from `r=30` on.
- At `δ=0` both legs reproduce `v` and `T` to machine precision.
- Numerics cover the `δ`-direction with nontrivial `v` and a non-idempotent, non-CP `Φ`
  (`η,ρ>0`). The `η`-direction transfer lemma (Section 2) is checked by hand only.
- The scripts were in the session scratchpad and are not saved in the repo.

## Note (orchestrator, after promotion)
This review read a markdown draft in explore/. The promoted node file (nodes/t3-linear-general.tex) was read in full by the extended end-to-end audit (audit/fable2.md or audit/muse2.md, verdict SOUND); no second review round is needed.
