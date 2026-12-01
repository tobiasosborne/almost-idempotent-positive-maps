/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.JBOrder.Cone
public import AlmostIdempotent.Jordan.Models.JordanNorm
public import AlmostIdempotent.OrderUnit.Defs

/-!
# The order-unit structure of a unital JB algebra

## Implementation notes

The partial order is installed only by a local choice. The interval formula includes a
nonnegative radius, so it also covers the zero algebra (HOS 3.3.10).
-/

@[expose] public section

noncomputable section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [UnitalJBAlgebra A]

/-- Named square order, HOS 3.3.7. Its comparison unfolds to the original product. -/
abbrev jbOrder (A : Type*) [UnitalJBAlgebra A] : PartialOrder A where
  le x y := IsSquare (y - x)
  le_refl x := ⟨0, by simp⟩
  le_trans x y z hxy hyz := by
    simpa [sub_add_sub_cancel'] using isSquare_add hxy hyz
  le_antisymm x y hxy hyx := by
    exact (sub_eq_zero.mp (squares_salient hxy (by simpa using hyx))).symm

/-- The given norm is detected by the closed order interval, HOS 3.3.10. -/
theorem norm_le_iff_square_bounds (x : A) {t : ℝ} (ht : 0 ≤ t) :
    ‖x‖ ≤ t ↔ IsSquare (t • 1 - x) ∧ IsSquare (t • 1 + x) := by
  sorry

/-- The given norm agrees with the prescribed infimum over nonnegative bounds, HOS 3.3.10. -/
theorem norm_eq_jordanNorm (x : A) : ‖x‖ = jordanNorm x := by
  sorry

/-- The unit makes the named order an Archimedean order-unit space, HOS 3.3.10. -/
theorem jbOrderUnit :
    letI := jbOrder A
    IsOrderUnitNormed (1 : A) := by
  sorry

/-- The unit of a nonzero JB algebra has norm one, HOS 3.1.4. -/
theorem norm_jb_one [Nontrivial A] : ‖(1 : A)‖ = 1 := by
  have h := IsJBNorm.norm_sq (1 : A)
  rw [one_mul] at h
  have hn : ‖(1 : A)‖ ≠ 0 := norm_ne_zero_iff.mpr (by
    intro hz
    obtain ⟨x, hx⟩ := exists_ne (0 : A)
    exact hx (by simpa [hz] using (one_mul x).symm))
  apply mul_left_cancel₀ hn
  simpa [pow_two] using h.symm

/-- Abstract JB algebras are formally real by salience and the square norm, HOS 3.3.7. -/
theorem jb_formallyReal : IsFormallyReal A := by
  sorry

end AlmostIdempotent.RealJordanAlgebra
