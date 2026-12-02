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
# Convexity of Wigner–Yanase skew information

## Implementation notes

Use the homogeneous two-summand form of convexity, without normalizing the densities.
-/

@[expose] public section

namespace AlmostIdempotent.Inputs

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

/-- Lieb, *Convex trace functions and the Wigner–Yanase–Dyson conjecture* (1973),
Theorem 1 with exponents one half, in its skew-information formulation. -/
theorem lieb_skewInformation_add (a b k : E →L[ℂ] E) (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hk : IsSelfAdjoint k) :
    let comm := fun r : E →L[ℂ] E ↦ CFC.sqrt r * k - k * CFC.sqrt r
    let q := fun x : E →L[ℂ] E ↦ ContinuousLinearMap.reTraceLinear (star x * x)
    q (comm (a + b)) ≤ q (comm a) + q (comm b) := by
  sorry

end AlmostIdempotent.Inputs
