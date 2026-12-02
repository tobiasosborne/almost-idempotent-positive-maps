# Statement faithfulness: `lean/AlmostIdempotent/Main.lean`

For the advisor's sign-off. Each Lean statement is mapped to `NORTHSTAR.md`, `summary/summary.tex`
("Main results at a glance") and the node it formalises; every deliberate difference is listed.
The definitions the statements unfold to are in the files named; all are short.

## Common modelling (all statements)

| informal | Lean | file |
|---|---|---|
| `H` finite-dim complex Hilbert space | `E` with `[NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]` | — |
| `B(H)`, operator norm, order `X ≥ 0` | `E →L[ℂ] E`, Mathlib's operator norm and Loewner order (`0 ≤ X ↔ X.IsPositive`) | Mathlib |
| `B(H)_sa` | `selfAdjoint (E →L[ℂ] E)` (subtype; norm = operator norm) | Mathlib |
| `Mₙ(ℂ)` (side result) | `Cn n →L[ℂ] Cn n`, `Cn n = EuclideanSpace ℂ (Fin n)` | `Main.lean` |
| `Φ : B(H) → B(H)` linear | `Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)` (complex-linear) | — |
| positive | `IsPositiveMap Φ := ∀ X, 0 ≤ X → 0 ≤ Φ X` | `Ambient/Defs.lean` |
| unital | `Φ 1 = 1` | — |
| `‖Φ² − Φ‖ ≤ η` (induced norm on all of `B(H)`) | `∀ X, ‖Φ (Φ X) − Φ X‖ ≤ η * ‖X‖` | — |
| `‖L‖_sa ≤ c` | `∀ X, IsSelfAdjoint X → ‖L X‖ ≤ c * ‖X‖` (or `X : selfAdjoint _`) | — |
| `a ∘ b = (ab+ba)/2` on `B(H)_sa` | `jordanMul a b` | `Ambient/Defs.lean` |

*Difference 1 (equivalent).* Map norms are written pointwise. In finite dimension
`sup_{X≠0} ‖L X‖/‖X‖ ≤ c` iff `∀ X, ‖L X‖ ≤ c‖X‖`; no conversion to continuous linear maps.

**JB-algebras `J` (N2, N3).** `J` ranges over the *model* algebras `JBModel s`
(`Jordan/Models/Model.lean`): for a `ModelSpec s` (lists of spin dimensions and of ranks of real,
complex, quaternionic hermitian blocks, and a number of Albert blocks), `JBModel s` is the supremum
direct sum (Mathlib's product/`Pi` sup norm and componentwise product) of
`SpinFactor m` (`ℝ ⊕ ℝ^m`, `(a,v)(b,w) = (ab+⟪v,w⟫, aw+bv)`, norm `|a|+|v|` — dictionary),
`HermMat 𝕜 r` for `𝕜 = ℝ, ℂ, ℍ[ℝ]` (hermitian `r×r` matrices, `x∘y = (xy+yx)/2`), and
`Albert = HermMat Octonion 3` (octonions by Cayley–Dickson from `ℍ[ℝ]`). Norm of `HermMat`:
`jordanNorm x = inf{t ≥ 0 : t1 − x and t1 + x are squares}` (`Jordan/Models/JordanNorm.lean`),
the order-unit norm of the cone of squares, which is the JB-norm (HOS 3.3.10). That it is the
intended norm follows from `jbModel_laws` below and the uniqueness of a JB-norm
(`Jordan/Models/SpecialModel.lean`, `norm_map_of_injective`); no separate "equals the operator
norm" lemma is stated. Scalar summands are `H₁(ℝ)`.

*Difference 2 (stronger).* NORTHSTAR says "a genuine finite-dimensional JB-algebra"; the Lean
statements produce one of the explicit models, i.e. they include the classification output
(dictionary: "direct sums of H_n(ℝ/ℂ/ℍ), spin factors, Albert") as the nodes do. That each
`JBModel s` is a JB-algebra (commutativity, Jordan identity, `‖xy‖ ≤ ‖x‖‖y‖`, `‖x²‖ = ‖x‖²`,
`‖x²‖ ≤ ‖x²+y²‖`, completeness: HOS Def. 3.1.4 with a unit) is the separate headline theorem
`jbModel_laws` in `Main.lean`, proved.

*Difference 3 (encoding of positivity on `J`).* `Δ : J → B(H)_sa` positive is written
`∀ x, 0 ≤ Δ (x * x)` and `Υ : B(H)_sa → J` positive is written `∀ X ≥ 0, ∃ y, Υ X = y * y`: the
positive cone of a JB-algebra is the set of squares (HOS 3.3.x). No order instance is put on
`JBModel s`.

## N1 — `theorem n1` (NORTHSTAR N1; summary N1; nodes `n1-spectral`, `n1-jordan`)

Hypotheses: `Φ` positive, unital, `η ≤ 1/16` (`n1Threshold`), `‖Φ²−Φ‖ ≤ η`. Conclusion, with
`P = spectralIdempotent Φ` (`N1/Defs.lean`: `P = ½(1 + (2T−1) Σₖ C(2k,k)(T−T²)ᵏ)`, `T = Φ`, i.e.
the dictionary's `½[I + (2Φ−I)(I − 4(Φ−Φ²))^{-1/2}]` by its binomial series, Kitaev's
`θ(2Φ−1)`): `P² = P`; `P 1 = 1`; `P` preserves hermiticity; `‖P − Φ‖_sa ≤ 4η`; the
real-linear map `spectralIdempotentSA Φ = herm ∘ P ∘ herm` (`herm X = (X+X*)/2`) agrees with `P`
on hermitian `X`; `rangeOne Φ = 1`; and `IsOrderedApproxJB (485 η) (rangeMul Φ) (rangeOne Φ)`
on `R = rangeAlgebra Φ = range (spectralIdempotentSA Φ)` with the subtype norm and order.
`IsOrderedApproxJB` (`Approx/Defs.lean`) is the dictionary's ε-JB-algebra field by field:
finite-dim; `IsOrderUnitNormed` (`OrderUnit/Defs.lean`: ordered vector space, closed cone, `e`
an Archimedean order unit, norm = order-unit norm); commutative; `m e x = x`;
`‖xy‖ ≤ (1+ε)‖x‖‖y‖`; `‖x²‖ ≥ (1−ε)‖x‖²`; `x² ≥ −ε‖x‖²e`; `‖(x²y)x − x²(yx)‖ ≤ ε‖x‖³‖y‖`.

*Not stated in the headline (harmless).* The node's sharper constants (`‖P − Φ‖_sa ≤
(3/2)((1−4η)^{-1/2} − 1)`, and `4η, 12η, 4η` for the first three axioms) are replaced by `4η` and
`485η`. The passage from N1's ordered class to N2's norm-only class is not a headline theorem; it
is `N2.forgetOrder` (`Approx/ClassUnit.lean`), proved, with the same `ε`, for a nonzero algebra.

*Difference 4 (device).* `R` and `•` are built from `herm ∘ P ∘ herm` so that the definitions are
total and need no proof that `P` preserves hermiticity; the conclusion states that this map
equals `P` on `B(H)_sa`, so `R = P(B(H)_sa)` and `a • b = P(a ∘ b)` exactly as in the dictionary.
Outside the convergence range (`‖Φ−Φ²‖ ≥ 1/4`) the series definition is meaningless (`tsum` of a
non-summable family is 0), but N1 assumes `η ≤ 1/16`.
*Not formalised:* the optimality of the rate (`n1-sharp`); NORTHSTAR does not require it.

## N2 — `theorem n2` (NORTHSTAR N2; summary N2; node `t2-effective` statement)

For a real normed space `A` with bilinear `m`, element `e`, `0 ≤ ε ≤ 10⁻¹¹⁰⁵` (`n2Threshold`) and
`IsNormApproxJB ε m e` (`Approx/Defs.lean`, the dictionary's norm-only ε-JB-algebra field by
field, including finite-dimensionality): there are `s` and a linear equivalence
`v : JBModel s ≃ₗ[ℝ] A` with `IsApproxIncl (R_B ε)` for the model product and unit and `(m, e)`,
`R_B = 4096·10⁷` (`resetConstB`): `v 1 = e`, `(1−R_Bε)‖x‖ ≤ ‖v x‖ ≤ (1+R_Bε)‖x‖`,
`‖m(vx)(vy) − v(xy)‖ ≤ R_Bε‖x‖‖y‖` — the dictionary's δ-isomorphism.
*Difference 5 (none in substance).* The `A`'s completeness is automatic (finite-dimensional).

## N3 — `theorem n3` (NORTHSTAR N3; summary N3; node `t3-linear-general` (a))

Hypotheses as N1 with `η ≤ 10⁻¹¹⁰⁸` (`n3Threshold`). Conclusion: `∃ s` with `s.albert = 0` (no
exceptional summand), real-linear `Δ : JBModel s → B(H)_sa` and `Υ : B(H)_sa → JBModel s`, both
positive (Difference 3) and unital, with, for `C = 3·10⁶⁹(5 + 485 R_B)` (`n3Const`):
`‖ΔΥX − ΦX‖ ≤ Cη‖X‖` for hermitian `X`; `‖ΥΔx − x‖ ≤ Cη‖x‖`;
`‖Υ(Δx ∘ Δy) − xy‖ ≤ Cη‖x‖‖y‖` (homogeneous form of the sup over unit balls).
*Difference 6 (weaker than the node, as NORTHSTAR).* The node also gives `Υ = L ∘ Φ|_sa` and the
"more generally" clause for any supplied δ-isomorphism; not in the headline statement.

## N3 optimality — `theorem n3_lower_bound` (summary N3 "The rate η is optimal"; `t3-linear-general`)

For every positive unital `Φ` (no smallness assumption), every model `JBModel s`, all positive
unital real-linear `Δ, Υ`, and every `c`: if `‖ΔΥ − Φ‖_sa ≤ c` and `‖ΥΔ − I‖ ≤ c` then
`‖Φ² − Φ‖ ≤ 8c` (full norm on `B(H)`). This is "the larger of the first two errors is at least
`‖Φ²−Φ‖/8`". *Difference 7 (removed by a second theorem).* `n3_lower_bound` is quantified over
the models `JBModel s`. `n3_lower_bound_abstract`, added after sign-off, is the same statement for
an arbitrary finite-dimensional `UnitalJBAlgebra J`, which is the node's statement and does not
rely on the classification of JB-algebras.

## The models are JB-algebras — `theorem jbModel_laws` (added after sign-off)

For every `ModelSpec s`: `UnitalJBAlgebra.Laws (JBModel s)` for the product, unit and sup norm that
the statements of N2 and N3 use. Without it "genuine JB-algebra" in N2 and N3 would rest on the
reader's trust in the model definitions.

## Independent audit (2026-12-02)

A reviewer who did not write the statements (Claude Opus 5.5) compared all eight statements and
the definitions they unfold to with NORTHSTAR, the summary, the dictionary and the nodes, with
Lean checks of the orders, norms, model instances and non-vacuity. Verdict: every statement is
the informal theorem or slightly stronger; `side_simplex` is weaker only by Difference 8. No
finding affected a statement; the documentation gaps it found are fixed in this file.

## Side result — `side_spin`, `side_simplex` (NORTHSTAR side result; nodes `s-spin`, `s-simplex`)

`side_spin k (4 ≤ k)`: with `n = 2ᵏ − 1`, a positive unital complex-linear `Φ` on `Mₙ(ℂ)`,
`‖Φ²−Φ‖ ≤ 2/n`, such that every positive unital `E` with `E² = E` has a hermitian `X`, `‖X‖ = 1`,
with `‖ΦX − EX‖ ≥ 1/3` (i.e. `‖Φ−E‖_sa ≥ 1/3`; the sup is attained in finite dimension).
`side_simplex n (256 ≤ n)`: a unital completely positive `Ψ` on `M_{n−1}(ℂ)` (Mathlib's
`CompletelyPositiveMap`: all matrix amplifications positive), with cb defect
`‖(id_k ⊗ (Ψ²−Ψ))(M)‖ ≤ (2/n)‖M‖` for all `k` and `M ∈ M_k(M_{n−1})` (Mathlib's `CStarMatrix`
C⋆-norm), and `‖Ψ−E‖_sa ≥ 1/64` for every positive unital idempotent `E`.
*Difference 8 (weaker than the node).* Entanglement breaking of `Ψ` is not stated (NORTHSTAR does
not need it). The families give `‖Φ²−Φ‖ → 0` with fixed distance, as NORTHSTAR asks.

## Constants (`Constants.lean`)

`n1Const = 485`, `n1Threshold = 1/16`, `resetConstB = 4096·10⁷`, `n2Threshold = 10⁻¹¹⁰⁵`,
`n3Threshold = 10⁻¹¹⁰⁸`, `n3Const = 3·10⁶⁹(5 + 485·resetConstB)`, `n3LowerConst = 8`; the side
constants `2/n`, `1/3`, `1/64` appear literally.
