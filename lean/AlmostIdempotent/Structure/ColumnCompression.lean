/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnFormula

/-!
# Moving compressions and the whole-column bound (t2-effective 6.2, 7.5)

The local and global tests use the same old map and the same ambient link.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

open scoped Quaternion

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- Projection of the certified table and expansion in at most 231 entries
(t2-effective 7.1 and 7.5). -/
theorem localColumnProduct (hm : d.Maximal) :
    ColumnEstimate d ℝ LinearMap.id true localCost ∧
    ColumnEstimate d ℂ Complex.reCLM.toLinearMap true localCost ∧
    ColumnEstimate d ℍ[ℝ] (QuaternionAlgebra.reₗ (-1) 0 (-1)) true localCost := by
  sorry

/-- Remove the discarded old compression and sum the nine terms for old part, diagonal and
column (t2-effective 6.2). Applies to the same formula before and after the restriction. -/
theorem columnProduct (hm : d.Maximal) :
    ColumnEstimate d ℝ LinearMap.id false columnFactor ∧
    ColumnEstimate d ℂ Complex.reCLM.toLinearMap false columnFactor ∧
    ColumnEstimate d ℍ[ℝ] (QuaternionAlgebra.reₗ (-1) 0 (-1)) false columnFactor := by
  sorry

end AlmostIdempotent.N2
