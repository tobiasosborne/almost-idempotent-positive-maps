/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.Normed.Algebra.MatrixExponential
public import Mathlib.Analysis.Normed.Module.FiniteDimension

/-!
# Exponentiating an inner matrix derivation

## Implementation notes

Use continuous endomorphisms of the finite product of coefficient spaces. Left and right
multiplication commute. Evaluating their exponential series on the unit recovers the
matrix exponential in its original product topology.
-/

@[expose] public section

noncomputable section

open NormedSpace

namespace ContinuousLinearMap

variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [CompleteSpace F]

/-- Evaluation of the operator exponential series at a vector. -/
theorem hasSum_exp_apply (A : E →L[ℝ] E) (x : E) :
    HasSum (fun k : ℕ ↦ ((k.factorial : ℝ)⁻¹) • (A ^ k) x) ((exp A) x) := by
  exact ((exp_series_hasSum_exp' (𝕂 := ℝ) A).map (apply ℝ E x) (apply ℝ E x).continuous)

/-- An intertwiner of endomorphisms also intertwines their exponentials. -/
theorem map_exp_apply_of_intertwines (f : E →L[ℝ] F) (A : E →L[ℝ] E) (D : F →L[ℝ] F)
    (h : ∀ x, f (A x) = D (f x)) (x : E) : f ((exp A) x) = (exp D) (f x) := by
  have hp (k : ℕ) : f ((A ^ k) x) = (D ^ k) (f x) := by
    induction k with
    | zero => rfl
    | succ k ih => simp only [pow_succ', mul_apply_eq_comp, h, ih]
  have hh := (hasSum_exp_apply A x).map f f.continuous
  apply hh.unique
  simpa only [Function.comp_def, map_smul, hp] using hasSum_exp_apply D (f x)

end ContinuousLinearMap

namespace Matrix

variable {K : Type*} [NormedRing K] [NormedAlgebra ℝ K] [FiniteDimensional ℝ K] [CompleteSpace K]
  {n : ℕ}

/-- Rectangular coordinates with their product norm. -/
private abbrev Entries (K : Type*) (n : ℕ) := Fin n → Fin n → K

/-- Left and right regular representations on matrix entries. -/
private def leftMul (M : Matrix (Fin n) (Fin n) K) : Entries K n →L[ℝ] Entries K n :=
  LinearMap.toContinuousLinearMap (show Entries K n →ₗ[ℝ] Entries K n from
    LinearMap.mul ℝ (Matrix (Fin n) (Fin n) K) M)

/-- Right multiplication on matrix entries. -/
private def rightMul (M : Matrix (Fin n) (Fin n) K) : Entries K n →L[ℝ] Entries K n :=
  LinearMap.toContinuousLinearMap (show Entries K n →ₗ[ℝ] Entries K n from
    (LinearMap.mul ℝ (Matrix (Fin n) (Fin n) K)).flip M)

/-- Exponentiating left multiplication gives left multiplication by the exponential. -/
private theorem exp_leftMul (M X : Matrix (Fin n) (Fin n) K) :
    (exp (leftMul M)) X = (exp M * X : Matrix _ _ K) := by
  have hp (k : ℕ) (Y : Matrix (Fin n) (Fin n) K) : (leftMul M ^ k) Y = M ^ k * Y := by
    induction k with
    | zero => exact (one_mul Y).symm
    | succ k ih =>
      rw [pow_succ' (leftMul M), pow_succ' M]
      change M * of ((leftMul M ^ k) Y) = _
      rw [ih]
      exact (Matrix.mul_assoc M (M ^ k) Y).symm
  have h1 := ContinuousLinearMap.hasSum_exp_apply (leftMul M) (1 : Matrix (Fin n) (Fin n) K)
  simp only [hp, mul_one] at h1
  have hM : (exp (leftMul M)) (1 : Matrix (Fin n) (Fin n) K) = exp M := by
    exact h1.tsum_eq.symm.trans (congrFun (exp_eq_tsum (𝔸 := Matrix (Fin n) (Fin n) K) ℝ) M).symm
  have hh := h1.map (rightMul X) (rightMul X).continuous
  rw [hM] at hh
  change HasSum (fun k : ℕ ↦ (((k.factorial : ℝ)⁻¹) • M ^ k) * X) (exp M * X) at hh
  apply (ContinuousLinearMap.hasSum_exp_apply (leftMul M) X).unique
  change HasSum (fun k : ℕ ↦ ((k.factorial : ℝ)⁻¹) • (of ((leftMul M ^ k) X))) (exp M * X)
  simp only [hp]
  simp only [smul_mul_assoc] at hh
  exact hh

/-- Exponentiating right multiplication gives right multiplication by the exponential. -/
private theorem exp_rightMul (M X : Matrix (Fin n) (Fin n) K) :
    (exp (rightMul M)) X = (X * exp M : Matrix _ _ K) := by
  have hp (k : ℕ) (Y : Matrix (Fin n) (Fin n) K) : (rightMul M ^ k) Y = Y * M ^ k := by
    induction k with
    | zero => exact (mul_one Y).symm
    | succ k ih =>
      rw [pow_succ' (rightMul M), pow_succ M]
      change of ((rightMul M ^ k) Y) * M = _
      rw [ih]
      exact Matrix.mul_assoc Y (M ^ k) M
  have h1 := ContinuousLinearMap.hasSum_exp_apply (rightMul M) (1 : Matrix (Fin n) (Fin n) K)
  simp only [hp, one_mul] at h1
  have hM : (exp (rightMul M)) (1 : Matrix (Fin n) (Fin n) K) = exp M := by
    exact h1.tsum_eq.symm.trans (congrFun (exp_eq_tsum (𝔸 := Matrix (Fin n) (Fin n) K) ℝ) M).symm
  have hh := h1.map (leftMul X) (leftMul X).continuous
  rw [hM] at hh
  change HasSum (fun k : ℕ ↦ X * (((k.factorial : ℝ)⁻¹) • M ^ k)) (X * exp M) at hh
  apply (ContinuousLinearMap.hasSum_exp_apply (rightMul M) X).unique
  change HasSum (fun k : ℕ ↦ ((k.factorial : ℝ)⁻¹) • (of ((rightMul M ^ k) X))) (X * exp M)
  simp only [hp]
  simp only [mul_smul_comm] at hh
  exact hh

/-- The exponential of an inner derivation acts by conjugation, also for quaternionic
coefficients. The real-linear realization needs no choice of matrix operator norm. -/
theorem exp_inner_apply {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]
    (f : E →L[ℝ] (Fin n → Fin n → K)) (A : E →L[ℝ] E) (M : Matrix (Fin n) (Fin n) K)
    (h : ∀ x, f (A x) = (M * of (f x) - of (f x) * M : Matrix (Fin n) (Fin n) K)) (x : E) :
    f ((exp A) x) = (exp M * of (f x) * exp (-M) : Matrix (Fin n) (Fin n) K) := by
  let +nondep : NormedAlgebra ℚ (Entries K n →L[ℝ] Entries K n) := .restrictScalars ℚ ℝ _
  have inter (y : E) : f (A y) = (leftMul M + rightMul (-M)) (f y) := by
    change f (A y) = (M * of (f y) + of (f y) * -M : Matrix _ _ K)
    rw [h, mul_neg, sub_eq_add_neg]
  have hc : Commute (leftMul M) (rightMul (-M)) := by
    apply ContinuousLinearMap.ext
    intro Y
    exact (Matrix.mul_assoc M Y (-M)).symm
  rw [ContinuousLinearMap.map_exp_apply_of_intertwines f A _ inter,
    NormedSpace.exp_add_of_commute hc]
  change exp (leftMul M) ((exp (rightMul (-M))) (of (f x))) = _
  rw [exp_rightMul, exp_leftMul, Matrix.mul_assoc]

end Matrix
