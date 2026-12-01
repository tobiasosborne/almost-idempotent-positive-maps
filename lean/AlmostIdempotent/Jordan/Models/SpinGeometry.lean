/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.SpinFactor
public import AlmostIdempotent.Jordan.Basic

/-!
# Spin-factor spectral geometry

## Implementation notes

The two spectral projections use a normalized direction when the vector part is nonzero.
-/

@[expose] public section

namespace AlmostIdempotent.SpinFactor

variable {m : ℕ}

/-- The Jordan identity for the spin product. -/
theorem jordan_identity (x y : SpinFactor m) :
    (x * y) * (x * x) = x * (y * (x * x)) := by sorry

/-- Square in scalar and vector coordinates. -/
theorem square (x : SpinFactor m) :
    x * x = ⟨x.scalar ^ 2 + ‖x.vec‖ ^ 2, (2 * x.scalar) • x.vec⟩ := by sorry

/-- Polarization recovers the spin product. -/
theorem polarization (x y : SpinFactor m) :
    (x+y)*(x+y) - x*x - y*y = (2 : ℝ) • (x*y) := by sorry

/-- Spectral decomposition into orthogonal complementary projections. For a scalar element
the eigenvalues coincide and one projection can vanish. -/
theorem spectral_decomposition (x : SpinFactor m) :
    ∃ p q : SpinFactor m, p * p = p ∧ q * q = q ∧ p * q = 0 ∧ p + q = 1 ∧
      x = (x.scalar + ‖x.vec‖) • p + (x.scalar - ‖x.vec‖) • q := by sorry

/-- The cone of squares is the Lorentz cone. -/
theorem exists_square_iff (x : SpinFactor m) :
    (∃ y, y * y = x) ↔ ‖x.vec‖ ≤ x.scalar := by sorry

end AlmostIdempotent.SpinFactor
