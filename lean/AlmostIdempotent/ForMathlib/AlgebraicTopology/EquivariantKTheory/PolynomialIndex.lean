/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.AlgebraicTopology.EquivariantKTheory.PolynomialLoop
public import AlmostIdempotent.ForMathlib.AlgebraicTopology.EquivariantKTheory.ProjectionClutch

/-!
# One complex coordinate of equivariant index descent

## Implementation notes

The positive parameter dimension supplies a boundary fiber on which the full interior
cokernel has dimension `2 * k * shift`. Its invariant sector there has dimension
`k * shift`. Both counts include multiplicities.
-/

@[expose] public section

namespace EquivariantKTheory.PolynomialLoop

variable {d k : ℕ} {s t : Fin k → Bool} (P : PolynomialLoop (d + 1) k s t)

/-- The change of variable on invariant polynomial vectors computes the central character. -/
theorem twice_invariantZeros_sub :
    2 * ((P.invariantZeros : ℤ) - k * P.shift) = signWeight s t := by
  sorry

/-- The interior cokernel has a continuous orthogonal projection in an ambient
graded space. Its boundary frame is balanced and its central invariant sector
has dimension `invariantZeros`. -/
theorem exists_cokernelProjection :
    ∃ n l (a : Fin n → Bool) (Q : DiskProjection (d + 1) n a)
      (center boundary : GradedFrame a l),
      Q.matrix 0 = center.projection ∧
      (∀ x, ‖x‖ = 1 → Q.matrix x = boundary.projection) ∧
      signWeight boundary.grade center.grade = (P.invariantZeros : ℤ) - k * P.shift := by
  sorry

/-- Radial transport of the interior polynomial cokernel gives a lower-dimensional
symbol from the boundary fiber to the central fiber. -/
theorem exists_indexSymbol :
    ∃ l (T : SignSymbol (d + 1) l), T.weight = (P.invariantZeros : ℤ) - k * P.shift := by
  obtain ⟨n, l, a, Q, C, F, hC, hF, h⟩ := P.exists_cokernelProjection
  obtain ⟨T, hs, ht⟩ := Q.exists_symbol C F hC hF
  exact ⟨l, T, by simpa [SignSymbol.weight, hs, ht] using h⟩

end EquivariantKTheory.PolynomialLoop
