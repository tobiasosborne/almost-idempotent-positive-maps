/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Peirce

/-!
# Compressed product and exact corner unit (t2-peirce 3–5)

The Fredholm inverse is taken only on the indicated range.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e p : A} {ε δ : ℝ}

/-- Projection loses only a controlled part of a product of one-space vectors (t2-peirce 3). -/
theorem compressionError (H : PeirceInput m e p ε δ) :
    let Q := oneCluster (m p)
    ∀ x y : Q.range, ‖(compress Q m x y : A) - m x y‖ ≤ compressionLoss * (ε + δ) * ‖x‖ * ‖y‖ := by
  sorry

/-- Contract the quadratic iteration about the projected idempotent (t2-peirce 4.1).
The exact idempotent case can take the projected element itself. -/
theorem compressionUnit (H : PeirceInput m e p ε δ)
    (hn : (oneCluster (m p)).range ≠ ⊥) :
    let Q := oneCluster (m p)
    let b := Q.rangeRestrict p
    ∃ u : Q.range, compress Q m u u = u ∧ ‖u - b‖ ≤ compressionMove * (ε + δ) ∧
      (m p p = p → u = b) := by
  sorry

/-- The corrected one-space product has the stated defect and an exact unit
(t2-peirce 4.2–5). -/
theorem compressionAlgebra (H : PeirceInput m e p ε δ)
    (hn : (oneCluster (m p)).range ≠ ⊥) :
    let Q := oneCluster (m p)
    ∀ u : Q.range, compress Q m u u = u → ‖u - Q.rangeRestrict p‖ ≤ compressionMove * (ε + δ) →
      let μ := unitalize (compress Q m) u
      UnitAction μ u ∧ IsNormApproxJB (cornerFactor * (ε + δ)) μ u ∧
        ∀ x y, ‖(μ x y : A) - m x y‖ ≤ compressionComparison * (ε + δ) * ‖x‖ * ‖y‖ := by
  sorry

end AlmostIdempotent.N2
