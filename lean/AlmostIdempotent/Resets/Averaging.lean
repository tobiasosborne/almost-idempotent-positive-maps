/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Infinitesimal

/-!
# Equivariant cochains and diagonal restriction (t2-reset-bijective 4–5)

The same decomposition is used for Albert automorphisms after bounded generation.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {J : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J] [Mul J] [One J]

/-- Linearized coboundary in the sign convention of t2-reset-bijective 1. -/
def coboundary (T : J →ₗ[ℝ] J) (x y : J) := T (x * y) - T x * y - x * T y

/-- Orbit-average output needed from the automorphism group (t2-reset-bijective 4,
t2-albert-reset-structural 5.1). -/
def AverageEstimate (G : Set (J ≃ₗ[ℝ] J)) (L : ℝ) : Prop :=
  ∀ (B : Product J) (b D : ℝ), 0 ≤ b → 0 ≤ D → (∀ x y, B x y = B y x) → (∀ x, B 1 x = 0) →
    (∀ x y, ‖B x y‖ ≤ b * ‖x‖ * ‖y‖) →
    (∀ x y, ‖firstVariation B x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖) →
    ∃ (C : Product J) (T : J →ₗ[ℝ] J), T 1 = 0 ∧ (∀ x, ‖T x‖ ≤ 4 * L * b * ‖x‖) ∧
      (∀ x y, ‖B x y + coboundary T x y - C x y‖ ≤ derivationFactor * L * D * ‖x‖ * ‖y‖) ∧
      (∀ x y, C x y = C y x) ∧ (∀ x, C 1 x = 0) ∧ (∀ x y, ‖C x y‖ ≤ b * ‖x‖ * ‖y‖) ∧
      (∀ x y, ‖firstVariation C x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖) ∧
      ∀ g ∈ G, ∀ x y, C (g x) (g y) = g (C x y)

/-- Correction on the permutation-equivariant diagonal algebra (t2-reset-bijective 5.1).
The formula is coordinatewise, hence independent of rank. -/
theorem diagonalCorrection {n : ℕ} (C : Product (Diag n)) {b D : ℝ}
    (hs : ∀ x y, C x y = C y x) (he : ∀ x, C 1 x = 0)
    (hb : ∀ x y, ‖C x y‖ ≤ b * ‖x‖ * ‖y‖)
    (hD : ∀ x y, ‖firstVariation C x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖)
    (hc : ∀ (π : Equiv.Perm (Fin n)) x y, C (x ∘ π) (y ∘ π) = (C x y) ∘ π) :
    ∃ U : Diag n →ₗ[ℝ] Diag n, U 1 = 0 ∧ (∀ x, ‖U x‖ ≤ 2 * b * ‖x‖) ∧
      (∀ (π : Equiv.Perm (Fin n)) x, U (x ∘ π) = (U x) ∘ π) ∧
      ∀ x y, ‖C x y - coboundary U x y‖ ≤ 4 * D * ‖x‖ * ‖y‖ := by
  sorry

end AlmostIdempotent.N2
