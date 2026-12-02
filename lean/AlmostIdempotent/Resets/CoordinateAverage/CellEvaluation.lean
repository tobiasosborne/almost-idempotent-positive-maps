/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.CoordinateAverage.Interpolation

/-!
# Evaluating corrected cardinal polynomials in the ambient algebra

## Implementation notes

The source and target powers differ by a geometrically damped product defect.
Consequently a polynomial vanishing at every source coordinate evaluates to
an element of order the input defect, and its square has quadratic size.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open Polynomial

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
variable {m : Product A} {e : A} {r : ℕ} {f : Diag r →ₗ[ℝ] A} {η d : ℝ}

/-- Compare evaluation for the specified target powers to ordinary evaluation
at each coordinate of the source. -/
theorem cellPoly_compare (H : PowerInput m e η) (hd : 0 ≤ d) (hunit : f 1 = e)
    (hdef : ∀ x y, ‖m (f x) (f y) - f (x * y)‖ ≤ d * ‖x‖ * ‖y‖)
    {t : Diag r} (ht : ‖t‖ ≤ 1) (hu : ‖f t‖ ≤ 1 / 4) (p : Polynomial ℝ) :
    ‖polyValue m e (f t) p - f (fun i ↦ p.eval (t i))‖ ≤ 2 * d * coefficientSum p := by
  let a := fun k : ℕ ↦ ((m (f t)) ^ k) e
  have ht' (j : ℕ) : ‖t ^ j‖ ≤ 1 := by
    refine (pi_norm_le_iff_of_nonneg zero_le_one).2 fun i ↦ ?_
    change ‖(t i) ^ j‖ ≤ _
    rw [norm_pow]
    exact pow_le_one₀ (norm_nonneg _) ((norm_le_pi_norm t i).trans ht)
  have hc (j : ℕ) : ‖a j - f (t ^ j)‖ ≤ 2 * d := by
    induction j with
    | zero => simp [a, hunit, hd]
    | succ j ih =>
      change ‖((m (f t)) ^ (j + 1)) e - _‖ ≤ _
      rw [pow_succ', mul_apply_eq_comp, pow_succ' t]
      apply (norm_sub_le_norm_sub_add_norm_sub _ (m (f t) (f (t ^ j))) _).trans
      rw [← map_sub]
      have h := H.bounded (f t) (a j - f (t ^ j))
      have h₁ := mul_le_mul (mul_le_mul_of_nonneg_left hu (by norm_num : (0 : ℝ) ≤ 2)) ih
        (norm_nonneg _) (by norm_num)
      have h₂ := hdef t (t ^ j)
      have h₃ := mul_le_mul (mul_le_mul_of_nonneg_left ht hd) (ht' j) (norm_nonneg _)
        (by positivity)
      change ‖m (f t) (a j - f (t ^ j))‖ + _ ≤ _
      linarith
  have he : (fun i ↦ p.eval (t i)) = ∑ n ∈ p.support, p.coeff n • t ^ n := by
    ext i
    simp [eval_eq_sum, sum_def, Finset.sum_apply]
  rw [he, map_sum]
  simp only [map_smul, polyValue, ← Finset.sum_sub_distrib, ← smul_sub]
  unfold coefficientSum
  rw [Finset.mul_sum]
  refine norm_sum_le_of_le _ fun i _ ↦ ?_
  rw [norm_smul, Real.norm_eq_abs, mul_comm (2 * d)]
  exact mul_le_mul_of_nonneg_left (hc i) (abs_nonneg _)

/-- Subtraction of ordinary polynomials commutes with the linear evaluation. -/
private theorem polyValue_sub (m : Product A) (e u : A) (p q : Polynomial ℝ) :
    polyValue m e u (p - q) = polyValue m e u p - polyValue m e u q :=
  map_sub (Polynomial.lsum (fun k ↦ (LinearMap.id : ℝ →ₗ[ℝ] ℝ).smulRight (((m u) ^ k) e))) p q

/-- At the encoded generator, the corrected cell indicators satisfy the coordinate
multiplication table up to quadratic error and the Jordan defect. -/
theorem cellTable_bound (H : PowerInput m e η) (hd : 0 ≤ d) (hunit : f 1 = e)
    (hdef : ∀ x y, ‖m (f x) (f y) - f (x * y)‖ ≤ d * ‖x‖ * ‖y‖)
    (index : Fin r → Fin 8) (i j : Fin 8)
    (hu : ‖f (cellNode ∘ index)‖ ≤ 1 / 4) :
    let V := polyValue m e (f (cellNode ∘ index))
    ‖m (V (cellHermite i)) (V (cellHermite j)) - (if i = j then V (cellHermite i) else 0)‖ ≤
      10 ^ 200 * (d ^ 2 + η) := by
  let t := cellNode ∘ index
  let V := polyValue m e (f t)
  let P := cellHermite i
  let Q := cellHermite j
  have hη := H.nonneg
  have ht : ‖t‖ ≤ 1 := (pi_norm_le_iff_of_nonneg zero_le_one).2 fun k ↦
    (cellNode_bound (index k)).trans (by norm_num)
  obtain ⟨R, K, he, hzero, hr, hk, hr₁, hk₁⟩ := cellHermite_factor i j
  have hR : ‖V R‖ ≤ 2 * d * 10 ^ 29 := by
    have hc := cellPoly_compare H hd hunit hdef ht hu R
    have hf : (fun k ↦ R.eval (t k)) = 0 := funext fun _ ↦ hzero _
    rw [hf, map_zero, sub_zero] at hc
    exact hc.trans (mul_le_mul_of_nonneg_left hr₁ (by positivity))
  have hs : coefficientSum (R ^ 2) ≤ 10 ^ 58 := by
    rw [sq]
    exact (coefficientSum_mul_le ..).trans ((mul_le_mul hr₁ hr₁ (coefficientSum_nonneg _)
      (by norm_num)).trans (by norm_num))
  have hRs : ‖V (R ^ 2)‖ ≤ 8 * 10 ^ 58 * d ^ 2 + 10 ^ 125 * η := by
    have herr := polyProduct H hu R R (by omega) (by omega)
    rw [← sq, norm_sub_rev] at herr
    have hb := H.bounded (V R) (V R)
    have h₁ := mul_le_mul (mul_le_mul_of_nonneg_left hR (by norm_num : (0 : ℝ) ≤ 2)) hR
      (norm_nonneg _) (by positivity)
    have h₂ := mul_le_mul (mul_le_mul_of_nonneg_left hr₁ (mul_nonneg (by
      norm_num [powerProductBound] : 0 ≤ powerProductBound) hη)) hr₁ (coefficientSum_nonneg _) (by
        unfold powerProductBound; positivity)
    change ‖V (R ^ 2) - m (V R) (V R)‖ ≤ _ at herr
    unfold powerProductBound at herr h₂
    linarith [norm_le_norm_add_norm_sub' (V (R ^ 2)) (m (V R) (V R))]
  have hK : ‖V K‖ ≤ 2 * 10 ^ 30 := (polyValue_norm H hu K).trans (by gcongr)
  have hD := polyProduct H hu (R ^ 2) K ((natDegree_pow_le_of_le 2 hr).trans (by decide)) (by omega)
  change ‖m (V (R ^ 2)) (V K) - V (R ^ 2 * K)‖ ≤ _ at hD
  have hD' : ‖m (V (R ^ 2)) (V K) - V (R ^ 2 * K)‖ ≤ 10 ^ 155 * η := by
    apply hD.trans
    unfold powerProductBound
    calc
      _ ≤ 10 ^ 67 * η * 10 ^ 58 * 10 ^ 30 := by gcongr; exact coefficientSum_nonneg _
      _ = _ := by ring
  have hB := H.bounded (V (R ^ 2)) (V K)
  have hb' := mul_le_mul (mul_le_mul_of_nonneg_left hRs (by norm_num : (0 : ℝ) ≤ 2)) hK
    (norm_nonneg _) (by positivity)
  have hdiff : V (R ^ 2 * K) = V (P * Q) - (if i = j then V P else 0) := by
    dsimp only [V]
    rw [← he, polyValue_sub]
    split <;> simp [P, Q, polyValue]
  have h₁ := (cellHermite_bounds i).1
  have h₂ := (cellHermite_bounds j).1
  have htab := polyProduct H hu P Q (by dsimp [P]; omega) (by dsimp [Q]; omega)
  change ‖m (V P) (V Q) - V (P * Q)‖ ≤ _ at htab
  have htab' : ‖m (V P) (V Q) - V (P * Q)‖ ≤ 10 ^ 153 * η := by
    apply htab.trans
    unfold powerProductBound
    calc
      _ ≤ 10 ^ 67 * η * 10 ^ 43 * 10 ^ 43 := by
        gcongr <;> first | exact coefficientSum_nonneg _ | exact (cellHermite_bounds _).2
      _ = _ := by ring
  have hmid := norm_le_norm_add_norm_sub (m (V (R ^ 2)) (V K)) (V (R ^ 2 * K))
  change ‖m (V P) (V Q) - _‖ ≤ _
  apply (norm_sub_le_norm_sub_add_norm_sub _ (V (P * Q)) _).trans
  rw [← hdiff]
  linarith [sq_nonneg d]

end AlmostIdempotent.N2
