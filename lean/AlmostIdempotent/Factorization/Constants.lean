/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Defs
public import Mathlib.Tactic.NormNum

/-!
# Effective thresholds and repair constants

## Implementation notes
The spectral bound is kept separate from the arithmetic bounds on the rounded interval.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

/-- K in the three-letter sandwich estimate (2). -/
def sandwichConst : ℝ := 10 ^ 65

/-- The linear supplied-model coefficient, ⟨1⟩9. -/
def repairConst : ℝ := 30000 * sandwichConst

/-- Uniform unital decoder error coefficient in `t3-linear-general` ⟨1⟩9. -/
def normalizedDecodeConst : ℝ := 400 * sandwichConst

/-- Uniform unital encoder error coefficient in `t3-linear-general` ⟨1⟩9. -/
def normalizedEncodeConst : ℝ := 4000 * sandwichConst

/-- Uniform assembled encoder error coefficient in `t3-linear-general` ⟨1⟩9. -/
def sumEncodeConst : ℝ := 1000 * sandwichConst

/-- Uniform local decoder error coefficient in `t3-linear-general` ⟨1⟩9. -/
def blockDecodeConst : ℝ := 100 * sandwichConst

/-- Uniform local encoder error coefficient in `t3-linear-general` ⟨1⟩9. -/
def blockEncodeConst : ℝ := 200 * sandwichConst

/-- Glennie transfer tolerance γ, `t3-albert-effective` (A1). -/
noncomputable def albertGamma : ℝ := (10 : ℝ) ^ (-35 : ℤ)

/-- η₁ for effective exclusion. -/
noncomputable def albertEta : ℝ := (10 : ℝ) ^ (-70 : ℤ)

/-- δ₁ for effective exclusion in either direction. -/
noncomputable def albertDelta : ℝ := albertGamma / 8

/-- Positive-parameter transfer interval, ⟨1⟩3. -/
noncomputable def transferThreshold : ℝ := (10 : ℝ) ^ (-12 : ℤ)

/-- Unit normalization interval, ⟨1⟩9. -/
noncomputable def normalizeThreshold : ℝ := (2000 * sandwichConst)⁻¹

/-- Coefficient converting η to s on the N2 model. -/
def rangeConst : ℝ := 5 + n1Const * resetConstB

/-- Numerical value of the linear repair coefficient, `t3-linear-general` QED. -/
theorem repairConst_eq : repairConst = 3 * 10 ^ 69 := by norm_num [repairConst, sandwichConst]

set_option exponentiation.threshold 1200 in
/-- Arithmetic margins for the calls to N1, N2, exclusion and normalization. -/
theorem effectiveMargins : n3Threshold ≤ n1Threshold ∧
    n1Const * n3Threshold ≤ n2Threshold ∧ n3Threshold ≤ albertEta ∧
    resetConstB * (n1Const * n3Threshold) ≤ albertDelta ∧
    rangeConst * n3Threshold ≤ normalizeThreshold ∧ normalizeThreshold ≤ transferThreshold ∧
    repairConst * rangeConst = n3Const := by
  norm_num [n3Threshold, n1Threshold, n1Const, n2Threshold, albertEta, albertDelta,
    albertGamma, resetConstB, rangeConst, normalizeThreshold, sandwichConst, transferThreshold,
    repairConst, n3Const]

end AlmostIdempotent.Factorization
