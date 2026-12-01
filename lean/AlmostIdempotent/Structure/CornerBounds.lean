/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Corners
public import AlmostIdempotent.Approx.Compression

/-!
# Single-corner bounds (t2-uniformity 2–4)

All tolerances refer to the ambient working algebra.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- Modified product and exact idempotence (t2-uniformity 2). -/
theorem modifiedCorner (S : Finset (Fin r)) (hs : S.Nonempty) :
    IsNormApproxJB (modFactor * h) (d.modified S) e ∧
    d.modified S (d.p S) (d.p S) = d.p S ∧ UnitAction (d.modified S) e := by
  sorry

/-- Dictionary one-projection, its range unit, and its polynomial comparison
(t2-uniformity 3–4, t2-effective 1). -/
theorem cornerProjection (S : Finset (Fin r)) :
    (d.Q S) ^ 2 = d.Q S ∧ d.Q S (d.p S) = d.p S ∧
      (∀ x, ‖d.Q S x‖ ≤ projectionBound * ‖x‖) ∧ ∀ x,
        ‖d.Q S x - (2 • (m (d.p S)) ^ 2 - m (d.p S)) x‖ ≤ projectionComparison * t h * ‖x‖ := by
  sorry

/-- Reset-ready corner with comparison to the ambient product (t2-uniformity 3). -/
theorem cornerAlgebra (S : Finset (Fin r)) (hs : S.Nonempty) :
    IsNormApproxJB (cornerD * h) (d.diamond S) (d.unit S) ∧
      UnitAction (d.diamond S) (d.unit S) ∧ ∀ x y : d.B S,
        ‖(d.diamond S x y : A) - m x y‖ ≤ cornerD * h * ‖x‖ * ‖y‖ := by
  sorry

end AlmostIdempotent.N2
