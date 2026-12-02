/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.BlockEntries

/-!
# Source frames for the moving compression

## Implementation notes

A frame first contains the anchor lines and the columns. Adjoining the images
of its columns under an old matrix at most doubles its rank.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {n l k : ℕ}

/-- Compression by a frame projection, using the ambient source coordinates. -/
def Frame.compress (F : Frame K n l) : HermMat K n →ₗ[ℝ] HermMat K n :=
  (sandwich F.matrix).comp (sandwich F.matrixᴴ)

/-- The ambient matrix of a compression has the frame projection on both sides. -/
theorem Frame.compress_val (F : Frame K n l) (X : HermMat K n) :
    (F.compress X).val = F.proj * X.val * F.proj := by
  simp [Frame.compress, sandwich, Frame.proj, Matrix.mul_assoc]

/-- Every compression is a contraction for the Hermitian norm. -/
theorem Frame.compress_norm_le [∀ n, HermMat.StandardCase K n] (F : Frame K n l)
    (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1) (X : HermMat K n) : ‖F.compress X‖ ≤ ‖X‖ :=
  (F.norm_sandwich_le re hr _).trans (F.norm_pull_le re hr X)

/-- The old source included as the initial principal block. -/
def oldFrame (K : Type) [Ring K] [StarRing K] (n : ℕ) : Frame K (n + 1) n :=
  Frame.coordinates Fin.castSucc (Fin.castSucc_injective n)

/-- At the final row and column, inclusion of an old matrix pads by zero. -/
theorem oldFrame_sandwich (X : HermMat K n) (i j : Fin (n + 1)) :
    (sandwich (oldFrame K n).matrix X).val i j =
      Fin.lastCases 0 (fun a ↦ Fin.lastCases 0 (X.val a) j) i := by
  induction i using Fin.lastCases <;> induction j using Fin.lastCases <;>
    simp [sandwich, oldFrame, Frame.coordinates, Matrix.mul_apply, Matrix.one_apply,
      Matrix.submatrix_apply, Fin.castSucc_ne_last, fun i ↦ (Fin.castSucc_ne_last i).symm,
      mul_ite, ite_mul]

/-- Compression to the single last coordinate extracts the last diagonal entry. -/
theorem last_compress (X : HermMat K (n + 1)) (i j : Fin (n + 1)) :
    let F : Frame K (n + 1) 1 := Frame.coordinates (fun _ ↦ Fin.last n)
      (fun a b _ ↦ Subsingleton.elim a b)
    (F.compress X).val i j = if i = Fin.last n ∧ j = Fin.last n then X.val i j else 0 := by
  dsimp only
  simp [Frame.compress, sandwich, Frame.coordinates, Matrix.mul_apply, Matrix.one_apply,
    Matrix.submatrix_apply, mul_ite, ite_mul, eq_comm]
  split_ifs <;> simp_all

end AlmostIdempotent.N2.ColumnCompression
