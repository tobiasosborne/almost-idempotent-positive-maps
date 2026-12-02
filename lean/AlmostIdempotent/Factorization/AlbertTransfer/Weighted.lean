/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Requirements

/-!
# The weighted operator seminorm

## Implementation notes

The state description gives the triangle inequality. Order controls left multiplication
even for nonhermitian factors.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {Φ : Op E →ₗ[ℂ] Op E} {η : ℝ}

omit [FiniteDimensional ℂ E] in
/-- The exclusion interval lies in the range of the N1 estimates. -/
theorem albertHypotheses [Nontrivial E] (h : Data Φ η) (hη : η ≤ albertEta) :
    N1.Hypotheses Φ η := by
  have hn := h.defect 1
  rw [norm_one, mul_one] at hn
  exact ⟨h.positive, h.unital, (norm_nonneg _).trans hn,
    hη.trans (by norm_num [albertEta, n1Threshold]), h.defect⟩

/-- The state seminorm of any pullback state is bounded by the weighted norm. -/
theorem state_le_weighted (h : N1.Hypotheses Φ η) (ρ : N1.State E) (x : Op E) :
    N1.stateSeminorm (N1.weightedState h ρ) x ≤ weighted Φ x :=
  Real.sqrt_le_sqrt ((le_abs_self _).trans (N1.expect_abs_le ρ
    (h.positive.isSelfAdjoint_map (.star_mul_self x))))

/-- The weighted seminorm is subadditive. -/
theorem weighted_add (h : N1.Hypotheses Φ η) (x y : Op E) :
    weighted Φ (x + y) ≤ weighted Φ x + weighted Φ y := by
  apply weighted_le_of_states h _ (add_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _))
  intro ρ
  exact (N1.stateSeminorm_add_le _ _ _).trans (add_le_add (state_le_weighted h ρ x)
    (state_le_weighted h ρ y))

/-- The weighted norm never exceeds the ambient operator norm. -/
theorem weighted_le_norm (h : N1.Hypotheses Φ η) (x : Op E) : weighted Φ x ≤ ‖x‖ := by
  apply weighted_le_of_states h _ (norm_nonneg _)
  exact fun ρ ↦ N1.stateSeminorm_le_norm _ _

/-- Real homogeneity of the weighted seminorm. -/
theorem weighted_smul (t : ℝ) (x : Op E) : weighted Φ (t • x) = |t| * weighted Φ x := by
  unfold weighted
  simp only [star_smul, star_trivial, smul_mul_assoc, mul_smul_comm, smul_smul,
    Φ.map_smul_of_tower, norm_smul, Real.norm_eq_abs, ← sq, abs_of_nonneg (sq_nonneg t),
    Real.sqrt_mul (sq_nonneg t), Real.sqrt_sq_eq_abs]

/-- Reflection through zero leaves the weighted seminorm unchanged. -/
theorem weighted_neg (x : Op E) : weighted Φ (-x) = weighted Φ x := by simp [weighted]

/-- Left multiplication is bounded by the operator norm of the multiplier. -/
theorem weighted_mul_le (h : N1.Hypotheses Φ η) (x y : Op E) :
    weighted Φ (x * y) ≤ ‖x‖ * weighted Φ y := by
  have ho := star_left_conjugate_le_conjugate (CStarAlgebra.star_mul_le_algebraMap_norm_sq x) y
  have hm := h.positive.monotone ho
  simp only [Algebra.algebraMap_eq_smul_one, mul_smul_comm, mul_one, smul_mul_assoc,
    Φ.map_smul_of_tower] at hm
  have hn := CStarAlgebra.norm_le_norm_of_le_of_nonneg hm (h.positive _
    (by simpa only [star_mul, mul_assoc] using star_mul_self_nonneg (x * y)))
  rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)] at hn
  unfold weighted
  rw [← Real.sqrt_sq (norm_nonneg x), ← Real.sqrt_mul (sq_nonneg _)]
  apply Real.sqrt_le_sqrt
  simpa only [star_mul, mul_assoc] using hn

end AlmostIdempotent.Factorization
