/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.WeightedKadison

/-!
# Square errors and their positive approximants

## Implementation notes

The sign of the square error is P(a²)−a². The bilinear hole in Holes has the opposite sign
on the diagonal.
-/

@[expose] public section

namespace AlmostIdempotent.N1

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

variable {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} {η : ℝ}

/-- Projected square minus ambient square (n1-holes ⟨1⟩1). -/
noncomputable def squareError (a : rangeAlgebra Φ) : B :=
  spectralIdempotent Φ ((a : B) ^ 2) - (a : B) ^ 2

/-- The positive Kadison difference used to approximate the square error (n1-holes ⟨1⟩1). -/
noncomputable def kadisonDifference (a : rangeAlgebra Φ) : B :=
  Φ ((a : B) ^ 2) - (Φ a) ^ 2

/-- State seminorm coefficient (n1-holes ⟨1⟩1). -/
def squareSeminormConst : ℝ := 6

/-- Uniform bound on the projected square and square error (n1-holes ⟨2⟩2). -/
noncomputable def squareBound : ℝ := 5 / 4

/-- The ambient square of a range contraction has norm at most one. -/
private theorem range_sq_norm_le_one (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    ‖(a : B) ^ 2‖ ≤ 1 := by
  calc
    ‖(a : B) ^ 2‖ ≤ ‖a‖ * ‖a‖ := by
      rw [pow_two]
      exact norm_mul_le _ _
    _ ≤ 1 := by simpa only [one_mul] using mul_le_mul ha ha (norm_nonneg a) zero_le_one

/-- The projection and the input map differ by at most `spectralConst * η` on a range square. -/
private theorem projection_sq_sub_le (h : Hypotheses Φ η) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    ‖spectralIdempotent Φ ((a : B) ^ 2) - Φ ((a : B) ^ 2)‖ ≤ spectralConst * η := by
  have hη : 0 ≤ spectralConst * η := mul_nonneg (by norm_num [spectralConst]) h.nonneg
  refine (projection_sub_le h _ ((range_sa a).pow 2)).trans ?_
  simpa only [mul_one] using mul_le_mul_of_nonneg_left (range_sq_norm_le_one a ha) hη

/-- Squaring changes the distance estimate on a range contraction by a factor of at most two. -/
private theorem range_map_sq_sub_le (h : Hypotheses Φ η) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    ‖(Φ a) ^ 2 - (a : B) ^ 2‖ ≤ 2 * (spectralConst * η) := by
  have hΦa : ‖Φ a‖ ≤ 1 := (h.positive.norm_map_le_of_isSelfAdjoint h.unital (range_sa a)).trans ha
  have hη : 0 ≤ spectralConst * η := mul_nonneg (by norm_num [spectralConst]) h.nonneg
  have hdiff : ‖Φ a - (a : B)‖ ≤ spectralConst * η := calc
    ‖Φ a - (a : B)‖ = ‖spectralIdempotent Φ a - Φ a‖ := by rw [range_fixed h a, norm_sub_rev]
    _ ≤ spectralConst * η * ‖a‖ := projection_sub_le h _ (range_sa a)
    _ ≤ spectralConst * η := by simpa only [mul_one] using mul_le_mul_of_nonneg_left ha hη
  calc
    ‖(Φ a) ^ 2 - (a : B) ^ 2‖ =
        ‖Φ a * (Φ a - (a : B)) + (Φ a - (a : B)) * (a : B)‖ := by
      rw [mul_sub, sub_mul, pow_two, pow_two, sub_add_sub_cancel]
    _ ≤ ‖Φ a‖ * ‖Φ a - (a : B)‖ + ‖Φ a - (a : B)‖ * ‖a‖ :=
      (norm_add_le _ _).trans (add_le_add (norm_mul_le _ _) (norm_mul_le _ _))
    _ ≤ 1 * (spectralConst * η) + (spectralConst * η) * 1 :=
      add_le_add (mul_le_mul hΦa hdiff (norm_nonneg _) zero_le_one)
        (mul_le_mul hdiff ha (norm_nonneg _) hη)
    _ = 2 * (spectralConst * η) := by rw [one_mul, mul_one, two_mul]

/-- The approximant is a positive contraction (n1-holes ⟨1⟩1, ⟨2⟩1). -/
theorem kadisonDifference_interval (h : Hypotheses Φ η) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    0 ≤ kadisonDifference a ∧ kadisonDifference a ≤ 1 := by
  have ha₂ : (a : B) ^ 2 ≤ 1 :=
    (CStarAlgebra.norm_le_one_iff_of_nonneg _ (range_sa a).sq_nonneg).mp (range_sq_norm_le_one a ha)
  have hΦa₂ := h.positive.monotone ha₂
  rw [h.unital] at hΦa₂
  refine ⟨sub_nonneg.mpr ?_, (sub_le_self _ (h.positive.isSelfAdjoint_map (range_sa a)).sq_nonneg)
    |>.trans hΦa₂⟩
  simpa only [pow_two] using h.positive.kadison h.unital (range_sa a)

/-- Small image of the approximant (n1-holes ⟨1⟩1, ⟨2⟩1). -/
theorem kadisonDifference_image_le (h : Hypotheses Φ η) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    ‖Φ (kadisonDifference a)‖ ≤ varianceConst * η := by
  have hdefect : ‖Φ (Φ ((a : B) ^ 2)) - Φ ((a : B) ^ 2)‖ ≤ η :=
    (h.defect _).trans (by
      simpa only [mul_one] using mul_le_mul_of_nonneg_left (range_sq_norm_le_one a ha) h.nonneg)
  have hsa : IsSelfAdjoint ((a : B) ^ 2 - (Φ a) ^ 2) :=
    ((range_sa a).pow 2).sub ((h.positive.isSelfAdjoint_map (range_sa a)).pow 2)
  calc
    ‖Φ (kadisonDifference a)‖ =
        ‖(Φ (Φ ((a : B) ^ 2)) - Φ ((a : B) ^ 2)) + Φ ((a : B) ^ 2 - (Φ a) ^ 2)‖ := by
      rw [kadisonDifference, map_sub, map_sub, sub_add_sub_cancel]
    _ ≤ ‖Φ (Φ ((a : B) ^ 2)) - Φ ((a : B) ^ 2)‖ + ‖Φ ((a : B) ^ 2 - (Φ a) ^ 2)‖ :=
      norm_add_le _ _
    _ ≤ η + 2 * (spectralConst * η) := by
      refine add_le_add hdefect ((h.positive.norm_map_le_of_isSelfAdjoint h.unital hsa).trans ?_)
      rw [norm_sub_rev]
      exact range_map_sq_sub_le h a ha
    _ = varianceConst * η := by
      unfold spectralConst varianceConst
      ring

/-- The approximant is close to the square error (n1-holes ⟨1⟩1, ⟨2⟩1). -/
theorem squareError_sub_le (h : Hypotheses Φ η) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    ‖squareError a - kadisonDifference a‖ ≤ squareConst * η := by
  calc
    ‖squareError a - kadisonDifference a‖ =
        ‖(spectralIdempotent Φ ((a : B) ^ 2) - Φ ((a : B) ^ 2)) + ((Φ a) ^ 2 - (a : B) ^ 2)‖ := by
      congr 1
      unfold squareError kadisonDifference
      abel
    _ ≤ ‖spectralIdempotent Φ ((a : B) ^ 2) - Φ ((a : B) ^ 2)‖ + ‖(Φ a) ^ 2 - (a : B) ^ 2‖ :=
      norm_add_le _ _
    _ ≤ spectralConst * η + 2 * (spectralConst * η) :=
      add_le_add (projection_sq_sub_le h a ha) (range_map_sq_sub_le h a ha)
    _ = squareConst * η := by
      unfold spectralConst squareConst
      ring

open scoped ComplexOrder in
/-- The weighted seminorm of the positive approximant is at most `3 * √η`. -/
private theorem kadisonDifference_state_le (h : Hypotheses Φ η) (ρ : State E) (a : rangeAlgebra Φ)
    (ha : ‖a‖ ≤ 1) : stateSeminorm (weightedState h ρ) (kadisonDifference a) ≤ 3 * Real.sqrt η := by
  let Z := kadisonDifference a
  obtain ⟨hZ₀, hZ₁⟩ := kadisonDifference_interval h a ha
  have hZ : IsSelfAdjoint Z := .of_nonneg hZ₀
  have hZsq : star Z * Z ≤ Z := by
    rw [hZ.star_eq]
    exact CStarAlgebra.mul_self_le_of_nonneg_of_norm_le_one hZ₀
      ((CStarAlgebra.norm_le_one_iff_of_nonneg Z hZ₀).mpr hZ₁)
  have hmoment : expect (weightedState h ρ) (star Z * Z) ≤ varianceConst * η := calc
    _ ≤ expect (weightedState h ρ) Z :=
      (Complex.le_def.mp ((weightedState h ρ).val.monotone hZsq)).1
    _ = expect ρ (Φ Z) := rfl
    _ ≤ |expect ρ (Φ Z)| := le_abs_self _
    _ ≤ ‖Φ Z‖ := expect_abs_le ρ (h.positive.isSelfAdjoint_map hZ)
    _ ≤ varianceConst * η := kadisonDifference_image_le h a ha
  calc
    stateSeminorm (weightedState h ρ) (kadisonDifference a) ≤ Real.sqrt (varianceConst * η) :=
      Real.sqrt_le_sqrt hmoment
    _ = 3 * Real.sqrt η := by
      rw [Real.sqrt_mul (by norm_num [varianceConst] : 0 ≤ varianceConst)]
      congr 1
      exact (Real.sqrt_eq_iff_eq_sq (by norm_num [varianceConst]) (by norm_num)).mpr
        (by norm_num [varianceConst])

/-- Small weighted seminorm of the square error (n1-holes ⟨1⟩1, ⟨2⟩2). -/
theorem squareError_state_le (h : Hypotheses Φ η) (ρ : State E) (a : rangeAlgebra Φ)
    (ha : ‖a‖ ≤ 1) :
    stateSeminorm (weightedState h ρ) (squareError a) ≤ squareSeminormConst * Real.sqrt η := by
  have hsqrt : Real.sqrt η ≤ 1 / 4 := by
    refine Real.sqrt_le_iff.mpr ⟨by norm_num, ?_⟩
    have hsmall := h.small
    norm_num [n1Threshold] at hsmall ⊢
    exact hsmall
  have hlinear : η ≤ (1 / 4) * Real.sqrt η := by
    calc
      η = Real.sqrt η * Real.sqrt η := by rw [← sq, Real.sq_sqrt h.nonneg]
      _ ≤ _ := mul_le_mul_of_nonneg_right hsqrt (Real.sqrt_nonneg _)
  let ω := weightedState h ρ
  calc
    stateSeminorm ω (squareError a) =
        stateSeminorm ω (squareError a - kadisonDifference a + kadisonDifference a) := by
      rw [sub_add_cancel]
    _ ≤ stateSeminorm ω (squareError a - kadisonDifference a) +
        stateSeminorm ω (kadisonDifference a) := stateSeminorm_add_le _ _ _
    _ ≤ squareConst * η + 3 * Real.sqrt η :=
      add_le_add ((stateSeminorm_le_norm _ _).trans (squareError_sub_le h a ha))
        (kadisonDifference_state_le h ρ a ha)
    _ ≤ squareSeminormConst * Real.sqrt η := by
      unfold squareConst squareSeminormConst
      linarith

/-- Uniform norm bound on the square error (n1-holes ⟨1⟩1, ⟨2⟩2). -/
theorem squareError_norm_le (h : Hypotheses Φ η) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    ‖squareError a‖ ≤ squareBound := by
  let p := spectralIdempotent Φ ((a : B) ^ 2)
  let d := squareError a - kadisonDifference a
  have hp : IsSelfAdjoint p := projection_sa h _ ((range_sa a).pow 2)
  have hq : IsSelfAdjoint (squareError a) := hp.sub ((range_sa a).pow 2)
  have hZ := (kadisonDifference_interval h a ha).1
  have hd : IsSelfAdjoint d := hq.sub (.of_nonneg hZ)
  have hlo : -(‖d‖ • (1 : B)) ≤ squareError a := calc
    _ ≤ d := by simpa only [Algebra.algebraMap_eq_smul_one] using hd.neg_algebraMap_norm_le_self
    _ ≤ _ := sub_le_self _ hZ
  have hhi : squareError a ≤ ‖p‖ • (1 : B) := calc
    _ ≤ p := sub_le_self _ (range_sa a).sq_nonneg
    _ ≤ _ := by simpa only [Algebra.algebraMap_eq_smul_one] using hp.le_algebraMap_norm_self
  have hsmall : η ≤ 1 / 16 := h.small
  have hd_norm : ‖d‖ ≤ squareBound := (squareError_sub_le h a ha).trans (by
    unfold squareConst squareBound
    linarith)
  have hp_norm : ‖p‖ ≤ squareBound := calc
    ‖p‖ ≤ ‖Φ ((a : B) ^ 2)‖ + ‖p - Φ ((a : B) ^ 2)‖ := norm_le_norm_add_norm_sub' _ _
    _ ≤ 1 + spectralConst * η :=
      add_le_add ((h.positive.norm_map_le_of_isSelfAdjoint h.unital ((range_sa a).pow 2)).trans
        (range_sq_norm_le_one a ha))
        (projection_sq_sub_le h a ha)
    _ ≤ squareBound := by
      unfold spectralConst squareBound
      linarith
  have hsmul (t : ℝ) (ht : 0 ≤ t) : ‖t • (1 : B)‖ ≤ t := by
    rw [norm_smul, Real.norm_of_nonneg ht]
    exact mul_le_of_le_one_right ht ContinuousLinearMap.norm_id_le
  refine (IsSelfAdjoint.norm_le_max_of_le_of_le hlo hhi hq).trans (max_le ?_ ?_)
  · rw [norm_neg]
    exact (hsmul _ (norm_nonneg d)).trans hd_norm
  · exact (hsmul _ (norm_nonneg p)).trans hp_norm

end AlmostIdempotent.N1
