/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Ambient.Defs
public import AlmostIdempotent.ForMathlib.Analysis.InnerProductSpace.TraceDual
public import Mathlib.Analysis.SpecialFunctions.ContinuousFunctionalCalculus.Rpow.Basic

/-!
# The Powers–Størmer square-root inequality

## Implementation notes

The trace norm of a hermitian difference is expressed by duality against hermitian tests.
-/

@[expose] public section

namespace AlmostIdempotent.Inputs

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

/-- Powers and Størmer, *Free states of the canonical anticommutation relations* (1970),
Lemma 4.1, with the trace-norm upper bound given in dual form. -/
theorem powersStormer_sqrt_sub (a b : E →L[ℂ] E) (ha : 0 ≤ a) (hb : 0 ≤ b) {c : ℝ} (hc₀ : 0 ≤ c)
    (hc : ∀ X : selfAdjoint (E →L[ℂ] E),
      |ContinuousLinearMap.reTraceLinear ((a - b) * X.val)| ≤ c * ‖X‖) :
    let z := CFC.sqrt a - CFC.sqrt b
    ContinuousLinearMap.reTraceLinear (star z * z) ≤ c := by
  sorry

end AlmostIdempotent.Inputs
