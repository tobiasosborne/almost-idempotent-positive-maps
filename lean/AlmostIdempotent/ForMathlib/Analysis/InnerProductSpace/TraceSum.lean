/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Analysis.InnerProductSpace.TraceDual

/-!
# The real trace as a sum over an orthonormal basis

## Implementation notes

This is `LinearMap.trace_eq_sum_inner` composed with the real part.
-/

@[expose] public section

namespace ContinuousLinearMap

open scoped InnerProductSpace

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]

/-- The real trace is the sum of the real diagonal matrix entries in any orthonormal basis. -/
theorem reTraceLinear_eq_sum_inner {ι : Type*} [Fintype ι] (T : E →L[ℂ] E)
    (b : OrthonormalBasis ι ℂ E) :
    reTraceLinear T = ∑ i, RCLike.re ⟪b i, T (b i)⟫_ℂ := by
  change (LinearMap.trace ℂ E T.toLinearMap).re = _
  rw [LinearMap.trace_eq_sum_inner _ b, Complex.re_sum]
  rfl

end ContinuousLinearMap
