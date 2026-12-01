/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
public import Mathlib.Analysis.InnerProductSpace.Rayleigh
public import Mathlib.Analysis.InnerProductSpace.Adjoint
public import Mathlib.Analysis.Normed.Module.Normalize

/-!
# Gram operator estimates for an approximate norm composition

The unit-sphere hypothesis bounds the symmetric Gram defect by its Rayleigh
quotients. Polarizing the first variable at two orthogonal unit inputs bounds
the sum of the two cross Gram operators.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped RealInnerProductSpace
open NormedSpace

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

/-- The norm defect of a bilinear map is homogeneous of bidegree one. -/
theorem norm_bilinear_normalize (B : Product V) (x y : V) :
    ‖B x y‖ = ‖x‖ * ‖y‖ * ‖B (NormedSpace.normalize x) (NormedSpace.normalize y)‖ := by
  calc
    ‖B x y‖ = ‖B (‖x‖ • NormedSpace.normalize x) (‖y‖ • NormedSpace.normalize y)‖ := by simp
    _ = _ := by
      simp only [map_smul, LinearMap.smul_apply, norm_smul, norm_norm]
      ring

/-- All-input version of the unit-sphere squared-norm error. -/
theorem tensor_squared_residual (B : Product V) {u : ℝ}
    (hb : ∀ x y, ‖x‖ = 1 → ‖y‖ = 1 → |‖B x y‖ ^ 2 - 1| ≤ u) (x y : V) :
    |‖B x y‖ ^ 2 - ‖x‖ ^ 2 * ‖y‖ ^ 2| ≤ u * ‖x‖ ^ 2 * ‖y‖ ^ 2 := by
  by_cases hx : x = 0
  · simp [hx]
  by_cases hy : y = 0
  · simp [hy]
  have h := hb _ _ (norm_normalize hx) (norm_normalize hy)
  rw [norm_bilinear_normalize B x y, mul_pow, mul_pow, ← mul_sub_one, abs_mul,
    abs_of_nonneg (by positivity : 0 ≤ ‖x‖ ^ 2 * ‖y‖ ^ 2)]
  calc
    _ ≤ (‖x‖ ^ 2 * ‖y‖ ^ 2) * u := by gcongr
    _ = _ := by ring

variable [FiniteDimensional ℝ V]

/-- Continuous Gram operator bound for each fixed input. -/
theorem tensor_gram_bound (B : Product V) {u : ℝ} (hu : 0 ≤ u)
    (hb : ∀ x y, ‖x‖ = 1 → ‖y‖ = 1 → |‖B x y‖ ^ 2 - 1| ≤ u) (x : V) :
    let A := (B x).toContinuousLinearMap
    ‖star A * A - ‖x‖ ^ 2 • 1‖ ≤ u * ‖x‖ ^ 2 := by
  let A := (B x).toContinuousLinearMap
  let T := star A * A - ‖x‖ ^ 2 • 1
  have hs : T.IsSymmetric := T.isSelfAdjoint_iff_isSymmetric.mp (by
    dsimp [IsSelfAdjoint, T]
    simp)
  change ‖T‖ ≤ _
  rw [T.norm_eq_iSup_rayleighQuotient hs]
  apply ciSup_le
  intro y
  by_cases hy : y = 0
  · simpa [ContinuousLinearMap.rayleighQuotient, hy] using mul_nonneg hu (sq_nonneg ‖x‖)
  have hh := tensor_squared_residual B hb x y
  have he : T.rayleighQuotient y = (‖B x y‖ ^ 2 - ‖x‖ ^ 2 * ‖y‖ ^ 2) / ‖y‖ ^ 2 := by
    change ⟪(star A * A) y - ‖x‖ ^ 2 • y, y⟫ / ‖y‖ ^ 2 = _
    rw [inner_sub_left, real_inner_smul_left, real_inner_self_eq_norm_sq]
    congr 2
    exact (A.apply_norm_sq_eq_inner_adjoint_left y).symm
  rw [he, abs_div, abs_of_nonneg (sq_nonneg ‖y‖), div_le_iff₀ (pow_pos (norm_pos_iff.mpr hy) 2)]
  exact hh

/-- Polarization at orthogonal unit inputs bounds the mixed Gram operator. -/
theorem tensor_gram_cross (B : Product V) {u : ℝ} (hu : 0 ≤ u)
    (hb : ∀ x y, ‖x‖ = 1 → ‖y‖ = 1 → |‖B x y‖ ^ 2 - 1| ≤ u)
    {x y : V} (hx : ‖x‖ = 1) (hy : ‖y‖ = 1) (hxy : ⟪x, y⟫ = 0) :
    let A := (B x).toContinuousLinearMap
    let D := (B y).toContinuousLinearMap
    ‖star A * D + star D * A‖ ≤ 2 * u := by
  let A := (B x).toContinuousLinearMap
  let D := (B y).toContinuousLinearMap
  have hp := tensor_gram_bound B hu hb (x + y)
  have hm := tensor_gram_bound B hu hb (x - y)
  have hp₂ : ‖x + y‖ ^ 2 = 2 := by
    norm_num [norm_add_sq_real, hx, hy, hxy]
  have hm₂ : ‖x - y‖ ^ 2 = 2 := by
    norm_num [norm_sub_sq_real, hx, hy, hxy]
  dsimp only at hp hm
  rw [hp₂, map_add, map_add] at hp
  rw [hm₂, map_sub, map_sub] at hm
  let P := star (A + D) * (A + D) - (2 : ℝ) • 1
  let M := star (A - D) * (A - D) - (2 : ℝ) • 1
  have hid : (2 : ℝ) • (star A * D + star D * A) = P - M := by
    simp only [P, M, star_add, star_sub, add_mul, sub_mul, mul_add, mul_sub, two_smul]
    abel
  have h := norm_sub_le P M
  rw [← hid, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)] at h
  change ‖P‖ ≤ _ at hp
  change ‖M‖ ≤ _ at hm
  change ‖star A * D + star D * A‖ ≤ _
  linarith

end AlmostIdempotent.N2
