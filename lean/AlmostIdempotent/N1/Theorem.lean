/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.JordanDefect
public import AlmostIdempotent.Approx.Defs

/-!
# Assembly of N1

## Implementation notes

The fixed headline quantifies over all finite dimensions. A negative pointwise defect
bound forces every ambient operator to vanish, and all the norm inequalities then reduce to zero.
-/

@[expose] public section

namespace AlmostIdempotent.N1

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

variable {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} {η : ℝ}

/-- The ordered approximate JB structure at the headline constant (n1-jordan QED). -/
theorem orderedApproxJB (h : Hypotheses Φ η) :
    IsOrderedApproxJB (n1Const * η) (rangeMul Φ) (rangeOne Φ) := by
  have hc : spectralConst * η ≤ n1Const * η :=
    mul_le_mul_of_nonneg_right (by norm_num [spectralConst, n1Const]) h.nonneg
  have hs : squareConst * η ≤ n1Const * η :=
    mul_le_mul_of_nonneg_right (by norm_num [squareConst, n1Const]) h.nonneg
  refine ⟨inferInstance, range_order_unit h, range_comm, range_unit_mul h, ?_, ?_, ?_,
    jordan_defect h⟩
  · intro x y
    exact (range_norm_mul_le h x y).trans
      (mul_le_mul_of_nonneg_right
        (mul_le_mul_of_nonneg_right (add_le_add_right hc 1) (norm_nonneg x)) (norm_nonneg y))
  · intro x
    exact (mul_le_mul_of_nonneg_right (sub_le_sub_left hs 1) (sq_nonneg ‖x‖)).trans
      (range_norm_square_ge h x)
  · intro x
    refine le_trans ?_ (range_square_order h x)
    change -((n1Const * η * ‖x‖ ^ 2) • (rangeOne Φ : B)) ≤
      -((spectralConst * η * ‖x‖ ^ 2) • (rangeOne Φ : B))
    rw [range_one_coe h]
    exact neg_le_neg (smul_le_smul_of_nonneg_right
      (mul_le_mul_of_nonneg_right hc (sq_nonneg ‖x‖)) zero_le_one)

end AlmostIdempotent.N1

namespace AlmostIdempotent

open N1

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

/-- The spectral projection and ordered 485η-JB range (n1-spectral, n1-jordan QED). -/
theorem n1_main (Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)) (hpos : IsPositiveMap Φ) (hunit : Φ 1 = 1)
    {η : ℝ} (hη : η ≤ n1Threshold) (hdef : ∀ X, ‖Φ (Φ X) - Φ X‖ ≤ η * ‖X‖) :
    (∀ X, spectralIdempotent Φ (spectralIdempotent Φ X) = spectralIdempotent Φ X) ∧
    spectralIdempotent Φ 1 = 1 ∧
    (∀ X, IsSelfAdjoint X → IsSelfAdjoint (spectralIdempotent Φ X)) ∧
    (∀ X, IsSelfAdjoint X → ‖spectralIdempotent Φ X - Φ X‖ ≤ 4 * η * ‖X‖) ∧
    (∀ X, IsSelfAdjoint X → spectralIdempotentSA Φ X = spectralIdempotent Φ X) ∧
    (rangeOne Φ : E →L[ℂ] E) = 1 ∧
    IsOrderedApproxJB (n1Const * η) (rangeMul Φ) (rangeOne Φ) := by
  by_cases hη₀ : 0 ≤ η
  · let h : Hypotheses Φ η := ⟨hpos, hunit, hη₀, hη, hdef⟩
    exact ⟨projection_idem h, projection_one h, projection_sa h, projection_sub_le h,
      projectionSA_eq h, range_one_coe h, orderedApproxJB h⟩
  · have hzero (X : E →L[ℂ] E) : X = 0 := by
      by_contra hn
      exact (not_lt_of_ge ((norm_nonneg _).trans (hdef X)))
        (mul_neg_of_neg_of_pos (lt_of_not_ge hη₀) (norm_pos_iff.mpr hn))
    let _ : Subsingleton (E →L[ℂ] E) := ⟨fun X Y ↦ (hzero X).trans (hzero Y).symm⟩
    let h : Hypotheses Φ 0 :=
      ⟨hpos, hunit, le_rfl, by norm_num [n1Threshold], fun X ↦ by simp [hzero X]⟩
    have hz (x : rangeAlgebra Φ) : ‖x‖ = 0 := by rw [Subsingleton.elim x 0, norm_zero]
    refine ⟨projection_idem h, projection_one h, projection_sa h, ?_, projectionSA_eq h,
      range_one_coe h, inferInstance, range_order_unit h, range_comm, range_unit_mul h,
      ?_, ?_, ?_, ?_⟩
    · intro X _
      simp [hzero X]
    · intro x y
      simp [hz]
    · intro x
      simp [hz]
    · intro x
      exact (Subsingleton.elim _ _).le
    · intro x y
      simp [hz]

end AlmostIdempotent
