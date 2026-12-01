/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.JordanRequirements

/-!
# Optimality via the two compositions

## Implementation notes
The hermitian estimate and the full complex estimate are independent of N1 and N2.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
/-- Telescoping the composition errors, `t3-linear-general` ⟨1⟩1. -/
theorem defectSA (Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)) (hpos : IsPositiveMap Φ)
    (hunit : Φ 1 = 1) (s : ModelSpec) (Δ : JBModel s →ₗ[ℝ] selfAdjoint (E →L[ℂ] E))
    (Υ : selfAdjoint (E →L[ℂ] E) →ₗ[ℝ] JBModel s)
    (hΔpos : ∀ x : JBModel s, 0 ≤ Δ (x * x)) (hΔunit : Δ 1 = 1)
    (hΥpos : ∀ X : selfAdjoint (E →L[ℂ] E), 0 ≤ X → ∃ y : JBModel s, Υ X = y * y)
    (hΥunit : Υ 1 = 1) {c : ℝ}
    (hH : ∀ X : selfAdjoint (E →L[ℂ] E),
      ‖((Δ (Υ X) : selfAdjoint (E →L[ℂ] E)) : E →L[ℂ] E) - Φ X‖ ≤ c * ‖X‖)
    (hJ : ∀ x : JBModel s, ‖Υ (Δ x) - x‖ ≤ c * ‖x‖) :
    ∀ X, IsSelfAdjoint X → ‖Φ (Φ X) - Φ X‖ ≤ 4 * c * ‖X‖ := by
  sorry

/-- Hermitian real/imaginary part norm comparison, `t3-linear-general` ⟨1⟩1. -/
theorem complexBound (F : Op E →ₗ[ℂ] Op E) {c : ℝ}
    (h : ∀ X, IsSelfAdjoint X → ‖F X‖ ≤ 4 * c * ‖X‖) :
    ∀ X, ‖F X‖ ≤ n3LowerConst * c * ‖X‖ := by
  sorry

end AlmostIdempotent.Factorization
