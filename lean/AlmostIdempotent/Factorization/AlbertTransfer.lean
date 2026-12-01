/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Requirements
public import AlmostIdempotent.Inputs.Cohn
public import AlmostIdempotent.Inputs.McCrimmon

/-!
# Weighted transfer of a special identity

## Implementation notes
The test map is allowed to be nonunital on its summand.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {Φ : Op E →ₗ[ℂ] Op E} {η : ℝ}

/-- Absolute coefficient sum bound for G₈, ⟨2⟩3. -/
def glennieMass : ℝ := 324

/-- Growth per leaf in (A4). -/
def albertGrowth : ℝ := 100

/-- The A1 hypotheses in `t3-albert-effective`. -/
structure AlbertTest (u : Albert →ₗ[ℝ] rangeAlgebra Φ) : Prop where
  /-- A lower norm bound independent of the ambient dimension. -/
  lower : ∀ x, ‖x‖ / 2 ≤ ‖u x‖
  /-- Inputs of norm at most one map to the radius-two ball. -/
  upper : ∀ x, ‖u x‖ ≤ 2 * ‖x‖
  /-- Defect in the projected product. -/
  product : ∀ x y, ‖rangeMul Φ (u x) (u y) - u (x * y)‖ ≤ albertGamma * ‖x‖ * ‖y‖

/-- Range multiplication in the weighted seminorm, (A2), ⟨2⟩1. -/
theorem weightedRangeMul (h : Data Φ η) (hη : η ≤ albertEta) (b z : SA E)
    (hb : (b : Op E) ∈ rangeAlgebra Φ) (h₁ : ‖b‖ ≤ 1) :
    weighted Φ (jordanMul b z) ≤ 2 * weighted Φ z + 10 * Real.sqrt η * ‖z‖ := by
  sorry

/-- Normalized monomial transfer, (A4), ⟨2⟩2. -/
theorem albertMonomial (h : Data Φ η) (hη : η ≤ albertEta)
    (u : Albert →ₗ[ℝ] rangeAlgebra Φ) (hu : AlbertTest u)
    (a : Fin 3 → Albert) (ha : ∀ i, ‖a i‖ ≤ 1) (w : Inputs.Monomial (Fin 3)) :
    weighted Φ (w.eval (fun x y : Op E ↦ (2⁻¹ : ℝ) • (x * y + y * x))
      (fun i ↦ (2⁻¹ : ℝ) • (u (a i) : Op E)) -
      ((2⁻¹ : ℝ) ^ w.degree) • (u (w.eval (· * ·) a) : Op E)) ≤
      albertGrowth ^ w.degree * (Real.sqrt η + albertGamma) := by
  sorry

/-- Apply the transfer to the 324 absolute coefficients of G₈, (A5). -/
theorem glennieUpper (h : Data Φ η) (hη : η ≤ albertEta)
    (u : Albert →ₗ[ℝ] rangeAlgebra Φ) (hu : AlbertTest u) (x y z : Albert)
    (hx : ‖x‖ ≤ 1) (hy : ‖y‖ ≤ 1) (hz : ‖z‖ ≤ 1) :
    weighted Φ (u (Inputs.glennie (· * ·) x y z) : Op E) ≤
      glennieMass * 2 ^ 8 * albertGrowth ^ 8 * (Real.sqrt η + albertGamma) := by
  sorry

end AlmostIdempotent.Factorization
