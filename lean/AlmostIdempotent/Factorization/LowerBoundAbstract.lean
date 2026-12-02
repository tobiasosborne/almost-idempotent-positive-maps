/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.LowerBound
public import AlmostIdempotent.Jordan.JBOrder
public import AlmostIdempotent.Factorization.LegContraction

/-!
# The N3 lower bound for abstract unital JB-algebras

## Implementation notes

The square bounds in the JB-algebra and the Loewner bounds on hermitian operators give
contractivity in both directions. The hermitian defect then telescopes through the two
compositions, and `Factorization.complexBound` handles real and imaginary parts.
-/

@[expose] public section

namespace AlmostIdempotent

open Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

/-- **N3 optimality** (`t3-linear-general`, part (b), ⟨1⟩1). For positive unital legs through
a finite-dimensional unital JB-algebra, the larger composition error is at least one eighth
of the full idempotence defect. -/
theorem n3_lower_bound_jb (Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)) (hpos : IsPositiveMap Φ)
    (hunit : Φ 1 = 1) {J : Type*} [UnitalJBAlgebra J] [FiniteDimensional ℝ J]
    (Δ : J →ₗ[ℝ] selfAdjoint (E →L[ℂ] E))
    (Υ : selfAdjoint (E →L[ℂ] E) →ₗ[ℝ] J)
    (hΔpos : ∀ x : J, 0 ≤ Δ (x * x)) (hΔunit : Δ 1 = 1)
    (hΥpos : ∀ X : selfAdjoint (E →L[ℂ] E), 0 ≤ X → ∃ y : J, Υ X = y * y)
    (hΥunit : Υ 1 = 1) {c : ℝ}
    (hH : ∀ X : selfAdjoint (E →L[ℂ] E),
      ‖((Δ (Υ X) : selfAdjoint (E →L[ℂ] E)) : E →L[ℂ] E) - Φ X‖ ≤ c * ‖X‖)
    (hJ : ∀ x : J, ‖Υ (Δ x) - x‖ ≤ c * ‖x‖) :
    ∀ X, ‖Φ (Φ X) - Φ X‖ ≤ n3LowerConst * c * ‖X‖ := by
  apply complexBound (Φ.comp Φ - Φ)
  intro X hX
  change ‖Φ (Φ X) - Φ X‖ ≤ _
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
    (jbEncoder_norm_le Δ hΔpos hΔunit _).trans (jbDecoder_norm_le Υ hΥpos hΥunit y)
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
    exact (jbEncoder_norm_le Δ hΔpos hΔunit _).trans
      ((hJ _).trans (mul_le_mul_of_nonneg_left (jbDecoder_norm_le Υ hΥpos hΥunit x) hc))
  change ‖A (A x) - A x‖ ≤ 4 * c * ‖x‖
  linarith only [norm_sub_le_norm_sub_add_norm_sub (A (A x)) (F (A x)) (A x),
    norm_sub_le_norm_sub_add_norm_sub (F (A x)) (F (F x)) (A x),
    norm_sub_le_norm_sub_add_norm_sub (F (F x)) (F x) (A x), h₁, h₂, h₃,
    show ‖F x - A x‖ ≤ c * ‖x‖ from hH x]

end AlmostIdempotent
