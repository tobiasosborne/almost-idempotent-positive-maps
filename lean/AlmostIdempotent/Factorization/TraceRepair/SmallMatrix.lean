/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.Instances
public import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.NoncommRing

/-!
# Centering squares in matrix blocks of size at most two

## Implementation notes

We always divide the real trace by two, including in sizes zero and one. For a hermitian
two-by-two matrix the adjugate exchanges the diagonal entries and negates the off-diagonal
entries. Its square is complementary to the original square under the trace.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

open scoped Quaternion

namespace SmallMatrix

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K] {n : ℕ}

/-- Half the real trace, without a division by the size of the coordinate. -/
noncomputable def halfTrace (re : K →ₗ[ℝ] ℝ) : HermMat K n →ₗ[ℝ] ℝ where
  toFun x := 2⁻¹ * re x.val.trace
  map_add' x y := by simp [mul_add]
  map_smul' t x := by simp [smul_eq_mul]; ring

/-- Under the chosen Jordan product a hermitian square has ordinary matrix square as its value. -/
private theorem square_val (x : HermMat K n) : (x * x).val = x.val * x.val := by
  rw [HermMat.mul_val, ← two_smul ℝ, smul_smul]
  norm_num

/-- Half the trace is nonnegative on squares by expanding the diagonal of the matrix product. -/
theorem square_nonneg (re : K →ₗ[ℝ] ℝ) (hp : ∀ a, 0 ≤ re (a * star a))
    (x : HermMat K n) : 0 ≤ halfTrace re (x * x) := by
  change 0 ≤ 2⁻¹ * re (x * x).val.trace
  rw [square_val, Matrix.trace]
  apply mul_nonneg (by norm_num)
  simp only [map_sum, Matrix.diag_apply, Matrix.mul_apply]
  exact Finset.sum_nonneg fun i _ ↦ Finset.sum_nonneg fun j _ ↦
    x.isHermitian.apply j i ▸ hp (x.val i j)

/-- For a matrix of size at most two the complementary square is the square of its adjugate. -/
private theorem complementarySquare (re : K →ₗ[ℝ] ℝ)
    (hreal : ∀ {a : K}, star a = a → algebraMap ℝ K (re a) = a)
    (hcomm : ∀ a : K, star a * a = a * star a)
    (hn : n ≤ 2) (x : HermMat K n) :
    ∃ b : HermMat K n, (2 * halfTrace re (x * x)) • 1 - x * x = b * b := by
  have tr_real (z : HermMat K n) : algebraMap ℝ K (re z.val.trace) = z.val.trace :=
    hreal (z.val.trace_conjTranspose ▸ congrArg Matrix.trace z.isHermitian.eq)
  refine ⟨re x.val.trace • 1 - x, ?_⟩
  have hc : 2 * halfTrace re (x * x) = re (x * x).val.trace := by
    change (2 : ℝ) * (2⁻¹ * _) = _
    ring
  rw [hc]
  have scalarEntry (z : HermMat K n) (i j : Fin n) :
      (re z.val.trace • (1 : Matrix (Fin n) (Fin n) K)) i j =
        z.val.trace * (1 : Matrix _ _ K) i j := by
    rw [Matrix.smul_apply, Algebra.smul_def, tr_real]
  apply HermMat.ext
  ext i j
  simp only [HermMat.sub_val, HermMat.smul_val, HermMat.one_val, Matrix.sub_apply,
    square_val (re x.val.trace • 1 - x)]
  rw [scalarEntry (x * x)]
  simp only [Matrix.mul_apply, Matrix.sub_apply, scalarEntry, square_val]
  interval_cases n
  · exact Fin.elim0 i
  · fin_cases i; fin_cases j
    simp [Matrix.trace_fin_one, Matrix.mul_apply, Matrix.one_apply]
  · have hd (k : Fin 2) (z : K) : x.val k k * z = z * x.val k k := by
      nth_rw 1 [← hreal (x.isHermitian.apply k k)]
      rw [Algebra.commutes, hreal (x.isHermitian.apply k k)]
    have ho : x.val 1 0 * x.val 0 1 = x.val 0 1 * x.val 1 0 := by
      rw [← x.isHermitian.apply 1 0]
      exact hcomm _
    fin_cases i <;> fin_cases j <;>
      norm_num [Fin.sum_univ_two, Matrix.trace_fin_two, Matrix.mul_apply, Matrix.one_apply] <;>
      noncomm_ring [hd 0 (x.val 0 1), hd 0 (x.val 1 0), hd 1 (x.val 0 1),
        hd 1 (x.val 1 0), hd 1 (x.val 0 0), ho]

/-- The trace of a square dominates its order-unit norm in sizes at most two. -/
theorem norm_sq_le [HermMat.StandardCase K n] (re : K →ₗ[ℝ] ℝ)
    (hreal : ∀ {a : K}, star a = a → algebraMap ℝ K (re a) = a)
    (hcomm : ∀ a : K, star a * a = a * star a) (hp : ∀ a, 0 ≤ re (a * star a))
    (hn : n ≤ 2) (x : HermMat K n) : ‖x‖ ^ 2 ≤ 2 * halfTrace re (x * x) := by
  obtain ⟨b, hb⟩ := complementarySquare re hreal hcomm hn x
  let laws := HermMat.unitalJBLaws (𝕜 := K) (n := n)
  have he := laws.norm_sq_le x b
  have hsum : x * x + b * b = (2 * halfTrace re (x * x)) • 1 := by rw [← hb]; abel
  rw [hsum, norm_smul, Real.norm_of_nonneg
    (mul_nonneg zero_le_two (square_nonneg re hp x)), laws.norm_sq] at he
  have hu := laws.norm_sq (1 : HermMat K n)
  rw [laws.one_mul] at hu
  have bound (r : ℝ) (hh : r = r ^ 2) : r ≤ 1 := by
    by_contra! h
    nlinarith [mul_pos (sub_pos.mpr h) (zero_lt_one.trans h)]
  have hu' := bound _ hu
  exact he.trans (mul_le_of_le_one_right (mul_nonneg zero_le_two (square_nonneg re hp x)) hu')

/-- Positivity on squares bounds a real functional in the order-unit norm. If the defining
set is empty its infimum is zero, forcing the input to be zero by definiteness of the norm. -/
private theorem abs_le_of_pos [HermMat.StandardCase K n] (f : HermMat K n →ₗ[ℝ] ℝ)
    (hp : ∀ x, 0 ≤ f (x * x)) (hu : f 1 ≤ 1) (x : HermMat K n) : |f x| ≤ ‖x‖ := by
  let S := {t : ℝ | 0 ≤ t ∧ (∃ a, t • (1 : HermMat K n) - x = a * a) ∧
    ∃ b, t • (1 : HermMat K n) + x = b * b}
  have hn : ‖x‖ = sInf S := rfl
  rcases S.eq_empty_or_nonempty with h | h
  · have hx : x = 0 := norm_eq_zero.mp (hn.trans (by rw [h, Real.sInf_empty]))
    rw [hx, map_zero, abs_zero]
    exact norm_nonneg _
  rw [hn]
  apply le_csInf h
  rintro t ⟨ht, ⟨a, ha⟩, b, hb⟩
  have ha' := hp a
  have hb' := hp b
  rw [← ha, map_sub, map_smul, smul_eq_mul] at ha'
  rw [← hb, map_add, map_smul, smul_eq_mul] at hb'
  have ht' := mul_le_of_le_one_right ht hu
  exact abs_le.mpr ⟨by linarith, by linarith⟩

/-- The order-unit ball centered at half the trace contains each square. -/
theorem center [HermMat.StandardCase K n] (re : K →ₗ[ℝ] ℝ)
    (hreal : ∀ {a : K}, star a = a → algebraMap ℝ K (re a) = a)
    (hcomm : ∀ a : K, star a * a = a * star a) (hp : ∀ a, 0 ≤ re (a * star a))
    (hn : n ≤ 2) (x : HermMat K n) :
    ‖x * x - halfTrace re (x * x) • 1‖ ≤ halfTrace re (x * x) := by
  obtain ⟨b, hb⟩ := complementarySquare re hreal hcomm hn x
  apply csInf_le (show BddBelow {r : ℝ | 0 ≤ r ∧ _} from ⟨0, fun r hr ↦ hr.1⟩)
  refine ⟨square_nonneg re hp x, ⟨b, ?_⟩, x, ?_⟩
  · rw [← hb, two_mul, add_smul]
    abel
  · abel

/-- Half the real trace is contractive in sizes zero, one and two. -/
theorem contractive [HermMat.StandardCase K n] (re : K →ₗ[ℝ] ℝ) (hu : re 1 = 1)
    (hp : ∀ a, 0 ≤ re (a * star a)) (hn : n ≤ 2) (x : HermMat K n) :
    |halfTrace re x| ≤ ‖x‖ := by
  apply abs_le_of_pos _ (square_nonneg re hp)
  change 2⁻¹ * re (1 : Matrix (Fin n) (Fin n) K).trace ≤ 1
  have h₂ : re (2 : K) = 2 := by rw [← one_add_one_eq_two, map_add, hu]; norm_num
  interval_cases n <;> norm_num [hu, h₂]

end SmallMatrix
end AlmostIdempotent.Factorization
