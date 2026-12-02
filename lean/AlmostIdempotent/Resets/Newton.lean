/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.DirectSum
public import AlmostIdempotent.Resets.DirectSum.ModelLaws
public import AlmostIdempotent.Resets.DirectSum.Center
public import AlmostIdempotent.Resets.Newton.Variation
public import AlmostIdempotent.Resets.Newton.Conjugation

/-!
# One step of B-reset (t2-reset-bijective 9)

## Implementation notes

The Jordan remainder is measured on the source. Centering the transferred
cochain accounts for the approximate ambient unit before the linear estimate
is applied.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Product transported back by the current bijection (t2-reset-bijective 9). -/
noncomputable def transferred {J : Type*} [AddCommGroup J] [Module ℝ J]
    (m : Product A) (W : J ≃ₗ[ℝ] A) : Product J :=
  (m.compl₁₂ W.toLinearMap W.toLinearMap).compr₂ W.symm.toLinearMap

/-- Evaluation of the transported product applies the inverse to the ambient product. -/
theorem transferred_apply {J : Type*} [AddCommGroup J] [Module ℝ J] (m : Product A)
    (W : J ≃ₗ[ℝ] A) (x y : J) : transferred m W x y = W.symm (m (W x) (W y)) := rfl

/-- Pointwise estimate for a transferred product (t2-reset-bijective 9). -/
def TransferBound (s : ModelSpec) (m : Product A) (w : JBModel s ≃ₗ[ℝ] A) (b : ℝ) :=
  ∀ x y, ‖transferred m w x y - x * y‖ ≤ b * ‖x‖ * ‖y‖

/-- The transported Jordan defect costs one inverse and four forward norm bounds. -/
private theorem transferredJordan {ε : ℝ} {m : Product A} {e : A} (ha : IsNormApproxJB ε m e)
    (s : ModelSpec) (W : JBModel s ≃ₗ[ℝ] A)
    (hm : ∀ x, ‖W x‖ ≤ 2 * ‖x‖) (hi : ∀ x, ‖W.symm x‖ ≤ 2 * ‖x‖) (x y : JBModel s) :
    ‖jordanWord (transferred m W) x y‖ ≤ 32 * ε * ‖x‖ ^ 3 * ‖y‖ := by
  have hε := (abs_nonneg _).trans ha.norm_unit
  have hw (u v : JBModel s) : W (transferred m W u v) = m (W u) (W v) := W.apply_symm_apply _
  have hid : jordanWord (transferred m W) x y =
      W.symm (m (m (m (W x) (W x)) (W y)) (W x) - m (m (W x) (W x)) (m (W y) (W x))) := by
    apply W.injective
    simp only [jordanWord, map_sub, hw, W.apply_symm_apply]
    rw [ha.comm (W x) (m _ _), ha.comm (W x) (W y)]
  rw [hid]
  calc
    _ ≤ 2 * _ := hi _
    _ ≤ 2 * (ε * (2 * ‖x‖) ^ 3 * (2 * ‖y‖)) := by
      apply mul_le_mul_of_nonneg_left _ (by norm_num)
      apply (ha.jordan _ _).trans
      gcongr <;> apply hm
    _ = _ := by ring

/-- Compare the normalized variation with that of the transferred product. Keeping the source
abstract here avoids unfolding its five coordinate families in the perturbation estimates. -/
private theorem correctionOfLinearEstimate {J : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J]
    [Mul J] [One J] (M P : Product J) (hM : ∀ x y, M x y = x * y)
    (hA : IsNormApproxJB 0 M 1) (hest : LinearEstimate J sumK)
    {ε b : ℝ} (hε : 0 ≤ ε) (hb₀ : 0 ≤ b) (hb : b ≤ 1) (he : ‖(1 : J)‖ = 1)
    (hzero : ∀ x y, jordanWord M x y = 0)
    (hword : ∀ x y, ‖jordanWord P x y‖ ≤ 32 * ε * ‖x‖ ^ 3 * ‖y‖)
    (hs : ∀ x y, (P - M) x y = (P - M) y x)
    (hunit : ∀ x, ‖(P - M) 1 x‖ ≤ (4 * ε) * ‖x‖)
    (hB : ∀ x y, ‖(P - M) x y‖ ≤ b * ‖x‖ * ‖y‖) :
    ∃ T : Module.End ℝ J, T 1 = 0 ∧ (∀ x, ‖T x‖ ≤ 4 * sumK * b * ‖x‖) ∧
      ∀ x y, ‖(P - M) x y + T (x * y) - T x * y - x * T y‖ ≤
        (116 * sumK * ε + 8 * sumK * b ^ 2) * ‖x‖ * ‖y‖ := by
  let B := P - M
  have hks : 1 ≤ sumK := by norm_num [sumK]
  obtain ⟨C, hCs, hCu, hC, hBC⟩ := centerCochain B 1 he hb₀ (by positivity) hs hB hunit
  have hm (x y) : ‖M x y‖ ≤ ‖x‖ * ‖y‖ := by simpa using hA.norm_mul_le x y
  have hvar (x y) : ‖jordanVariation M B x y‖ ≤
      (32 * ε + 8 * b ^ 2) * ‖x‖ ^ 3 * ‖y‖ := by
    have hr := jordanRemainder M B hb₀ hb hm hB x y
    rw [show M + B = P by dsimp only [B]; abel, hzero, sub_zero, norm_sub_rev] at hr
    linarith only [norm_le_norm_add_norm_sub' (jordanVariation M B x y) (jordanWord P x y),
      hr, hword x y]
  have hCv (x y) : ‖firstVariation C x y‖ ≤
      (104 * ε + 8 * b ^ 2) * ‖x‖ ^ 3 * ‖y‖ := by
    have hd := (linearizedJordan hA (B - C) 0 hBC x y).2
    rw [jordanVariation_sub, norm_sub_rev] at hd
    have hid : firstVariation C x y = jordanVariation M C x y := by
      simp only [firstVariation, jordanVariation, hM]
    rw [hid]
    linarith only [norm_le_norm_add_norm_sub' (jordanVariation M C x y)
      (jordanVariation M B x y), hd, hvar x y]
  obtain ⟨T, hTu, hT, hR⟩ := hest C _ _ (by positivity) (by positivity) hCs hCu hC hCv
  refine ⟨T, hTu, fun x ↦ (hT x).trans_eq (by ring), fun x y ↦ ?_⟩
  change ‖B x y + _ - _ - _‖ ≤ _
  calc
    _ = ‖(B - C) x y + (C x y + T (x * y) - T x * y - x * T y)‖ := by
      simp only [LinearMap.sub_apply]; congr 1; abel
    _ ≤ _ := ((norm_add_le _ _).trans (add_le_add (hBC x y) (hR x y))).trans (by
      nlinarith only [mul_nonneg (mul_nonneg (mul_nonneg (sub_nonneg.mpr hks) hε)
        (norm_nonneg x)) (norm_nonneg y)])

/-- Apply the uniform model estimate using the ambient Jordan and unit defect bounds. -/
private theorem transferredCorrection {ε b : ℝ} {m : Product A} {e : A}
    (ha : IsNormApproxJB ε m e) (s : ModelSpec) [Nontrivial (JBModel s)]
    [FiniteDimensional ℝ (JBModel s)] (W : JBModel s ≃ₗ[ℝ] A) (hu : W 1 = e)
    (hm : ∀ x, ‖W x‖ ≤ 2 * ‖x‖) (hi : ∀ x, ‖W.symm x‖ ≤ 2 * ‖x‖)
    (hb₀ : 0 ≤ b) (hb : b ≤ 1) (herr : TransferBound s m W b) :
    let B := transferred m W - modelMul s
    ∃ T : Module.End ℝ (JBModel s), T 1 = 0 ∧ (∀ x, ‖T x‖ ≤ 4 * sumK * b * ‖x‖) ∧
      ∀ x y, ‖B x y + T (x * y) - T x * y - x * T y‖ ≤
        (116 * sumK * ε + 8 * sumK * b ^ 2) * ‖x‖ * ‖y‖ := by
  have hε := (abs_nonneg _).trans ha.norm_unit
  refine correctionOfLinearEstimate (modelMul s) (transferred m W) (modelMul_apply s)
    (modelExact s) (modelEstimate s) hε hb₀ hb (modelNormOne s) ?_
    (transferredJordan ha s W hm hi) ?_ ?_ ?_
  · intro x y
    simp only [jordanWord, modelMul_apply, modelJordan, sub_self]
  · intro x y
    simp only [LinearMap.sub_apply, transferred_apply, modelMul_apply, ha.comm (W x) (W y),
      mul_comm x y]
  · intro x
    simp only [LinearMap.sub_apply, transferred_apply, modelMul_apply, hu, one_mul]
    rw [show W.symm (m e (W x)) - x = W.symm (m e (W x) - W x) by simp]
    apply (hi _).trans
    calc
      _ ≤ 2 * (ε * (2 * ‖x‖)) := by
        apply mul_le_mul_of_nonneg_left _ (by norm_num)
        exact (ha.unit _).trans (mul_le_mul_of_nonneg_left (hm _) hε)
      _ = _ := by ring
  · intro x y; simpa only [LinearMap.sub_apply, modelMul_apply] using herr x y

-- heartbeats: transport compares the linear equivalences and products on all five families.
set_option maxHeartbeats 600000 in
-- Both inverse substitutions use the concrete model equivalence.
/-- Normalize the transported cochain, apply the linear estimate and change coordinates by
the inverse of identity plus the correction (t2-reset-bijective 9.1–2). -/
theorem bijectiveStep {ε b : ℝ} {m : Product A} {e : A} (ha : IsNormApproxJB ε m e)
    (s : ModelSpec) (W : JBModel s ≃ₗ[ℝ] A) (hu : W 1 = e)
    (hm : ∀ x, ‖W x‖ ≤ 2 * ‖x‖) (hi : ∀ x, ‖W.symm x‖ ≤ 2 * ‖x‖)
    (hb₀ : 0 ≤ b) (hb : b ≤ 1 / 4) (ht : 4 * sumK * b ≤ 1 / 2)
    (herr : TransferBound s m W b) :
    ∃ g : JBModel s ≃ₗ[ℝ] JBModel s, g 1 = 1 ∧ (∀ x, ‖g x - x‖ ≤ 4 * sumK * b * ‖x‖) ∧
      TransferBound s m (g.symm.trans W)
        (newtonLinear * sumK * ε + newtonQuadratic * sumK ^ 2 * b ^ 2) := by
  have hε := (abs_nonneg _).trans ha.norm_unit
  have hk : 1 ≤ sumK := by norm_num [sumK]
  have hk₀ : 0 ≤ sumK := le_trans zero_le_one hk
  rcases subsingleton_or_nontrivial (JBModel s) with h | h
  · refine ⟨LinearEquiv.refl ℝ _, rfl, ?_, ?_⟩
    · intro x
      simp only [LinearEquiv.refl_apply, sub_self, norm_zero]
      positivity
    · intro x y
      have hx : x = 0 := Subsingleton.elim _ _
      subst x
      simp
  let _ := ha.finiteDimensional
  let _ := W.symm.finiteDimensional
  let B := transferred m W - modelMul s
  obtain ⟨T, hTu, hT, hR⟩ := transferredCorrection ha s W hu hm hi hb₀ (by linarith) herr
  obtain ⟨g, hg, hl⟩ := correctionEquiv T ht hT
  refine ⟨g, by rw [hg, hTu, add_zero], fun x ↦ ?_, ?_⟩
  · simpa only [hg, add_sub_cancel_left] using hT x
  · intro u v
    obtain ⟨x, rfl⟩ := g.surjective u
    obtain ⟨y, rfl⟩ := g.surjective v
    have hid : transferred m (g.symm.trans W) (g x) (g y) - g x * g y =
        (B x y + T (x * y) - T x * y - x * T y) + T (B x y) - T x * T y := by
      change g (W.symm (m (W (g.symm (g x))) (W (g.symm (g y))))) - g x * g y = _
      rw [g.symm_apply_apply, g.symm_apply_apply, hg, hg, hg]
      have H := correctionExpansion (modelMul s) (transferred m W) T x y
      simpa only [B, modelMul_apply, LinearMap.sub_apply, transferred_apply] using H
    rw [hid]
    have htx := hT x
    have hty := hT y
    have hB : ‖B x y‖ ≤ b * ‖x‖ * ‖y‖ := by
      simpa only [B, LinearMap.sub_apply, modelMul_apply] using herr x y
    have htb := (hT (B x y)).trans (mul_le_mul_of_nonneg_left hB (by positivity))
    have hprod := ((modelJBNorm s).norm_mul_le (T x) (T y)).trans
      (mul_le_mul htx hty (norm_nonneg _) (by positivity))
    apply ((norm_sub_le _ _).trans (add_le_add
      ((norm_add_le _ _).trans (add_le_add (hR x y) htb)) hprod)).trans
    calc
      _ ≤ (116 * sumK * ε + 28 * sumK ^ 2 * b ^ 2) * ‖x‖ * ‖y‖ := by
        nlinarith only [mul_nonneg (mul_nonneg (mul_nonneg (mul_nonneg
          (sub_nonneg.mpr hk) hk₀) (sq_nonneg b)) (norm_nonneg x)) (norm_nonneg y)]
      _ ≤ (116 * sumK * ε + 28 * sumK ^ 2 * b ^ 2) * (2 * ‖g x‖) * (2 * ‖g y‖) :=
        mul_le_mul (mul_le_mul_of_nonneg_left (hl x) (by positivity)) (hl y)
          (norm_nonneg _) (by positivity)
      _ = _ := by unfold newtonLinear newtonQuadratic; ring

end AlmostIdempotent.N2
