/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.Defs
public import Mathlib.Analysis.SpecificLimits.Normed
public import Mathlib.Data.Nat.Choose.Central
public import Mathlib.RingTheory.PowerSeries.Derivative

/-!
# The central binomial series in the endomorphism algebra

## Implementation notes

The argument is the unscaled defect. The coefficients therefore agree definitionally with
those in `spectralIdempotentCLM`. The central-binomial recurrence gives a formal differential
equation over `ℚ`, from which we compute the coefficients of the square. Absolute summability
then gives the same Cauchy product in the normed algebra.
-/

@[expose] public section

namespace AlmostIdempotent.N1

open PowerSeries

variable {A : Type*} [NormedRing A] [NormedAlgebra ℂ A] [CompleteSpace A]

/-- The series at the unscaled defect (n1-spectral ⟨2⟩1). -/
noncomputable def binomialSum (d : A) : A :=
  ∑' k : ℕ, (Nat.choose (2 * k) k : ℂ) • d ^ k

/-- The formal series with central binomial coefficients. -/
private def centralBinomSeries : PowerSeries ℚ :=
  PowerSeries.mk fun n ↦ (Nat.centralBinom n : ℚ)

/-- The coefficient recurrence is the formal equation `(1 - 4X) B' = 2B`. -/
private theorem derivative_centralBinomSeries :
    derivative centralBinomSeries * (1 - C 4 * X) = C 2 * centralBinomSeries := by
  apply PowerSeries.ext
  intro n
  rw [mul_sub, mul_one, ← mul_assoc, map_sub, coeff_C_mul]
  cases n with
  | zero =>
    norm_num [coeff_zero_mul_X, coeff_derivative, centralBinomSeries, Nat.centralBinom,
      Nat.choose_one_right]
  | succ n =>
    simp only [coeff_succ_mul_X, coeff_mul_C, coeff_derivative, centralBinomSeries,
      coeff_mk, Nat.cast_succ]
    have h : ((n : ℚ) + 1 + 1) * (Nat.centralBinom (n + 1 + 1) : ℚ) =
        2 * (2 * ((n : ℚ) + 1) + 1) * (Nat.centralBinom (n + 1) : ℚ) := by
      exact_mod_cast Nat.succ_mul_centralBinom_succ (n + 1)
    linear_combination h

/-- The series `(1 - 4X) B²` has zero derivative and constant term one. -/
private theorem centralBinomSeries_sq_mul : centralBinomSeries ^ 2 * (1 - C 4 * X) = 1 := by
  apply derivative.ext
  · rw [Derivation.leibniz, smul_eq_mul, smul_eq_mul, derivative_pow, map_sub,
      derivative_one, derivative_C_mul_X, zero_sub]
    calc
      _ = 2 * centralBinomSeries * (derivative centralBinomSeries * (1 - C 4 * X)) -
          C 4 * centralBinomSeries ^ 2 := by ring
      _ = 0 := by
        rw [derivative_centralBinomSeries]
        simp only [map_ofNat]
        ring
  · simp [centralBinomSeries]

/-- The coefficients of the squared formal series satisfy the geometric recurrence. -/
private theorem coeff_centralBinomSeries_sq (n : ℕ) :
    coeff n (centralBinomSeries ^ 2) = 4 ^ n := by
  induction n with
  | zero => simp [coeff_zero_eq_constantCoeff, centralBinomSeries]
  | succ n ih =>
    have h := congrArg (coeff (n + 1)) centralBinomSeries_sq_mul
    simp only [mul_sub, mul_one, ← mul_assoc, map_sub, coeff_succ_mul_X, coeff_mul_C,
      coeff_one, Nat.add_one_ne_zero, ite_false] at h
    rw [pow_succ (4 : ℚ), ← ih]
    exact sub_eq_zero.mp h

/-- Coefficient of degree n in the square of the series (n1-spectral ⟨2⟩1). -/
theorem centralBinom_convolution (n : ℕ) :
    ∑ k ∈ Finset.range (n + 1), Nat.choose (2 * k) k * Nat.choose (2 * (n - k)) (n - k) =
      4 ^ n := by
  have h := coeff_centralBinomSeries_sq n
  rw [pow_two, coeff_mul, Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk] at h
  simp only [centralBinomSeries, coeff_mk, Nat.centralBinom_eq_two_mul_choose] at h
  exact_mod_cast h

omit [CompleteSpace A] in
/-- A positive-degree binomial term is bounded by the corresponding nonnegative scalar term. -/
private theorem norm_binomial_term_le {d : A} {η : ℝ} (hd : ‖d‖ ≤ η) {k : ℕ} (hk : 0 < k) :
    ‖(Nat.choose (2 * k) k : ℂ) • d ^ k‖ ≤ (Nat.choose (2 * k) k : ℝ) * η ^ k := by
  rw [norm_smul, Complex.norm_natCast]
  exact mul_le_mul_of_nonneg_left
    ((norm_pow_le' d hk).trans (pow_le_pow_left₀ (norm_nonneg _) hd k)) (Nat.cast_nonneg _)

-- Preserve the completeness assumption in the fixed interface.
set_option linter.unusedSectionVars false in
/-- Absolute convergence inside the scalar radius (n1-spectral ⟨2⟩1). -/
theorem summable_norm_binomial {d : A} (hd : 4 * ‖d‖ < 1) :
    Summable fun k : ℕ ↦ ‖(Nat.choose (2 * k) k : ℂ) • d ^ k‖ := by
  rw [← summable_nat_add_iff 1]
  have hgeom := summable_geometric_of_lt_one (by positivity) hd
  refine ((summable_nat_add_iff 1).2 hgeom).of_nonneg_of_le (fun _ ↦ norm_nonneg _) fun k ↦ ?_
  refine (norm_binomial_term_le le_rfl (Nat.succ_pos k)).trans ?_
  rw [mul_pow]
  exact mul_le_mul_of_nonneg_right (by exact_mod_cast Nat.centralBinom_le_four_pow (k + 1))
    (by positivity)

/-- The squared sum inverts the binomial denominator (n1-spectral ⟨2⟩1). -/
theorem binomialSum_sq {d : A} (hd : 4 * ‖d‖ < 1) :
    binomialSum d ^ 2 * (1 - (4 : ℕ) • d) = 1 := by
  have hf := summable_norm_binomial hd
  have hsq : binomialSum d ^ 2 = ∑' k : ℕ, ((4 : ℕ) • d) ^ k := by
    rw [binomialSum, pow_two, tsum_mul_tsum_eq_tsum_sum_range_of_summable_norm hf hf]
    apply tsum_congr
    intro n
    calc
      _ = ∑ k ∈ Finset.range (n + 1),
          ((Nat.choose (2 * k) k * Nat.choose (2 * (n - k)) (n - k) : ℕ) : ℂ) • d ^ n := by
        apply Finset.sum_congr rfl
        intro k hk
        rw [smul_mul_assoc, mul_smul_comm, smul_smul, ← pow_add,
          Nat.add_sub_of_le (Nat.le_of_lt_succ (Finset.mem_range.mp hk)), Nat.cast_mul]
      _ = _ := by
        rw [← Finset.sum_smul, ← Nat.cast_sum, centralBinom_convolution]
        simp only [← Nat.cast_smul_eq_nsmul ℂ, Nat.cast_pow, smul_pow]
  rw [hsq]
  apply geom_series_mul_neg
  simpa only [← Nat.cast_smul_eq_nsmul ℂ, Nat.cast_ofNat, norm_smul, Complex.norm_ofNat] using hd

/-- An element commuting with the defect commutes with the sum (n1-spectral ⟨2⟩1). -/
theorem commute_binomialSum {x d : A} (hx : Commute x d) (hd : 4 * ‖d‖ < 1) :
    Commute x (binomialSum d) := by
  have hf := (summable_norm_binomial hd).of_norm
  rw [Commute, SemiconjBy, binomialSum, ← hf.tsum_mul_left, ← hf.tsum_mul_right]
  exact tsum_congr fun k ↦ by
    rw [mul_smul_comm, smul_mul_assoc, (hx.pow_right k).eq]

/-- The nonnegative real sum is the reciprocal of the positive square root. -/
private theorem tsum_binomial_real {η : ℝ} (hη₀ : 0 ≤ η) (hη : 4 * η < 1) :
    (∑' k : ℕ, (Nat.choose (2 * k) k : ℝ) * η ^ k) = (Real.sqrt (1 - 4 * η))⁻¹ := by
  let s := ∑' k : ℕ, (Nat.choose (2 * k) k : ℝ) * η ^ k
  have hs₀ : 0 ≤ s := tsum_nonneg fun _ ↦ by positivity
  have hs : (s : ℂ) = binomialSum (η : ℂ) := by
    simp [s, Complex.ofReal_tsum, binomialSum, smul_eq_mul]
  have hnorm : 4 * ‖(η : ℂ)‖ < 1 := by
    simpa only [Complex.norm_of_nonneg hη₀] using hη
  have hsq := binomialSum_sq hnorm
  rw [← hs, nsmul_eq_mul] at hsq
  have hreal : s ^ 2 * (1 - 4 * η) = 1 := by exact_mod_cast hsq
  have hpos : 0 < 1 - 4 * η := sub_pos.mpr hη
  have hsqrt : ((Real.sqrt (1 - 4 * η))⁻¹) ^ 2 * (1 - 4 * η) = 1 := by
    rw [inv_pow, Real.sq_sqrt hpos.le, inv_mul_cancel₀ hpos.ne']
  exact (sq_eq_sq₀ hs₀ (by positivity)).mp (mul_right_cancel₀ hpos.ne' (hreal.trans hsqrt.symm))

/-- Scalar majorant for the nonconstant terms (n1-spectral ⟨1⟩4). -/
theorem binomialSum_tail_le {η : ℝ} {d : A} (hd : ‖d‖ ≤ η) (hη : 4 * η < 1) :
    ‖binomialSum d - 1‖ ≤ (Real.sqrt (1 - 4 * η))⁻¹ - 1 := by
  have hη₀ := (norm_nonneg d).trans hd
  have hnorm : 4 * ‖d‖ < 1 := (mul_le_mul_of_nonneg_left hd (by norm_num)).trans_lt hη
  have hf := summable_norm_binomial hnorm
  have htail := (summable_nat_add_iff 1).2 hf
  have hreal : Summable fun k : ℕ ↦ (Nat.choose (2 * k) k : ℝ) * η ^ k := by
    have hnorm' : 4 * ‖(η : ℂ)‖ < 1 := by
      simpa only [Complex.norm_of_nonneg hη₀] using hη
    simpa only [norm_smul, Complex.norm_natCast, norm_pow, Complex.norm_of_nonneg hη₀]
      using summable_norm_binomial hnorm'
  rw [binomialSum, hf.of_norm.tsum_eq_zero_add]
  simp only [mul_zero, Nat.choose_zero_right, Nat.cast_one, pow_zero, one_smul,
    add_sub_cancel_left]
  calc
    _ ≤ ∑' k : ℕ, ‖(Nat.choose (2 * (k + 1)) (k + 1) : ℂ) • d ^ (k + 1)‖ :=
      norm_tsum_le_tsum_norm htail
    _ ≤ ∑' k : ℕ, (Nat.choose (2 * (k + 1)) (k + 1) : ℝ) * η ^ (k + 1) :=
      htail.tsum_le_tsum (fun k ↦ norm_binomial_term_le hd (Nat.succ_pos k))
        ((summable_nat_add_iff 1).2 hreal)
    _ = _ := by
      rw [← tsum_binomial_real hη₀ hη, hreal.tsum_eq_zero_add]
      simp

end AlmostIdempotent.N1
