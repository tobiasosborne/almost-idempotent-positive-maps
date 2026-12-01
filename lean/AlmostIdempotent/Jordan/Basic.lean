/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Algebra.Algebra.Bilinear
public import Mathlib.Algebra.Jordan.Basic
public import Mathlib.Basic.Real.Basic

/-!
# Real Jordan algebras

## Implementation notes

The algebraic parent contains the real module, the commutative nonassociative ring, and
proofs about their operations. It applies to algebras without a norm or identity. Multipliers
are real linear endomorphisms, with multiplication given by composition.
-/

@[expose] public section

namespace AlmostIdempotent

/-- A real vector space with a symmetric bilinear product satisfying the Jordan identity. -/
class RealJordanAlgebra (A : Type*) extends NonUnitalNonAssocCommRing A, Module ℝ A,
    IsScalarTower ℝ A A, SMulCommClass ℝ A A, IsCommJordan A

namespace RealJordanAlgebra

variable {A : Type*} [RealJordanAlgebra A]

/-- Left multiplication by an element of a real Jordan algebra. -/
abbrev leftMul (a : A) : Module.End ℝ A := LinearMap.mulLeft ℝ a

/-- The quadratic representation of a real Jordan algebra. -/
def quadraticRep (a : A) : Module.End ℝ A :=
  2 • (leftMul a * leftMul a) - leftMul (a * a)

/-- The defining identity, expressed as commutation of linear operators. -/
theorem commute_leftMul_sq (a : A) : Commute (leftMul a) (leftMul (a * a)) := by
  ext b
  exact (IsJordan.lmul_lmul_comm_lmul a b).symm

/-- Full polarization of the Jordan identity, written without a Lie bracket scope. -/
theorem linearized (a b c : A) :
    leftMul a * leftMul (b * c) + leftMul b * leftMul (c * a) + leftMul c * leftMul (a * b) =
      leftMul (b * c) * leftMul a + leftMul (c * a) * leftMul b + leftMul (a * b) * leftMul c := by
  ext d
  have h := DFunLike.congr_fun (two_nsmul_lie_lmul_lmul_add_add_eq_zero a b c) d
  let v := a * ((b * c) * d) - (b * c) * (a * d) +
    (b * ((c * a) * d) - (c * a) * (b * d)) +
    (c * ((a * b) * d) - (a * b) * (c * d))
  change (2 : ℕ) • v = 0 at h
  have hv : v = 0 := by
    have h' : (2 : ℝ) • v = 0 := by simpa only [two_smul] using h
    simpa using congrArg ((2 : ℝ)⁻¹ • ·) h'
  change a * ((b * c) * d) + b * ((c * a) * d) + c * ((a * b) * d) =
    (b * c) * (a * d) + (c * a) * (b * d) + (a * b) * (c * d)
  apply sub_eq_zero.mp
  calc
    _ = v := by dsimp only [v]; abel
    _ = 0 := hv

/-- The positive power with exponent `n + 1`, available without a unit. -/
def powSucc (a : A) : ℕ → A
  | 0 => a
  | n + 1 => a * powSucc a n

/-- Products of positive powers of a single element add exponents. -/
theorem powSucc_mul_powSucc (a : A) (m n : ℕ) :
    powSucc a m * powSucc a n = powSucc a (m + n + 1) := by
  sorry

end RealJordanAlgebra
end AlmostIdempotent
