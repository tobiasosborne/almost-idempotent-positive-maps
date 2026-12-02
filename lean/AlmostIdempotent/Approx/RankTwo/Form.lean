/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.RankTwo.MiddleSquare
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.Tactic.Module

/-!
# The scalar part of the square

## Implementation notes

The square estimate determines the absolute size of the quadratic form. To determine its
sign we add the square of a scalar multiple of the unit.
-/

@[expose] public section

namespace AlmostIdempotent.N2.RankTwo

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
variable {m : Product A} {e p : A} {ε δ : ℝ}

/-- The sum-of-squares axiom forces a scalar square approximation to be positive, with
quadratic value near the squared norm. -/
theorem square_value (H : PeirceInput m e p ε δ) (x : A) (q : ℝ)
    (herr : ‖m x x - q • e‖ ≤ spinSquareBound * (ε + δ) * ‖x‖ ^ 2) :
    (x ≠ 0 → 0 < q) ∧ |q - ‖x‖ ^ 2| ≤ spinFormBound * (ε + δ) * ‖x‖ ^ 2 := by
  let N := ‖x‖ ^ 2
  let h := ε + δ
  obtain ⟨hε, hδ, ht⟩ := defects H
  have hh : 0 ≤ h := add_nonneg hε hδ
  have he := abs_le.mp H.algebra.norm_unit
  have hN : 0 ≤ N := sq_nonneg _
  have hx₀ : (1 - ε) * N ≤ ‖m x x‖ := H.algebra.norm_sq_ge x
  have hx₁ : ‖m x x‖ ≤ (1 + ε) * N := by
    simpa [N, sq, mul_assoc] using H.algebra.norm_mul_le x x
  change ‖m x x - q • e‖ ≤ 6200 * h * N at herr
  have h₁ := norm_le_insert' (m x x) (q • e)
  have h₂ := norm_le_insert (m x x) (q • e)
  rw [norm_smul, Real.norm_eq_abs] at h₁ h₂
  have he₀ : 0.99 ≤ ‖e‖ := by linarith
  have he₁ : ‖e‖ ≤ 1.01 := by linarith
  have hscale : ε * N ≤ h * N := by gcongr; exact le_add_of_nonneg_right hδ
  have htN : h * N ≤ (1 / 10 ^ 14) * N := by gcongr
  have hq : |q| ≤ 2 * N := by
    linarith [mul_le_mul_of_nonneg_left he₀ (abs_nonneg q)]
  have heq₀ := mul_le_mul_of_nonneg_left he.1 (abs_nonneg q)
  have heq₁ := mul_le_mul_of_nonneg_left he.2 (abs_nonneg q)
  have hqε := mul_le_mul_of_nonneg_right hq hε
  have hbounds : N - 10000 * h * N ≤ |q| ∧ |q| ≤ N + 10000 * h * N := by
    constructor <;> linarith
  have hsign (hq' : q ≤ 0) : x = 0 := by
    let y := Real.sqrt (-q) • e
    have hr := Real.sq_sqrt (neg_nonneg.mpr hq')
    have hy : m y y = (-q) • e := by
      simp only [y, map_smul, LinearMap.smul_apply, H.unit e, smul_smul, ← sq, hr]
    have hn : ‖y‖ ^ 2 ≤ 3 * N := by
      simp only [y, norm_smul, Real.norm_eq_abs, abs_of_nonneg (Real.sqrt_nonneg _), mul_pow, hr]
      rw [abs_of_nonpos hq'] at hq
      have hsq : ‖e‖ ^ 2 ≤ 1.01 ^ 2 := by gcongr
      nlinarith [mul_le_mul_of_nonneg_left hsq (neg_nonneg.mpr hq')]
    have hsum := H.algebra.norm_sq_le_norm_add x y
    rw [hy, neg_smul, ← sub_eq_add_neg] at hsum
    change ‖m x x‖ ≤ _ + ε * (N + _) at hsum
    have : N ≤ 0 := by linarith [mul_le_mul_of_nonneg_left hn hε]
    exact norm_eq_zero.mp (by nlinarith [show ‖x‖ ^ 2 ≤ 0 from this])
  have hp (hx : x ≠ 0) : 0 < q := lt_of_not_ge (fun hn ↦ hx (hsign hn))
  refine ⟨hp, ?_⟩
  have hq₀ : 0 ≤ q := by
    by_cases hz : x = 0
    · have hNz : N = 0 := by simp [N, hz]
      exact le_of_eq (abs_eq_zero.mp (by linarith [abs_nonneg q] : |q| = 0)).symm
    · exact (hp hz).le
  rw [abs_of_nonneg hq₀] at hbounds
  exact abs_le.mpr ⟨by change -(10000 * h * N) ≤ q - N; linarith,
    by change q - N ≤ 10000 * h * N; linarith⟩

variable [FiniteDimensional ℝ A]

/-- Homogeneous middle estimates for the linear multiplier and the quadratic remainder. -/
theorem middle_estimates (H : PeirceInput m e p ε δ)
    (hz : Module.finrank ℝ (zeroCluster (m p)).range = 1)
    (ho : Module.finrank ℝ (oneCluster (m p)).range = 1)
    (l : A →ₗ[ℝ] ℝ)
    (hl : ∀ x : A, ∃ (b : ℝ) (z : (halfCluster (m p)).range),
      x = l x • e + b • symm e p + (z : A))
    (w : (halfCluster (m p)).range) :
    ‖m (symm e p) w‖ ≤ 17 * (ε + δ) * ‖w‖ ∧
      ‖m w w - l (m w w) • e‖ ≤ 600 * (ε + δ) * ‖w‖ ^ 2 := by
  by_cases hw : w = 0
  · simp [hw]
  let u := NormedSpace.normalize w
  have hu : ‖u‖ = 1 := NormedSpace.norm_normalize hw
  have heq : ‖w‖ • (u : A) = (w : A) := congrArg Subtype.val (NormedSpace.norm_smul_normalize w)
  obtain ⟨b, z, h⟩ := hl (m (u : A) u)
  have hs := middle_square_unit H hz ho u z hu _ b h
  have hm := middle_unit H u hu
  constructor
  · calc
      _ = ‖w‖ * ‖m (symm e p) u‖ := by conv_lhs => rw [← heq, map_smul, norm_smul, norm_norm]
      _ ≤ _ := by linarith [mul_le_mul_of_nonneg_left hm (norm_nonneg w)]
  · have Hquad : m w w - l (m w w) • e = (‖w‖ ^ 2) • (m u u - l (m u u) • e) := by
      conv_lhs => rw [← heq]
      simp [map_smul, smul_sub, smul_smul, sq, mul_assoc]
    rw [Hquad, norm_smul, Real.norm_of_nonneg (sq_nonneg _)]
    linarith [mul_le_mul_of_nonneg_left hs (sq_nonneg ‖w‖)]

/-- Square estimate on vectors having zero scalar coordinate. -/
theorem vector_square (H : PeirceInput m e p ε δ)
    (hz : Module.finrank ℝ (zeroCluster (m p)).range = 1)
    (ho : Module.finrank ℝ (oneCluster (m p)).range = 1)
    (l : A →ₗ[ℝ] ℝ)
    (hl : ∀ x : A, ∃ (b : ℝ) (z : (halfCluster (m p)).range),
      x = l x • e + b • symm e p + (z : A))
    (b : ℝ) (w : (halfCluster (m p)).range) :
    let x := b • symm e p + (w : A)
    ‖m x x - (b * b + l (m w w)) • e‖ ≤ spinSquareBound * (ε + δ) * ‖x‖ ^ 2 := by
  let s := symm e p
  let x := b • s + (w : A)
  let h := ε + δ
  have hh : 0 ≤ h := add_nonneg (defects H).1 (defects H).2.1
  obtain ⟨hb, hw⟩ := synthesis_bounds H hz ho 0 b w
  simp only [abs_zero, zero_add, zero_smul] at hb hw
  have hid : m x x - (b * b + l (m w w)) • e =
      (b * b) • (m s s - e) + (2 * b) • (m s w) + (m w w - l (m w w) • e) := by
    simp only [x, map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply,
      H.algebra.comm (w : A) s]
    module
  obtain ⟨hm, hs⟩ := middle_estimates H hz ho l hl w
  change ‖m x x - _‖ ≤ _
  rw [hid]
  refine norm_add₃_le.trans ?_
  simp only [norm_smul, Real.norm_eq_abs, abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)]
  calc
    _ ≤ ((6 * ‖x‖) * (6 * ‖x‖)) * (4 * h) +
        (2 * (6 * ‖x‖)) * (17 * h * (3 * ‖x‖)) + (600 * h * (3 * ‖x‖) ^ 2) := by
      have hk : ‖m s s - e‖ ≤ 4 * h := by linarith [symm_square H, (defects H).1]
      apply add_le_add (add_le_add ?_ ?_) (hs.trans ?_)
      · gcongr
      · apply mul_le_mul ?_ (hm.trans ?_) (norm_nonneg _) (by positivity) <;> gcongr
      · gcongr
    _ ≤ _ := by change _ ≤ 6200 * h * ‖x‖ ^ 2; nlinarith [mul_nonneg hh (sq_nonneg ‖x‖)]

end AlmostIdempotent.N2.RankTwo
