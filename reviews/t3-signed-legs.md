# Review of t3-signed-legs — round 1
Verdict: FIX NEEDED

## Gaps
1. **η-range exceeds the cited lemma (statement; steps ⟨1⟩2 and QED).** The statement assumes
   `0 ≤ η < 1/4` and step ⟨1⟩2 gets `‖P−Φ‖_sa ≤ r_η` from "the spectral idempotent estimate", i.e.
   `n1-spectral`. But the statement of `n1-spectral` assumes `η ≤ η₀ = 1/16`. So for
   `1/16 < η < 1/4` the bound `‖D₀U₀−Φ‖_sa ≤ r_η`, the bound on `‖U₀‖`, and the QED remark
   "`r_η ≤ 6η` for `η ≤ 1/8`" all rest on a result that no node states in that range. The
   dictionary entry for `P` does state the bound for `η < 1/4`, but the dictionary is not a proof, and
   Kitaev's Prop. 3.1 (`refs/kitaev-2405.02434`, `\label{prop_P}`) gives only `‖2P−I‖·O(δ)` in a
   general Banach algebra, with no explicit constant and no restriction to hermitian inputs. The claim
   is true: the first inequality in step ⟨1⟩2 of `n1-spectral` uses only `‖D‖ ≤ 4η < 1` and
   `‖X‖_sa ≤ 3`, and its steps ⟨1⟩1 and ⟨1⟩3 also need only `η < 1/4`. As written, though, the
   justification does not cover the stated range. **Fix (either):** (a) restrict the statement to
   `η ≤ 1/16`, so that `r_η ≤ 4η` comes directly from the statement of `n1-spectral`, and drop or
   adjust the `η ≤ 1/8` remark; or (b) have `n1-spectral`'s statement extended (by its prover and
   reviewer) to say that `P²=P`, `P1=1`, `P(B(H)_sa) ⊆ B(H)_sa` and
   `‖P−Φ‖_sa ≤ (3/2)((1−4η)^{-1/2}−1)` hold for all `η < 1/4`, with the other constants for
   `η ≤ 1/16`, and cite that. Option (a) is enough for every downstream use, because T3 only needs
   small `η`.

## Nits
1. **Hypotheses on Φ not restated.** The statement says "let P be the spectral idempotent of Φ" but
   never says that Φ is positive and unital with `‖Φ²−Φ‖ ≤ η` in the full induced norm. Step ⟨1⟩2
   needs `‖Φ‖_sa = 1`, and that comes from positivity and unitality. Add one clause to the statement.
2. **"Either leg can fail to be positive" is part of the statement, but the proof does not cover it.**
   Only the Remark establishes it. Either have the QED step cite the Remark or move the sentence into
   the Remark.
3. **Dependency mismatch with `dag.md`.** The node header depends on `n1-spectral` and the
   dictionary. The `dag.md` row lists `n1-jordan, N2`. Those two are needed only to *supply* a
   δ-isomorphism `v`, which this node takes as a hypothesis. The DAG row should list `n1-spectral`.
   It may keep `n1-jordan, N2` as "where `v` comes from" if wanted.
4. **What "δ-isomorphism into `(R,•)`" requires.** The dictionary defines a δ-isomorphism between
   ε-JB-algebras (ordered or norm-only). For `η` beyond the range of `n1-spectral`/`n1-jordan`, `R`
   has not been shown to be one. The proof uses only bijectivity, `v(e)=1` and the three δ-inequalities,
   so add one sentence saying that only these are used.
5. **Notation.** The product in `J` is written `x∘y`. The dictionary reserves `∘` for the ambient
   Jordan product on `B(H)` and writes the JB-product as juxtaposition. This is harmless here but
   worth unifying (the same applies to `t3-product-free` and the dag rows).
6. **Remark constant.** The multiplicativity defect of the example is exactly `4s+4s²`
   (numerically 0.004004 at `s=10⁻³`). The stated `δ = 6s+4s²` is a valid upper bound, so nothing
   is wrong. The tighter value would also remove the factor 3 from `N(xy)`.

## Checked
- **Statement against `dag.md` and `plan/plan.tex` ⟨1⟩5⟨2⟩1.** The node gives `U₀D₀=I`,
  `D₀U₀=P`, product error `O(δ)`, plus explicit norm bounds and `‖D₀U₀−Φ‖_sa ≤ r_η`. None of this
  is weaker than the plan. The remark showing that neither leg need be positive matches the plan's
  "signed" label and the dictionary's statement that positivity is not part of a δ-isomorphism.
- **Step ⟨1⟩1.** `D₀(e)=v(e)=1` and `U₀(1)=v⁻¹(P1)=v⁻¹(1)=e`. Since `P²=P`, `P` fixes `R ∋ v(x)`,
  hence `v⁻¹Pv=I_J`. Since `v` is a bijection onto `R ⊇ P(B(H)_sa)`, `vv⁻¹P=P`. Correct.
- **Step ⟨1⟩2.** `‖P‖_sa ≤ ‖Φ‖_sa + r_η = 1 + r_η` (`‖Φ‖_sa=1` for positive unital `Φ`, dictionary,
  and `n1-spectral` step ⟨1⟩2). The lower δ-inequality gives `‖v⁻¹‖ ≤ (1−δ)⁻¹`, and the norm on `R`
  is the operator norm (dictionary; `n1-spectral` step ⟨1⟩3), so `‖D₀‖ ≤ 1+δ` as a map into
  `B(H)_sa`. Submultiplicativity gives `‖U₀‖ ≤ (1+r_η)/(1−δ)`. Correct, subject to Gap 1.
- **Step ⟨1⟩3.** `U₀(D₀x∘D₀y) − x∘y = v⁻¹(P(vx∘vy)) − v⁻¹v(x∘y) = v⁻¹(vx•vy − v(x∘y))`. The
  parenthesis is at most `δ‖x‖‖y‖` by the dictionary definition (the product of `R` is `•`), which
  gives `≤ δ‖x‖‖y‖/(1−δ)`, hence `≤ 2δ‖x‖‖y‖` for `δ ≤ 1/2`. Correct.
- **QED constants.** I verified the identity `(3/2)(s⁻¹−1) = 6η/(s(1+s))` with `s=√(1−4η)`
  symbolically and numerically (maximum deviation 4·10⁻¹⁶ on a 2·10⁵-point grid). For `η ≤ 1/8`:
  `s ≥ 1/√2`, `s(1+s) ≥ 1.207`, so `r_η ≤ 4.971η ≤ 6η` (numerical maximum of `r_η/η` on
  `(0,1/8]` is 4.9706, at `η=1/8`). The bound `r_η ≤ 6η` holds exactly when `s(1+s) ≥ 1`, that is,
  up to `η = (√5−1)/8 ≈ 0.1545` (confirmed by root-finding). This agrees with `n1-spectral`'s `r_η ≤ 4η` on
  `η ≤ 1/16`. All constants are independent of `H`, `Φ` and `J`.
- **Remark (non-positive legs).** Diagonal extraction on `M₃` is a positive unital idempotent, so
  `η=0`, `D=0`, `S=I`, `P=Φ`. For `N(x)=(s(x₂−x₃),0,0)`: `N(1)=0`, `N²=0`, `‖N‖_∞→∞ = 2s`,
  `v⁻¹=I−N`, norm distortion at most `2s‖x‖`, and the multiplicativity defect is at most
  `6s+4s²` (computed exactly at the vertices of the cube for `s ∈ {10⁻³, 0.01, 0.05, 0.099}`; the
  values are `4s+4s²`). `D₀e₃ = (−s,0,1)` and `U₀e₂ = (−s,1,0)`, as claimed. `δ = 6s+4s² < 0.64`
  for `s < 1/10`, so `δ < 1`.
- **Compilation.** `nodes/t3-signed-legs.tex` compiles without errors under the `nodes/main.tex`
  preamble plus `nodes/macros.tex`.
