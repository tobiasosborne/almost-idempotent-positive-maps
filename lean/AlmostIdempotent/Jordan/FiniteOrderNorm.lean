/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

import AlmostIdempotent.ForMathlib.Analysis.Convex.Sign
public import AlmostIdempotent.Jordan.SquareCone
public import AlmostIdempotent.Jordan.JBAlgebra
public import AlmostIdempotent.Jordan.Models.JordanNorm
public import Mathlib.Analysis.Normed.Group.Seminorm
public import Mathlib.Analysis.Normed.Module.FiniteDimension
import Mathlib.Analysis.Normed.Ring.Lemmas
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Module

/-!
# The finite order-unit norm

## Implementation notes

The group norm, normed space, and final JB algebra are named constructions. All operations
reduce to the input data (HOS 3.1.6–7).
-/

@[expose] public section

noncomputable section

open scoped NNReal

namespace AlmostIdempotent.RealJordanAlgebra

section Diagonals

variable {A : Type*} [RealJordanAlgebra A] [One A] {n : ℕ} (P : OrthogonalSystem A n)

/-- A constant diagonal is a multiple of the unit. -/
private theorem diagonal_const (t : ℝ) : diagonal P (fun _ => t) = t • 1 := by
  simp [diagonal, ← Finset.smul_sum, P.sum_eq_one]

/-- Diagonal multiplication acts coordinatewise by orthogonality. -/
private theorem diagonal_mul_diagonal (c d : Fin n → ℝ) :
    diagonal P c * diagonal P d = diagonal P (fun i => c i * d i) := by
  unfold diagonal
  rw [Finset.sum_mul]
  apply Finset.sum_congr rfl
  intro i _
  rw [Finset.mul_sum, Finset.sum_eq_single i]
  · rw [smul_mul_assoc, mul_smul_comm, P.idem i, smul_smul]
  · intro j _ hji
    rw [smul_mul_assoc, mul_smul_comm, P.orthogonal hji.symm, smul_zero, smul_zero]
  · simp

end Diagonals

variable {A : Type*} [j : RealJordanAlgebra A] [One A]
  [hu : Std.LawfulIdentity (α := A) (· * ·) 1] [hd : FiniteDimensional ℝ A] [hr : IsFormallyReal A]
include hu hd hr

/-- Admissible order bounds in a spectral frame, HOS 3.1.7. -/
theorem admissible_diagonal_iff {n : ℕ} (F : Frame A n) (c : Fin n → ℝ) (t : ℝ) :
    let x := diagonal F.toOrthogonalSystem c
    (0 ≤ t ∧ IsSquare (t • 1 - x) ∧ IsSquare (t • 1 + x)) ↔
      0 ≤ t ∧ ∀ i, |c i| ≤ t := by
  dsimp only
  have hsub : t • 1 - diagonal F.toOrthogonalSystem c =
      diagonal F.toOrthogonalSystem (fun i => t - c i) := by
    rw [← diagonal_const F.toOrthogonalSystem t]
    simp [diagonal, sub_smul, Finset.sum_sub_distrib]
  have hadd : t • 1 + diagonal F.toOrthogonalSystem c =
      diagonal F.toOrthogonalSystem (fun i => t + c i) := by
    rw [← diagonal_const F.toOrthogonalSystem t]
    simp [diagonal, add_smul, Finset.sum_add_distrib]
  rw [hsub, hadd, isSquare_diagonal_iff, isSquare_diagonal_iff]
  simp only [abs_le, sub_nonneg]
  constructor
  · rintro ⟨ht, hu, hl⟩
    exact ⟨ht, fun i => ⟨by linarith [hl i], hu i⟩⟩
  · rintro ⟨ht, h⟩
    exact ⟨ht, fun i => (h i).2, fun i => by linarith [(h i).1]⟩

/-- The order norm of a diagonal is the maximum absolute coefficient, HOS 3.1.7.
The supremum in the nonnegative reals includes the empty family. -/
theorem jordanNorm_diagonal {n : ℕ} (F : Frame A n) (c : Fin n → ℝ) :
    jordanNorm (diagonal F.toOrthogonalSystem c) =
      ((Finset.univ.sup fun i => ‖c i‖₊ : ℝ≥0) : ℝ) := by
  change sInf _ = ‖c‖
  apply IsLeast.csInf_eq
  constructor
  · exact (admissible_diagonal_iff F c _).2
      ⟨norm_nonneg _, fun i => norm_le_pi_norm c i⟩
  · intro t ht
    obtain ⟨ht, hc⟩ := (admissible_diagonal_iff F c t).1 ht
    exact (pi_norm_le_iff_of_nonneg ht).2 hc

/-- The order bounds of a nonnegative radius characterize the finite closed norm ball,
HOS 3.1.7. -/
theorem jordanNorm_le_iff {t : ℝ} (ht : 0 ≤ t) (x : A) :
    jordanNorm x ≤ t ↔ IsSquare (t • 1 - x) ∧ IsSquare (t • 1 + x) := by
  obtain ⟨n, F, c, rfl⟩ := exists_spectral_frame x
  rw [jordanNorm_diagonal]
  change ‖c‖ ≤ t ↔ _
  rw [pi_norm_le_iff_of_nonneg ht]
  simpa only [ht, true_and, Real.norm_eq_abs] using (admissible_diagonal_iff F c t).symm

/-- Every diagonal contraction is a convex combination of the sign symmetries in its own
spectral frame (HOS 2.9.4(iii), 3.1.7). -/
theorem diagonal_sign_convex {n : ℕ} (F : Frame A n) (c : Fin n → ℝ)
    (hc : jordanNorm (diagonal F.toOrthogonalSystem c) ≤ 1) :
    let sign := fun (s : Fin n → Bool) =>
      diagonal F.toOrthogonalSystem (fun i => if s i then 1 else -1)
    ∃ w : (Fin n → Bool) → ℝ, (∀ s, 0 ≤ w s) ∧ ∑ s, w s = 1 ∧
      (∀ s, sign s * sign s = 1) ∧ ∑ s, w s • sign s = diagonal F.toOrthogonalSystem c := by
  dsimp only
  rw [jordanNorm_diagonal] at hc
  obtain ⟨w, hw, hsum, hmoment⟩ :=
    Real.exists_sign_weights c (fun i => (norm_le_pi_norm c i).trans hc)
  refine ⟨w, hw, hsum, ?_, ?_⟩
  · intro s
    rw [diagonal_mul_diagonal, ← one_smul ℝ (1 : A), ← diagonal_const F.toOrthogonalSystem]
    congr 1
    funext i
    cases s i <;> norm_num
  · simp only [diagonal, Finset.smul_sum, smul_smul]
    rw [Finset.sum_comm]
    apply Finset.sum_congr rfl
    intro i _
    rw [← Finset.sum_smul, hmoment]

/-- The order gauge is nonnegative, including on the zero algebra. -/
private theorem finite_norm_nonneg (x : A) : 0 ≤ jordanNorm x := by
  obtain ⟨n, F, c, rfl⟩ := exists_spectral_frame x
  rw [jordanNorm_diagonal]
  exact norm_nonneg c

/-- Both defining square bounds hold at the order gauge itself. -/
private theorem finite_norm_bounds (x : A) :
    IsSquare (jordanNorm x • 1 - x) ∧ IsSquare (jordanNorm x • 1 + x) :=
  (jordanNorm_le_iff (finite_norm_nonneg x) x).1 le_rfl

/-- In a finite formally real Jordan algebra the square cone is additive. -/
private theorem finite_square_add {x y : A} (hx : IsSquare x) (hy : IsSquare y) :
    IsSquare (x + y) := isSquare_of_isSumSq (hx.isSumSq.add hy.isSumSq)

/-- Triangle inequality for the order gauge, HOS 3.1.6. -/
theorem jordanNorm_add_le (x y : A) : jordanNorm (x + y) ≤ jordanNorm x + jordanNorm y := by
  obtain ⟨hx, hx'⟩ := finite_norm_bounds x
  obtain ⟨hy, hy'⟩ := finite_norm_bounds y
  apply (jordanNorm_le_iff (add_nonneg (finite_norm_nonneg x) (finite_norm_nonneg y)) _).2
  rw [add_smul]
  constructor
  · convert! finite_square_add hx hy using 1
    abel
  · convert! finite_square_add hx' hy' using 1
    abel

/-- Absolute homogeneity of the finite gauge, HOS 3.1.7. -/
theorem jordanNorm_smul (t : ℝ) (x : A) : jordanNorm (t • x) = |t| * jordanNorm x := by
  obtain ⟨n, F, c, rfl⟩ := exists_spectral_frame x
  have h : t • diagonal F.toOrthogonalSystem c = diagonal F.toOrthogonalSystem (t • c) := by
    simp [diagonal, Finset.smul_sum, smul_smul]
  rw [h, jordanNorm_diagonal, jordanNorm_diagonal]
  exact norm_smul t c

/-- The finite gauge separates points, HOS 3.1.7. -/
theorem eq_zero_of_jordanNorm {x : A} (h : jordanNorm x = 0) : x = 0 := by
  obtain ⟨n, F, c, rfl⟩ := exists_spectral_frame x
  rw [jordanNorm_diagonal] at h
  have hc : c = 0 := norm_eq_zero.mp (show ‖c‖ = 0 from h)
  simp [hc, diagonal]

/-- The square norm law in a spectral frame, HOS 3.1.6. -/
theorem jordanNorm_sq (x : A) : jordanNorm (x * x) = jordanNorm x ^ 2 := by
  obtain ⟨n, F, c, rfl⟩ := exists_spectral_frame x
  rw [diagonal_mul_diagonal, jordanNorm_diagonal, jordanNorm_diagonal]
  change ‖c * c‖ = ‖c‖ ^ 2
  apply le_antisymm
  · simpa [sq] using norm_mul_le c c
  · rw [← Real.sq_sqrt (norm_nonneg (c * c))]
    apply pow_le_pow_left₀ (norm_nonneg _)
    apply (pi_norm_le_iff_of_nonneg (Real.sqrt_nonneg _)).2
    intro i
    apply (Real.le_sqrt (norm_nonneg _) (norm_nonneg _)).2
    simpa [Pi.mul_apply, norm_mul, sq] using norm_le_pi_norm (c * c) i

/-- Monotonicity of square norms in the finite order gauge, HOS 3.1.6. -/
theorem jordanNorm_sq_le (x y : A) : jordanNorm (x * x) ≤ jordanNorm (x * x + y * y) := by
  let t := jordanNorm (x * x + y * y)
  have ht := finite_norm_nonneg (x * x + y * y)
  have hupper := (finite_norm_bounds (x * x + y * y)).1
  apply (jordanNorm_le_iff ht _).2
  constructor
  · convert! finite_square_add hupper (IsSquare.mul_self y) using 1
    abel
  · have hunit : IsSquare (t • (1 : A)) := by
      obtain ⟨n, F, _, _⟩ := exists_spectral_frame x
      rw [← diagonal_const F.toOrthogonalSystem, isSquare_diagonal_iff]
      exact fun _ => ht
    exact finite_square_add hunit (IsSquare.mul_self x)

/-- The product of two contractions is the difference of the squares of their
half-sum and half-difference. Each square belongs to the unit order interval. -/
private theorem unit_ball_mul {x y : A} (hx : jordanNorm x ≤ 1) (hy : jordanNorm y ≤ 1) :
    jordanNorm (x * y) ≤ 1 := by
  let a := (1 / 2 : ℝ) • (x + y)
  let b := (1 / 2 : ℝ) • (x + -y)
  have half_bound (u v : A) (hu' : jordanNorm u ≤ 1) (hv : jordanNorm v ≤ 1) :
      IsSquare (1 - ((1 / 2 : ℝ) • (u + v)) * ((1 / 2 : ℝ) • (u + v))) := by
    have h := jordanNorm_add_le u v
    have ht : jordanNorm ((1 / 2 : ℝ) • (u + v)) ≤ 1 := by
      rw [jordanNorm_smul, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
      linarith
    have hs := pow_le_pow_left₀ (finite_norm_nonneg _) ht 2
    rw [← jordanNorm_sq, one_pow] at hs
    simpa using ((jordanNorm_le_iff zero_le_one _).1 hs).1
  have ha := half_bound x y hx hy
  have hy' : jordanNorm (-y) ≤ 1 := by
    simpa using (jordanNorm_smul (-1 : ℝ) y).le.trans (by simpa using hy)
  have hb := half_bound x (-y) hx hy'
  have hab : x * y = a * a - b * b := by
    simp only [a, b, smul_mul_assoc, mul_smul_comm, smul_smul, add_mul, mul_add,
      neg_mul, mul_neg, mul_comm y x, smul_add, smul_neg]
    module
  apply (jordanNorm_le_iff zero_le_one _).2
  rw [one_smul, hab]
  constructor
  · convert! finite_square_add ha (IsSquare.mul_self b) using 1
    abel
  · convert! finite_square_add hb (IsSquare.mul_self a) using 1
    abel

/-- Contractivity of the algebra product by order-unit polarization, HOS 3.1.6. -/
theorem jordanNorm_mul_le (x y : A) : jordanNorm (x * y) ≤ jordanNorm x * jordanNorm y := by
  have hz : jordanNorm (0 : A) = 0 := by simpa using jordanNorm_smul (0 : ℝ) (0 : A)
  by_cases hx : jordanNorm x = 0
  · simp [eq_zero_of_jordanNorm hx, hz]
  by_cases hy : jordanNorm y = 0
  · simp [eq_zero_of_jordanNorm hy, hz]
  have hnormalize (a : A) (ha : jordanNorm a ≠ 0) :
      jordanNorm ((jordanNorm a)⁻¹ • a) ≤ 1 := by
    rw [jordanNorm_smul, abs_of_nonneg (inv_nonneg.mpr (finite_norm_nonneg a)), inv_mul_cancel₀ ha]
  have h := unit_ball_mul (hnormalize x hx) (hnormalize y hy)
  rw [smul_mul_assoc, mul_smul_comm, smul_smul, jordanNorm_smul, abs_of_nonneg
    (mul_nonneg (inv_nonneg.mpr (finite_norm_nonneg x)) (inv_nonneg.mpr (finite_norm_nonneg y))),
    ← mul_inv, ← div_eq_inv_mul] at h
  exact (div_le_one (mul_pos (lt_of_le_of_ne (finite_norm_nonneg x) (Ne.symm hx))
    (lt_of_le_of_ne (finite_norm_nonneg y) (Ne.symm hy)))).mp h

/-- Additive group norm on the original carrier, HOS 3.1.7. -/
def finiteGroupNorm : AddGroupNorm A where
  toFun := jordanNorm
  map_zero' := by simpa using jordanNorm_smul (0 : ℝ) (0 : A)
  add_le' := jordanNorm_add_le
  neg' x := by simpa using jordanNorm_smul (-1 : ℝ) x
  eq_zero_of_map_eq_zero' _ := eq_zero_of_jordanNorm

/-- Real normed space with the finite order norm and original scalar action, HOS 3.1.7. -/
abbrev finiteNormedSpace :
    letI := (finiteGroupNorm (A := A)).toNormedAddCommGroup
    NormedSpace ℝ A := by
  letI := (finiteGroupNorm (A := A)).toNormedAddCommGroup
  exact { j.toModule with norm_smul_le := fun t x => (jordanNorm_smul t x).le }

/-- Complete JB algebra on the prescribed algebraic data, HOS 3.1.7. -/
abbrev finiteUnitalJB : UnitalJBAlgebra A := by
  letI := (finiteGroupNorm (A := A)).toNormedAddCommGroup
  letI := finiteNormedSpace (A := A)
  exact { j with
    toNormedAddCommGroup := inferInstance
    toNormedSpace := inferInstance
    toCompleteSpace := FiniteDimensional.completeSpace ℝ A
    norm_mul_le := jordanNorm_mul_le
    norm_sq := jordanNorm_sq
    norm_sq_le := jordanNorm_sq_le
    one := 1
    one_mul := Std.LawfulLeftIdentity.left_id
    mul_one := Std.LawfulRightIdentity.right_id }

example (x : A) : (finiteUnitalJB (A := A)).norm x = jordanNorm x := rfl
example : (finiteUnitalJB (A := A)).toModule = j.toModule := rfl

end AlmostIdempotent.RealJordanAlgebra
