/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.InnerProductSpace.Basic
public import Mathlib.Analysis.Normed.Module.FiniteDimension
public import Mathlib.Topology.MetricSpace.Pseudo.Defs

/-!
# Even tangent fields on spheres vanish

A continuous tangent field `F` on the unit sphere of a nonzero finite-dimensional real inner
product space which is *even* (`F (-v) = F v`) has a zero. This is the topological input of
node `t2-idempotent`, step ⟨2⟩2 (there proved by mod-two degree and the cross-polytope chain;
any route is acceptable here, e.g. a combinatorial Tucker / Borsuk–Ulam-type argument).

## Interface status
Statement fixed by the orchestrator; proof is a literature-input obligation (`lean/STATUS.md`).
-/

@[expose] public section

namespace AlmostIdempotent.Inputs

/-- **Even tangent fields vanish.** -/
theorem exists_eq_zero_of_even_tangent {V : Type*} [NormedAddCommGroup V]
    [InnerProductSpace ℝ V] [FiniteDimensional ℝ V] (hV : 0 < Module.finrank ℝ V)
    (F : V → V) (hF : ContinuousOn F (Metric.sphere 0 1))
    (heven : ∀ v ∈ Metric.sphere (0 : V) 1, F (-v) = F v)
    (htan : ∀ v ∈ Metric.sphere (0 : V) 1, inner ℝ (F v) v = 0) :
    ∃ v ∈ Metric.sphere (0 : V) 1, F v = 0 := by
  sorry

end AlmostIdempotent.Inputs
