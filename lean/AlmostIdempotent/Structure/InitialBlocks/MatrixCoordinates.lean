/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.InitialBlocks.MatrixNorm

/-!
# Coordinate maps on rank-three Hermitian matrices

## Implementation notes

The six components are ordered as in `TriangleGrid.letter`. Summing the same linear maps
with arbitrary diagonal vectors and off-diagonal maps gives the ambient coordinate map.
-/

@[expose] public section

namespace AlmostIdempotent.N2.TriangleMatrix

variable {K : Type} [NonAssocRing K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
variable [HermMat.StandardCase K 3] {n : ℕ} {P : Product (ApproxHurwitz.V n)}
variable (F : TriangleCoefficients P K)

/-- Row index for each of the three upper entries. -/
def row : Fin 3 → Fin 3 := ![0, 1, 0]

/-- Column index for each of the three upper entries. -/
def col : Fin 3 → Fin 3 := ![1, 2, 2]

/-- The selected upper entries avoid the diagonal. -/
theorem row_ne_col (j : Fin 3) : row j ≠ col j := by fin_cases j <;> decide

/-- Linear map reading one coefficient in a matrix. -/
def entry (i j : Fin 3) : HermMat K 3 →ₗ[ℝ] K where
  toFun x := x.val i j
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

omit [HermMat.StandardCase K 3] in
/-- Evaluation of the coefficient map. -/
@[simp] theorem entry_apply (i j : Fin 3) (x : HermMat K 3) : entry i j x = x.val i j := rfl

variable {A : Type*} [AddCommGroup A] [Module ℝ A]

/-- List the six contributions to the image of a matrix under a linear coordinate map. -/
noncomputable def contributions (p : Fin 3 → A) (t : Fin 3 → K →ₗ[ℝ] A) :
    Fin 6 → HermMat K 3 →ₗ[ℝ] A :=
  let D i := (LinearMap.toSpanSingleton ℝ A (p i)).comp (F.re.comp (entry i i))
  let E j := (t j).comp (entry (row j) (col j))
  ![D 0, D 1, D 2, E 0, E 1, E 2]

/-- The map defined by specifying the images of the diagonal units and all pure edges. -/
noncomputable def assemble (p : Fin 3 → A) (t : Fin 3 → K →ₗ[ℝ] A) :
    HermMat K 3 →ₗ[ℝ] A := ∑ u, contributions F p t u

/-- The six source coordinate projections. -/
noncomputable def pieces : Fin 6 → Module.End ℝ (HermMat K 3) :=
  contributions F (diag K) (fun j ↦ edge K (row j) (col j))

/-- The six projections sum to the original Hermitian matrix. -/
theorem sum_pieces (x : HermMat K 3) : ∑ u, pieces F u x = x := by
  apply HermMat.ext
  ext i j
  rw [Fin.sum_univ_succ]
  fin_cases i <;> fin_cases j <;>
    simp [Fin.sum_univ_succ, pieces, contributions, row, col, edge, diag,
      F.fixed _ (x.isHermitian.apply _ _), x.isHermitian.apply]

/-- Values of the assembled map on the unit, individual diagonal units and pure edges. -/
theorem assemble_values (p : Fin 3 → A) (t : Fin 3 → K →ₗ[ℝ] A) :
    assemble F p t 1 = ∑ i, p i ∧ (∀ i, assemble F p t (diag K i) = p i) ∧
      ∀ j a, assemble F p t (edge K (row j) (col j) a) = t j a := by
  constructor
  · simp [assemble, contributions, row, col, F.re_one, Fin.sum_univ_succ]
  constructor
  · intro i
    fin_cases i <;> simp [assemble, contributions, row, col, diag, F.re_one,
      Fin.sum_univ_succ]
  · intro j a
    fin_cases j <;> simp [assemble, contributions, row, col, edge,
      Fin.sum_univ_succ]

end AlmostIdempotent.N2.TriangleMatrix
