/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.RepairSums.Normalize
public import AlmostIdempotent.Factorization.RepairSums.Encoder
public import AlmostIdempotent.Factorization.RepairSums.Transfer
public import AlmostIdempotent.Factorization.TraceRepair
public import AlmostIdempotent.Factorization.RealRepair
public import AlmostIdempotent.Factorization.CycleEncoder
public import AlmostIdempotent.Factorization.CycleDecoder

/-!
# Assembly of local positive repairs

## Implementation notes
The decoder is stored before its final precomposition. Both global bounds are independent of the
number of blocks.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Enlarge a local decoder tolerance without changing its positive map. -/
private theorem localDecoder_mono {B : Type*} [NormedAddCommGroup B] [NormedSpace ℝ B] [Mul B]
    {d : Data Φ η} {p : Signed v} {get : JBModel s → B} {a b : ℝ}
    (h : LocalDecoder d p get a) (hab : a ≤ b) : LocalDecoder d p get b := by
  obtain ⟨W, hp, hw⟩ := h
  exact ⟨W, hp, fun X ↦ (hw X).trans (mul_le_mul_of_nonneg_right hab (norm_nonneg X))⟩

/-- Coordinatewise positive square roots assemble in the product. The supremum norm
preserves the error bound of the worst coordinate, including empty coordinate families. -/
private theorem assembleDecoder (h : Small v η δ) (hs : s.albert = 0) (p : Signed v) :
    ∃ W : SA E →ₗ[ℝ] JBModel s, DecPos W ∧
      Close (blockDecodeConst * budget η δ) (fun X ↦ W (onSA h.data.positive X)) p.T := by
  classical
  have : IsEmpty (Fin s.albert) := hs ▸ Fin.isEmpty'
  have hb := h.repairBudget_bounds.1
  have ht : traceDecodeConst * budget η δ ≤ blockDecodeConst * budget η δ :=
    mul_le_mul_of_nonneg_right (by norm_num [traceDecodeConst, blockDecodeConst, sandwichConst]) hb
  have hr : realDecodeConst * budget η δ ≤ blockDecodeConst * budget η δ :=
    mul_le_mul_of_nonneg_right (by norm_num [realDecodeConst, blockDecodeConst, sandwichConst]) hb
  choose S hS eS using fun i ↦ localDecoder_mono (spinTraceDecoder h p i) ht
  choose R hR eR using fun i ↦ localDecoder_mono (realDecoder h p i) hr
  have hc (i : Fin s.complex.length) :
      LocalDecoder h.data p (complexGet i) (blockDecodeConst * budget η δ) := by
    rcases le_or_gt (s.complex.get i) 2 with hi | hi
    · exact localDecoder_mono (complexTraceDecoder h p i hi) ht
    · exact complexCycleDecoder h hs p i hi
  have hq (i : Fin s.quaternion.length) :
      LocalDecoder h.data p (quaternionGet i) (blockDecodeConst * budget η δ) := by
    rcases le_or_gt (s.quaternion.get i) 2 with hi | hi
    · exact localDecoder_mono (quaternionTraceDecoder h p i hi) ht
    · exact quaternionCycleDecoder h hs p i hi
  choose C hC eC using hc
  choose Q hQ eQ using hq
  let W : SA E →ₗ[ℝ] JBModel s := (LinearMap.pi S).prod ((LinearMap.pi R).prod
    ((LinearMap.pi C).prod ((LinearMap.pi Q).prod 0)))
  refine ⟨W, ?_, ?_⟩
  · intro X hX
    choose zS hzS using fun i ↦ hS i X hX
    choose zR hzR using fun i ↦ hR i X hX
    choose zC hzC using fun i ↦ hC i X hX
    choose zQ hzQ using fun i ↦ hQ i X hX
    exact ⟨(zS, zR, zC, zQ, 0), Prod.ext (funext hzS) (Prod.ext (funext hzR)
      (Prod.ext (funext hzC) (Prod.ext (funext hzQ) (Subsingleton.elim _ _))))⟩
  · intro X
    have hn : 0 ≤ blockDecodeConst * budget η δ * ‖X‖ :=
      mul_nonneg (mul_nonneg (by norm_num [blockDecodeConst, sandwichConst]) hb) (norm_nonneg X)
    simp only [Prod.norm_def, max_le_iff, pi_norm_le_iff_of_nonneg hn]
    exact ⟨fun i ↦ eS i X, fun i ↦ eR i X, fun i ↦ eC i X, fun i ↦ eQ i X,
      fun i ↦ isEmptyElim i⟩

/-- Two independent sign averages glue local encoders; the sup norm glues local decoders.
`t3-linear-general` ⟨1⟩9 ⟨2⟩1 and `t3-repair-sums` ⟨1⟩6. -/
theorem assembleRaw (h : Small v η δ) (hs : s.albert = 0) (p : Signed v) :
    ∃ (D : JBModel s →ₗ[ℝ] SA E) (W : SA E →ₗ[ℝ] JBModel s), EncPos D ∧ DecPos W ∧
      Close (sumEncodeConst * budget η δ) D p.D ∧
      Close (blockDecodeConst * budget η δ) (fun X ↦ W (onSA h.data.positive X)) p.T := by
  obtain ⟨D, hpD, hD⟩ := assembleEncoder h hs p
    (fun x ↦ RepairSums.signedSandwichSum h hs p x h.repairBudget_bounds.1)
  obtain ⟨W, hpW, hW⟩ := assembleDecoder h hs p
  exact ⟨D, W, hpD, hpW, hD, hW⟩

/-- Normalize the assembled maps at their units, preserving the decoder's factorization,
`t3-linear-general` ⟨1⟩9 ⟨2⟩2. -/
theorem normalizeLegs (h : Small v η δ) (hs : s.albert = 0) (p : Signed v)
    (D : JBModel s →ₗ[ℝ] SA E) (W : SA E →ₗ[ℝ] JBModel s) (hD : EncPos D) (hW : DecPos W)
    (hd : Close (sumEncodeConst * budget η δ) D p.D)
    (hw : Close (blockDecodeConst * budget η δ) (fun X ↦ W (onSA h.data.positive X)) p.T) :
    ∃ (Δ : JBModel s →ₗ[ℝ] SA E) (L : SA E →ₗ[ℝ] JBModel s),
      EncPos Δ ∧ Δ 1 = 1 ∧ DecPos L ∧ L 1 = 1 ∧
      Close (normalizedEncodeConst * budget η δ) Δ p.D ∧
      Close (normalizedDecodeConst * budget η δ) (fun X ↦ L (onSA h.data.positive X)) p.T := by
  have hb := h.repairBudget_bounds.1
  have he : 0 ≤ sumEncodeConst := by norm_num [sumEncodeConst, sandwichConst]
  have hu : 0 ≤ blockDecodeConst := by norm_num [blockDecodeConst, sandwichConst]
  have hδ : δ ≤ 4 * (sumEncodeConst * budget η δ) := by
    have hδb : δ ≤ budget η δ := by unfold budget; linarith [h.eta_nonneg, h.rho_nonneg]
    exact hδb.trans (by
      rw [← mul_assoc]
      exact le_mul_of_one_le_left hb (by norm_num [sumEncodeConst, sandwichConst]))
  obtain ⟨Δ, hpΔ, hΔ, heΔ⟩ := RepairSums.normalizeAmbient h hs p D hD
    (mul_nonneg he hb) hδ hd
  have hslope : 2 * budget η δ ≤ 4 * (blockDecodeConst * budget η δ) := by
    rw [← mul_assoc]
    exact mul_le_mul_of_nonneg_right (by norm_num [blockDecodeConst, sandwichConst]) hb
  obtain ⟨L, hpL, hL, heL⟩ := RepairSums.normalizeModel h hs p W hW
    (mul_nonneg hu hb) hslope hw
  refine ⟨Δ, L, hpΔ, hΔ, hpL, hL, ?_, ?_⟩
  · rw [show normalizedEncodeConst * budget η δ = 4 * (sumEncodeConst * budget η δ) by
      unfold normalizedEncodeConst sumEncodeConst; ring]
    exact heΔ
  · rw [show normalizedDecodeConst * budget η δ = 4 * (blockDecodeConst * budget η δ) by
      unfold normalizedDecodeConst blockDecodeConst; ring]
    exact heL

end AlmostIdempotent.Factorization
