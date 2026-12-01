/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.RepairSums
public import AlmostIdempotent.Factorization.ProductRecovery
public import AlmostIdempotent.Factorization.AlbertExclusion

/-!
# Linear estimate on the supplied N2 model

## Implementation notes
The zero space is treated separately because N2 requires a unit near norm one.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Insert the signed legs in the two compositions, ⟨1⟩9 ⟨2⟩2.
The model-side estimate reserves a factor of three for product recovery. -/
theorem compositionBounds (h : Small v η δ) (p : Signed v) (Δ : JBModel s →ₗ[ℝ] SA E)
    (Υ : SA E →ₗ[ℝ] JBModel s) (hΔ : EncPos Δ) (hΔ₁ : Δ 1 = 1) (hΥ : DecPos Υ)
    (hΥ₁ : Υ 1 = 1) (hd : Close (normalizedEncodeConst * budget η δ) Δ p.D)
    (hl : Close (normalizedDecodeConst * budget η δ) Υ p.T) :
    Close (repairConst * budget η δ) (fun X ↦ Δ (Υ X)) (onSA h.data.positive) ∧
    Close (repairConst * budget η δ / 3) (fun x ↦ Υ (Δ x)) id := by
  obtain ⟨_, _, hTD, hDT, hD, hT⟩ := signedBounds h p
  have hr : 0 ≤ rho η := by
    unfold rho
    apply mul_nonneg (by norm_num)
    apply sub_nonneg.mpr
    apply (one_le_inv₀ (Real.sqrt_pos.2 (by linarith [h.eta_lt]))).2
    exact Real.sqrt_le_one.2 (by linarith [h.eta_nonneg])
  have hb : 0 ≤ budget η δ := by unfold budget; linarith [h.eta_nonneg, h.delta_nonneg]
  have hrb : rho η ≤ budget η δ := by unfold budget; linarith [h.eta_nonneg, h.delta_nonneg]
  have he : 0 ≤ normalizedEncodeConst * budget η δ :=
    mul_nonneg (by norm_num [normalizedEncodeConst, sandwichConst]) hb
  have hl₀ : 0 ≤ normalizedDecodeConst * budget η δ :=
    mul_nonneg (by norm_num [normalizedDecodeConst, sandwichConst]) hb
  have hD₂ (x : JBModel s) : ‖p.D x‖ ≤ 2 * ‖x‖ :=
    (hD x).trans (mul_le_mul_of_nonneg_right (by linarith [h.delta_lt]) (norm_nonneg x))
  have hT₂ (X : SA E) : ‖p.T X‖ ≤ 2 * ‖X‖ := by
    have hs := h.small
    norm_num [normalizeThreshold, sandwichConst] at hs
    exact (hT X).trans (mul_le_mul_of_nonneg_right (by linarith only [hs]) (norm_nonneg X))
  constructor
  · intro X
    change ‖Δ (Υ X) - onSA h.data.positive X‖ ≤ _
    have h₁ : ‖Δ (Υ X) - Δ (p.T X)‖ ≤ normalizedDecodeConst * budget η δ * ‖X‖ := by
      rw [← map_sub]
      exact (encoderContractive Δ hΔ hΔ₁ _).trans (hl X)
    have h₂ := (hd (p.T X)).trans (mul_le_mul_of_nonneg_left (hT₂ X) he)
    have h₃ := (hDT X).trans (mul_le_mul_of_nonneg_right hrb (norm_nonneg X))
    have hcoef : normalizedDecodeConst + 2 * normalizedEncodeConst + 1 ≤ repairConst := by
      norm_num [normalizedEncodeConst, normalizedDecodeConst, repairConst, sandwichConst]
    linarith only [norm_sub_le_norm_sub_add_norm_sub (Δ (Υ X)) (Δ (p.T X))
      (onSA h.data.positive X),
      norm_sub_le_norm_sub_add_norm_sub (Δ (p.T X)) (p.D (p.T X)) (onSA h.data.positive X),
      h₁, h₂, h₃, mul_le_mul_of_nonneg_right hcoef (mul_nonneg hb (norm_nonneg X))]
  · intro x
    change ‖Υ (Δ x) - x‖ ≤ _
    have h₁ : ‖Υ (Δ x) - Υ (p.D x)‖ ≤
        normalizedEncodeConst * budget η δ * ‖x‖ := by
      rw [← map_sub]
      exact (decoderContractive Υ hΥ hΥ₁ _).trans (hd x)
    have h₂ := (hl (p.D x)).trans (mul_le_mul_of_nonneg_left (hD₂ x) hl₀)
    rw [hTD] at h₂
    have hcoef : normalizedEncodeConst + 2 * normalizedDecodeConst ≤ repairConst / 3 := by
      norm_num [normalizedEncodeConst, normalizedDecodeConst, repairConst, sandwichConst]
    linarith only [norm_sub_le_norm_sub_add_norm_sub (Υ (Δ x)) (Υ (p.D x)) x, h₁, h₂,
      mul_le_mul_of_nonneg_right hcoef (mul_nonneg hb (norm_nonneg x))]

/-- Compose normalized legs and polarize, `t3-linear-general` ⟨1⟩9 ⟨2⟩2. -/
theorem suppliedSmall (h : Small v η δ) (hs : s.albert = 0) :
    Repairs (s := s) h.data.positive (repairConst * budget η δ) := by
  obtain ⟨p⟩ := signedExists v
  obtain ⟨D, W, hD, hW, hd, hw⟩ := assembleRaw h hs p
  obtain ⟨Δ, L, hΔ, hΔ₁, hL, hL₁, hd', hl'⟩ := normalizeLegs h hs p D W hD hW hd hw
  let Υ := L.comp (onSA h.data.positive)
  have hp : DecPos Υ := fun X hX ↦ hL _ (h.data.positive _ hX)
  have hu : Υ 1 = 1 := by
    change L (onSA h.data.positive 1) = 1
    rw [show onSA h.data.positive 1 = 1 from Subtype.ext h.data.unital, hL₁]
  obtain ⟨hH, hJ⟩ := compositionBounds h p Δ Υ hΔ hΔ₁ hp hu hd' hl'
  refine ⟨Δ, L, hΔ, hΔ₁, hL, hL₁, hH, ?_, ?_⟩
  · intro x
    have hh := hJ x
    change ‖Υ (Δ x) - x‖ ≤ _ at hh ⊢
    linarith [norm_nonneg (Υ (Δ x) - x)]
  · intro x y
    have hm := productRecovery Δ Υ hΔ hΔ₁ hp hu hJ x y
    convert hm using 1
    ring

/-- The binomial projection fixes the unit throughout its convergence interval. -/
private theorem rangeOne_eq_one_of_lt_quarter (h : Data Φ η) (hη : 0 ≤ η) (ht : η < 1 / 4) :
    (rangeOne Φ : Op E) = 1 := by
  let T := Φ.toContinuousLinearMap
  let d := T - T ^ 2
  have hrad : 4 * ‖d‖ < 1 := by
    linarith [show ‖d‖ ≤ η from N1.defect_norm_le hη h.defect]
  have hT : T 1 = 1 := h.unital
  have hd : d 1 = 0 := by
    change T 1 - T (T 1) = 0
    simp only [hT, sub_self]
  have hS : N1.binomialSum d 1 = 1 := by
    have he := (ContinuousLinearMap.apply ℂ (Op E) (1 : Op E)).map_tsum
      (N1.summable_norm_binomial hrad).of_norm
    change N1.binomialSum d 1 = ∑' k : ℕ, (Nat.choose (2 * k) k : ℂ) • (d ^ k) 1 at he
    rw [he, tsum_eq_single 0]
    · simp
    · intro k hk
      obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hk
      rw [pow_succ, mul_apply_eq_comp, hd, map_zero, smul_zero]
  have hP : spectralIdempotent Φ 1 = 1 := by
    change ((2⁻¹ : ℂ) • (1 + ((2 : ℕ) • T - 1) * N1.binomialSum d)) 1 = 1
    simp only [smul_apply, add_apply,
      one_apply_eq_self, mul_apply_eq_comp, hS,
      sub_apply, two_smul, hT, add_sub_cancel_right]
    rw [← two_smul ℂ, smul_smul]
    norm_num
  change hermPart (spectralIdempotent Φ (hermPart (1 : Op E))) = 1
  simp only [N1.hermPart_eq_self (IsSelfAdjoint.one (Op E)), hP]

/-- A unit vector gives a positive normalized real functional on the hermitian operators. -/
private theorem existsHermitianState [Nontrivial E] :
    ∃ f : SA E →ₗ[ℝ] ℝ, f 1 = 1 ∧ ∀ X, 0 ≤ X → 0 ≤ f X := by
  obtain ⟨x, hx⟩ := exists_ne (0 : E)
  let u := ((‖x‖ : ℂ)⁻¹) • x
  have hu : ‖u‖ = 1 := by simp [u, norm_smul, hx]
  let g := (innerSL ℂ u).comp (ContinuousLinearMap.apply ℂ E u)
  let f := Complex.reCLM.toLinearMap.comp ((g.toLinearMap.restrictScalars ℝ).comp
    (selfAdjoint.submodule ℝ (Op E)).subtype)
  refine ⟨f, ?_, ?_⟩
  · change (inner ℂ u u).re = 1
    simp [inner_self_eq_norm_sq_to_K, hu]
  · intro X hX
    exact (ContinuousLinearMap.nonneg_iff_isPositive.mp
      (show 0 ≤ (X : Op E) from hX)).re_inner_nonneg_right u

/-- In a unital special realization, scalar states yield positive unital maps in both directions. -/
private theorem scalarLegs [Nontrivial E] (hs : s.albert = 0) (hne : (1 : JBModel s) ≠ 0) :
    ∃ (D : JBModel s →ₗ[ℝ] SA E) (L : SA E →ₗ[ℝ] JBModel s),
      EncPos D ∧ D 1 = 1 ∧ DecPos L ∧ L 1 = 1 := by
  obtain ⟨n, j, hj, hjn, hjm⟩ := specialRealization hs
  let H := EuclideanSpace ℂ (Fin n)
  have hinj : Function.Injective j := by
    intro x y hxy
    apply sub_eq_zero.mp
    apply norm_eq_zero.mp
    rw [← hjn, map_sub, hxy, sub_self, norm_zero]
  have : Nontrivial H := by
    rcases subsingleton_or_nontrivial H with hH | hH
    · exact False.elim (hne (hinj (Subsingleton.elim (α := SA H) _ _)))
    · exact hH
  obtain ⟨f, hf, hfp⟩ := existsHermitianState (E := H)
  obtain ⟨g, hg, hgp⟩ := existsHermitianState (E := E)
  let D := (f.comp j).smulRight (1 : SA E)
  let L := g.smulRight (1 : JBModel s)
  have square (a : SA H) : (jordanMul a a : Op H) = (a : Op H) * a := by
    simp [← two_smul ℝ, smul_smul]
  refine ⟨D, L, ?_, ?_, ?_, ?_⟩
  · intro x
    change 0 ≤ f (j (x * x)) • (1 : Op E)
    rw [hjm]
    refine smul_nonneg (hfp _ ?_) zero_le_one
    change 0 ≤ (jordanMul (j x) (j x) : Op H)
    rw [square]
    simpa only [(j x).property.star_eq] using star_mul_self_nonneg (j x : Op H)
  · change f (j 1) • (1 : SA E) = 1
    rw [hj, hf, one_smul]
  · intro X hX
    refine ⟨Real.sqrt (g X) • (1 : JBModel s), hinj ?_⟩
    change j (g X • 1) = _
    rw [hjm, map_smul, map_smul, hj]
    apply Subtype.ext
    rw [square]
    change g X • (1 : Op H) = (Real.sqrt (g X) • (1 : Op H)) * (Real.sqrt (g X) • 1)
    rw [smul_mul_assoc, one_mul, smul_smul, Real.mul_self_sqrt (hgp X hX)]
  · change g 1 • (1 : JBModel s) = 1
    rw [hg, one_smul]

/-- At tolerance six, contractivity controls both compositions and product recovery. -/
private theorem coarseRepair (h : Data Φ η) (D : JBModel s →ₗ[ℝ] SA E)
    (L : SA E →ₗ[ℝ] JBModel s) (hD : EncPos D) (huD : D 1 = 1)
    (hL : DecPos L) (huL : L 1 = 1) {c : ℝ} (hc : 6 ≤ c) : Repairs (s := s) h.positive c := by
  let Υ := L.comp (onSA h.positive)
  have hp : DecPos Υ := fun X hX ↦ hL _ (h.positive _ hX)
  have hu : Υ 1 = 1 := by
    change L (onSA h.positive 1) = 1
    rw [show onSA h.positive 1 = 1 from Subtype.ext h.unital, huL]
  have hJ : Close 2 (fun x ↦ Υ (D x)) id := by
    intro x
    exact (norm_sub_le _ _).trans (by
      change ‖Υ (D x)‖ + ‖x‖ ≤ _
      linarith [(decoderContractive Υ hp hu _).trans (encoderContractive D hD huD x)])
  refine ⟨D, L, hD, huD, hL, huL, ?_, ?_, ?_⟩
  · intro X
    exact (norm_sub_le _ _).trans (by
      change ‖D (Υ X)‖ + ‖onSA h.positive X‖ ≤ _
      have hΦ : ‖onSA h.positive X‖ ≤ ‖X‖ :=
        h.positive.norm_map_le_of_isSelfAdjoint h.unital X.property
      linarith [(encoderContractive D hD huD _).trans (decoderContractive Υ hp hu X),
        mul_le_mul_of_nonneg_right (show 2 ≤ c by linarith) (norm_nonneg X)])
  · exact fun x ↦ (hJ x).trans (mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg x))
  · intro x y
    exact (productRecovery D Υ hD huD hp hu hJ x y).trans
      (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg x))
        (norm_nonneg y))

/-- Use scalar-state legs once 30000 K s exceeds 2, `t3-linear-general` ⟨1⟩9. -/
theorem suppliedLarge (h : Data Φ η) (hη : 0 ≤ η) (hη' : η < 1 / 4) (hδ : 0 ≤ δ)
    (hδ' : δ < 1) (hv : RangeIso δ v) (hs : s.albert = 0) (ht : normalizeThreshold < budget η δ) :
    Repairs (s := s) h.positive (repairConst * budget η δ) := by
  have hc : 6 ≤ repairConst * budget η δ := by
    unfold normalizeThreshold at ht
    norm_num [repairConst, sandwichConst] at ht ⊢
    linarith
  rcases subsingleton_or_nontrivial E with hE | hE
  · have : Subsingleton (JBModel s) := v.injective.subsingleton
    exact coarseRepair h 0 0 (fun _ ↦ le_rfl) (Subsingleton.elim _ _)
      (fun _ _ ↦ ⟨0, Subsingleton.elim _ _⟩) (Subsingleton.elim _ _) hc
  · have hunit : (v 1 : Op E) = 1 :=
      (congrArg (fun z : rangeAlgebra Φ ↦ (z : Op E)) hv.map_unit).trans
        (rangeOne_eq_one_of_lt_quarter h hη hη')
    -- The supplied distortion bounds the model unit's norm below by one half.
    have hpos : 0 < 1 + δ := by linarith only [hδ]
    have hnorm : 1 / (1 + δ) ≤ ‖(1 : JBModel s)‖ := by
      apply (div_le_iff₀ hpos).2
      have h₁ := hv.norm_le 1
      change ‖(v 1 : Op E)‖ ≤ _ at h₁
      rwa [hunit, norm_one, mul_comm] at h₁
    have hhalf : (1 / 2 : ℝ) ≤ 1 / (1 + δ) :=
      one_div_le_one_div_of_le hpos (by linarith only [hδ'])
    have hne := norm_pos_iff.mp ((by norm_num : (0 : ℝ) < 1 / 2).trans_le (hhalf.trans hnorm))
    obtain ⟨D, L, hD, huD, hL, huL⟩ := scalarLegs (E := E) hs hne
    exact coarseRepair h D L hD huD hL huL hc

/-- The general supplied-model conclusion, `t3-linear-general` (a), for every repair parameter. -/
theorem suppliedModel (h : Data Φ η) (hη : 0 ≤ η) (hη' : η < 1 / 4)
    (hδ : 0 ≤ δ) (hδ' : δ < 1) (hv : RangeIso δ v) (hs : s.albert = 0) :
    Repairs (s := s) h.positive (repairConst * budget η δ) := by
  rcases le_or_gt (budget η δ) normalizeThreshold with ht | ht
  · exact suppliedSmall ⟨h, hη, hη', hδ, hδ', hv, ht⟩ hs
  · exact suppliedLarge h hη hη' hδ hδ' hv hs ht

/-- Convert the rounded N3 interval into all small-model hypotheses, ⟨1⟩2. -/
theorem headlineSmall [Nontrivial E] (h : Data Φ η) (hη : η ≤ n3Threshold)
    (hv : RangeIso (resetConstB * (n1Const * η)) v) :
    Small v η (resetConstB * (n1Const * η)) ∧ η ≤ albertEta ∧
    resetConstB * (n1Const * η) ≤ albertDelta ∧
    repairConst * budget η (resetConstB * (n1Const * η)) ≤ n3Const * η := by
  have hn := h.defect 1
  rw [norm_one, mul_one] at hn
  have h₀ := (norm_nonneg _).trans hn
  obtain ⟨h₁, _, he, hd, ht, _, hc⟩ := effectiveMargins
  have hδ₀ : 0 ≤ resetConstB * (n1Const * η) :=
    mul_nonneg (by norm_num [resetConstB]) (mul_nonneg (by norm_num [n1Const]) h₀)
  have hδ : resetConstB * (n1Const * η) ≤ albertDelta := le_trans
    (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left hη (by norm_num [n1Const]))
      (by norm_num [resetConstB])) hd
  have hb : budget η (resetConstB * (n1Const * η)) ≤ rangeConst * η := by
    unfold budget rangeConst
    linarith [rho_le h₀ (hη.trans h₁)]
  refine ⟨⟨h, h₀, (hη.trans h₁).trans_lt (by norm_num [n1Threshold]), hδ₀,
    hδ.trans_lt (by norm_num [albertDelta, albertGamma]), hv, ?_⟩, hη.trans he, hδ, ?_⟩
  · have hk : 0 ≤ rangeConst := by norm_num [rangeConst, n1Const, resetConstB]
    exact hb.trans ((mul_le_mul_of_nonneg_left hη hk).trans ht)
  · rw [← hc, mul_assoc]
    exact mul_le_mul_of_nonneg_left hb (by norm_num [repairConst, sandwichConst])

/-- Widen the three bounds together, `t3-linear-general` ⟨1⟩2. -/
theorem Repairs.mono {hp : IsPositiveMap Φ} {a b : ℝ} (hr : Repairs (s := s) hp a)
    (hab : a ≤ b) : Repairs (s := s) hp b := by
  obtain ⟨D, L, hpD, huD, hpL, huL, hc, hi, hm⟩ := hr
  exact ⟨D, L, hpD, huD, hpL, huL,
    fun X ↦ (hc X).trans (mul_le_mul_of_nonneg_right hab (norm_nonneg X)),
    fun x ↦ (hi x).trans (mul_le_mul_of_nonneg_right hab (norm_nonneg x)),
    fun x y ↦ (hm x y).trans (mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right hab (norm_nonneg x)) (norm_nonneg y))⟩

/-- For the zero Hilbert space take the empty direct sum, the boundary case of ⟨1⟩2. -/
theorem emptyRepair [Subsingleton E] (h : Data Φ η) :
    ∃ s : ModelSpec, s.albert = 0 ∧ Repairs (s := s) h.positive (n3Const * η) := by
  let s : ModelSpec := ⟨[], [], [], [], 0⟩
  have : Subsingleton (JBModel s) := by dsimp [s, JBModel]; infer_instance
  refine ⟨s, rfl, 0, 0, ?_, Subsingleton.elim _ _, ?_, Subsingleton.elim _ _, ?_, ?_, ?_⟩
  · intro x
    simp
  · exact fun _ _ ↦ ⟨0, Subsingleton.elim _ _⟩
  · intro x
    simp [Subsingleton.elim x 0, Subsingleton.elim (onSA h.positive 0) 0]
  · intro x
    simp [Subsingleton.elim x 0]
  · intro x y
    rw [Subsingleton.elim x 0, Subsingleton.elim y 0]
    simp [Subsingleton.elim ((0 : JBModel s) * 0) 0]

end AlmostIdempotent.Factorization
