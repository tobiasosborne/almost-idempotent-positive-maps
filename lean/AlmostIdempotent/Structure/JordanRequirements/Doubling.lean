/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.JordanRequirements.Composition
public import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional

/-!
# Cayley–Dickson doubling inside a composition algebra

## Implementation notes

The new copy of the old algebra consists of right multiples by an orthogonal unit.
The mixed product formulas follow from polarization on the left and on the right.
-/

@[expose] public section

namespace AlmostIdempotent.N2.Hurwitz

open scoped InnerProductSpace

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
variable {C : Composition V}
variable {K D : Type*} [AddCommGroup K] [Module ℝ K] [Mul K] [One K] [InvolutiveStar K]
  [AddCommGroup D] [Module ℝ D] [Mul D] [One D] [InvolutiveStar D]
variable {q : K → ℝ} {Q : D → ℝ}

/-- Coordinates of a unital composition subalgebra, with its squared length. -/
structure Copy (C : Composition V) (q : K → ℝ) where
  /-- Inclusion into the ambient algebra. -/
  f : K →ₗ[ℝ] V
  /-- Unit compatibility. -/
  unit : f 1 = C.e
  /-- Multiplication compatibility. -/
  prod : ∀ a b, f (a * b) = C.mul (f a) (f b)
  /-- Conjugation compatibility. -/
  conj : ∀ a, f (star a) = C.conj (f a)
  /-- Squared length in ambient coordinates. -/
  length : ∀ a, ‖f a‖ ^ 2 = q a

/-- Coordinate formulas for the two halves of a Cayley–Dickson double. -/
structure PairCoords (q : K → ℝ) (Q : D → ℝ) where
  /-- First coordinate. -/
  a : D →ₗ[ℝ] K
  /-- Second coordinate. -/
  b : D →ₗ[ℝ] K
  /-- Coordinates of the unit. -/
  unit : a 1 = 1 ∧ b 1 = 0
  /-- Coordinates of conjugation. -/
  conj : ∀ x, a (star x) = star (a x) ∧ b (star x) = -b x
  /-- Coordinates of multiplication. -/
  prod : ∀ x y, a (x * y) = a x * a y - star (b y) * b x ∧
    b (x * y) = b y * a x + b x * star (a y)
  /-- Orthogonal decomposition of squared length. -/
  length : ∀ x, Q x = q (a x) + q (b x)

namespace Copy

variable (S : Copy C q)

/-- A proper composition subalgebra has an orthogonal unit vector. -/
theorem exists_perp [FiniteDimensional ℝ V] (h : ¬ Function.Surjective S.f) :
    ∃ w : V, ‖w‖ = 1 ∧ ∀ x, ⟪S.f x, w⟫_ℝ = 0 := by
  let P := LinearMap.range S.f
  have hn : Pᗮ ≠ ⊥ := fun H ↦ h (LinearMap.range_eq_top.mp (Submodule.orthogonal_eq_bot_iff.mp H))
  let : Nontrivial Pᗮ := Submodule.nontrivial_iff_ne_bot.mpr hn
  obtain ⟨w, hw⟩ := exists_norm_eq (Pᗮ) (zero_le_one : (0 : ℝ) ≤ 1)
  exact ⟨w, hw, fun x ↦ w.property _ ⟨x, rfl⟩⟩

variable {w : V} (hw : ‖w‖ = 1) (perp : ∀ x, ⟪S.f x, w⟫_ℝ = 0)
include perp

/-- The old subalgebra is orthogonal to its right translate. -/
theorem perp_mul (a b : K) : ⟪S.f a, C.mul (S.f b) w⟫_ℝ = 0 := by
  rw [← C.adj, ← S.conj, ← S.prod]
  exact perp _

/-- Multiplication by an old element on the right of a translated element. -/
theorem mixed_right (a b : K) :
    C.mul (C.mul (S.f a) w) (S.f b) = C.mul (S.f (a * star b)) w := by
  have hi := C.conj_imag (S.unit ▸ perp 1)
  have H := C.exchange_right (perp (star b)) (S.f a)
  rw [← S.conj, star_star, hi, map_neg, neg_neg, ← S.prod] at H
  exact H

/-- Multiplication by an old element on the left of a translated element. -/
theorem mixed_left (a b : K) :
    C.mul (S.f a) (C.mul (S.f b) w) = C.mul (S.f (b * a)) w := by
  have hi := C.conj_imag (S.unit ▸ S.perp_mul perp 1 b)
  have H := C.exchange_right (S.perp_mul perp a b) C.e
  rw [C.left_unit, C.left_unit, hi, map_neg, neg_neg, ← S.conj,
    S.mixed_right perp, star_star] at H
  exact H.symm

include hw

/-- Product of two elements in the translated copy. -/
theorem translated_mul (a b : K) :
    C.mul (C.mul (S.f a) w) (C.mul (S.f b) w) = -S.f (star b * a) := by
  have hi := C.conj_imag (S.unit ▸ S.perp_mul perp 1 a)
  have H := C.exchange (S.perp_mul perp b a) w
  rw [← S.conj, C.right_square hw (S.unit ▸ perp 1), map_neg, hi, map_neg,
    LinearMap.neg_apply, neg_neg, ← S.prod] at H
  exact H.symm

/-- Adjoin a unit orthogonal to the given copy, in Cayley–Dickson coordinates. -/
noncomputable def double (P : PairCoords q Q) : Copy C Q where
  f := S.f.comp P.a + (C.mul.flip w).comp (S.f.comp P.b)
  unit := by
    change S.f (P.a 1) + C.mul (S.f (P.b 1)) w = _
    simp [P.unit, S.unit]
  prod x y := by
    change S.f (P.a (x * y)) + C.mul (S.f (P.b (x * y))) w =
      C.mul (S.f (P.a x) + C.mul (S.f (P.b x)) w) (S.f (P.a y) + C.mul (S.f (P.b y)) w)
    simp only [(P.prod x y).1, (P.prod x y).2, map_sub, map_add, LinearMap.add_apply,
      S.mixed_left perp, S.mixed_right perp, S.translated_mul hw perp, ← S.prod]
    abel
  conj x := by
    change S.f (P.a (star x)) + C.mul (S.f (P.b (star x))) w =
      C.conj (S.f (P.a x) + C.mul (S.f (P.b x)) w)
    simp only [(P.conj x).1, (P.conj x).2, map_neg, LinearMap.neg_apply, S.conj,
      Composition.conj, inner_add_right, S.unit ▸ S.perp_mul perp 1 (P.b x), add_zero]
    abel
  length x := by
    change ‖S.f (P.a x) + C.mul (S.f (P.b x)) w‖ ^ 2 = _
    simp [norm_add_sq_real, S.perp_mul perp, C.norm_mul, hw, S.length, P.length]

end Copy

end AlmostIdempotent.N2.Hurwitz
