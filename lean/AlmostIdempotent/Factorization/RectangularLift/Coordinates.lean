/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.RectangularLift.Norm

/-!
# Coordinate strips for the rectangular lift

## Implementation notes
A single equivalence labels the three copies and the surplus. Reindexing each finite sum
through that equivalence exposes the disjoint coordinate copies used in the norm estimate.
Matrix coefficients act on the left of each column entry, so the construction also applies
to right-quaternionic modules.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.RectangularLift

open Matrix

variable {F : Type*} [NormedDivisionRing F] [NormedAlgebra ℝ F] {m r : ℕ}

/-- Three disjoint copies of the input coordinates, with the surplus in the third part. -/
abbrev Chart (m r : ℕ) := Fin r ≃ ((Fin 3 × Fin m) ⊕ Fin (r - 3 * m))

/-- Part of the partition containing a row or column of the large block. -/
def part (e : Chart m r) (i : Fin r) : Fin 3 :=
  match e i with
  | .inl p => p.1
  | .inr _ => 2

/-- The common anchor puts one normalized copy of the input in each part. -/
noncomputable def anchor (e : Chart m r) : Matrix (Fin r) (Fin m) F :=
  Matrix.of fun i j ↦
    match e i with
    | .inl p => if p.2 = j then algebraMap ℝ F (Real.sqrt 3)⁻¹ else 0
    | .inr _ => 0

/-- The row of the directed strip reads from the anchor coordinates in the next part. -/
noncomputable def strip (e : Chart m r) (C : Matrix (Fin r) (Fin m) F) :
    Matrix (Fin r) (Fin r) F :=
  Matrix.of fun i j ↦
    match e j with
    | .inl p => if p.1 = part e i + 1 then Real.sqrt 3 • C i p.2 else 0
    | .inr _ => 0

/-- Multiplication by the strip first selects the next copy of the input column. -/
theorem strip_mulVec (e : Chart m r) (C : Matrix (Fin r) (Fin m) F) (x : Fin r → F)
    (i : Fin r) :
    (strip e C).mulVec x i = Real.sqrt 3 •
      (C.mulVec fun k ↦ x (e.symm (.inl (part e i + 1, k)))) i := by
  unfold Matrix.mulVec dotProduct
  rw [← e.symm.sum_comp (fun j ↦ strip e C i j * x j)]
  simp only [Fintype.sum_sum_type, Fintype.sum_prod_type, strip, Matrix.of_apply,
    e.apply_symm_apply, zero_mul, Finset.sum_const_zero, add_zero, ite_mul]
  rw [Finset.sum_eq_single (part e i + 1)]
  · simp only [ite_true, smul_mul_assoc, Finset.smul_sum]
  · intro j _ hj
    simp [hj]
  · simp

section Star

variable [StarRing F] [StarModule ℝ F]

/-- Distinct anchor columns are orthogonal, and each occupies three entries of squared mass 1/3. -/
theorem anchor_isometry (e : Chart m r) : (anchor (F := F) e)ᴴ * anchor (F := F) e = 1 := by
  ext i j
  rw [Matrix.mul_apply, ← e.symm.sum_comp (fun k ↦
    (anchor (F := F) e)ᴴ i k * anchor (F := F) e k j)]
  have hs : (Real.sqrt 3)⁻¹ * (Real.sqrt 3)⁻¹ = (1 / 3 : ℝ) := by
    rw [← mul_inv, Real.mul_self_sqrt (by norm_num)]
    norm_num
  simp only [Fintype.sum_sum_type, Fintype.sum_prod_type, Matrix.conjTranspose_apply, anchor,
    Matrix.of_apply, e.apply_symm_apply, star_zero, zero_mul, Finset.sum_const_zero, add_zero]
  simp only [apply_ite (star : F → F), star_zero, ← algebraMap_star_comm, star_trivial]
  by_cases hij : i = j
  · subst j
    rw [Matrix.one_apply_eq]
    let c := algebraMap ℝ F (Real.sqrt 3)⁻¹
    have hinner : ∑ k : Fin m, (if k = i then c else 0) * (if k = i then c else 0) =
        algebraMap ℝ F (1 / 3) := by
      calc
        _ = ∑ k : Fin m, if k = i then algebraMap ℝ F (1 / 3) else 0 := by
          refine Finset.sum_congr rfl fun k _ ↦ ?_
          split_ifs
          · dsimp only [c]
            rw [← map_mul, hs]
          · exact zero_mul _
        _ = _ := by simp
    change (∑ _p : Fin 3, ∑ k : Fin m, (if k = i then c else 0) * (if k = i then c else 0)) = 1
    simp only [hinner]
    rw [← map_sum (algebraMap ℝ F)]
    norm_num [Fin.sum_univ_succ]
  · rw [Matrix.one_apply_ne hij]
    apply Finset.sum_eq_zero
    intro p _
    apply Finset.sum_eq_zero
    intro k _
    by_cases hki : k = i
    · simp [hki, hij]
    · simp [hki]

end Star

/-- Applying the strip to the common anchor recovers every input entry. -/
theorem strip_anchor (e : Chart m r) (C : Matrix (Fin r) (Fin m) F) :
    strip e C * anchor e = C := by
  ext i j
  change (strip e C).mulVec ((anchor e).col j) i = C i j
  rw [strip_mulVec, Matrix.mulVec, dotProduct]
  simp only [Matrix.col_apply, anchor, Matrix.of_apply, e.apply_symm_apply, mul_ite, mul_zero]
  rw [Finset.sum_ite_eq', ite_eq_left (Finset.mem_univ _), Algebra.algebraMap_eq_smul_one,
    mul_smul_comm, mul_one, smul_smul, mul_inv_cancel₀ (by positivity : Real.sqrt 3 ≠ 0), one_smul]

/-- Orthogonality of the three coordinate copies gives the norm estimate for the strip. -/
theorem strip_bound (e : Chart m r) (C : Matrix (Fin r) (Fin m) F) {t : ℝ}
    (hC : ∀ x : Fin m → F, (∑ i, ‖(C.mulVec x) i‖ ^ 2) ≤ t ^ 2 * ∑ j, ‖x j‖ ^ 2)
    (x : Fin r → F) :
    (∑ i, ‖((strip e C).mulVec x) i‖ ^ 2) ≤ (Real.sqrt 3 * t) ^ 2 * ∑ j, ‖x j‖ ^ 2 := by
  let col (j : Fin 3) (k : Fin m) := x (e.symm (.inl (j, k)))
  let f (j : Fin 3) (i : Fin r) := ‖(C.mulVec (col j)) i‖ ^ 2
  have hsum : (∑ j : Fin 3, ∑ k : Fin m, ‖col j k‖ ^ 2) ≤ ∑ j : Fin r, ‖x j‖ ^ 2 := by
    rw [← e.symm.sum_comp (fun j ↦ ‖x j‖ ^ 2)]
    simp only [Fintype.sum_sum_type, Fintype.sum_prod_type, col]
    exact le_add_of_nonneg_right (Finset.sum_nonneg fun _ _ ↦ sq_nonneg _)
  simp only [strip_mulVec, norm_smul, Real.norm_eq_abs, abs_of_nonneg (Real.sqrt_nonneg _),
    mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3), ← Finset.mul_sum]
  rw [mul_assoc]
  refine mul_le_mul_of_nonneg_left ?_ (by norm_num)
  calc
    _ = ∑ i : Fin r, f (part e i + 1) i := rfl
    _ ≤ ∑ i : Fin r, ∑ j : Fin 3, f j i := by
      apply Finset.sum_le_sum
      intro i _
      exact Finset.single_le_sum (fun j _ ↦ (show 0 ≤ f j i from sq_nonneg _)) (Finset.mem_univ _)
    _ = ∑ j : Fin 3, ∑ i : Fin r, f j i := Finset.sum_comm
    _ ≤ ∑ j : Fin 3, t ^ 2 * ∑ k : Fin m, ‖col j k‖ ^ 2 :=
      Finset.sum_le_sum fun j _ ↦ hC (col j)
    _ ≤ _ := by
      rw [← Finset.mul_sum]
      exact mul_le_mul_of_nonneg_left hsum (sq_nonneg _)

end AlmostIdempotent.Factorization.RectangularLift
