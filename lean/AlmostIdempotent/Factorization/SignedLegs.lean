/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Requirements

/-!
# Signed legs on a supplied model

## Implementation notes
The small-parameter branch shares one set of hypotheses for all block workers.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Small-regime hypotheses of `t3-linear-general` ⟨1⟩3. -/
structure Small (v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ) (η δ : ℝ) : Prop where
  /-- Ambient positive unital map with its defect bound. -/
  data : Data Φ η
  /-- Lower endpoint of the spectral interval. -/
  eta_nonneg : 0 ≤ η
  /-- Binomial-series convergence interval. -/
  eta_lt : η < 1 / 4
  /-- Lower endpoint of the model error. -/
  delta_nonneg : 0 ≤ δ
  /-- Strict bound guaranteeing bounded inversion. -/
  delta_lt : δ < 1
  /-- The given equivalence has the specified norm and product distortion. -/
  iso : RangeIso δ v
  /-- Both raw unit errors are within the normalization interval. -/
  small : budget η δ ≤ normalizeThreshold

/-- Construct the range inclusion and v⁻¹P on hermitians, `t3-signed-legs` ⟨1⟩1. -/
theorem signedExists (v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ) : Nonempty (Signed v) := by
  let D : JBModel s →ₗ[ℝ] SA E :=
    { toFun := fun x ↦ ⟨v x, N1.range_sa (v x)⟩
      map_add' := fun x y ↦ Subtype.ext
        (congrArg (fun z : rangeAlgebra Φ ↦ z.val) (v.map_add x y))
      map_smul' := fun t x ↦ Subtype.ext
        (congrArg (fun z : rangeAlgebra Φ ↦ z.val) (v.map_smul t x)) }
  let P : SA E →ₗ[ℝ] rangeAlgebra Φ :=
    { toFun := fun X ↦ ⟨spectralIdempotentSA Φ X, LinearMap.mem_range_self _ _⟩
      map_add' := fun _ _ ↦ Subtype.ext (map_add _ _ _)
      map_smul' := fun _ _ ↦ Subtype.ext (map_smul _ _ _) }
  exact ⟨D, v.symm.toLinearMap.comp P, fun _ ↦ rfl,
    fun X ↦ congrArg Subtype.val (v.apply_symm_apply (P X))⟩

/-- On the small interval the inverse square root in the projection bound is at least one. -/
private theorem Small.rho_nonneg (h : Small v η δ) : 0 ≤ rho η := by
  have hs : 0 < Real.sqrt (1 - 4 * η) := Real.sqrt_pos.2 (by linarith [h.eta_lt])
  have hs₁ : Real.sqrt (1 - 4 * η) ≤ 1 := Real.sqrt_le_one.mpr (by linarith [h.eta_nonneg])
  exact mul_nonneg (by norm_num) (sub_nonneg.mpr ((one_le_inv₀ hs).mpr hs₁))

/-- The repair budget lies inside the interval used by the N1 projection estimates. -/
private theorem Small.budget_le_n1Threshold (h : Small v η δ) : budget η δ ≤ n1Threshold :=
  h.small.trans (by norm_num [normalizeThreshold, sandwichConst, n1Threshold])

/-- The defect bound in the small repair regime suffices for the N1 projection theorems. -/
private theorem Small.n1Hypotheses (h : Small v η δ) : N1.Hypotheses Φ η := by
  have hη : η ≤ budget η δ := by
    unfold budget
    linarith [h.rho_nonneg, h.delta_nonneg]
  exact ⟨h.data.positive, h.data.unital, h.eta_nonneg, hη.trans h.budget_le_n1Threshold,
    h.data.defect⟩

/-- The decoder coefficient absorbs both projection error and inverse norm distortion. -/
private theorem signed_decoder_scale (h : Small v η δ) :
    1 + rho η ≤ (1 - δ) * (1 + 2 * budget η δ) := by
  have hs : 0 ≤ budget η δ :=
    add_nonneg (add_nonneg h.eta_nonneg h.rho_nonneg) h.delta_nonneg
  have hδ : δ ≤ 1 / 2 := by
    calc
      δ ≤ budget η δ := le_add_of_nonneg_left (add_nonneg h.eta_nonneg h.rho_nonneg)
      _ ≤ n1Threshold := h.budget_le_n1Threshold
      _ ≤ 1 / 2 := by norm_num [n1Threshold]
  have hρδ : rho η + δ ≤ budget η δ := by
    unfold budget
    linarith [h.eta_nonneg]
  have hscale := mul_le_mul_of_nonneg_right (show 1 ≤ 2 * (1 - δ) by linarith) hs
  nlinarith only [hρδ, hscale]

/-- Exact units and composition, and the sharp signed norm bounds, ⟨1⟩1–2. -/
theorem signedBounds (h : Small v η δ) (p : Signed v) :
    p.D 1 = 1 ∧ p.T 1 = 1 ∧ (∀ x, p.T (p.D x) = x) ∧
    Close (rho η) (fun X ↦ p.D (p.T X)) (onSA h.data.positive) ∧
    (∀ x, ‖p.D x‖ ≤ (1 + δ) * ‖x‖) ∧
    ∀ X, ‖p.T X‖ ≤ (1 + 2 * budget η δ) * ‖X‖ := by
  have hN := h.n1Hypotheses
  have hv : v 1 = rangeOne Φ := h.iso.map_unit
  have hclose : Close (rho η) (fun X ↦ p.D (p.T X)) (onSA h.data.positive) := by
    intro X
    change ‖(p.D (p.T X) : Op E) - Φ X‖ ≤ rho η * ‖X‖
    rw [p.forward, p.backward, N1.projectionSA_eq hN X X.property]
    exact N1.projection_sub_le_sqrt hN X X.property
  refine ⟨?_, ?_, ?_, hclose, ?_, ?_⟩
  · apply Subtype.ext
    change (p.D 1 : Op E) = 1
    rw [p.forward, hv, N1.range_one_coe hN]
  · apply v.injective
    apply Subtype.ext
    rw [hv]
    exact p.backward 1
  · intro x
    apply v.injective
    apply Subtype.ext
    change (v (p.T (p.D x)) : Op E) = (v x : Op E)
    rw [p.backward, N1.projectionSA_eq hN _ (p.D x).property, p.forward]
    exact N1.range_fixed hN (v x)
  · intro x
    change ‖(p.D x : Op E)‖ ≤ _
    rw [p.forward]
    exact h.iso.norm_le x
  · intro X
    have hP : ‖v (p.T X)‖ ≤ (1 + rho η) * ‖X‖ := by
      change ‖(v (p.T X) : Op E)‖ ≤ _
      rw [← p.forward]
      change ‖p.D (p.T X)‖ ≤ _
      have hΦ : ‖onSA h.data.positive X‖ ≤ ‖X‖ :=
        h.data.positive.norm_map_le_of_isSelfAdjoint h.data.unital X.property
      calc
        _ ≤ ‖p.D (p.T X) - onSA h.data.positive X‖ + ‖onSA h.data.positive X‖ := by
          simpa only [sub_add_cancel] using
            norm_add_le (p.D (p.T X) - onSA h.data.positive X) (onSA h.data.positive X)
        _ ≤ rho η * ‖X‖ + ‖X‖ := add_le_add (hclose X) hΦ
        _ = (1 + rho η) * ‖X‖ := by ring
    apply le_of_mul_le_mul_left _ (sub_pos.mpr h.delta_lt)
    rw [← mul_assoc]
    exact (h.iso.norm_ge (p.T X)).trans
      (hP.trans (mul_le_mul_of_nonneg_right (signed_decoder_scale h) (norm_nonneg X)))

/-- Signed multiplicativity bound, `t3-signed-legs` ⟨1⟩3. -/
theorem signedProduct (h : Small v η δ) (p : Signed v) (x y : JBModel s) :
    ‖p.T (jordanMul (p.D x) (p.D y)) - x * y‖ ≤ δ / (1 - δ) * ‖x‖ * ‖y‖ := by
  have hmul : v (p.T (jordanMul (p.D x) (p.D y))) = rangeMul Φ (v x) (v y) := by
    apply Subtype.ext
    change (v (p.T (jordanMul (p.D x) (p.D y))) : Op E) =
      spectralIdempotentSA Φ (N1.circ (v x : Op E) (v y : Op E))
    rw [p.backward, N1.coe_jordanMul_eq_circ, p.forward, p.forward]
  have hnorm := h.iso.norm_ge (p.T (jordanMul (p.D x) (p.D y)) - x * y)
  change _ ≤ ‖v (p.T (jordanMul (p.D x) (p.D y)) - x * y)‖ at hnorm
  rw [map_sub, hmul] at hnorm
  calc
    _ ≤ δ * ‖x‖ * ‖y‖ / (1 - δ) := (le_div_iff₀' (sub_pos.mpr h.delta_lt)).mpr
      (hnorm.trans (h.iso.map_mul x y))
    _ = _ := by ring

end AlmostIdempotent.Factorization
