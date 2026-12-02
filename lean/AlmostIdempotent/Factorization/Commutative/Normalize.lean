/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.StateRepair
public import Mathlib.Analysis.Normed.Module.HahnBanach

/-!
# Unital completion of a positive encoder

## Implementation notes

Scale the raw map down and fill its missing positive effect using a scalar state.
This only uses the order and norm of the target operator algebra.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E M : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable [NormedAddCommGroup M] [NormedSpace ℝ M]

/-- A nonzero ambient space admits a positive normalized real functional of norm one. -/
theorem ambientState [Nontrivial E] :
    ∃ f : SA E →ₗ[ℝ] ℝ, f 1 = 1 ∧ (∀ X, 0 ≤ X → 0 ≤ f X) ∧ ∀ X, ‖f X‖ ≤ ‖X‖ := by
  have h₁ : ‖(1 : SA E)‖ = 1 := (norm_one : ‖(1 : Op E)‖ = 1)
  obtain ⟨g, hg, hu⟩ := exists_dual_vector ℝ (1 : SA E) (by rw [h₁]; norm_num)
  have hg' (X : SA E) : ‖g X‖ ≤ ‖X‖ := by simpa [hg] using g.le_opNorm X
  obtain ⟨f, hf, hp, hc⟩ := stateRepair g.toLinearMap (hu.trans h₁) (a := 0) le_rfl
    (fun X ↦ by simpa [Real.norm_eq_abs] using hg' X)
  refine ⟨f, hf, hp, fun X ↦ ?_⟩
  have he : ‖f X - g X‖ ≤ 0 * ‖X‖ := hc X
  have hfg : f X = g X := by simpa only [zero_mul, norm_le_zero_iff, sub_eq_zero] using he
  rw [hfg]
  exact hg' X

/-- Add a state times the missing effect and divide by the common scale. -/
noncomputable def fillUnit {B : Type*} [NormedAddCommGroup B] [NormedSpace ℝ B]
    (R : M →ₗ[ℝ] B) (f : M →ₗ[ℝ] ℝ) (k : B) (a : ℝ) : M →ₗ[ℝ] B :=
  (1 + a)⁻¹ • (R + f.smulRight k)

/-- The perturbation estimate for filling the unit is valid in any real normed target. -/
theorem fillUnit_close {B : Type*} [NormedAddCommGroup B] [NormedSpace ℝ B]
    (R A : M →ₗ[ℝ] B) (f : M →ₗ[ℝ] ℝ) {k : B} {a : ℝ} (ha : 0 ≤ a)
    (hr : Close a R A) (hn : ∀ x, ‖A x‖ ≤ (1 + 4 * a) * ‖x‖)
    (hf' : ∀ x, ‖f x‖ ≤ ‖x‖) (hkn : ‖k‖ ≤ 2 * a) :
    Close (4 * a) (fillUnit R f k a) A := by
  let D := fillUnit R f k a
  have hpos : 0 < 1 + a := by linarith
  intro x
  have heq : (1 + a) • (D x - A x) = (R x - A x) + f x • k - a • A x := by
    change (1 + a) • ((1 + a)⁻¹ • (R x + f x • k) - A x) = _
    rw [smul_sub, smul_smul, mul_inv_cancel₀ hpos.ne', one_smul, add_smul, one_smul]
    abel
  apply le_of_mul_le_mul_left _ hpos
  calc
    (1 + a) * ‖D x - A x‖ = ‖(R x - A x) + f x • k - a • A x‖ := by
      rw [← heq, norm_smul, Real.norm_of_nonneg hpos.le]
    _ ≤ ‖R x - A x‖ + ‖f x • k‖ + ‖a • A x‖ :=
      (norm_sub_le _ _).trans (add_le_add (norm_add_le _ _) le_rfl)
    _ ≤ a * ‖x‖ + ‖x‖ * (2 * a) + a * ((1 + 4 * a) * ‖x‖) := by
      simp only [norm_smul, Real.norm_of_nonneg ha]
      gcongr <;> first | exact hr x | exact hf' x | exact hn x
    _ = _ := by ring

/-- Fill the defect of the unit by a positive multiple of a state. All estimates are in
the ambient operator norm. The signed reference map need only be bounded and unital. -/
theorem completeEncoder {u : M} {P : M → Prop} (R A : M →ₗ[ℝ] SA E) {a : ℝ} (ha : 0 ≤ a)
    (hu : ‖u‖ ≤ 1) (hA : A u = 1) (hR : ∀ x, P x → 0 ≤ R x)
    (hr : Close a R A) (hn : ∀ x, ‖A x‖ ≤ (1 + 4 * a) * ‖x‖)
    (f : M →ₗ[ℝ] ℝ) (hf : f u = 1) (hp : ∀ x, P x → 0 ≤ f x)
    (hf' : ∀ x, ‖f x‖ ≤ ‖x‖) :
    ∃ D : M →ₗ[ℝ] SA E, (∀ x, P x → 0 ≤ D x) ∧ D u = 1 ∧ Close (4 * a) D A := by
  let k : SA E := a • 1 - (R u - 1)
  let D := (1 + a)⁻¹ • (R + f.smulRight k)
  have hpos : 0 < 1 + a := by linarith
  have hunit : ‖R u - 1‖ ≤ a := by
    simpa only [hA, mul_one] using (hr u).trans (mul_le_mul_of_nonneg_left hu ha)
  have hk : 0 ≤ (k : Op E) := by
    change 0 ≤ a • (1 : Op E) - ((R u : Op E) - 1)
    apply sub_nonneg.mpr
    have hh := (R u - 1).property.le_algebraMap_norm_self
    rw [Algebra.algebraMap_eq_smul_one] at hh
    exact hh.trans (smul_le_smul_of_nonneg_right hunit zero_le_one)
  have hkn : ‖k‖ ≤ 2 * a := by
    have h₁ : ‖(1 : SA E)‖ ≤ 1 := ContinuousLinearMap.norm_id_le
    calc
      _ ≤ ‖a • (1 : SA E)‖ + ‖R u - 1‖ := norm_sub_le _ _
      _ ≤ a * 1 + a := by rw [norm_smul, Real.norm_of_nonneg ha]; gcongr
      _ = _ := by ring
  refine ⟨D, ?_, ?_, ?_⟩
  · intro x hx
    change 0 ≤ (1 + a)⁻¹ • ((R x : Op E) + f x • (k : Op E))
    exact smul_nonneg (inv_nonneg.mpr hpos.le) (add_nonneg (hR x hx) (smul_nonneg (hp x hx) hk))
  · change (1 + a)⁻¹ • (R u + f u • k) = 1
    rw [hf, one_smul, show R u + k = (1 + a) • 1 by dsimp [k]; rw [add_smul, one_smul]; abel,
      smul_smul, inv_mul_cancel₀ hpos.ne', one_smul]
  · exact fillUnit_close R A f ha hr hn hf' hkn

end AlmostIdempotent.Factorization
