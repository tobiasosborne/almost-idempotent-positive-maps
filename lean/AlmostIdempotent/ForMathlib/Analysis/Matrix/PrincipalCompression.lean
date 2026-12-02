/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.CStarAlgebra.Matrix
public import Mathlib.Tactic.LinearCombination

/-!
# Principal compression of finite complex matrices

## Implementation notes

Pad the test vector with a zero for the norm inequality. The trace identity
groups the omitted terms by the index of the deleted row or column.
-/

@[expose] public section

namespace Matrix

/-- Deleting the zeroth row and column is a contraction for the operator norm. -/
theorem norm_toEuclideanCLM_submatrix_succ_le {n : ℕ} (A : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ) :
    ‖toEuclideanCLM (𝕜 := ℂ) (A.submatrix Fin.succ Fin.succ)‖ ≤ ‖toEuclideanCLM (𝕜 := ℂ) A‖ := by
  apply ContinuousLinearMap.opNorm_le_bound _ (norm_nonneg _)
  intro x
  let y : EuclideanSpace ℂ (Fin (n + 1)) := WithLp.toLp 2 (Fin.cons 0 x)
  have hy : ‖y‖ = ‖x‖ := by
    apply (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
    simp [EuclideanSpace.norm_sq_eq, Fin.sum_univ_succ, y]
  let z := toEuclideanCLM (𝕜 := ℂ) A y
  have he (i : Fin n) : (toEuclideanCLM (𝕜 := ℂ) (A.submatrix Fin.succ Fin.succ) x) i =
      z i.succ := by
    change (∑ j, A i.succ j.succ * x j) = ∑ j, A i.succ j * (Fin.cons (α := fun _ ↦ ℂ) 0 x) j
    rw [Fin.sum_univ_succ]
    simp
  refine le_trans ?_ ((toEuclideanCLM (𝕜 := ℂ) A).le_opNorm y |>.trans_eq (by rw [hy]))
  change _ ≤ ‖z‖
  rw [← sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)]
  simp only [EuclideanSpace.norm_sq_eq, he]
  rw [Fin.sum_univ_succ (f := fun i ↦ ‖z i‖ ^ 2)]
  exact le_add_of_nonneg_left (sq_nonneg _)

/-- The anticommutator trace after deleting a common zero diagonal entry. -/
theorem trace_anticommutator_submatrix_succ {n : ℕ} (A B : Matrix (Fin (n + 1)) (Fin (n + 1)) ℂ)
    (hA : A 0 0 = 0) {s : ℂ} (h : A * B + B * A = s • 1) :
    ((A.submatrix Fin.succ Fin.succ) * (B.submatrix Fin.succ Fin.succ) +
      (B.submatrix Fin.succ Fin.succ) * (A.submatrix Fin.succ Fin.succ)).trace =
        (n - 1 : ℂ) * s := by
  have hd (i : Fin (n + 1)) := congrArg (fun M : Matrix _ _ ℂ ↦ M i i) h
  simp only [Matrix.add_apply, Matrix.mul_apply, Matrix.smul_apply, Matrix.one_apply_eq,
    smul_eq_mul, mul_one] at hd
  have h₀ := hd 0
  simp only [Fin.sum_univ_succ, hA, zero_mul, mul_zero, zero_add] at h₀
  have hs (i : Fin n) := hd i.succ
  simp only [Fin.sum_univ_succ] at hs
  change (∑ i : Fin n, ((∑ j : Fin n, A i.succ j.succ * B j.succ i.succ) +
    ∑ j : Fin n, B i.succ j.succ * A j.succ i.succ)) = _
  calc
    _ = ∑ i : Fin n, (s - (B 0 i.succ * A i.succ 0 + A 0 i.succ * B i.succ 0)) := by
      apply Finset.sum_congr rfl
      intro i _
      linear_combination hs i
    _ = _ := by
      rw [Finset.sum_sub_distrib, Finset.sum_add_distrib,
        add_comm (∑ i : Fin n, B 0 i.succ * A i.succ 0) _, h₀]
      simp
      ring

end Matrix
