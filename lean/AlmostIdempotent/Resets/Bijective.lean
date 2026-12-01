/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Newton

/-!
# B-reset onto the whole target (t2-reset-bijective 9–10)

The same theorem applies to a dictionary corner by using its range as the target type.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- The bijective reset preserves the source and controls displacement (t2-reset-bijective 10). -/
theorem bijectiveReset {ε δ : ℝ} {m : Product A} {e : A} (ha : IsNormApproxJB ε m e)
    (s : ModelSpec) (v : JBModel s ≃ₗ[ℝ] A) (hv : IsApproxIncl δ (· * ·) 1
      (fun x y ↦ m x y) e v.toLinearMap) (hδ : δ ≤ bijectiveRadius) (hδ₀ : 0 ≤ δ) :
    ∃ w : JBModel s ≃ₗ[ℝ] A, IsApproxIncl (resetConstB * ε) (· * ·) 1 (fun x y ↦ m x y)
      e w.toLinearMap ∧ ∀ x, ‖w x - v x‖ ≤ bijectiveMove * δ * ‖x‖ := by
  sorry

end AlmostIdempotent.N2
