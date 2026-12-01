/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Table
import Mathlib.Analysis.Quaternion

/-!
# Support and size of Jordan table coefficients

For a fixed pair of entries all output indices lie on at most four vertices.
Counting all quaternion components on this support suffices for the restoration estimate.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped Quaternion

variable {n k : ℕ}

/-- The two vertices supporting a matrix unit. -/
private def vertices (a : Entry n k) : Finset (Fin (n + 1)) := {a.val.1, a.val.2.1}

/-- Entries vanish off their two vertices, in either index. -/
private theorem entryMatrix_zero (a : Entry n k) (i j : Fin (n + 1))
    (h : i ∉ vertices a ∨ j ∉ vertices a) : entryMatrix a i j = 0 := by
  simp only [vertices, Finset.mem_insert, Finset.mem_singleton] at h
  unfold entryMatrix
  split_ifs <;> tauto

/-- Each coefficient basis quaternion has norm at most one. -/
private theorem basisScalar_norm (j : ℕ) : ‖basisScalar j‖ ≤ 1 := by
  have h : Quaternion.normSq (basisScalar j) ≤ 1 := by
    rcases j with _ | _ | _ | _ | j <;> norm_num [Quaternion.normSq_def', basisScalar]
  rw [Quaternion.normSq_eq_norm_mul_self] at h
  nlinarith [sq_nonneg (‖basisScalar j‖ - 1)]

/-- Each matrix coefficient of an entry has quaternion norm at most one. -/
private theorem entryMatrix_norm (a : Entry n k) (i j : Fin (n + 1)) :
    ‖entryMatrix a i j‖ ≤ 1 := by
  unfold entryMatrix
  split_ifs <;> simp [basisScalar_norm]

/-- Every entry of a matrix product has at most two nonzero summands. -/
private theorem product_entry_norm (a b : Entry n k) (i j : Fin (n + 1)) :
    ‖(entryMatrix a * entryMatrix b) i j‖ ≤ 2 := by
  classical
  rw [Matrix.mul_apply, ← Finset.sum_subset (Finset.subset_univ (vertices a))
    (fun l _ hl ↦ by rw [entryMatrix_zero a i l (.inr hl), zero_mul])]
  calc
    _ ≤ ∑ _l ∈ vertices a, (1 : ℝ) := norm_sum_le_of_le _ fun l _ ↦ by
      rw [norm_mul]
      simpa using mul_le_mul (entryMatrix_norm a i l) (entryMatrix_norm b l j)
        (norm_nonneg _) zero_le_one
    _ ≤ 2 := by simpa using (show ((vertices a).card : ℝ) ≤ 2 by exact_mod_cast
      (show (vertices a).card ≤ 2 from Finset.card_le_two))

/-- Each of the four real components of a quaternion is bounded by its norm. -/
private theorem abs_components (v : ℍ[ℝ]) :
    |v.re| ≤ ‖v‖ ∧ |v.imI| ≤ ‖v‖ ∧ |v.imJ| ≤ ‖v‖ ∧ |v.imK| ≤ ‖v‖ := by
  have H := Quaternion.normSq_eq_norm_mul_self v
  rw [Quaternion.normSq_def'] at H
  have bound (x : ℝ) (hx : x ^ 2 ≤ ‖v‖ ^ 2) : |x| ≤ ‖v‖ :=
    (sq_le_sq₀ (abs_nonneg _) (norm_nonneg _)).mp (by rwa [sq_abs])
  exact ⟨bound _ (by nlinarith only [H, sq_nonneg v.imI, sq_nonneg v.imJ, sq_nonneg v.imK]),
    bound _ (by nlinarith only [H, sq_nonneg v.re, sq_nonneg v.imJ, sq_nonneg v.imK]),
    bound _ (by nlinarith only [H, sq_nonneg v.re, sq_nonneg v.imI, sq_nonneg v.imK]),
    bound _ (by nlinarith only [H, sq_nonneg v.re, sq_nonneg v.imI, sq_nonneg v.imJ])⟩

/-- A coefficient in the anticommutator has absolute value at most four. -/
private theorem tableCoeff_abs (a b z : Entry n k) : |tableCoeff a b z| ≤ 4 := by
  let v := (entryMatrix a * entryMatrix b + entryMatrix b * entryMatrix a) z.val.1 z.val.2.1
  have hv : ‖v‖ ≤ 4 := (norm_add_le _ _).trans (by
    linarith [product_entry_norm a b z.val.1 z.val.2.1, product_entry_norm b a z.val.1 z.val.2.1])
  obtain ⟨h₁, h₂, h₃, h₄⟩ := abs_components v
  unfold tableCoeff
  split <;> first | exact h₁.trans hv | exact h₂.trans hv | exact h₃.trans hv | exact h₄.trans hv

/-- Products vanish if either external index misses both supports. -/
private theorem product_off_support (a b : Entry n k) (i j : Fin (n + 1))
    (h : i ∉ vertices a ∨ j ∉ vertices b) : (entryMatrix a * entryMatrix b) i j = 0 := by
  rw [Matrix.mul_apply]
  apply Finset.sum_eq_zero
  intro l _
  rcases h with hi | hj
  · rw [entryMatrix_zero a i l (.inl hi), zero_mul]
  · rw [entryMatrix_zero b l j (.inr hj), mul_zero]

/-- The anticommutator uses at most 64 coefficient indices, each of size at most four. -/
theorem sum_abs_tableCoeff (hk : k ∈ [1, 2, 4]) (a b : Entry n k) :
    ∑ z, |tableCoeff a b z| ≤ 256 := by
  classical
  let U := vertices a ∪ vertices b
  let S := Finset.univ.filter fun z : Entry n k ↦ z.val.1 ∈ U ∧ z.val.2.1 ∈ U
  have hU : U.card ≤ 4 := (Finset.card_union_le ..).trans
    (add_le_add (show (vertices a).card ≤ 2 from Finset.card_le_two) Finset.card_le_two)
  have hk' : k ≤ 4 := by simp at hk; omega
  have hc : S.card ≤ 64 := calc
    _ = (S.image Subtype.val).card := (Finset.card_image_of_injective _ Subtype.val_injective).symm
    _ ≤ (U ×ˢ (U ×ˢ (Finset.univ : Finset (Fin k)))).card := by
      apply Finset.card_le_card
      intro z hz
      obtain ⟨w, hw, rfl⟩ := Finset.mem_image.mp hz
      simpa [S, Finset.mem_product] using hw
    _ ≤ 64 := by
      simp only [Finset.card_product, Finset.card_univ, Fintype.card_fin]
      exact Nat.mul_le_mul hU (Nat.mul_le_mul hU hk')
  rw [← Finset.sum_subset (Finset.subset_univ S) (fun z _ hz ↦ ?_)]
  · calc
      _ ≤ ∑ _z ∈ S, (4 : ℝ) := Finset.sum_le_sum fun z _ ↦ tableCoeff_abs a b z
      _ ≤ 256 := by
        simp only [Finset.sum_const, nsmul_eq_mul]
        exact_mod_cast (show S.card * 4 ≤ 256 by omega)
  · simp only [S, Finset.mem_filter, Finset.mem_univ, true_and, U, Finset.mem_union] at hz
    have hab := product_off_support a b z.val.1 z.val.2.1 (by tauto)
    have hba := product_off_support b a z.val.1 z.val.2.1 (by tauto)
    unfold tableCoeff
    simp only [Matrix.add_apply, hab, hba, add_zero]
    split <;> simp

end AlmostIdempotent.N2
