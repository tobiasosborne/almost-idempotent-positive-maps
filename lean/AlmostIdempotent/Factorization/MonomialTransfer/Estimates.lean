/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.SignedLegs
public import AlmostIdempotent.Factorization.ProductRecovery.ModelNorm

/-!
# Parameters and state estimates for Jordan products

## Implementation notes
The spectral majorant absorbs three times the idempotence defect. State estimates
use the pre-GNS norm so they also apply to nonhermitian products.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

open scoped ComplexOrder

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- The spectral correction dominates three times the idempotence defect. -/
theorem Small.rho_ge (h : Small v η δ) : 3 * η ≤ rho η := by
  let r := Real.sqrt (1 - 4 * η)
  have he := h.eta_nonneg
  have hp : 0 < 1 - 4 * η := by linarith [h.eta_lt]
  have hr : 0 < r := Real.sqrt_pos.mpr hp
  have hrs : r ^ 2 = 1 - 4 * η := Real.sq_sqrt hp.le
  have hr' : r ≤ 1 - 2 * η := by nlinarith [sq_nonneg (1 - r)]
  have hi : 1 + 2 * η ≤ r⁻¹ := by
    rw [← one_div, le_div_iff₀ hr]
    nlinarith [mul_le_mul_of_nonneg_left hr' (by linarith : 0 ≤ 1 + 2 * η), sq_nonneg η]
  change _ ≤ 3 / 2 * (r⁻¹ - 1)
  linarith

/-- The budget absorbs four times the defect, including the spectral correction. -/
theorem Small.budget_bounds (h : Small v η δ) :
    4 * η ≤ budget η δ ∧ δ ≤ budget η δ ∧ rho η ≤ budget η δ := by
  have he := h.eta_nonneg
  have hρ := h.rho_ge
  unfold budget
  constructor
  · linarith [h.delta_nonneg]
  constructor <;> linarith [h.delta_nonneg]

/-- Every small budget is inside the N1 interval. -/
theorem Small.budget_le_n1 (h : Small v η δ) : budget η δ ≤ n1Threshold :=
  h.small.trans (by norm_num [normalizeThreshold, sandwichConst, n1Threshold])

/-- N1 estimates also hold at any enlarged defect in the N1 interval. -/
theorem Small.toN1 (h : Small v η δ) {u : ℝ} (hu : η ≤ u) (hu' : u ≤ n1Threshold) :
    N1.Hypotheses Φ u :=
  ⟨h.data.positive, h.data.unital, h.eta_nonneg.trans hu, hu', fun X ↦
    (h.data.defect X).trans (mul_le_mul_of_nonneg_right hu (norm_nonneg _))⟩

/-- N1 hypotheses at the supplied defect. -/
theorem Small.n1 (h : Small v η δ) : N1.Hypotheses Φ η :=
  h.toN1 le_rfl ((by linarith [h.budget_bounds.1, h.eta_nonneg] : η ≤ budget η δ).trans
    h.budget_le_n1)

/-- The budget is at most one hundredth on the normalization interval. -/
theorem Small.budget_le_hundredth (h : Small v η δ) : budget η δ ≤ 1 / 100 :=
  h.small.trans (by norm_num [normalizeThreshold, sandwichConst])

/-- The forward map is bounded by 1.01, including in the zero-budget case. -/
theorem Small.forward_bound (h : Small v η δ) (p : Signed v) (a : JBModel s) :
    ‖p.D a‖ ≤ (101 / 100) * ‖a‖ := by
  apply ((signedBounds h p).2.2.2.2.1 a).trans
  gcongr
  linarith [h.budget_bounds.2.1, h.budget_le_hundredth]

/-- The ambient Jordan product distributes over two sums. -/
theorem jordan_add_add (x z y w : SA E) :
    jordanMul (x + z) (y + w) =
      jordanMul x y + jordanMul x w + jordanMul y z + jordanMul z w := by
  apply Subtype.ext
  simp only [coe_jordanMul, AddSubgroup.coe_add, add_mul, mul_add, smul_add]
  abel

/-- The weighted operator seminorm bounds every pulled-back state seminorm. -/
theorem state_le_weighted (h : N1.Hypotheses Φ η) (ρ : N1.State E) (x : Op E) :
    N1.stateSeminorm (N1.weightedState h ρ) x ≤ weighted Φ x :=
  Real.sqrt_le_sqrt ((le_abs_self _).trans (N1.expect_abs_le ρ
    (h.positive.isSelfAdjoint_map (.star_mul_self x))))

/-- Subadditivity follows by testing the triangle inequality in each state. -/
theorem weighted_add_le (h : N1.Hypotheses Φ η) (x y : Op E) :
    weighted Φ (x + y) ≤ weighted Φ x + weighted Φ y := by
  apply weighted_le_of_states h _ (add_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))
  intro ρ
  exact (N1.stateSeminorm_add_le _ _ _).trans
    (add_le_add (state_le_weighted h ρ x) (state_le_weighted h ρ y))

/-- The weighted norm is bounded by the ambient operator norm. -/
theorem weighted_le_norm (h : N1.Hypotheses Φ η) (x : Op E) : weighted Φ x ≤ ‖x‖ :=
  weighted_le_of_states h _ (norm_nonneg _) fun _ ↦ N1.stateSeminorm_le_norm _ _

/-- Real homogeneity of the weighted seminorm. -/
theorem weighted_smul (t : ℝ) (x : Op E) : weighted Φ (t • x) = |t| * weighted Φ x := by
  simp only [weighted, star_smul, star_trivial, smul_mul_assoc, mul_smul_comm,
    LinearMap.map_smul_of_tower, norm_smul, Real.norm_eq_abs]
  rw [← mul_assoc, ← sq, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq (abs_nonneg _)]

/-- Squaring a hermitian contraction gives an effect. -/
theorem sa_sq_le_one (x : SA E) (hx : ‖x‖ ≤ 1) : (x : Op E) ^ 2 ≤ 1 := by
  apply (CStarAlgebra.norm_le_one_iff_of_nonneg _ x.property.sq_nonneg).mp
  exact (norm_pow_le' _ (by decide : 0 < 2)).trans (by
    simpa using pow_le_pow_left₀ (norm_nonneg (x : Op E)) hx 2)

/-- A contraction on the left contracts every state seminorm. -/
theorem state_mul_le (ρ : N1.State E) (x y : SA E) (hx : ‖x‖ ≤ 1) :
    N1.stateSeminorm ρ ((x : Op E) * y) ≤ N1.stateSeminorm ρ y := by
  apply Real.sqrt_le_sqrt
  apply Complex.re_le_re (ρ.val.monotone ?_)
  simpa only [star_mul, x.property.star_eq, y.property.star_eq, sq, mul_assoc, one_mul] using
    y.property.conjugate_le_conjugate (sa_sq_le_one x hx)

/-- Triangle inequality for the symmetrized product in a state seminorm. -/
theorem state_jordan_le (ρ : N1.State E) (x y : SA E) :
    N1.stateSeminorm ρ (jordanMul x y) ≤
      (N1.stateSeminorm ρ ((x : Op E) * y) + N1.stateSeminorm ρ ((y : Op E) * x)) / 2 := by
  have hhalf (v : Op E) : N1.stateSeminorm ρ ((2⁻¹ : ℝ) • v) = 2⁻¹ * N1.stateSeminorm ρ v := by
    change ‖ρ.val.toPreGNS ((2⁻¹ : ℝ) • v)‖ = 2⁻¹ * ‖ρ.val.toPreGNS v‖
    rw [← Complex.coe_smul, map_smul, norm_smul]
    norm_num
  rw [coe_jordanMul, hhalf]
  linarith [N1.stateSeminorm_add_le ρ ((x : Op E) * y) ((y : Op E) * x)]

end AlmostIdempotent.Factorization
