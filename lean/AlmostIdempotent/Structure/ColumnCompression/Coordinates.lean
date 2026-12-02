/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.QuadraticForm
public import AlmostIdempotent.Structure.ColumnCompression.Map
public import AlmostIdempotent.Jordan.Models.Instances

/-!
# Coordinate compressions of a Hermitian matrix

## Implementation notes

A coordinate inclusion has orthonormal columns. Taking the half-difference with a diagonal
sign change extracts the off-diagonal row and column at a given line, with norm at most one.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable [∀ n, HermMat.StandardCase K n] {n l : ℕ}

-- All estimates refer to the norm used by real linear isometries of the carrier.
attribute [local instance 2000] NormedAddCommGroup.toNorm

/-- Select rows and columns with the same index map. -/
def restrict (X : HermMat K n) (f : Fin l → Fin n) : HermMat K l :=
  ⟨X.val.submatrix f f, X.isHermitian.submatrix f⟩

/-- A principal submatrix in any order is contractive. -/
theorem norm_restrict_le (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1) (X : HermMat K n)
    (f : Fin l → Fin n) (hf : Function.Injective f) : ‖restrict X f‖ ≤ ‖X‖ := by
  let I := Equiv.refl (Fin n)
  let U := (1 : Matrix (Fin n) (Fin n) K).submatrix I f
  have adj : Uᴴ = (1 : Matrix (Fin n) (Fin n) K).submatrix f I := by
    dsimp only [U]
    rw [conjTranspose_submatrix, conjTranspose_one]
  apply norm_compression_le re hr U
  · rw [adj, one_submatrix_mul f I]
    dsimp only [U]
    rw [submatrix_submatrix]
    exact submatrix_one f hf
  · rw [adj, one_submatrix_mul f I]
    dsimp only [U]
    rw [mul_submatrix_one I]
    rfl

/-- The off-diagonal part joining the chosen coordinate to its complement. -/
def across (i : Fin n) (X : HermMat K n) : HermMat K n :=
  ⟨fun a b ↦ if (a = i ↔ b = i) then 0 else X.val a b, by
    ext a b
    change star (if (b = i ↔ a = i) then 0 else X.val b a) = _
    by_cases ha : a = i <;> by_cases hb : b = i <;> simp [ha, hb, X.isHermitian.apply]⟩

/-- Averaging a matrix and the negative of its diagonal sign conjugate costs no norm. -/
theorem norm_across_le (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1) (i : Fin n) (X : HermMat K n) :
    ‖across i X‖ ≤ ‖X‖ := by
  let s := fun j : Fin n ↦ if j = i then (-1 : K) else 1
  let S := diagonal s
  have hs : Sᴴ = S := by
    simp [S, s, diagonal_conjTranspose, apply_ite star]
  have hsq : Sᴴ * S = 1 := by
    rw [hs, show S * S = diagonal (fun j ↦ s j * s j) from diagonal_mul_diagonal s s]
    congr 1
    ext j
    by_cases hj : j = i <;> simp [s, hj]
  let Z : HermMat K n := ⟨Sᴴ * X.val * S, isHermitian_conjTranspose_mul_mul _ X.isHermitian⟩
  have hz : ‖Z‖ ≤ ‖X‖ := norm_compression_le re hr S hsq X Z rfl
  have he : across i X = (2⁻¹ : ℝ) • (X - Z) := by
    apply HermMat.ext
    ext a b
    change (if (a = i ↔ b = i) then 0 else X.val a b) = (2⁻¹ : ℝ) • (X.val a b - Z.val a b)
    have hZ : Z.val a b = s a * X.val a b * s b := by
      change (Sᴴ * X.val * S) a b = _
      rw [hs, mul_diagonal, diagonal_mul]
    rw [hZ]
    by_cases ha : a = i <;> by_cases hb : b = i <;>
      simp [s, ha, hb, sub_neg_eq_add, ← two_smul ℝ, smul_smul]
  rw [he, norm_smul]
  have h := norm_sub_le X Z
  norm_num
  linarith

/-- The off-diagonal matrix unit with a real unit entry has norm at most one. -/
theorem norm_real_edge_le (i j : Fin n) (hij : i ≠ j) : ‖edgeEntry (K := K) i j 1‖ ≤ 1 := by
  let E := edgeEntry (K := K) i j 1
  let P := diagonal (fun a : Fin n ↦ if a = i ∨ a = j then (1 : K) else 0)
  have he : E.val * E.val = P := by
    change (single i j 1 + (single i j 1)ᴴ) * (single i j 1 + (single i j 1)ᴴ) = _
    rw [conjTranspose_single, star_one, add_mul, mul_add, mul_add]
    simp only [single_mul_single_of_ne _ _ _ _ hij, single_mul_single_of_ne _ _ _ _ hij.symm,
      single_mul_single_same, one_mul, add_zero, zero_add]
    ext a b
    by_cases hab : a = b
    · subst b
      simp only [Matrix.add_apply, Matrix.diagonal_apply_eq, Matrix.single_apply, P, and_self]
      by_cases ha : a = i
      · subst a
        simp [Ne.symm hij]
      · by_cases hb : a = j
        · subst a
          simp [hij]
        · simp [ha, hb, Ne.symm ha, Ne.symm hb]
    · have hnot (c : Fin n) : ¬ (c = a ∧ c = b) := fun h ↦ hab (h.1.symm.trans h.2)
      simp [P, hab, hnot]
  have hp : P * P = P := by
    dsimp only [P]
    rw [diagonal_mul_diagonal]
    congr 1
    ext a
    by_cases ha : a = i ∨ a = j <;> simp [ha]
  have sq (Y : HermMat K n) : (Y * Y).val = Y.val * Y.val := by
    rw [HermMat.mul_val, ← two_smul ℝ, smul_smul]
    norm_num
  have hid : (E * E) * (E * E) = E * E := HermMat.ext (by rw [sq, sq, he, hp])
  have hjb := HermMat.unitalJBLaws (𝕜 := K) (n := n)
  have hsq := hjb.norm_sq E
  have hf := hjb.norm_sq (E * E)
  rw [hid] at hf
  change ‖E‖ ≤ 1
  nlinarith [sq_nonneg (‖E * E‖ - 1), norm_nonneg E]

end AlmostIdempotent.N2.ColumnCompression
