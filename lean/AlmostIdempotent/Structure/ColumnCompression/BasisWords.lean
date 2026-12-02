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

/-- In the moving frame the raw map evaluates every first-column unit as the doubled
product of the old anchor and the corresponding second-column unit. -/
theorem firstColumnWord (re : K →ₗ[ℝ] ℝ) (F : Frame K D.n l) (hl : 3 ≤ l)
    (hf : ∀ (j : Fin 2) (i : Fin l), i.val = j.val → ∀ u, F.matrix u i =
      if u = ![D.a, D.b] j then 1 else 0)
    (B : ScalarBasis K k) (hk : 0 < k) (t : Fin k) :
    let G := ((D.raw re).comp (sandwich F.withLast.matrix)) ∘ B.entry
    G (columnEntry 0 (by omega) t) =
      (2 : ℝ) • m (G (anchorEntry hl hk)) (G (columnEntry 1 (by omega) t)) := by
  let a : Fin l := ⟨0, by omega⟩
  let b : Fin l := ⟨1, by omega⟩
  have ha (u : Fin (D.n + 1)) : F.withLast.matrix u a.castSucc =
      if u = D.a.castSucc then 1 else 0 := by
    induction u using Fin.lastCases with
    | last => simp [Frame.withLast, (Fin.castSucc_ne_last _).symm]
    | cast u =>
      by_cases hu : u = D.a <;> simpa [Frame.withLast, hu] using hf 0 a rfl u
  have hb (u : Fin (D.n + 1)) : F.withLast.matrix u b.castSucc =
      if u = D.b.castSucc then 1 else 0 := by
    induction u using Fin.lastCases with
    | last => simp [Frame.withLast, (Fin.castSucc_ne_last _).symm]
    | cast u => simpa [Frame.withLast] using hf 1 b rfl u
  have hn (u : Fin (D.n + 1)) : F.withLast.matrix u (Fin.last l) =
      if u = Fin.last D.n then 1 else 0 := by
    induction u using Fin.lastCases <;> simp [Frame.withLast, Fin.castSucc_ne_last]
  have hunit : B.element ⟨0, hk⟩ = 1 :=
    B.injective ((B.image _).trans (show basisScalar 0 = B.embed 1 from B.unit.symm))
  have ev (i : Fin l) (v : Fin k) :
      B.entry (columnEntry i.val i.isLt v) = edgeEntry i.castSucc (Fin.last l) (B.element v) := by
    change (if i.castSucc = Fin.last l then _ else _) = _
    rw [ite_eq_right (Fin.castSucc_ne_last i)]
    rfl
  have ea : B.entry (anchorEntry hl hk) = edgeEntry a.castSucc b.castSucc 1 := by
    change (if a.castSucc = b.castSucc then _ else _) = _
    rw [ite_eq_right (by intro h; have := congrArg Fin.val h; contradiction)]
    simp only [anchorEntry, hunit]
    rfl
  change D.raw re (sandwich _ (B.entry (columnEntry a.val a.isLt t))) = (2 : ℝ) •
    m (D.raw re (sandwich _ (B.entry (anchorEntry hl hk))))
      (D.raw re (sandwich _ (B.entry (columnEntry b.val b.isLt t))))
  rw [ev, ev, ea, sandwich_edge_coordinates _ _ _ _ _ ha hn,
    sandwich_edge_coordinates _ _ _ _ _ hb hn, sandwich_edge_coordinates _ _ _ _ _ ha hb,
    raw_column_edge, raw_column_edge, raw_old_edge, ite_eq_left rfl, ite_eq_right D.distinct.symm]
  norm_num [smul_smul]

end AlmostIdempotent.N2.ColumnCompression
