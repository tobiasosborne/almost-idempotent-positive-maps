/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.Octonion
public import Mathlib.Analysis.Real.Sqrt

/-!
# Composition and alternativity of the real octonions

## Implementation notes

The quadratic form is the fixed Cayley–Dickson sum of two quaternion norms.
-/

@[expose] public section

namespace AlmostIdempotent.Octonion

/-- Euclidean length of a Cayley–Dickson pair. -/
noncomputable def length (x : Octonion) : ℝ := √(normSq x)

/-- The quadratic form composes under multiplication. -/
theorem normSq_mul (x y : Octonion) : normSq (x * y) = normSq x * normSq y := by sorry

/-- Euclidean length is multiplicative. -/
theorem length_mul (x y : Octonion) : length (x * y) = length x * length y := by sorry

/-- Left alternativity. -/
theorem left_alternative (x y : Octonion) : (x * x) * y = x * (x * y) := by sorry

/-- Right alternativity. -/
theorem right_alternative (x y : Octonion) : (y * x) * x = y * (x * x) := by sorry

/-- The left Moufang identity. -/
theorem moufang_left (x y z : Octonion) : x * (y * (x * z)) = ((x * y) * x) * z := by sorry

/-- The middle Moufang identity. -/
theorem moufang_middle (x y z : Octonion) : (x * y) * (z * x) = (x * (y * z)) * x := by sorry

/-- The right Moufang identity. -/
theorem moufang_right (x y z : Octonion) : ((z * x) * y) * x = z * (x * (y * x)) := by sorry

/-- Endomorphisms commuting with every left multiplication are scalar. -/
theorem commutant_eq_scalar (T : Octonion →ₗ[ℝ] Octonion)
    (h : ∀ x y, T (x * y) = x * T y) : ∃ t : ℝ, ∀ x, T x = t • x := by sorry

end AlmostIdempotent.Octonion
