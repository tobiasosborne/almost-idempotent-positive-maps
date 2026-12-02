/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.GridRule.Interpolation

/-!
# Error propagation in short grid words

Word estimates and the coefficient-sum estimate apply to any normed real algebra.
-/

@[expose] public section

namespace AlmostIdempotent.N2.GridInterpolation

variable {R : Type*} [NormedRing R] [NormedAlgebra ℝ R] [NormOneClass R] {L : Type*}

omit [NormedAlgebra ℝ R] in
/-- Norm of a word in bounded letters. -/
theorem word_norm (F : L → R) (hf : ∀ l, ‖F l‖ ≤ 320) (w : List L) :
    ‖(w.map F).prod‖ ≤ 320 ^ w.length := by
  induction w with
  | nil => simp
  | cons l w ih =>
    simp only [List.map_cons, List.prod_cons, List.length_cons, pow_succ']
    apply (norm_mul_le ..).trans
    gcongr; apply hf

/-- Scalar norm of a retained word. -/
theorem word_abs (f : L → ℝ) (hf : ∀ l, |f l| ≤ 1) (w : List L) : |(w.map f).prod| ≤ 1 := by
  induction w with
  | nil => simp
  | cons l w ih =>
    simp only [List.map_cons, List.prod_cons, abs_mul]
    simpa using mul_le_mul (hf l) ih (abs_nonneg _) zero_le_one

omit [NormOneClass R] in
/-- Replace a word on the rightmost common factor, one letter at a time. -/
theorem word_residual (F : L → R) (f : L → ℝ) (V : R) {s : ℝ} (hs : 0 ≤ s)
    (hf : ∀ l, ‖F l‖ ≤ 320) (ha : ∀ l, |f l| ≤ 1) (he : ∀ l, ‖F l * V - f l • V‖ ≤ s)
    (w : List L) : ‖(w.map F).prod * V - (w.map f).prod • V‖ ≤ 321 ^ w.length * s := by
  induction w with
  | nil => simpa
  | cons l w ih =>
    simp only [List.map_cons, List.prod_cons, List.length_cons, pow_succ']
    apply (residual_mul ..).trans
    calc
      _ ≤ 320 * (321 ^ w.length * s) + 1 * s := by
        gcongr <;> first | apply hf | apply he | apply word_abs f ha
      _ ≤ _ := by
        have hpow : (1 : ℝ) ≤ 321 ^ w.length := one_le_pow₀ (by norm_num)
        nlinarith [mul_le_mul_of_nonneg_right hpow hs]

omit [NormOneClass R] in
/-- Passing to a linear combination only costs the sum of absolute coefficients. -/
theorem combination_residual (F : L → R) (f : List L → ℝ) (V : R)
    (ts : List (ℝ × List L)) {s : ℝ}
    (he : ∀ q ∈ ts, ‖(q.2.map F).prod * V - f q.2 • V‖ ≤ s) :
    ‖(ts.map (fun q ↦ q.1 • (q.2.map F).prod)).sum * V -
      (ts.map (fun q ↦ q.1 * f q.2)).sum • V‖ ≤
      (ts.map (fun q ↦ |q.1|)).sum * s := by
  induction ts with
  | nil => simp
  | cons q ts ih =>
    have hq := he q (List.mem_cons_self ..)
    have htail := ih fun q' hq' ↦ he q' (List.mem_cons_of_mem _ hq')
    simp only [List.map_cons, List.sum_cons, add_mul, smul_mul_assoc, add_smul, ← smul_smul]
    rw [add_sub_add_comm, ← smul_sub]
    apply (norm_add_le ..).trans
    rw [norm_smul]
    exact add_le_add (mul_le_mul_of_nonneg_left hq (abs_nonneg _)) htail

end AlmostIdempotent.N2.GridInterpolation
