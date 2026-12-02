/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.Normed.Module.Connected
public import Mathlib.Topology.Instances.Matrix

/-!
# Parity of the size of an odd family of real invertible matrices

## Implementation notes

The determinant has constant sign on a connected punctured parameter space.
Continuity and oddness are required only away from the origin.
-/

@[expose] public section

namespace Matrix

/-- An odd nonsingular family on a real punctured space of dimension at least two
has even matrix size. -/
theorem even_of_odd_nonsingular_family {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
    {k : ℕ} (hV : 1 < Module.rank ℝ V) (A : V → Matrix (Fin k) (Fin k) ℝ)
    (hc : ContinuousOn A ({0}ᶜ : Set V)) (ho : ∀ x ≠ 0, A (-x) = -A x)
    (hu : ∀ x ≠ 0, (A x).det ≠ 0) : Even k := by
  by_contra he
  let D := fun x => (A x).det
  have hcD : ContinuousOn D ({0}ᶜ : Set V) := (continuous_id.matrix_det).comp_continuousOn hc
  have hD (x : V) (hx : x ≠ 0) : D (-x) = -D x := by
    simp [D, ho x hx, det_neg, (Nat.not_even_iff_odd.mp he).neg_one_pow]
  have hs := isConnected_compl_singleton_of_one_lt_rank hV (0 : V)
  obtain ⟨x, hx⟩ := hs.nonempty
  have hx' : x ≠ 0 := hx
  have hneg : -x ∈ ({0}ᶜ : Set V) := neg_ne_zero.mpr hx'
  have impossible (a b : V) (ha : a ∈ ({0}ᶜ : Set V)) (hb : b ∈ ({0}ᶜ : Set V))
      (hle : D a ≤ 0) (hge : 0 ≤ D b) : False := by
    obtain ⟨z, hz, hz'⟩ := hs.isPreconnected.intermediate_value ha hb hcD ⟨hle, hge⟩
    exact hu z hz hz'
  rcases le_total (D x) 0 with h | h
  · exact impossible x (-x) hx hneg h (by simpa [hD x hx'] using neg_nonneg.mpr h)
  · exact impossible (-x) x hneg hx (by simpa [hD x hx'] using neg_nonpos.mpr h) h

end Matrix
