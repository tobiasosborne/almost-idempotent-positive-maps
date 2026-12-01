/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.LinearGeneral
public import AlmostIdempotent.Factorization.LowerBound

/-!
# Factorization and its linear lower bound

## Implementation notes
The statements reproduce the fixed Main targets. Neither proof imports Main.
-/

@[expose] public section

namespace AlmostIdempotent

open Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
/-- All three linear bounds on a model without Albert summands, `t3-linear-general` (a). -/
theorem n3_main (Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)) (hpos : IsPositiveMap Φ) (hunit : Φ 1 = 1)
    {η : ℝ} (hη : η ≤ n3Threshold) (hdef : ∀ X, ‖Φ (Φ X) - Φ X‖ ≤ η * ‖X‖) :
    ∃ (s : ModelSpec) (Δ : JBModel s →ₗ[ℝ] selfAdjoint (E →L[ℂ] E))
      (Υ : selfAdjoint (E →L[ℂ] E) →ₗ[ℝ] JBModel s),
      s.albert = 0 ∧
      (∀ x : JBModel s, 0 ≤ Δ (x * x)) ∧ Δ 1 = 1 ∧
      (∀ X : selfAdjoint (E →L[ℂ] E), 0 ≤ X → ∃ y : JBModel s, Υ X = y * y) ∧ Υ 1 = 1 ∧
      (∀ X : selfAdjoint (E →L[ℂ] E),
        ‖((Δ (Υ X) : selfAdjoint (E →L[ℂ] E)) : E →L[ℂ] E) - Φ X‖ ≤ n3Const * η * ‖X‖) ∧
      (∀ x : JBModel s, ‖Υ (Δ x) - x‖ ≤ n3Const * η * ‖x‖) ∧
      (∀ x y : JBModel s, ‖Υ (jordanMul (Δ x) (Δ y)) - x * y‖ ≤ n3Const * η * ‖x‖ * ‖y‖) := by
  let h : Data Φ η := ⟨hpos, hunit, hdef⟩
  have hr : ∃ s : ModelSpec, s.albert = 0 ∧ Repairs (s := s) hpos (n3Const * η) := by
    rcases subsingleton_or_nontrivial E with hE | hE
    · exact emptyRepair h
    · obtain ⟨s, v, hv⟩ := rangeModel h hη
      obtain ⟨hsm, he, hd, hb⟩ := headlineSmall h hη hv
      have hs := noAlbert h he v hv hd
      exact ⟨s, hs, (suppliedSmall hsm hs).mono hb⟩
  obtain ⟨s, hs, D, L, hD, huD, hL, huL, hH, hJ, hm⟩ := hr
  refine ⟨s, D, L.comp (onSA hpos), hs, hD, huD, ?_, ?_, hH, hJ, hm⟩
  · exact fun X hX ↦ hL _ (hpos _ hX)
  · change L (onSA hpos 1) = 1
    have hu : onSA hpos 1 = 1 := Subtype.ext hunit
    rw [hu, huL]

/-- Every pair of positive unital legs obeys the factor-eight lower bound, (b). -/
theorem n3_lower_bound_main (Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)) (hpos : IsPositiveMap Φ)
    (hunit : Φ 1 = 1) (s : ModelSpec) (Δ : JBModel s →ₗ[ℝ] selfAdjoint (E →L[ℂ] E))
    (Υ : selfAdjoint (E →L[ℂ] E) →ₗ[ℝ] JBModel s)
    (hΔpos : ∀ x : JBModel s, 0 ≤ Δ (x * x)) (hΔunit : Δ 1 = 1)
    (hΥpos : ∀ X : selfAdjoint (E →L[ℂ] E), 0 ≤ X → ∃ y : JBModel s, Υ X = y * y)
    (hΥunit : Υ 1 = 1) {c : ℝ}
    (hH : ∀ X : selfAdjoint (E →L[ℂ] E),
      ‖((Δ (Υ X) : selfAdjoint (E →L[ℂ] E)) : E →L[ℂ] E) - Φ X‖ ≤ c * ‖X‖)
    (hJ : ∀ x : JBModel s, ‖Υ (Δ x) - x‖ ≤ c * ‖x‖) :
    ∀ X, ‖Φ (Φ X) - Φ X‖ ≤ n3LowerConst * c * ‖X‖ := by
  exact complexBound (Φ.comp Φ - Φ) (defectSA Φ hpos hunit s Δ Υ hΔpos hΔunit hΥpos hΥunit hH hJ)

end AlmostIdempotent
