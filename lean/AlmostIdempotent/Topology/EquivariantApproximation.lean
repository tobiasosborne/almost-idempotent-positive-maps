/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Topology.CollarApproximation
public import Mathlib.Topology.MetricSpace.Thickening

/-!
# Equivariant matrix approximation

## Implementation notes

We use a single even denominator for all entries before averaging the two
translates. The tolerance for invertibility is uniform on the compact boundary.
-/

@[expose] public section

namespace EquivariantKTheory.LoopCollar

open Polynomial

variable {d k : ℕ}

/-- A uniform entrywise perturbation tolerance on the boundary of the symbol. -/
theorem exists_det_tolerance (S : SignSymbol (d + 1) k) :
    ∃ ε : ℝ, 0 < ε ∧ ∀ x, ‖x‖ = 1 → ∀ A : Matrix (Fin k) (Fin k) ℂ,
      (∀ i j, ‖A i j - S.matrix x i j‖ < ε) → A.det ≠ 0 := by
  let _ : MetricSpace (Matrix (Fin k) (Fin k) ℂ) :=
    (inferInstance : MetricSpace (Fin k → Fin k → ℂ))
  let s := Metric.sphere (0 : Fin (d + 1) → ℂ) 1
  have hc : IsCompact (S.matrix '' s) := (isCompact_sphere _ _).image_of_continuousOn
    (S.continuousOn.mono Metric.sphere_subset_closedBall)
  have ho : IsOpen {A : Matrix (Fin k) (Fin k) ℂ | A.det ≠ 0} :=
    isOpen_ne_fun continuous_id.matrix_det continuous_const
  obtain ⟨ε, hε, h⟩ := hc.exists_thickening_subset_open ho (by
    rintro _ ⟨x, hx, rfl⟩
    exact S.det_ne_zero x (by simpa [s] using hx))
  refine ⟨ε, hε, fun x hx A hA => h (Metric.mem_thickening_iff.mpr ⟨S.matrix x,
    ⟨x, by simpa [s] using hx, rfl⟩, ?_⟩)⟩
  apply (dist_pi_lt_iff hε).mpr
  intro i
  exact (dist_pi_lt_iff hε).mpr fun j => by simpa [dist_eq_norm] using hA i j

/-- Average with the signed antipodal translate. -/
noncomputable def average (e u v : ℂ) := (2 : ℂ)⁻¹ * (u + e * v)

/-- The average retains a strict approximation tolerance around an equivariant target. -/
theorem norm_average_sub_lt {e u v a : ℂ} {ε : ℝ} (he : e = 1 ∨ e = -1)
    (hu : ‖u - a‖ < ε) (hv : ‖v - e * a‖ < ε) : ‖average e u v - a‖ < ε := by
  have he₂ : e * e = 1 := he.elim (fun h => by simp [h]) (fun h => by simp [h])
  have he₁ : ‖e‖ = 1 := he.elim (fun h => by simp [h]) (fun h => by simp [h])
  have h : average e u v - a = (2 : ℂ)⁻¹ * ((u - a) + e * (v - e * a)) := by
    unfold average
    linear_combination (norm := ring) a / 2 * (he₂)
  rw [h, norm_mul, norm_inv, Complex.norm_ofNat]
  have := norm_add_le (u - a) (e * (v - e * a))
  rw [norm_mul, he₁, one_mul] at this
  linarith

/-- Polynomial averaging intertwines base negation and variable negation. -/
noncomputable def averagePoly (q : (Coeff d)[X]) (e : ℂ) (x : Fin d → ℂ) : ℂ[X] :=
  C (2 : ℂ)⁻¹ * (q.map (atBase x) + C e * (q.map (atBase (-x))).comp (C (-1) * X))

/-- The averaged polynomial evaluates to the two-point average. -/
theorem eval_averagePoly (q : (Coeff d)[X]) (e : ℂ) (x : Fin d → ℂ) (z : ℂ) :
    (averagePoly q e x).eval z = average e (q.eval₂ (atBase x) z) (q.eval₂ (atBase (-x)) (-z)) := by
  simp [averagePoly, average, eval_comp, eval_map]

/-- Every coefficient of the average varies continuously on the base. -/
theorem continuous_coeff_averagePoly (q : (Coeff d)[X]) (e : ℂ) (j : ℕ) :
    Continuous fun x => (averagePoly q e x).coeff j := by
  simp only [averagePoly, coeff_C_mul, coeff_add, comp_C_mul_X_coeff, coeff_map]
  exact continuous_const.mul ((q.coeff j).continuous.add
    (continuous_const.mul (((q.coeff j).continuous.comp continuous_neg).mul continuous_const)))

/-- Averaging does not raise the uniform degree bound. -/
theorem natDegree_averagePoly_le (q : (Coeff d)[X]) (e : ℂ) (x : Fin d → ℂ) :
    (averagePoly q e x).natDegree ≤ q.natDegree := by
  apply (natDegree_C_mul_le ..).trans
  apply natDegree_add_le_of_degree_le
  · exact natDegree_map_le
  · apply (natDegree_C_mul_le ..).trans
    apply natDegree_comp_le.trans
    simpa using (natDegree_map_le (p := q) (f := atBase (-x)))

/-- Equivariance holds for all polynomial arguments. -/
theorem averagePoly_neg (q : (Coeff d)[X]) {e : ℂ} (he : e = 1 ∨ e = -1)
    (x : Fin d → ℂ) (z : ℂ) :
    (averagePoly q e (-x)).eval (-z) = e * (averagePoly q e x).eval z := by
  rcases he with rfl | rfl <;> simp [eval_averagePoly, average] <;> ring

end EquivariantKTheory.LoopCollar
