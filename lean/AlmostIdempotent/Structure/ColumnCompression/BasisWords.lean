/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.EntryBasis
public import AlmostIdempotent.Structure.ColumnCompression.Presentation
public import AlmostIdempotent.Structure.ColumnCompression.Seed
public import AlmostIdempotent.Structure.ColumnCompression.Target

/-!
# Evaluation of the anchored basis words

## Implementation notes

Conjugation along the source frame sends each prescribed coordinate column to its
original anchor. The raw formula can therefore be evaluated on the anchor entries
before measuring any product defect.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {n l k : ℕ}

/-- Two coordinate columns of a frame carry their oriented edge to the original edge. -/
theorem sandwich_edge_coordinates (U : Matrix (Fin n) (Fin l) K)
    (a b : Fin l) (i j : Fin n)
    (ha : ∀ t, U t a = if t = i then 1 else 0)
    (hb : ∀ t, U t b = if t = j then 1 else 0) (v : K) :
    sandwich U (edgeEntry a b v) = edgeEntry i j v := by
  have move (a b : Fin l) (i j : Fin n)
      (ha : ∀ t, U t a = if t = i then 1 else 0)
      (hb : ∀ t, U t b = if t = j then 1 else 0) (v : K) :
      U * single a b v * Uᴴ = single i j v := by
    ext x y
    have hu (t : Fin l) : (U * single a b v) x t = if t = b then U x a * v else 0 := by
      by_cases ht : t = b
      · subst t
        simp
      · simp [ht, mul_single_apply_of_ne _ _ _ _ _ ht]
    simp [Matrix.mul_apply, hu, conjTranspose_apply, ha, hb, single_apply, eq_comm,
      ite_mul, mul_ite, apply_ite star]
    split_ifs <;> simp_all
  apply HermMat.ext
  change U * (single a b v + _) * Uᴴ = single i j v + _
  simp [conjTranspose_single, Matrix.mul_add, Matrix.add_mul, move a b i j ha hb,
    move b a j i hb ha]

end AlmostIdempotent.N2.ColumnCompression
