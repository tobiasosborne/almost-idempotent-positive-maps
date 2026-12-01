/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Module

/-!
# Quadratic and triple products

## Implementation notes

All operator products are compositions. We prove the fundamental formula by composing the
Jordan triple identity with itself. For the square formula we use its product versions in the
middle slot, so the argument also applies to algebras without an identity.
-/

@[expose] public section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [RealJordanAlgebra A]

/-- Jordan triple product, HOS 2.4.16. -/
def triple (a b c : A) : A := a * (b * c) + c * (b * a) - b * (a * c)

/-- The two outer arguments of the triple product are interchangeable. -/
theorem triple_comm (a b c : A) : triple a b c = triple c b a := by
  simp only [triple, mul_comm, add_comm]

/-- On the outer diagonal the triple product is the quadratic representation. -/
theorem quadraticRep_apply_eq_triple (a b : A) : quadraticRep a b = triple a b a := by
  change (2 : ℕ) • (a * (a * b)) - (a * a) * b = _
  simp only [triple, two_smul, mul_comm]

/-- Polarization in the outer variable, HOS 2.4.16. -/
theorem quadraticRep_add_apply (a b c : A) :
    quadraticRep (a + c) b = quadraticRep a b + quadraticRep c b + 2 • triple a b c := by
  simp only [quadraticRep_apply_eq_triple, triple, add_mul, mul_add, two_smul, mul_comm]
  abel

/-- The four-variable triple product identity (HOS (2.42)). -/
theorem triple_mul (a b c d : A) :
    triple a b c * d = triple (a * d) b c + triple a b (c * d) - triple a (b * d) c := by
  have h₁ := linearized_apply a b d c
  have h₂ := linearized_apply a c d b
  have h₃ := linearized_apply b c d a
  simp only [triple, add_mul, sub_mul]
  simp only [mul_comm] at h₁ h₂ h₃ ⊢
  linear_combination (norm := abel) h₁ - h₂ + h₃

/-- Inner derivation given by a commutator of multipliers, HOS 2.4.20. -/
def innerDerivation (a b : A) : Module.End ℝ A := leftMul a * leftMul b - leftMul b * leftMul a

/-- The inner derivation satisfies Leibniz's rule, HOS 2.4.20. -/
theorem innerDerivation_mul (a b x y : A) : innerDerivation a b (x * y) =
    innerDerivation a b x * y + x * innerDerivation a b y := by
  have h₁ := linearized_apply a x y b
  have h₂ := linearized_apply b x y a
  change a * (b * (x * y)) - b * (a * (x * y)) =
    (a * (b * x) - b * (a * x)) * y + x * (a * (b * y) - b * (a * y))
  simp only [mul_sub, mul_comm] at *
  linear_combination (norm := abel) h₁ - h₂

/-- The commutator differentiates each of the three slots of the triple product. -/
private theorem derivation_triple (a b x y z : A) :
    innerDerivation a b (triple x y z) =
      triple (innerDerivation a b x) y z + triple x (innerDerivation a b y) z +
        triple x y (innerDerivation a b z) := by
  simp only [triple, map_add, map_sub, innerDerivation_mul, mul_add]
  abel

/-- Decomposition of a triple multiplier into a multiplication and a derivation. -/
private theorem triple_eq_mul_add (a b x : A) :
    triple a b x = x * (a * b) + innerDerivation a b x := by
  change a * (b * x) + x * (b * a) - b * (a * x) = _
  rw [mul_comm b a]
  change _ = x * (a * b) + (a * (b * x) - b * (a * x))
  abel

/-- Outer multiplication acts on triple products with the adjoint multiplier in the
middle slot. This is the Jordan triple identity. -/
theorem triple_identity (a b x y z : A) :
    triple a b (triple x y z) = triple (triple a b x) y z -
      triple x (triple b a y) z + triple x y (triple a b z) := by
  rw [triple_eq_mul_add a b (triple x y z), triple_mul, derivation_triple,
    triple_eq_mul_add a b x, triple_eq_mul_add b a y, triple_eq_mul_add a b z, mul_comm b a]
  have h : innerDerivation b a y = -innerDerivation a b y := (neg_sub _ _).symm
  rw [h]
  simp only [triple, add_mul, mul_add, neg_mul, mul_neg]
  abel

/-- Product version of the triple identity in its last slot. -/
private theorem triple_mul_right (a b x y : A) :
    triple a b (x * y) = triple a b x * y + x * triple a b y - triple x (a * b) y := by
  rw [triple_eq_mul_add a b (x * y), innerDerivation_mul, triple_eq_mul_add a b x,
    triple_eq_mul_add a b y]
  simp only [triple, mul_add, mul_comm]
  abel

/-- The triple identity on an outer diagonal. -/
private theorem triple_diagonal (u v a b : A) :
    triple u v (triple a b a) = triple a b (triple u v a) + triple a b (triple u v a) -
      triple a (triple v u b) a := by
  rw [triple_identity, triple_comm (triple u v a) b a]
  abel

/-- A triple multiplier passes through the quadratic representation at its first argument. -/
private theorem triple_exchange (a b c : A) :
    triple a b (triple a c a) = triple a (triple b a c) a := by
  have h₁ := triple_diagonal a b a c
  have h₂ := triple_diagonal a c a b
  rw [triple_comm c a b] at h₂
  linear_combination (norm := module) (-1 / 3 : ℝ) • h₁ - (2 / 3 : ℝ) • h₂

/-- Moving a diagonal from the middle slot to an outer slot. -/
private theorem triple_balance (a b c : A) :
    triple c (triple a b a) b = triple c a (triple b a b) := by
  have h := triple_identity b a b a c
  rw [triple_comm c (triple a b a) b, triple_comm c a (triple b a b)]
  linear_combination (norm := abel) h

/-- Additivity in the middle slot of a quadratic representation. -/
private theorem triple_add_mid (a x y : A) :
    triple a (x + y) a = triple a x a + triple a y a := by
  simp only [← quadraticRep_apply_eq_triple, map_add]

/-- Subtraction in the middle slot of a quadratic representation. -/
private theorem triple_sub_mid (a x y : A) :
    triple a (x - y) a = triple a x a - triple a y a := by
  simp only [← quadraticRep_apply_eq_triple, map_sub]

/-- The fundamental formula, HOS 2.4.18. -/
theorem fundamental_formula (a b : A) :
    quadraticRep (quadraticRep a b) = quadraticRep a * quadraticRep b * quadraticRep a := by
  ext c
  change quadraticRep (quadraticRep a b) c = quadraticRep a (quadraticRep b (quadraticRep a c))
  have h := triple_diagonal (triple a b a) c a b
  rw [triple_comm (triple a b a) c a, triple_exchange a c b, triple_exchange,
    triple_balance, triple_diagonal c a b a, triple_sub_mid, triple_add_mid] at h
  simp only [quadraticRep_apply_eq_triple]
  linear_combination (norm := abel) h

/-- The product analogue of the exchange law, obtained from the two product identities. -/
private theorem mul_triple_diagonal (a b : A) :
    a * triple a b a = triple a (a * b) a := by
  have h₁ := triple_mul a b a a
  have h₂ := triple_mul_right a b a a
  simp only [mul_comm, triple_comm] at *
  linear_combination (norm := module) (-1 / 3 : ℝ) • h₁ - (2 / 3 : ℝ) • h₂

/-- The product analogue of the balance law. -/
private theorem mul_triple_balance (a b : A) :
    b * triple a b a = triple b a b * a := by
  have h := innerDerivation_mul a b a b
  change a * (b * (a * b)) - b * (a * (a * b)) =
    (a * (b * a) - b * (a * a)) * b + a * (a * (b * b) - b * (a * b)) at h
  simp only [triple, mul_add, mul_sub, mul_comm] at *
  linear_combination (norm := abel) -h

/-- Square of a quadratic compression, HOS 2.4.17. -/
theorem quadraticRep_mul_self (a b : A) :
    quadraticRep a b * quadraticRep a b = quadraticRep a (quadraticRep b (a * a)) := by
  have h := triple_mul a b a (triple a b a)
  rw [triple_comm (a * triple a b a) b a, mul_triple_diagonal, triple_exchange,
    mul_triple_balance, triple_mul b a b a, triple_comm (b * a) a b, mul_comm b a,
    triple_sub_mid, triple_add_mid] at h
  simp only [quadraticRep_apply_eq_triple]
  linear_combination (norm := abel) h

/-- The polarized edge calculation, HOS (2.84). -/
theorem four_smul_mul_mul (a b c : A) : 4 • ((a * b) * (a * c)) =
    quadraticRep a b * c + quadraticRep a c * b + quadraticRep a (b * c) +
      triple b (a * a) c := by
  have h := linearized_apply a b c a
  simp only [quadraticRep_apply_eq_triple, triple, sub_mul, add_mul]
  simp only [mul_comm] at h ⊢
  linear_combination (norm := module) (-2 : ℝ) • h

/-- The repeated-variable edge calculation, HOS (2.85). -/
theorem four_smul_sq_mul (a b : A) : 4 • ((a * b) * (a * b)) =
    2 • (quadraticRep a b * b) + quadraticRep a (b * b) + quadraticRep b (a * a) := by
  simpa only [two_smul, ← quadraticRep_apply_eq_triple] using four_smul_mul_mul a b b

variable [One A] [hunit : Std.LawfulIdentity (α := A) (· * ·) 1]

include hunit

/-- Quadratic compression by the unit is the identity. -/
private theorem quadraticRep_one_apply (x : A) : quadraticRep (1 : A) x = x := by
  simp [quadraticRep_apply_eq_triple, triple, Std.LawfulLeftIdentity.left_id,
    Std.LawfulRightIdentity.right_id]

/-- Evaluation of a quadratic operator at the unit gives its defining square. -/
private theorem quadraticRep_apply_one (x : A) : quadraticRep x 1 = x * x := by
  simp [quadraticRep_apply_eq_triple, triple, Std.LawfulLeftIdentity.left_id]

/-- A symmetry implements an involution, HOS 2.8.6. -/
theorem quadraticRep_involutive {s : A} (hs : s * s = 1) :
    Function.Involutive (quadraticRep s) := by
  intro x
  have h := LinearMap.congr_fun (fundamental_formula s 1) x
  change quadraticRep (quadraticRep s 1) x = quadraticRep s (quadraticRep 1 (quadraticRep s x)) at h
  simpa only [quadraticRep_apply_one, hs, quadraticRep_one_apply] using h.symm

/-- A symmetry implements a Jordan homomorphism, HOS 2.8.6. -/
theorem quadraticRep_symmetry_mul {s : A} (hs : s * s = 1) (a b : A) :
    quadraticRep s (a * b) = quadraticRep s a * quadraticRep s b := by
  have h (x : A) : quadraticRep s x * quadraticRep s x = quadraticRep s (x * x) := by
    simpa only [hs, quadraticRep_apply_one] using quadraticRep_mul_self s x
  have hab := h (a + b)
  simp only [map_add, add_mul, mul_add] at hab
  simp only [mul_comm] at hab ⊢
  linear_combination (norm := module) (1 / 2 : ℝ) • (h a + h b - hab)

/-- A symmetry fixes the unit, HOS 2.8.6. -/
theorem quadraticRep_symmetry_one {s : A} (hs : s * s = 1) : quadraticRep s 1 = 1 := by
  change (2 : ℕ) • (s * (s * 1)) - (s * s) * 1 = _
  simp [Std.LawfulRightIdentity.right_id, hs, two_smul]

end AlmostIdempotent.RealJordanAlgebra
