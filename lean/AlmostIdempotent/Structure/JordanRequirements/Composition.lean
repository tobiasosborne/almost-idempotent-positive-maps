/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
public import Mathlib.Analysis.InnerProductSpace.Basic

/-!
# Polarization in a Euclidean composition algebra

## Implementation notes

Passing to the opposite multiplication gives the right multiplier versions of the identities.
-/

@[expose] public section

namespace AlmostIdempotent.N2.Hurwitz

open scoped InnerProductSpace

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

/-- A Euclidean bilinear multiplication with a distinguished two-sided unit. -/
structure Composition (V : Type*) [NormedAddCommGroup V] [InnerProductSpace ℝ V] where
  /-- Bilinear multiplication. -/
  mul : Product V
  /-- Unit vector. -/
  e : V
  /-- The unit has length one. -/
  norm_unit : ‖e‖ = 1
  /-- Left unit law. -/
  left_unit : ∀ x, mul e x = x
  /-- Right unit law. -/
  right_unit : ∀ x, mul x e = x
  /-- Composition of lengths. -/
  norm_mul : ∀ x y, ‖mul x y‖ = ‖x‖ * ‖y‖

namespace Composition

variable (C : Composition V)

/-- Reverse the order of multiplication. -/
def opposite : Composition V where
  mul := C.mul.flip
  e := C.e
  norm_unit := C.norm_unit
  left_unit := C.right_unit
  right_unit := C.left_unit
  norm_mul x y := (C.norm_mul y x).trans (mul_comm ..)

/-- Reflection through the real axis. -/
noncomputable def conj (x : V) : V := (2 * ⟪C.e, x⟫_ℝ) • C.e - x

/-- A left multiplier scales the inner product by the square of its length. -/
theorem inner_mul (x y z : V) : ⟪C.mul x y, C.mul x z⟫_ℝ = ‖x‖ ^ 2 * ⟪y, z⟫_ℝ := by
  have h := norm_add_sq_real (C.mul x y) (C.mul x z)
  rw [← map_add, C.norm_mul, C.norm_mul, C.norm_mul, mul_pow, norm_add_sq_real] at h
  nlinarith

/-- The four-variable polarization of composition. -/
theorem polar (x y z t : V) :
    ⟪C.mul x z, C.mul y t⟫_ℝ + ⟪C.mul y z, C.mul x t⟫_ℝ =
      2 * ⟪x, y⟫_ℝ * ⟪z, t⟫_ℝ := by
  have h := C.inner_mul (x + y) z t
  simp only [map_add, LinearMap.add_apply, inner_add_left, inner_add_right, C.inner_mul,
    norm_add_sq_real] at h
  linarith

/-- Conjugate multiplication is adjoint to multiplication. -/
theorem adj (x y z : V) : ⟪C.mul (C.conj x) y, z⟫_ℝ = ⟪y, C.mul x z⟫_ℝ := by
  have h := C.polar C.e x y z
  simp only [C.left_unit] at h
  simp only [conj, map_sub, map_smul, LinearMap.sub_apply, LinearMap.smul_apply, C.left_unit,
    inner_sub_left, real_inner_smul_left]
  linarith

/-- Orthogonal vectors give anticommuting conjugate multipliers. -/
theorem exchange {x y : V} (h : ⟪x, y⟫_ℝ = 0) (z : V) :
    C.mul (C.conj x) (C.mul y z) = -C.mul (C.conj y) (C.mul x z) := by
  apply ext_inner_right ℝ
  intro t
  rw [inner_neg_left, C.adj, C.adj]
  have H := C.polar x y z t
  rw [h] at H
  linarith

/-- A right multiplier version of the exchange identity. -/
theorem exchange_right {x y : V} (h : ⟪x, y⟫_ℝ = 0) (z : V) :
    C.mul (C.mul z y) (C.conj x) = -C.mul (C.mul z x) (C.conj y) :=
  C.opposite.exchange h z

/-- An imaginary vector changes sign under conjugation. -/
theorem conj_imag {x : V} (h : ⟪C.e, x⟫_ℝ = 0) : C.conj x = -x := by
  simp [conj, h]

/-- Multiplication twice by an imaginary unit on the right negates the input. -/
theorem right_square {w : V} (hw : ‖w‖ = 1) (hi : ⟪C.e, w⟫_ℝ = 0) (x : V) :
    C.mul (C.mul x w) w = -x := by
  apply ext_inner_right ℝ
  intro t
  have h := C.opposite.adj w (C.mul x w) t
  change ⟪C.mul (C.mul x w) (C.conj w), t⟫_ℝ = ⟪C.mul x w, C.mul t w⟫_ℝ at h
  have H : ⟪C.mul x w, C.mul t w⟫_ℝ = ‖w‖ ^ 2 * ⟪x, t⟫_ℝ := C.opposite.inner_mul w x t
  simpa [C.conj_imag hi, H, hw] using congrArg Neg.neg h

end Composition

end AlmostIdempotent.N2.Hurwitz
