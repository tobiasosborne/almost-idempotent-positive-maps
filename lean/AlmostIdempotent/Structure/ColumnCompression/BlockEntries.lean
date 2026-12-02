/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.EntryBasis
public import AlmostIdempotent.Structure.ColumnCompression.Presentation
public import AlmostIdempotent.Structure.ColumnCompression.BasisNorms
public import AlmostIdempotent.Structure.ColumnCompression.Target

/-!
# Block entries in the enlarged source frame

## Implementation notes

The last coordinate is fixed by the enlarged rectangular frame. Compression therefore
conjugates the principal block and multiplies the old part of the last column by the frame.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {n l k : ℕ}

/-- The enlarged sandwich acts separately on the old block, the column, and the last diagonal. -/
theorem Frame.sandwich_blocks (F : Frame K n l) (X : HermMat K (l + 1)) :
    let Y := sandwich F.withLast.matrix X
    principalBlockLinear Y = sandwich F.matrix (principalBlockLinear X) ∧
    (∀ i : Fin n, Y.val i.castSucc (Fin.last n) =
      ∑ a : Fin l, F.matrix i a * X.val a.castSucc (Fin.last l)) ∧
    Y.val (Fin.last n) (Fin.last n) = X.val (Fin.last l) (Fin.last l) := by
  dsimp only
  constructor
  · apply HermMat.ext
    ext i j
    change (F.withLast.matrix * X.val * F.withLast.matrixᴴ) i.castSucc j.castSucc = _
    simp [sandwich, principalBlockLinear, Frame.withLast, Matrix.mul_apply,
      Fin.sum_univ_castSucc, conjTranspose_apply]
    rfl
  constructor
  · intro i
    simp [sandwich, Frame.withLast, Matrix.mul_apply, Fin.sum_univ_castSucc, conjTranspose_apply]
  · simp [sandwich, Frame.withLast, Matrix.mul_apply, Fin.sum_univ_castSucc, conjTranspose_apply]

end AlmostIdempotent.N2.ColumnCompression
