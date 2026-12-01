/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.Geometry
public import Mathlib.Analysis.CStarAlgebra.CompletelyPositiveMap

/-!
# Completely positive legs for the simplex channel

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

end AlmostIdempotent.SideResult
