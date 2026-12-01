/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.Convex.Integral
public import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.MeasureTheory.Function.LocallyIntegrable

/-!
# Barycentres of compactly parametrized families

## Implementation notes

The integral of a continuous map from a compact probability space defines a point
of its closed convex hull. Every continuous linear observable evaluates there by integration.
-/

@[expose] public section

open MeasureTheory Set

namespace Continuous

/-- A compactly parametrized family has a barycentre in the closed convex hull of its
range, with the expected evaluation under every continuous linear observable. -/
theorem exists_barycentre {X E F : Type*} [TopologicalSpace X] [CompactSpace X]
    [MeasurableSpace X] [BorelSpace X] [NormedAddCommGroup E] [NormedSpace ℝ E]
    [CompleteSpace E] [NormedAddCommGroup F] [NormedSpace ℝ F] [CompleteSpace F] (μ : Measure X)
    [IsProbabilityMeasure μ] {f : X → E} (hf : Continuous f) :
    ∃ c ∈ closedConvexHull ℝ (range f), ∀ L : E →L[ℝ] F, L c = ∫ x, L (f x) ∂μ := by
  have hi : Integrable f μ :=
    hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  refine ⟨∫ x, f x ∂μ, convex_closedConvexHull.integral_mem isClosed_closedConvexHull
    (Filter.Eventually.of_forall fun x ↦ subset_closedConvexHull ⟨x, rfl⟩) hi, ?_⟩
  exact fun L ↦ (L.integral_comp_comm hi).symm

end Continuous
