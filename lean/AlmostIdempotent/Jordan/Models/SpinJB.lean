/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.JBAlgebra
public import AlmostIdempotent.Jordan.Models.SpinFactor
import Mathlib.Tactic.Module

/-!
# The unital JB laws for spin factors

## Implementation notes

The scalar part of each square dominates the norm of its vector part. This bound offsets
any loss from cancellation in the vector part of a sum of squares. Completeness follows
from finite dimensionality via the linear equivalence with `ℝ × EuclideanSpace ℝ (Fin m)`.
-/

@[expose] public section

namespace AlmostIdempotent.SpinFactor

variable {m : ℕ}

/-- The scalar part of `(a, v)²` is `a² + ‖v‖²`. -/
private theorem mul_self_scalar (x : SpinFactor m) :
    (x * x).scalar = x.scalar ^ 2 + ‖x.vec‖ ^ 2 := by
  rw [mul_scalar, real_inner_self_eq_norm_sq, pow_two x.scalar]

/-- The vector part of a square has norm `2 |a| ‖v‖`. -/
private theorem norm_mul_self_vec (x : SpinFactor m) :
    ‖(x * x).vec‖ = 2 * |x.scalar| * ‖x.vec‖ := by
  rw [mul_vec, ← add_smul, ← two_mul, norm_smul, Real.norm_eq_abs, abs_mul, abs_two]

/-- The scalar part of a square dominates the norm of its vector part. -/
private theorem norm_mul_self_vec_le_scalar (x : SpinFactor m) :
    ‖(x * x).vec‖ ≤ (x * x).scalar := by
  rw [norm_mul_self_vec, mul_self_scalar, ← sq_abs x.scalar]
  nlinarith [sq_nonneg (|x.scalar| - ‖x.vec‖)]

/-- The spin-factor norm is submultiplicative by Cauchy–Schwarz and the triangle inequalities. -/
private theorem norm_mul_le (x y : SpinFactor m) : ‖x * y‖ ≤ ‖x‖ * ‖y‖ := by
  calc
    ‖x * y‖ ≤ |x.scalar * y.scalar| + |inner ℝ x.vec y.vec| +
        (‖x.scalar • y.vec‖ + ‖y.scalar • x.vec‖) := by
      rw [norm_def, mul_scalar, mul_vec]
      exact add_le_add (abs_add_le ..) (norm_add_le ..)
    _ ≤ |x.scalar| * |y.scalar| + ‖x.vec‖ * ‖y.vec‖ +
        (|x.scalar| * ‖y.vec‖ + |y.scalar| * ‖x.vec‖) := by
      simp only [abs_mul, norm_smul, Real.norm_eq_abs]
      gcongr
      exact abs_real_inner_le_norm _ _
    _ = ‖x‖ * ‖y‖ := by
      simp only [norm_def]
      ring

/-- The norm of a spin-factor square is the square of the norm. -/
private theorem norm_mul_self (x : SpinFactor m) : ‖x * x‖ = ‖x‖ ^ 2 := by
  have hx : 0 ≤ (x * x).scalar := (norm_nonneg _).trans (norm_mul_self_vec_le_scalar x)
  rw [norm_def (x * x), norm_def x, abs_of_nonneg hx, norm_mul_self_vec, mul_self_scalar,
    ← sq_abs x.scalar]
  ring

/-- Adding a square increases the norm of a square. -/
private theorem norm_mul_self_le (x y : SpinFactor m) : ‖x * x‖ ≤ ‖x * x + y * y‖ := by
  have hx : 0 ≤ (x * x).scalar := (norm_nonneg _).trans (norm_mul_self_vec_le_scalar x)
  have hy : 0 ≤ (y * y).scalar := (norm_nonneg _).trans (norm_mul_self_vec_le_scalar y)
  rw [norm_def (x * x), norm_def (x * x + y * y), add_scalar, add_vec, abs_of_nonneg hx,
    abs_of_nonneg (add_nonneg hx hy)]
  linarith only [norm_le_add_norm_add (x * x).vec (y * y).vec, norm_mul_self_vec_le_scalar y]

/-- The spin factor is complete since its real vector space is finite-dimensional. -/
private theorem completeSpace (m : ℕ) : CompleteSpace (SpinFactor m) := by
  let e : SpinFactor m ≃ₗ[ℝ] ℝ × EuclideanSpace ℝ (Fin m) :=
    { equivProd m with
      map_add' := fun _ _ ↦ rfl
      map_smul' := fun _ _ ↦ rfl }
  have : FiniteDimensional ℝ (SpinFactor m) := e.symm.finiteDimensional
  exact FiniteDimensional.completeSpace ℝ _

/-- The spin-factor product and norm satisfy the unital JB laws (HOS 6.1.3, 6.1.6). -/
theorem unitalJBLaws_proof (m : ℕ) : UnitalJBAlgebra.Laws (SpinFactor m) where
  norm_mul_le := norm_mul_le
  norm_sq := norm_mul_self
  norm_sq_le := norm_mul_self_le
  toCompleteSpace := completeSpace m
  mul_comm x y := by
    apply SpinFactor.ext
    · rw [mul_scalar, mul_scalar, mul_comm x.scalar y.scalar, real_inner_comm x.vec y.vec]
    · simp only [mul_vec, add_comm]
  mul_add x y z := by
    apply SpinFactor.ext
    · simp only [mul_scalar, add_scalar, add_vec, inner_add_right]
      ring
    · simp only [mul_vec, add_vec, add_scalar]
      module
  mul_smul t x y := by
    apply SpinFactor.ext
    · simp only [mul_scalar, smul_scalar, smul_vec, real_inner_smul_right]
      ring
    · simp only [mul_vec, smul_vec, smul_scalar]
      module
  one_mul x := by
    apply SpinFactor.ext <;> simp
  jordan_identity x y := by
    apply SpinFactor.ext
    · simp only [mul_scalar, mul_vec, inner_add_left, inner_add_right, real_inner_smul_left,
        real_inner_smul_right, real_inner_comm x.vec y.vec]
      ring
    · simp only [mul_vec, mul_scalar, inner_add_right, real_inner_smul_right,
        real_inner_comm x.vec y.vec]
      module

end AlmostIdempotent.SpinFactor
