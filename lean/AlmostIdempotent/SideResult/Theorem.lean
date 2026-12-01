/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.SpinObstruction
public import AlmostIdempotent.SideResult.SimplexObstruction

/-!
# The two side families

## Implementation notes
Hilb is definitionally equal to the fixed Cn abbreviation in Main. Importing Main here would
create a layer cycle.
-/

@[expose] public section

namespace AlmostIdempotent

open scoped CStarAlgebra
open SideResult

/-- The hyperplane family, `s-spin` QED. -/
theorem side_spin_main (k : ℕ) (hk : 4 ≤ k) :
    ∃ Φ : (Hilb (2 ^ k - 1) →L[ℂ] Hilb (2 ^ k - 1)) →ₗ[ℂ] (Hilb (2 ^ k - 1) →L[ℂ] Hilb (2 ^ k - 1)),
      IsPositiveMap Φ ∧ Φ 1 = 1 ∧
      (∀ X, ‖Φ (Φ X) - Φ X‖ ≤ 2 / ((2 ^ k - 1 : ℕ) : ℝ) * ‖X‖) ∧
      ∀ Ε : (Hilb (2 ^ k - 1) →L[ℂ] Hilb (2 ^ k - 1)) →ₗ[ℂ] (Hilb (2 ^ k - 1) →L[ℂ] Hilb
    (2 ^ k - 1)),
        IsPositiveMap Ε → Ε 1 = 1 → (∀ X, Ε (Ε X) = Ε X) →
        ∃ X, IsSelfAdjoint X ∧ ‖X‖ = 1 ∧ 1 / 3 ≤ ‖Φ X - Ε X‖ := by
  obtain ⟨p⟩ := spinLegs k hk
  obtain ⟨Φ, hp, hu, heq, hd⟩ := spinChannel hk p
  exact ⟨Φ, hp, hu, hd, fun _ h₁ h₂ h₃ ↦ spinSeparated hk p ⟨h₁, h₂, h₃⟩ heq⟩

/-- The simplex family with cb defect, `s-simplex` QED. -/
theorem side_simplex_main (n : ℕ) (hn : 256 ≤ n) :
    ∃ Ψ : (Hilb (n - 1) →L[ℂ] Hilb (n - 1)) →CP (Hilb (n - 1) →L[ℂ] Hilb (n - 1)),
      Ψ 1 = 1 ∧
      (∀ (k : ℕ) (M : CStarMatrix (Fin k) (Fin k) (Hilb (n - 1) →L[ℂ] Hilb (n - 1))),
        ‖M.map (fun X ↦ Ψ (Ψ X) - Ψ X)‖ ≤ 2 / (n : ℝ) * ‖M‖) ∧
      ∀ Ε : (Hilb (n - 1) →L[ℂ] Hilb (n - 1)) →ₗ[ℂ] (Hilb (n - 1) →L[ℂ] Hilb (n - 1)),
        IsPositiveMap Ε → Ε 1 = 1 → (∀ X, Ε (Ε X) = Ε X) →
        ∃ X, IsSelfAdjoint X ∧ ‖X‖ = 1 ∧ 1 / 64 ≤ ‖Ψ X - Ε X‖ := by
  obtain ⟨p⟩ := simplexLegs n hn
  obtain ⟨Ψ, heq, hu, hd⟩ := simplexChannel hn p
  exact ⟨Ψ, hu, hd, fun _ h₁ h₂ h₃ ↦ simplexSeparated hn p ⟨h₁, h₂, h₃⟩ Ψ heq⟩

end AlmostIdempotent
