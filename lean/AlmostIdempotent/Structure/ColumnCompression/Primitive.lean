/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.BlockEntries
public import AlmostIdempotent.Structure.ColumnCompression.BasisWords

/-!
# Primitive residuals of the framed table

## Implementation notes

On old products the real first-column coordinate vanishes. The table expansion thus
agrees with evaluation by the old linear map, even before restoration.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {n l k : ℕ}

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- At outputs with zero real first-column coefficient, the representative expansion
agrees with the raw map on the exact doubled source product. -/
theorem sum_table_eq (B : ScalarBasis K k) (L : HermMat K (l + 1) →ₗ[ℝ] A)
    (V : Entry l k → A) (link : A)
    (hv : ∀ u, V u = if u.val.1.val = 0 ∧ u.val.2.1.val = l ∧ u.val.2.2.val = 0
      then link else L (B.entry u))
    (a b : Entry l k)
    (hz : ∀ u : Entry l k, u.val.1.val = 0 → u.val.2.1.val = l → u.val.2.2.val = 0 →
      tableCoeff a b u = 0) :
    ∑ u, tableCoeff a b u • V u = (2 : ℝ) • L (B.entry a * B.entry b) := by
  have he (u : Entry l k) : tableCoeff a b u • V u = tableCoeff a b u • L (B.entry u) := by
    rw [hv]
    split
    · rename_i h
      rw [hz _ h.1 h.2.1 h.2.2, zero_smul, zero_smul]
    · rfl
  have H := congrArg L (B.sum_entry ((2 : ℝ) • (B.entry a * B.entry b)))
  simp_rw [he]
  simpa only [map_sum, map_smul, B.coord_double] using H

end AlmostIdempotent.N2.ColumnCompression
