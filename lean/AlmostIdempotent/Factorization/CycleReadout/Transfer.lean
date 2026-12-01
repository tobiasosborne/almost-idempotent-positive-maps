/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.CycleReadout.ColumnTests
public import AlmostIdempotent.Factorization.CycleReadout.Polynomial

/-!
# Model values of the forward directed sandwich

## Implementation notes

The joint Jordan calculation is used twice. On the block alone it controls the
operator norm of the represented selector. On the entire model it identifies the
anchor test with the test at the recovered column.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {F : Type} [NormedDivisionRing F] [NormedAlgebra ℝ F] [StarRing F] [StarModule ℝ F]
variable [∀ n, HermMat.StandardCase F n] {r : ℕ}

omit [∀ n, HermMat.StandardCase F n] [StarModule ℝ F] in
/-- The real trace of a column length is the sum of its squared entry norms. -/
theorem column_length (re : F →ₗ[ℝ] ℝ) (hr : ∀ a : F, re (star a * a) = ‖a‖ ^ 2)
    (u : Matrix (Fin r) (Fin 1) F) :
    re ((u.conjTranspose * u) 0 0) = ∑ i, ‖u i 0‖ ^ 2 := by
  simp [Matrix.mul_apply, Matrix.conjTranspose_apply, hr]

/-- The selected word in an isometric Jordan realization retains the sharp column
bound of the abstract lift. -/
theorem RectLift.selector_sq_le (a : RectLift F 1 r) (C : Matrix (Fin r) (Fin 1) F)
    (hsp : N2.HermitianSpectralTheorem F) (re : F →ₗ[ℝ] ℝ) (hu : re 1 = 1)
    (hr : ∀ x : F, re (star x * x) = ‖x‖ ^ 2)
    {n : ℕ} (j : HermMat F r →ₗ[ℝ] SA (EuclideanSpace ℂ (Fin n))) (hn : ∀ x, ‖j x‖ = ‖x‖)
    (hm : ∀ x y, j (x * y) = jordanMul (j x) (j y)) :
    ‖cycleZ (j a.b).val (j (a.lift C)).val‖ ^ 2 ≤ 3 * ∑ i, ‖C i 0‖ ^ 2 := by
  let k : HermMat F r →ₗ[ℝ] Matrix (Fin r) (Fin r) F :=
    { toFun := HermMat.val, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  let J := (selfAdjoint.submodule ℝ (Op (EuclideanSpace ℂ (Fin n)))).subtype.comp j
  let Z := cycleZ a.b.val (a.lift C).val
  have hjm (x y) : J (x * y) = (2⁻¹ : ℝ) • (J x * J y + J y * J x) :=
    congrArg Subtype.val (hm x y)
  obtain ⟨q, hq, hk⟩ := cycleGram_pair J k (fun x ↦ (j x).property)
    (fun x ↦ x.isHermitian.eq) hjm HermMat.mul_val a.b (a.lift C)
  have he := congrArg norm hq
  let z := cycleZ (j a.b).val (j (a.lift C)).val
  change ‖j q‖ = ‖star z * z‖ at he
  change ‖z‖ ^ 2 ≤ _
  rw [hn, CStarRing.norm_star_mul_self, ← sq] at he
  rw [← he]
  change q.val = Z.conjTranspose * Z at hk
  apply norm_le_of_columnTests hsp re hu q (by positivity)
  intro u h
  have heq : columnTest re u q = ∑ i, ‖(Z * u) i 0‖ ^ 2 := by
    change re ((u.conjTranspose * q.val * u) 0 0) = _
    rw [← column_length re hr, Matrix.conjTranspose_mul, hk]
    simp only [Matrix.mul_assoc]
  have hlen : ∑ i, ‖u i 0‖ ^ 2 = 1 := by rw [← column_length re hr, h, Matrix.one_apply_eq, hu]
  rw [heq, abs_of_nonneg (Finset.sum_nonneg fun _ _ ↦ sq_nonneg _)]
  have hs := a.selected_bound C _ (Real.sqrt_nonneg _) (columnBound_single C) (u.col 0)
  change ∑ i, ‖(Z * u) i 0‖ ^ 2 ≤ (Real.sqrt 3 * Real.sqrt (∑ i, ‖C i 0‖ ^ 2)) ^ 2 *
    ∑ i, ‖u i 0‖ ^ 2 at hs
  simpa only [hlen, mul_one, mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3),
    Real.sq_sqrt (Finset.sum_nonneg fun _ _ ↦ sq_nonneg _)] using hs

omit [∀ n, HermMat.StandardCase F n] in
/-- Moving a sandwich onto its test column evaluates it on the recovered column. -/
theorem columnTest_sandwich (re : F →ₗ[ℝ] ℝ) (Z : Matrix (Fin r) (Fin r) F)
    (u C : Matrix (Fin r) (Fin 1) F) (x y : HermMat F r)
    (hy : y.val = Z.conjTranspose * x.val * Z) (hu : Z * u = C) :
    columnTest re u y = columnTest re C x := by
  rw [← hu]
  change re ((u.conjTranspose * y.val * u) 0 0) = re (((Z * u).conjTranspose * x.val * (Z * u)) 0 0)
  rw [hy, Matrix.conjTranspose_mul]
  simp only [Matrix.mul_assoc]

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- The forward transfer at a column produces a model element with prescribed anchor
value and with norm bounded by the squared length of that column. -/
theorem RectLift.forwardModel (a : RectLift F 1 r) (C : Matrix (Fin r) (Fin 1) F)
    (hsp : N2.HermitianSpectralTheorem F) (re : F →ₗ[ℝ] ℝ) (hu : re 1 = 1)
    (hr : ∀ x : F, re (star x * x) = ‖x‖ ^ 2)
    (ι : HermMat F r →ₗ[ℝ] JBModel s) (g : JBModel s →ₗ[ℝ] HermMat F r)
    (hi : ∀ x, ‖ι x‖ = ‖x‖) (him : ∀ x y, ι (x * y) = ι x * ι y)
    (hgi : ∀ x, g (ι x) = x) (hgm : ∀ x y, g (x * y) = g x * g y)
    (hs : s.albert = 0) (p : Signed v) (y : JBModel s) :
    let W := cycleZ (p.D (ι a.b) : Op E) (p.D (ι (a.lift C)) : Op E)
    ∃ q, columnTest re a.V (g q) = columnTest re C (g y) ∧
      ‖q‖ ≤ (3 * ∑ i, ‖C i 0‖ ^ 2) * ‖y‖ ∧
      ∀ δ', Small v η δ' → 0 < budget η δ' →
        ‖Φ (star W * (p.D y : Op E) * W) - (p.D q : Op E)‖ ≤
          sandwichConst * budget η δ' * ‖ι (a.lift C)‖ ^ 2 * ‖y‖ := by
  intro W
  obtain ⟨n, j, h₁, hn, hm⟩ := specialRealization hs
  let J := (selfAdjoint.submodule ℝ (Op (EuclideanSpace ℂ (Fin n)))).subtype.comp j
  let k : HermMat F r →ₗ[ℝ] Matrix (Fin r) (Fin r) F :=
    { toFun := HermMat.val, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  let K := k.comp g
  let Z := cycleZ (J (ι a.b)) (J (ι (a.lift C)))
  let Z₀ := cycleZ a.b.val (a.lift C).val
  have hjm (x y) : J (x * y) = (2⁻¹ : ℝ) • (J x * J y + J y * J x) :=
    congrArg Subtype.val (hm x y)
  have hkm (x y) : K (x * y) = (2⁻¹ : ℝ) • (K x * K y + K y * K x) := by
    exact (congrArg HermMat.val (hgm x y)).trans (HermMat.mul_val _ _)
  obtain ⟨q, hq, hk⟩ := orientedSandwich_pair J K (fun x ↦ (j x).property)
    (fun x ↦ (g x).isHermitian.eq) hjm hkm (ι a.b) (ι (a.lift C)) y false
  change J q = star Z * J y * Z at hq
  simp only [orientedSandwich, Bool.false_eq_true, ite_false, K, k, LinearMap.comp_apply,
    LinearMap.coe_mk, AddHom.coe_mk, hgi, Matrix.star_eq_conjTranspose] at hk
  refine ⟨q, columnTest_sandwich re Z₀ a.V C (g y) (g q) hk (a.recovers C), ?_, ?_⟩
  · have hZ := a.selector_sq_le C hsp re hu hr (j.comp ι) (fun x ↦ (hn _).trans (hi x))
      (fun x y ↦ (congrArg j (him x y)).trans (hm _ _))
    change ‖Z‖ ^ 2 ≤ _ at hZ
    rw [← hn]
    change ‖J q‖ ≤ _
    rw [hq]
    calc
      _ ≤ (‖Z‖ * ‖J y‖) * ‖Z‖ := (norm_mul_le _ _).trans
        (mul_le_mul_of_nonneg_right (by simpa only [norm_star] using norm_mul_le (star Z) (J y))
          (norm_nonneg _))
      _ = ‖Z‖ ^ 2 * ‖y‖ := by change (‖Z‖ * ‖j y‖) * _ = _; rw [hn]; ring
      _ ≤ _ := mul_le_mul_of_nonneg_right hZ (norm_nonneg _)
  · intro δ' h ht
    obtain ⟨q', he, hh⟩ := sandwichTransfer h ht p j h₁ hn hm _ _ y
      ((hi _).le.trans a.b_bound) false
    have hqq : q' = q := by
      apply sub_eq_zero.mp
      apply norm_eq_zero.mp
      rw [← hn, map_sub, show j q' = j q from Subtype.ext (he.trans hq.symm), sub_self, norm_zero]
    simpa only [hqq, Bool.false_eq_true, ite_false] using hh

end AlmostIdempotent.Factorization
