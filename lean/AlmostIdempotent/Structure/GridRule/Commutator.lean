/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Corners

/-!
# Polarization at a partial diagonal sum

The odd part of the Jordan polynomial controls the commutator with a multiplier
at either endpoint of the Peirce spectrum (t2-effective 1.1, equations 1–2).
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ}

/-- The commutator of two ambient multipliers, applied to a test vector. -/
def mulCommutator (m : Product A) (p z y : A) := m p (m z y) - m z (m p y)

-- Evaluate the fixed headline power in the upper bound on the defect.
set_option exponentiation.threshold 1105 in
/-- Every working product on the effective interval has bilinear norm at most two. -/
theorem Diagonal.mul_bound (d : Diagonal m e h r) (x y : A) : ‖m x y‖ ≤ 2 * ‖x‖ * ‖y‖ := by
  have hh : h ≤ 1 := d.small.trans (by norm_num [workingDefect, workFactor, n2Threshold,
    zpow_neg, inv_eq_one_div, div_le_iff₀])
  exact (d.algebra.norm_mul_le x y).trans (by gcongr; linarith)

-- Normalize the fixed rational coefficients, including the closed headline threshold.
set_option exponentiation.threshold 1105 in
/-- Working and diagonal defects are both absorbed in the common comparison scale. -/
theorem Diagonal.defect_bounds (d : Diagonal m e h r) :
    0 ≤ resetBound * h ∧ resetBound * h ≤ 1 ∧ h + resetBound * h ≤ t h ∧
      h + resetBound * h ≤ peirceRadius := by
  have hh := d.small
  have h₀ := d.nonneg
  rw [workingDefect, workFactor, n2Threshold] at hh
  simp only [t, cornerD, cornerFactor, modFactor, resetParameters.1, coordinateBound, peirceRadius]
  norm_num at hh ⊢
  exact ⟨by linarith, by linarith, by linarith, by linarith⟩

/-- Uniform norm and idempotence bounds for a partial diagonal sum, including empty support. -/
theorem Diagonal.partial_bounds (d : Diagonal m e h r) (S : Finset (Fin r)) :
    ‖d.p S‖ ≤ 2 ∧ ‖m (d.p S) (d.p S) - d.p S‖ ≤ resetBound * h := by
  let f : Diag r := fun i ↦ if i ∈ S then 1 else 0
  have hf : ‖f‖ ≤ 1 := (pi_norm_le_iff_of_nonneg zero_le_one).mpr fun i ↦ by
    by_cases hi : i ∈ S <;> simp [f, hi]
  have hff : f * f = f := by
    funext i
    by_cases hi : i ∈ S <;> simp [f, hi]
  obtain ⟨hd₀, hd₁, -, -⟩ := d.defect_bounds
  constructor
  · exact (d.incl.norm_le f).trans <| (mul_le_mul_of_nonneg_left hf (by linarith)).trans
      (by linarith)
  · have hm := d.incl.map_mul f f
    rw [hff] at hm
    exact hm.trans <| calc
      _ ≤ resetBound * h * 1 * 1 := by gcongr
      _ = _ := by ring

/-- A multiplier commutator has norm at most twice the product of its multiplier bounds. -/
theorem Diagonal.commutator_bound (d : Diagonal m e h r) (a b y : A) :
    ‖mulCommutator m a b y‖ ≤ 8 * ‖a‖ * ‖b‖ * ‖y‖ := by
  apply (norm_sub_le _ _).trans
  have h₁ := (d.mul_bound a (m b y)).trans
    (mul_le_mul_of_nonneg_left (d.mul_bound b y) (by positivity))
  have h₂ := (d.mul_bound b (m a y)).trans
    (mul_le_mul_of_nonneg_left (d.mul_bound a y) (by positivity))
  linarith

/-- The odd coefficient of the Jordan polynomial at a norm-two element. -/
theorem Diagonal.odd_commutator (d : Diagonal m e h r) {p z : A} (hp : ‖p‖ ≤ 2)
    (hz : ‖z‖ ≤ 1) (y : A) :
    ‖mulCommutator m z (m p p) y + (2 : ℝ) • mulCommutator m p (m p z) y‖ ≤ 28 * h * ‖y‖ := by
  let J (v : A) := mulCommutator m v (m v v) y
  have hj (v : A) : ‖J v‖ ≤ h * ‖v‖ ^ 3 * ‖y‖ := by
    simpa only [J, mulCommutator, d.algebra.comm (m (m v v) y) v,
      d.algebra.comm y v] using d.algebra.jordan v y
  have hid : (2 : ℝ) • (mulCommutator m z (m p p) y +
      (2 : ℝ) • mulCommutator m p (m p z) y) =
      (J (p + z) - J (p - z)) - (2 : ℝ) • J z := by
    simp only [J, mulCommutator, map_add, map_sub, LinearMap.add_apply, LinearMap.sub_apply,
      d.algebra.comm z p, two_smul]
    abel
  have hpm : ∀ v : A, ‖v‖ ≤ 3 → ‖J v‖ ≤ h * 3 ^ 3 * ‖y‖ := by
    intro v hv
    apply (hj v).trans
    have := d.nonneg
    gcongr
  have hplus := hpm (p + z) ((norm_add_le ..).trans (by linarith))
  have hminus := hpm (p - z) ((norm_sub_le ..).trans (by linarith))
  have hzero : ‖J z‖ ≤ h * 1 ^ 3 * ‖y‖ := by
    apply (hj z).trans
    have := d.nonneg
    gcongr
  have hnorm := (norm_sub_le (J (p + z) - J (p - z)) ((2 : ℝ) • J z)).trans
    (add_le_add (norm_sub_le ..) le_rfl)
  rw [← hid] at hnorm
  simp only [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)] at hnorm
  linarith

/-- Endpoint form of polarization. The absolute value of the coefficient of the
commutator is one at both endpoints. -/
theorem Diagonal.endpoint_commutator (d : Diagonal m e h r) {p z : A} (hp : ‖p‖ ≤ 2)
    (hz : ‖z‖ ≤ 1) (a : ℝ) (ha : a = 0 ∨ a = 1) (y : A) :
    ‖mulCommutator m p z y‖ ≤
      (28 * h + 8 * ‖m p p - p‖ + 32 * ‖m p z - a • z‖) * ‖y‖ := by
  let U := mulCommutator m z (m p p) y + (2 : ℝ) • mulCommutator m p (m p z) y
  let V := mulCommutator m z (m p p - p) y
  let W := (2 : ℝ) • mulCommutator m p (m p z - a • z) y
  have hid : (2 * a - 1) • mulCommutator m p z y = U - V - W := by
    simp only [U, V, W, mulCommutator, map_sub, map_smul, LinearMap.sub_apply,
      LinearMap.smul_apply]
    module
  have hb : ‖V‖ ≤ 8 * 1 * ‖m p p - p‖ * ‖y‖ := by
    exact (d.commutator_bound ..).trans (by gcongr)
  have hc : ‖W‖ ≤ 2 * (8 * 2 * ‖m p z - a • z‖ * ‖y‖) := by
    dsimp only [W]
    rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)]
    gcongr
    exact (d.commutator_bound ..).trans (by gcongr)
  have hn := (norm_sub_le (U - V) W).trans (add_le_add (norm_sub_le ..) le_rfl)
  rw [← hid, norm_smul] at hn
  have hcoef : ‖2 * a - 1‖ = 1 := by rcases ha with rfl | rfl <;> norm_num
  rw [hcoef, one_mul] at hn
  have hu : ‖U‖ ≤ 28 * h * ‖y‖ := d.odd_commutator hp hz y
  linarith

/-- The diagonal map takes the indicator of a disjoint union to a sum. -/
theorem Diagonal.p_union (d : Diagonal m e h r) (S T : Finset (Fin r)) (hs : Disjoint S T) :
    d.p (S ∪ T) = d.p S + d.p T := by
  unfold Diagonal.p
  rw [← map_add]
  congr 1
  funext i
  by_cases hi : i ∈ S
  · have hj := Finset.disjoint_left.mp hs hi
    simp [hi, hj]
  · simp [hi]

/-- The multiplier at a union of disjoint positions is the sum of their multipliers. -/
theorem Diagonal.p_biUnion (d : Diagonal m e h r) (b : Fin 3 → Finset (Fin r))
    (hb : Pairwise fun i j ↦ Disjoint (b i) (b j)) (S : Finset (Fin 3)) :
    d.p (S.biUnion b) = ∑ i ∈ S, d.p (b i) := by
  induction S using Finset.induction_on with
  | empty => simp [Diagonal.p, show (fun _ : Fin r ↦ (0 : ℝ)) = 0 from rfl]
  | @insert i s hi ih =>
    rw [Finset.biUnion_insert, d.p_union, Finset.sum_insert hi, ih]
    exact (Finset.disjoint_biUnion_right ..).mpr fun j hj ↦ hb (fun h ↦ hi (h ▸ hj))

/-- The image of two disjoint coordinate indicators has small ambient product. -/
theorem Diagonal.disjoint_mul (d : Diagonal m e h r) (S T : Finset (Fin r)) (hs : Disjoint S T) :
    ‖m (d.p S) (d.p T)‖ ≤ resetBound * h := by
  let f (s : Finset (Fin r)) : Diag r := fun i ↦ if i ∈ s then 1 else 0
  have hf (s) : ‖f s‖ ≤ 1 := (pi_norm_le_iff_of_nonneg zero_le_one).mpr fun i ↦ by
    by_cases hi : i ∈ s <;> simp [f, hi]
  have hf₀ : f S * f T = 0 := by
    ext i
    by_cases hi : i ∈ S
    · simp [f, hi, Finset.disjoint_left.mp hs hi]
    · simp [f, hi]
  have h₀ := d.defect_bounds.1
  have hh := d.incl.map_mul (f S) (f T)
  rw [hf₀, map_zero, sub_zero] at hh
  apply hh.trans
  calc
    _ ≤ resetBound * h * 1 * 1 := by gcongr <;> apply hf
    _ = _ := by ring

/-- Two disjoint partial diagonal sums have approximately commuting multipliers. -/
theorem Diagonal.disjoint_commutator (d : Diagonal m e h r) (S T : Finset (Fin r))
    (hs : Disjoint S T) (y : A) :
    ‖mulCommutator m (d.p S) (d.p T) y‖ ≤ 1000 * t h * ‖y‖ := by
  obtain ⟨hp, hd⟩ := d.partial_bounds S
  have hq := (d.partial_bounds T).1
  have hmul := d.disjoint_mul S T hs
  have ht := d.defect_bounds.2.2.1
  have hz : ‖(1 / 2 : ℝ) • d.p T‖ ≤ 1 := by
    rw [norm_smul]; norm_num; linarith
  have hc := d.endpoint_commutator hp hz 0 (Or.inl rfl) y
  have he : mulCommutator m (d.p S) ((1 / 2 : ℝ) • d.p T) y =
      (1 / 2 : ℝ) • mulCommutator m (d.p S) (d.p T) y := by
    simp [mulCommutator, smul_sub]
  rw [he, norm_smul, zero_smul, sub_zero, map_smul, norm_smul] at hc
  norm_num only [Real.norm_eq_abs, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2)] at hc
  have hb : 28 * h + 8 * ‖m (d.p S) (d.p S) - d.p S‖ +
      32 * (1 / 2 * ‖m (d.p S) (d.p T)‖) ≤ 500 * t h := by
    linarith [d.nonneg, d.defect_bounds.1]
  linarith [mul_le_mul_of_nonneg_right hb (norm_nonneg y)]

end AlmostIdempotent.N2
