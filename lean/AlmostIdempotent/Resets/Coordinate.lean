/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.CoordinateAverage

/-!
# Coordinate reset (t2-reset-linf)

The non-unital version records unit preservation as a conditional, including in the exact limit.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Dictionary non-unital inclusion (t2-reset-linf, statement). -/
def CoordIncl {r : ℕ} (δ : ℝ) (m : Product A) (v : Diag r →ₗ[ℝ] A) : Prop :=
  (∀ x, (1 - δ) * ‖x‖ ≤ ‖v x‖ ∧ ‖v x‖ ≤ (1 + δ) * ‖x‖) ∧
  ∀ x y, ‖m (v x) (v y) - v (x * y)‖ ≤ δ * ‖x‖ * ‖y‖

variable {m : Product A} {e : A} {r : ℕ} {ε δ : ℝ} {v : Diag r →ₗ[ℝ] A}

/-- The sign-average correction, after adjoining a coordinate if necessary (t2-reset-linf 3). -/
theorem coordinateImprove (H : IsNormApproxJB ε m e) (h : CoordIncl δ m v)
    (hδ : 0 ≤ δ) (hd : δ ≤ coordinateRadius) :
    ∃ w : Diag r →ₗ[ℝ] A, CoordIncl (coordinateStep * (δ ^ 2 + ε)) m w ∧
      (v 1 = e → w 1 = e) ∧ ∀ x, ‖w x - v x‖ ≤ coordinateMove * δ * ‖x‖ := by
  sorry

/-- Iterate while the dictionary error exceeds the target floor (t2-reset-linf QED). -/
theorem coordinateReset (H : IsNormApproxJB ε m e) (h : CoordIncl δ m v)
    (hδ : 0 ≤ δ) (hd : δ ≤ coordinateRadius) :
    ∃ w : Diag r →ₗ[ℝ] A, CoordIncl (coordinateBound * ε) m w ∧
      (v 1 = e → w 1 = e) ∧ ∀ x, ‖w x - v x‖ ≤ 2 * coordinateMove * δ * ‖x‖ := by
  sorry

end AlmostIdempotent.N2
