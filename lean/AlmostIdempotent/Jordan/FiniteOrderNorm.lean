/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.SquareCone
public import AlmostIdempotent.Jordan.JBAlgebra
public import AlmostIdempotent.Jordan.Models.JordanNorm
public import Mathlib.Analysis.Normed.Group.Seminorm
public import Mathlib.Analysis.Normed.Module.FiniteDimension

/-!
# The finite order-unit norm

## Implementation notes

The group norm, normed space, and final JB algebra are named constructions. All operations
reduce to the input data (HOS 3.1.6–7).
-/

@[expose] public section

noncomputable section

open scoped NNReal

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [j : RealJordanAlgebra A] [One A]
  [hu : Std.LawfulIdentity (α := A) (· * ·) 1] [hd : FiniteDimensional ℝ A] [hr : IsFormallyReal A]
include hu hd hr

/-- Admissible order bounds in a spectral frame, HOS 3.1.7. -/
theorem admissible_diagonal_iff {n : ℕ} (F : Frame A n) (c : Fin n → ℝ) (t : ℝ) :
    let x := diagonal F.toOrthogonalSystem c
    (0 ≤ t ∧ IsSquare (t • 1 - x) ∧ IsSquare (t • 1 + x)) ↔
      0 ≤ t ∧ ∀ i, |c i| ≤ t := by
  sorry

/-- The order norm of a diagonal is the maximum absolute coefficient, HOS 3.1.7.
The supremum in the nonnegative reals includes the empty family. -/
theorem jordanNorm_diagonal {n : ℕ} (F : Frame A n) (c : Fin n → ℝ) :
    jordanNorm (diagonal F.toOrthogonalSystem c) =
      ((Finset.univ.sup fun i => ‖c i‖₊ : ℝ≥0) : ℝ) := by
  sorry

/-- The order bounds of a nonnegative radius characterize the finite closed norm ball,
HOS 3.1.7. -/
theorem jordanNorm_le_iff {t : ℝ} (ht : 0 ≤ t) (x : A) :
    jordanNorm x ≤ t ↔ IsSquare (t • 1 - x) ∧ IsSquare (t • 1 + x) := by
  sorry

/-- Every diagonal contraction is a convex combination of the sign symmetries in its own
spectral frame (HOS 2.9.4(iii), 3.1.7). -/
theorem diagonal_sign_convex {n : ℕ} (F : Frame A n) (c : Fin n → ℝ)
    (hc : jordanNorm (diagonal F.toOrthogonalSystem c) ≤ 1) :
    let sign := fun (s : Fin n → Bool) =>
      diagonal F.toOrthogonalSystem (fun i => if s i then 1 else -1)
    ∃ w : (Fin n → Bool) → ℝ, (∀ s, 0 ≤ w s) ∧ ∑ s, w s = 1 ∧
      (∀ s, sign s * sign s = 1) ∧ ∑ s, w s • sign s = diagonal F.toOrthogonalSystem c := by
  sorry

/-- Triangle inequality for the order gauge, HOS 3.1.6. -/
theorem jordanNorm_add_le (x y : A) : jordanNorm (x + y) ≤ jordanNorm x + jordanNorm y := by
  sorry

/-- Absolute homogeneity of the finite gauge, HOS 3.1.7. -/
theorem jordanNorm_smul (t : ℝ) (x : A) : jordanNorm (t • x) = |t| * jordanNorm x := by
  sorry

/-- The finite gauge separates points, HOS 3.1.7. -/
theorem eq_zero_of_jordanNorm {x : A} (h : jordanNorm x = 0) : x = 0 := by
  sorry

/-- The square norm law in a spectral frame, HOS 3.1.6. -/
theorem jordanNorm_sq (x : A) : jordanNorm (x * x) = jordanNorm x ^ 2 := by
  sorry

/-- Monotonicity of square norms in the finite order gauge, HOS 3.1.6. -/
theorem jordanNorm_sq_le (x y : A) : jordanNorm (x * x) ≤ jordanNorm (x * x + y * y) := by
  sorry

/-- Contractivity of the algebra product by order-unit polarization, HOS 3.1.6. -/
theorem jordanNorm_mul_le (x y : A) : jordanNorm (x * y) ≤ jordanNorm x * jordanNorm y := by
  sorry

/-- Additive group norm on the original carrier, HOS 3.1.7. -/
def finiteGroupNorm : AddGroupNorm A where
  toFun := jordanNorm
  map_zero' := by simpa using jordanNorm_smul (0 : ℝ) (0 : A)
  add_le' := jordanNorm_add_le
  neg' x := by simpa using jordanNorm_smul (-1 : ℝ) x
  eq_zero_of_map_eq_zero' _ := eq_zero_of_jordanNorm

/-- Real normed space with the finite order norm and original scalar action, HOS 3.1.7. -/
abbrev finiteNormedSpace :
    letI := (finiteGroupNorm (A := A)).toNormedAddCommGroup
    NormedSpace ℝ A := by
  letI := (finiteGroupNorm (A := A)).toNormedAddCommGroup
  exact { j.toModule with norm_smul_le := fun t x => (jordanNorm_smul t x).le }

/-- Complete JB algebra on the prescribed algebraic data, HOS 3.1.7. -/
abbrev finiteUnitalJB : UnitalJBAlgebra A := by
  letI := (finiteGroupNorm (A := A)).toNormedAddCommGroup
  letI := finiteNormedSpace (A := A)
  exact { j with
    toNormedAddCommGroup := inferInstance
    toNormedSpace := inferInstance
    toCompleteSpace := FiniteDimensional.completeSpace ℝ A
    norm_mul_le := jordanNorm_mul_le
    norm_sq := jordanNorm_sq
    norm_sq_le := jordanNorm_sq_le
    one := 1
    one_mul := Std.LawfulLeftIdentity.left_id
    mul_one := Std.LawfulRightIdentity.right_id }

example (x : A) : (finiteUnitalJB (A := A)).norm x = jordanNorm x := rfl
example : (finiteUnitalJB (A := A)).toModule = j.toModule := rfl

end AlmostIdempotent.RealJordanAlgebra
