/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.MovingFrame

/-!
# Support of the discarded matrix and the column coefficients

## Implementation notes

The discarded compression kills every column in the initial frame. Each old coefficient
of a pure column is supported on that frame.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {n l k : ℕ}

omit [Algebra ℝ K] [StarModule ℝ K] in
/-- A frame containing both endpoints fixes any oriented edge on the left. -/
theorem Frame.fix_edge (F : Frame K n l) {a b : Fin n}
    (ha : F.Contains (Pi.single a 1)) (hb : F.Contains (Pi.single b 1)) (v : K) :
    F.proj * (edgeEntry a b v).val = (edgeEntry a b v).val := by
  have act (a b : Fin n) (ha : F.Contains (Pi.single a 1)) (v : K) :
      F.proj * single a b v = single a b v := by
    ext x y
    by_cases hy : y = b
    · subst y
      simp [(F.coordinate_iff a).mp ha, single_apply, ite_mul, eq_comm]
    · simp [mul_single_apply_of_ne _ _ _ _ _ hy, Ne.symm hy]
  simp [edgeEntry, Matrix.mul_add, act a b ha, act b a hb]

omit [Algebra ℝ K] [StarModule ℝ K] in
/-- The coefficient obtained by moving all non-anchor rows of the column to an old
anchor is supported on the frame containing that anchor and the column. -/
theorem Frame.fix_column_coefficient (F : Frame K n l) {a : Fin n} {v : Fin n → K}
    (ha : F.Contains (Pi.single a 1)) (hv : F.Contains v) :
    let z := ∑ b ∈ Finset.univ.erase a, edgeEntry b a (v b)
    F.proj * z.val = z.val := by
  let Z := ∑ b, edgeEntry b a (v b)
  have he (i j : Fin n) : Z.val i j = (if j = a then v i else 0) +
      (if i = a then star (v j) else 0) := by
    change (∑ b, edgeEntry b a (v b)).val i j = _
    rw [show (∑ b, edgeEntry b a (v b)).val = ∑ b, (edgeEntry b a (v b)).val from
      map_sum (HermMat.valAddHom K n) (fun b ↦ edgeEntry b a (v b)) Finset.univ]
    simp [Matrix.sum_apply, edgeEntry, Matrix.single_apply, Finset.sum_add_distrib,
      ite_and, eq_comm]
  have hfull : F.proj * Z.val = Z.val := by
    ext x y
    rw [Matrix.mul_apply, he]
    simp only [he, mul_add, mul_ite, mul_zero, Finset.sum_add_distrib]
    by_cases hy : y = a <;>
      simp [hy, (F.coordinate_iff a).mp ha, ite_mul, eq_comm,
        show (∑ i, F.proj x i * v i) = v x from congrFun hv x]
  have hz : (∑ b ∈ Finset.univ.erase a, edgeEntry b a (v b)) = Z - edgeEntry a a (v a) := by
    rw [eq_sub_iff_add_eq]
    exact Finset.sum_erase_add _ _ (Finset.mem_univ _)
  dsimp only
  rw [hz, HermMat.sub_val, Matrix.mul_sub, hfull, F.fix_edge ha ha]

/-- The orthogonal projection onto a frame, viewed as an old Hermitian matrix. -/
def Frame.projection (F : Frame K n l) : HermMat K n := ⟨F.proj, F.hermitian⟩

/-- Left fixation of a Hermitian matrix implies fixation in the Jordan product. -/
theorem jordan_fixed (P Z : HermMat K n) (h : P.val * Z.val = Z.val) : P * Z = Z := by
  have ha := congrArg conjTranspose h
  simp only [conjTranspose_mul, Z.isHermitian.eq, P.isHermitian.eq] at ha
  apply HermMat.ext
  rw [HermMat.mul_val, h, ha, ← two_smul ℝ, smul_smul]
  norm_num

/-- Left annihilation of a Hermitian matrix implies Jordan annihilation. -/
theorem jordan_annihilate (P Z : HermMat K n) (h : P.val * Z.val = 0) : P * Z = 0 := by
  have ha := congrArg conjTranspose h
  simp only [conjTranspose_mul, Z.isHermitian.eq, P.isHermitian.eq, conjTranspose_zero] at ha
  apply HermMat.ext
  simp [HermMat.mul_val, h, ha]

attribute [local instance 2000] NormedAddCommGroup.toNorm

/-- Every orthogonal frame projection has Hermitian norm at most one. -/
theorem Frame.norm_projection_le [∀ n, HermMat.StandardCase K n] (F : Frame K n l) :
    ‖F.projection‖ ≤ 1 := by
  have he : F.projection * F.projection = F.projection :=
    jordan_fixed _ _ (by simp [Frame.projection, Frame.proj, Matrix.mul_assoc,
      ← Matrix.mul_assoc F.matrixᴴ F.matrix, F.orth])
  have H := (HermMat.unitalJBLaws (𝕜 := K) (n := n)).norm_sq F.projection
  rw [he] at H
  by_contra! h
  have hn := mul_lt_mul_of_pos_left h (by linarith : 0 < ‖F.projection‖)
  nlinarith

/-- A padded discarded matrix has zero Jordan product with every column supported on the
initial frame, including a possible last diagonal component. -/
theorem Frame.discard_product (F : Frame K n l) (y : HermMat K n) (hy : y.val * F.matrix = 0)
    (Z : HermMat K (n + 1)) (hZ : principalBlockLinear Z = 0) (hv : F.Contains (columnVector Z)) :
    sandwich (oldFrame K n).matrix y * Z = 0 := by
  let Y := sandwich (oldFrame K n).matrix y
  have he : Y.val * F.withLast.matrix = 0 := by
    ext i j
    induction i using Fin.lastCases <;> induction j using Fin.lastCases
    all_goals try solve
      | simp [Y, Matrix.mul_apply, Fin.sum_univ_castSucc, oldFrame_sandwich, Frame.withLast]
    rename_i i j
    simpa [Y, Matrix.mul_apply, Fin.sum_univ_castSucc, oldFrame_sandwich, Frame.withLast] using
      congrFun (congrFun hy i) j
  have hproj : Y.val * F.withLast.proj = 0 := by
    rw [Frame.proj, ← Matrix.mul_assoc, he, Matrix.zero_mul]
  have hfix := F.fix_blocks Z (by simp [hZ]) hv
  apply jordan_annihilate
  change Y.val * Z.val = 0
  calc
    _ = Y.val * (F.withLast.proj * Z.val * F.withLast.proj) := congrArg _ hfix.symm
    _ = 0 := by rw [← Matrix.mul_assoc, ← Matrix.mul_assoc, hproj, zero_mul, zero_mul]

/-- Every matrix fixed by the initial frame has zero product with the discarded difference. -/
theorem Frame.discard_old (F : Frame K n l) (y : HermMat K n) (hy : y.val * F.matrix = 0)
    (Z : HermMat K n) (hZ : F.proj * Z.val = Z.val) : y * Z = 0 := by
  apply jordan_annihilate
  calc
    _ = y.val * (F.proj * Z.val) := congrArg _ hZ.symm
    _ = 0 := by
      rw [← Matrix.mul_assoc, Frame.proj, ← Matrix.mul_assoc, hy, Matrix.zero_mul, zero_mul]

omit [Algebra ℝ K] [StarModule ℝ K] in
/-- Each column of the initial frame is fixed by its orthogonal projection. -/
theorem Frame.proj_idempotent (F : Frame K n l) : F.proj * F.proj = F.proj := by
  simp [Frame.proj, Matrix.mul_assoc, ← Matrix.mul_assoc F.matrixᴴ F.matrix, F.orth]

/-- The enlarged frame fixes the old input compressed to that frame and padded with zero. -/
theorem Frame.fix_padded_compression (F : Frame K n l) (x : HermMat K n) :
    let U := sandwich (oldFrame K n).matrix (F.compress x)
    F.withLast.proj * U.val * F.withLast.proj = U.val := by
  apply F.fix_blocks
  · rw [principal_old, F.compress_val, ← Matrix.mul_assoc, ← Matrix.mul_assoc, F.proj_idempotent]
  · have he : columnVector (sandwich (oldFrame K n).matrix (F.compress x)) = 0 :=
      funext fun _ ↦ old_column_zero _ _
    simp [Frame.Contains, he]

end AlmostIdempotent.N2.ColumnCompression
