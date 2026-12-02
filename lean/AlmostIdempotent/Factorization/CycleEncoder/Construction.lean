/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.CycleEncoder.ColumnBound
public import AlmostIdempotent.Factorization.CycleEncoder.OrderBounds
public import AlmostIdempotent.Factorization.CycleEncoder.Sandwich
public import AlmostIdempotent.Factorization.CycleReadout.Anchor

/-!
# Construction of the encoder from an isometric frame

## Implementation notes

Averaging a positive sandwich produces the map on squares. The normalized mean
projection and the signed sandwich estimates bound the error on the unit ball.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- The mean of finitely many uniformly bounded errors obeys the same bound. -/
private theorem norm_average_le {Y : Type*} [NormedAddCommGroup Y] [NormedSpace ℝ Y]
    {n : ℕ} (hn : 0 < n) (f : Fin n → Y) {c : ℝ} (hc : ∀ i, ‖f i‖ ≤ c) :
    ‖(n : ℝ)⁻¹ • ∑ i, f i‖ ≤ c := by
  rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  have hn' : 0 < (n : ℝ) := by exact_mod_cast hn
  calc
    _ ≤ (n : ℝ)⁻¹ * (∑ i : Fin n, c) := mul_le_mul_of_nonneg_left
      ((norm_sum_le _ _).trans (Finset.sum_le_sum fun i _ ↦ hc i)) (by positivity)
    _ = _ := by simp [nsmul_eq_mul, hn'.ne']

/-- The uniform single-sample bound gives a local encoder with loss twice the inverse
rank fraction. Linearity and positivity come from the second moments, while the mean
range projection determines the model term. -/
theorem ColumnDistribution.localEncoder_of_sample_bound {F : Type} [Ring F] [StarRing F]
    [Algebra ℝ F] [StarModule ℝ F] {m r : ℕ} [HermMat.StandardCase F r]
    (o : ColumnDistribution F m r) (hα : 0 < (m : ℝ) / r) (p : Signed v)
    (ι : HermMat F r →ₗ[ℝ] JBModel s) (Z : Matrix (Fin r) (Fin m) F →ₗ[ℝ] Op E)
    (hp : IsPositiveMap Φ) (M : Op E) (hM : 0 ≤ M) {c : ℝ}
    (hc : ∀ b : HermMat F r, ‖b‖ ≤ 1 → ∀ i,
      let C := b.val * o.sample i
      ‖Φ (Z C * M * star (Z C)) - (p.D (ι (columnGram C)) : Op E)‖ ≤ c) :
    LocalEncoder p ι (2 * (((m : ℝ) / r)⁻¹ * c)) := by
  let α := (m : ℝ) / r
  let V := p.D.comp ι
  obtain ⟨D, hD, he⟩ := o.positiveSandwich Z hp M hM
  refine ⟨α⁻¹ • D, fun x ↦ ?_, close_of_square_bound _ V _ (fun b hb ↦ ?_)⟩
  · change (0 : Op E) ≤ α⁻¹ • (D (x * x) : Op E)
    exact smul_nonneg (inv_nonneg.mpr hα.le) (hD x)
  · let G : HermMat F r →ₗ[ℝ] Op E := (selfAdjoint.submodule ℝ (Op E)).subtype.comp V
    let C := fun i ↦ b.val * o.sample i
    have hg := o.mean_gram b G
    have hdiff : (D (b * b) : Op E) - α • G (b * b) =
        (o.count : ℝ)⁻¹ • ∑ i, (Φ (Z (C i) * M * star (Z (C i))) - G (columnGram (C i))) := by
      rw [he, ← hg, Finset.sum_sub_distrib, smul_sub]
    have hscale : α⁻¹ • (D (b * b) : Op E) - G (b * b) =
        α⁻¹ • ((D (b * b) : Op E) - α • G (b * b)) := by
      rw [smul_sub, inv_smul_smul₀ hα.ne']
    change ‖α⁻¹ • (D (b * b) : Op E) - G (b * b)‖ ≤ _
    rw [hscale, hdiff, norm_smul, Real.norm_eq_abs, abs_of_nonneg (inv_nonneg.mpr hα.le)]
    exact mul_le_mul_of_nonneg_left (norm_average_le o.count_pos _ (hc b hb)) (inv_nonneg.mpr hα.le)

/-- Formula (4) on a concrete, isometrically included matrix block. The test on column
norms is the only use of scalar-field-specific spectral theory. -/
theorem RectLift.localEncoder {F : Type} [NormedDivisionRing F] [NormedAlgebra ℝ F] [StarRing F]
    [StarModule ℝ F] {m r : ℕ} [HermMat.StandardCase F r] (a : RectLift F m r)
    (o : ColumnDistribution F m r) (hα : 1 / 5 ≤ (m : ℝ) / r)
    (hcol : ∀ b : HermMat F r, ColumnBound b.val ‖b‖)
    (hscalar : ∀ z : F, star z * z = algebraMap ℝ F (‖z‖ ^ 2))
    (h : Small v η δ) (hs : s.albert = 0) (p : Signed v) (ι : HermMat F r →ₗ[ℝ] JBModel s)
    (hi : ∀ x, ‖ι x‖ = ‖x‖) (hm : ∀ x y, ι (x * y) = ι x * ι y) :
    LocalEncoder p ι (blockEncodeConst * budget η δ) := by
  let q := columnGram a.V
  have hid : q * q = q := columnGram_idempotent a.V a.isometry
  have ⟨hnq, hsym⟩ := projection_bounds hs (q := ι q) (by rw [← hm, hid])
  have hb : ‖ι a.b‖ ≤ 1 := (hi _).le.trans a.b_bound
  let M := (p.D (ι q) : Op E) + (δ / 2) • (1 : Op E)
  have hpM : 0 ≤ M := signed_shift_nonneg h p _ hsym
  let Z := (cycleZLinear (p.D (ι a.b) : Op E)).comp
    ((selfAdjoint.submodule ℝ (Op E)).subtype.comp (p.D.comp (ι.comp a.lift)))
  let c := (16 * sandwichConst + 360000) * budget η δ
  have he (b : HermMat F r) (h₁ : ‖b‖ ≤ 1) (i : Fin o.count) :
      let C := b.val * o.sample i
      ‖Φ (Z C * M * star (Z C)) - (p.D (ι (columnGram C)) : Op E)‖ ≤ c := by
    intro C
    have hC : ColumnBound C ‖b‖ := (hcol b).comp_isometry _ (o.orthonormal i) hscalar
    have hA : ‖ι (a.lift C)‖ ≤ 4 := by
      rw [hi]
      have ht := a.bound C ‖b‖ (norm_nonneg _) hC
      have hroot : Real.sqrt 3 ≤ 2 := (Real.sqrt_le_iff.mpr ⟨by norm_num, by norm_num⟩)
      exact ht.trans (by
        nlinarith [mul_le_mul hroot h₁ (norm_nonneg b) (by norm_num : (0 : ℝ) ≤ 2)])
    let X := Z C * (p.D (ι q) : Op E) * star (Z C)
    have hraw : ‖Φ X - (p.D (ι (columnGram C)) : Op E)‖ ≤
        (16 * sandwichConst) * budget η δ := by
      apply h.le_mul_budget (by norm_num [sandwichConst])
      intro δ' h' ht
      have hh := a.encoderTransfer h' hs ht p ι hm hb C
      have hA' := pow_le_pow_left₀ (norm_nonneg _) hA 2
      calc
        _ ≤ _ := hh
        _ ≤ sandwichConst * budget η δ' * 4 ^ 2 * 1 := by
          have hk : 0 ≤ sandwichConst * budget η δ' :=
            mul_nonneg (by norm_num [sandwichConst]) ht.le
          exact mul_le_mul (mul_le_mul_of_nonneg_left hA' hk) hnq (norm_nonneg _)
            (mul_nonneg hk (sq_nonneg _))
        _ = _ := by ring
    have hZ : ‖Z C‖ ≤ 600 := (signedCycle_norm h p _ (ι (a.lift C)) hb).trans
      (by linarith)
    have hW : ‖Z C * star (Z C)‖ ≤ 600 ^ 2 := by
      exact (norm_mul_le _ _).trans (by rw [norm_star, sq]; gcongr)
    have hδ : δ ≤ budget η δ := by unfold budget; linarith [h.eta_nonneg, h.cycleRho_nonneg]
    have hshift : ‖Φ ((δ / 2) • (Z C * star (Z C)))‖ ≤ 360000 * budget η δ := by
      rw [Φ.map_smul_of_tower, norm_smul, Real.norm_eq_abs,
        abs_of_nonneg (by linarith [h.delta_nonneg])]
      have hn := h.data.positive.norm_map_le_two_mul h.data.unital (Z C * star (Z C))
      calc
        _ ≤ (δ / 2) * (2 * 600 ^ 2) :=
          mul_le_mul_of_nonneg_left (by linarith) (by linarith [h.delta_nonneg])
        _ ≤ _ := by linarith
    have heq : Z C * M * star (Z C) = X + (δ / 2) • (Z C * star (Z C)) := by
      simp [M, X, mul_add, add_mul, Algebra.mul_smul_comm, Algebra.smul_mul_assoc]
    rw [heq, map_add, add_sub_right_comm]
    exact (norm_add_le _ _).trans (by dsimp only [c]; linarith)
  have hpα : 0 < (m : ℝ) / r := by linarith
  obtain ⟨D, hpD, hd⟩ := o.localEncoder_of_sample_bound hpα p ι Z h.data.positive M hpM he
  refine ⟨D, hpD, fun x ↦ (hd x).trans (mul_le_mul_of_nonneg_right ?_ (norm_nonneg _))⟩
  have hinv : ((m : ℝ) / r)⁻¹ ≤ 5 := (inv_le_comm₀ hpα (by norm_num)).mpr (by
    simpa only [one_div] using hα)
  calc
    _ ≤ 2 * (5 * c) := by
      have hc : 0 ≤ c := mul_nonneg (by norm_num [sandwichConst]) h.budget_nonneg
      gcongr
    _ = (10 * (16 * sandwichConst + 360000)) * budget η δ := by dsimp [c]; ring
    _ ≤ _ := mul_le_mul_of_nonneg_right (by norm_num [blockEncodeConst, sandwichConst])
      h.budget_nonneg

end AlmostIdempotent.Factorization
