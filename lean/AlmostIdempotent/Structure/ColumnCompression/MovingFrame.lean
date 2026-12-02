/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.BlockEntries

/-!
# Source frames for the moving compression

## Implementation notes

A frame first contains the anchor lines and the columns. Adjoining the images
of its columns under an old matrix at most doubles its rank.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {n l k : ℕ}

/-- Compression by a frame projection, using the ambient source coordinates. -/
def Frame.compress (F : Frame K n l) : HermMat K n →ₗ[ℝ] HermMat K n :=
  (sandwich F.matrix).comp (sandwich F.matrixᴴ)

/-- The ambient matrix of a compression has the frame projection on both sides. -/
theorem Frame.compress_val (F : Frame K n l) (X : HermMat K n) :
    (F.compress X).val = F.proj * X.val * F.proj := by
  simp [Frame.compress, sandwich, Frame.proj, Matrix.mul_assoc]

/-- Every compression is a contraction for the Hermitian norm. -/
theorem Frame.compress_norm_le [∀ n, HermMat.StandardCase K n] (F : Frame K n l)
    (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1) (X : HermMat K n) : ‖F.compress X‖ ≤ ‖X‖ :=
  (F.norm_sandwich_le re hr _).trans (F.norm_pull_le re hr X)

/-- The old source included as the initial principal block. -/
def oldFrame (K : Type) [Ring K] [StarRing K] (n : ℕ) : Frame K (n + 1) n :=
  Frame.coordinates Fin.castSucc (Fin.castSucc_injective n)

/-- At the final row and column, inclusion of an old matrix pads by zero. -/
theorem oldFrame_sandwich (X : HermMat K n) (i j : Fin (n + 1)) :
    (sandwich (oldFrame K n).matrix X).val i j =
      Fin.lastCases 0 (fun a ↦ Fin.lastCases 0 (X.val a) j) i := by
  induction i using Fin.lastCases <;> induction j using Fin.lastCases <;>
    simp [sandwich, oldFrame, Frame.coordinates, Matrix.mul_apply, Matrix.one_apply,
      Matrix.submatrix_apply, Fin.castSucc_ne_last, fun i ↦ (Fin.castSucc_ne_last i).symm,
      mul_ite, ite_mul]

/-- Compression to the single last coordinate extracts the last diagonal entry. -/
theorem last_compress (X : HermMat K (n + 1)) (i j : Fin (n + 1)) :
    let F : Frame K (n + 1) 1 := Frame.coordinates (fun _ ↦ Fin.last n)
      (fun a b _ ↦ Subsingleton.elim a b)
    (F.compress X).val i j = if i = Fin.last n ∧ j = Fin.last n then X.val i j else 0 := by
  dsimp only
  simp [Frame.compress, sandwich, Frame.coordinates, Matrix.mul_apply, Matrix.one_apply,
    Matrix.submatrix_apply, mul_ite, ite_mul, eq_comm]
  split_ifs <;> simp_all

omit [Algebra ℝ K] [StarModule ℝ K] in
/-- Containment of a coordinate vector expressed on the corresponding projection column. -/
theorem Frame.coordinate_iff (F : Frame K n l) (a : Fin n) :
    F.Contains (Pi.single a 1) ↔ ∀ i, F.proj i a = if i = a then 1 else 0 := by
  simp [Frame.Contains, funext_iff, Pi.single_apply, eq_comm]

/-- A frame of rank three through five contains the two anchors and any two columns. -/
theorem movingFrame [∀ m, HermMat.StandardCase K m] (hn : 3 ≤ n)
    (a b : Fin n) (hab : a ≠ b) (v w : Fin n → K) :
    ∃ (l : ℕ) (F : Frame K n l), 3 ≤ l ∧ l ≤ 5 ∧
      F.Contains (Pi.single a 1) ∧ F.Contains (Pi.single b 1) ∧ F.Contains v ∧ F.Contains w := by
  have hc : ({a, b} : Finset (Fin n)).card < (Finset.univ : Finset (Fin n)).card := by
    simp [Finset.card_pair hab]
    omega
  obtain ⟨c, _, hc⟩ := Finset.exists_mem_notMem_of_card_lt_card hc
  simp only [Finset.mem_insert, Finset.mem_singleton, not_or] at hc
  let f : Fin 3 → Fin n := ![a, b, c]
  have hi : Function.Injective f := by
    intro i j h
    fin_cases i <;> fin_cases j <;> simp_all [f, Ne.symm hab, Ne.symm hc.1, Ne.symm hc.2]
  let F : Frame K n 3 := Frame.coordinates f hi
  have hold (i : Fin 3) : F.Contains (Pi.single (f i) 1) := by
    have H := F.contains_mulVec (Pi.single i 1)
    rw [Matrix.mulVec_single_one] at H
    convert H using 1
    ext x
    simp [F, Frame.coordinates, Matrix.col, Matrix.submatrix_apply, Matrix.one_apply,
      Pi.single_apply]
  obtain ⟨l, G, hl, hh, _, hG, hx, _⟩ := F.extend [v, w]
  exact ⟨l, G, hl, by simpa using hh, hG _ (hold 0), hG _ (hold 1),
    hx _ (by simp), hx _ (by simp)⟩

/-- Adjoining the image of the frame under the old test matrix leaves a discarded
difference which annihilates every column of the initial frame. -/
theorem Frame.enlargeByImage [∀ m, HermMat.StandardCase K m] (F : Frame K n l)
    (X : HermMat K n) : ∃ (k : ℕ) (G : Frame K n k), l ≤ k ∧ k ≤ 2 * l ∧
      (∀ v, F.Contains v → G.Contains v) ∧ (X - G.compress X).val * F.matrix = 0 := by
  let M := X.val * F.matrix
  let xs := List.ofFn M.col
  obtain ⟨k, G, hk, hk', _, hinc, hX, _⟩ := F.extend xs
  have fixF : G.proj * F.matrix = F.matrix := by
    ext x y
    have H := hinc _ (F.contains_mulVec (Pi.single y 1))
    rw [Matrix.mulVec_single_one] at H
    exact congrFun H x
  have fixX : G.proj * M = M := by
    ext x y
    exact congrFun (hX (M.col y) (List.mem_ofFn.mpr ⟨y, rfl⟩)) x
  refine ⟨k, G, hk, by simpa [xs, two_mul] using hk', hinc, ?_⟩
  rw [HermMat.sub_val, Matrix.sub_mul, G.compress_val, Matrix.mul_assoc, fixF,
    Matrix.mul_assoc, show G.proj * (X.val * F.matrix) = _ from fixX, sub_self]

/-- Old rows of the last column of a source matrix. -/
def columnVector (X : HermMat K (n + 1)) (i : Fin n) : K := X.val i.castSucc (Fin.last n)

/-- A frame fixes the enlarged source matrix whenever it fixes the old principal
block on the left and contains the last-column vector. -/
theorem Frame.fix_blocks (F : Frame K n l) (X : HermMat K (n + 1))
    (hx : F.proj * (principalBlockLinear X).val = (principalBlockLinear X).val)
    (hv : F.Contains (columnVector X)) :
    F.withLast.proj * X.val * F.withLast.proj = X.val := by
  change F.proj * X.val.submatrix Fin.castSucc Fin.castSucc =
    X.val.submatrix Fin.castSucc Fin.castSucc at hx
  have H : F.withLast.proj * X.val = X.val := by
    ext i j
    induction i using Fin.lastCases with
    | last => simp [Matrix.mul_apply, Fin.sum_univ_castSucc, Frame.withLast_proj]
    | cast i =>
      induction j using Fin.lastCases with
      | last =>
        simpa [Frame.withLast_proj, Matrix.mul_apply, Fin.sum_univ_castSucc, Frame.Contains,
          Matrix.mulVec, dotProduct, columnVector] using congrFun hv i
      | cast j =>
        simpa [Frame.withLast_proj, Matrix.mul_apply, Fin.sum_univ_castSucc,
          Matrix.submatrix_apply] using congrFun (congrFun hx i) j
  rw [H]
  have Ha := congrArg conjTranspose H
  simpa only [conjTranspose_mul, X.isHermitian.eq, F.withLast.hermitian.eq] using Ha

omit [Algebra ℝ K] [StarModule ℝ K] in
/-- Two matrices fixed by the same enlarged support give a local test for the original
two anchors. -/
theorem Frame.localPair (F : Frame K n l) (hl : 3 ≤ l) (hu : l ≤ 10) (a b : Fin n)
    (ha : F.Contains (Pi.single a 1)) (hb : F.Contains (Pi.single b 1)) (X Y : HermMat K (n + 1))
    (hx : F.withLast.proj * X.val * F.withLast.proj = X.val)
    (hy : F.withLast.proj * Y.val * F.withLast.proj = Y.val) : LocalPair a b X Y := by
  refine ⟨l, F.matrix, hl, hu, F.orth, (F.coordinate_iff a).mp ha, (F.coordinate_iff b).mp hb, ?_⟩
  let Q : Matrix (Fin (n + 1)) (Fin (n + 1)) K := fun i j ↦
    Fin.lastCases (Fin.lastCases 1 (fun _ ↦ 0) j)
      (fun a ↦ Fin.lastCases 0 (F.proj a) j) i
  have hQ : F.withLast.proj = Q := funext fun i ↦ funext (F.withLast_proj i)
  rw [hQ] at hx hy
  exact ⟨hx, hy⟩

/-- Restricting a padded old matrix to its initial principal block recovers it. -/
theorem principal_old (X : HermMat K n) :
    principalBlockLinear (sandwich (oldFrame K n).matrix X) = X := by
  apply HermMat.ext
  ext i j
  change (sandwich _ X).val i.castSucc j.castSucc = _
  simp [oldFrame_sandwich]

/-- Every last-column coefficient of a padded old input is zero. -/
theorem old_column_zero (X : HermMat K n) (i : Fin (n + 1)) :
    (sandwich (oldFrame K n).matrix X).val i (Fin.last n) = 0 := by
  induction i using Fin.lastCases <;> simp [oldFrame_sandwich]

/-- Conjugating an old compression along its coordinate inclusion pads it with zero,
so the raw column formula evaluates it by the old map alone. -/
theorem raw_padded {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
    {m : Product A} {e : A} {h : ℝ} {r : ℕ} {d : Diagonal m e h r}
    [∀ n, HermMat.StandardCase K n] (D : AdaptedColumn d K) (re : K →ₗ[ℝ] ℝ)
    (X : HermMat K D.n) :
    D.raw re (sandwich (oldFrame K D.n).matrix X) = D.old X := by
  rw [AdaptedColumn.raw, rawColumnLinear_apply]
  change columnValue D.old (principalBlockLinear _) _ _ _ _ _ _ _ = _
  have hz (a b : Fin D.n) : edgeEntry a b (0 : K) = 0 := by
    apply HermMat.ext
    simp [edgeEntry]
  simp [columnValue, principal_old, old_column_zero, hz]

end AlmostIdempotent.N2.ColumnCompression
