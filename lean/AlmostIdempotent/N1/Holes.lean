/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.HoleMultipliers
public import Mathlib.Analysis.Normed.Module.Normalize

/-!
# Projected products involving holes

## Implementation notes

All three final bounds are multilinear norm bounds on arbitrary range factors. They can
therefore be used directly on projected squares whose norms can exceed one.
-/

@[expose] public section

namespace AlmostIdempotent.N1

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

variable {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} {η : ℝ}

/-- The ambient error h(r,s) = (I−P)(r∘s) (n1-holes, statement). -/
noncomputable def hole (r s : rangeAlgebra Φ) : B :=
  circ (r : B) s - spectralIdempotent Φ (circ (r : B) s)

/-- One-multiplier coefficient C₁ (n1-holes QED). -/
def holeMulConst : ℝ := 78

/-- Two-multiplier coefficient C₂ (n1-holes QED). -/
def holeNestedConst : ℝ := 140

/-- General hole-pair coefficient (n1-holes QED). -/
def holePairConst : ℝ := 165

/-- Polarization into square errors (n1-holes QED). -/
theorem hole_polarization (r s : rangeAlgebra Φ) :
    hole r s = squareError ((2⁻¹ : ℝ) • (r - s)) - squareError ((2⁻¹ : ℝ) • (r + s)) := by
  have hpol : circ (r : B) s =
      (((2⁻¹ : ℝ) • (r + s) : rangeAlgebra Φ) : B) ^ 2 -
      (((2⁻¹ : ℝ) • (r - s) : rangeAlgebra Φ) : B) ^ 2 := by
    simp only [circ, Submodule.coe_smul, Submodule.coe_add, Submodule.coe_sub, pow_two,
      smul_mul_assoc, mul_smul_comm, smul_smul, add_mul, mul_add, sub_mul, mul_sub,
      smul_add, smul_sub]
    module
  unfold hole squareError
  rw [hpol, map_sub]
  abel

/-- Uniform seminorm bound for a bilinear hole (n1-holes QED). -/
def holeSeminormConst : ℝ := 12

/-- Uniform norm bound for a bilinear hole (n1-holes QED). -/
noncomputable def holeBound : ℝ := 9 / 4

/-- The two polarization inputs lie in the closed unit ball. -/
private theorem half_sum_diff_bounds (r s : rangeAlgebra Φ) (hr : ‖r‖ ≤ 1) (hs : ‖s‖ ≤ 1) :
    ‖(2⁻¹ : ℝ) • (r - s)‖ ≤ 1 ∧ ‖(2⁻¹ : ℝ) • (r + s)‖ ≤ 1 := by
  simp only [norm_smul, Real.norm_eq_abs, abs_inv, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
  constructor
  · linarith [norm_sub_le r s]
  · linarith [norm_add_le r s]

/-- Seminorm of a polarized hole (n1-holes QED). -/
theorem hole_state_le (h : Hypotheses Φ η) (ρ : State E) (r s : rangeAlgebra Φ) (hr : ‖r‖ ≤ 1)
    (hs : ‖s‖ ≤ 1) :
    stateSeminorm (weightedState h ρ) (hole r s) ≤ holeSeminormConst * Real.sqrt η := by
  obtain ⟨hm, hp⟩ := half_sum_diff_bounds r s hr hs
  rw [hole_polarization]
  have hsub (x y : B) : stateSeminorm (weightedState h ρ) (x - y) ≤
      stateSeminorm (weightedState h ρ) x + stateSeminorm (weightedState h ρ) y :=
    norm_sub_le ((weightedState h ρ).val.toPreGNS x) ((weightedState h ρ).val.toPreGNS y)
  apply (hsub _ _).trans
  exact (add_le_add (squareError_state_le h ρ _ hm) (squareError_state_le h ρ _ hp)).trans_eq
    (by unfold squareSeminormConst holeSeminormConst; ring)

/-- Operator norm of a polarized hole (n1-holes QED). -/
theorem hole_norm_le (h : Hypotheses Φ η) (r s : rangeAlgebra Φ) (hr : ‖r‖ ≤ 1) (hs : ‖s‖ ≤ 1) :
    ‖hole r s‖ ≤ holeBound := by
  have hamb : ‖circ (r : B) s‖ ≤ 1 := (circ_norm_le _ _).trans <| by
    change ‖r‖ * ‖s‖ ≤ 1
    simpa using mul_le_mul hr hs (norm_nonneg s) zero_le_one
  have hcoeff : 1 + spectralConst * η ≤ 5 / 4 := by
    have := h.small
    unfold spectralConst
    unfold n1Threshold at this
    linarith
  have hproj := range_norm_mul_le h r s
  have hbound : ‖rangeMul Φ r s‖ ≤ 5 / 4 := calc
    _ ≤ _ := hproj
    _ ≤ (5 / 4 : ℝ) * 1 * 1 := by gcongr
    _ = _ := by ring
  unfold hole
  rw [← range_mul_coe h]
  apply (norm_sub_le _ _).trans
  change ‖circ (r : B) s‖ + ‖rangeMul Φ r s‖ ≤ holeBound
  unfold holeBound
  linarith

omit [FiniteDimensional ℂ E] in
/-- The ambient product distributes over differences in its second argument. -/
private theorem circ_sub_right (a x y : B) : circ a (x - y) = circ a x - circ a y := by
  simp only [circ, mul_sub, sub_mul, smul_add, smul_sub]
  abel

omit [FiniteDimensional ℂ E] in
/-- Scalar homogeneity of the first factor of the ambient product. -/
private theorem circ_smul_left (c : ℝ) (x y : B) : circ (c • x) y = c • circ x y := by
  simp only [circ, smul_mul_assoc, mul_smul_comm, ← smul_add, smul_comm c (2⁻¹ : ℝ)]

omit [FiniteDimensional ℂ E] in
/-- Scalar homogeneity of the second factor of the ambient product. -/
private theorem circ_smul_right (c : ℝ) (x y : B) : circ x (c • y) = c • circ x y := by
  simp only [circ, smul_mul_assoc, mul_smul_comm, ← smul_add, smul_comm c (2⁻¹ : ℝ)]

/-- Scalar homogeneity of the first range factor of a hole. -/
private theorem hole_smul_left (c : ℝ) (r s : rangeAlgebra Φ) :
    hole (c • r) s = c • hole r s := by
  simp only [hole, Submodule.coe_smul, circ_smul_left, LinearMap.map_smul_of_tower, smul_sub]

/-- Scalar homogeneity of the second range factor of a hole. -/
private theorem hole_smul_right (c : ℝ) (r s : rangeAlgebra Φ) :
    hole r (c • s) = c • hole r s := by
  simp only [hole, Submodule.coe_smul, circ_smul_right, LinearMap.map_smul_of_tower, smul_sub]

/-- Unit normalization also yields a contraction when the original vector vanishes. -/
private theorem normalized_bound (x : rangeAlgebra Φ) : ‖NormedSpace.normalize x‖ ≤ 1 := by
  by_cases hx : x = 0
  · simp [hx]
  · exact (NormedSpace.norm_normalize hx).le

/-- The one-multiplier estimate on the unit ball follows by polarization. -/
private theorem hole_mul_unit (h : Hypotheses Φ η) (b r s : rangeAlgebra Φ)
    (hb : ‖b‖ ≤ 1) (hr : ‖r‖ ≤ 1) (hs : ‖s‖ ≤ 1) :
    ‖spectralIdempotent Φ (circ (b : B) (hole r s))‖ ≤ holeMulConst * η := by
  obtain ⟨hm, hp⟩ := half_sum_diff_bounds r s hr hs
  rw [hole_polarization, circ_sub_right, map_sub]
  apply (norm_sub_le _ _).trans
  exact (add_le_add (square_mul_le h b hb _ hm) (square_mul_le h b hb _ hp)).trans_eq
    (by unfold squareMulConst holeMulConst; ring)

/-- The nested estimate on the unit ball follows by the same polarization. -/
private theorem hole_nested_unit (h : Hypotheses Φ η) (u b r s : rangeAlgebra Φ)
    (hu : ‖u‖ ≤ 1) (hb : ‖b‖ ≤ 1) (hr : ‖r‖ ≤ 1) (hs : ‖s‖ ≤ 1) :
    ‖spectralIdempotent Φ (circ (u : B) (circ (b : B) (hole r s)))‖ ≤ holeNestedConst * η := by
  obtain ⟨hm, hp⟩ := half_sum_diff_bounds r s hr hs
  rw [hole_polarization, circ_sub_right, circ_sub_right, map_sub]
  apply (norm_sub_le _ _).trans
  apply (add_le_add (square_nested_le h u hu b hb _ hm)
    (square_nested_le h u hu b hb _ hp)).trans_eq
  unfold squareNestedConst holeNestedConst
  ring

/-- Projected product with one range multiplier (n1-holes QED). -/
theorem hole_mul_le (h : Hypotheses Φ η) (b r s : rangeAlgebra Φ) :
    ‖spectralIdempotent Φ (circ (b : B) (hole r s))‖ ≤
      holeMulConst * η * ‖b‖ * ‖r‖ * ‖s‖ := by
  have hunit := hole_mul_unit h _ _ _
    (normalized_bound b) (normalized_bound r) (normalized_bound s)
  conv_lhs =>
    rw [← NormedSpace.norm_smul_normalize b, ← NormedSpace.norm_smul_normalize r,
      ← NormedSpace.norm_smul_normalize s]
  simp only [Submodule.coe_smul, hole_smul_left, hole_smul_right, circ_smul_left, circ_smul_right,
    LinearMap.map_smul_of_tower, norm_smul, Real.norm_eq_abs, abs_norm]
  grw [hunit]
  exact le_of_eq (by ring)

/-- Projected product with two range multipliers (n1-holes QED). -/
theorem hole_nested_le (h : Hypotheses Φ η) (u b r s : rangeAlgebra Φ) :
    ‖spectralIdempotent Φ (circ (u : B) (circ (b : B) (hole r s)))‖ ≤
      holeNestedConst * η * ‖u‖ * ‖b‖ * ‖r‖ * ‖s‖ := by
  have hunit := hole_nested_unit h _ _ _ _
    (normalized_bound u) (normalized_bound b) (normalized_bound r) (normalized_bound s)
  conv_lhs =>
    rw [← NormedSpace.norm_smul_normalize u, ← NormedSpace.norm_smul_normalize b,
      ← NormedSpace.norm_smul_normalize r, ← NormedSpace.norm_smul_normalize s]
  simp only [Submodule.coe_smul, hole_smul_left, hole_smul_right, circ_smul_left, circ_smul_right,
    LinearMap.map_smul_of_tower, norm_smul, Real.norm_eq_abs, abs_norm]
  grw [hunit]
  exact le_of_eq (by ring)

/-- Self-adjointness of the ambient product of two hermitian operators. -/
private theorem circ_selfAdjoint {x y : B} (hx : IsSelfAdjoint x) (hy : IsSelfAdjoint y) :
    IsSelfAdjoint (circ x y) :=
  (jordanMul (⟨x, hx⟩ : selfAdjoint B) ⟨y, hy⟩).property

/-- Holes of range elements are hermitian. -/
private theorem hole_selfAdjoint (h : Hypotheses Φ η) (r s : rangeAlgebra Φ) :
    IsSelfAdjoint (hole r s) := by
  have hc := circ_selfAdjoint (range_sa r) (range_sa s)
  exact hc.sub (projection_sa h _ hc)

/-- The two small state seminorms control the product before replacing the outer map. -/
private theorem hole_pair_unit (h : Hypotheses Φ η) (r s t v : rangeAlgebra Φ)
    (hr : ‖r‖ ≤ 1) (hs : ‖s‖ ≤ 1) (ht : ‖t‖ ≤ 1) (hv : ‖v‖ ≤ 1) :
    ‖spectralIdempotent Φ (circ (hole r s) (hole t v))‖ ≤ holePairConst * η := by
  let z := circ (hole r s) (hole t v)
  have hz : IsSelfAdjoint z := circ_selfAdjoint (hole_selfAdjoint h r s) (hole_selfAdjoint h t v)
  have hΦ : ‖Φ z‖ ≤ 144 * η := by
    apply norm_le_of_states (h.positive.isSelfAdjoint_map hz) (by linarith [h.nonneg])
    intro ρ
    change |expect (weightedState h ρ) (circ (hole r s) (hole t v))| ≤ _
    apply (expect_circ_le _ (hole_selfAdjoint h r s) (hole_selfAdjoint h t v)).trans
    calc
      _ ≤ (holeSeminormConst * Real.sqrt η) * (holeSeminormConst * Real.sqrt η) :=
        mul_le_mul (hole_state_le h ρ r s hr hs) (hole_state_le h ρ t v ht hv)
          (Real.sqrt_nonneg _) (by unfold holeSeminormConst; positivity)
      _ = _ := by unfold holeSeminormConst; nlinarith [Real.sq_sqrt h.nonneg]
  have hn : ‖z‖ ≤ holeBound * holeBound :=
    (circ_norm_le _ _).trans (mul_le_mul (hole_norm_le h r s hr hs) (hole_norm_le h t v ht hv)
      (norm_nonneg _) (by norm_num [holeBound]))
  have hdist := (projection_sub_le h z hz).trans (mul_le_mul_of_nonneg_left hn
    (mul_nonneg (by norm_num [spectralConst]) h.nonneg))
  change ‖spectralIdempotent Φ z‖ ≤ _
  calc
    _ ≤ ‖spectralIdempotent Φ z - Φ z‖ + ‖Φ z‖ := by
      simpa using norm_add_le (spectralIdempotent Φ z - Φ z) (Φ z)
    _ ≤ _ := by unfold spectralConst holeBound at hdist; unfold holePairConst; linarith [h.nonneg]

/-- Projected product of arbitrary holes (n1-holes QED). -/
theorem hole_pair_le (h : Hypotheses Φ η) (r s t v : rangeAlgebra Φ) :
    ‖spectralIdempotent Φ (circ (hole r s) (hole t v))‖ ≤
      holePairConst * η * ‖r‖ * ‖s‖ * ‖t‖ * ‖v‖ := by
  have hunit := hole_pair_unit h _ _ _ _
    (normalized_bound r) (normalized_bound s) (normalized_bound t) (normalized_bound v)
  conv_lhs =>
    rw [← NormedSpace.norm_smul_normalize r, ← NormedSpace.norm_smul_normalize s,
      ← NormedSpace.norm_smul_normalize t, ← NormedSpace.norm_smul_normalize v]
  simp only [hole_smul_left, hole_smul_right, circ_smul_left, circ_smul_right,
    LinearMap.map_smul_of_tower, norm_smul, Real.norm_eq_abs, abs_norm]
  grw [hunit]
  exact le_of_eq (by ring)

end AlmostIdempotent.N1
