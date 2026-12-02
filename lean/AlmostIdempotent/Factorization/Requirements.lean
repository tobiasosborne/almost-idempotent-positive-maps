/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Constants
public import AlmostIdempotent.N1.Theorem
public import AlmostIdempotent.Structure.Theorem

/-!
# Range and weighted estimates supplied by upstream layers

## Implementation notes
The range target is the original projected product. The nonzero hypothesis is essential to its
norm-unit axiom.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

open scoped ComplexOrder

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {Φ : Op E →ₗ[ℂ] Op E} {η : ℝ}

/-- The nonzero qualification in `t2-class-unit` cannot be dropped from the call
in `t3-theorem` ⟨1⟩2: the unit of a zero-dimensional range has norm zero. -/
theorem zeroRange_not_normOnly [Subsingleton E] (Φ : Op E →ₗ[ℂ] Op E) :
    ¬ IsNormApproxJB 0 (rangeMul Φ) (rangeOne Φ) := by
  intro h
  have hn := h.norm_unit
  rw [Subsingleton.elim (rangeOne Φ) 0, norm_zero] at hn
  norm_num at hn

/-- The nonzero case of `t2-class-unit` ⟨1⟩1 for the original range.
The fixed ambient unit witnesses nontriviality of the range. -/
theorem forgetRangeOrder [Nontrivial E] {ε : ℝ} (hε : 0 ≤ ε)
    (hu : (rangeOne Φ : Op E) = 1) (hA : IsOrderedApproxJB ε (rangeMul Φ) (rangeOne Φ)) :
    IsNormApproxJB ε (rangeMul Φ) (rangeOne Φ) := by
  have hr : rangeOne Φ ≠ 0 := by
    intro h
    have h' : (rangeOne Φ : Op E) = 0 :=
      congrArg (fun x : rangeAlgebra Φ ↦ (x : Op E)) h
    exact one_ne_zero (hu.symm.trans h')
  let := nontrivial_of_ne _ _ hr
  exact N2.forgetOrder hε hA

/-- The nonzero N1 range with the original product and unit satisfies the norm axioms,
`t3-theorem` ⟨1⟩2 and `t2-class-unit` ⟨1⟩1. -/
theorem rangeNormOnly [Nontrivial E] (h : Data Φ η) (hη : η ≤ n3Threshold) :
    IsNormApproxJB (n1Const * η) (rangeMul Φ) (rangeOne Φ) := by
  have hn := h.defect 1
  rw [norm_one, mul_one] at hn
  have h₀ := (norm_nonneg _).trans hn
  let h₁ : N1.Hypotheses Φ η :=
    ⟨h.positive, h.unital, h₀, hη.trans effectiveMargins.1, h.defect⟩
  exact forgetRangeOrder (mul_nonneg (by norm_num [n1Const]) h₀)
    (N1.range_one_coe h₁) (N1.orderedApproxJB h₁)

/-- N2 specialized to the original range algebra, `t3-theorem` ⟨1⟩3.
This uses the model-to-range inclusion from `AlmostIdempotent.n2_main`. -/
theorem n2OnRange {ε : ℝ} (h₀ : 0 ≤ ε) (hε : ε ≤ n2Threshold)
    (hA : IsNormApproxJB ε (rangeMul Φ) (rangeOne Φ)) :
    ∃ (s : ModelSpec) (v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ), RangeIso (resetConstB * ε) v := by
  exact n2_main (rangeMul Φ) (rangeOne Φ) h₀ hε hA

/-- N1 + ordered-to-norm passage + N2, `t3-theorem` ⟨1⟩2–3. -/
theorem rangeModel [Nontrivial E] (h : Data Φ η) (hη : η ≤ n3Threshold) :
    ∃ (s : ModelSpec) (v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ),
      RangeIso (resetConstB * (n1Const * η)) v := by
  have hn := h.defect 1
  rw [norm_one, mul_one] at hn
  have h₀ := (norm_nonneg _).trans hn
  have hc : 0 ≤ n1Const := by norm_num [n1Const]
  exact n2OnRange (mul_nonneg hc h₀)
    ((mul_le_mul_of_nonneg_left hη hc).trans effectiveMargins.2.1) (rangeNormOnly h hη)

/-- Weighted seminorm of an ambient operator in `t3-albert-effective` (A2). -/
noncomputable def weighted (Φ : Op E →ₗ[ℂ] Op E) (x : Op E) := Real.sqrt ‖Φ (star x * x)‖

/-- Norm form of the state seminorm, used in (A3). Prove by applying the N1 hermitian
state norm test to Φ(z*z), with its positive sign. -/
theorem weighted_le_of_states (h : N1.Hypotheses Φ η) (z : Op E) {c : ℝ} (hc : 0 ≤ c)
    (hs : ∀ ρ : N1.State E, N1.stateSeminorm (N1.weightedState h ρ) z ≤ c) :
    weighted Φ z ≤ c := by
  apply Real.sqrt_le_iff.mpr
  refine ⟨hc, N1.norm_le_of_states (h.positive.isSelfAdjoint_map (.star_mul_self z))
    (sq_nonneg c) ?_⟩
  intro ρ
  have hp := ρ.val.map_nonneg (h.positive _ (star_mul_self_nonneg z))
  have hr : 0 ≤ N1.expect ρ (Φ (star z * z)) := (RCLike.nonneg_iff.mp hp).1
  rw [abs_of_nonneg hr]
  exact (Real.sqrt_le_iff.mp (hs ρ)).2

/-- State supremum of `n1-weighted-kadison`, used in linear transfer ⟨2⟩1. -/
theorem weightedKadison (h : N1.Hypotheses Φ η) (b z : SA E)
    (hb : (b : Op E) ∈ rangeAlgebra Φ) (hb₁ : ‖b‖ ≤ 1) :
    ‖Φ (jordanMul b z)‖ ≤ ‖Φ z‖ + 3 * Real.sqrt η * weighted Φ z + 4 * η * ‖z‖ := by
  have h₀ := h.nonneg
  apply N1.norm_le_of_states (h.positive.isSelfAdjoint_map (jordanMul b z).property)
  · unfold weighted
    positivity
  intro ρ
  have hstate := N1.weighted_kadison h ρ ⟨b, hb⟩ hb₁ z.property
  have hsq := IsSelfAdjoint.star_mul_self (z : Op E)
  have he := N1.expect_abs_le ρ (h.positive.isSelfAdjoint_map hsq)
  have hsemi : N1.stateSeminorm (N1.weightedState h ρ) z ≤ weighted Φ z :=
    Real.sqrt_le_sqrt ((le_abs_self _).trans he)
  exact hstate.trans (add_le_add_left (add_le_add_right
    (mul_le_mul_of_nonneg_left hsemi (show 0 ≤ (3 : ℝ) * Real.sqrt η by positivity)) _) _)

/-- Polarized square hole from `n1-holes` ⟨1⟩1 and QED, estimate (A3). -/
theorem weightedHole (h : N1.Hypotheses Φ η) (a b : SA E)
    (ha : (a : Op E) ∈ rangeAlgebra Φ) (hb : (b : Op E) ∈ rangeAlgebra Φ)
    (ha₁ : ‖a‖ ≤ 1) (hb₁ : ‖b‖ ≤ 1) :
    weighted Φ ((jordanMul a b : Op E) - spectralIdempotentSA Φ (jordanMul a b)) ≤
      12 * Real.sqrt η := by
  rw [N1.projectionSA_eq h _ (jordanMul a b).property]
  apply weighted_le_of_states h _ (by positivity)
  exact fun ρ ↦ N1.hole_state_le h ρ ⟨a, ha⟩ ⟨b, hb⟩ ha₁ hb₁

/-- The rationalized power-series estimate of `n1-spectral`. -/
theorem rho_le (h₀ : 0 ≤ η) (hη : η ≤ n1Threshold) : rho η ≤ 4 * η :=
  N1.sqrt_bound_le_linear h₀ hη

end AlmostIdempotent.Factorization
