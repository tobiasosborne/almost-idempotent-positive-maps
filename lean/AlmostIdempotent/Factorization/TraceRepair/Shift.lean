/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.TraceRepair.SmallMatrix
public import AlmostIdempotent.Factorization.TracePairing
public import AlmostIdempotent.Factorization.Coordinates

/-!
# Scalar trace shifts for supported encoders

## Implementation notes

The centering estimate uses the global unit. On the other coordinates the centered input is
a scalar multiple of their unit, including any trivial matrix coordinates.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- A scalar trace shift corrects a signed insertion when the centered squares fit inside
the order-unit ball of the same radius. -/
theorem shiftedEncoder {B : Type*} [NormedAddCommGroup B] [NormedSpace ℝ B] [Mul B]
    (h : Small v η δ) (p : Signed v) (L : B →ₗ[ℝ] JBModel s) (τ : B →ₗ[ℝ] ℝ)
    (ht : ∀ x, |τ x| ≤ ‖x‖)
    (hc : ∀ x, ‖L (x * x) - τ (x * x) • 1‖ ≤ τ (x * x)) :
    LocalEncoder p L (1 * budget η δ) := by
  let D := p.D.comp L + δ • τ.smulRight (1 : SA E)
  refine ⟨D, ?_, ?_⟩
  · intro x
    let t := τ (x * x)
    let z := L (x * x) - t • 1
    have hz : ‖p.D z‖ ≤ (1 + δ) * t := ((signedBounds h p).2.2.2.2.1 z).trans
      (mul_le_mul_of_nonneg_left (hc x) (by linarith [h.delta_nonneg]))
    have hlo := (p.D z).property.neg_algebraMap_norm_le_self
    have hmono : algebraMap ℝ (Op E) ‖p.D z‖ ≤ algebraMap ℝ (Op E) ((1 + δ) * t) := by
      simpa only [Algebra.algebraMap_eq_smul_one] using
        smul_le_smul_of_nonneg_right hz (zero_le_one : (0 : Op E) ≤ 1)
    have hsum := neg_le_iff_add_nonneg.mp ((neg_le_neg hmono).trans hlo)
    change 0 ≤ (p.D (L (x * x))).val + δ • t • (1 : Op E)
    convert hsum using 1
    simp only [z, map_sub, map_smul, (signedBounds h p).1, AddSubgroup.coe_sub,
      selfAdjoint.val_smul, selfAdjoint.val_one, Algebra.algebraMap_eq_smul_one, add_mul, one_mul,
      add_smul, smul_smul]
    abel
  · intro x
    change ‖p.D (L x) + δ • τ x • (1 : SA E) - p.D (L x)‖ ≤ _
    rw [add_sub_cancel_left, smul_smul, norm_smul, Real.norm_eq_abs, abs_mul,
      abs_of_nonneg h.delta_nonneg, one_mul]
    have hunit : ‖(1 : SA E)‖ ≤ 1 := ContinuousLinearMap.norm_id_le
    exact (mul_le_of_le_one_right (mul_nonneg h.delta_nonneg (abs_nonneg _)) hunit).trans
      (mul_le_mul h.delta_le_budget (ht x) (abs_nonneg _) (h.delta_nonneg.trans h.delta_le_budget))

/-- The unit of a JB algebra has norm at most one, including a trivial summand. -/
private theorem norm_unit_le_one (B : Type*) [UnitalJBAlgebra B] : ‖(1 : B)‖ ≤ 1 := by
  have hn := IsJBNorm.norm_sq (1 : B)
  rw [one_mul] at hn
  have bound (r : ℝ) (hr : r = r ^ 2) : r ≤ 1 := by
    by_contra! h
    nlinarith [mul_pos (sub_pos.mpr h) (zero_lt_one.trans h)]
  exact bound _ hn

/-- At every unused coordinate the centered square is a scalar multiple of the unit. -/
theorem norm_neg_smul_unit {B : Type*} [UnitalJBAlgebra B] {t : ℝ} (ht : 0 ≤ t) :
    ‖(0 : B) - t • 1‖ ≤ t := by
  simp only [zero_sub, norm_neg, norm_smul, Real.norm_eq_abs, abs_of_nonneg ht]
  exact mul_le_of_le_one_right ht (norm_unit_le_one B)

/-- Center a spin square by its scalar part. The scalar part dominates the vector norm. -/
theorem spinCenteredSquare (i : Fin s.spin.length) (x : SpinFactor (s.spin.get i)) :
    ‖spinInsert i (x * x) - (x * x).scalar • 1‖ ≤ (x * x).scalar := by
  let t := (x * x).scalar
  have ht : t = x.scalar ^ 2 + ‖x.vec‖ ^ 2 := by
    simp [t, SpinFactor.mul_scalar, pow_two]
  have hpos : 0 ≤ t := ht ▸ by positivity
  have hv : ‖(x * x).vec‖ ≤ t := by
    rw [SpinFactor.mul_vec, ← add_smul, norm_smul, Real.norm_eq_abs, ← two_mul,
      abs_mul, abs_two, ht]
    nlinarith [sq_abs x.scalar, sq_nonneg (|x.scalar| - ‖x.vec‖)]
  have hs : ∀ j, ‖Function.update (0 : (k : Fin s.spin.length) → SpinFactor (s.spin.get k))
      i (x * x) j - t • 1‖ ≤ t := by
    intro j
    by_cases hj : j = i
    · subst j
      rw [Function.update_self]
      change |t - t * 1| + ‖(x * x).vec - t • 0‖ ≤ t
      simpa using hv
    · rw [Function.update_of_ne hj]
      exact norm_neg_smul_unit hpos
  simp only [spinInsert, Prod.norm_def, max_le_iff, Prod.fst_sub, Prod.snd_sub, Prod.smul_fst,
    Prod.smul_snd, Prod.fst_one, Prod.snd_one]
  refine ⟨(pi_norm_le_iff_of_nonneg hpos).mpr hs, ?_, ?_, ?_, ?_⟩ <;>
    exact (pi_norm_le_iff_of_nonneg hpos).mpr fun _ ↦ norm_neg_smul_unit hpos

/-- The selected matrix coordinate is centered by its half trace. The other coordinates are
bounded by the radius times their respective unit norms. -/
theorem centeredMatrixCoordinate {K : Type} [Ring K] [StarRing K] [Algebra ℝ K]
    [StarModule ℝ K] {ι : Type*} [Fintype ι] [DecidableEq ι] {r : ι → ℕ}
    [∀ j, HermMat.StandardCase K (r j)] (i : ι) (x : HermMat K (r i)) {t : ℝ}
    (hc : ‖x - t • 1‖ ≤ t) :
    ‖Function.update (0 : (j : ι) → HermMat K (r j)) i x - t • 1‖ ≤ t := by
  have ht := (norm_nonneg _).trans hc
  apply (pi_norm_le_iff_of_nonneg ht).mpr
  intro j
  change ‖Function.update (0 : (k : ι) → HermMat K (r k)) i x j - t • (1 : HermMat K (r j))‖ ≤ t
  by_cases hj : j = i
  · subst j
    simpa using hc
  · rw [Function.update_of_ne hj]
    exact norm_neg_smul_unit ht

end AlmostIdempotent.Factorization
