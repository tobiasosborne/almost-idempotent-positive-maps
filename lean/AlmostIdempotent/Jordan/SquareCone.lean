/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Spectral

/-!
# The finite square order

## Implementation notes

Order comparisons use Mathlib’s square predicate on the difference (HOS 2.9.4 and 3.1.7).
-/

@[expose] public section

namespace AlmostIdempotent.RealJordanAlgebra

/-- Square order as an explicit relation (HOS 3.1.7). -/
def squareLE {A : Type*} [Sub A] [Mul A] (x y : A) : Prop := IsSquare (y - x)

variable {A : Type*} [RealJordanAlgebra A] [One A]
  [hu : Std.LawfulIdentity (α := A) (· * ·) 1] [hd : FiniteDimensional ℝ A] [hr : IsFormallyReal A]
include hu hd hr

/-- Square of a vector joining two distinct primitive idempotents, HOS 2.9.4(iv). -/
theorem edge_sq {p q x : A} (hp : IsMinimalIdempotent p) (hq : IsMinimalIdempotent q)
    (hpq : p * q = 0) (hx : x ∈ peirceSpace p (1 / 2) ⊓ peirceSpace q (1 / 2)) :
    ∃ t : ℝ, 0 ≤ t ∧ x * x = t • (p + q) ∧ (x ≠ 0 → 0 < t) := by
  sorry

/-- Compression of a square to a primitive corner, HOS 2.9.4(v). -/
theorem compress_sq {p : A} (hp : IsMinimalIdempotent p) (x : A) :
    ∃ t : ℝ, 0 ≤ t ∧ quadraticRep p (x * x) = t • p := by
  sorry

/-- Positivity of diagonal coordinates, HOS 2.9.4(vi). -/
theorem isSquare_diagonal_iff {n : ℕ} (F : Frame A n) (c : Fin n → ℝ) :
    IsSquare (diagonal F.toOrthogonalSystem c) ↔ ∀ i, 0 ≤ c i := by
  sorry

/-- Every sum of squares is a single square, HOS 2.9.4(vii). -/
theorem isSquare_of_isSumSq {x : A} (hx : IsSumSq x) : IsSquare x := by
  sorry

/-- The cone generates the whole vector space, HOS 3.1.7. -/
theorem exists_sub_squares (x : A) : ∃ a b : A, x = a * a - b * b := by
  sorry

omit [One A] hu hd in
/-- The finite square cone is pointed, HOS 2.9.4. -/
theorem eq_zero_of_square_neg {x : A} (hx : IsSquare x) (hn : IsSquare (-x)) : x = 0 := by
  obtain ⟨a, ha⟩ := hx
  obtain ⟨b, hb⟩ := hn
  exact IsFormallyReal.eq_zero_of_isSumSq_of_neg_isSumSq (ha ▸ .mul_self a) (hb ▸ .mul_self b)

/-- The unit bounds every element for the square order, HOS 3.1.7. -/
theorem finite_unit_bounds (x : A) :
    ∃ t : ℝ, 0 ≤ t ∧ squareLE (-(t • 1)) x ∧ squareLE x (t • 1) := by
  sorry

/-- The finite order unit is Archimedean, HOS 3.1.7. -/
theorem finite_archimedean (x : A) (h : ∀ t : ℝ, 0 < t → squareLE x (t • 1)) :
    squareLE x 0 := by
  sorry

end AlmostIdempotent.RealJordanAlgebra
