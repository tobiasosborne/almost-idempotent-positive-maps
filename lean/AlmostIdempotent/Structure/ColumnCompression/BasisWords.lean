/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.EntryBasis
public import AlmostIdempotent.Structure.ColumnCompression.Presentation
public import AlmostIdempotent.Structure.ColumnCompression.Seed
public import AlmostIdempotent.Structure.ColumnCompression.Target

/-!
# Evaluation of the anchored basis words

## Implementation notes

Conjugation along the source frame sends each prescribed coordinate column to its
original anchor. The raw formula can therefore be evaluated on the anchor entries
before measuring any product defect.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {n l k : ℕ}

/-- Two coordinate columns of a frame carry their oriented edge to the original edge. -/
theorem sandwich_edge_coordinates (U : Matrix (Fin n) (Fin l) K)
    (a b : Fin l) (i j : Fin n)
    (ha : ∀ t, U t a = if t = i then 1 else 0)
    (hb : ∀ t, U t b = if t = j then 1 else 0) (v : K) :
    sandwich U (edgeEntry a b v) = edgeEntry i j v := by
  have move (a b : Fin l) (i j : Fin n)
      (ha : ∀ t, U t a = if t = i then 1 else 0)
      (hb : ∀ t, U t b = if t = j then 1 else 0) (v : K) :
      U * single a b v * Uᴴ = single i j v := by
    ext x y
    have hu (t : Fin l) : (U * single a b v) x t = if t = b then U x a * v else 0 := by
      by_cases ht : t = b
      · subst t
        simp
      · simp [ht, mul_single_apply_of_ne _ _ _ _ _ ht]
    simp [Matrix.mul_apply, hu, conjTranspose_apply, ha, hb, single_apply, eq_comm,
      ite_mul, mul_ite, apply_ite star]
    split_ifs <;> simp_all
  apply HermMat.ext
  change U * (single a b v + _) * Uᴴ = single i j v + _
  simp [conjTranspose_single, Matrix.mul_add, Matrix.add_mul, move a b i j ha hb,
    move b a j i hb ha]

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable {d : Diagonal m e h r} [∀ n, HermMat.StandardCase K n] (D : AdaptedColumn d K)

/-- Evaluation of the raw column formula on an old edge leaves just its old image. -/
theorem raw_old_edge (re : K →ₗ[ℝ] ℝ) (i j : Fin D.n) (v : K) :
    D.raw re (edgeEntry i.castSucc j.castSucc v) = D.old (edgeEntry i j v) := by
  let X := edgeEntry i.castSucc j.castSucc v
  have hp : principalBlockLinear X = edgeEntry i j v := by
    apply HermMat.ext
    ext x y
    change (X.val x.castSucc y.castSucc) = _
    simp [X, edgeEntry, Matrix.single_apply]
  have hz (x : Fin (D.n + 1)) : X.val x (Fin.last D.n) = 0 := by
    simp [X, edgeEntry, Fin.castSucc_ne_last]
  have hzero (a b : Fin D.n) : edgeEntry a b (0 : K) = 0 := by
    apply HermMat.ext
    simp [edgeEntry]
  rw [AdaptedColumn.raw, rawColumnLinear_apply]
  change columnValue D.old (principalBlockLinear X) _ _ _ _ _ _ _ = _
  dsimp only [X] at hz
  simp [hp, hz, hzero, columnValue]

/-- On an off-diagonal column entry only its designated first- or second-depth word survives. -/
theorem raw_column_edge (re : K →ₗ[ℝ] ℝ) (i : Fin D.n) (v : K) :
    D.raw re (edgeEntry i.castSucc (Fin.last D.n) v) =
      if i = D.a then
        (4 : ℝ) • m (D.old (edgeEntry D.a D.b 1)) (m (D.old (edgeEntry D.b D.a v)) D.link)
      else (2 : ℝ) • m (D.old (edgeEntry i D.a v)) D.link := by
  let X := edgeEntry i.castSucc (Fin.last D.n) v
  have hp : principalBlockLinear X = 0 := by
    apply HermMat.ext
    ext x y
    change X.val x.castSucc y.castSucc = 0
    simp [X, edgeEntry, fun t ↦ (Fin.castSucc_ne_last t).symm]
  have hc (x : Fin D.n) : X.val x.castSucc (Fin.last D.n) = if x = i then v else 0 := by
    simp [X, edgeEntry, Matrix.single_apply, Fin.castSucc_ne_last, eq_comm]
  have hl : X.val (Fin.last D.n) (Fin.last D.n) = 0 := by
    simp [X, edgeEntry, Fin.castSucc_ne_last]
  have hz (a b : Fin D.n) : edgeEntry a b (0 : K) = 0 := by
    apply HermMat.ext
    simp [edgeEntry]
  dsimp only [X] at hc hl
  rw [AdaptedColumn.raw, rawColumnLinear_apply]
  change columnValue D.old (principalBlockLinear X) _ _ _ _ _ _ _ = _
  simp only [hp, hc, hl, apply_ite (edgeEntry _ _), hz, Finset.sum_ite_eq',
    Finset.mem_erase, Finset.mem_univ, and_true, columnValue]
  by_cases hi : i = D.a <;> simp [hi, Ne.symm]

end AlmostIdempotent.N2.ColumnCompression
