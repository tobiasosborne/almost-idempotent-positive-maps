/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.EffectiveConstants
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# Closed interval threshold arithmetic (t2-effective 8)

Use the exact integer table cost in the rational comparisons.
-/

@[expose] public section

namespace AlmostIdempotent.N2

-- The coordinate reset radius is an inverse power with exponent 320.
set_option exponentiation.threshold 321 in
/-- Simultaneous values of the effective reset coefficient and the two reset radii
(t2-effective preamble; t2-reset-bijective 8–10). -/
theorem resetParameters :
    resetBound = coordinateBound ∧ resetConstB = 4096 * sumK ∧
    bijectiveRadius = (10 : ℝ) ^ (-18 : ℤ) ∧ tau = 5 * (10 : ℝ) ^ (-321 : ℤ) := by
  norm_num [resetBound, coordinateBound, resetConstB, sumK, bijectiveRadius, tau, splitRadius,
    coordinateRadius, min_def, max_def]

/-- Explicit rational budget before rounding the headline threshold (t2-effective 8). -/
noncomputable def epsilonBudget :=
  budgetScale * tau / (workFactor * resetBound * cornerD * (certM + 1))

-- Evaluate the fixed headline power in the kernel-checked rational comparison.
set_option exponentiation.threshold 1105 in
/-- The two adjacent powers of ten straddle the exact rational budget (t2-effective 8). -/
theorem budgetInterval : n2Threshold < epsilonBudget ∧ epsilonBudget < 10 * n2Threshold := by
  norm_num [epsilonBudget, budgetScale, tau, splitRadius, coordinateRadius, bijectiveRadius,
    sumK, workFactor, resetBound, coordinateBound, resetConstB, cornerD, cornerFactor, modFactor,
    certM, tableCost, n2Threshold, min_def, max_def]

-- The endpoint tests use the published decimal power 1105.
set_option exponentiation.threshold 1105 in
/-- The diagonal, recognition, extension and reset bounds at the right endpoint. -/
private theorem thresholdAtEndpoint :
    let ε := n2Threshold
    let h := workingDefect ε
    ε ≤ unitRadius ∧ resetBound * h ≤ splitRadius ∧ h + 8 * resetBound * h ≤ 1 ∧
      modFactor * h ≤ peirceRadius ∧ cornerD * h ≤ peirceRadius ∧
      twoVertexDefect * grid h ≤ peirceRadius ∧
      refineTest * grid h < tau ∧ mergeTest * grid h < tau ∧ spinTest * grid h < tau ∧
      triangleTest * triangle h < tau ∧ t h < tau ∧
      columnTest * (columnFactor * grid h + t h) < tau ∧
      2 * (resetConstB * h + ε) ≤ bijectiveRadius := by
  norm_num [workingDefect, grid, t, triangle, tensorError, edgeError, unitRadius, workFactor,
    resetBound, coordinateBound, resetConstB, splitRadius, modFactor, cornerD, cornerFactor,
    peirceRadius, twoVertexDefect, gridFactor, edgeFactor, tensorFactor, polarFactor, refineTest,
    mergeTest, spinTest, triangleTest, tau, coordinateRadius, bijectiveRadius, sumK, columnTest,
    columnFactor, certM, tableCost, n2Threshold, min_def, max_def]

/-- The arithmetic scales in the threshold tests are nonnegative. -/
private theorem resetBound_pos : 0 < resetBound :=
  lt_of_lt_of_le zero_lt_one (le_max_left _ _)

/-- Discharge monotonicity side conditions for the linear scales. -/
local macro "threshold_mono" : tactic =>
  `(tactic|
    (simp only [workingDefect, t, grid, triangle, tensorError, edgeError] at *
     gcongr <;> first | assumption | (simp only [workFactor, modFactor, cornerD, cornerFactor,
       twoVertexDefect, gridFactor, edgeFactor, tensorFactor, polarFactor, refineTest, mergeTest,
       spinTest, triangleTest, roundResidual, polarSmall, assocTest, compressionRankError,
       columnTest, columnFactor, certM, tableCost, resetConstB]; positivity)))

/-- Simultaneous tests for diagonal refinement, recognition, extension and both resets
(t2-effective 8). -/
theorem thresholdTests {ε : ℝ} (h₀ : 0 ≤ ε) (hε : ε ≤ n2Threshold) :
    let h := workingDefect ε
    ε ≤ unitRadius ∧ resetBound * h ≤ splitRadius ∧ h + 8 * resetBound * h ≤ 1 ∧
      modFactor * h ≤ peirceRadius ∧ cornerD * h ≤ peirceRadius ∧
      twoVertexDefect * grid h ≤ peirceRadius ∧
      refineTest * grid h < tau ∧ mergeTest * grid h < tau ∧ spinTest * grid h < tau ∧
      triangleTest * triangle h < tau ∧ t h < tau ∧
      columnTest * (columnFactor * grid h + t h) < tau ∧
      0 ≤ 2 * (resetConstB * h + ε) ∧ 2 * (resetConstB * h + ε) ≤ bijectiveRadius := by
  obtain ⟨h₁, h₂, h₃, h₄, h₅, h₆, h₇, h₈, h₉, h₁₀, h₁₁, h₁₂, h₁₃⟩ :=
    thresholdAtEndpoint
  dsimp only at h₁ h₂ h₃ h₄ h₅ h₆ h₇ h₈ h₉ h₁₀ h₁₁ h₁₂ h₁₃ ⊢
  have hR := resetBound_pos
  refine ⟨hε.trans h₁, le_trans ?_ h₂, le_trans ?_ h₃, le_trans ?_ h₄, le_trans ?_ h₅,
    le_trans ?_ h₆, lt_of_le_of_lt ?_ h₇, lt_of_le_of_lt ?_ h₈, lt_of_le_of_lt ?_ h₉,
    lt_of_le_of_lt ?_ h₁₀, lt_of_le_of_lt ?_ h₁₁, lt_of_le_of_lt ?_ h₁₂, ?_,
    le_trans ?_ h₁₃⟩
  all_goals
    first | threshold_mono |
      (simp only [workingDefect, workFactor, resetConstB]; positivity)

-- Evaluate the remaining tests at the same endpoint.
set_option exponentiation.threshold 1105 in
/-- The remaining monotone expressions at the right endpoint. -/
private theorem auxiliaryAtEndpoint :
    let h := workingDefect n2Threshold
    let u := tensorError h
    4 * roundResidual * t h < 1 / 2 ∧ polarSmall * u + u < 1 / 2 ∧
      assocTest * triangle h < 1 ∧ t h + compressionRankError * grid h < 1 ∧
      columnFactor * grid h + t h < columnRadius ∧
      tau ≤ min coordinateRadius bijectiveRadius / 2 := by
  norm_num [workingDefect, grid, t, triangle, tensorError, edgeError, workFactor, resetBound,
    coordinateBound, resetConstB, splitRadius, modFactor, cornerD, cornerFactor, gridFactor,
    edgeFactor, tensorFactor, polarFactor, tau, coordinateRadius, bijectiveRadius, sumK,
    columnFactor, certM, tableCost, n2Threshold, min_def, max_def, roundResidual, polarSmall,
    assocTest, compressionRankError, columnRadius]

/-- Auxiliary spectral, polar and norm-test inequalities (t2-effective 8). -/
theorem auxiliaryTests {ε : ℝ} (h₀ : 0 ≤ ε) (hε : ε ≤ n2Threshold) :
    let h := workingDefect ε
    let u := tensorError h
    t h ≤ budgetScale * tau / (certM + 1) ∧
      4 * roundResidual * t h < 1 / 2 ∧ polarSmall * u + u < 1 / 2 ∧
      assocTest * triangle h < 1 ∧ 1 - t h - compressionRankError * grid h > 0 ∧
      columnFactor * grid h + t h < columnRadius ∧
      tau ≤ min coordinateRadius bijectiveRadius / 2 := by
  obtain ⟨ha, hb, hc, hd, he, hf⟩ := auxiliaryAtEndpoint
  dsimp only at ha hb hc hd he ⊢
  have hR := resetBound_pos
  have hr : 0 < workFactor * resetBound * cornerD := by
    unfold workFactor cornerD cornerFactor modFactor
    positivity
  have hb₀ : t (workingDefect ε) ≤ budgetScale * tau / (certM + 1) := by
    have hBudget := budgetInterval.1.le
    unfold epsilonBudget at hBudget
    rw [div_mul_eq_div_div_swap] at hBudget
    have hm := (le_div_iff₀ hr).mp hBudget
    calc
      _ = ε * (workFactor * resetBound * cornerD) := by unfold t workingDefect; ring
      _ ≤ _ := (mul_le_mul hε le_rfl hr.le (h₀.trans hε)).trans hm
  have hd' : t (workingDefect ε) + compressionRankError * grid (workingDefect ε) < 1 := by
    refine lt_of_le_of_lt ?_ hd
    threshold_mono
  refine ⟨hb₀, lt_of_le_of_lt ?_ ha, lt_of_le_of_lt ?_ hb, lt_of_le_of_lt ?_ hc,
    sub_pos.mpr (lt_sub_iff_add_lt.mpr (by simpa only [add_comm] using hd')),
    lt_of_le_of_lt ?_ he, hf⟩
  all_goals threshold_mono

/-- Tests at the final transfer (t2-assembly 3; t2-effective 8). -/
theorem finalTests {ε : ℝ} (h₀ : 0 ≤ ε) (hε : ε ≤ n2Threshold) :
    ε ≤ unitRadius ∧ 0 ≤ workingDefect ε ∧
      0 ≤ 2 * (resetConstB * (workingDefect ε) + ε) ∧
      2 * (resetConstB * (workingDefect ε) + ε) ≤ bijectiveRadius := by
  obtain ⟨ha, _, _, _, _, _, _, _, _, _, _, _, hb, hc⟩ := thresholdTests h₀ hε
  exact ⟨ha, mul_nonneg (by norm_num [workFactor]) h₀, hb, hc⟩

end AlmostIdempotent.N2
