/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.AlgebraicTopology.EquivariantKTheory.ProjectionClutch
public import AlmostIdempotent.Topology.CokernelFrame
public import AlmostIdempotent.Topology.ParityPolynomialMatrix

/-!
# Graded frames of split polynomial cokernels

## Implementation notes

The two character spaces are indexed by the summands of a disjoint union.
Only the final frame is reindexed by `Fin`. Its positive multiplicity is the
dimension of the left nullspace of the first diagonal block.
-/

@[expose] public section

namespace EquivariantKTheory

open Matrix Module
open scoped Matrix

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- An orthonormal block frame of a block-diagonal matrix. -/
private theorem exists_split_frame (A B : Matrix ι ι ℂ) :
    ∃ (U : Matrix ι (Fin (finrank ℂ A.leftNull)) ℂ)
      (V : Matrix ι (Fin (finrank ℂ B.leftNull)) ℂ),
      let F := fromBlocks U 0 0 V
      Fᴴ * F = 1 ∧ LinearMap.range F.mulVecLin = (fromBlocks A 0 0 B).leftNull := by
  obtain ⟨U, hU, hA⟩ := exists_orthonormal_cols A.leftNull rfl
  obtain ⟨V, hV, hB⟩ := exists_orthonormal_cols B.leftNull rfl
  refine ⟨U, V, ?_, ?_⟩
  · simp [fromBlocks_conjTranspose, fromBlocks_multiply, hU, hV, fromBlocks_one]
  · ext v
    change (∃ w, fromBlocks U 0 0 V *ᵥ w = v) ↔ (fromBlocks A 0 0 B)ᴴ *ᵥ v = 0
    simp only [fromBlocks_conjTranspose, conjTranspose_zero, fromBlocks_mulVec, zero_mulVec,
      zero_add, add_zero]
    have hz : Sum.elim (Aᴴ *ᵥ (v ∘ Sum.inl)) (Bᴴ *ᵥ (v ∘ Sum.inr)) = 0 ↔
        v ∘ Sum.inl ∈ A.leftNull ∧ v ∘ Sum.inr ∈ B.leftNull := by
      constructor
      · intro h
        exact ⟨funext fun i => congrFun h (.inl i), funext fun i => congrFun h (.inr i)⟩
      · rintro ⟨h, h'⟩
        funext i
        cases i with
        | inl i => exact congrFun (show Aᴴ *ᵥ _ = 0 from h) i
        | inr i => exact congrFun (show Bᴴ *ᵥ _ = 0 from h') i
    rw [hz, ← hA, ← hB]
    constructor
    · rintro ⟨w, hw⟩
      exact ⟨⟨w ∘ Sum.inl, funext fun i => congrFun hw (.inl i)⟩,
        ⟨w ∘ Sum.inr, funext fun i => congrFun hw (.inr i)⟩⟩
    · rintro ⟨⟨u, hu⟩, ⟨v', hv⟩⟩
      refine ⟨Sum.elim u v', funext fun i => ?_⟩
      cases i with
      | inl i => exact congrFun hu i
      | inr i => exact congrFun hv i

/-- Turn the projection of two character blocks into a graded frame on finite ordinals. -/
theorem exists_block_cokernel_frame {n l : ℕ} (e : ι ⊕ ι ≃ Fin n) (A B : Matrix ι ι ℂ)
    (hl : finrank ℂ (fromBlocks A 0 0 B).leftNull = l) :
    ∃ F : GradedFrame (sectorGrade ∘ e.symm) l,
      F.projection = reindex e e (subspaceProjection (fromBlocks A 0 0 B).leftNull) ∧
      (Finset.univ.filter (fun j => F.grade j = true)).card + finrank ℂ A.leftNull = l := by
  classical
  obtain ⟨U, V, ho, hr⟩ := exists_split_frame A B
  let W := fromBlocks U 0 0 V
  change Wᴴ * W = 1 at ho
  change LinearMap.range W.mulVecLin = _ at hr
  have hi : Function.Injective W.mulVecLin := by
    apply Function.LeftInverse.injective (g := Wᴴ.mulVecLin)
    intro v
    change Wᴴ *ᵥ (W *ᵥ v) = v
    rw [mulVec_mulVec, ho, one_mulVec]
  have hc := (LinearMap.finrank_range_of_inj hi).symm.trans ((congrArg (finrank ℂ ·) hr).trans hl)
  simp only [Module.finrank_pi, Fintype.card_sum, Fintype.card_fin] at hc
  let f : Fin (finrank ℂ A.leftNull) ⊕ Fin (finrank ℂ B.leftNull) ≃ Fin l :=
    finSumFinEquiv.trans (finCongr hc)
  let g : Fin l → Bool := Sum.elim (fun _ => false) (fun _ => true) ∘ f.symm
  let F : GradedFrame (sectorGrade ∘ e.symm) l :=
    { grade := g
      basisMatrix := reindex e f W
      orthonormal := by simp [reindex_apply, conjTranspose_submatrix, ho]
      homogeneous := by
        intro i j
        change sectorGrade (e.symm i) ≠ Sum.elim _ _ (f.symm j) → W (e.symm i) (f.symm j) = 0
        cases e.symm i <;> cases f.symm j <;> simp [sectorGrade, W] }
  refine ⟨F, ?_, ?_⟩
  · rw [subspaceProjection_eq _ W ho hr]
    simp [F, GradedFrame.projection, reindex_apply, conjTranspose_submatrix]
  · have hs : ∑ j : Fin l, (if g j = true then 1 else 0 : ℕ) = finrank ℂ B.leftNull := by
      rw [← f.sum_comp]
      simp [g, Fintype.sum_sum_type]
    change (Finset.univ.filter (fun j => g j = true)).card + _ = _
    simpa [add_comm, ← hc] using congrArg (· + finrank ℂ A.leftNull) hs

end EquivariantKTheory
