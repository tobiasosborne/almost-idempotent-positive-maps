/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.AlgebraicTopology.EquivariantKTheory.SignSymbol
public import Mathlib.Topology.ContinuousMap.StoneWeierstrass

/-!
# Flattening the last circle of a polydisk

## Implementation notes

On the inner half of the base the circle has full radius. On the outer
half the base is rescaled onto its boundary and the circle shrinks linearly.
-/

@[expose] public section

namespace EquivariantKTheory.LoopCollar

/-- The parameter space of the symbol. -/
noncomputable abbrev Disk (d : ℕ) := Metric.closedBall (0 : Fin d → ℂ) 1

variable {d : ℕ}

/-- The rescaled base coordinate. -/
noncomputable def base (x : Fin d → ℂ) := (max (1 / 2 : ℝ) ‖x‖)⁻¹ • x

/-- Radius in the distinguished complex coordinate. -/
noncomputable def radius (x : Fin d → ℂ) : ℝ := min 1 (2 * (1 - ‖x‖))

/-- The base coordinate rescaling is continuous, including at the origin. -/
theorem continuous_base : Continuous (base (d := d)) := by
  unfold base
  apply Continuous.smul (f := fun x : Fin d → ℂ => (max (1 / 2 : ℝ) ‖x‖)⁻¹) _ continuous_id'
  apply Continuous.inv₀ (continuous_const.max continuous_norm)
  intro x
  exact ne_of_gt ((by norm_num : (0 : ℝ) < 1 / 2).trans_le (le_max_left _ _))

/-- Continuity of the shrinking radius. -/
theorem continuous_radius : Continuous (radius (d := d)) := by unfold radius; fun_prop

/-- A point on the circle over the base parameter, in ambient coordinates. -/
noncomputable def point (x : Fin d → ℂ) (z : ℂ) : Fin (d + 1) → ℂ :=
  Fin.cons (radius x * z) (base x)

/-- Flattening commutes with the antipodal action. -/
theorem point_neg (x : Fin d → ℂ) (z : ℂ) : point (-x) (-z) = -point x z := by
  funext i
  refine Fin.cases ?_ (fun j => ?_) i <;> simp [point, radius, base]

/-- At the outer boundary the point is independent of the last coordinate. -/
theorem point_boundary (x : Fin d → ℂ) (hx : ‖x‖ = 1) (z : ℂ) :
    point x z = point x 1 := by simp [point, radius, hx]

/-- Every flattened circle lies on the boundary of the original polydisk. -/
theorem norm_point {x : Fin d → ℂ} (hx : ‖x‖ ≤ 1) {z : ℂ} (hz : ‖z‖ = 1) :
    ‖point x z‖ = 1 := by
  have hm : 0 < max (1 / 2 : ℝ) ‖x‖ := lt_of_lt_of_le (by norm_num) (le_max_left _ _)
  have hr : 0 ≤ radius x := le_min (by norm_num) (mul_nonneg (by norm_num) (sub_nonneg.mpr hx))
  have hb : ‖base x‖ = ‖x‖ / max (1 / 2 : ℝ) ‖x‖ := by
    simp [base, norm_smul, Real.norm_eq_abs, div_eq_inv_mul]
  have hc : ‖(radius x : ℂ) * z‖ = radius x := by simp [hz, abs_of_nonneg hr]
  apply le_antisymm
  · apply (pi_norm_le_iff_of_nonneg (by norm_num)).mpr
    intro i
    refine Fin.cases ?_ (fun j => ?_) i
    · change ‖(radius x : ℂ) * z‖ ≤ 1
      rw [hc]
      exact min_le_left ..
    · exact (norm_le_pi_norm (base x) j).trans (hb.le.trans ((div_le_one hm).mpr (le_max_right ..)))
  · rcases le_total ‖x‖ (1 / 2 : ℝ) with h | h
    · have h' := norm_le_pi_norm (point x z) 0
      simpa [point, hz, radius, min_eq_left (by linarith : 1 ≤ 2 * (1 - ‖x‖))] using h'
    · have h' : ‖base x‖ ≤ ‖point x z‖ :=
        (pi_norm_le_iff_of_nonneg (norm_nonneg _)).mpr fun j =>
          norm_le_pi_norm (point x z) j.succ
      rw [hb, max_eq_right h, div_self (by linarith : ‖x‖ ≠ 0)] at h'
      exact h'

/-- The flattened point as an element of the closed polydisk. -/
noncomputable def diskPoint (x : Fin d → ℂ) (hx : ‖x‖ ≤ 1) (z : ℂ) (hz : ‖z‖ = 1) :
    Disk (d + 1) := ⟨point x z, by simp [norm_point hx hz]⟩

end EquivariantKTheory.LoopCollar
