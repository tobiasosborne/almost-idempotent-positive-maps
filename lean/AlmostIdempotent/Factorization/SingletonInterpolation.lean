/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.QuadraticTransfer

/-!
# Interpolation for the real singleton repair

## Implementation notes
The derivative at zero is the first power coefficient of a vector-valued polynomial.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

/-- Derivative bound at zero in ⟨1⟩9. -/
def derivativeConst : ℝ := 75

/-- Lagrange derivative estimate at the six nodes in `t3-repair-sums` ⟨1⟩9 ⟨2⟩3. -/
theorem firstCoeffBound {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
    (a : Fin 6 → A) (ha : a 0 = 0) {M : ℝ}
    (h : ∀ j : Fin 6, ‖∑ k : Fin 6, (((j : ℝ) / 5) ^ (k : ℕ)) • a k‖ ≤ M) :
    ‖a 1‖ ≤ derivativeConst * M := by
  sorry

end AlmostIdempotent.Factorization
