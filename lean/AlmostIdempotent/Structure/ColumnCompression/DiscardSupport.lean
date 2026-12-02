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

end AlmostIdempotent.N2.ColumnCompression
