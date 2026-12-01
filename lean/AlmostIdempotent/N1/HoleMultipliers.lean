/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.HoleSquares

/-!
# One and two range multipliers against a positive contraction

## Implementation notes

The scalar sandwich estimate is local to each state. Keeping the same state throughout the
quadratic estimate avoids interchanging a supremum and a square root.
-/

@[expose] public section

namespace AlmostIdempotent.N1

open scoped ComplexOrder

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

variable {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} {η : ℝ}

/-- One multiplier at a positive contraction (n1-holes ⟨1⟩2). -/
def positiveMulConst : ℝ := 22

/-- Pairing against a range square (n1-holes ⟨1⟩2). -/
def squarePairConst : ℝ := 46

/-- Constant term in the quadratic sandwich estimate (n1-holes ⟨2⟩2). -/
def sandwichBaseConst : ℝ := 107

/-- Closed sandwich bound (n1-holes ⟨1⟩3). -/
def sandwichConst : ℝ := 223

/-- Two multipliers at a positive contraction (n1-holes ⟨1⟩3). -/
def positiveNestedConst : ℝ := 53

/-- One multiplier at a square error (n1-holes ⟨1⟩4). -/
def squareMulConst : ℝ := 39

/-- Two multipliers at a square error (n1-holes ⟨1⟩4). -/
def squareNestedConst : ℝ := 70

/-- The symmetrized product of hermitians is hermitian. -/
private theorem circ_sa {x y : B} (hx : IsSelfAdjoint x) (hy : IsSelfAdjoint y) :
    IsSelfAdjoint (circ x y) :=
  (jordanMul ⟨x, hx⟩ ⟨y, hy⟩).property

/-- Left multiplication by a contraction is contractive for the Jordan product. -/
private theorem circ_contraction {x : B} (hx : ‖x‖ ≤ 1) (y : B) : ‖circ x y‖ ≤ ‖y‖ :=
  (circ_norm_le x y).trans (mul_le_of_le_one_left (norm_nonneg y) hx)

/-- Real-linear functional giving the expectation of an operator. -/
private noncomputable def expectation (ρ : State E) : B →ₗ[ℝ] ℝ :=
  Complex.reCLM.toLinearMap.comp (ρ.val.toLinearMap.restrictScalars ℝ)

omit [FiniteDimensional ℂ E] in
/-- Expectations preserve the operator order. -/
private theorem expect_mono (ρ : State E) {x y : B} (hxy : x ≤ y) :
    expect ρ x ≤ expect ρ y := Complex.re_le_re (ρ.val.monotone hxy)

/-- Squaring decreases a positive contraction in the operator order. -/
private theorem sq_le_of_interval {Z : B} (h₀ : 0 ≤ Z) (h₁ : Z ≤ 1) : Z ^ 2 ≤ Z := by
  have hc : Commute Z (1 - Z) := (Commute.one_right Z).sub_right (Commute.refl Z)
  simpa [mul_sub, sq, sub_nonneg] using hc.mul_nonneg h₀ (sub_nonneg.mpr h₁)

/-- The weighted seminorm of a positive contraction is bounded by its first moment. -/
private theorem positive_seminorm_le (h : Hypotheses Φ η) (ρ : State E) {Z : B}
    (h₀ : 0 ≤ Z) (h₁ : Z ≤ 1) (hΦ : ‖Φ Z‖ ≤ varianceConst * η) :
    stateSeminorm (weightedState h ρ) Z ≤ weightedConst * Real.sqrt η := by
  have hz := IsSelfAdjoint.of_nonneg h₀
  unfold stateSeminorm
  rw [hz.star_eq, ← sq]
  apply (Real.sqrt_le_iff).mpr
  refine ⟨mul_nonneg (by norm_num [weightedConst]) (Real.sqrt_nonneg _), ?_⟩
  calc
    expect _ (Z ^ 2) ≤ expect (weightedState h ρ) Z := expect_mono _ (sq_le_of_interval h₀ h₁)
    _ ≤ ‖Φ Z‖ := (le_abs_self _).trans (expect_abs_le ρ (h.positive.isSelfAdjoint_map hz))
    _ ≤ varianceConst * η := hΦ
    _ = _ := by rw [mul_pow, Real.sq_sqrt h.nonneg]; norm_num [varianceConst, weightedConst]

/-- Self-adjointness of the difference of the projected and ambient squares. -/
private theorem squareError_sa (h : Hypotheses Φ η) (a : rangeAlgebra Φ) :
    IsSelfAdjoint (squareError a) :=
  (projection_sa h _ ((range_sa a).pow 2)).sub ((range_sa a).pow 2)

/-- The Jordan product as a real-linear map in its second argument. -/
private noncomputable def circLeft (x : B) : B →ₗ[ℝ] B where
  toFun := circ x
  map_add' y z := by simp only [circ, mul_add, add_mul, smul_add]; abel
  map_smul' c y := by
    change circ x (c • y) = c • circ x y
    simp only [circ, mul_smul_comm, smul_mul_assoc, ← smul_add]
    exact smul_comm _ _ _

omit [FiniteDimensional ℂ E] in
/-- Symmetry of the ambient product. -/
private theorem circ_swap (x y : B) : circ x y = circ y x := by rw [circ, add_comm, ← circ]

/-- Image of one multiplication (n1-holes ⟨1⟩2). -/
theorem positive_mul_image_le (h : Hypotheses Φ η) (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1) {Z : B}
    (hZ₀ : 0 ≤ Z) (hZ₁ : Z ≤ 1)
    (hZΦ : ‖Φ Z‖ ≤ varianceConst * η) :
    ‖Φ (circ (b : B) Z)‖ ≤ positiveMulConst * η := by
  have hz := IsSelfAdjoint.of_nonneg hZ₀
  apply norm_le_of_states (h.positive.isSelfAdjoint_map (circ_sa (range_sa b) hz))
    (mul_nonneg (by norm_num [positiveMulConst]) h.nonneg)
  intro ρ
  have hs := positive_seminorm_le h ρ hZ₀ hZ₁ hZΦ
  have hn := (CStarAlgebra.norm_le_one_iff_of_nonneg Z hZ₀).2 hZ₁
  apply (weighted_kadison h ρ b hb hz).trans
  calc
    _ ≤ varianceConst * η + weightedConst * Real.sqrt η * (weightedConst * Real.sqrt η) +
        spectralConst * η * 1 := by
      have hη := h.nonneg
      simp only [weightedConst, spectralConst] at hs ⊢
      gcongr
    _ = _ := by
      unfold varianceConst weightedConst spectralConst positiveMulConst
      nlinarith [Real.sq_sqrt h.nonneg]

/-- The projected square of a range contraction has norm at most five quarters. -/
private theorem range_square_norm (h : Hypotheses Φ η) (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1) :
    ‖rangeMul Φ b b‖ ≤ 5 / 4 := by
  apply (range_norm_mul_le h b b).trans
  have hη := h.nonneg
  have hs : η ≤ 1 / 16 := h.small
  change (1 + 4 * η) * ‖b‖ * ‖b‖ ≤ _
  calc
    _ ≤ (1 + 4 * η) * 1 * 1 := by gcongr
    _ ≤ _ := by linarith

/-- The ambient representative of the range square. -/
private theorem coe_range_square (h : Hypotheses Φ η) (b : rangeAlgebra Φ) :
    (rangeMul Φ b b : B) = spectralIdempotent Φ ((b : B) ^ 2) := by
  rw [range_mul_coe h, circ, ← two_smul ℝ, smul_smul, ← sq]
  norm_num

/-- Testing the ambient square against the contraction (n1-holes ⟨1⟩2). -/
theorem square_pair_le (h : Hypotheses Φ η) (ρ : State E) (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1)
    {Z : B} (hZ₀ : 0 ≤ Z) (hZ₁ : Z ≤ 1)
    (hZΦ : ‖Φ Z‖ ≤ varianceConst * η) :
    |expect (weightedState h ρ) (circ ((b : B) ^ 2) Z)| ≤ squarePairConst * η := by
  let p := rangeMul Φ b b
  let L := (expectation (weightedState h ρ)).comp (circLeft Z)
  have hL (x : B) : L x = expect (weightedState h ρ) (circ x Z) := by
    change expect _ (circ Z x) = _
    rw [circ_swap]
  have hp : ‖(4 / 5 : ℝ) • p‖ ≤ 1 := by
    rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 4 / 5)]
    have hn : ‖p‖ ≤ 5 / 4 := range_square_norm h b hb
    linarith
  have hz := IsSelfAdjoint.of_nonneg hZ₀
  have hscaled := positive_mul_image_le h _ hp hZ₀ hZ₁ hZΦ
  have hp' : |L ((4 / 5 : ℝ) • (p : B))| ≤ positiveMulConst * η := by
    rw [hL]
    exact (expect_abs_le ρ (h.positive.isSelfAdjoint_map
      (circ_sa (range_sa ((4 / 5 : ℝ) • p)) hz))).trans hscaled
  rw [map_smul, smul_eq_mul, abs_mul, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 4 / 5)] at hp'
  have hq : |L (squareError b)| ≤ squareSeminormConst * Real.sqrt η *
      (weightedConst * Real.sqrt η) := by
    rw [hL]
    apply (expect_circ_le _ (squareError_sa h b) hz).trans
    exact mul_le_mul (squareError_state_le h ρ b hb) (positive_seminorm_le h ρ hZ₀ hZ₁ hZΦ)
      (Real.sqrt_nonneg _) (mul_nonneg (by norm_num [squareSeminormConst]) (Real.sqrt_nonneg _))
  have heq : (b : B) ^ 2 = (p : B) - squareError b := by
    rw [show (p : B) = _ from coe_range_square h b, squareError, sub_sub_cancel]
  rw [← hL, heq, map_sub]
  apply (abs_sub _ _).trans
  unfold positiveMulConst at hp'
  unfold squareSeminormConst weightedConst at hq
  unfold squarePairConst
  nlinarith [Real.sq_sqrt h.nonneg, h.nonneg]

/-- State seminorm before closing the sandwich inequality (n1-holes ⟨1⟩3, ⟨2⟩1). -/
theorem positive_mul_seminorm_le (h : Hypotheses Φ η) (ρ : State E) (b : rangeAlgebra Φ)
    (hb : ‖b‖ ≤ 1) {Z : B} (hZ₀ : 0 ≤ Z) (hZ₁ : Z ≤ 1)
    (hZΦ : ‖Φ Z‖ ≤ varianceConst * η) :
    stateSeminorm (weightedState h ρ) (circ (b : B) Z) ≤
      (weightedConst * Real.sqrt η +
        Real.sqrt (expect (weightedState h ρ) ((b : B) * Z * b))) / 2 := by
  let ω := weightedState h ρ
  have hbs := range_sa b
  have hzs := IsSelfAdjoint.of_nonneg hZ₀
  have hb₂ : (b : B) ^ 2 ≤ 1 := by
    apply (CStarAlgebra.norm_le_one_iff_of_nonneg _ (hbs.sq_nonneg)).mp
    apply (norm_pow_le' _ (by decide : 0 < 2)).trans
    simpa using pow_le_pow_left₀ (norm_nonneg (b : B)) hb 2
  have hleft : stateSeminorm ω ((b : B) * Z) ≤ stateSeminorm ω Z := by
    apply Real.sqrt_le_sqrt
    apply expect_mono
    simpa only [star_mul, hzs.star_eq, hbs.star_eq, sq, mul_assoc, one_mul] using
      hzs.conjugate_le_conjugate hb₂
  have hright : stateSeminorm ω (Z * b) ≤ Real.sqrt (expect ω ((b : B) * Z * b)) := by
    apply Real.sqrt_le_sqrt
    apply expect_mono
    simpa only [star_mul, hzs.star_eq, hbs.star_eq, sq, mul_assoc] using
      hbs.conjugate_le_conjugate (sq_le_of_interval hZ₀ hZ₁)
  have hhalf (v : B) : stateSeminorm ω ((2⁻¹ : ℝ) • v) = 2⁻¹ * stateSeminorm ω v := by
    change ‖ω.val.toPreGNS ((2⁻¹ : ℝ) • v)‖ = 2⁻¹ * ‖ω.val.toPreGNS v‖
    rw [← Complex.coe_smul, map_smul, norm_smul]
    norm_num
  rw [circ, hhalf]
  linarith [stateSeminorm_add_le ω ((b : B) * Z) (Z * b),
    positive_seminorm_le h ρ hZ₀ hZ₁ hZΦ]

omit [FiniteDimensional ℂ E] in
/-- Express the sandwich using two Jordan products and the ambient square. -/
private theorem sandwich_identity (x z : B) :
    x * z * x = (2 : ℝ) • circ x (circ x z) - circ (x ^ 2) z := by
  simp only [circ, sq, mul_smul_comm, smul_mul_assoc, mul_add, add_mul, smul_add,
    smul_smul, mul_assoc]
  module

/-- Scalar quadratic inequality (n1-holes ⟨1⟩3, ⟨2⟩2). -/
theorem sandwich_self_bound (h : Hypotheses Φ η) (ρ : State E) (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1)
    {Z : B} (hZ₀ : 0 ≤ Z) (hZ₁ : Z ≤ 1)
    (hZΦ : ‖Φ Z‖ ≤ varianceConst * η) :
    (expect (weightedState h ρ) ((b : B) * Z * b)) ≤
      sandwichBaseConst * η +
        weightedConst * Real.sqrt (η * (expect (weightedState h ρ) ((b : B) * Z * b))) := by
  let y := circ (b : B) Z
  let ω := weightedState h ρ
  let T := expect ω ((b : B) * Z * b)
  have hy := circ_sa (range_sa b) (IsSelfAdjoint.of_nonneg hZ₀)
  have hn : ‖y‖ ≤ 1 := (circ_contraction (x := (b : B)) hb Z).trans
    ((CStarAlgebra.norm_le_one_iff_of_nonneg _ hZ₀).2 hZ₁)
  have hη := h.nonneg
  have him : ‖Φ y‖ ≤ 22 * η := positive_mul_image_le h b hb hZ₀ hZ₁ hZΦ
  have hs : stateSeminorm ω y ≤ (3 * Real.sqrt η + Real.sqrt T) / 2 :=
    positive_mul_seminorm_le h ρ b hb hZ₀ hZ₁ hZΦ
  have hw : |expect ω (circ (b : B) y)| ≤ 22 * η +
      3 * Real.sqrt η * ((3 * Real.sqrt η + Real.sqrt T) / 2) + 4 * η := by
    apply (weighted_kadison h ρ b hb hy).trans
    change ‖Φ y‖ + 3 * Real.sqrt η * stateSeminorm ω y + 4 * η * ‖y‖ ≤ _
    grw [him, hs, hn]
    linarith
  have hpair := square_pair_le h ρ b hb hZ₀ hZ₁ hZΦ
  change |expect ω (circ ((b : B) ^ 2) Z)| ≤ 46 * η at hpair
  have he : T = 2 * expect ω (circ (b : B) y) - expect ω (circ ((b : B) ^ 2) Z) := by
    change expectation ω ((b : B) * Z * b) = _
    rw [sandwich_identity, map_sub, map_smul, smul_eq_mul]
    rfl
  change T ≤ 107 * η + 3 * Real.sqrt (η * T)
  rw [Real.sqrt_mul hη]
  nlinarith only [he, (abs_le.mp hw).2, (abs_le.mp hpair).1, Real.sq_sqrt hη]

/-- Closed scalar sandwich bound (n1-holes ⟨1⟩3, ⟨2⟩3). -/
theorem sandwich_le (h : Hypotheses Φ η) (ρ : State E) (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1) {Z : B}
    (hZ₀ : 0 ≤ Z) (hZ₁ : Z ≤ 1)
    (hZΦ : ‖Φ Z‖ ≤ varianceConst * η) :
    (expect (weightedState h ρ) ((b : B) * Z * b)) ≤ sandwichConst * η := by
  let T := expect (weightedState h ρ) ((b : B) * Z * b)
  have hT : 0 ≤ T := Complex.re_le_re
    ((weightedState h ρ).val.map_nonneg ((range_sa b).conjugate_nonneg hZ₀))
  have hs := sandwich_self_bound h ρ b hb hZ₀ hZ₁ hZΦ
  change T ≤ 107 * η + 3 * Real.sqrt (η * T) at hs
  rw [Real.sqrt_mul h.nonneg] at hs
  change T ≤ 223 * η
  nlinarith [sq_nonneg (Real.sqrt T - 3 * Real.sqrt η), Real.sq_sqrt hT, Real.sq_sqrt h.nonneg]

/-- Image after a second multiplication (n1-holes ⟨1⟩3, ⟨2⟩3). -/
theorem positive_nested_image_le (h : Hypotheses Φ η) (u : rangeAlgebra Φ) (hu : ‖u‖ ≤ 1)
    (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1) {Z : B} (hZ₀ : 0 ≤ Z) (hZ₁ : Z ≤ 1)
    (hZΦ : ‖Φ Z‖ ≤ varianceConst * η) :
    ‖Φ (circ (u : B) (circ (b : B) Z))‖ ≤ positiveNestedConst * η := by
  let y := circ (b : B) Z
  have hy := circ_sa (range_sa b) (IsSelfAdjoint.of_nonneg hZ₀)
  apply norm_le_of_states (h.positive.isSelfAdjoint_map (circ_sa (range_sa u) hy))
    (mul_nonneg (by norm_num [positiveNestedConst]) h.nonneg)
  intro ρ
  let T := expect (weightedState h ρ) ((b : B) * Z * b)
  have ht : T ≤ 223 * η := sandwich_le h ρ b hb hZ₀ hZ₁ hZΦ
  have hη := h.nonneg
  have hr : Real.sqrt T ≤ 15 * Real.sqrt η := by
    apply Real.sqrt_le_iff.mpr
    exact ⟨by positivity, by nlinarith [Real.sq_sqrt hη]⟩
  have hs : stateSeminorm (weightedState h ρ) y ≤ 9 * Real.sqrt η := by
    have hh := positive_mul_seminorm_le h ρ b hb hZ₀ hZ₁ hZΦ
    change stateSeminorm _ y ≤ (3 * Real.sqrt η + Real.sqrt T) / 2 at hh
    linarith
  have hn : ‖y‖ ≤ 1 := (circ_contraction (x := (b : B)) hb Z).trans
    ((CStarAlgebra.norm_le_one_iff_of_nonneg _ hZ₀).2 hZ₁)
  have him : ‖Φ y‖ ≤ 22 * η := positive_mul_image_le h b hb hZ₀ hZ₁ hZΦ
  apply (weighted_kadison h ρ u hu hy).trans
  change ‖Φ y‖ + 3 * Real.sqrt η * stateSeminorm _ y + 4 * η * ‖y‖ ≤ 53 * η
  grw [him, hs, hn]
  nlinarith [Real.sq_sqrt hη]

/-- Transfer a bound along a contractive word from the approximant to the square error. -/
private theorem transfer_square (h : Hypotheses Φ η) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1)
    (L : B →ₗ[ℝ] B) (hL : ∀ x, ‖L x‖ ≤ ‖x‖) (hsa : IsSelfAdjoint (L (squareError a)))
    {c : ℝ} (hc : ‖Φ (L (kadisonDifference a))‖ ≤ c * η) :
    ‖spectralIdempotent Φ (L (squareError a))‖ ≤ (c + 17) * η := by
  let q := squareError a
  let Z := kadisonDifference a
  have hη := h.nonneg
  have hp := projection_sub_le h _ hsa
  have hproj : ‖spectralIdempotent Φ (L q) - Φ (L q)‖ ≤ 5 * η := by
    apply hp.trans
    have hn : ‖L q‖ ≤ 5 / 4 := (hL q).trans (squareError_norm_le h a ha)
    change 4 * η * ‖L q‖ ≤ _
    grw [hn]
    linarith
  have hdiff : ‖Φ (L q) - Φ (L Z)‖ ≤ 12 * η := by
    rw [← map_sub, ← map_sub]
    exact (norm_map_le h.positive h.unital _).trans ((hL _).trans (squareError_sub_le h a ha))
  calc
    _ ≤ ‖spectralIdempotent Φ (L q) - Φ (L q)‖ + ‖Φ (L q)‖ := by
      rw [add_comm]
      exact norm_le_norm_add_norm_sub' _ _
    _ ≤ 5 * η + (‖Φ (L q) - Φ (L Z)‖ + ‖Φ (L Z)‖) :=
      add_le_add hproj (by rw [add_comm]; exact norm_le_norm_add_norm_sub' _ _)
    _ ≤ _ := by
      change ‖Φ (L Z)‖ ≤ c * η at hc
      linarith

/-- One multiplier on a square error (n1-holes ⟨1⟩4). -/
theorem square_mul_le (h : Hypotheses Φ η) (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1)
    (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    ‖spectralIdempotent Φ (circ (b : B) (squareError a))‖ ≤ squareMulConst * η := by
  obtain ⟨hz₀, hz₁⟩ := kadisonDifference_interval h a ha
  have ht := transfer_square h a ha (circLeft (b : B)) (circ_contraction (x := (b : B)) hb)
    (circ_sa (range_sa b) (squareError_sa h a))
    (positive_mul_image_le h b hb hz₀ hz₁ (kadisonDifference_image_le h a ha))
  norm_num [squareMulConst, positiveMulConst] at ht ⊢
  exact ht

/-- Two multipliers on a square error (n1-holes ⟨1⟩4). -/
theorem square_nested_le (h : Hypotheses Φ η) (u : rangeAlgebra Φ) (hu : ‖u‖ ≤ 1)
    (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1)
    (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    ‖spectralIdempotent Φ (circ (u : B) (circ (b : B) (squareError a)))‖ ≤
      squareNestedConst * η := by
  obtain ⟨hz₀, hz₁⟩ := kadisonDifference_interval h a ha
  have ht := transfer_square h a ha ((circLeft (u : B)).comp (circLeft (b : B)))
    (fun x ↦ (circ_contraction (x := (u : B)) hu _).trans (circ_contraction (x := (b : B)) hb x))
    (circ_sa (range_sa u) (circ_sa (range_sa b) (squareError_sa h a)))
    (positive_nested_image_le h u hu b hb hz₀ hz₁ (kadisonDifference_image_le h a ha))
  norm_num [squareNestedConst, positiveNestedConst] at ht ⊢
  exact ht

end AlmostIdempotent.N1
