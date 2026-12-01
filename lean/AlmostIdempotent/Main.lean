/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Constants
public import AlmostIdempotent.N1.Defs
public import AlmostIdempotent.N1.Theorem
public import AlmostIdempotent.Structure.Theorem
public import AlmostIdempotent.Factorization.Theorem
public import AlmostIdempotent.SideResult.Theorem
public import AlmostIdempotent.Approx.Defs
public import AlmostIdempotent.Jordan.Models.Model
public import AlmostIdempotent.Jordan.Models.ModelLaws
public import AlmostIdempotent.Factorization.LowerBoundAbstract
public import Mathlib.Analysis.CStarAlgebra.CompletelyPositiveMap

/-!
# The headline theorems

This file contains the statements of the main results and nothing else; see
`lean/STATEMENTS.md` for the line-by-line correspondence with `NORTHSTAR.md`,
`summary/summary.tex` and the nodes, and for every deliberate difference.

* `AlmostIdempotent.n1`: the range algebra of an `η`-idempotent positive unital map is an ordered
  `485 η`-JB-algebra (N1; nodes `n1-spectral`, `n1-jordan`).
* `AlmostIdempotent.n2`: every norm-only `ε`-JB-algebra with `ε ≤ 10⁻¹¹⁰⁵` is
  `R_B ε`-isomorphic to a model JB-algebra (N2; node `t2-effective`).
* `AlmostIdempotent.n3`: factorization through a model JB-algebra without Albert summand, all
  three errors `≤ C η` (N3; node `t3-linear-general` (a)).
* `AlmostIdempotent.n3_lower_bound`: the larger of the two composition errors is at least
  `‖Φ² - Φ‖ / 8` (node `t3-linear-general`, sharpness).
* `AlmostIdempotent.side_spin`, `AlmostIdempotent.side_simplex`: no exact positive unital
  idempotent nearby (side result; nodes `s-spin`, `s-simplex`).

## Status
Each theorem here is a one-line appeal to the layer that proves it. Which of them are fully
proved, and what the others still rest on, is recorded in `lean/STATUS.md` together with the
output of `#print axioms`.
-/

@[expose] public section

namespace AlmostIdempotent

open scoped CStarAlgebra

section Ambient

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

/-- **N1 (approximate Jordan algebra).** Let `Φ` be a positive unital linear map on `B(H)`,
`dim H < ∞`, with `‖Φ² - Φ‖ ≤ η ≤ 1/16`. Then the spectral idempotent `P` is an idempotent,
unital, hermiticity-preserving map with `‖P - Φ‖_sa ≤ 4η`, it maps `B(H)_sa` onto the range
algebra `R`, and `R` with the product `a • b = P(a ∘ b)`, unit `1` and the order and norm
inherited from `B(H)_sa` is an ordered `485 η`-JB-algebra. -/
theorem n1 (Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)) (hpos : IsPositiveMap Φ) (hunit : Φ 1 = 1)
    {η : ℝ} (hη : η ≤ n1Threshold) (hdef : ∀ X, ‖Φ (Φ X) - Φ X‖ ≤ η * ‖X‖) :
    (∀ X, spectralIdempotent Φ (spectralIdempotent Φ X) = spectralIdempotent Φ X) ∧
    spectralIdempotent Φ 1 = 1 ∧
    (∀ X, IsSelfAdjoint X → IsSelfAdjoint (spectralIdempotent Φ X)) ∧
    (∀ X, IsSelfAdjoint X → ‖spectralIdempotent Φ X - Φ X‖ ≤ 4 * η * ‖X‖) ∧
    (∀ X, IsSelfAdjoint X → spectralIdempotentSA Φ X = spectralIdempotent Φ X) ∧
    (rangeOne Φ : E →L[ℂ] E) = 1 ∧
    IsOrderedApproxJB (n1Const * η) (rangeMul Φ) (rangeOne Φ) :=
  n1_main Φ hpos hunit hη hdef

/-- **N3 (factorization at the linear rate).** If `Φ` is positive unital on `B(H)` with
`‖Φ² - Φ‖ ≤ η ≤ η_* = 10⁻¹¹⁰⁸`, there are a model JB-algebra `J` without Albert summand and
positive unital real-linear maps `Δ : J → B(H)_sa`, `Υ : B(H)_sa → J` with
`‖ΔΥ - Φ‖_sa`, `‖ΥΔ - I‖` and `sup_{‖x‖,‖y‖ ≤ 1} ‖Υ(Δx ∘ Δy) - x ∘ y‖` all at most
`3 · 10⁶⁹ (5 + 485 R_B) η`. Positivity on `J` means: squares go to positive elements, and
positive elements come from squares. -/
theorem n3 (Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)) (hpos : IsPositiveMap Φ) (hunit : Φ 1 = 1)
    {η : ℝ} (hη : η ≤ n3Threshold) (hdef : ∀ X, ‖Φ (Φ X) - Φ X‖ ≤ η * ‖X‖) :
    ∃ (s : ModelSpec) (Δ : JBModel s →ₗ[ℝ] selfAdjoint (E →L[ℂ] E))
      (Υ : selfAdjoint (E →L[ℂ] E) →ₗ[ℝ] JBModel s),
      s.albert = 0 ∧
      (∀ x : JBModel s, 0 ≤ Δ (x * x)) ∧ Δ 1 = 1 ∧
      (∀ X : selfAdjoint (E →L[ℂ] E), 0 ≤ X → ∃ y : JBModel s, Υ X = y * y) ∧ Υ 1 = 1 ∧
      (∀ X : selfAdjoint (E →L[ℂ] E),
        ‖((Δ (Υ X) : selfAdjoint (E →L[ℂ] E)) : E →L[ℂ] E) - Φ X‖ ≤ n3Const * η * ‖X‖) ∧
      (∀ x : JBModel s, ‖Υ (Δ x) - x‖ ≤ n3Const * η * ‖x‖) ∧
      (∀ x y : JBModel s, ‖Υ (jordanMul (Δ x) (Δ y)) - x * y‖ ≤ n3Const * η * ‖x‖ * ‖y‖) :=
  n3_main Φ hpos hunit hη hdef

/-- **N3, optimality of the linear rate.** For every positive unital `Φ` on `B(H)`, every model
JB-algebra `J` and all positive unital real-linear `Δ : J → B(H)_sa`, `Υ : B(H)_sa → J`:
if `‖ΔΥ - Φ‖_sa ≤ c` and `‖ΥΔ - I‖ ≤ c` then `‖Φ² - Φ‖ ≤ 8c`. -/
theorem n3_lower_bound (Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)) (hpos : IsPositiveMap Φ)
    (hunit : Φ 1 = 1) (s : ModelSpec) (Δ : JBModel s →ₗ[ℝ] selfAdjoint (E →L[ℂ] E))
    (Υ : selfAdjoint (E →L[ℂ] E) →ₗ[ℝ] JBModel s)
    (hΔpos : ∀ x : JBModel s, 0 ≤ Δ (x * x)) (hΔunit : Δ 1 = 1)
    (hΥpos : ∀ X : selfAdjoint (E →L[ℂ] E), 0 ≤ X → ∃ y : JBModel s, Υ X = y * y)
    (hΥunit : Υ 1 = 1) {c : ℝ}
    (hH : ∀ X : selfAdjoint (E →L[ℂ] E),
      ‖((Δ (Υ X) : selfAdjoint (E →L[ℂ] E)) : E →L[ℂ] E) - Φ X‖ ≤ c * ‖X‖)
    (hJ : ∀ x : JBModel s, ‖Υ (Δ x) - x‖ ≤ c * ‖x‖) :
    ∀ X, ‖Φ (Φ X) - Φ X‖ ≤ n3LowerConst * c * ‖X‖ :=
  n3_lower_bound_main Φ hpos hunit s Δ Υ hΔpos hΔunit hΥpos hΥunit hH hJ

/-- **N3 optimality for an abstract JB-algebra** (added after sign-off, advisor's preferred
upgrade of Difference 7). The statement of `n3_lower_bound` with the model `JBModel s` replaced
by an arbitrary finite-dimensional unital JB-algebra `J`, positivity on `J` again through
squares. -/
theorem n3_lower_bound_abstract (Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)) (hpos : IsPositiveMap Φ)
    (hunit : Φ 1 = 1) {J : Type*} [UnitalJBAlgebra J] [FiniteDimensional ℝ J]
    (Δ : J →ₗ[ℝ] selfAdjoint (E →L[ℂ] E))
    (Υ : selfAdjoint (E →L[ℂ] E) →ₗ[ℝ] J)
    (hΔpos : ∀ x : J, 0 ≤ Δ (x * x)) (hΔunit : Δ 1 = 1)
    (hΥpos : ∀ X : selfAdjoint (E →L[ℂ] E), 0 ≤ X → ∃ y : J, Υ X = y * y)
    (hΥunit : Υ 1 = 1) {c : ℝ}
    (hH : ∀ X : selfAdjoint (E →L[ℂ] E),
      ‖((Δ (Υ X) : selfAdjoint (E →L[ℂ] E)) : E →L[ℂ] E) - Φ X‖ ≤ c * ‖X‖)
    (hJ : ∀ x : J, ‖Υ (Δ x) - x‖ ≤ c * ‖x‖) :
    ∀ X, ‖Φ (Φ X) - Φ X‖ ≤ n3LowerConst * c * ‖X‖ :=
  n3_lower_bound_jb Φ hpos hunit Δ Υ hΔpos hΔunit hΥpos hΥunit hH hJ

end Ambient

/-- **The model algebras are JB-algebras** (required by the advisor's sign-off). For every
`ModelSpec s`, `JBModel s` with Mathlib's product/`Pi` operations and sup norm satisfies the
unital JB-algebra laws: commutativity, bilinearity, unit, the Jordan identity,
`‖xy‖ ≤ ‖x‖‖y‖`, `‖x²‖ = ‖x‖²`, `‖x²‖ ≤ ‖x² + y²‖`, completeness. No instance is declared on
`JBModel s`. -/
theorem jbModel_laws (s : ModelSpec) : UnitalJBAlgebra.Laws (JBModel s) :=
  JBModel.unitalJBLaws s

/-- **N2 (structure theorem).** Every finite-dimensional norm-only `ε`-JB-algebra `(A, m, e)` with
`0 ≤ ε ≤ ε_* = 10⁻¹¹⁰⁵` admits a linear bijection `v : J ≃ A` from a model JB-algebra `J` that is
an `R_B ε`-isomorphism, `R_B = 4096 · 10⁷`: `v 1 = e`, `v` distorts norms by at most a factor
`1 ± R_B ε`, and `‖m (v x) (v y) - v (x y)‖ ≤ R_B ε ‖x‖ ‖y‖`. -/
theorem n2 {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
    (m : A →ₗ[ℝ] A →ₗ[ℝ] A) (e : A) {ε : ℝ} (hε₀ : 0 ≤ ε) (hε : ε ≤ n2Threshold)
    (hA : IsNormApproxJB ε m e) :
    ∃ (s : ModelSpec) (v : JBModel s ≃ₗ[ℝ] A),
      IsApproxIncl (resetConstB * ε) (fun x y : JBModel s ↦ x * y) (1 : JBModel s)
        (fun x y ↦ m x y) e v.toLinearMap :=
  n2_main m e hε₀ hε hA

/-- The Hilbert space `ℂⁿ`, so that `B(ℂⁿ) = Mₙ(ℂ)` with the operator norm. -/
abbrev Cn (n : ℕ) : Type := EuclideanSpace ℂ (Fin n)

/-- **Side result, spin family** (node `s-spin`). For every `k ≥ 4`, with `n = 2ᵏ - 1`, there is
a positive unital complex-linear `Φ` on `Mₙ(ℂ)` with `‖Φ² - Φ‖ ≤ 2/n` whose distance on
hermitian elements to every positive unital idempotent `E` on `Mₙ(ℂ)` is at least `1/3`. -/
theorem side_spin (k : ℕ) (hk : 4 ≤ k) :
    ∃ Φ : (Cn (2 ^ k - 1) →L[ℂ] Cn (2 ^ k - 1)) →ₗ[ℂ] (Cn (2 ^ k - 1) →L[ℂ] Cn (2 ^ k - 1)),
      IsPositiveMap Φ ∧ Φ 1 = 1 ∧
      (∀ X, ‖Φ (Φ X) - Φ X‖ ≤ 2 / ((2 ^ k - 1 : ℕ) : ℝ) * ‖X‖) ∧
      ∀ Ε : (Cn (2 ^ k - 1) →L[ℂ] Cn (2 ^ k - 1)) →ₗ[ℂ] (Cn (2 ^ k - 1) →L[ℂ] Cn (2 ^ k - 1)),
        IsPositiveMap Ε → Ε 1 = 1 → (∀ X, Ε (Ε X) = Ε X) →
        ∃ X, IsSelfAdjoint X ∧ ‖X‖ = 1 ∧ 1 / 3 ≤ ‖Φ X - Ε X‖ :=
  side_spin_main k hk

/-- **Side result, completely positive family** (node `s-simplex`). For every `n ≥ 256` there is
a unital completely positive `Ψ` on `M_{n-1}(ℂ)` whose completely bounded defect
`sup_k ‖id_k ⊗ (Ψ² - Ψ)‖` is at most `2/n`, and whose distance on hermitian elements to every
positive unital idempotent `E` on `M_{n-1}(ℂ)` is at least `1/64`. -/
theorem side_simplex (n : ℕ) (hn : 256 ≤ n) :
    ∃ Ψ : (Cn (n - 1) →L[ℂ] Cn (n - 1)) →CP (Cn (n - 1) →L[ℂ] Cn (n - 1)),
      Ψ 1 = 1 ∧
      (∀ (k : ℕ) (M : CStarMatrix (Fin k) (Fin k) (Cn (n - 1) →L[ℂ] Cn (n - 1))),
        ‖M.map (fun X ↦ Ψ (Ψ X) - Ψ X)‖ ≤ 2 / (n : ℝ) * ‖M‖) ∧
      ∀ Ε : (Cn (n - 1) →L[ℂ] Cn (n - 1)) →ₗ[ℂ] (Cn (n - 1) →L[ℂ] Cn (n - 1)),
        IsPositiveMap Ε → Ε 1 = 1 → (∀ X, Ε (Ε X) = Ε X) →
        ∃ X, IsSelfAdjoint X ∧ ‖X‖ = 1 ∧ 1 / 64 ≤ ‖Ψ X - Ε X‖ :=
  side_simplex_main n hn

end AlmostIdempotent
