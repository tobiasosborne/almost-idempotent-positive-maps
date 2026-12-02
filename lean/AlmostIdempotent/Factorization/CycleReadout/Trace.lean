/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.CycleMoments.Gram
public import AlmostIdempotent.Factorization.CycleReadout.ColumnTests
public import Mathlib.LinearAlgebra.TensorProduct.Basic

/-!
# Real trace representation of the averaged readout

## Implementation notes

The real trace pairing identifies the block with its real dual. Testing its representing
matrix on squares uses the same universal second moment as the encoder. This packages the
phase average without a choice of a matrix depending nonlinearly on the ambient input.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {F : Type} [NormedDivisionRing F] [NormedAlgebra ℝ F] [StarRing F] [StarModule ℝ F]
variable {r : ℕ}

/-- Unnormalized block trace. It sends a one-column Gram matrix to its squared length. -/
noncomputable def blockRealTrace (re : F →ₗ[ℝ] ℝ) : HermMat F r →ₗ[ℝ] ℝ where
  toFun x := ∑ i, re (x.val i i)
  map_add' x y := by simp [Finset.sum_add_distrib]
  map_smul' t x := by simp [Finset.mul_sum]

/-- Taking traces of the mean projection gives the total squared column length used
in a rank-one readout test. -/
theorem ColumnDistribution.mean_column_energy (o : ColumnDistribution F 1 r)
    (re : F →ₗ[ℝ] ℝ) (hu : re 1 = 1) (hr : ∀ a : F, re (a * star a) = ‖a‖ ^ 2)
    (hc : ∀ a b, re (a * b) = re (b * a))
    (u : Matrix (Fin r) (Fin 1) F) (h : u.conjTranspose * u = 1) :
    (o.count : ℝ)⁻¹ * ∑ i, ∑ j, ‖((columnGram u).val * o.sample i) j 0‖ ^ 2 =
      (r : ℝ)⁻¹ := by
  let q := columnGram u
  have he (C : Matrix (Fin r) (Fin 1) F) :
      blockRealTrace re (columnGram C) = ∑ j, ‖C j 0‖ ^ 2 := by
    simp [blockRealTrace, columnGram, Matrix.mul_apply, Matrix.conjTranspose_apply, hr]
  have hid : q * q = q := columnGram_idempotent u h
  have ht := congrArg (fun M : Matrix (Fin 1) (Fin 1) F ↦ re (M 0 0)) h
  simp only [Matrix.mul_apply, Matrix.conjTranspose_apply, map_sum, Matrix.one_apply_eq, hu] at ht
  simp_rw [hc (star _), hr] at ht
  have hq : blockRealTrace re q = 1 := (he u).trans ht
  have hm := o.mean_gram q (blockRealTrace re)
  simpa only [hid, he, hq, Nat.cast_one, one_div, smul_eq_mul, mul_one] using hm

/-- Representing the dual-valued second moment gives a readout linear in its input,
including when that input belongs to a higher universe. -/
theorem ColumnDistribution.traceReadout {Y : Type*} [AddCommGroup Y] [Module ℝ Y] {m : ℕ}
    (o : ColumnDistribution F m r) (T : HermMat F r ≃ₗ[ℝ] Module.Dual ℝ (HermMat F r))
    (Q : Matrix (Fin r) (Fin m) F →ₗ[ℝ] Matrix (Fin r) (Fin m) F →ₗ[ℝ] Module.Dual ℝ Y) :
    ∃ W : Y →ₗ[ℝ] HermMat F r, ∀ X b, T (W X) (b * b) =
      (o.count : ℝ)⁻¹ * ∑ i, Q (b.val * o.sample i) (b.val * o.sample i) X := by
  let V := Matrix (Fin r) (Fin m) F
  obtain ⟨L, hL⟩ := o.second_moment (TensorProduct ℝ V V) (TensorProduct.mk ℝ V V)
  let D := (TensorProduct.lift Q).comp L
  refine ⟨T.symm.toLinearMap.comp D.flip, fun X b ↦ ?_⟩
  change T (T.symm _) _ = _
  rw [T.apply_symm_apply]
  change ((TensorProduct.lift Q) (L (b * b))) X = _
  rw [hL, map_smul, map_sum]
  simp only [LinearMap.smul_apply, LinearMap.sum_apply, smul_eq_mul]
  rfl

/-- The linear readout evaluated on unit columns agrees with the prescribed
quadratic kernel tested on the corresponding rank-one projection. -/
theorem ColumnDistribution.representColumnKernel [FiniteDimensional ℝ F]
    {Y : Type*} [AddCommGroup Y] [Module ℝ Y] (o : ColumnDistribution F 1 r)
    (re : F →ₗ[ℝ] ℝ) (hr : ∀ a : F, re (a * star a) = ‖a‖ ^ 2)
    (hc : ∀ a b, re (a * b) = re (b * a))
    (Q : Matrix (Fin r) (Fin 1) F →ₗ[ℝ] Matrix (Fin r) (Fin 1) F →ₗ[ℝ] Module.Dual ℝ Y) :
    ∃ W : Y →ₗ[ℝ] HermMat F r, ∀ X (u : Matrix (Fin r) (Fin 1) F), u.conjTranspose * u = 1 →
      columnTest re u (W X) = (o.count : ℝ)⁻¹ * ∑ i,
        let C := (u * u.conjTranspose) * o.sample i
        Q C C X := by
  obtain ⟨W, he⟩ := o.traceReadout (blockTraceEquiv re hr) Q
  refine ⟨W, fun X u hu ↦ ?_⟩
  let q : HermMat F r := ⟨u * u.conjTranspose, Matrix.isHermitian_mul_conjTranspose_self u⟩
  have hid : q * q = q := columnGram_idempotent u hu
  have h := he X q
  rw [hid] at h
  exact (blockTracePair_gram re hc u (W X)).symm.trans h

/-- The averaged real quadratic kernel at a single column. Its two rectangular
arguments are the same, and its remaining argument is the ambient hermitian input. -/
noncomputable def columnMean {Y : Type*} [AddCommGroup Y] [Module ℝ Y]
    (o : ColumnDistribution F 1 r)
    (Q : Matrix (Fin r) (Fin 1) F →ₗ[ℝ] Matrix (Fin r) (Fin 1) F →ₗ[ℝ] Module.Dual ℝ Y)
    (u : Matrix (Fin r) (Fin 1) F) (X : Y) : ℝ :=
  (o.count : ℝ)⁻¹ * ∑ i,
    let C := (u * u.conjTranspose) * o.sample i
    Q C C X

/-- Scalar inequalities on the quadratic kernel suffice for positivity, the uniform norm
bound and agreement with the model on the signed encoder. -/
theorem ColumnDistribution.readoutBounds [FiniteDimensional ℝ F] [∀ n, HermMat.StandardCase F n]
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
    {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}
    (o : ColumnDistribution F 1 r) (hsp : N2.HermitianSpectralTheorem F)
    (re : F →ₗ[ℝ] ℝ) (hu : re 1 = 1) (hr : ∀ a : F, re (a * star a) = ‖a‖ ^ 2)
    (hc : ∀ a b, re (a * b) = re (b * a))
    (p : Signed v) (get : JBModel s → HermMat F r) {n c : ℝ} (hn : 0 ≤ n) (hcn : 0 ≤ c)
    (Q : Matrix (Fin r) (Fin 1) F →ₗ[ℝ] Matrix (Fin r) (Fin 1) F →ₗ[ℝ] Module.Dual ℝ (SA E))
    (H : ∀ u : Matrix (Fin r) (Fin 1) F, u.conjTranspose * u = 1 →
      (∀ X, 0 ≤ X → 0 ≤ columnMean o Q u X) ∧ (∀ X, |columnMean o Q u X| ≤ n * ‖X‖) ∧
      ∀ y, |columnMean o Q u (p.D y) - columnTest re u (get y)| ≤ c * ‖y‖) :
    ∃ W : SA E →ₗ[ℝ] HermMat F r, DecPos W ∧ (∀ X, ‖W X‖ ≤ n * ‖X‖) ∧
      Close c (fun y ↦ W (p.D y)) get := by
  obtain ⟨W, he⟩ := o.representColumnKernel re hr hc Q
  refine ⟨W, fun X hX ↦ square_of_columnTests hsp re hu _ (fun u h ↦ ?_),
    fun X ↦ norm_le_of_columnTests hsp re hu _ (mul_nonneg hn (norm_nonneg _)) (fun u h ↦ ?_),
    fun y ↦ norm_le_of_columnTests hsp re hu _ (mul_nonneg hcn (norm_nonneg _)) (fun u h ↦ ?_)⟩
  · rw [he X u h]
    exact (H u h).1 X hX
  · rw [he X u h]
    exact (H u h).2.1 X
  · rw [map_sub, he _ u h]
    exact (H u h).2.2 y

/-- Single-column bounds for a quadratic kernel give a positive readout. The factor
of the rank normalizes both the column energies and the model test term. -/
theorem ColumnDistribution.readout_of_pointTests [FiniteDimensional ℝ F]
    [∀ n, HermMat.StandardCase F n]
    {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
    {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}
    (o : ColumnDistribution F 1 r) (hpos : 0 < r) (hsp : N2.HermitianSpectralTheorem F)
    (re : F →ₗ[ℝ] ℝ) (hu : re 1 = 1) (hr : ∀ a : F, re (a * star a) = ‖a‖ ^ 2)
    (hc : ∀ a b, re (a * b) = re (b * a))
    (p : Signed v) (get : JBModel s → HermMat F r) {n c : ℝ} (hn : 0 ≤ n) (hcn : 0 ≤ c)
    (Q : Matrix (Fin r) (Fin 1) F →ₗ[ℝ] Matrix (Fin r) (Fin 1) F →ₗ[ℝ] Module.Dual ℝ (SA E))
    (hQ : ∀ C, (∀ X, 0 ≤ X → 0 ≤ Q C C X) ∧
      (∀ X, |Q C C X| ≤ (∑ i, ‖C i 0‖ ^ 2) * (n * ‖X‖)) ∧
      ∀ y, |Q C C (p.D y) - columnTest re C (get y)| ≤ (∑ i, ‖C i 0‖ ^ 2) * (c * ‖y‖)) :
    ∃ W : SA E →ₗ[ℝ] HermMat F r, DecPos W ∧ (∀ X, ‖W X‖ ≤ n * ‖X‖) ∧
      Close c (fun y ↦ W (p.D y)) get := by
  apply o.readoutBounds hsp re hu hr hc p get hn hcn ((r : ℝ) • Q)
  intro u hui
  let q := columnGram u
  let C := fun i ↦ q.val * o.sample i
  let t := (o.count : ℝ)⁻¹
  have ht : 0 ≤ t := inv_nonneg.mpr (Nat.cast_nonneg _)
  have he := o.mean_column_energy re hu hr hc u hui
  have he' : (r : ℝ) * (t * ∑ i, ∑ j, ‖C i j 0‖ ^ 2) = 1 := by
    change (r : ℝ) * (_ * ∑ i, ∑ j, ‖((columnGram u).val * o.sample i) j 0‖ ^ 2) = _
    rw [he, mul_inv_cancel₀ (Nat.cast_ne_zero.mpr hpos.ne')]
  have hmean (X) : columnMean o ((r : ℝ) • Q) u X = (r : ℝ) * (t * ∑ i, Q (C i) (C i) X) := by
    simp only [columnMean, LinearMap.smul_apply, smul_eq_mul, ← Finset.mul_sum]
    exact mul_left_comm t (r : ℝ) _
  have bound (z : Fin o.count → ℝ) (d : ℝ)
      (hz : ∀ i, |z i| ≤ (∑ j, ‖C i j 0‖ ^ 2) * d) :
      |(r : ℝ) * (t * ∑ i, z i)| ≤ d := by
    rw [abs_mul, abs_mul, abs_of_nonneg (Nat.cast_nonneg _), abs_of_nonneg ht]
    calc
      _ ≤ (r : ℝ) * (t * ∑ i, ((∑ j, ‖C i j 0‖ ^ 2) * d)) := by
        exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left
          ((Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun i _ ↦ hz i)) ht)
          (Nat.cast_nonneg _)
      _ = _ := by rw [← Finset.sum_mul, ← mul_assoc t, ← mul_assoc, he', one_mul]
  have hid : q * q = q := columnGram_idempotent u hui
  refine ⟨fun X hX ↦ ?_, fun X ↦ ?_, fun y ↦ ?_⟩
  · rw [hmean]
    exact mul_nonneg (Nat.cast_nonneg _) (mul_nonneg ht (Finset.sum_nonneg fun i _ ↦
      (hQ _).1 X hX))
  · rw [hmean]
    exact bound _ _ fun i ↦ (hQ _).2.1 X
  · have hm := o.mean_gram q (blockTracePair re (get y))
    rw [hid] at hm
    have hq : blockTracePair re (get y) q = columnTest re u (get y) :=
      blockTracePair_gram re hc u _
    rw [hq] at hm
    simp only [columnGram, blockTracePair_gram re hc, Nat.cast_one, one_div, smul_eq_mul] at hm
    have hm' : (r : ℝ) * (t * ∑ i, columnTest re (C i) (get y)) = columnTest re u (get y) := by
      rw [show t * ∑ i, columnTest re (C i) (get y) = (r : ℝ)⁻¹ * columnTest re u (get y) from hm,
        ← mul_assoc, mul_inv_cancel₀ (Nat.cast_ne_zero.mpr hpos.ne'), one_mul]
    rw [hmean, ← hm', ← mul_sub, ← mul_sub, ← Finset.sum_sub_distrib]
    exact bound _ _ fun i ↦ (hQ _).2.2 y

end AlmostIdempotent.Factorization
