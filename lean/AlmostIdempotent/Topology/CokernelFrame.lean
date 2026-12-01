/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Topology.MatrixGrading
public import Mathlib.Analysis.InnerProductSpace.PiL2
public import Mathlib.LinearAlgebra.Matrix.Rank
public import Mathlib.Topology.Instances.Matrix
import Mathlib.Topology.Maps.Proper.Basic

/-!
# Orthogonal cokernel projections of constant-rank matrices

## Implementation notes

The projections of a fixed rank form a compact space, as the image of the
compact space of orthonormal frames. The graph of the projection onto the left
nullspace is closed there, since it is defined by a matrix multiplication equation.
-/

@[expose] public section

namespace Matrix

open Module WithLp
open scoped Matrix ComplexOrder

variable {ι κ μ : Type*} [Fintype ι] [Fintype κ] [Fintype μ]

/-- Orthonormal columns are an isometric frame in the Euclidean coordinate norm. -/
theorem orthonormal_cols_iff [DecidableEq κ] (B : Matrix ι κ ℂ) :
    Orthonormal ℂ (fun j => toLp 2 (B.col j)) ↔ Bᴴ * B = 1 := by
  rw [orthonormal_iff_ite, ← Matrix.ext_iff]
  simp only [← inner_matrix_col_col, one_apply, col, transpose_apply]

/-- Choose orthonormal columns spanning a given coordinate subspace. -/
theorem exists_orthonormal_cols (S : Submodule ℂ (ι → ℂ)) {l : ℕ} (hl : finrank ℂ S = l) :
    ∃ B : Matrix ι (Fin l) ℂ, Bᴴ * B = 1 ∧ LinearMap.range B.mulVecLin = S := by
  let e := (WithLp.linearEquiv 2 ℂ (ι → ℂ)).symm
  let S' := S.map e.toLinearMap
  have hd : finrank ℂ S' = l := (S.equivMapOfInjective _ e.injective).finrank_eq.symm.trans hl
  let v := (stdOrthonormalBasis ℂ S').reindex (finCongr hd)
  let B : Matrix ι (Fin l) ℂ := fun i j => (v j : EuclideanSpace ℂ ι) i
  have ho : Bᴴ * B = 1 := (orthonormal_cols_iff B).mp (by
    exact (S'.subtypeₗᵢ.orthonormal_comp_iff).mpr v.orthonormal)
  have hr : LinearMap.range B.mulVecLin ≤ S := by
    rw [range_mulVecLin, Submodule.span_le]
    rintro _ ⟨j, rfl⟩
    exact (Submodule.mem_map_equiv.mp (v j).property)
  have hi : Function.Injective B.mulVecLin := by
    apply Function.LeftInverse.injective (g := Bᴴ.mulVecLin)
    intro x
    change Bᴴ *ᵥ (B *ᵥ x) = x
    rw [mulVec_mulVec, ho, one_mulVec]
  refine ⟨B, ho, Submodule.eq_of_le_of_finrank_eq hr ?_⟩
  rw [LinearMap.finrank_range_of_inj hi, hl, Module.finrank_pi, Fintype.card_fin]

/-- Orthogonal projections written using two orthonormal bases of the same space coincide. -/
theorem frame_mul_conjTranspose_eq [DecidableEq κ] [DecidableEq μ]
    {B : Matrix ι κ ℂ} {C : Matrix ι μ ℂ} (hB : Bᴴ * B = 1) (hC : Cᴴ * C = 1)
    (h : LinearMap.range B.mulVecLin = LinearMap.range C.mulVecLin) : B * Bᴴ = C * Cᴴ := by
  have fixcols {α β : Type*} [Fintype α] [Fintype β] [DecidableEq α]
      (U : Matrix ι α ℂ) (V : Matrix ι β ℂ) (hu : Uᴴ * U = 1)
      (hs : LinearMap.range V.mulVecLin ≤ LinearMap.range U.mulVecLin) :
      U * Uᴴ * V = V := by
    apply Matrix.ext
    intro i j
    have hj : V.col j ∈ LinearMap.range V.mulVecLin := by
      classical
      exact ⟨Pi.single j 1, mulVec_single_one V j⟩
    obtain ⟨v, hv⟩ := hs hj
    change ((U * Uᴴ) *ᵥ V.col j) i = V.col j i
    change U *ᵥ v = V.col j at hv
    rw [← hv, mulVec_mulVec, Matrix.mul_assoc, hu, Matrix.mul_one]
  have h₁ := fixcols B C hB h.ge
  have h₂ := congrArg conjTranspose (fixcols C B hC h.le)
  calc
    B * Bᴴ = B * (Bᴴ * (C * Cᴴ)) := by simpa using congrArg (B * ·) h₂.symm
    _ = C * Cᴴ := by rw [← Matrix.mul_assoc, ← Matrix.mul_assoc, h₁]

/-- Orthogonal projection onto a coordinate subspace. -/
noncomputable def subspaceProjection (S : Submodule ℂ (ι → ℂ)) : Matrix ι ι ℂ :=
  let B := (exists_orthonormal_cols S rfl).choose
  B * Bᴴ

/-- An orthonormal basis computes the subspace projection. -/
theorem subspaceProjection_eq [DecidableEq κ] (S : Submodule ℂ (ι → ℂ))
    (B : Matrix ι κ ℂ) (hB : Bᴴ * B = 1) (h : LinearMap.range B.mulVecLin = S) :
    subspaceProjection S = B * Bᴴ :=
  frame_mul_conjTranspose_eq (exists_orthonormal_cols S rfl).choose_spec.1 hB
    ((exists_orthonormal_cols S rfl).choose_spec.2.trans h.symm)

/-- The subspace projection is self-adjoint. -/
@[simp] theorem conjTranspose_subspaceProjection (S : Submodule ℂ (ι → ℂ)) :
    (subspaceProjection S)ᴴ = subspaceProjection S := by
  simp [subspaceProjection]

/-- The subspace projection is idempotent. -/
@[simp] theorem subspaceProjection_mul_self (S : Submodule ℂ (ι → ℂ)) :
    subspaceProjection S * subspaceProjection S = subspaceProjection S := by
  obtain ⟨B, ho, he⟩ := exists_orthonormal_cols S rfl
  rw [subspaceProjection_eq _ B ho he, Matrix.mul_assoc, ← Matrix.mul_assoc Bᴴ, ho, Matrix.one_mul]

/-- The left nullspace is the Euclidean model of the cokernel. -/
noncomputable def leftNull (M : Matrix ι κ ℂ) : Submodule ℂ (ι → ℂ) :=
  LinearMap.ker Mᴴ.mulVecLin

/-- The left nullspace has the dimension of the cokernel. -/
theorem finrank_leftNull (M : Matrix ι κ ℂ) :
    finrank ℂ M.leftNull = finrank ℂ ((ι → ℂ) ⧸ LinearMap.range M.mulVecLin) := by
  have he := Mᴴ.mulVecLin.finrank_range_add_finrank_ker
  have hf := (LinearMap.range M.mulVecLin).finrank_quotient_add_finrank
  change Mᴴ.rank + finrank ℂ M.leftNull = _ at he
  change _ + M.rank = _ at hf
  rw [rank_conjTranspose] at he
  omega

/-- Rank-`l` orthogonal projections form a compact set of matrices. -/
private theorem isCompact_frameProjections (l : ℕ) :
    IsCompact ((fun B : Matrix ι (Fin l) ℂ => B * Bᴴ) '' {B | Bᴴ * B = 1}) := by
  apply IsCompact.image _ (continuous_id.matrix_mul continuous_id.matrix_conjTranspose)
  apply (isCompact_closedBall (0 : ℂ) 1).matrix.of_isClosed_subset
    (isClosed_eq (continuous_id.matrix_conjTranspose.matrix_mul continuous_id) continuous_const)
  intro B hB i j
  have h := (orthonormal_cols_iff B).mpr hB
  simpa [h.norm_eq_one] using (PiLp.norm_apply_le (toLp 2 (B.col j)) i)

/-- An orthonormal family spanning the required number of null directions exhausts the left
nullspace. -/
private theorem range_eq_leftNull_of_frame [DecidableEq μ] (M : Matrix ι κ ℂ)
    (B : Matrix ι μ ℂ) (hB : Bᴴ * B = 1) (h : Mᴴ * B = 0)
    (hd : finrank ℂ M.leftNull = Fintype.card μ) : LinearMap.range B.mulVecLin = M.leftNull := by
  apply Submodule.eq_of_le_of_finrank_eq
  · rintro _ ⟨v, rfl⟩
    change Mᴴ *ᵥ (B *ᵥ v) = 0
    rw [mulVec_mulVec, h, zero_mulVec]
  · have hinj : Function.Injective B.mulVecLin := by
      apply Function.LeftInverse.injective (g := Bᴴ.mulVecLin)
      intro v
      change Bᴴ *ᵥ (B *ᵥ v) = v
      rw [mulVec_mulVec, hB, one_mulVec]
    rw [LinearMap.finrank_range_of_inj hinj, Module.finrank_pi, hd]

/-- Continuity of the orthogonal cokernel projection in a constant-rank family. -/
theorem continuous_subspaceProjection_leftNull {Y : Type*} [TopologicalSpace Y]
    (M : Y → Matrix ι κ ℂ) (hM : Continuous M) {l : ℕ}
    (hd : ∀ x, finrank ℂ (M x).leftNull = l) :
    Continuous fun x => subspaceProjection (M x).leftNull := by
  let S := (fun B : Matrix ι (Fin l) ℂ => B * Bᴴ) '' {B | Bᴴ * B = 1}
  have hmem (x : Y) : subspaceProjection (M x).leftNull ∈ S := by
    obtain ⟨B, hB, he⟩ := exists_orthonormal_cols _ (hd x)
    exact ⟨B, hB, (subspaceProjection_eq _ B hB he).symm⟩
  let f (x : Y) : S := ⟨_, hmem x⟩
  suffices Continuous f from continuous_subtype_val.comp this
  have : CompactSpace S := isCompact_iff_compactSpace.mp (isCompact_frameProjections l)
  apply continuous_of_isClosed_graph
  have he : f.graph = {v : Y × S | (M v.1)ᴴ * v.2.val = 0} := by
    ext ⟨x, Q⟩
    change f x = Q ↔ (M x)ᴴ * Q.val = 0
    obtain ⟨B, hB, hQ⟩ := Q.property
    constructor
    · rintro rfl
      obtain ⟨C, hC, h⟩ := exists_orthonormal_cols _ (hd x)
      have hz : (M x)ᴴ * C = 0 := by
        ext i j
        have hmem : C.col j ∈ LinearMap.range C.mulVecLin :=
          ⟨Pi.single j 1, mulVec_single_one C j⟩
        rw [h] at hmem
        exact congrFun (show (M x)ᴴ *ᵥ C.col j = 0 from hmem) i
      change (M x)ᴴ * subspaceProjection _ = 0
      rw [subspaceProjection_eq _ C hC h, ← Matrix.mul_assoc, hz, Matrix.zero_mul]
    · intro hz
      have h : (M x)ᴴ * B = 0 := by
        simpa [← hQ, Matrix.mul_assoc, hB] using congrArg (· * B) hz
      apply Subtype.ext
      exact (subspaceProjection_eq _ B hB
        (range_eq_leftNull_of_frame _ _ hB h (by simpa using hd x))).trans hQ
  rw [he]
  exact isClosed_eq ((hM.comp continuous_fst).matrix_conjTranspose.matrix_mul
    (continuous_subtype_val.comp continuous_snd)) continuous_const

/-- A frame in the left nullspace is complete as soon as its dimensions agree. -/
theorem subspaceProjection_leftNull_eq [DecidableEq μ] (M : Matrix ι κ ℂ)
    (B : Matrix ι μ ℂ) (hB : Bᴴ * B = 1) (h : Mᴴ * B = 0)
    (hd : finrank ℂ M.leftNull = Fintype.card μ) :
    subspaceProjection M.leftNull = B * Bᴴ :=
  subspaceProjection_eq _ B hB (range_eq_leftNull_of_frame M B hB h hd)

/-- The projection onto a sign transform of the left nullspace is conjugated by the row signs. -/
theorem subspaceProjection_leftNull_twist [DecidableEq ι] [DecidableEq κ]
    (a : ι → Bool) (b : κ → Bool) (M : Matrix ι κ ℂ)
    (hd : finrank ℂ (gradeTwist a b M).leftNull = finrank ℂ M.leftNull) :
    subspaceProjection (gradeTwist a b M).leftNull =
      gradeTwist a a (subspaceProjection M.leftNull) := by
  obtain ⟨B, hB, he⟩ := exists_orthonormal_cols M.leftNull rfl
  have hz : Mᴴ * B = 0 := by
    ext i j
    have hj : B.col j ∈ LinearMap.range B.mulVecLin := ⟨Pi.single j 1, mulVec_single_one B j⟩
    rw [he] at hj
    exact congrFun (show Mᴴ *ᵥ B.col j = 0 from hj) i
  have cancel {η : Type*} (H : Matrix ι η ℂ) :
      gradeInvolution ℂ a * (gradeInvolution ℂ a * H) = H := by simp [← Matrix.mul_assoc]
  have hB' : (gradeInvolution ℂ a * B)ᴴ * (gradeInvolution ℂ a * B) = 1 := by
    simp [Matrix.mul_assoc, cancel, hB]
  rw [subspaceProjection_leftNull_eq _ _ hB' (by simp [gradeTwist, Matrix.mul_assoc, cancel, hz])
    (by simpa using hd), subspaceProjection_eq _ B hB he]
  simp [gradeTwist, Matrix.mul_assoc]

end Matrix
