/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.StateRepair

/-!
# Small-budget estimates and the anchor state

## Implementation notes

Perturbing the allowed distortion gives transfer bounds at zero budget. The repaired
state extends a contractive unit test on the model to the ambient hermitian operators.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- The spectral error is nonnegative on the small interval. -/
theorem Small.cycleRho_nonneg (h : Small v η δ) : 0 ≤ rho η := by
  have hnear := Real.sqrt_pos.mpr (show 0 < 1 - 4 * η by linarith [h.eta_lt])
  have hle := Real.sqrt_le_one.mpr (show 1 - 4 * η ≤ 1 by linarith [h.eta_nonneg])
  unfold rho
  exact mul_nonneg (by norm_num) (sub_nonneg.mpr (by rwa [le_inv_comm₀ zero_lt_one hnear, inv_one]))

/-- The sum of the three errors is nonnegative. -/
theorem Small.budget_nonneg (h : Small v η δ) : 0 ≤ budget η δ :=
  add_nonneg (add_nonneg h.eta_nonneg h.cycleRho_nonneg) h.delta_nonneg

/-- A bound for fixed data that holds for every positive budget extends to budget zero
by increasing the allowed distortion. The admissible upper endpoint is positive. -/
theorem Small.le_mul_budget (h : Small v η δ) {x c : ℝ} (hc : 0 ≤ c)
    (H : ∀ δ', Small v η δ' → 0 < budget η δ' → x ≤ c * budget η δ') :
    x ≤ c * budget η δ := by
  rcases h.budget_nonneg.eq_or_lt with he | hp
  · rw [← he, mul_zero]
    apply le_of_forall_pos_le_add
    intro ε hε
    let t := min normalizeThreshold (ε / (c + 1))
    have ht : 0 < t := lt_min (by norm_num [normalizeThreshold, sandwichConst]) (by positivity)
    have hδ₀ : δ = 0 := by
      unfold budget at he
      linarith [h.cycleRho_nonneg, h.eta_nonneg, h.delta_nonneg]
    have hbudget : budget η t = t := by unfold budget at he ⊢; linarith
    have ht₁ := min_le_left normalizeThreshold (ε / (c + 1))
    have hh : Small v η t := { h with
      delta_nonneg := ht.le
      delta_lt := lt_of_le_of_lt ht₁ (by norm_num [normalizeThreshold, sandwichConst])
      small := by rw [hbudget]; exact ht₁
      iso := { h.iso with
        norm_ge := fun a ↦ (mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg a)).trans
          (h.iso.norm_ge a)
        norm_le := fun a ↦ (h.iso.norm_le a).trans (mul_le_mul_of_nonneg_right
          (by linarith) (norm_nonneg a))
        map_mul := fun a b ↦ (h.iso.map_mul a b).trans (mul_le_mul_of_nonneg_right
          (mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg a)) (norm_nonneg b)) } }
    have hx := H t hh (by rwa [hbudget])
    rw [hbudget] at hx
    have htε : t * (c + 1) ≤ ε := (le_div_iff₀ (by linarith)).mp (min_le_right _ _)
    linarith
  · exact H δ h hp

/-- The state used at the anchor is contractive on every hermitian input. -/
private theorem state_abs_le {σ : SA E →ₗ[ℝ] ℝ} (hu : σ 1 = 1)
    (hp : ∀ X, 0 ≤ X → 0 ≤ σ X) (X : SA E) : |σ X| ≤ ‖X‖ := by
  have hm : Monotone σ := by
    intro x y hxy
    simpa [map_sub] using hp (y - x) (sub_nonneg.mpr hxy)
  have hlo : -(‖X‖ • (1 : SA E)) ≤ X := by
    change -(‖(X : Op E)‖ • (1 : Op E)) ≤ X.val
    simpa only [Algebra.algebraMap_eq_smul_one] using X.property.neg_algebraMap_norm_le_self
  have hhi : X ≤ ‖X‖ • (1 : SA E) := by
    change X.val ≤ ‖(X : Op E)‖ • (1 : Op E)
    simpa only [Algebra.algebraMap_eq_smul_one] using X.property.le_algebraMap_norm_self
  exact abs_le.mpr ⟨by simpa [hu] using hm hlo, by simpa [hu] using hm hhi⟩

/-- A contractive normalized anchor test on the model gives an ambient state whose
error on an encoded model element is at most twice the budget times the encoded norm. -/
theorem readoutAnchor (h : Small v η δ) (p : Signed v) (f : JBModel s →ₗ[ℝ] ℝ)
    (hu : f 1 = 1) (hf : ∀ y, |f y| ≤ ‖y‖) :
    ∃ σ : SA E →ₗ[ℝ] ℝ, (∀ X, 0 ≤ X → 0 ≤ σ X) ∧ (∀ X, |σ X| ≤ ‖X‖) ∧
      ∀ y, |σ (p.D y) - f y| ≤ 2 * budget η δ * ‖p.D y‖ := by
  obtain ⟨_, ht₁, hid, _, _, ht⟩ := signedBounds h p
  have hnonneg := mul_nonneg (show (0 : ℝ) ≤ 2 by norm_num) h.budget_nonneg
  obtain ⟨σ, hσ₁, hp, hc⟩ := stateRepair (f.comp p.T) (by simp [ht₁, hu]) hnonneg
    (fun X ↦ (hf _).trans (ht X))
  refine ⟨σ, hp, state_abs_le hσ₁ hp, fun y ↦ ?_⟩
  simpa only [LinearMap.comp_apply, hid, Real.norm_eq_abs] using hc (p.D y)

end AlmostIdempotent.Factorization
