/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.GridRule

/-!
# Three-block spectral comparisons (t2-effective 1)

Ranges are submodules of the same ambient space throughout.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- Dimension comparisons for ordered dictionary ranges (t2-effective 1.2). -/
theorem gridDimensions (S T W : Finset (Fin r)) (hst : Disjoint S T) (hsw : Disjoint S W)
    (htw : Disjoint T W) :
    Module.finrank ℝ (d.B (S ∪ T)) = Module.finrank ℝ (d.B S) + Module.finrank ℝ (d.B T) +
      d.mixedDim S T ∧ d.mixedDim (S ∪ T) W = d.mixedDim S W + d.mixedDim T W ∧
      d.mixedDim S T = d.mixedDim T S := by
  sorry

/-- Disjoint one-spaces have small cross products even when linked (t2-effective 4.3). -/
theorem crossProduct (S T : Finset (Fin r)) (hst : Disjoint S T) (x : d.B S) (y : d.B T) :
    ‖m x y‖ ≤ crossBound * grid h * ‖x‖ * ‖y‖ := by
  sorry

end AlmostIdempotent.N2
