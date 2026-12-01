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

/-- Exact units and composition, and the sharp signed norm bounds, ⟨1⟩1–2. -/
theorem signedBounds (h : Small v η δ) (p : Signed v) :
    p.D 1 = 1 ∧ p.T 1 = 1 ∧ (∀ x, p.T (p.D x) = x) ∧
    Close (rho η) (fun X ↦ p.D (p.T X)) (onSA h.data.positive) ∧
    (∀ x, ‖p.D x‖ ≤ (1 + δ) * ‖x‖) ∧
    ∀ X, ‖p.T X‖ ≤ (1 + 2 * budget η δ) * ‖X‖ := by
  sorry

/-- Signed multiplicativity bound, `t3-signed-legs` ⟨1⟩3. -/
theorem signedProduct (h : Small v η δ) (p : Signed v) (x y : JBModel s) :
    ‖p.T (jordanMul (p.D x) (p.D y)) - x * y‖ ≤ δ / (1 - δ) * ‖x‖ * ‖y‖ := by
  sorry

end AlmostIdempotent.Factorization
