/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.Octonion
public import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.LinearCombination

/-!
# Composition and alternativity of the real octonions

## Implementation notes

The quadratic form is the fixed Cayley–Dickson sum of two quaternion norms.
-/

@[expose] public section

namespace AlmostIdempotent.Octonion

/-- Euclidean length of a Cayley–Dickson pair. -/
noncomputable def length (x : Octonion) : ℝ := √(normSq x)

/-- The squared norm is positive semidefinite. -/
theorem normSq_nonneg (x : Octonion) : 0 ≤ normSq x :=
  add_nonneg Quaternion.normSq_nonneg Quaternion.normSq_nonneg

/-- Only the zero pair has zero norm. -/
@[simp] theorem normSq_eq_zero {x : Octonion} : normSq x = 0 ↔ x = 0 := by
  simp only [normSq, add_eq_zero_iff_of_nonneg
    (Quaternion.normSq_nonneg (a := x.fst)) (Quaternion.normSq_nonneg (a := x.snd)),
    Quaternion.normSq_eq_zero]
  exact ⟨fun h ↦ Octonion.ext h.1 h.2, fun h ↦ h ▸ ⟨rfl, rfl⟩⟩

/-- Conjugate times element also gives the squared norm times the unit. -/
theorem star_mul_self (x : Octonion) : star x * x = normSq x • 1 := by
  simpa [normSq] using self_mul_star (star x)

private theorem re_cycle (a b : Quaternion ℝ) : (a * b).re = (b * a).re := by
  simp only [Quaternion.re_mul]
  ring

/-- The quadratic form composes under multiplication. -/
theorem normSq_mul (x y : Octonion) : normSq (x * y) = normSq x * normSq y := by
  simp only [normSq, mul_fst, mul_snd, sub_eq_add_neg, Quaternion.normSq_add, map_mul,
    Quaternion.normSq_neg, Quaternion.normSq_star, star_neg, star_mul, star_star, mul_neg,
    Quaternion.re_neg]
  rw [mul_assoc y.snd, re_cycle y.snd]
  simp only [mul_assoc]
  ring

/-- Euclidean length is multiplicative. -/
theorem length_mul (x y : Octonion) : length (x * y) = length x * length y := by
  simp [length, normSq_mul, Real.sqrt_mul (normSq_nonneg x)]

/-- Left alternativity. -/
theorem left_alternative (x y : Octonion) : (x * x) * y = x * (x * y) := by
  ext <;> simp only [mul_fst, mul_snd, Quaternion.re_mul, Quaternion.imI_mul, Quaternion.imJ_mul,
    Quaternion.imK_mul, Quaternion.re_add, Quaternion.imI_add, Quaternion.imJ_add,
    Quaternion.imK_add, Quaternion.re_sub, Quaternion.imI_sub, Quaternion.imJ_sub,
    Quaternion.imK_sub, Quaternion.re_star, Quaternion.imI_star, Quaternion.imJ_star,
    Quaternion.imK_star] <;> ring

/-- Right alternativity. -/
theorem right_alternative (x y : Octonion) : (y * x) * x = y * (x * x) := by
  simpa only [star_mul, star_star] using (congrArg star (left_alternative (star x) (star y))).symm

-- Polarizing the two alternative laws gives the two adjacent transpositions
-- of the associator. These equalities suffice in degree four.
private theorem altL (x y z : Octonion) :
    (x * y) * z + (y * x) * z = x * (y * z) + y * (x * z) := by
  have h := left_alternative (x + y) z
  simp only [add_mul, mul_add, left_alternative] at h
  linear_combination (norm := abel) h

private theorem altR (x y z : Octonion) :
    (x * y) * z + (x * z) * y = x * (y * z) + x * (z * y) := by
  have h := right_alternative (y + z) x
  simp only [mul_add, add_mul, right_alternative] at h
  linear_combination (norm := abel) h

private theorem flexible (x y : Octonion) : (x * y) * x = x * (y * x) := by
  linear_combination (norm := abel) altL x y x - right_alternative x y

/-- The left Moufang identity. -/
theorem moufang_left (x y z : Octonion) : x * (y * (x * z)) = ((x * y) * x) * z := by
  let a := x * (y * (x * z))
  let b := ((x * y) * x) * z
  have h : (2 : ℝ) • a = (2 : ℝ) • b := by
    dsimp only [a, b]
    rw [two_smul, two_smul]
    linear_combination (norm := (simp only [mul_add, add_mul]; abel))
      altL (x * x) y z - altL x (x * y) z + left_alternative x (y * z) -
      congrArg (x * ·) (altL x y z) - congrArg (· * z) (altR x x y) - altL x (y * x) z -
      altL x y (x * z) + congrArg (y * ·) (left_alternative x z) +
      congrArg (· * z) (right_alternative x y)
  simpa using congrArg ((2 : ℝ)⁻¹ • ·) h

/-- The right Moufang identity. -/
theorem moufang_right (x y z : Octonion) : ((z * x) * y) * x = z * (x * (y * x)) := by
  simpa only [star_mul, star_star] using congrArg star (moufang_left (star x) (star y) (star z))

/-- The middle Moufang identity. -/
theorem moufang_middle (x y z : Octonion) : (x * y) * (z * x) = (x * (y * z)) * x := by
  linear_combination (norm := (simp only [add_mul]; abel))
    -altL (x * y) z x + congrArg (· * x) (altR x y z) - congrArg (· * x) (altL x z y) -
    congrArg (z * ·) (flexible x y) + moufang_right x y z

/-- Endomorphisms commuting with every left multiplication are scalar. -/
theorem commutant_eq_scalar (T : Octonion →ₗ[ℝ] Octonion)
    (h : ∀ x y, T (x * y) = x * T y) : ∃ t : ℝ, ∀ x, T x = t • x := by
  let c := T 1
  have ht (x : Octonion) : T x = x * c := by simpa [c] using h x 1
  have ha (a b : Octonion) : (a * b) * c = a * (b * c) := by rw [← ht, ← ht, h]
  let i : Octonion := ⟨⟨0, 1, 0, 0⟩, 0⟩
  let j : Octonion := ⟨⟨0, 0, 1, 0⟩, 0⟩
  let l : Octonion := ⟨0, 1⟩
  have hc : c = c.fst.re • (1 : Octonion) := by
    have hij := ha i j
    have hil := ha i l
    have hjl := ha j l
    rw [Octonion.ext_iff, Quaternion.ext_iff, Quaternion.ext_iff] at hij hil hjl
    simp [i, j, l] at hij hil hjl
    ext <;> simp <;> grind
  refine ⟨c.fst.re, fun x ↦ ?_⟩
  rw [ht, hc, mul_smul_comm, mul_one]
  simp

end AlmostIdempotent.Octonion
