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

/-- The fully polarized identity evaluated at a fourth element. -/
theorem linearized_apply (a b c d : A) :
    a * ((b * c) * d) + b * ((c * a) * d) + c * ((a * b) * d) =
      (b * c) * (a * d) + (c * a) * (b * d) + (a * b) * (c * d) :=
  LinearMap.congr_fun (linearized a b c) d

/-- The multiplier of a nested product, obtained by interchanging two variables in
the polarized identity (Hanche-Olsen–Størmer, equation 2.35). -/
theorem leftMul_mul_mul (a b c : A) :
    leftMul (a * (b * c)) =
      leftMul a * leftMul (b * c) + leftMul b * leftMul (c * a) + leftMul c * leftMul (a * b) -
        leftMul b * leftMul a * leftMul c - leftMul c * leftMul a * leftMul b := by
  ext d
  change (a * (b * c)) * d =
    a * ((b * c) * d) + b * ((c * a) * d) + c * ((a * b) * d) -
      b * (a * (c * d)) - c * (a * (b * d))
  have h := linearized_apply a b c d
  have h' := linearized_apply d b c a
  simp only [mul_comm] at h h' ⊢
  rw [eq_sub_iff_add_eq, eq_sub_iff_add_eq, h]
  simpa only [add_comm, add_left_comm, add_assoc] using h'

/-- The positive power with exponent `n + 1`, available without a unit. -/
def powSucc (a : A) : ℕ → A
  | 0 => a
  | n + 1 => a * powSucc a n

/-- An operator commuting with the first two power multipliers commutes with them all. -/
private theorem commute_leftMul_powSucc {a : A} {T : Module.End ℝ A}
    (h : Commute T (leftMul a)) (h₂ : Commute T (leftMul (a * a))) :
    ∀ n, Commute T (leftMul (powSucc a n))
  | 0 => h
  | 1 => h₂
  | n + 2 => by
    change Commute T (leftMul (a * (a * powSucc a n)))
    rw [leftMul_mul_mul, mul_comm (powSucc a n) a]
    have hn := commute_leftMul_powSucc h h₂ n
    have hs : Commute T (leftMul (a * powSucc a n)) := commute_leftMul_powSucc h h₂ (n + 1)
    exact ((((h.mul_right hs).add_right (h.mul_right hs)).add_right (hn.mul_right h₂)).sub_right
      ((h.mul_right h).mul_right hn)).sub_right ((hn.mul_right h).mul_right h)

/-- The multipliers of any two positive powers of one element commute. -/
theorem commute_leftMul_powSucc_powSucc (a : A) (m n : ℕ) :
    Commute (leftMul (powSucc a m)) (leftMul (powSucc a n)) := by
  have h := commute_leftMul_sq a
  exact commute_leftMul_powSucc (commute_leftMul_powSucc (Commute.refl _) h m).symm
    (commute_leftMul_powSucc h.symm (Commute.refl _) m).symm n

/-- Products of positive powers of a single element add exponents. -/
theorem powSucc_mul_powSucc (a : A) (m n : ℕ) :
    powSucc a m * powSucc a n = powSucc a (m + n + 1) := by
  induction n with
  | zero => simp [powSucc, mul_comm]
  | succ n ih =>
    change leftMul (powSucc a m) (leftMul a (powSucc a n)) = _
    rw [show leftMul (powSucc a m) (leftMul a (powSucc a n)) =
      a * (powSucc a m * powSucc a n) from
        LinearMap.congr_fun (commute_leftMul_powSucc_powSucc a m 0).eq (powSucc a n), ih]
    rfl

end RealJordanAlgebra
end AlmostIdempotent
