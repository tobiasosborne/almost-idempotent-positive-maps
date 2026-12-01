/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.Geometry
public import Mathlib.Analysis.CStarAlgebra.CompletelyPositiveMap

/-!
# The simplex measure-and-prepare channel

## Implementation notes
The legs are completely positive maps into and out of the complex diagonal algebra.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

open scoped CStarAlgebra ComplexOrder

/-- Compression and vector-state legs, `s-simplex` ⟨1⟩1. The BA coefficients retain
the dependence on the simplex dimension for both the rank and amplification arguments. -/
structure SimplexLegs (n : ℕ) where
  /-- Compression of the diagonal representation. -/
  A : (Fin n → ℂ) →CP Mat (n - 1)
  /-- The vector-state measurement. -/
  B : Mat (n - 1) →CP (Fin n → ℂ)
  /-- The simplex frame resolves the identity. -/
  A_unit : A 1 = 1
  /-- Each simplex vector is normalized. -/
  B_unit : B 1 = 1
  /-- The diagonal round trip is a mixture of identity and coordinate averaging. -/
  gram : ∀ x i, B (A x) i = (1 - 1 / ((n : ℂ) - 1)) * x i +
    (∑ j, x j) / ((n : ℂ) * (n - 1))

/-- Obtain A and B from the regular simplex frame, `s-simplex` ⟨1⟩1 ⟨2⟩1. -/
theorem simplexLegs (n : ℕ) (hn : 256 ≤ n) : Nonempty (SimplexLegs n) := by
  sorry

/-- Amplified defect estimate for AB by the absolute row sums of I−BA, ⟨2⟩2. -/
theorem simplexChannel {n : ℕ} (hn : 256 ≤ n) (p : SimplexLegs n) :
    ∃ Ψ : Mat (n - 1) →CP Mat (n - 1), (∀ X, Ψ X = p.A (p.B X)) ∧ Ψ 1 = 1 ∧
      ∀ (k : ℕ) (M : CStarMatrix (Fin k) (Fin k) (Mat (n - 1))),
        ‖M.map (fun X ↦ Ψ (Ψ X) - Ψ X)‖ ≤ 2 / (n : ℝ) * ‖M‖ := by
  sorry

/-- AD⁻¹B on hermitians is a rank-n idempotent near AB, `s-simplex` ⟨1⟩2. -/
theorem simplexProjection {n : ℕ} (hn : 256 ≤ n) (p : SimplexLegs n) :
    ∃ Q : Herm (n - 1) →ₗ[ℝ] Herm (n - 1), (∀ x, Q (Q x) = Q x) ∧
      Module.finrank ℝ (LinearMap.range Q) = n ∧
      ∀ x, ‖(Q x : Mat (n - 1)) - p.A (p.B x)‖ ≤ 2 / ((n : ℝ) - 2) * ‖x‖ := by
  sorry

end AlmostIdempotent.SideResult
