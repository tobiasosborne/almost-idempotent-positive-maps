/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Matrix.Actions
public import AlmostIdempotent.Resets.Averaging
public import Mathlib.LinearAlgebra.Matrix.Trace

/-!
# Real diagonals and traces in a classical Hermitian block

## Implementation notes

For the upper norm bound the two diagonal square roots witness the order-unit
inequalities. For the lower bound multiply by a singleton projection and cancel
its nonzero norm.
-/

@[expose] public section

noncomputable section

open scoped Matrix
open Matrix

namespace AlmostIdempotent.N2

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K] {n : ℕ}

variable (K n) in
/-- Inclusion of the real diagonal in the Hermitian block. -/
def scalarDiagonal : Diag n →ₗ[ℝ] HermMat K n where
  toFun z := ⟨diagonal (algebraMap ℝ K ∘ z), isHermitian_diagonal_iff.mpr fun i ↦ by
    change star (algebraMap ℝ K (z i)) = _
    simp [Algebra.algebraMap_eq_smul_one]⟩
  map_add' x y := by
    apply HermMat.ext
    simp [diagonal_add, Function.comp_def]
  map_smul' t x := by
    apply HermMat.ext
    change diagonal _ = t • diagonal _
    rw [← diagonal_smul]
    congr 1
    funext i
    simp [Algebra.smul_def]

/-- The diagonal inclusion is unital. -/
theorem scalarDiagonal_one : scalarDiagonal K n 1 = 1 := by
  apply HermMat.ext
  change diagonal (fun _ ↦ algebraMap ℝ K 1) = 1
  simp

/-- The diagonal inclusion preserves the Jordan product. -/
theorem scalarDiagonal_mul (x y : Diag n) :
    scalarDiagonal K n (x * y) = scalarDiagonal K n x * scalarDiagonal K n y := by
  apply HermMat.ext
  rw [HermMat.mul_val]
  change diagonal _ = (2⁻¹ : ℝ) • (diagonal _ * diagonal _ + diagonal _ * diagonal _)
  rw [diagonal_mul_diagonal, diagonal_mul_diagonal, diagonal_add, ← diagonal_smul]
  congr 1
  funext i
  simp only [Function.comp_apply, Pi.smul_apply, Pi.mul_apply, ← map_mul, mul_comm (y i),
    ← two_smul ℝ, smul_smul]
  norm_num

/-- An admissible upper bound on the absolute entries bounds the Jordan norm. -/
theorem scalarDiagonal_norm_le [HermMat.StandardCase K n] (z : Diag n) {r : ℝ} (hr : 0 ≤ r)
    (hz : ∀ i, |z i| ≤ r) : ‖scalarDiagonal K n z‖ ≤ r := by
  let d := scalarDiagonal K n
  have hd : d 1 = 1 := scalarDiagonal_one
  change sInf {t : ℝ | 0 ≤ t ∧ (∃ a : HermMat K n, t • 1 - d z = a * a) ∧
    ∃ a : HermMat K n, t • 1 + d z = a * a} ≤ r
  apply csInf_le
  · exact ⟨0, fun _ h ↦ h.1⟩
  refine ⟨hr, ⟨d (fun i ↦ √(r - z i)), ?_⟩, ⟨d (fun i ↦ √(r + z i)), ?_⟩⟩
  · rw [← hd, ← map_smul, ← map_sub, ← scalarDiagonal_mul]
    apply congrArg d
    funext i
    simpa [sq] using (Real.sq_sqrt (sub_nonneg.mpr (abs_le.mp (hz i)).2)).symm
  · rw [← hd, ← map_smul, ← map_add, ← scalarDiagonal_mul]
    apply congrArg d
    funext i
    simpa [sq] using (Real.sq_sqrt (by linarith [(abs_le.mp (hz i)).1] : 0 ≤ r + z i)).symm

/-- The inclusion of the real diagonal is isometric for the order-unit norm. -/
theorem scalarDiagonal_norm [HermMat.StandardCase K n] [Nontrivial K] (z : Diag n) :
    ‖scalarDiagonal K n z‖ = ‖z‖ := by
  apply le_antisymm (scalarDiagonal_norm_le z (norm_nonneg z) (fun i ↦ norm_le_pi_norm z i))
  refine (pi_norm_le_iff_of_nonneg (norm_nonneg _)).mpr fun i ↦ ?_
  let e : Diag n := Pi.single i 1
  let d := scalarDiagonal K n
  have he : d e ≠ 0 := by
    intro h
    have := congrArg (fun x : HermMat K n ↦ x.val i i) h
    simp [d, scalarDiagonal, e] at this
  have hze : z * e = z i • e := by
    ext j
    by_cases h : j = i <;> simp [e, h]
  have h := HermMat.unitalJBLaws.toIsJBNorm.norm_mul_le (d z) (d e)
  rw [← scalarDiagonal_mul, hze, map_smul, norm_smul] at h
  exact le_of_mul_le_mul_right h (norm_pos_iff.mpr he)

/-- Reading the real parts of the diagonal entries, as a real linear map. -/
def readDiagonal (re : K →ₗ[ℝ] ℝ) : HermMat K n →ₗ[ℝ] Diag n where
  toFun x i := re (x.val i i)
  map_add' _ _ := funext fun _ ↦ map_add re _ _
  map_smul' t _ := funext fun _ ↦ map_smul re t _

omit [StarRing K] [StarModule ℝ K] in
/-- The real trace of a product is cyclic whenever the coefficient functional is tracial. -/
theorem realTrace_mul_comm (re : K →ₗ[ℝ] ℝ) (hc : ∀ x y, re (x * y) = re (y * x))
    (A B : Matrix (Fin n) (Fin n) K) : re (A * B).trace = re (B * A).trace := by
  simp only [Matrix.trace, Matrix.diag, Matrix.mul_apply, map_sum]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ hc _ _

end AlmostIdempotent.N2
