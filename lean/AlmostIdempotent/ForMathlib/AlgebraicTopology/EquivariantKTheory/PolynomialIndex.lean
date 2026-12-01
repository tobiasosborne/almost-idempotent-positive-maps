/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.AlgebraicTopology.EquivariantKTheory.CharacterCount
public import AlmostIdempotent.ForMathlib.AlgebraicTopology.EquivariantKTheory.ProjectionClutch
import AlmostIdempotent.Topology.BlockCokernelFrame
import AlmostIdempotent.Topology.InteriorPresentation

/-!
# One complex coordinate of equivariant index descent

## Implementation notes

The positive parameter dimension supplies a boundary fiber on which the full interior
cokernel has dimension `2 * k * shift`. Its invariant sector there has dimension
`k * shift`. Both counts include multiplicities.
-/

@[expose] public section

namespace EquivariantKTheory.PolynomialLoop

open Matrix Module

variable {d k : ℕ} {s t : Fin k → Bool} (P : PolynomialLoop (d + 1) k s t)

/-- The interior cokernel has a continuous orthogonal projection in an ambient
graded space. Its boundary frame is balanced and its central invariant sector
has dimension `invariantZeros`. -/
theorem exists_cokernelProjection :
    ∃ (n l : ℕ) (a : Fin n → Bool) (Q : DiskProjection (d + 1) n a)
      (center boundary : GradedFrame a l),
      Q.matrix 0 = center.projection ∧
      (∀ x, ‖x‖ = 1 → Q.matrix x = boundary.projection) ∧
      signWeight boundary.grade center.grade = (P.invariantZeros : ℤ) - k * P.shift := by
  let I := Fin k × Fin P.interiorLength
  let e := Fintype.equivFin (I ⊕ I)
  let a := sectorGrade ∘ e.symm
  let M := P.interiorPresentation
  let Q : DiskProjection (d + 1) (Fintype.card (I ⊕ I)) a :=
    { matrix := fun x => reindex e e (subspaceProjection (M x).leftNull)
      continuousOn := by
        rw [continuousOn_iff_continuous_domRestrict]
        exact (continuous_subspaceProjection_leftNull
          (fun x : Metric.closedBall (0 : Fin (d + 1) → ℂ) 1 => M x)
          P.continuousOn_interiorPresentation.continuous_domRestrict
          (fun x => P.finrank_interiorPresentation_leftNull x (by simpa using x.property))
          ).matrix_reindex e e
      selfAdjoint := fun x _ => by simp [reindex_apply, conjTranspose_submatrix]
      idempotent := fun x _ => by simp [reindex_apply]
      equivariant := by
        intro x hx i j
        have he : M (-x) = gradeTwist sectorGrade sectorGrade (M x) :=
          P.interiorPresentation_neg x hx
        have hd : finrank ℂ (M (-x)).leftNull = finrank ℂ (M x).leftNull :=
          (P.finrank_interiorPresentation_leftNull _ (by simpa using hx)).trans
            (P.finrank_interiorPresentation_leftNull _ hx).symm
        rw [he] at hd ⊢
        rw [subspaceProjection_leftNull_twist _ _ _ hd]
        exact gradeTwist_apply _ _ _ _ _ }
  obtain ⟨A, B, h₀, hp⟩ := P.exists_center_blocks
  obtain ⟨H, h₁, hb⟩ := P.exists_boundary_block
  have hc : finrank ℂ (fromBlocks A 0 0 B).leftNull = P.interiorLength :=
    h₀ ▸ P.finrank_interiorPresentation_leftNull 0 (by simp)
  have hf : finrank ℂ (fromBlocks H 0 0 H).leftNull = P.interiorLength :=
    h₁ 1 (by simp) ▸ P.finrank_interiorPresentation_leftNull 1 (by simp)
  obtain ⟨C, hC, hc'⟩ := exists_block_cokernel_frame e A B hc
  obtain ⟨F, hF, hf'⟩ := exists_block_cokernel_frame e H H hf
  refine ⟨_, _, a, Q, C, F, ?_, ?_, ?_⟩
  · simpa only [Q, M, h₀] using hC.symm
  · intro x hx
    simpa only [Q, M, h₁ x hx] using hF.symm
  · rw [hp] at hc'
    rw [hb] at hf'
    unfold signWeight
    push_cast
    omega

/-- Radial transport of the interior polynomial cokernel gives a lower-dimensional
symbol from the boundary fiber to the central fiber. -/
theorem exists_indexSymbol :
    ∃ (l : ℕ) (T : SignSymbol (d + 1) l), T.weight = (P.invariantZeros : ℤ) - k * P.shift := by
  obtain ⟨n, l, a, Q, C, F, hC, hF, h⟩ := P.exists_cokernelProjection
  obtain ⟨T, hs, ht⟩ := Q.exists_symbol C F hC hF
  exact ⟨l, T, by simpa [SignSymbol.weight, hs, ht] using h⟩

end EquivariantKTheory.PolynomialLoop
