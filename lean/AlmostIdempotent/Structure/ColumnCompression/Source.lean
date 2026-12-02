/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.Coordinates

/-!
# Transfer of classical model tests

The presentation equivalence identifies the norm in the exact model laws with the norm in
the square-cone definition on Hermitian matrices.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped Matrix

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable [∀ n, HermMat.StandardCase K n] [Nontrivial K]

-- Use the inherited norm, as in the signatures of the linear isometries and inclusion bounds.
attribute [local instance 2000] NormedAddCommGroup.toNorm

/-- Use a specified presentation of the classical matrix model to transfer the exact
contraction and sign tests. -/
theorem classicalModelTests {s : ModelSpec} {n : ℕ} [Nonempty (Fin n)]
    (coords : SameModel (HermMat K n) (JBModel s)) :
    (∀ x y : HermMat K n, ‖x * y‖ ≤ ‖x‖ * ‖y‖) ∧ ∀ x : HermMat K n, ‖x‖ ≤ 1 →
      x ∈ convexHull ℝ {z : HermMat K n | z * z = 1 ∧ ‖z‖ ≤ 1} := by
  obtain ⟨g, hg, hm⟩ := coords
  have hone : (1 : HermMat K n) ≠ 0 := by
    intro he
    have hh := congrArg HermMat.val he
    exact one_ne_zero (show (1 : Matrix (Fin n) (Fin n) K) = 0 from hh)
  let : Nontrivial (JBModel s) := ⟨⟨g 1, g 0, fun hh ↦ hone (g.injective hh)⟩⟩
  obtain ⟨μ, hμ, h⟩ := modelProduct s
  constructor
  · intro x y
    simpa only [hμ, ← hm, g.norm_map, add_zero, one_mul] using h.norm_mul_le (g x) (g y)
  intro x hx
  have hh := spectralSigns s (g x) (by simpa only [g.norm_map] using hx)
  let T := {z : HermMat K n | z * z = 1 ∧ ‖z‖ ≤ 1}
  have hsub : {z : JBModel s | z * z = 1 ∧ ‖z‖ ≤ 1} ⊆ g '' T := by
    intro z hz
    obtain ⟨hz, hzn⟩ := hz
    refine ⟨g.symm z, ⟨g.injective ?_, by simpa only [g.symm.norm_map] using hzn⟩, by simp⟩
    simp [hm, hg, hz]
  have h' := convexHull_mono hsub hh
  change g x ∈ convexHull ℝ (g.toLinearEquiv.toLinearMap '' T) at h'
  rw [← g.toLinearEquiv.toLinearMap.image_convexHull] at h'
  obtain ⟨y, hy, he⟩ := h'
  exact g.injective he ▸ hy

omit [Nontrivial K] in
/-- Source norm bounds for the coefficient matrices of the two-anchor formula. A maximizing
eigenprojection, padded with a zero final row and column, tests the norm of the principal
block. The half-difference with conjugation by a diagonal sign extracts the last column.
A second diagonal sign splits its first row off. Multiplying the two parts by the real
anchor matrix units gives the two old coefficient matrices. -/
theorem columnCoefficientNorms [Nontrivial K] (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1) {n : ℕ}
    (i j : Fin n) (hij : i ≠ j) (X : HermMat K (n + 1)) :
    let last := Fin.last n
    ‖principalBlockLinear X‖ ≤ 4 * ‖X‖ ∧
    ‖∑ b ∈ Finset.univ.erase i, edgeEntry b i (X.val b.castSucc last)‖ ≤ 10 * ‖X‖ ∧
    ‖edgeEntry j i (X.val i.castSucc last)‖ ≤ 10 * ‖X‖ ∧
    ‖edgeEntry (K := K) i j 1‖ ≤ 1 ∧ |re (X.val last last)| ≤ 3 * ‖X‖ := by
  classical
  let last := Fin.last n
  let f (k : Fin n) := Equiv.swap i.castSucc last k.castSucc
  have fi : f i = last := Equiv.swap_apply_left ..
  have fk {k : Fin n} (hk : k ≠ i) : f k = k.castSucc :=
    Equiv.swap_apply_of_ne_of_ne ((Fin.castSucc_injective n).ne hk) (Fin.castSucc_ne_last _)
  have hf : Function.Injective f := (Equiv.swap _ _).injective.comp (Fin.castSucc_injective n)
  let g (k : Fin n) := Equiv.swap i.castSucc j.castSucc (f k)
  have hg : Function.Injective g := (Equiv.swap _ _).injective.comp hf
  have gi : g i = last := by
    change Equiv.swap i.castSucc j.castSucc (f i) = last
    rw [fi, Equiv.swap_apply_of_ne_of_ne] <;> exact (Fin.castSucc_ne_last _).symm
  have gj : g j = i.castSucc := by
    change Equiv.swap i.castSucc j.castSucc (f j) = i.castSucc
    rw [fk hij.symm, Equiv.swap_apply_right]
  let Z := ColumnCompression.across i (ColumnCompression.restrict X f)
  let W := ColumnCompression.across i (ColumnCompression.across j (ColumnCompression.restrict X g))
  have hz : (∑ b ∈ Finset.univ.erase i, edgeEntry b i (X.val b.castSucc last)) = Z := by
    apply HermMat.ext
    have hs (T : Finset (Fin n)) (F : Fin n → HermMat K n) : (∑ k ∈ T, F k).val =
        ∑ k ∈ T, (F k).val := map_sum (HermMat.valAddHom K n) F T
    rw [hs]
    ext a b
    rw [Matrix.sum_apply]
    by_cases ha : a = i <;> by_cases hb : b = i <;>
      simp_all [Z, ColumnCompression.across, ColumnCompression.restrict, edgeEntry,
        Matrix.single_apply, Finset.sum_add_distrib, Matrix.submatrix_apply,
        X.isHermitian.apply, eq_comm]
  have hw : edgeEntry j i (X.val i.castSucc last) = W := by
    clear hz
    apply HermMat.ext
    ext a b
    by_cases ha : a = i <;> by_cases hb : b = i <;> by_cases hc : a = j <;> by_cases hd : b = j <;>
      simp_all [W, ColumnCompression.across, ColumnCompression.restrict, edgeEntry,
        Matrix.single_apply, X.isHermitian.apply, eq_comm]
  have ho : ‖principalBlockLinear X‖ ≤ ‖X‖ :=
    ColumnCompression.norm_restrict_le re hr X Fin.castSucc (Fin.castSucc_injective n)
  have hZ : ‖Z‖ ≤ ‖X‖ := (ColumnCompression.norm_across_le re hr i _).trans
    (ColumnCompression.norm_restrict_le re hr X f hf)
  have hW : ‖W‖ ≤ ‖X‖ := (ColumnCompression.norm_across_le re hr i _).trans
    ((ColumnCompression.norm_across_le re hr j _).trans
      (ColumnCompression.norm_restrict_le re hr X g hg))
  let v : Fin (n + 1) → K := Pi.single last 1
  have hv : star v = v := by
    ext a
    by_cases ha : a = last <;> simp [v, ha]
  have hmass : ColumnCompression.mass re v = 1 := by
    simp [ColumnCompression.mass, dotProduct, v, Pi.single_apply, hr]
  have he : ColumnCompression.quadratic re X.val v = re (X.val last last) := by
    rw [ColumnCompression.quadratic, hv]
    change re (Pi.single last 1 ⬝ᵥ (X.val *ᵥ Pi.single last 1)) = _
    rw [Matrix.mulVec_single_one, single_dotProduct, one_mul, Matrix.col_apply]
  have hμ := (ColumnCompression.norm_le_iff_quadratic re hr X (norm_nonneg X)).1 le_rfl v
  have hμ' : |re (X.val last last)| ≤ ‖X‖ := by simpa only [he, hmass, mul_one] using hμ
  dsimp only
  change _ ∧ ‖∑ b ∈ Finset.univ.erase i, edgeEntry b i (X.val b.castSucc last)‖ ≤ _ ∧
    ‖edgeEntry j i (X.val i.castSucc last)‖ ≤ _ ∧ _ ∧ _
  rw [hz, hw]
  exact ⟨by linarith [norm_nonneg X], by linarith [norm_nonneg X], by linarith [norm_nonneg X],
    ColumnCompression.norm_real_edge_le i j hij, by linarith [norm_nonneg X]⟩

end AlmostIdempotent.N2
