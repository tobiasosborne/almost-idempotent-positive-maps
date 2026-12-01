/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.FunctionalCalculus.Closure
public import Mathlib.Algebra.QuadraticAlgebra.Basic
public import Mathlib.Analysis.CStarAlgebra.GelfandDuality
public import Mathlib.Analysis.Normed.Group.Seminorm

/-!
# Complexification of the associative JB subalgebra

## Implementation notes

Mathlib’s quadratic extension with root of −1 supplies multiplication and conjugation. HOS
3.2.2 supplies the analytic norm.
-/

@[expose] public section

noncomputable section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [UnitalJBAlgebra A]

/-- The extension C(a)[i] with i² = −1 (HOS 3.2.2). -/
abbrev Complexified (a : A) := QuadraticAlgebra (closedGenerated a) (-1) 0

/-- Scalar embedding of the complex numbers, HOS 3.2.2. -/
def complexScalars (a : A) : ℂ →+* Complexified a where
  toFun z := ⟨algebraMap ℝ _ z.re, algebraMap ℝ _ z.im⟩
  map_zero' := by ext <;> simp
  map_one' := by
    apply QuadraticAlgebra.ext <;> simp [QuadraticAlgebra.re_one, QuadraticAlgebra.im_one]
  map_add' x y := by ext <;> simp
  map_mul' x y := by
    apply QuadraticAlgebra.ext <;> simp [Complex.mul_re, Complex.mul_im, sub_eq_add_neg]

/-- The HOS norm on the complexification, equation (3.2). -/
def complexNorm {a : A} (z : Complexified a) : ℝ :=
  Real.sqrt ‖z.re * z.re + z.im * z.im‖

/-- Coordinate estimates giving the product topology, HOS (3.2). -/
theorem complexNorm_bounds {a : A} (z : Complexified a) :
    max ‖z.re‖ ‖z.im‖ ≤ complexNorm z ∧ complexNorm z ≤ ‖z.re‖ + ‖z.im‖ := by
  sorry

/-- Submultiplicativity by the two-square identity, HOS 3.2.2. -/
theorem complexNorm_mul {a : A} (z w : Complexified a) :
    complexNorm (z * w) ≤ complexNorm z * complexNorm w := by
  sorry

/-- Triangle inequality by bounding the real part of z* w, HOS 3.2.2. -/
theorem complexNorm_add {a : A} (z w : Complexified a) :
    complexNorm (z + w) ≤ complexNorm z + complexNorm w := by
  sorry

/-- The norm of the complex scalar action, HOS 3.2.2. -/
theorem complexNorm_scalar {a : A} (t : ℂ) (z : Complexified a) :
    complexNorm (complexScalars a t * z) = ‖t‖ * complexNorm z := by
  sorry

/-- The C*-identity for conjugation on the quadratic extension, HOS 3.2.2. -/
theorem complexNorm_star_mul {a : A} (z : Complexified a) :
    complexNorm (star z * z) = complexNorm z * complexNorm z := by
  sorry

/-- The additive group norm of HOS 3.2.2. -/
def complexGroupNorm (a : A) : AddGroupNorm (Complexified a) where
  toFun := complexNorm
  map_zero' := by simp [complexNorm]
  add_le' := complexNorm_add
  neg' z := by simp [complexNorm]
  eq_zero_of_map_eq_zero' z hz := by
    have h := (complexNorm_bounds z).1
    rw [hz, max_le_iff] at h
    exact QuadraticAlgebra.ext (norm_le_zero_iff.mp h.1) (norm_le_zero_iff.mp h.2)

/-- The normed ring of complexified functions, HOS 3.2.2. -/
instance (a : A) : NormedCommRing (Complexified a) where
  __ := (inferInstance : CommRing (Complexified a))
  __ := (complexGroupNorm a).toNormedAddCommGroup
  norm_mul_le := complexNorm_mul

/-- Completeness via the coordinate estimates in HOS (3.2). -/
theorem complexified_complete (a : A) : CompleteSpace (Complexified a) := by
  sorry

/-- The complex C*-algebra to which the Gelfand representation applies, HOS 3.2.2. -/
instance (a : A) : CommCStarAlgebra (Complexified a) where
  __ := (inferInstance : NormedCommRing (Complexified a))
  __ := (inferInstance : StarRing (Complexified a))
  toAlgebra := (complexScalars a).toAlgebra
  toCompleteSpace := complexified_complete a
  norm_smul_le t z := (complexNorm_scalar t z).le
  norm_mul_self_le z := (complexNorm_star_mul z).ge
  star_smul t z := by
    change star (complexScalars a t * z) = complexScalars a (star t) * star z
    rw [star_mul, mul_comm]
    congr 1
    ext <;> simp [complexScalars]

end AlmostIdempotent.RealJordanAlgebra
