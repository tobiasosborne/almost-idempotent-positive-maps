/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.Normed.Operator.Bilinear
import Mathlib.Tactic.Module
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith

/-!
# Norm bound for symmetric real bilinear maps from the diagonal

## Implementation notes

Polarize first on the unit ball, then rescale each nonzero argument separately.
-/

@[expose] public section

namespace LinearMap

/-- Real polarization transfers the bound on repeated inputs to two independent inputs. -/
theorem norm_le_two_mul_of_diagonal {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    [NormedAddCommGroup F] [NormedSpace ℝ F] (P : E →ₗ[ℝ] E →ₗ[ℝ] F)
    (hs : ∀ x y, P x y = P y x) {c : ℝ} (hc : 0 ≤ c)
    (h : ∀ x, ‖P x x‖ ≤ c * ‖x‖ * ‖x‖) (x y : E) :
    ‖P x y‖ ≤ 2 * c * ‖x‖ * ‖y‖ := by
  have ball (a b : E) (ha : ‖a‖ ≤ 1) (hb : ‖b‖ ≤ 1) : ‖P a b‖ ≤ 2 * c := by
    have eq : (4 : ℝ) • P a b = P (a + b) (a + b) - P (a - b) (a - b) := by
      simp only [map_add, map_sub, LinearMap.add_apply, LinearMap.sub_apply, hs b a]
      module
    have bound (z : E) (hz : ‖z‖ ≤ 2) : ‖P z z‖ ≤ c * 2 * 2 := (h z).trans (by gcongr)
    have h₁ := bound (a + b) ((norm_add_le _ _).trans (by linarith))
    have h₂ := bound (a - b) ((norm_sub_le _ _).trans (by linarith))
    have ht := norm_sub_le (P (a + b) (a + b)) (P (a - b) (a - b))
    rw [← eq, norm_smul] at ht
    rw [show ‖(4 : ℝ)‖ = 4 by norm_num] at ht
    linarith
  by_cases hx : x = 0
  · simp [hx]
  by_cases hy : y = 0
  · simp [hy]
  have nx := norm_pos_iff.mpr hx
  have ny := norm_pos_iff.mpr hy
  have k := ball (‖x‖⁻¹ • x) (‖y‖⁻¹ • y)
    (by simp [norm_smul, nx.ne'])
    (by simp [norm_smul, ny.ne'])
  simp only [map_smul, LinearMap.smul_apply, norm_smul, Real.norm_eq_abs,
    abs_inv, abs_norm] at k
  field_simp [nx.ne', ny.ne'] at k
  linarith

end LinearMap
