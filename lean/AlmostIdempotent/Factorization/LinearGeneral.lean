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
  sorry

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

/-- Use scalar-state legs once 30000 K s exceeds 2, `t3-linear-general` ⟨1⟩9. -/
theorem suppliedLarge (h : Data Φ η) (hη : 0 ≤ η) (hη' : η < 1 / 4) (hδ : 0 ≤ δ)
    (hδ' : δ < 1) (hv : RangeIso δ v) (hs : s.albert = 0) (ht : normalizeThreshold < budget η δ) :
    Repairs (s := s) h.positive (repairConst * budget η δ) := by
  sorry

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
