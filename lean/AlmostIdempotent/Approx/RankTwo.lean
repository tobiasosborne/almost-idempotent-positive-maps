/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Peirce
public import AlmostIdempotent.Jordan.Models.SpinFactor

/-!
# Spin factor recognition (t2-rank2)

The endpoint dimensions concern the spectral ranges, including when the middle range is zero.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e p : A} {ε δ : ℝ}

/-- Unique scalar, symmetry and half-space coordinates (t2-rank2 1–2). -/
theorem rankTwoCoordinates (H : PeirceInput m e p ε δ)
    (hz : Module.finrank ℝ (zeroCluster (m p)).range = 1)
    (ho : Module.finrank ℝ (oneCluster (m p)).range = 1) :
    ∃ c : A ≃ₗ[ℝ] (ℝ × ℝ × (halfCluster (m p)).range), ∀ x,
      x = (c x).1 • e + (c x).2.1 • ((2 : ℝ) • p - e) + ((c x).2.2 : A) ∧
      |(c x).1| + |(c x).2.1| ≤ 6 * ‖x‖ ∧ ‖(c x).2.2‖ ≤ 3 * ‖x‖ := by
  sorry

/-- Near-scalar squares on the codimension-one vector part (t2-rank2 3–4).
The positive form gives an exact Euclidean structure with controlled squared length. -/
theorem rankTwoForm (H : PeirceInput m e p ε δ)
    (hz : Module.finrank ℝ (zeroCluster (m p)).range = 1)
    (ho : Module.finrank ℝ (oneCluster (m p)).range = 1) :
    ∃ (V : Submodule ℝ A) (g : V →ₗ[ℝ] V →ₗ[ℝ] ℝ), IsCompl (Submodule.span ℝ {e}) V ∧
      (∀ x y, g x y = g y x) ∧ (∀ x, x ≠ 0 → 0 < g x x) ∧ ∀ x : V,
        |g x x - ‖x‖ ^ 2| ≤ spinFormBound * (ε + δ) * ‖x‖ ^ 2 ∧
          ‖m x x - g x x • e‖ ≤ spinSquareBound * (ε + δ) * ‖x‖ ^ 2 := by
  sorry

/-- Polarize the half-space square and identify the spin norm (t2-rank2 3–5). -/
theorem rankTwo (H : PeirceInput m e p ε δ)
    (hz : Module.finrank ℝ (zeroCluster (m p)).range = 1)
    (ho : Module.finrank ℝ (oneCluster (m p)).range = 1) :
    Models (SpinFactor (1 + Module.finrank ℝ (halfCluster (m p)).range))
      (spinFactorBound * (ε + δ)) m e := by
  sorry

end AlmostIdempotent.N2
