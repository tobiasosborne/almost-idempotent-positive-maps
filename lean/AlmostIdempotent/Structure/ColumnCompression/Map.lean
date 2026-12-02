/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnFormula

/-!
# The projected column as a unital linear map

Linearity uses only the ordered matrix entries and the two successive target multiplications.
The unit computation uses additivity of partial diagonal sums before projection.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {K : Type} [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K] {n : ℕ}
variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Restrict a Hermitian matrix to its initial principal block. -/
def principalBlockLinear : HermMat K (n + 1) →ₗ[ℝ] HermMat K n where
  toFun X := ⟨X.val.submatrix Fin.castSucc Fin.castSucc, X.isHermitian.submatrix Fin.castSucc⟩
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

/-- One coefficient from the last column. -/
def lastColumnCoeff (i : Fin (n + 1)) : HermMat K (n + 1) →ₗ[ℝ] K where
  toFun X := X.val i (Fin.last n)
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

/-- Insert an ordered coefficient together with its conjugate transpose. -/
noncomputable def edgeEntryLinear (i j : Fin n) : K →ₗ[ℝ] HermMat K n where
  toFun := edgeEntry i j
  map_add' x y := by
    apply HermMat.ext
    simp [edgeEntry, Matrix.single_add, Matrix.conjTranspose_add, add_add_add_comm]
  map_smul' t x := by
    apply HermMat.ext
    simp [edgeEntry, ← Matrix.smul_single, Matrix.conjTranspose_smul, smul_add]

/-- Bilinear assembly of the projected column's four summands, before projection. -/
noncomputable def rawColumnLinear (re : K →ₗ[ℝ] ℝ) (i j : Fin n)
    (α : HermMat K n →ₗ[ℝ] A) (m : Product A) (q link : A) :
    HermMat K (n + 1) →ₗ[ℝ] A :=
  let Z := ∑ b ∈ Finset.univ.erase i, (edgeEntryLinear b i).comp (lastColumnCoeff b.castSucc)
  let a := (edgeEntryLinear j i).comp (lastColumnCoeff i.castSucc)
  let μ := re.comp (lastColumnCoeff (Fin.last n))
  (α.comp principalBlockLinear + μ.smulRight q) +
    (2 : ℝ) • ((m.flip link).comp (α.comp Z)) +
    (4 : ℝ) • ((m (α (edgeEntry i j 1))).comp ((m.flip link).comp (α.comp a)))

/-- The linear map evaluates to the two-anchor formula with its original entry order. -/
theorem rawColumnLinear_apply (re : K →ₗ[ℝ] ℝ) (i j : Fin n) (α : HermMat K n →ₗ[ℝ] A)
    (m : Product A) (q link : A) (X : HermMat K (n + 1)) :
    rawColumnLinear re i j α m q link X = rawColumn re i j α m q link X := by
  simp [rawColumnLinear, rawColumn, columnValue, edgeEntryLinear, lastColumnCoeff,
    principalBlockLinear, LinearMap.sum_apply, LinearMap.smulRight_apply]
  rfl

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- Project the column formula to the enlarged dictionary corner. -/
noncomputable def projectedColumn (S : Finset (Fin r)) (j : Fin r) (re : K →ₗ[ℝ] ℝ)
    (a b : Fin n) (α : HermMat K n ≃ₗ[ℝ] d.B S) (link : A) :
    HermMat K (n + 1) →ₗ[ℝ] d.B (insert j S) :=
  (d.Q (insert j S)).rangeRestrict.comp
    (rawColumnLinear re a b ((d.B S).subtype.comp α.toLinearMap) m (d.p {j}) link)

/-- Projection commutes with the displayed evaluation of the formula. -/
theorem projectedColumn_spec (S : Finset (Fin r)) (j : Fin r) (re : K →ₗ[ℝ] ℝ)
    (a b : Fin n) (α : HermMat K n ≃ₗ[ℝ] d.B S) (link : A) :
    IsColumnMap d S j re a b α link (projectedColumn d S j re a b α link) := by
  intro X
  change d.Q _ (rawColumnLinear _ _ _ _ _ _ _ X) = _
  rw [rawColumnLinear_apply]

/-- On the unit the two column terms vanish and the new partial diagonal sum is fixed. -/
theorem projectedColumn_unit (S : Finset (Fin r)) (j : Fin r) (hj : j ∉ S) (re : K →ₗ[ℝ] ℝ)
    (hr : re 1 = 1) (a b : Fin n) (α : HermMat K n ≃ₗ[ℝ] d.B S) (hu : α 1 = d.unit S)
    (link : A) : projectedColumn d S j re a b α link 1 = d.unit (insert j S) := by
  have hold : principalBlockLinear (1 : HermMat K (n + 1)) = 1 :=
    HermMat.ext (Matrix.submatrix_one _ (Fin.castSucc_injective _))
  have he (i j : Fin n) : edgeEntry i j (0 : K) = 0 := by
    apply HermMat.ext
    simp [edgeEntry]
  have hsum : d.p S + d.p {j} = d.p (insert j S) := by
    unfold Diagonal.p
    rw [← map_add]
    congr 1
    ext k
    by_cases hk : k = j
    · subst k
      simp [hj]
    · by_cases hs : k ∈ S <;> simp [hk, hs]
  apply Subtype.ext
  rw [projectedColumn_spec d S j re a b α link 1]
  unfold rawColumn
  change d.Q _ (columnValue _ (principalBlockLinear 1) _ _ _ _ _ _ _) = _
  simp [hold, hu, columnValue, HermMat.one_val, Fin.castSucc_ne_last, he, hr,
    Diagonal.unit, (cornerProjection d S).2.1, hsum]

/-- An old diagonal matrix unit evaluates to the old image, followed by projection. -/
theorem projectedColumn_diagonal (S : Finset (Fin r)) (j : Fin r) (re : K →ₗ[ℝ] ℝ)
    (a b k : Fin n) (α : HermMat K n ≃ₗ[ℝ] d.B S) (link : A) :
    (projectedColumn d S j re a b α link (diagonalEntry k.castSucc) : A) =
      d.Q (insert j S) (α (diagonalEntry k)) := by
  let X := diagonalEntry (K := K) k.castSucc
  have hold : principalBlockLinear X = diagonalEntry k := by
    apply HermMat.ext
    ext i j
    change (diagonalEntry k.castSucc : HermMat K _).val i.castSucc j.castSucc = _
    simp [diagonalEntry, Matrix.diagonal_apply]
  have hcol (i : Fin (n + 1)) : X.val i (Fin.last n) = 0 := by
    by_cases hi : i = Fin.last n
    · subst i
      simp [X, diagonalEntry, (Fin.castSucc_ne_last _).symm]
    · simp [X, diagonalEntry, hi]
  have he (p q : Fin n) : edgeEntry p q (0 : K) = 0 := by
    apply HermMat.ext
    simp [edgeEntry]
  rw [projectedColumn_spec d S j re a b α link]
  unfold rawColumn
  change d.Q _ (columnValue _ (principalBlockLinear X) (∑ i ∈ _, edgeEntry i a (X.val _ _))
    (edgeEntry b a (X.val _ _)) _ (re (X.val _ _)) _ _ _) = _
  simp [hold, hcol, he, columnValue]

end AlmostIdempotent.N2
