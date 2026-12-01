/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.RangeAlgebra
public import AlmostIdempotent.N1.States
import Mathlib.Algebra.QuadraticDiscriminant

/-!
# The state-weighted Kadison estimate

## Implementation notes

The scalar covariance is evaluated in the pulled-back state, including the outer application
of the map in its first term. Its diagonal controls the mixed term by real Cauchy–Schwarz.
-/

@[expose] public section

namespace AlmostIdempotent.N1

open scoped ComplexOrder

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

variable {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} {η : ℝ}

/-- The state ω = ρΦ (n1-weighted-kadison ⟨1⟩1). -/
noncomputable abbrev weightedState (h : Hypotheses Φ η) (ρ : State E) : State E :=
  pullState h.positive h.unital ρ

/-- Scalar Kadison covariance, used on hermitian inputs (n1-weighted-kadison ⟨1⟩2). -/
noncomputable def covariance (Φ : B →ₗ[ℂ] B) (ω : State E) (x y : B) : ℝ :=
  expect ω (Φ (circ x y) - circ (Φ x) (Φ y))

/-- Range variance coefficient (n1-weighted-kadison ⟨1⟩2). -/
def varianceConst : ℝ := 9

/-- Mixed square-root coefficient (n1-weighted-kadison ⟨1⟩2). -/
def weightedConst : ℝ := 3

/-- Linear cost after replacing Φ by P (n1-weighted-kadison QED). -/
def weightedProjectionConst : ℝ := 8

omit [FiniteDimensional ℂ E] in
/-- The diagonal of the Jordan product is the associative square. -/
private theorem circ_diag (x : B) : circ x x = x ^ 2 := by
  simp [circ, ← two_smul ℝ (x * x), smul_smul, pow_two]

/-- The ambient Jordan product preserves hermitian inputs. -/
private theorem circ_sa {x y : B} (hx : IsSelfAdjoint x) (hy : IsSelfAdjoint y) :
    IsSelfAdjoint (circ x y) :=
  (jordanMul (⟨x, hx⟩ : selfAdjoint B) ⟨y, hy⟩).property

omit [FiniteDimensional ℂ E] in
/-- State evaluation takes differences to real differences. -/
private theorem expect_sub (ρ : State E) (x y : B) :
    expect ρ (x - y) = expect ρ x - expect ρ y := by
  simp [expect]

omit [FiniteDimensional ℂ E] in
/-- The real part of a state is nonnegative on the positive cone. -/
private theorem expect_nonneg (ρ : State E) {x : B} (hx : 0 ≤ x) : 0 ≤ expect ρ x :=
  (ρ.val.map_nonneg hx).1

/-- The pre-GNS inner product bounds the evaluation of a product with hermitian left factor. -/
private theorem expect_mul_abs_le (ρ : State E) {x : B} (hx : IsSelfAdjoint x) (y : B) :
    |expect ρ (x * y)| ≤ stateSeminorm ρ x * stateSeminorm ρ y := by
  apply (Complex.abs_re_le_norm _).trans
  simpa only [hx.star_eq, PositiveLinearMap.preGNS_inner_def,
    PositiveLinearMap.preGNS_norm_def, PositiveLinearMap.ofPreGNS_toPreGNS, stateSeminorm,
    expect] using
    norm_inner_le_norm (𝕜 := ℂ) (ρ.val.toPreGNS x) (ρ.val.toPreGNS y)

/-- State Cauchy–Schwarz on the hermitian Jordan product (n1-holes preamble). -/
theorem expect_circ_le (ρ : State E) {x y : B} (hx : IsSelfAdjoint x) (hy : IsSelfAdjoint y) :
    |expect ρ (circ x y)| ≤ stateSeminorm ρ x * stateSeminorm ρ y := by
  have hxy := expect_mul_abs_le ρ hx y
  have hyx := expect_mul_abs_le ρ hy x
  rw [mul_comm] at hyx
  unfold circ expect
  rw [PositiveLinearMap.map_smul_of_tower, Complex.smul_re, smul_eq_mul, abs_mul,
    map_add, Complex.add_re]
  change |(2 : ℝ)⁻¹| * |expect ρ (x * y) + expect ρ (y * x)| ≤ _
  rw [abs_of_nonneg (by norm_num : 0 ≤ (2 : ℝ)⁻¹)]
  linarith [abs_add_le (expect ρ (x * y)) (expect ρ (y * x))]

/-- Pointwise invariance error (n1-weighted-kadison ⟨1⟩1). -/
theorem weighted_almost_invariant (h : Hypotheses Φ η) (ρ : State E) {z : B}
    (hz : IsSelfAdjoint z) :
    |expect (weightedState h ρ) (Φ z) - expect (weightedState h ρ) z| ≤ η * ‖z‖ := by
  change |expect ρ (Φ (Φ z)) - expect ρ (Φ z)| ≤ _
  rw [← expect_sub]
  have hΦz := h.positive.isSelfAdjoint_map hz
  exact (expect_abs_le ρ ((h.positive.isSelfAdjoint_map hΦz).sub hΦz)).trans (h.defect z)

/-- Kadison gives a nonnegative diagonal for every state. -/
private theorem covariance_diag_nonneg (hp : IsPositiveMap Φ) (hu : Φ 1 = 1) (ω : State E)
    {x : B} (hx : IsSelfAdjoint x) : 0 ≤ covariance Φ ω x x := by
  simp only [covariance, circ_diag, pow_two]
  exact expect_nonneg ω (sub_nonneg.mpr (hp.kadison hu hx))

omit [FiniteDimensional ℂ E] in
/-- Symmetry of the Jordan product passes to the covariance. -/
private theorem covariance_comm (ω : State E) (x y : B) :
    covariance Φ ω x y = covariance Φ ω y x := by
  simp only [covariance, circ, add_comm]

omit [FiniteDimensional ℂ E] in
/-- Real linearity of the covariance along an affine line in its first argument. -/
private theorem covariance_add_smul (ω : State E) (x y z : B) (t : ℝ) :
    covariance Φ ω (x + t • y) z = covariance Φ ω x z + t * covariance Φ ω y z := by
  have expand (u v w : B) : circ (u + t • v) w = circ u w + t • circ v w := by
    simp only [circ, add_mul, mul_add, smul_mul_assoc, Algebra.mul_smul_comm,
      smul_add, smul_comm t (2⁻¹ : ℝ)]
    abel
  simp only [covariance, expand, map_add, Φ.map_smul_of_tower, expect, map_sub, Complex.sub_re,
    PositiveLinearMap.map_smul_of_tower, Complex.add_re, Complex.smul_re, smul_eq_mul]
  ring

/-- Cauchy–Schwarz for the positive semidefinite covariance (n1-weighted-kadison ⟨1⟩2). -/
theorem covariance_cauchy_schwarz (hp : IsPositiveMap Φ) (hu : Φ 1 = 1) (ω : State E)
    {x y : B} (hx : IsSelfAdjoint x) (hy : IsSelfAdjoint y) :
    |covariance Φ ω x y| ≤ Real.sqrt (covariance Φ ω x x) * Real.sqrt (covariance Φ ω y y) := by
  have hquad (t : ℝ) : 0 ≤ covariance Φ ω y y * (t * t) + (2 * covariance Φ ω x y) * t +
      covariance Φ ω x x := by
    have ht : IsSelfAdjoint (t • y) := IsSelfAdjoint.smul (by simp [IsSelfAdjoint]) hy
    have h := covariance_diag_nonneg hp hu ω (hx.add ht)
    rw [covariance_add_smul, covariance_comm ω x, covariance_comm ω y,
      covariance_add_smul, covariance_add_smul, covariance_comm ω y x] at h
    linarith only [h]
  have hd := discrim_le_zero hquad
  unfold discrim at hd
  rw [← Real.sqrt_mul (covariance_diag_nonneg hp hu ω hx), ← Real.sqrt_sq_eq_abs]
  exact Real.sqrt_le_sqrt (by nlinarith only [hd])

/-- Diagonal bound for a range contraction (n1-weighted-kadison ⟨1⟩2). -/
theorem range_variance_le (h : Hypotheses Φ η) (ρ : State E) (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1) :
    covariance Φ (weightedState h ρ) b b ≤ varianceConst * η := by
  let ω := weightedState h ρ
  have hb' : ‖(b : B)‖ ≤ 1 := hb
  have hΦb := (h.positive.norm_map_le_of_isSelfAdjoint h.unital (range_sa b)).trans hb'
  have hdist := projection_sub_le h (b : B) (range_sa b)
  rw [range_fixed h b, spectralConst] at hdist
  have hδ : ‖(b : B) - Φ b‖ ≤ 4 * η :=
    hdist.trans (mul_le_of_le_one_right (mul_nonneg (by norm_num) h.nonneg) hb')
  have hs : ‖(b : B) ^ 2 - (Φ b) ^ 2‖ ≤ 8 * η := by
    have hsplit : (b : B) ^ 2 - (Φ b) ^ 2 =
        (b : B) * (b - Φ b) + (b - Φ b) * Φ b := by
      simp only [pow_two, mul_sub, sub_mul]
      abel
    rw [hsplit]
    calc
      _ ≤ _ := norm_add_le _ _
      _ ≤ ‖(b : B)‖ * ‖(b : B) - Φ b‖ + ‖(b : B) - Φ b‖ * ‖Φ b‖ :=
        add_le_add (norm_mul_le _ _) (norm_mul_le _ _)
      _ ≤ 1 * (4 * η) + (4 * η) * 1 := by
        gcongr
        exact mul_nonneg (by norm_num) h.nonneg
      _ = _ := by ring
  have hinv := weighted_almost_invariant h ρ ((range_sa b).pow 2)
  have hsq : ‖(b : B) ^ 2‖ ≤ 1 := (norm_pow_le' _ (by decide : 0 < 2)).trans (by
    simpa using pow_le_pow_left₀ (norm_nonneg _) hb' 2)
  have hchange := (expect_abs_le ω (((range_sa b).pow 2).sub
    ((h.positive.isSelfAdjoint_map (range_sa b)).pow 2))).trans hs
  rw [expect_sub] at hchange
  change |expect ω (Φ ((b : B) ^ 2)) - expect ω ((b : B) ^ 2)| ≤ _ at hinv
  simp only [covariance, circ_diag, expect_sub, varianceConst]
  change expect ω _ - expect ω _ ≤ 9 * η
  linarith [(le_abs_self _).trans hinv, (le_abs_self _).trans hchange,
    mul_le_mul_of_nonneg_left hsq h.nonneg]

/-- General diagonal bound (n1-weighted-kadison ⟨1⟩2). -/
theorem variance_le (h : Hypotheses Φ η) (ρ : State E) {z : B} (hz : IsSelfAdjoint z) :
    covariance Φ (weightedState h ρ) z z ≤ expect (weightedState h ρ) (z ^ 2) + η * ‖z‖ ^ 2 := by
  let ω := weightedState h ρ
  have hi := weighted_almost_invariant h ρ (hz.pow 2)
  have hp := expect_nonneg ω ((h.positive.isSelfAdjoint_map hz).sq_nonneg)
  simp only [covariance, circ_diag, expect_sub]
  change expect ω _ - expect ω _ ≤ expect ω _ + _
  change |expect ω _ - expect ω _| ≤ _ at hi
  linarith [(le_abs_self _).trans hi, mul_le_mul_of_nonneg_left
    (norm_pow_le' z (by decide : 0 < 2)) h.nonneg]

/-- The diagonal bounds split the mixed covariance into its seminorm and norm terms. -/
private theorem weighted_covariance_le (h : Hypotheses Φ η) (ρ : State E) (b : rangeAlgebra Φ)
    (hb : ‖b‖ ≤ 1) {z : B} (hz : IsSelfAdjoint z) :
    |covariance Φ (weightedState h ρ) b z| ≤
      3 * Real.sqrt η * stateSeminorm (weightedState h ρ) z + 3 * η * ‖z‖ := by
  let ω := weightedState h ρ
  have hbvar : Real.sqrt (covariance Φ ω b b) ≤ 3 * Real.sqrt η := by
    have H := Real.sqrt_le_sqrt (range_variance_le h ρ b hb)
    rw [varianceConst, Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 9)] at H
    rw [show (9 : ℝ) = 3 ^ 2 by norm_num, Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 3)] at H
    exact H
  have hs : stateSeminorm ω z = Real.sqrt (expect ω (z ^ 2)) := by
    rw [stateSeminorm, hz.star_eq, pow_two]
  have hzvar : Real.sqrt (covariance Φ ω z z) ≤ stateSeminorm ω z + Real.sqrt η * ‖z‖ := by
    rw [hs]
    apply Real.sqrt_le_iff.mpr
    refine ⟨by positivity, (variance_le h ρ hz).trans ?_⟩
    change expect ω (z ^ 2) + η * ‖z‖ ^ 2 ≤ _
    rw [add_sq, mul_pow, Real.sq_sqrt h.nonneg, Real.sq_sqrt (expect_nonneg ω hz.sq_nonneg)]
    linarith [mul_nonneg (mul_nonneg (by positivity : 0 ≤ 2 * Real.sqrt (expect ω (z ^ 2)))
      (Real.sqrt_nonneg η)) (norm_nonneg z)]
  calc
    _ ≤ _ := covariance_cauchy_schwarz h.positive h.unital ω (range_sa b) hz
    _ ≤ (3 * Real.sqrt η) * (stateSeminorm ω z + Real.sqrt η * ‖z‖) :=
      mul_le_mul hbvar hzvar (Real.sqrt_nonneg _) (by positivity)
    _ = _ := by
      change _ = 3 * Real.sqrt η * stateSeminorm ω z + _
      linear_combination 3 * ‖z‖ * Real.sq_sqrt h.nonneg

/-- Mixed estimate with the norm of Φz (n1-weighted-kadison QED). -/
theorem weighted_kadison (h : Hypotheses Φ η) (ρ : State E) (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1)
    {z : B} (hz : IsSelfAdjoint z) :
    |expect (weightedState h ρ) (circ (b : B) z)| ≤
      ‖Φ z‖ + weightedConst * Real.sqrt η * stateSeminorm (weightedState h ρ) z +
        spectralConst * η * ‖z‖ := by
  let ω := weightedState h ρ
  have hb' : ‖(b : B)‖ ≤ 1 := hb
  have hΦb := (h.positive.norm_map_le_of_isSelfAdjoint h.unital (range_sa b)).trans hb'
  have hc := (circ_norm_le (b : B) z).trans (mul_le_of_le_one_left (norm_nonneg _) hb')
  have hi := (weighted_almost_invariant h ρ (circ_sa (range_sa b) hz)).trans
    (mul_le_mul_of_nonneg_left hc h.nonneg)
  have hm := (expect_abs_le ω (circ_sa (h.positive.isSelfAdjoint_map (range_sa b))
    (h.positive.isSelfAdjoint_map hz))).trans ((circ_norm_le _ _).trans
      (mul_le_of_le_one_left (norm_nonneg _) hΦb))
  have hd := weighted_covariance_le h ρ b hb hz
  simp only [covariance, expect_sub] at hd
  change |expect ω _ - expect ω _| ≤ _ at hi hd
  change |expect ω _| ≤ ‖Φ z‖ + 3 * Real.sqrt η * stateSeminorm ω z + 4 * η * ‖z‖
  rw [abs_le] at hi hm hd ⊢
  constructor <;> linarith

/-- Mixed estimate with the norm of Pz (n1-weighted-kadison QED). -/
theorem weighted_kadison_projection (h : Hypotheses Φ η) (ρ : State E) (b : rangeAlgebra Φ)
    (hb : ‖b‖ ≤ 1)
    {z : B} (hz : IsSelfAdjoint z) :
    |expect (weightedState h ρ) (circ (b : B) z)| ≤
      ‖spectralIdempotent Φ z‖ + weightedConst * Real.sqrt η * stateSeminorm (weightedState h ρ) z +
        weightedProjectionConst * η * ‖z‖ := by
  have hdist := projection_sub_le h z hz
  have hnorm := norm_le_norm_add_norm_sub (spectralIdempotent Φ z) (Φ z)
  have hw := weighted_kadison h ρ b hb hz
  unfold spectralConst at hdist hw
  unfold weightedProjectionConst
  linarith

end AlmostIdempotent.N1
