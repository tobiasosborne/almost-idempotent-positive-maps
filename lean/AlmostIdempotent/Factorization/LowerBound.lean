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
  intro X hX
  rcases subsingleton_or_nontrivial E with hE | hE
  · simp [Subsingleton.elim X 0]
  have hc : 0 ≤ c := by
    have hu := hH 1
    change ‖_‖ ≤ c * ‖(1 : Op E)‖ at hu
    simpa using (norm_nonneg _).trans hu
  let A := onSA hpos
  let F := Δ.comp Υ
  let x : SA E := ⟨X, hX⟩
  have hA (y : SA E) : ‖A y‖ ≤ ‖y‖ := hpos.norm_map_le_of_isSelfAdjoint hunit y.property
  have hF (y : SA E) : ‖F y‖ ≤ ‖y‖ :=
    (encoderContractive Δ hΔpos hΔunit _).trans (decoderContractive Υ hΥpos hΥunit y)
  have he (y : SA E) : ‖A y - F y‖ ≤ c * ‖y‖ := by
    rw [norm_sub_rev]
    exact hH y
  have h₁ : ‖A (A x) - F (A x)‖ ≤ c * ‖x‖ :=
    (he (A x)).trans (mul_le_mul_of_nonneg_left (hA x) hc)
  have h₂ : ‖F (A x) - F (F x)‖ ≤ c * ‖x‖ := by
    rw [← map_sub]
    exact (hF _).trans (he x)
  have h₃ : ‖F (F x) - F x‖ ≤ c * ‖x‖ := by
    change ‖Δ (Υ (Δ (Υ x))) - Δ (Υ x)‖ ≤ _
    rw [← map_sub]
    exact (encoderContractive Δ hΔpos hΔunit _).trans
      ((hJ _).trans (mul_le_mul_of_nonneg_left (decoderContractive Υ hΥpos hΥunit x) hc))
  change ‖A (A x) - A x‖ ≤ 4 * c * ‖x‖
  linarith only [norm_sub_le_norm_sub_add_norm_sub (A (A x)) (F (A x)) (A x),
    norm_sub_le_norm_sub_add_norm_sub (F (A x)) (F (F x)) (A x),
    norm_sub_le_norm_sub_add_norm_sub (F (F x)) (F x) (A x), h₁, h₂, h₃,
    show ‖F x - A x‖ ≤ c * ‖x‖ from hH x]

/-- Hermitian real/imaginary part norm comparison, `t3-linear-general` ⟨1⟩1. -/
theorem complexBound (F : Op E →ₗ[ℂ] Op E) {c : ℝ}
    (h : ∀ X, IsSelfAdjoint X → ‖F X‖ ≤ 4 * c * ‖X‖) :
    ∀ X, ‖F X‖ ≤ n3LowerConst * c * ‖X‖ := by
  intro X
  rcases subsingleton_or_nontrivial E with hE | hE
  · simp [Subsingleton.elim X 0]
  have hc : 0 ≤ 4 * c := by
    simpa using (norm_nonneg _).trans (h 1 (IsSelfAdjoint.one _))
  calc
    ‖F X‖ = ‖F (realPart X) + Complex.I • F (imaginaryPart X)‖ := by
      rw [← map_smul, ← map_add, realPart_add_I_smul_imaginaryPart]
    _ ≤ ‖F (realPart X)‖ + ‖Complex.I • F (imaginaryPart X)‖ := norm_add_le _ _
    _ ≤ 4 * c * ‖X‖ + 4 * c * ‖X‖ := by
      rw [norm_smul, Complex.norm_I, one_mul]
      exact add_le_add
        ((h _ (realPart X).property).trans (mul_le_mul_of_nonneg_left (realPart.norm_le X) hc))
        ((h _ (imaginaryPart X).property).trans
          (mul_le_mul_of_nonneg_left (imaginaryPart.norm_le X) hc))
    _ = n3LowerConst * c * ‖X‖ := by unfold n3LowerConst; ring

end AlmostIdempotent.Factorization
