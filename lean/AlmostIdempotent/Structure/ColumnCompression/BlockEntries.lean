/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.EntryBasis
public import AlmostIdempotent.Structure.ColumnCompression.Presentation
public import AlmostIdempotent.Structure.ColumnCompression.BasisNorms
public import AlmostIdempotent.Structure.ColumnCompression.UnitProducts
public import AlmostIdempotent.Structure.ColumnCompression.Target

/-!
# Block entries in the enlarged source frame

## Implementation notes

The last coordinate is fixed by the enlarged rectangular frame. Compression therefore
conjugates the principal block and multiplies the old part of the last column by the frame.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {n l k : ℕ}

/-- The enlarged sandwich acts separately on the old block, the column, and the last diagonal. -/
theorem Frame.sandwich_blocks (F : Frame K n l) (X : HermMat K (l + 1)) :
    let Y := sandwich F.withLast.matrix X
    principalBlockLinear Y = sandwich F.matrix (principalBlockLinear X) ∧
    (∀ i : Fin n, Y.val i.castSucc (Fin.last n) =
      ∑ a : Fin l, F.matrix i a * X.val a.castSucc (Fin.last l)) ∧
    Y.val (Fin.last n) (Fin.last n) = X.val (Fin.last l) (Fin.last l) := by
  dsimp only
  constructor
  · apply HermMat.ext
    ext i j
    change (F.withLast.matrix * X.val * F.withLast.matrixᴴ) i.castSucc j.castSucc = _
    simp [sandwich, principalBlockLinear, Frame.withLast, Matrix.mul_apply,
      Fin.sum_univ_castSucc, conjTranspose_apply]
    rfl
  constructor
  · intro i
    simp [sandwich, Frame.withLast, Matrix.mul_apply, Fin.sum_univ_castSucc, conjTranspose_apply]
  · simp [sandwich, Frame.withLast, Matrix.mul_apply, Fin.sum_univ_castSucc, conjTranspose_apply]

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} {d : Diagonal m e h r}
variable [∀ n, HermMat.StandardCase K n] (D : AdaptedColumn d K)

/-- A block-diagonal source matrix evaluates at its prescribed old and new representatives. -/
theorem raw_framed_block (re : K →ₗ[ℝ] ℝ) (F : Frame K D.n l) (X : HermMat K (l + 1))
    (hc : ∀ i : Fin l, X.val i.castSucc (Fin.last l) = 0) :
    D.raw re (sandwich F.withLast.matrix X) =
      D.old (sandwich F.matrix (principalBlockLinear X)) +
        re (X.val (Fin.last l) (Fin.last l)) • d.p {D.j} := by
  obtain ⟨hp, hcol, hlast⟩ := F.sandwich_blocks X
  simp only [hc, mul_zero, Finset.sum_const_zero] at hcol
  have hz (a b : Fin D.n) : edgeEntry a b (0 : K) = 0 := by
    apply HermMat.ext
    simp [edgeEntry]
  rw [AdaptedColumn.raw, rawColumnLinear_apply]
  change columnValue D.old (principalBlockLinear _) _ _ _ _ _ _ _ = _
  simp only [hp, hcol, hz, Finset.sum_const_zero, hlast, columnValue, map_zero,
    LinearMap.zero_apply, smul_zero, add_zero]

omit [∀ n, HermMat.StandardCase K n] [StarModule ℝ K] in
/-- The entire final column of an old entry vanishes. -/
theorem ScalarBasis.old_last (B : ScalarBasis K k) (u : Entry l k) (hu : u.val.2.1.val < l)
    (i : Fin (l + 1)) : (B.entry u).val i (Fin.last l) = 0 := by
  have ha : u.val.1.val ≤ u.val.2.1.val :=
    u.property.elim (fun h ↦ le_of_lt h) (fun h ↦ (congrArg Fin.val h.1).le)
  have h₁ : Fin.last l ≠ u.val.1 := fun h ↦ by
    have := congrArg Fin.val h
    change l = _ at this
    omega
  have h₂ : Fin.last l ≠ u.val.2.1 := fun h ↦ by
    have := congrArg Fin.val h
    change l = _ at this
    omega
  apply B.injective
  simp [B.embed_entry, entryMatrix, h₁, h₂]

omit [∀ n, HermMat.StandardCase K n] [StarModule ℝ K] in
/-- The basis letter whose row is the new vertex is its real diagonal projection. -/
theorem ScalarBasis.last_entry (B : ScalarBasis K k) (u : Entry l k) (hu : u.val.1.val = l) :
    B.entry u = diagonalEntry (Fin.last l) := by
  have ha : u.val.1 = Fin.last l := Fin.ext hu
  have hb : u.val.1 = u.val.2.1 := by
    rcases u.property with h | h
    · exact False.elim (by have := Fin.le_last u.val.2.1; omega)
    · exact h.1
  rw [ScalarBasis.entry, ite_eq_left hb, ha]

/-- The final diagonal projection evaluates exactly at the new partial diagonal sum. -/
theorem raw_framed_last (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1) (F : Frame K D.n l) :
    D.raw re (sandwich F.withLast.matrix (diagonalEntry (Fin.last l))) = d.p {D.j} := by
  let X := diagonalEntry (K := K) (Fin.last l)
  have hc (i : Fin l) : X.val i.castSucc (Fin.last l) = 0 := by
    simp [X, diagonalEntry, Fin.castSucc_ne_last]
  have hp : principalBlockLinear X = 0 := by
    apply HermMat.ext
    ext i j
    change X.val i.castSucc j.castSucc = 0
    by_cases hij : i = j <;> simp [X, diagonalEntry, hij, Fin.castSucc_ne_last]
  change D.raw re (sandwich _ X) = _
  rw [raw_framed_block D re F X hc, hp]
  simp [X, diagonalEntry, hr]

omit [∀ n, HermMat.StandardCase K n] in
/-- Multiplication of two matrices supported on the old block keeps the same support and
multiplies their old compressions. -/
theorem old_block_mul (X Y : HermMat K (l + 1))
    (hX : ∀ i, X.val i (Fin.last l) = 0) (hY : ∀ i, Y.val i (Fin.last l) = 0) :
    (∀ i, (X * Y).val i (Fin.last l) = 0) ∧
    principalBlockLinear (X * Y) = principalBlockLinear X * principalBlockLinear Y := by
  constructor
  · intro i
    simp [HermMat.mul_val, Matrix.mul_apply, hY, hX]
  · apply HermMat.ext
    ext i j
    change (X * Y).val i.castSucc j.castSucc = _
    simp [HermMat.mul_val, principalBlockLinear, Matrix.mul_apply, Fin.sum_univ_castSucc, hX, hY]
    rfl

omit [Algebra ℝ K] [StarModule ℝ K] [∀ n, HermMat.StandardCase K n] in
/-- A fixed anchor column in an orthonormal frame also fixes its coordinate row. -/
theorem Frame.anchor_row (F : Frame K n l) (j : Fin l) (a : Fin n)
    (hj : ∀ i, F.matrix i j = if i = a then 1 else 0) (v : Fin l) :
    F.matrix a v = if v = j then 1 else 0 := by
  have H := congrFun (congrFun F.orth j) v
  simpa [Matrix.mul_apply, conjTranspose_apply, hj, apply_ite star, ite_mul,
    Matrix.one_apply, eq_comm] using H

omit [Algebra ℝ K] [StarModule ℝ K] [∀ n, HermMat.StandardCase K n] in
/-- Each oriented single entry conjugates to a product of two frame coefficients. -/
theorem sandwich_single_apply (U : Matrix (Fin n) (Fin l) K)
    (i j : Fin l) (v : K) (x y : Fin n) :
    (U * single i j v * Uᴴ) x y = U x i * v * star (U y j) := by
  have he (t : Fin l) : (U * single i j v) x t = if t = j then U x i * v else 0 := by
    by_cases ht : t = j
    · subst t
      simp
    · simp [ht, mul_single_apply_of_ne _ _ _ _ _ ht]
  simp [Matrix.mul_apply, he, ite_mul, conjTranspose_apply]

/-- A non-anchor column entry evaluates to the doubled product of the corresponding
oriented old edge and the link, in the original target. -/
theorem raw_framed_column_edge (re : K →ₗ[ℝ] ℝ) (F : Frame K D.n l)
    (j i : Fin l) (hij : i ≠ j) (hj : ∀ t, F.matrix t j = if t = D.a then 1 else 0)
    (v : K) :
    D.raw re (sandwich F.withLast.matrix (edgeEntry i.castSucc (Fin.last l) v)) =
      (2 : ℝ) • m (D.old (sandwich F.matrix (edgeEntry i j v))) D.link := by
  let X := edgeEntry i.castSucc (Fin.last l) v
  let Y := sandwich F.withLast.matrix X
  have hc (p : Fin l) : X.val p.castSucc (Fin.last l) = if i = p then v else 0 := by
    simp [X, edgeEntry, Matrix.single_apply, Fin.castSucc_ne_last]
  have hp : principalBlockLinear X = 0 := by
    apply HermMat.ext
    ext x y
    change X.val x.castSucc y.castSucc = 0
    simp [X, edgeEntry, fun t ↦ (Fin.castSucc_ne_last t).symm]
  obtain ⟨hb, hcol, hlast⟩ := F.sandwich_blocks X
  change principalBlockLinear Y = _ at hb
  rw [hp, map_zero] at hb
  have hz (x : Fin D.n) : Y.val x.castSucc (Fin.last D.n) = F.matrix x i * v := by
    rw [show Y.val x.castSucc (Fin.last D.n) = _ from hcol x]
    simp [hc, mul_ite]
  have hall : Y.val (Fin.last D.n) (Fin.last D.n) = 0 := by
    rw [show Y.val (Fin.last D.n) (Fin.last D.n) = _ from hlast]
    simp [X, edgeEntry, Fin.castSucc_ne_last]
  have ha : F.matrix D.a i = 0 := by simp [F.anchor_row j D.a hj, hij]
  have he : (∑ p ∈ Finset.univ.erase D.a, edgeEntry p D.a (F.matrix p i * v)) =
      sandwich F.matrix (edgeEntry i j v) := by
    apply HermMat.ext
    rw [show (∑ p ∈ Finset.univ.erase D.a, edgeEntry p D.a (F.matrix p i * v)).val =
        ∑ p ∈ Finset.univ.erase D.a, (edgeEntry p D.a (F.matrix p i * v)).val from
      map_sum (HermMat.valAddHom K D.n) _ _]
    ext x y
    simp only [Matrix.sum_apply, edgeEntry, Matrix.add_apply, conjTranspose_single,
      sandwich, LinearMap.coe_mk, AddHom.coe_mk, Matrix.mul_add, Matrix.add_mul,
      sandwich_single_apply, Finset.sum_add_distrib, Matrix.single_apply]
    by_cases hx : x = D.a <;> by_cases hy : y = D.a <;>
      simp [hx, hy, hj, ha, eq_comm]
  have hezero : edgeEntry D.b D.a (0 : K) = 0 := by
    apply HermMat.ext
    simp [edgeEntry]
  change D.raw re Y = _
  rw [AdaptedColumn.raw, rawColumnLinear_apply]
  change columnValue D.old (principalBlockLinear Y) _ _ _ _ _ _ _ = _
  simp [hb, hall, hz, ha, he, hezero, columnValue]

omit [∀ n, HermMat.StandardCase K n] in
/-- Conjugating a fixed coordinate diagonal gives the original anchor projection. -/
theorem sandwich_diagonal_coordinate (F : Frame K n l) (j : Fin l) (a : Fin n)
    (hj : ∀ i, F.matrix i j = if i = a then 1 else 0) :
    sandwich F.matrix (diagonalEntry j) = diagonalEntry a := by
  apply HermMat.ext
  ext x y
  change (F.matrix * (diagonalEntry (K := K) j).val * F.matrixᴴ) x y = _
  rw [diagonalEntry_val, diagonalEntry_val, sandwich_single_apply]
  by_cases hx : x = a <;> by_cases hy : y = a <;> simp [hx, hy, hj, single_apply] <;> grind

omit [∀ n, HermMat.StandardCase K n] in
/-- Compressing an embedded old diagonal recovers that diagonal. -/
theorem principal_diagonal (i : Fin l) :
    principalBlockLinear (diagonalEntry (K := K) i.castSucc) = diagonalEntry i := by
  apply HermMat.ext
  ext x y
  change (diagonalEntry i.castSucc).val x.castSucc y.castSucc = _
  simp [diagonalEntry_val, single_apply]

omit [∀ n, HermMat.StandardCase K n] in
/-- Compressing an embedded old edge recovers its oriented coefficient unchanged. -/
theorem principal_edge (i j : Fin l) (v : K) :
    principalBlockLinear (edgeEntry i.castSucc j.castSucc v) = edgeEntry i j v := by
  apply HermMat.ext
  ext x y
  change (edgeEntry i.castSucc j.castSucc v).val x.castSucc y.castSucc = _
  simp [edgeEntry, single_apply]

end AlmostIdempotent.N2.ColumnCompression
