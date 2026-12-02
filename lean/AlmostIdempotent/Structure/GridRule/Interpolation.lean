/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.Normed.Algebra.Basic
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Fin.VecNotation
import Mathlib.Tactic.NoncommRing
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Module

/-!
# Lagrange interpolation at the three Peirce values

The quadratic interpolants sum exactly to one. They permit a joint approximate
spectral calculation using only the cubic and the commutators of the multipliers.
-/

@[expose] public section

namespace AlmostIdempotent.N2.GridInterpolation

variable {R : Type*} [NormedRing R] [NormedAlgebra ℝ R] [NormOneClass R]

/-- Peirce cubic with roots zero, one half, and one. -/
def cubic (T : R) : R := 2 • T ^ 3 - 3 • T ^ 2 + T

/-- The three interpolation polynomials evaluated at one multiplier. -/
def weight (T : R) (i : Fin 3) : R :=
  ![2 • T ^ 2 - 3 • T + 1, 4 • (T - T ^ 2), 2 • T ^ 2 - T] i

omit [NormedAlgebra ℝ R] [NormOneClass R] in
/-- Interpolation preserves the constant polynomial exactly. -/
theorem sum_weight (T : R) : ∑ i, weight T i = 1 := by
  rw [Fin.sum_univ_three]
  change (2 • T ^ 2 - 3 • T + 1) + 4 • (T - T ^ 2) + (2 • T ^ 2 - T) = 1
  noncomm_ring

/-- The three interpolation nodes in literal numeral form. -/
private theorem nodes (i : Fin 3) : i = 0 ∨ i = 1 ∨ i = 2 := by
  fin_cases i <;> decide

omit [NormedAlgebra ℝ R] in
/-- Each polynomial has uniformly bounded norm on the ball of radius four. -/
theorem norm_weight (T : R) (hT : ‖T‖ ≤ 4) (i : Fin 3) : ‖weight T i‖ ≤ 100 := by
  have hsq : ‖T ^ 2‖ ≤ 16 := (norm_pow_le T 2).trans (by nlinarith [norm_nonneg T])
  have h₂ : ‖2 • T ^ 2‖ ≤ 2 * ‖T ^ 2‖ := norm_nsmul_le
  have h₃ : ‖3 • T‖ ≤ 3 * ‖T‖ := norm_nsmul_le
  have h₄ : ‖4 • (T - T ^ 2)‖ ≤ 4 * ‖T - T ^ 2‖ := norm_nsmul_le
  rcases nodes i with rfl | rfl | rfl
  · change ‖2 • T ^ 2 - 3 • T + 1‖ ≤ _
    have := norm_add_le (2 • T ^ 2 - 3 • T) (1 : R)
    rw [norm_one] at this
    linarith [norm_sub_le (2 • T ^ 2) (3 • T)]
  · change ‖4 • (T - T ^ 2)‖ ≤ _
    linarith [norm_sub_le T (T ^ 2)]
  · change ‖2 • T ^ 2 - T‖ ≤ _
    linarith [norm_sub_le (2 • T ^ 2) T]

omit [NormOneClass R] in
/-- The polynomial residual at each root is a scalar multiple of the Peirce cubic. -/
theorem weight_residual (T : R) (i : Fin 3) :
    ‖T * weight T i - ((i.val : ℝ) / 2) • weight T i‖ ≤ 2 * ‖cubic T‖ := by
  rcases nodes i with rfl | rfl | rfl
  · have hid : T * weight T 0 - (0 : ℝ) • weight T 0 = cubic T := by
      change T * (2 • T ^ 2 - 3 • T + 1) - (0 : ℝ) • weight T 0 = 2 • T ^ 3 - 3 • T ^ 2 + T
      rw [zero_smul, sub_zero]
      noncomm_ring
    norm_num only [Fin.val_zero, Nat.cast_zero, zero_div] at *
    rw [hid]
    linarith [norm_nonneg (cubic T)]
  · have hid : T * weight T 1 - (1 / 2 : ℝ) • weight T 1 = (-2 : ℝ) • cubic T := by
      change T * (4 • (T - T ^ 2)) - (1 / 2 : ℝ) • (4 • (T - T ^ 2)) = _
      rw [mul_smul_comm, mul_sub]
      have h₁ : T * T = T ^ 2 := (sq T).symm
      have h₂ : T * T ^ 2 = T ^ 3 := (pow_succ' T 2).symm
      rw [h₁, h₂]
      simp only [cubic, ← Nat.cast_smul_eq_nsmul ℝ]
      module
    norm_num only [Fin.val_one, Nat.cast_one]
    rw [hid, norm_smul]; norm_num
  · have hid : T * weight T 2 - weight T 2 = cubic T := by
      change T * (2 • T ^ 2 - T) - (2 • T ^ 2 - T) = 2 • T ^ 3 - 3 • T ^ 2 + T
      noncomm_ring
    norm_num [hid, Fin.val_ofNat]; linarith [norm_nonneg (cubic T)]

omit [NormedAlgebra ℝ R] [NormOneClass R] in
/-- Commuting through a quadratic costs at most two multiplier norms. -/
theorem commute_square (U T : R) :
    ‖U * T ^ 2 - T ^ 2 * U‖ ≤ 2 * ‖T‖ * ‖U * T - T * U‖ := by
  rw [show U * T ^ 2 - T ^ 2 * U = (U * T - T * U) * T + T * (U * T - T * U) by noncomm_ring]
  apply (norm_add_le ..).trans
  exact (add_le_add (norm_mul_le ..) (norm_mul_le ..)).trans_eq (by ring)

omit [NormedAlgebra ℝ R] [NormOneClass R] in
/-- Commuting through one quadratic interpolant costs at most 36 times the
original commutator on the radius-four ball. -/
theorem commute_weight (U T : R) (hT : ‖T‖ ≤ 4) (i : Fin 3) :
    ‖U * weight T i - weight T i * U‖ ≤ 36 * ‖U * T - T * U‖ := by
  let C := U * T - T * U
  let D := U * T ^ 2 - T ^ 2 * U
  have hd : ‖D‖ ≤ 8 * ‖C‖ := (commute_square U T).trans (by dsimp [C]; gcongr; linarith)
  have h₂ : ‖2 • D‖ ≤ 2 * ‖D‖ := norm_nsmul_le
  have h₃ : ‖3 • C‖ ≤ 3 * ‖C‖ := norm_nsmul_le
  have h₄ : ‖4 • (C - D)‖ ≤ 4 * ‖C - D‖ := norm_nsmul_le
  rcases nodes i with rfl | rfl | rfl
  · have he : U * weight T 0 - weight T 0 * U = 2 • D - 3 • C := by
      change U * (2 • T ^ 2 - 3 • T + 1) - (2 • T ^ 2 - 3 • T + 1) * U = _
      dsimp only [C, D]
      noncomm_ring
    rw [he]; change _ ≤ 36 * ‖C‖
    linarith [norm_sub_le (2 • D) (3 • C), norm_nonneg C]
  · have he : U * weight T 1 - weight T 1 * U = 4 • (C - D) := by
      change U * (4 • (T - T ^ 2)) - (4 • (T - T ^ 2)) * U = _
      dsimp only [C, D]
      noncomm_ring
    rw [he]; change _ ≤ 36 * ‖C‖
    linarith [norm_sub_le C D]
  · have he : U * weight T 2 - weight T 2 * U = 2 • D - C := by
      change U * (2 • T ^ 2 - T) - (2 • T ^ 2 - T) * U = _
      dsimp only [C, D]
      noncomm_ring
    rw [he]; change _ ≤ 36 * ‖C‖
    linarith [norm_sub_le (2 • D) C, norm_nonneg C]

omit [NormOneClass R] in
/-- Right multiplication preserves a scalar approximation up to its multiplier norm. -/
theorem residual_right (T U V : R) (a : ℝ) :
    ‖T * (U * V) - a • (U * V)‖ ≤ ‖T * U - a • U‖ * ‖V‖ := by
  simpa only [sub_mul, smul_mul_assoc, mul_assoc] using norm_mul_le (T * U - a • U) V

omit [NormOneClass R] in
/-- Move a multiplier past the first factor of an ordered product. -/
theorem residual_left (T U V : R) (a : ℝ) :
    ‖T * (U * V) - a • (U * V)‖ ≤
      ‖T * U - U * T‖ * ‖V‖ + ‖U‖ * ‖T * V - a • V‖ := by
  have he : T * (U * V) - a • (U * V) = (T * U - U * T) * V + U * (T * V - a • V) := by
    rw [sub_mul, mul_sub, mul_smul_comm]
    simp only [mul_assoc]; abel
  rw [he]
  exact (norm_add_le ..).trans (add_le_add (norm_mul_le ..) (norm_mul_le ..))

/-- The ordered product of the three interpolation factors. -/
def joint (T : Fin 3 → R) (a : Fin 3 → Fin 3) : R :=
  weight (T 0) (a 0) * (weight (T 1) (a 1) * weight (T 2) (a 2))

omit [NormedAlgebra ℝ R] in
/-- Norm bound for an ordered interpolation product. -/
theorem norm_joint (T : Fin 3 → R) (hT : ∀ i, ‖T i‖ ≤ 4) (a : Fin 3 → Fin 3) :
    ‖joint T a‖ ≤ 10 ^ 6 := by
  unfold joint
  apply (norm_mul_le ..).trans
  apply le_trans (mul_le_mul_of_nonneg_left (norm_mul_le ..) (norm_nonneg _))
  calc
    ‖weight (T 0) (a 0)‖ * (‖weight (T 1) (a 1)‖ * ‖weight (T 2) (a 2)‖) ≤
        100 * (100 * 100) := by gcongr <;> apply norm_weight _ (hT _)
    _ = _ := by norm_num

/-- Each of the three multipliers acts nearly by its grid value on an ordered product. -/
theorem joint_residual (T : Fin 3 → R) {t : ℝ} (ht : 0 ≤ t) (hT : ∀ i, ‖T i‖ ≤ 4)
    (hf : ∀ i, ‖cubic (T i)‖ ≤ 56 * t)
    (hc : ∀ i j, ‖T i * T j - T j * T i‖ ≤ 1000 * t) (a : Fin 3 → Fin 3) (i : Fin 3) :
    ‖T i * joint T a - ((a i).val / (2 : ℝ)) • joint T a‖ ≤ 10 ^ 10 * t := by
  let W (j : Fin 3) := weight (T j) (a j)
  let v (j : Fin 3) : ℝ := (a j).val / 2
  have hn (j) : ‖W j‖ ≤ 100 := norm_weight _ (hT j) _
  have hn' : ‖W 1 * W 2‖ ≤ 10000 := (norm_mul_le ..).trans (by
    calc
      ‖W 1‖ * ‖W 2‖ ≤ 100 * 100 := by gcongr <;> apply hn
      _ = _ := by norm_num)
  have he (j) : ‖T j * W j - v j • W j‖ ≤ 112 * t := (weight_residual ..).trans
    (by linarith [hf j])
  have hd (j k) : ‖T j * W k - W k * T j‖ ≤ 36000 * t :=
    (commute_weight _ _ (hT k) (a k)).trans (by linarith [hc j k])
  change ‖T i * (W 0 * (W 1 * W 2)) - v i • (W 0 * (W 1 * W 2))‖ ≤ _
  rcases nodes i with rfl | rfl | rfl
  · apply (residual_right ..).trans
    calc
      _ ≤ 112 * t * 10000 := by gcongr; apply he
      _ ≤ _ := by linarith
  · have htail : ‖T 1 * (W 1 * W 2) - v 1 • (W 1 * W 2)‖ ≤ 112 * t * 100 :=
      (residual_right ..).trans (by gcongr <;> first | apply he | apply hn)
    apply (residual_left ..).trans
    calc
      _ ≤ 36000 * t * 10000 + 100 * (112 * t * 100) := by
        gcongr <;> first | apply hd | apply hn
      _ ≤ _ := by linarith
  · have htail : ‖T 2 * (W 1 * W 2) - v 2 • (W 1 * W 2)‖ ≤
        36000 * t * 100 + 100 * (112 * t) :=
      (residual_left ..).trans (by gcongr <;> first | apply hd | apply hn | apply he)
    apply (residual_left ..).trans
    calc
      _ ≤ 36000 * t * 10000 + 100 * (36000 * t * 100 + 100 * (112 * t)) := by
        gcongr <;> first | apply hd | apply hn
      _ ≤ _ := by linarith

omit [NormOneClass R] in
/-- Product rule for two operators with approximate scalar action on a common factor. -/
theorem residual_mul (F G V : R) (a b : ℝ) :
    ‖(F * G) * V - (a * b) • V‖ ≤
      ‖F‖ * ‖G * V - b • V‖ + |b| * ‖F * V - a • V‖ := by
  have he : (F * G) * V - (a * b) • V =
      F * (G * V - b • V) + b • (F * V - a • V) := by
    rw [mul_sub, mul_smul_comm, smul_sub, smul_smul, mul_comm b a, mul_assoc]
    abel
  rw [he]
  apply (norm_add_le ..).trans
  exact add_le_add (norm_mul_le ..) (norm_smul b _).le

/-- Substitution in the Peirce cubic. The bound also applies to the discarded
spectral triples, where the proposed eigenvalue may be as large as three. -/
theorem residual_cubic (T V : R) (a : ℝ) (ha : |a| ≤ 3) (hT : ‖T‖ ≤ 4) :
    ‖cubic T * V - (2 * a ^ 3 - 3 * a ^ 2 + a) • V‖ ≤ 100 * ‖T * V - a • V‖ := by
  let e := ‖T * V - a • V‖
  have he : 0 ≤ e := norm_nonneg _
  have h₂ : ‖T ^ 2 * V - a ^ 2 • V‖ ≤ 7 * e := by
    rw [sq T, sq a]
    apply (residual_mul ..).trans
    change ‖T‖ * e + |a| * e ≤ 7 * e
    linarith [mul_le_mul_of_nonneg_right hT he, mul_le_mul_of_nonneg_right ha he]
  have ht₂ : ‖T ^ 2‖ ≤ 16 := (norm_pow_le T 2).trans (by nlinarith [norm_nonneg T])
  have h₃ : ‖T ^ 3 * V - a ^ 3 • V‖ ≤ 37 * e := by
    rw [pow_succ T 2, pow_succ a 2]
    apply (residual_mul ..).trans
    calc
      _ ≤ 16 * e + 3 * (7 * e) := by gcongr
      _ = _ := by ring
  have hid : cubic T * V - (2 * a ^ 3 - 3 * a ^ 2 + a) • V =
      (2 : ℝ) • (T ^ 3 * V - a ^ 3 • V) -
      (3 : ℝ) • (T ^ 2 * V - a ^ 2 • V) + (T * V - a • V) := by
    simp only [cubic, add_mul, sub_mul, smul_mul_assoc, ← Nat.cast_smul_eq_nsmul ℝ]
    module
  rw [hid]
  have h := (norm_add_le ((2 : ℝ) • (T ^ 3 * V - a ^ 3 • V) -
    (3 : ℝ) • (T ^ 2 * V - a ^ 2 • V)) (T * V - a • V)).trans
    (add_le_add (norm_sub_le ..) le_rfl)
  simp only [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2),
    Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 3)] at h
  change _ ≤ 100 * e
  linarith

end AlmostIdempotent.N2.GridInterpolation
