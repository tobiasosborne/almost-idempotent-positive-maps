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

---

# Review of t3-signed-legs — round 2
Verdict: ACCEPT

## Gaps
None.

**Round-1 Gap 1 (η-range beyond `n1-spectral`) is fixed by option (a).** The statement now assumes
exactly the hypotheses of `n1-spectral`: `H` finite-dimensional, `Φ` positive, unital and linear,
and `‖Φ²−Φ‖ ≤ η ≤ 1/16` in the full induced map norm. Step ⟨1⟩1 takes `P² = P`, `P1 = 1` and
`P(B(H)_sa) ⊆ B(H)_sa` from that node. Step ⟨1⟩2 takes `‖P−Φ‖_sa ≤ r_η ≤ 4η` from the *statement* of
`n1-spectral`, which proves exactly this bound on exactly this range (its step ⟨1⟩2). The QED
remark about `η ≤ 1/8` has been removed. No step now relies on the dictionary entry or on Kitaev
outside the range of an accepted node.

## Nits
1. **`dag.md` dependencies are still not updated (round-1 nit 3).** The node header cites
   `n1-spectral` and the dictionary entry for δ-isomorphisms. The `dag.md` row still lists
   `n1-jordan, N2` and does not list `n1-spectral`. This is for the orchestrator to fix in `dag.md`.
   The node file itself needs no change.
2. **"Exact JB-algebra" is not a dictionary term.** The dictionary says "JB-algebra" and notes that
   `ε = 0` gives one. The plan uses "exact JB-algebra" informally. Saying "a JB-algebra `J`" would
   match the dictionary. `J` is finite-dimensional automatically, because `v` is a bijection onto the
   finite-dimensional space `R`.

## Checked
- **Gap 1 fix.** The hypotheses of the statement match `n1-spectral` word for word (finite
  dimension, positive, unital, full induced norm, `η ≤ η₀ = 1/16`). Step ⟨1⟩2 cites the statement of
  that node, not its proof. Numerically, the largest value of `r_η/η` on `(0, 1/16]` is
  `3.7128 < 4`, reached at `η = 1/16`, where `r_η = 0.23205 ≤ 0.25`.
- **Product error `δ/(1−δ)` (step ⟨1⟩3).**
  `U₀(D₀x∘D₀y) − xy = v⁻¹P(vx∘vy) − v⁻¹v(xy) = v⁻¹(vx•vy − v(xy))`. The first equality uses
  `U₀ = v⁻¹P` and `v⁻¹v = I_J`. The second uses the dictionary product `a•b = P(a∘b)` on `R`. The
  parenthesis is at most `δ‖x‖‖y‖` by the product inequality in the dictionary definition of a
  δ-isomorphism, with target product `•`. The lower norm inequality and bijectivity give
  `‖v⁻¹‖ ≤ (1−δ)⁻¹`. So the bound `δ‖v⁻¹‖‖x‖‖y‖ ≤ δ(1−δ)⁻¹‖x‖‖y‖` is correct for every `0 ≤ δ < 1`.
  The QED claim `δ/(1−δ) ≤ 2δ` for `δ ≤ 1/2` is correct (equivalent to `1−δ ≥ 1/2`; checked on a
  grid). The JB-product in `J` is now written as juxtaposition `xy`, and `∘` is the ambient product,
  in line with the dictionary (round-1 nit 5).
- **Steps ⟨1⟩1 and ⟨1⟩2 unchanged in substance and still correct.** `D₀(e) = 1` and
  `U₀(1) = v⁻¹(P1) = e`. `U₀D₀ = v⁻¹Pv = I_J` because `P` fixes `R`. `D₀U₀ = vv⁻¹P = P` because `v`
  maps onto `R = P(B(H)_sa)`. `‖Φ‖_sa = 1` for positive unital `Φ` (dictionary). This gives
  `‖P‖_sa ≤ 1 + r_η`, `‖D₀‖ ≤ 1+δ` (the norm on `R` is the operator norm, by the dictionary and
  `n1-spectral`) and `‖U₀‖ ≤ (1+r_η)/(1−δ)`.
- **Round-1 nits.** Nit 1 (hypotheses on `Φ` restated): fixed. Nit 2 (the QED step now cites the
  Remark for "either leg can fail to be positive"): fixed. Nit 4 (one sentence saying that only
  bijectivity, `v(e) = 1` and the norm and product inequalities are used): fixed. Nit 5: fixed.
  Nit 6 (`δ = 4s+4s²`): fixed, with a correct vertex argument. Nit 3: see nit 1 above.
- **Remark (revised).** I expanded the first coordinate of `v(x)v(y) − v(xy)`. Its linear term is
  `s[x₁(y₂−y₃) + y₁(x₂−x₃) − x₂y₂ + x₃y₃]`, which equals the stated
  `s[(x₁−x₃)(y₁−y₃) − (x₁−x₂)(y₁−y₂)]`. The quadratic term is `s²(x₂−x₃)(y₂−y₃)`. For each fixed
  argument, the norm of a bilinear map is convex in the other argument. So the maximum over the unit
  cubes is attained at sign vectors. There, `x₁−x₃ ∈ {0, 2x₁}`, so each product is `0` or `4x₁y₁`.
  The defect is therefore at most `4s+4s²`, and this bound is also at least the norm distortion `2s`.
  Enumerating all 64 vertex pairs gives the defect exactly `4s+4s²` for
  `s ∈ {10⁻³, 10⁻², 0.05, 0.0999}`. Sampled norm distortion lies within `[1−2s, 1+2s]`.
  `D₀e₃ = (−s, 0, 1)` and `U₀e₂ = (−s, 1, 0)` are confirmed. The Remark is correct.
- **Generic numerical instance.** I took `Φ = (1−t)·(diagonal extraction) + t·(a random UCP map)`
  on `M₃`, with `t ≤ 0.02`. I computed `P = (I + sign(2Φ−I))/2` on the 9-dimensional space
  `B(H)_sa` and set `v = P∘diag : ℓ_∞³ → R`. Over 5 trials: `‖U₀D₀ − I‖` and `‖D₀U₀ − P‖` are at
  most `4·10⁻¹⁵`, both units are preserved, and the vertex-maximized product error
  `U₀(D₀x∘D₀y) − xy` is at most a sampled estimate of `δ/(1−δ)` in every trial.
- **No regression downstream.** Restricting to `η ≤ 1/16` breaks no current use of this node:
  - `t3-repair-comm` uses it only after reducing to `η + δ < 1/32` (its step ⟨1⟩1).
  - `t3-bounded-dim` uses it only for `s = η + δ ≤ 1/16` (its step ⟨1⟩1), and it re-derives the
    infinite-dimensional case itself.
  - `t3-repair-petz` works with `h = r + δ ≤ 1/16` and `η ≤ 1/32`.
  - `t3-repair-spin-enc` does not cite this node.

  Those statements still say `η < 1/4`, but each call into this node is inside the range.
- **Dimension-freeness.** Every constant depends only on `η` and `δ`, not on `H`, `Φ` or `J`.
- **Compilation.** `nodes/t3-signed-legs.tex` compiles without errors or undefined references under
  the `nodes/main.tex` preamble plus `nodes/macros.tex`.
