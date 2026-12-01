/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.EffectiveConstants
import Mathlib.Tactic.NormNum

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
  sorry

/-- Auxiliary spectral, polar and norm-test inequalities (t2-effective 8). -/
theorem auxiliaryTests {ε : ℝ} (h₀ : 0 ≤ ε) (hε : ε ≤ n2Threshold) :
    let h := workingDefect ε
    let u := tensorError h
    t h ≤ budgetScale * tau / (certM + 1) ∧
      4 * roundResidual * t h < 1 / 2 ∧ polarSmall * u + u < 1 / 2 ∧
      assocTest * triangle h < 1 ∧ 1 - t h - compressionRankError * grid h > 0 ∧
      columnFactor * grid h + t h < columnRadius ∧
      tau ≤ min coordinateRadius bijectiveRadius / 2 := by
  sorry

/-- Tests at the final transfer (t2-assembly 3; t2-effective 8). -/
theorem finalTests {ε : ℝ} (h₀ : 0 ≤ ε) (hε : ε ≤ n2Threshold) :
    ε ≤ unitRadius ∧ 0 ≤ workingDefect ε ∧
      0 ≤ 2 * (resetConstB * (workingDefect ε) + ε) ∧
      2 * (resetConstB * (workingDefect ε) + ε) ≤ bijectiveRadius := by
  obtain ⟨ha, _, _, _, _, _, _, _, _, _, _, _, hb, hc⟩ := thresholdTests h₀ hε
  exact ⟨ha, mul_nonneg (by norm_num [workFactor]) h₀, hb, hc⟩

end AlmostIdempotent.N2
