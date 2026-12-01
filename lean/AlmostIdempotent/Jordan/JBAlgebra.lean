/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Basic
public import Mathlib.Analysis.Normed.Module.Basic

/-!
# JB-algebras

## Implementation notes

The norm laws are properties of a fixed norm and product. The bundled class shares its
additive group and real action with the algebraic parent. Completeness is independent of
dimension. The unital extension adds the usual identity laws for the same multiplication.
-/

@[expose] public section

namespace AlmostIdempotent

/-- The three norm inequalities and equalities of HOS Definition 3.1.4. -/
class IsJBNorm (A : Type*) [Add A] [Mul A] [Norm A] : Prop where
  /-- The product is contractive on the unit ball. -/
  norm_mul_le (x y : A) : ‖x * y‖ ≤ ‖x‖ * ‖y‖
  /-- The norm of a square is the square of the norm. -/
  norm_sq (x : A) : ‖x * x‖ = ‖x‖ ^ 2
  /-- Adding a square increases the norm of a square. -/
  norm_sq_le (x y : A) : ‖x * x‖ ≤ ‖x * x + y * y‖

/-- A complete real Jordan algebra carrying a JB norm. -/
class JBAlgebra (A : Type*) extends RealJordanAlgebra A, NormedAddCommGroup A, NormedSpace ℝ A,
    CompleteSpace A, IsJBNorm A

/-- A JB-algebra with a multiplicative identity, as in the project's dictionary. -/
class UnitalJBAlgebra (A : Type*) extends JBAlgebra A, MulOneClass A

/-- Proofs needed to equip an existing real normed space, product and unit with a JB structure.
Left linearity in the variable being multiplied follows from commutativity. -/
structure UnitalJBAlgebra.Laws (A : Type*) [NormedAddCommGroup A] [NormedSpace ℝ A]
    [Mul A] [One A] : Prop extends IsJBNorm A, CompleteSpace A where
  /-- Multiplication is symmetric. -/
  mul_comm (x y : A) : x * y = y * x
  /-- Left multiplication is additive. -/
  mul_add (x y z : A) : x * (y + z) = x * y + x * z
  /-- Left multiplication is homogeneous. -/
  mul_smul (t : ℝ) (x y : A) : x * (t • y) = t • (x * y)
  /-- The chosen unit acts as the identity. -/
  one_mul (x : A) : 1 * x = x
  /-- The commutative Jordan identity. -/
  jordan_identity (x y : A) : (x * y) * (x * x) = x * (y * (x * x))

/-- Install the laws on exactly the supplied data, preserving all concrete reductions. -/
abbrev UnitalJBAlgebra.ofLaws {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
    [Mul A] [One A] (h : UnitalJBAlgebra.Laws A) : UnitalJBAlgebra A where
  mul := (· * ·)
  one := 1
  left_distrib := h.mul_add
  right_distrib x y z := by rw [h.mul_comm (x + y), h.mul_add, h.mul_comm z x, h.mul_comm z y]
  mul_zero x := by simpa using h.mul_smul 0 x (0 : A)
  zero_mul x := by simpa [h.mul_comm (0 : A) x] using h.mul_smul 0 x (0 : A)
  mul_comm := h.mul_comm
  smul_assoc t x y := by
    simpa only [smul_eq_mul, h.mul_comm (t • x) y, h.mul_comm x y] using h.mul_smul t y x
  smul_comm t x y := (h.mul_smul t x y).symm
  lmul_comm_rmul_rmul := h.jordan_identity
  one_mul := h.one_mul
  mul_one x := (h.mul_comm x 1).trans (h.one_mul x)
  toNormedSpace := inferInstance
  toCompleteSpace := h.toCompleteSpace
  toIsJBNorm := h.toIsJBNorm

section Coherence

variable (A : Type*) [j : UnitalJBAlgebra A]

example : j.toJBAlgebra.toRealJordanAlgebra.toModule = j.toJBAlgebra.toNormedSpace.toModule := rfl
example : j.toJBAlgebra.toRealJordanAlgebra.toAddCommGroup =
    j.toJBAlgebra.toNormedAddCommGroup.toAddCommGroup := rfl
example : j.toJBAlgebra.toNormedAddCommGroup.toNorm = (inferInstance : Norm A) := rfl
example : j.toMulOneClass.toMul = j.toJBAlgebra.toRealJordanAlgebra.toMul := rfl

end Coherence

section ConstructorCoherence

variable {A : Type*} [g : NormedAddCommGroup A] [s : NormedSpace ℝ A] [Mul A] [One A]
  (h : UnitalJBAlgebra.Laws A)

example : (UnitalJBAlgebra.ofLaws h).toNormedAddCommGroup = g := rfl
example : (UnitalJBAlgebra.ofLaws h).toModule = s.toModule := rfl

end ConstructorCoherence
end AlmostIdempotent
