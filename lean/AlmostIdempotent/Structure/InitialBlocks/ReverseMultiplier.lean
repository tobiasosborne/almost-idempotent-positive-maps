/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Tactic.Linarith

/-!
# Reverse multipliers in the triangle

## Implementation notes

Pull an output back through the uncorrected forward multiplier. Cancellation then compares
its preimage with the reverse product, and the isometry of the corrected multiplier compares
the same preimage with the conjugate product.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] [FiniteDimensional ℝ V]

/-- At a unit input, a forward approximation and reverse cancellation give an approximation
to the inverse of the exact isometry, with error at most three times the forward tolerance. -/
theorem triangle_reverse_multiplier (B C : Module.End ℝ V) (M : V ≃ₗᵢ[ℝ] V)
    {δ η : ℝ} (hδ : 0 ≤ δ) (hs : δ ≤ 1 / 2) (hη : η ≤ δ / 2)
    (forward : ∀ y, ‖B y - M y‖ ≤ δ * ‖y‖)
    (cancel : ∀ y, ‖C (B y) - y‖ ≤ η * ‖y‖) (z : V) :
    ‖C z - M.symm z‖ ≤ 3 * δ * ‖z‖ := by
  have lower (y : V) : ‖y‖ ≤ 2 * ‖B y‖ := by
    have H := norm_sub_norm_le (M y) (B y)
    rw [M.norm_map, norm_sub_rev] at H
    linarith [forward y, mul_le_mul_of_nonneg_right hs (norm_nonneg y)]
  have inj : Function.Injective B := (injective_iff_map_eq_zero _).2 fun y hy ↦
    norm_eq_zero.mp (le_antisymm (by simpa [hy] using lower y) (norm_nonneg _))
  obtain ⟨y, rfl⟩ := (LinearEquiv.ofInjectiveEndo B inj).surjective z
  have diff : ‖y - M.symm (B y)‖ = ‖B y - M y‖ := by
    rw [← M.norm_map (y - M.symm (B y)), map_sub, M.apply_symm_apply, norm_sub_rev]
  have H := norm_sub_le_norm_sub_add_norm_sub (C (B y)) y (M.symm (B y))
  rw [diff] at H
  change ‖C (B y) - M.symm (B y)‖ ≤ 3 * δ * ‖B y‖
  linarith [forward y, cancel y, mul_le_mul_of_nonneg_right hη (norm_nonneg y),
    mul_le_mul_of_nonneg_left (lower y) hδ]

end AlmostIdempotent.N2
