/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Constants
public import AlmostIdempotent.Jordan.Models.Instances

/-!
# Restricting approximate range isomorphisms to a summand

## Implementation notes

Zero all the other coordinates, including the other exceptional coordinates. In the reverse
direction the product error incurs the inverse norm bound three times.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

/-- Linear insertion in the exceptional component, with zero in the other blocks. -/
noncomputable def insertAlbert {s : ModelSpec} (i : Fin s.albert) :
    Albert →ₗ[ℝ] JBModel s :=
  LinearMap.prod 0 (LinearMap.prod 0 (LinearMap.prod 0 (LinearMap.prod 0
    (LinearMap.single ℝ (fun _ : Fin s.albert ↦ Albert) i))))

/-- The supremum norm of the inserted vector is its original norm. -/
theorem insertAlbert_norm {s : ModelSpec} (i : Fin s.albert) (x : Albert) :
    ‖insertAlbert i x‖ = ‖x‖ := by
  change ‖((0, 0, 0, 0, Pi.single i x) : JBModel s)‖ = _
  simp [Pi.norm_single]
  rfl

/-- Products of vectors supported at one coordinate are supported there as well. -/
theorem insertAlbert_mul {s : ModelSpec} (i : Fin s.albert) (x y : Albert) :
    insertAlbert i (x * y) = insertAlbert i x * insertAlbert i y := by
  change ((0, 0, 0, 0, Pi.single i (x * y)) : JBModel s) =
    (0, 0, 0, 0, Pi.single i x) * (0, 0, 0, 0, Pi.single i y)
  simp only [Prod.mk_mul_mk, zero_mul, Prod.mk.injEq, true_and]
  funext j
  by_cases h : j = i
  · subst j; simp
  · simp [Pi.single_eq_of_ne h]

/-- Threshold arithmetic shared by the forward and reverse restrictions. -/
theorem albertDelta_bounds : albertDelta ≤ 1 / 2 ∧ albertDelta ≤ albertGamma := by
  norm_num [albertDelta, albertGamma]

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

/-- At the exclusion threshold, both directions have distortion at most two and the inverse
product error is at most the Glennie tolerance. -/
theorem inverseAlbertBounds {Φ : Op E →ₗ[ℂ] Op E} {s : ModelSpec} {δ : ℝ}
    (w : rangeAlgebra Φ ≃ₗ[ℝ] JBModel s)
    (hw : IsApproxIncl δ (fun x y ↦ rangeMul Φ x y) (rangeOne Φ) (· * ·) 1 w.toLinearMap)
    (h₀ : 0 ≤ δ) (hd : δ ≤ albertDelta) :
    (∀ a, ‖a‖ / 2 ≤ ‖w.symm a‖) ∧ (∀ a, ‖w.symm a‖ ≤ 2 * ‖a‖) ∧
    ∀ a b, ‖rangeMul Φ (w.symm a) (w.symm b) - w.symm (a*b)‖ ≤ albertGamma * ‖a‖ * ‖b‖ := by
  have hhalf := hd.trans albertDelta_bounds.1
  have hlo (a : JBModel s) : ‖a‖ / 2 ≤ ‖w.symm a‖ := by
    have hu := hw.norm_le (w.symm a)
    simp only [LinearEquiv.coe_coe, LinearEquiv.apply_symm_apply] at hu
    nlinarith [mul_nonneg (show 0 ≤ 1 - δ by linarith) (norm_nonneg (w.symm a))]
  have hup (a : rangeAlgebra Φ) : ‖a‖ ≤ 2 * ‖w a‖ := by
    have hge := hw.norm_ge a
    change (1 - δ) * ‖a‖ ≤ ‖w a‖ at hge
    nlinarith [mul_nonneg (sub_nonneg.mpr hhalf) (norm_nonneg a)]
  have hinv (a : JBModel s) : ‖w.symm a‖ ≤ 2 * ‖a‖ := by simpa using hup (w.symm a)
  refine ⟨hlo, hinv, fun a b ↦ ?_⟩
  have hm := hw.map_mul (w.symm a) (w.symm b)
  simp only [LinearEquiv.coe_coe, LinearEquiv.apply_symm_apply] at hm
  rw [norm_sub_rev] at hm
  calc
    _ ≤ 2 * ‖w (rangeMul Φ (w.symm a) (w.symm b) - w.symm (a * b))‖ := hup _
    _ ≤ 2 * (δ * ‖w.symm a‖ * ‖w.symm b‖) := by
      rw [show w (rangeMul Φ (w.symm a) (w.symm b) - w.symm (a*b)) =
          w (rangeMul Φ (w.symm a) (w.symm b)) - a*b by
        exact (w.toLinearMap.map_sub _ _).trans (congrArg (_ - ·) (w.apply_symm_apply _))]
      exact mul_le_mul_of_nonneg_left hm (by norm_num)
    _ ≤ 2 * (δ * (2 * ‖a‖) * (2 * ‖b‖)) := by gcongr <;> apply hinv
    _ = 8 * δ * ‖a‖ * ‖b‖ := by ring
    _ ≤ _ := by gcongr; unfold albertDelta at hd; linarith

end AlmostIdempotent.Factorization
