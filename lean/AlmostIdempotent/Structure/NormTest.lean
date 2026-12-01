/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.JordanRequirements

/-!
# The sign and maximizing projection tests (t2-effective 4.1)

The lower bound tests nonzero projections only.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- The two inequalities of equation (7) (t2-effective 4.1).
Only one maximizing projection per input needs a lower bound. On a diagonal use a coordinate
atom, including when a maximizing spectral value has multiplicity greater than one. -/
theorem projectionNormTest {J : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J] [Mul J] [One J]
    {v β c : ℝ} {m : Product A} {e : A} (ha : IsNormApproxJB v m e)
    (hv : v ≤ 1 / 4) (hβ : 0 ≤ β) (hc : 0 < c) (w : J →ₗ[ℝ] A)
    (hu : w 1 = e) (hp : ∀ x y, ‖m (w x) (w y) - w (x * y)‖ ≤ β * ‖x‖ * ‖y‖)
    (hs : ∀ x : J, ‖x‖ ≤ 1 → x ∈ convexHull ℝ {z : J | z * z = 1 ∧ ‖z‖ ≤ 1})
    (hl : ∀ x : J, ‖x‖ = 1 → ∃ f : J, ‖f‖ = 1 ∧ (x * f = f ∨ x * f = -f) ∧ c ≤ ‖w f‖) :
    ∀ x, (1 - β / c) / (1 + v) * ‖x‖ ≤ ‖w x‖ ∧
      ‖w x‖ ≤ Real.sqrt ((1 + v + β) / (1 - v)) * ‖x‖ := by
  sorry

end AlmostIdempotent.N2
