/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.LowerBound
public import AlmostIdempotent.Jordan.JBOrder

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

section Legs

variable {J : Type*} [UnitalJBAlgebra J]

/-- A square-positive unital encoder carries the JB order interval into the Loewner interval. -/
private theorem norm_encoder_le (Δ : J →ₗ[ℝ] SA E) (hp : ∀ x, 0 ≤ Δ (x * x))
    (hu : Δ 1 = 1) (x : J) : ‖Δ x‖ ≤ ‖x‖ := by
  have pos : ∀ z, IsSquare z → 0 ≤ Δ z := by
    rintro _ ⟨y, rfl⟩
    exact hp y
  obtain ⟨hsub, hadd⟩ := (RealJordanAlgebra.norm_le_iff_square_bounds x (norm_nonneg x)).1 le_rfl
  have hhi : Δ x ≤ ‖x‖ • 1 := sub_nonneg.mp (by simpa [hu] using pos _ hsub)
  have hlo : -(‖x‖ • 1) ≤ Δ x := neg_le_iff_add_nonneg'.mpr (by simpa [hu] using pos _ hadd)
  have h := IsSelfAdjoint.norm_le_max_of_le_of_le
    (show -(‖x‖ • (1 : Op E)) ≤ (Δ x : Op E) from hlo)
    (show (Δ x : Op E) ≤ ‖x‖ • 1 from hhi) (Δ x).property
  simp only [norm_neg, max_self, norm_smul, norm_norm] at h
  exact h.trans ((mul_le_mul_of_nonneg_left ContinuousLinearMap.norm_id_le (norm_nonneg x)).trans_eq
    (mul_one _))

/-- A positive unital decoder takes both operator norm bounds to squares in the JB-algebra. -/
private theorem norm_decoder_le (Υ : SA E →ₗ[ℝ] J)
    (hp : ∀ X, 0 ≤ X → ∃ y, Υ X = y * y) (hu : Υ 1 = 1) (X : SA E) : ‖Υ X‖ ≤ ‖X‖ := by
  have hhi : X ≤ ‖X‖ • 1 := X.property.le_algebraMap_norm_self
  have hlo : -(‖X‖ • 1) ≤ X := X.property.neg_algebraMap_norm_le_self
  apply (RealJordanAlgebra.norm_le_iff_square_bounds _ (norm_nonneg X)).2
  constructor
  · have h : IsSquare (Υ (‖X‖ • 1 - X)) := hp _ (sub_nonneg.mpr hhi)
    simpa [hu] using h
  · have h : IsSquare (Υ (‖X‖ • 1 + X)) := hp _ (neg_le_iff_add_nonneg'.mp hlo)
    simpa [hu] using h

end Legs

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
    (norm_encoder_le Δ hΔpos hΔunit _).trans (norm_decoder_le Υ hΥpos hΥunit y)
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
    exact (norm_encoder_le Δ hΔpos hΔunit _).trans
      ((hJ _).trans (mul_le_mul_of_nonneg_left (norm_decoder_le Υ hΥpos hΥunit x) hc))
  change ‖A (A x) - A x‖ ≤ 4 * c * ‖x‖
  linarith only [norm_sub_le_norm_sub_add_norm_sub (A (A x)) (F (A x)) (A x),
    norm_sub_le_norm_sub_add_norm_sub (F (A x)) (F (F x)) (A x),
    norm_sub_le_norm_sub_add_norm_sub (F (F x)) (F x) (A x), h₁, h₂, h₃,
    show ‖F x - A x‖ ≤ c * ‖x‖ from hH x]

end AlmostIdempotent
