/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.InitialBlocks.Coefficients
public import AlmostIdempotent.Jordan.Models.Instances

/-!
# The six Hermitian matrix components

## Implementation notes

The off-diagonal entries use the upper-triangular orientation 01, 12, 02. Keeping the two
endpoints as arguments makes the reverse product identities consequences of Hermitian symmetry.
-/

@[expose] public section

namespace AlmostIdempotent.N2.TriangleMatrix

variable (K : Type) [NonAssocRing K] [StarRing K] [Module ℝ K] [StarModule ℝ K]

/-- Diagonal matrix unit. -/
noncomputable def diag (i : Fin 3) : HermMat K 3 :=
  ⟨Matrix.single i i 1, by simp [Matrix.IsHermitian]⟩

/-- Hermitian matrix supported on the two orientations of an edge. -/
noncomputable def edge (i j : Fin 3) : K →ₗ[ℝ] HermMat K 3 where
  toFun a := ⟨Matrix.single i j a + Matrix.single j i (star a), by
    simp [Matrix.IsHermitian, add_comm]⟩
  map_add' a b := by
    apply HermMat.ext
    ext s t
    simp [Matrix.single_apply, add_add_add_comm, ite_add_zero]
  map_smul' c a := by
    apply HermMat.ext
    ext s t
    simp [Matrix.single_apply, smul_add, smul_ite]

variable {K}

/-- Reversing the orientation conjugates the edge coefficient. -/
theorem edge_swap (i j : Fin 3) (a : K) : edge K j i (star a) = edge K i j a := by
  apply HermMat.ext
  simp [edge, add_comm]

/-- Diagonal units multiply as orthogonal idempotents. -/
theorem diag_mul (i j : Fin 3) :
    diag K i * diag K j = if i = j then diag K i else 0 := by
  split_ifs with h
  · subst j
    apply HermMat.ext
    simp [diag, HermMat.mul_val, ← two_smul ℝ]
  · apply HermMat.ext
    simp [diag, h, Ne.symm h]

/-- A diagonal unit acts by one half on an incident edge and vanishes on a disjoint edge. -/
theorem diag_edge (i j k : Fin 3) (hjk : j ≠ k) (a : K) :
    diag K i * edge K j k a = if i = j ∨ i = k then (2⁻¹ : ℝ) • edge K j k a else 0 := by
  rcases eq_or_ne i j with rfl | hij <;> rcases eq_or_ne i k with rfl | hik <;>
    first | contradiction | apply HermMat.ext
  all_goals simp_all [diag, edge, Matrix.mul_add, Matrix.add_mul, add_comm, ne_comm]

/-- Two consecutive edges multiply along their path with the factor one half. -/
theorem edge_path {i j k : Fin 3} (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k) (a b : K) :
    edge K i j a * edge K j k b = (2⁻¹ : ℝ) • edge K i k (a * b) := by
  apply HermMat.ext
  simp [edge, Matrix.mul_add, Matrix.add_mul, hij, hjk, hik, Ne.symm hij, Ne.symm hjk, Ne.symm hik]

variable {n : ℕ} {P : Product (ApproxHurwitz.V n)} [HermMat.StandardCase K 3]
variable (F : TriangleCoefficients P K)

/-- The square on a single edge has equal diagonal coefficients given by the Euclidean length. -/
theorem edge_square {i j : Fin 3} (hij : i ≠ j) (x : ApproxHurwitz.V n) :
    edge K i j (F.coord x) * edge K i j (F.coord x) = ‖x‖ ^ 2 • (diag K i + diag K j) := by
  have h₁ := F.left x 1
  have h₂ := F.right x 1
  simp only [one_mul, mul_one] at h₁ h₂
  apply HermMat.ext
  rw [HermMat.square_val]
  simp [edge, diag, Matrix.add_mul, Matrix.mul_add, hij, Ne.symm hij, h₁, h₂, smul_add, add_comm]

end AlmostIdempotent.N2.TriangleMatrix
