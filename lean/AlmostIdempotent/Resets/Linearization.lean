/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
public import AlmostIdempotent.Approx.EffectiveConstants
public import AlmostIdempotent.Jordan.Models.Model

/-!
# Linearized Jordan defect and the correction equation (t2-reset-bijective 1)

Bounds quantify over inputs, avoiding any auxiliary norm on cochains.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {J : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J] [Mul J] [One J]

/-- First coefficient of the Jordan commutator (t2-reset-bijective 1). -/
def firstVariation (B : Product J) (x y : J) : J :=
  B x ((x * x) * y) + x * B (x * x) y + x * (B x x * y) -
    (B (x * x) (x * y) + B x x * (x * y) + (x * x) * B x y)

/-- Correction estimate for a single source, in the pushforward sign convention
of t2-reset-bijective 1. -/
def LinearEstimate (J : Type*) [NormedAddCommGroup J] [NormedSpace ℝ J] [Mul J] [One J]
    (K : ℝ) : Prop :=
  ∀ (B : Product J) (b D : ℝ), 0 ≤ b → 0 ≤ D → (∀ x y, B x y = B y x) → (∀ x, B 1 x = 0) →
    (∀ x y, ‖B x y‖ ≤ b * ‖x‖ * ‖y‖) →
    (∀ x y, ‖firstVariation B x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖) →
    ∃ T : J →ₗ[ℝ] J, T 1 = 0 ∧ (∀ x, ‖T x‖ ≤ K * b * ‖x‖) ∧
      ∀ x y, ‖B x y + T (x * y) - T x * y - x * T y‖ ≤ K * D * ‖x‖ * ‖y‖

end AlmostIdempotent.N2
