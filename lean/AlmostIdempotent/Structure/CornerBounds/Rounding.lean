/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Spectral
import AlmostIdempotent.N1.BinomialSeries

/-!
# Rounding real endomorphisms by the central binomial series

## Implementation notes

The coefficient convolution is shared with the complex N1 series. For the tail we only
need the geometric majorant when four times the norm of the defect is below one half.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]

local notation "D" => A →L[ℝ] A

/-- The binomial sum in the real operator algebra. -/
noncomputable def binomialSum (d : D) : D :=
  ∑' k : ℕ, (Nat.choose (2 * k) k : ℝ) • d ^ k

omit [FiniteDimensional ℝ A] in
/-- A positive-degree binomial term is bounded by the corresponding nonnegative scalar term. -/
private theorem norm_binomial_term_le {d : D} {η : ℝ} (hd : ‖d‖ ≤ η) {k : ℕ} (hk : 0 < k) :
    ‖(Nat.choose (2 * k) k : ℝ) • d ^ k‖ ≤ (Nat.choose (2 * k) k : ℝ) * η ^ k := by
  rw [norm_smul, Real.norm_natCast]
  exact mul_le_mul_of_nonneg_left
    ((norm_pow_le' d hk).trans (pow_le_pow_left₀ (norm_nonneg _) hd k)) (Nat.cast_nonneg _)

omit [FiniteDimensional ℝ A] in
/-- Absolute convergence inside the scalar radius (n1-spectral ⟨2⟩1). -/
private theorem summable_norm_binomial {d : D} (hd : 4 * ‖d‖ < 1) :
    Summable fun k : ℕ ↦ ‖(Nat.choose (2 * k) k : ℝ) • d ^ k‖ := by
  rw [← summable_nat_add_iff 1]
  have hgeom := summable_geometric_of_lt_one (by positivity) hd
  refine ((summable_nat_add_iff 1).2 hgeom).of_nonneg_of_le (fun _ ↦ norm_nonneg _) fun k ↦ ?_
  refine (norm_binomial_term_le le_rfl (Nat.succ_pos k)).trans ?_
  rw [mul_pow]
  exact mul_le_mul_of_nonneg_right (by exact_mod_cast Nat.centralBinom_le_four_pow (k + 1))
    (by positivity)

/-- The squared sum inverts the binomial denominator (n1-spectral ⟨2⟩1). -/
private theorem binomialSum_sq {d : D} (hd : 4 * ‖d‖ < 1) :
    binomialSum d ^ 2 * (1 - (4 : ℕ) • d) = 1 := by
  have hf := summable_norm_binomial hd
  have hsq : binomialSum d ^ 2 = ∑' k : ℕ, ((4 : ℕ) • d) ^ k := by
    rw [binomialSum, pow_two, tsum_mul_tsum_eq_tsum_sum_range_of_summable_norm hf hf]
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
private theorem commute_binomialSum {x d : D} (hx : Commute x d) (hd : 4 * ‖d‖ < 1) :
    Commute x (binomialSum d) := by
  have hf := (summable_norm_binomial hd).of_norm
  rw [Commute, SemiconjBy, binomialSum, ← hf.tsum_mul_left, ← hf.tsum_mul_right]
  exact tsum_congr fun k ↦ by
    rw [mul_smul_comm, smul_mul_assoc, (hx.pow_right k).eq]

/-- The real binomial tail on the half-radius ball. -/
private theorem tail_le {d : D} (hd : 4 * ‖d‖ < 1 / 2) :
    ‖binomialSum d - 1‖ ≤ 8 * ‖d‖ := by
  let q := 4 * ‖d‖
  have hq : q < 1 := by dsimp [q]; linarith
  have hq₀ : 0 ≤ q := by dsimp [q]; positivity
  have hf := summable_norm_binomial (d := d) hq
  have ht := (summable_nat_add_iff 1).2 hf
  have hg := summable_geometric_of_lt_one hq₀ hq
  rw [binomialSum, hf.of_norm.tsum_eq_zero_add]
  simp only [mul_zero, Nat.choose_zero_right, Nat.cast_one, pow_zero, one_smul,
    add_sub_cancel_left]
  calc
    _ ≤ _ := norm_tsum_le_tsum_norm ht
    _ ≤ ∑' k : ℕ, q ^ (k + 1) := by
      apply ht.tsum_le_tsum _ ((summable_nat_add_iff 1).2 hg)
      intro k
      refine (norm_binomial_term_le le_rfl (Nat.succ_pos k)).trans ?_
      rw [show q = 4 * ‖d‖ from rfl, mul_pow]
      exact mul_le_mul_of_nonneg_right (by exact_mod_cast Nat.centralBinom_le_four_pow (k + 1))
        (by positivity)
    _ = (1 - q)⁻¹ - 1 := by linarith [hg.tsum_eq_zero_add, tsum_geometric_of_lt_one hq₀ hq,
      show q ^ 0 = 1 from pow_zero _]
    _ ≤ _ := by
      rw [sub_le_iff_le_add, inv_le_iff_one_le_mul₀ (by linarith : 0 < 1 - q)]
      dsimp [q]
      nlinarith [mul_nonneg (norm_nonneg d) (show 0 ≤ 1 - 8 * ‖d‖ by linarith)]

/-- The operator being rounded, written continuously for operator-norm estimates. -/
noncomputable def cornerRounded (T : D) : D :=
  (2⁻¹ : ℝ) • (1 + (2 • T - 1) * binomialSum (T - T ^ 2))

/-- The binomial expression squares to itself in its disk of convergence. -/
private theorem rounded_sq {T : D} (ht : 4 * ‖T - T ^ 2‖ < 1) :
    cornerRounded T ^ 2 = cornerRounded T := by
  let S := binomialSum (T - T ^ 2)
  let Q := ((2 : ℕ) • T - 1) * S
  have hTS : Commute T S :=
    commute_binomialSum ((Commute.refl T).sub_right ((Commute.refl T).pow_right 2)) ht
  have hQS : Commute ((2 : ℕ) • T - 1) S := by
    rw [two_smul]
    exact (hTS.add_left hTS).sub_left (Commute.one_left S)
  have hsq : ((2 : ℕ) • T - 1) ^ 2 = 1 - (4 : ℕ) • (T - T ^ 2) := by
    simp only [nsmul_eq_mul, Nat.cast_ofNat]
    noncomm_ring
  have hQ : Q ^ 2 = 1 := by
    change (((2 : ℕ) • T - 1) * S) ^ 2 = 1
    rw [hQS.mul_pow, (hQS.pow_pow 2 2).eq, hsq]
    exact binomialSum_sq ht
  have hadd : (1 + Q) ^ 2 = (2 : ℝ) • (1 + Q) := by
    rw [sq, add_mul, one_mul, mul_add, mul_one, ← sq, hQ, two_smul]
    abel
  change ((2⁻¹ : ℝ) • (1 + Q)) ^ 2 = (2⁻¹ : ℝ) • (1 + Q)
  rw [smul_pow, hadd, smul_smul]
  norm_num

/-- Idempotence and displacement for real endomorphism rounding. -/
theorem roundOp_bounds (F : Module.End ℝ A) (T : D) (hF : T.toLinearMap = F)
    (ht : 4 * ‖T - T ^ 2‖ < 1 / 2) : roundOp F ^ 2 = roundOp F ∧
    ‖(cornerRounded T) - T‖ ≤ 4 * (2 * ‖T‖ + 1) * ‖T - T ^ 2‖ := by
  subst F
  refine ⟨congrArg ContinuousLinearMap.toLinearMap (rounded_sq (T := T) (by linarith)), ?_⟩
  let S := binomialSum (T - T ^ 2)
  have heq : cornerRounded T - T = (2⁻¹ : ℝ) • (((2 : ℕ) • T - 1) * (S - 1)) := by
    have hhalf : (2⁻¹ : ℝ) • ((2 : ℕ) • T) = T := by
      rw [← Nat.cast_smul_eq_nsmul ℝ, smul_smul]
      norm_num
    calc
      _ = (2⁻¹ : ℝ) • ((1 + (2 • T - 1) * S) - 2 • T) := by
        rw [smul_sub, hhalf]
        rfl
      _ = _ := by congr 1; rw [mul_sub, mul_one]; abel
  rw [heq, norm_smul]
  have hA : ‖(2 : ℕ) • T - 1‖ ≤ 2 * ‖T‖ + 1 := by
    refine (norm_sub_le ..).trans (add_le_add ?_ ContinuousLinearMap.norm_id_le)
    rw [two_smul]
    linarith [norm_add_le T T]
  calc
    _ ≤ ‖(2⁻¹ : ℝ)‖ * ((2 * ‖T‖ + 1) * (8 * ‖T - T ^ 2‖)) := by
      gcongr
      exact (norm_mul_le ..).trans (mul_le_mul hA (tail_le ht) (norm_nonneg _) (by positivity))
    _ = _ := by norm_num; ring

/-- On a fixed vector the defect kills every positive degree binomial term. -/
theorem roundOp_fixed (F : Module.End ℝ A) (T : D) (hF : T.toLinearMap = F)
    (ht : 4 * ‖T - T ^ 2‖ < 1) {x : A} (hx : F x = x) : roundOp F x = x := by
  subst F
  change T x = x at hx
  let d := T - T ^ 2
  have hd : d x = 0 := by change T x - T (T x) = 0; simp [hx]
  have heval : binomialSum d x = ∑' k : ℕ, (Nat.choose (2 * k) k : ℝ) • (d ^ k) x :=
    (ContinuousLinearMap.apply ℝ A x).map_tsum (summable_norm_binomial ht).of_norm
  have hS : binomialSum d x = x := by
    rw [heval, tsum_eq_single 0]
    · simp
    · intro k hk
      obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hk
      rw [pow_succ, mul_apply_eq_comp, hd, map_zero, smul_zero]
  change ((2⁻¹ : ℝ) • (1 + ((2 : ℕ) • T - 1) * binomialSum d)) x = x
  simp only [smul_apply, add_apply,
    one_apply_eq_self, mul_apply_eq_comp, hS,
    sub_apply, two_smul, hx, add_sub_cancel_right]
  rw [← two_smul ℝ, smul_smul]
  norm_num

end AlmostIdempotent.N2
