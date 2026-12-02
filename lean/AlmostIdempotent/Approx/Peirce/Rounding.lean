/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.BinomialSeries
public import AlmostIdempotent.Approx.Spectral
public import Mathlib.Tactic.NoncommRing

/-!
# Real binomial rounding of an endomorphism

## Implementation notes

We use the natural-number convolution identity already proved for the N1 series.
The geometric majorant also controls the distance to the unrounded polynomial.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [CompleteSpace A]

local notation "D" => A →L[ℝ] A

/-- Central binomial series in the real operator algebra. -/
noncomputable def realBinomialSum (d : D) : D :=
  ∑' k : ℕ, (Nat.choose (2 * k) k : ℝ) • d ^ k

omit [CompleteSpace A] in
/-- Each positive-degree term is dominated by the geometric majorant. -/
private theorem realBinomialTerm_le (d : D) {n : ℕ} (hn : 0 < n) :
    ‖(Nat.choose (2 * n) n : ℝ) • d ^ n‖ ≤ (4 * ‖d‖) ^ n := by
  rw [norm_smul, Real.norm_natCast, mul_pow]
  exact mul_le_mul (by exact_mod_cast Nat.centralBinom_le_four_pow n)
    (norm_pow_le' d hn) (norm_nonneg _) (by positivity)

omit [CompleteSpace A] in
/-- Absolute convergence within the radius of the real series. -/
theorem realBinomialSummable {d : D} (hd : 4 * ‖d‖ < 1) :
    Summable fun k : ℕ ↦ ‖(Nat.choose (2 * k) k : ℝ) • d ^ k‖ := by
  rw [← summable_nat_add_iff 1]
  have hgeom := summable_geometric_of_lt_one (by positivity) hd
  refine ((summable_nat_add_iff 1).2 hgeom).of_nonneg_of_le (fun _ ↦ norm_nonneg _) ?_
  exact fun k ↦ realBinomialTerm_le d (Nat.succ_pos k)

/-- The squared sum inverts the binomial denominator (n1-spectral ⟨2⟩1). -/
theorem realBinomialSum_sq {d : D} (hd : 4 * ‖d‖ < 1) :
    realBinomialSum d ^ 2 * (1 - (4 : ℕ) • d) = 1 := by
  have hf := realBinomialSummable hd
  have hsq : realBinomialSum d ^ 2 = ∑' k : ℕ, ((4 : ℕ) • d) ^ k := by
    rw [realBinomialSum, pow_two, tsum_mul_tsum_eq_tsum_sum_range_of_summable_norm hf hf]
    apply tsum_congr
    intro n
    calc
      _ = ∑ k ∈ Finset.range (n + 1),
          ((Nat.choose (2 * k) k * Nat.choose (2 * (n - k)) (n - k) : ℕ) : ℝ) • d ^ n := by
        apply Finset.sum_congr rfl
        intro k hk
        rw [smul_mul_assoc, mul_smul_comm, smul_smul, ← pow_add,
          Nat.add_sub_of_le (Nat.le_of_lt_succ (Finset.mem_range.mp hk)), Nat.cast_mul]
      _ = _ := by
        rw [← Finset.sum_smul, ← Nat.cast_sum, N1.centralBinom_convolution]
        simp only [← Nat.cast_smul_eq_nsmul ℝ, Nat.cast_pow, smul_pow]
  rw [hsq]
  apply geom_series_mul_neg
  simpa only [← Nat.cast_smul_eq_nsmul ℝ, Nat.cast_ofNat, norm_smul, Real.norm_ofNat] using hd

/-- An element commuting with the defect commutes with the sum (n1-spectral ⟨2⟩1). -/
theorem commute_realBinomialSum {x d : D} (hx : Commute x d) (hd : 4 * ‖d‖ < 1) :
    Commute x (realBinomialSum d) := by
  have hf := (realBinomialSummable hd).of_norm
  rw [Commute, SemiconjBy, realBinomialSum, ← hf.tsum_mul_left, ← hf.tsum_mul_right]
  exact tsum_congr fun k ↦ by
    rw [mul_smul_comm, smul_mul_assoc, (hx.pow_right k).eq]

/-- The nonconstant tail is at most five times the input norm at small defects. -/
theorem realBinomialTail {d : D} (hd : 4 * ‖d‖ ≤ 1 / 5) :
    ‖realBinomialSum d - 1‖ ≤ 5 * ‖d‖ := by
  have hr : 4 * ‖d‖ < 1 := by linarith
  have hf := realBinomialSummable hr
  have hg := summable_geometric_of_lt_one (by positivity) hr
  rw [realBinomialSum, hf.of_norm.tsum_eq_zero_add]
  simp only [mul_zero, Nat.choose_zero_right, Nat.cast_one, pow_zero, one_smul,
    add_sub_cancel_left]
  calc
    _ ≤ ∑' k : ℕ, ‖(Nat.choose (2 * (k + 1)) (k + 1) : ℝ) • d ^ (k + 1)‖ :=
      norm_tsum_le_tsum_norm ((summable_nat_add_iff 1).2 hf)
    _ ≤ ∑' k : ℕ, (4 * ‖d‖) ^ (k + 1) :=
      ((summable_nat_add_iff 1).2 hf).tsum_le_tsum (fun k ↦ realBinomialTerm_le d (Nat.succ_pos k))
        ((summable_nat_add_iff 1).2 hg)
    _ = (1 - 4 * ‖d‖)⁻¹ - 1 := by
      have h := hg.tsum_eq_zero_add
      rw [tsum_geometric_of_lt_one (by positivity) hr, pow_zero] at h
      linarith
    _ ≤ _ := by
      rw [sub_le_iff_le_add, inv_le_iff_one_le_mul₀ (by linarith)]
      nlinarith [mul_nonneg (norm_nonneg d) (sub_nonneg.mpr hd)]

/-- Rounding expressed in the algebra of continuous endomorphisms. -/
noncomputable def rounded (F : D) : D :=
  (2⁻¹ : ℝ) • (1 + (2 • F - 1) * realBinomialSum (F - F ^ 2))

/-- Commutation with the input polynomial persists under rounding. -/
theorem rounded_commute {T F : D} (h : Commute T F) (hd : 4 * ‖F - F ^ 2‖ < 1) :
    Commute T (rounded F) := by
  unfold rounded
  rw [two_smul]
  have hF := (h.add_right h).sub_right (Commute.one_right T)
  exact ((Commute.one_right T).add_right (hF.mul_right
    (commute_realBinomialSum (h.sub_right (h.pow_right 2)) hd))).smul_right _

/-- The rounded operator is idempotent. -/
theorem rounded_sq {F : D} (hd : 4 * ‖F - F ^ 2‖ < 1) : rounded F ^ 2 = rounded F := by
  let S := realBinomialSum (F - F ^ 2)
  let Q := ((2 : ℕ) • F - 1) * S
  have hc : Commute F S := commute_realBinomialSum ((Commute.refl F).sub_right
    ((Commute.refl F).pow_right 2)) hd
  have hcs : Commute ((2 : ℕ) • F - 1) S := by
    rw [two_smul]
    exact (hc.add_left hc).sub_left (Commute.one_left S)
  have he : ((2 : ℕ) • F - 1) ^ 2 = 1 - (4 : ℕ) • (F - F ^ 2) := by
    simp only [nsmul_eq_mul, Nat.cast_ofNat]
    noncomm_ring
  have hQ : Q ^ 2 = 1 := by
    rw [show Q = _ from rfl, hcs.mul_pow, (hcs.pow_pow 2 2).eq, he]
    exact realBinomialSum_sq hd
  have hadd : (1 + Q) ^ 2 = (2 : ℝ) • (1 + Q) := by
    rw [sq, add_mul, one_mul, mul_add, mul_one, ← sq, hQ, two_smul]
    abel
  change ((2⁻¹ : ℝ) • (1 + Q)) ^ 2 = (2⁻¹ : ℝ) • (1 + Q)
  rw [smul_pow, hadd, smul_smul]
  norm_num

end AlmostIdempotent.N2
