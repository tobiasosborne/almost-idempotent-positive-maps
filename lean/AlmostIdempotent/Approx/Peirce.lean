/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Spectral
public import AlmostIdempotent.Approx.EffectiveConstants
public import AlmostIdempotent.Approx.Peirce.Localization
public import Mathlib.Tactic.Module

/-!
# Estimates at a single approximate idempotent (t2-peirce 1–3)

## Implementation notes

The odd part of the Jordan polynomial at the two translates of a unit vector isolates
its linear coefficient. The estimates for the resulting cubic pass to the continuous
endomorphism algebra for binomial rounding.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e p : A} {ε δ : ℝ}

/-- Hypotheses for the three-cluster calculation (t2-peirce 1). -/
structure PeirceInput (m : Product A) (e p : A) (ε δ : ℝ) : Prop where
  /-- Ambient defect. -/
  algebra : IsNormApproxJB ε m e
  /-- Exact ambient unit. -/
  unit : UnitAction m e
  /-- Size of the element. -/
  norm_le : ‖p‖ ≤ 2
  /-- Absolute idempotence defect. -/
  residual : ‖m p p - p‖ ≤ δ
  /-- Common spectral radius test. -/
  small : ε + δ ≤ peirceRadius

omit [FiniteDimensional ℝ A] in
/-- The two defect parameters are nonnegative by the norm axioms. -/
theorem PeirceInput.defects_nonneg (H : PeirceInput m e p ε δ) : 0 ≤ ε ∧ 0 ≤ δ :=
  ⟨(abs_nonneg _).trans H.algebra.norm_unit, (norm_nonneg _).trans H.residual⟩

omit [FiniteDimensional ℝ A] in
/-- A coarse bilinear estimate for working with perturbation terms. -/
theorem PeirceInput.mul_bound (H : PeirceInput m e p ε δ) (x y : A) :
    ‖m x y‖ ≤ 2 * ‖x‖ * ‖y‖ := by
  apply (H.algebra.norm_mul_le x y).trans
  gcongr
  have hs := H.small
  norm_num [peirceRadius] at hs
  linarith [H.defects_nonneg.2]

/-- The commutator of two multiplication operators, evaluated on a vector. -/
def multComm (m : Product A) (a b y : A) : A := m a (m b y) - m b (m a y)

omit [FiniteDimensional ℝ A] in
/-- Crude bound for a multiplier commutator. -/
private theorem multComm_le (H : PeirceInput m e p ε δ) (a b y : A) :
    ‖multComm m a b y‖ ≤ 8 * ‖a‖ * ‖b‖ * ‖y‖ := by
  calc
    _ ≤ ‖m a (m b y)‖ + ‖m b (m a y)‖ := norm_sub_le _ _
    _ ≤ 2 * ‖a‖ * (2 * ‖b‖ * ‖y‖) + 2 * ‖b‖ * (2 * ‖a‖ * ‖y‖) := by
      grw [H.mul_bound a, H.mul_bound b, H.mul_bound b, H.mul_bound a]
    _ = _ := by ring

/-- The odd linear term in the Jordan polynomial, with the idempotence error removed. -/
def peirceLinearTerm (m : Product A) (p x y : A) : A :=
  multComm m x p y + (2 : ℝ) • multComm m p (m p x) y

omit [FiniteDimensional ℝ A] in
/-- Polarization estimate used both for the cubic and for products in the one-space. -/
theorem peirceLinearTerm_le (H : PeirceInput m e p ε δ) (x y : A) :
    ‖peirceLinearTerm m p x y‖ ≤ (28 * ε + 8 * δ) * ‖x‖ * ‖y‖ := by
  let J (v : A) := multComm m v (m v v) y
  have hj (v : A) : ‖J v‖ ≤ ε * ‖v‖ ^ 3 * ‖y‖ := by
    simpa only [J, multComm, H.algebra.comm (m (m v v) y) v, H.algebra.comm y v]
      using H.algebra.jordan v y
  have hunit (v : A) (hv : ‖v‖ = 1) :
      ‖peirceLinearTerm m p v y‖ ≤ (28 * ε + 8 * δ) * ‖y‖ := by
    have hpol : peirceLinearTerm m p v y =
        (2⁻¹ : ℝ) • (J (p + v) - J (p - v)) - J v - multComm m v (m p p - p) y := by
      simp only [peirceLinearTerm, multComm, J, map_add, map_sub, LinearMap.add_apply,
        LinearMap.sub_apply, H.algebra.comm v p]
      module
    have hball (z : A) (hz : ‖z‖ ≤ 3) : ‖J z‖ ≤ ε * 3 ^ 3 * ‖y‖ := by
      apply (hj z).trans
      have := H.defects_nonneg.1
      gcongr
    have ha := hball (p + v) ((norm_add_le _ _).trans (by linarith [H.norm_le]))
    have hb := hball (p - v) ((norm_sub_le _ _).trans (by linarith [H.norm_le]))
    have hc := hj v
    have hr := multComm_le H v (m p p - p) y
    rw [hv] at hc hr
    rw [hpol]
    calc
      _ ≤ ‖(2⁻¹ : ℝ) • (J (p + v) - J (p - v)) - J v‖ + ‖multComm m v (m p p - p) y‖ :=
        norm_sub_le _ _
      _ ≤ (2⁻¹ : ℝ) * (‖J (p + v)‖ + ‖J (p - v)‖) + ‖J v‖ + (8 * 1 * δ * ‖y‖) := by
        grw [norm_sub_le, norm_smul, Real.norm_of_nonneg (by norm_num : 0 ≤ (2⁻¹ : ℝ)),
          norm_sub_le, hr, H.residual]
      _ ≤ _ := by linarith
  by_cases hx : x = 0
  · simp [hx, peirceLinearTerm, multComm]
  let v := ‖x‖⁻¹ • x
  have hv : ‖v‖ = 1 := norm_smul_inv_norm hx
  have hxv : ‖x‖ • v = x := smul_inv_smul₀ (norm_ne_zero_iff.mpr hx) x
  have hid : peirceLinearTerm m p (‖x‖ • v) y = ‖x‖ • peirceLinearTerm m p v y := by
    simp only [peirceLinearTerm, multComm, map_smul, LinearMap.smul_apply, smul_sub, smul_add]
    module
  rw [← hxv, hid, hxv, norm_smul, Real.norm_of_nonneg (norm_nonneg x)]
  grw [hunit v hv]
  exact le_of_eq (by ring)

-- Preserve the finite-dimensional hypothesis in the fixed interface.
set_option linter.unusedSectionVars false in
/-- Linearization at the approximate idempotent (t2-peirce 1). -/
theorem peircePolynomial (H : PeirceInput m e p ε δ) (x : A) :
    ‖(2 • (m p) ^ 3 - 3 • (m p) ^ 2 + m p) x‖ ≤ peirceCubic * (ε + δ) * ‖x‖ := by
  let r := m p p - p
  let w := m p x
  have hid : (2 • (m p) ^ 3 - 3 • (m p) ^ 2 + m p) x =
      peirceLinearTerm m p x p - m r x + (2 : ℝ) • m r w := by
    simp only [peirceLinearTerm, multComm, r, w, map_sub, LinearMap.sub_apply,
      LinearMap.add_apply, LinearMap.smul_apply, pow_succ, pow_zero, mul_apply_eq_comp,
      H.algebra.comm x p, H.algebra.comm (m p x) p, H.algebra.comm (m p p) x,
      H.algebra.comm (m p p) (m p x)]
    module
  have hr : ‖r‖ ≤ δ := H.residual
  obtain ⟨hε₀, hδ₀⟩ := H.defects_nonneg
  have hw : ‖w‖ ≤ 4 * ‖x‖ := by
    apply (H.mul_bound p x).trans
    grw [H.norm_le]
    exact le_of_eq (by ring)
  rw [hid]
  calc
    _ ≤ (‖peirceLinearTerm m p x p‖ + ‖m r x‖) + 2 * ‖m r w‖ := by
      grw [norm_add_le, norm_sub_le, norm_smul]
      norm_num
    _ ≤ ((28 * ε + 8 * δ) * ‖x‖ * 2 + 2 * δ * ‖x‖) + 2 * (2 * δ * (4 * ‖x‖)) := by
      grw [peirceLinearTerm_le H, H.norm_le, H.mul_bound r x, H.mul_bound r w, hr, hw]
    _ ≤ _ := by unfold peirceCubic; nlinarith [mul_nonneg hδ₀ (norm_nonneg x)]

omit [FiniteDimensional ℝ A] in
/-- The lower square bound forces the element norm close to one from above. -/
theorem PeirceInput.element_norm (H : PeirceInput m e p ε δ) :
    ‖p‖ ≤ 1 + 4 * (ε + δ) := by
  obtain ⟨hε₀, hδ₀⟩ := H.defects_nonneg
  have hp := H.norm_le
  have hpp := H.algebra.norm_sq_ge p
  have hsq := norm_sub_le (m p p - p) (-p)
  simp only [sub_neg_eq_add, sub_add_cancel, norm_neg] at hsq
  by_cases h : ‖p‖ ≤ 1
  · linarith
  have hε := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (norm_nonneg p) hp 2) hε₀
  nlinarith [H.residual, sq_nonneg (‖p‖ - 1)]

/-- The multiplier of an approximate idempotent has norm at most 1.1. -/
theorem PeirceInput.multiplier_norm (H : PeirceInput m e p ε δ) :
    ‖(m p).toContinuousLinearMap‖ ≤ 11 / 10 := by
  obtain ⟨hε₀, hδ₀⟩ := H.defects_nonneg
  have hs := H.small
  norm_num [peirceRadius] at hs
  have hn := H.element_norm
  apply ContinuousLinearMap.opNorm_le_bound _ (by norm_num)
  intro x
  apply (H.algebra.norm_mul_le p x).trans
  gcongr
  calc
    _ ≤ (1 + 1 / 100 : ℝ) * (1 + 1 / 100) := by gcongr <;> linarith
    _ ≤ _ := by norm_num

local notation "D" => A →L[ℝ] A

/-- The continuous endomorphism satisfies the same cubic estimate. -/
private theorem cubic_norm (H : PeirceInput m e p ε δ) :
    let T := (m p).toContinuousLinearMap
    ‖2 • T ^ 3 - 3 • T ^ 2 + T‖ ≤ 56 * (ε + δ) := by
  obtain ⟨hε, hδ⟩ := H.defects_nonneg
  exact ContinuousLinearMap.opNorm_le_bound _ (by positivity) (peircePolynomial H)

/-- Binomial summability for rounding the one-cluster Lagrange polynomial (t2-peirce 2).
The spectral projection is computed by the same series as the mixed projection. -/
theorem oneClusterSummable (H : PeirceInput m e p ε δ) :
    let T := LinearMap.toContinuousLinearMap (m p)
    let F := 2 • T ^ 2 - T
    Summable (fun k : ℕ ↦ (Nat.choose (2 * k) k : ℝ) • (F - F ^ 2) ^ k) := by
  dsimp only
  apply (realBinomialSummable ?_).of_norm
  have h := lagrange_defect _ _ (H.multiplier_norm.trans (by norm_num)) (cubic_norm H)
  dsimp only at h
  have hs := H.small
  norm_num [peirceRadius] at hs
  linarith

/-- Complementarity and localization of the three spectral ranges (t2-peirce 2). -/
theorem peirceResolution (H : PeirceInput m e p ε δ) :
    let T := m p
    let P : Fin 3 → Module.End ℝ A := ![zeroCluster T, halfCluster T, oneCluster T]
    (∑ i, P i) = 1 ∧ ∀ i, Commute (P i) T ∧ (∀ j, P i * P j = if i = j then P i else 0) ∧
      ∀ x, ‖P i x‖ ≤ projectionBound * ‖x‖ ∧
        ‖T (P i x) - ((i.val : ℝ) / 2) • P i x‖ ≤ clusterResidual * (ε + δ) * ‖x‖ := by
  let T := (m p).toContinuousLinearMap
  let S := 1 - T
  let R := rounded (2 • S ^ 2 - S)
  let Q := rounded (2 • T ^ 2 - T)
  let P : Fin 3 → D := ![R, 1 - R - Q, Q]
  have hs : ε + δ ≤ 1 / 10 ^ 14 := by simpa [peirceRadius] using H.small
  obtain ⟨hsum, hlaws⟩ := continuousResolution T (ε + δ) hs H.multiplier_norm (cubic_norm H)
  let L : Fin 3 → Module.End ℝ A := ![zeroCluster (m p), halfCluster (m p), oneCluster (m p)]
  have he (i : Fin 3) : L i = (P i).toLinearMap := by fin_cases i <;> rfl
  change (∑ i, L i) = 1 ∧ _
  refine ⟨?_, ?_⟩
  · change (∑ i, P i) = 1 at hsum
    rw [Fin.sum_univ_three] at hsum ⊢
    rw [he, he, he]
    ext x
    exact congrArg (fun U : D ↦ U x) hsum
  intro i
  obtain ⟨hc, hm, hn, hr⟩ := hlaws i
  change Commute (L i) (m p) ∧ (∀ j, L i * L j = if i = j then L i else 0) ∧ _
  refine ⟨?_, ?_, ?_⟩
  · rw [he]
    exact congrArg ContinuousLinearMap.toLinearMap hc.eq
  · intro j
    have hij : P i * P j = if i = j then P i else 0 := hm j
    rw [he, he]
    split_ifs at hij ⊢ with h
    · ext x
      exact congrArg (fun U : D ↦ U x) hij
    · ext x
      exact congrArg (fun U : D ↦ U x) hij
  · intro x
    change ‖L i x‖ ≤ _ ∧ ‖m p (L i x) - ((i.val : ℝ) / 2) • L i x‖ ≤ _
    rw [he]
    exact ⟨((P i).le_opNorm x).trans (mul_le_mul_of_nonneg_right hn (norm_nonneg _)),
      ((T * P i - ((i.val : ℝ) / 2) • P i).le_opNorm x).trans
        (mul_le_mul_of_nonneg_right hr (norm_nonneg _))⟩

end AlmostIdempotent.N2
