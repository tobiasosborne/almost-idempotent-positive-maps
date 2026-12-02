/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Coordinates
public import AlmostIdempotent.Jordan.Models.Instances
public import Mathlib.Analysis.Quaternion

/-!
# Supported linear inclusions of complex and quaternion blocks

## Implementation notes

The product norm computes the norm of the coordinate inclusion. Both cycle legs use
the same isometric Jordan inclusion and the same scalar norm-square identity.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

open scoped Quaternion

variable {s : ModelSpec}

/-- Real-linear inclusion of a complex block. -/
noncomputable def complexInsertLinear (i : Fin s.complex.length) :
    HermMat ℂ (s.complex.get i) →ₗ[ℝ] JBModel s :=
  let single := LinearMap.single ℝ
    (fun j : Fin s.complex.length ↦ HermMat ℂ (s.complex.get j)) i
  LinearMap.prod 0 (LinearMap.prod 0 (single.prod 0))

/-- The supported complex inclusion is isometric for the product norm. -/
theorem complexInsertLinear_norm (i : Fin s.complex.length) (x : HermMat ℂ (s.complex.get i)) :
    ‖complexInsertLinear i x‖ = ‖x‖ := by
  change ‖((0, 0, Pi.single i x, 0, 0) : JBModel s)‖ = _
  simp [Prod.norm_def, Pi.norm_single]
  rfl

/-- The supported complex inclusion preserves Jordan products. -/
theorem complexInsertLinear_mul (i : Fin s.complex.length)
    (x y : HermMat ℂ (s.complex.get i)) :
    complexInsertLinear i (x * y) = complexInsertLinear i x * complexInsertLinear i y := by
  have he (x : HermMat ℂ (s.complex.get i)) :
      complexInsertLinear i x = (0, 0, Pi.single i x, 0, 0) := rfl
  simp only [he, Pi.single_mul, Prod.mk_mul_mk, zero_mul]

/-- The complex squared norm as a scalar in the coefficient algebra. -/
theorem complexStarSquare (z : ℂ) : star z * z = algebraMap ℝ ℂ (‖z‖ ^ 2) := by
  simpa [Complex.star_def] using Complex.conj_mul' z

/-- Real-linear inclusion of a quaternion block. -/
noncomputable def quaternionInsertLinear (i : Fin s.quaternion.length) :
    HermMat ℍ[ℝ] (s.quaternion.get i) →ₗ[ℝ] JBModel s :=
  let single := LinearMap.single ℝ
    (fun j : Fin s.quaternion.length ↦ HermMat ℍ[ℝ] (s.quaternion.get j)) i
  LinearMap.prod 0 (LinearMap.prod 0 (LinearMap.prod 0 (single.prod 0)))

/-- The supported quaternion inclusion is isometric for the product norm. -/
theorem quaternionInsertLinear_norm (i : Fin s.quaternion.length)
    (x : HermMat ℍ[ℝ] (s.quaternion.get i)) :
    ‖quaternionInsertLinear i x‖ = ‖x‖ := by
  change ‖((0, 0, 0, Pi.single i x, 0) : JBModel s)‖ = _
  simp [Prod.norm_def, Pi.norm_single]
  rfl

/-- The supported quaternion inclusion preserves Jordan products. -/
theorem quaternionInsertLinear_mul (i : Fin s.quaternion.length)
    (x y : HermMat ℍ[ℝ] (s.quaternion.get i)) :
    quaternionInsertLinear i (x * y) = quaternionInsertLinear i x * quaternionInsertLinear i y := by
  have he (x : HermMat ℍ[ℝ] (s.quaternion.get i)) :
      quaternionInsertLinear i x = (0, 0, 0, Pi.single i x, 0) := rfl
  simp only [he, Pi.single_mul, Prod.mk_mul_mk, zero_mul]

/-- The quaternion squared norm as a scalar in the coefficient algebra. -/
theorem quaternionStarSquare (z : ℍ[ℝ]) : star z * z = algebraMap ℝ ℍ[ℝ] (‖z‖ ^ 2) := by
  rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, sq]
  rfl

end AlmostIdempotent.Factorization
