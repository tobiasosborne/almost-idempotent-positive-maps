/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Linarith

/-!
# Changing coordinates by a small linear correction

## Implementation notes

The lower norm bound for the identity plus a correction gives injectivity.
Finite dimensionality then supplies the linear inverse.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- The nonlinear residual under the coordinate map `id + T` splits into the corrected
cochain and two quadratic terms. -/
theorem correctionExpansion {J : Type*} [AddCommGroup J] [Module ℝ J]
    (M P : Product J) (T : Module.End ℝ J) (x y : J) :
    P x y + T (P x y) - M (x + T x) (y + T y) =
      ((P - M) x y + T (M x y) - M (T x) y - M x (T y)) +
        T ((P - M) x y) - M (T x) (T y) := by
  simp only [map_add, LinearMap.add_apply, LinearMap.sub_apply, map_sub]
  abel

/-- A correction of size at most one half gives a linear equivalence with inverse norm at most
two. The formula for the forward map also records its action on the unit. -/
theorem correctionEquiv {J : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J]
    [FiniteDimensional ℝ J] (T : Module.End ℝ J) {k : ℝ} (hk : k ≤ 1 / 2)
    (hT : ∀ x, ‖T x‖ ≤ k * ‖x‖) :
    ∃ g : J ≃ₗ[ℝ] J, (∀ x, g x = x + T x) ∧ ∀ x, ‖x‖ ≤ 2 * ‖g x‖ := by
  let G : Module.End ℝ J := LinearMap.id + T
  have hl (x) : ‖x‖ ≤ 2 * ‖G x‖ := by
    have hh := (hT x).trans (mul_le_mul_of_nonneg_right hk (norm_nonneg x))
    have hdiff : x - G x = - T x := by change x - (x + T x) = _; abel
    have hh' := norm_le_norm_add_norm_sub' x (G x)
    rw [hdiff, norm_neg] at hh'
    linarith
  have hinj : Function.Injective G := LinearMap.ker_eq_bot.mp (LinearMap.ker_eq_bot'.mpr
    (fun x hx ↦ norm_le_zero_iff.mp (by simpa [hx] using hl x)))
  exact ⟨LinearEquiv.ofInjectiveEndo G hinj, fun _ ↦ rfl, hl⟩

end AlmostIdempotent.N2
