/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Basic

/-!
# Quadratic and triple products

## Implementation notes

All operator products are compositions. Triple products are symmetric in their outside slots.
-/

@[expose] public section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [RealJordanAlgebra A]

/-- Jordan triple product, HOS 2.4.16. -/
def triple (a b c : A) : A := a * (b * c) + c * (b * a) - b * (a * c)

/-- Polarization in the outer variable, HOS 2.4.16. -/
theorem quadraticRep_add_apply (a b c : A) :
    quadraticRep (a + c) b = quadraticRep a b + quadraticRep c b + 2 • triple a b c := by
  sorry

/-- The four-variable triple product identity (HOS (2.42)). -/
theorem triple_mul (a b c d : A) :
    triple a b c * d = triple (a * d) b c + triple a b (c * d) - triple a (b * d) c := by
  sorry

/-- The fundamental formula, HOS 2.4.18. -/
theorem fundamental_formula (a b : A) :
    quadraticRep (quadraticRep a b) = quadraticRep a * quadraticRep b * quadraticRep a := by
  sorry

/-- Square of a quadratic compression, HOS 2.4.17. -/
theorem quadraticRep_mul_self (a b : A) :
    quadraticRep a b * quadraticRep a b = quadraticRep a (quadraticRep b (a * a)) := by
  sorry

/-- Inner derivation given by a commutator of multipliers, HOS 2.4.20. -/
def innerDerivation (a b : A) : Module.End ℝ A := leftMul a * leftMul b - leftMul b * leftMul a

/-- The inner derivation satisfies Leibniz's rule, HOS 2.4.20. -/
theorem innerDerivation_mul (a b x y : A) : innerDerivation a b (x * y) =
    innerDerivation a b x * y + x * innerDerivation a b y := by
  sorry

/-- The polarized edge calculation, HOS (2.84). -/
theorem four_smul_mul_mul (a b c : A) : 4 • ((a * b) * (a * c)) =
    quadraticRep a b * c + quadraticRep a c * b + quadraticRep a (b * c) +
      triple b (a * a) c := by
  sorry

/-- The repeated-variable edge calculation, HOS (2.85). -/
theorem four_smul_sq_mul (a b : A) : 4 • ((a * b) * (a * b)) =
    2 • (quadraticRep a b * b) + quadraticRep a (b * b) + quadraticRep b (a * a) := by
  sorry

variable [One A] [hunit : Std.LawfulIdentity (α := A) (· * ·) 1]

include hunit

/-- A symmetry implements an involution, HOS 2.8.6. -/
theorem quadraticRep_involutive {s : A} (hs : s * s = 1) :
    Function.Involutive (quadraticRep s) := by
  sorry

/-- A symmetry implements a Jordan homomorphism, HOS 2.8.6. -/
theorem quadraticRep_symmetry_mul {s : A} (hs : s * s = 1) (a b : A) :
    quadraticRep s (a * b) = quadraticRep s a * quadraticRep s b := by
  sorry

/-- A symmetry fixes the unit, HOS 2.8.6. -/
theorem quadraticRep_symmetry_one {s : A} (hs : s * s = 1) : quadraticRep s 1 = 1 := by
  change (2 : ℕ) • (s * (s * 1)) - (s * s) * 1 = _
  simp [Std.LawfulRightIdentity.right_id, hs, two_smul]

end AlmostIdempotent.RealJordanAlgebra
