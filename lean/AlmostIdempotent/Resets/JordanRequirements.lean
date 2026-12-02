/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Linearization
public import AlmostIdempotent.Jordan.Models.Albert.TraceInvariant
public import Mathlib.Analysis.Normed.Algebra.Exponential

/-!
# Exact model facts for structural averaging (t2-reset-bijective 2–5, t2-albert-reset-structural)

A product-preserving linear equivalence acts on the canonical exact algebra.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- Dimension needed for integration on Albert endomorphisms (HOS §2.9;
t2-albert-reset-structural 1). -/
theorem albertFinite : FiniteDimensional ℝ Albert := by
  infer_instance

/-- Canonical product as a bilinear map (HOS 2.9; t2-albert-reset-structural 1). -/
theorem albertBilinear : ∃ m : Product Albert, ∀ x y, m x y = x * y := by
  exact ⟨LinearMap.mul ℝ Albert, fun _ _ => rfl⟩

/-- The diagonal real trace is invariant under every Albert automorphism
(t2-albert-reset-structural 1, via the real trace of the multiplier). -/
theorem albertTrace (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ x y, g (x * y) = g x * g y) (x : Albert) :
    (∑ i, ((g x).val i i).fst.re) = ∑ i, (x.val i i).fst.re := by
  exact Albert.cubicTrace_map g hg x

/-- An octonion right-nuclear element is real (t2-albert-reset-structural 3.2). -/
theorem octonionRightNucleus (c : Octonion) (hc : ∀ x y : Octonion, x * (y * c) = (x * y) * c) :
    ∃ t : ℝ, c = t • (1 : Octonion) := by
  obtain ⟨t, ht⟩ := Octonion.commutant_eq_scalar (LinearMap.mulRight ℝ c)
    (fun x y => (hc x y).symm)
  exact ⟨t, by simpa using ht 1⟩

end AlmostIdempotent.N2
