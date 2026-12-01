/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.CornerBounds

/-!
# Binomial rounding for disjoint supports (t2-effective 1.1)

This estimate comes before words involving the rounded letters.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)
/-- Binomial correction for a pair of disjoint supports (t2-effective 1.1, equation 3). -/
theorem mixedProjection (S T : Finset (Fin r)) (hst : Disjoint S T) :
    let F := 4 • (m (d.p S) * m (d.p T))
    (d.H S T) ^ 2 = d.H S T ∧ (∀ x, ‖d.H S T x‖ ≤ mixNorm * ‖x‖) ∧
      ∀ x, ‖d.H S T x - F x‖ ≤ mixMove * t h * ‖x‖ := by
  sorry

end AlmostIdempotent.N2
