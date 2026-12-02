/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnFormula

/-!
# Exact source products at the two incident diagonal units

## Implementation notes

The doubled Jordan product is the anticommutator. Multiplication of single entries
therefore computes every product with the real link without choosing scalar coordinates.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {n l k : ℕ}

omit [Algebra ℝ K] [StarModule ℝ K] in
/-- The diagonal projection is the single matrix at the corresponding index. -/
theorem diagonalEntry_val (j : Fin n) : (diagonalEntry (K := K) j).val = single j j 1 := by
  ext x y
  by_cases h : x = y
  · subst y
    simp [diagonalEntry, single_apply, eq_comm]
  · simp [diagonalEntry, h, show ¬ (j = x ∧ j = y) by grind]

/-- Matrix form of a doubled source product. -/
theorem double_val (X Y : HermMat K n) :
    ((2 : ℝ) • (X * Y)).val = X.val * Y.val + Y.val * X.val := by
  rw [HermMat.smul_val, HermMat.mul_val, smul_smul]
  norm_num

/-- The diagonal projection squares to itself. -/
theorem diagonalEntry_sq (i : Fin n) :
    diagonalEntry (K := K) i * diagonalEntry i = diagonalEntry i := by
  apply HermMat.ext
  rw [HermMat.mul_val, diagonalEntry_val, single_mul_single_same, mul_one, ← two_smul ℝ,
    smul_smul]
  norm_num

/-- A real link squares to the sum of its diagonal endpoints. -/
theorem real_edge_sq (i j : Fin n) (hij : i ≠ j) :
    edgeEntry (K := K) i j 1 * edgeEntry i j 1 = diagonalEntry i + diagonalEntry j := by
  apply HermMat.ext
  rw [HermMat.mul_val, ← two_smul ℝ, smul_smul]
  norm_num only [inv_mul_cancel_of_invertible, one_smul]
  simp [edgeEntry, Matrix.mul_add, Matrix.add_mul, single_mul_single_of_ne _ _ _ _ hij,
    single_mul_single_of_ne _ _ _ _ hij.symm, single_mul_single_same, diagonalEntry_val, add_comm]

/-- Both incident diagonal units multiply the link to itself in the doubled table. -/
theorem double_incident_diagonal (i j : Fin n) (hij : i ≠ j) :
    (2 : ℝ) • (edgeEntry (K := K) i j 1 * diagonalEntry i) = edgeEntry i j 1 ∧
    (2 : ℝ) • (edgeEntry (K := K) i j 1 * diagonalEntry j) = edgeEntry i j 1 := by
  constructor <;> apply HermMat.ext <;> rw [double_val, diagonalEntry_val] <;>
    simp [edgeEntry, Matrix.mul_add, Matrix.add_mul, single_mul_single_of_ne _ _ _ _ hij,
      single_mul_single_of_ne _ _ _ _ hij.symm, single_mul_single_same, add_comm]

/-- Linking an old incident edge to the last line conjugates its upper-entry phase. -/
theorem double_incident_edge (i j p : Fin n) (hij : i ≠ j) (hip : i ≠ p) (hjp : j ≠ p)
    (v : K) :
    (2 : ℝ) • (edgeEntry i j (1 : K) * edgeEntry i p v) = edgeEntry p j (star v) := by
  apply HermMat.ext
  rw [double_val]
  simp [edgeEntry, Matrix.mul_add, Matrix.add_mul, single_mul_single_of_ne _ _ _ _ hij,
    single_mul_single_of_ne _ _ _ _ hij.symm, single_mul_single_of_ne _ _ _ _ hip,
    single_mul_single_of_ne _ _ _ _ hip.symm, single_mul_single_of_ne _ _ _ _ hjp,
    single_mul_single_of_ne _ _ _ _ hjp.symm, single_mul_single_same, add_comm]

omit [Algebra ℝ K] [StarModule ℝ K] in
/-- Reversing the orientation conjugates the coefficient of an edge. -/
theorem edgeEntry_reverse (i j : Fin n) (v : K) :
    edgeEntry j i (star v) = edgeEntry i j v := by
  apply HermMat.ext
  simp [edgeEntry, add_comm]

/-- Every old matrix with vanishing last column annihilates the final diagonal. -/
theorem old_mul_last (X : HermMat K (n + 1)) (hX : ∀ i, X.val i (Fin.last n) = 0) :
    X * diagonalEntry (Fin.last n) = 0 := by
  apply HermMat.ext
  have hr (i : Fin (n + 1)) : X.val (Fin.last n) i = 0 := by
    rw [← X.isHermitian.apply, hX, star_zero]
  ext i j
  rw [HermMat.mul_val, diagonalEntry_val, HermMat.zero_val]
  simp [Matrix.mul_apply, single_apply, mul_ite, ite_mul, ite_and, hX, hr]

end AlmostIdempotent.N2.ColumnCompression
