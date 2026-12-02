/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.CoordinateAverage.Coefficients
public import Mathlib.Algebra.Polynomial.BigOperators
public import Mathlib.Algebra.Polynomial.Eval.Defs
public import Mathlib.Tactic.FinCases

/-!
# Interpolation on eight fixed nodes

## Implementation notes

Centering the nodes leaves room for a spacing of 1/80. With this spacing even
the cubic idempotent correction to a Lagrange polynomial has small enough
coefficient sum for the movement estimate.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open Polynomial

/-- Symmetric interpolation nodes in the ball of radius 1/20. -/
noncomputable def cellNode (i : Fin 8) : ℝ := ((i : ℕ) * 2 - 7 : ℝ) / 160

/-- Room for a map of norm five in the small-generator hypothesis. -/
theorem cellNode_bound (i : Fin 8) : |cellNode i| ≤ 1 / 20 := by
  unfold cellNode
  have hi : (i.val : ℝ) ≤ 7 := by exact_mod_cast (show i.val ≤ 7 by omega)
  rw [abs_le]
  constructor <;> linarith [Nat.cast_nonneg (α := ℝ) i.val]

/-- Separation of distinct nodes controls the interpolation denominators. -/
private theorem cellNode_gap {i j : Fin 8} (h : i ≠ j) : 1 / 80 ≤ |cellNode i - cellNode j| := by
  rcases lt_or_gt_of_ne h with h | h
  · have hh : (i.val : ℝ) + 1 ≤ j.val := by exact_mod_cast (show i.val + 1 ≤ j.val from h)
    unfold cellNode
    exact le_trans (by linarith) (neg_le_abs _)
  · have hh : (j.val : ℝ) + 1 ≤ i.val := by exact_mod_cast (show j.val + 1 ≤ i.val from h)
    unfold cellNode
    exact le_trans (by linarith) (le_abs_self _)

/-- The cardinal polynomial for a single node. -/
noncomputable def cellLagrange (i : Fin 8) : Polynomial ℝ :=
  ∏ j ∈ Finset.univ.erase i, C (cellNode i - cellNode j)⁻¹ * (X - C (cellNode j))

/-- The Lagrange cardinal property. -/
theorem cellLagrange_eval (i j : Fin 8) :
    (cellLagrange i).eval (cellNode j) = if i = j then 1 else 0 := by
  classical
  simp only [cellLagrange, eval_prod, eval_mul, eval_C, eval_sub, eval_X]
  split_ifs with h
  · subst j
    apply Finset.prod_eq_one
    intro k hk
    have hg := cellNode_gap (Finset.ne_of_mem_erase hk).symm
    exact inv_mul_cancel₀ (abs_pos.mp (lt_of_lt_of_le (by norm_num) hg))
  · apply Finset.prod_eq_zero (Finset.mem_erase.mpr ⟨Ne.symm h, Finset.mem_univ j⟩)
    simp

/-- Degree of a cardinal polynomial. -/
theorem cellLagrange_degree (i : Fin 8) : (cellLagrange i).natDegree ≤ 7 := by
  apply (natDegree_prod_le ..).trans
  calc
    _ ≤ ∑ _j ∈ Finset.univ.erase i, 1 := Finset.sum_le_sum fun j _ ↦
      natDegree_mul_le.trans (by simp)
    _ = _ := by simp

/-- Coefficient bound obtained by multiplying seven normalized linear factors. -/
theorem cellLagrange_bound (i : Fin 8) : coefficientSum (cellLagrange i) ≤ 10 ^ 14 := by
  apply (coefficientSum_prod_le ..).trans
  calc
    _ ≤ ∏ _j ∈ Finset.univ.erase i, (84 : ℝ) := by
      refine Finset.prod_le_prod₀ (fun _ _ ↦ coefficientSum_nonneg _) fun j hj ↦ ?_
      apply (coefficientSum_mul_le ..).trans
      rw [coefficientSum_C, abs_inv]
      have hgap := cellNode_gap (Finset.ne_of_mem_erase hj).symm
      have hinv : |cellNode i - cellNode j|⁻¹ ≤ 80 := by
        apply (inv_le_comm₀ (lt_of_lt_of_le (by norm_num) hgap) (by norm_num)).2
        linarith
      have hfac := coefficientSum_sub_le X (C (cellNode j))
      rw [coefficientSum_X, coefficientSum_C] at hfac
      nlinarith [mul_le_mul hinv (hfac.trans (add_le_add_right (cellNode_bound j) 1))
        (coefficientSum_nonneg _) (by norm_num : (0 : ℝ) ≤ 80)]
    _ ≤ _ := by norm_num

/-- The corrected cardinal polynomial has a double zero at every other node
and its difference from one has a double zero at its own node. -/
noncomputable def cellHermite (i : Fin 8) : Polynomial ℝ :=
  (C 3 - C 2 * cellLagrange i) * (cellLagrange i * cellLagrange i)

/-- Values of the corrected cardinal polynomial. -/
theorem cellHermite_eval (i j : Fin 8) :
    (cellHermite i).eval (cellNode j) = if i = j then 1 else 0 := by
  simp only [cellHermite, eval_mul, eval_sub, eval_C, cellLagrange_eval]
  split <;> norm_num

/-- Degree and coefficient estimates for the corrected cardinal polynomials. -/
theorem cellHermite_bounds (i : Fin 8) :
    (cellHermite i).natDegree ≤ 21 ∧ coefficientSum (cellHermite i) ≤ 10 ^ 43 := by
  have hd := cellLagrange_degree i
  have hc := cellLagrange_bound i
  have h₁ : (C 3 - C 2 * cellLagrange i).natDegree ≤ 7 := (natDegree_sub_le ..).trans
    (max_le (by simp) (natDegree_mul_le.trans (by simpa using hd)))
  have h₂ : (cellLagrange i * cellLagrange i).natDegree ≤ 14 :=
    natDegree_mul_le.trans (Nat.add_le_add hd hd)
  have hc₂ : coefficientSum (C 2 * cellLagrange i) ≤ 2 * 10 ^ 14 := by
    apply (coefficientSum_mul_le ..).trans
    rw [coefficientSum_C, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)]
    gcongr
  have hc₁ := coefficientSum_sub_le (C 3) (C 2 * cellLagrange i)
  rw [coefficientSum_C, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 3)] at hc₁
  refine ⟨natDegree_mul_le.trans (Nat.add_le_add h₁ h₂), (coefficientSum_mul_le ..).trans ?_⟩
  apply (mul_le_mul (hc₁.trans (add_le_add_right hc₂ _)) ((coefficientSum_mul_le ..).trans
    (mul_le_mul hc hc (coefficientSum_nonneg _) (by norm_num))) (coefficientSum_nonneg _)
      (by norm_num)).trans
  norm_num

/-- Factor the table error as a squared polynomial vanishing at all nodes
times a bounded polynomial. This avoids any estimate for polynomial division. -/
theorem cellHermite_factor (i j : Fin 8) :
    ∃ R K : Polynomial ℝ, cellHermite i * cellHermite j -
        (if i = j then cellHermite i else 0) = R ^ 2 * K ∧
      (∀ k, R.eval (cellNode k) = 0) ∧ R.natDegree ≤ 14 ∧ K.natDegree ≤ 14 ∧
      coefficientSum R ≤ 10 ^ 29 ∧ coefficientSum K ≤ 10 ^ 30 := by
  let L := cellLagrange
  have ha (k : Fin 8) (b c : ℝ) (hb : |b| ≤ 3) (hc : |c| ≤ 2) :
      (C b + C c * L k).natDegree ≤ 7 ∧ coefficientSum (C b + C c * L k) ≤ 3 * 10 ^ 14 := by
    constructor
    · exact (natDegree_add_le ..).trans (max_le (by simp) (natDegree_mul_le.trans
        (by simpa [L] using cellLagrange_degree k)))
    · have h := coefficientSum_mul_le (C c) (L k)
      rw [coefficientSum_C] at h
      apply (coefficientSum_add_le ..).trans
      rw [coefficientSum_C]
      linarith [(mul_le_mul hc (cellLagrange_bound k) (coefficientSum_nonneg _) (by norm_num))]
  have prod {p q : Polynomial ℝ} (hp : p.natDegree ≤ 7 ∧ coefficientSum p ≤ 3 * 10 ^ 14)
      (hq : q.natDegree ≤ 7 ∧ coefficientSum q ≤ 3 * 10 ^ 14) :
      (p * q).natDegree ≤ 14 ∧ coefficientSum (p * q) ≤ 10 ^ 29 :=
    ⟨natDegree_mul_le.trans (Nat.add_le_add hp.1 hq.1), (coefficientSum_mul_le ..).trans <|
      (mul_le_mul hp.2 hq.2 (coefficientSum_nonneg _) (by norm_num)).trans (by norm_num)⟩
  have hl (k : Fin 8) : (L k).natDegree ≤ 7 ∧ coefficientSum (L k) ≤ 3 * 10 ^ 14 :=
    ⟨cellLagrange_degree k, (cellLagrange_bound k).trans (by norm_num)⟩
  by_cases hij : i = j
  · subst j
    let R := L i * (C (-1) + C 1 * L i)
    let K := (C 1 + C 2 * L i) * (C (-3) + C 2 * L i)
    have hR := prod (hl i) (ha i (-1) 1 (by norm_num) (by norm_num))
    have hK := prod (ha i 1 2 (by norm_num) (by norm_num)) (ha i (-3) 2 (by norm_num) (by norm_num))
    refine ⟨R, K, ?_, ?_, hR.1, hK.1, hR.2, hK.2.trans (by norm_num)⟩
    · simp [R, K, L, cellHermite, map_ofNat]; ring
    · intro k
      simp only [R, L, eval_mul, eval_add, eval_C, cellLagrange_eval]
      split <;> norm_num
  · let R := L i * L j
    let K := (C 3 + C (-2) * L i) * (C 3 + C (-2) * L j)
    have hR := prod (hl i) (hl j)
    have hK := prod (ha i 3 (-2) (by norm_num) (by norm_num))
      (ha j 3 (-2) (by norm_num) (by norm_num))
    refine ⟨R, K, ?_, ?_, hR.1, hK.1, hR.2, hK.2.trans (by norm_num)⟩
    · simp [R, K, L, cellHermite, hij]; ring
    · intro k
      simp only [R, L, eval_mul, cellLagrange_eval]
      split_ifs <;> simp_all

end AlmostIdempotent.N2
