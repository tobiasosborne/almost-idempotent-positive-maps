/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Commutative.Normalize
public import AlmostIdempotent.Factorization.RepairSums.Square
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
  have hb := h.budget_bounds.1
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
    (fun x ↦ RepairSums.signedSandwichSum h hs p x h.budget_bounds.1)
  obtain ⟨W, hpW, hW⟩ := assembleDecoder h hs p
  exact ⟨D, W, hpD, hpW, hD, hW⟩

/-- A positive ambient-valued map can be normalized with cost controlled by its unit
error. The bound is expressed in terms of its distance from the signed encoder. -/
private theorem normalizeAmbient (h : Small v η δ) (hs : s.albert = 0) (p : Signed v)
    (D : JBModel s →ₗ[ℝ] SA E) (hp : EncPos D)
    {a : ℝ} (ha : 0 ≤ a) (hδ : δ ≤ 4 * a) (hd : Close a D p.D) :
    ∃ Δ : JBModel s →ₗ[ℝ] SA E, EncPos Δ ∧ Δ 1 = 1 ∧ Close (4 * a) Δ p.D := by
  obtain ⟨hu, _, _, _, hn, _⟩ := signedBounds h p
  obtain ⟨n, j, hj, hjn, hjm⟩ := specialRealization hs
  have hunit : ‖(1 : JBModel s)‖ ≤ 1 := by
    rw [← hjn, hj]
    exact ContinuousLinearMap.norm_id_le
  rcases Nat.eq_zero_or_pos n with rfl | hn'
  · have hz : (1 : JBModel s) = 0 := by
      apply norm_eq_zero.mp
      rw [← hjn, Subsingleton.elim (j 1) 0, norm_zero]
    have hu' : (0 : Op E) = 1 := by simpa [hz] using congrArg Subtype.val hu
    have := subsingleton_of_zero_eq_one hu'
    refine ⟨0, fun _ ↦ le_rfl, Subsingleton.elim _ _, fun x ↦ ?_⟩
    rw [Subsingleton.elim (p.D x) 0]
    simp
    positivity
  have : Nonempty (Fin n) := ⟨⟨0, hn'⟩⟩
  obtain ⟨f, hf, hfp, hfn⟩ := ambientState (E := EuclideanSpace ℂ (Fin n))
  let g := f.comp j
  have hgp (x : JBModel s) : 0 ≤ g (x * x) :=
    hfp _ ((square_iff_realization_nonneg j hj hjn hjm _).1 ⟨x, rfl⟩)
  have hg (x : JBModel s) : ‖g x‖ ≤ ‖x‖ := (hfn (j x)).trans_eq (hjn x)
  obtain ⟨Δ, hpΔ, huΔ, hcΔ⟩ := completeEncoder (P := Square) D p.D ha hunit hu
    (fun _ ⟨z, hz⟩ ↦ hz ▸ hp z) hd
    (fun x ↦ (hn x).trans (mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg x)))
    g (by change f (j 1) = 1; rw [hj, hf]) (fun _ ⟨z, hz⟩ ↦ hz ▸ hgp z) hg
  exact ⟨Δ, fun x ↦ hpΔ _ ⟨x, rfl⟩, huΔ, hcΔ⟩

/-- Normalize a model-valued positive map before precomposition with the input map.
The relevant unit is unchanged by that precomposition. -/
private theorem normalizeModel (h : Small v η δ) (hs : s.albert = 0) (p : Signed v)
    (W : SA E →ₗ[ℝ] JBModel s) (hp : DecPos W)
    {a : ℝ} (ha : 0 ≤ a) (hslope : 2 * budget η δ ≤ 4 * a)
    (hw : Close a (fun X ↦ W (onSA h.data.positive X)) p.T) :
    ∃ L : SA E →ₗ[ℝ] JBModel s, DecPos L ∧ L 1 = 1 ∧
      Close (4 * a) (fun X ↦ L (onSA h.data.positive X)) p.T := by
  obtain ⟨_, hT₁, _, _, _, hT⟩ := signedBounds h p
  let F := onSA h.data.positive
  have hF : F 1 = 1 := Subtype.ext h.data.unital
  rcases subsingleton_or_nontrivial E with hE | hE
  · have h₁ : (0 : JBModel s) = 1 := by
      calc
        _ = p.T 0 := (map_zero _).symm
        _ = p.T 1 := congrArg p.T (Subsingleton.elim _ _)
        _ = 1 := hT₁
    refine ⟨W, hp, ?_, fun X ↦ (hw X).trans ?_⟩
    · rw [Subsingleton.elim (1 : SA E) 0, map_zero, h₁]
    · exact mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg X)
  obtain ⟨f, hf, hfp, hfn⟩ := ambientState (E := E)
  obtain ⟨n, j, hj, hjn, hjm⟩ := specialRealization hs
  have hu : ‖(1 : JBModel s)‖ ≤ 1 := by rw [← hjn, hj]; exact ContinuousLinearMap.norm_id_le
  have herr : ‖W 1 - 1‖ ≤ a := by
    have hh : ‖W (F 1) - p.T 1‖ ≤ a * ‖(1 : SA E)‖ := hw 1
    rw [hF, hT₁, show ‖(1 : SA E)‖ = 1 from (norm_one : ‖(1 : Op E)‖ = 1), mul_one] at hh
    exact hh
  let k := a • (1 : JBModel s) - (W 1 - 1)
  have hk : 0 ≤ (j k : Op (EuclideanSpace ℂ (Fin n))) := by
    let x := j (W 1 - 1)
    have hx : (x : Op (EuclideanSpace ℂ (Fin n))) ≤ a • 1 := by
      refine x.property.le_algebraMap_norm_self.trans ?_
      rw [Algebra.algebraMap_eq_smul_one]
      exact smul_le_smul_of_nonneg_right ((hjn _).le.trans herr) zero_le_one
    change 0 ≤ (j (a • 1 - (W 1 - 1)) : Op (EuclideanSpace ℂ (Fin n)))
    rw [map_sub, map_smul, hj]
    exact sub_nonneg.mpr hx
  have hkn : ‖k‖ ≤ 2 * a := by
    calc
      _ ≤ ‖a • (1 : JBModel s)‖ + ‖W 1 - 1‖ := norm_sub_le _ _
      _ ≤ a * 1 + a := by rw [norm_smul, Real.norm_of_nonneg ha]; gcongr
      _ = _ := by ring
  let L := fillUnit W f k a
  refine ⟨L, ?_, ?_, ?_⟩
  · intro X hX
    apply (square_iff_realization_nonneg j hj hjn hjm _).2
    change 0 ≤ j ((1 + a)⁻¹ • (W X + f X • k))
    rw [map_smul, map_add, map_smul]
    change 0 ≤ (1 + a)⁻¹ • ((j (W X) : Op (EuclideanSpace ℂ (Fin n))) +
      f X • (j k : Op (EuclideanSpace ℂ (Fin n))))
    exact smul_nonneg (by positivity) (add_nonneg
      ((square_iff_realization_nonneg j hj hjn hjm _).1 (hp X hX)) (smul_nonneg (hfp X hX) hk))
  · change (1 + a)⁻¹ • (W 1 + f 1 • k) = 1
    rw [hf, one_smul, show W 1 + k = (1 + a) • 1 by dsimp [k]; rw [add_smul, one_smul]; abel,
      smul_smul, inv_mul_cancel₀ (by positivity : 0 < 1 + a).ne', one_smul]
  · exact fillUnit_close (W.comp F) p.T (f.comp F) ha hw
      (fun X ↦ (hT X).trans (mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg X)))
      (fun X ↦ (hfn _).trans (h.data.positive.norm_map_le_of_isSelfAdjoint h.data.unital X.property))
      hkn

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
  have hb := h.budget_bounds.1
  have he : 0 ≤ sumEncodeConst := by norm_num [sumEncodeConst, sandwichConst]
  have hu : 0 ≤ blockDecodeConst := by norm_num [blockDecodeConst, sandwichConst]
  have hδ : δ ≤ 4 * (sumEncodeConst * budget η δ) := by
    have hδb : δ ≤ budget η δ := by unfold budget; linarith [h.eta_nonneg, h.rho_nonneg]
    exact hδb.trans (by
      rw [← mul_assoc]
      exact le_mul_of_one_le_left hb (by norm_num [sumEncodeConst, sandwichConst]))
  obtain ⟨Δ, hpΔ, hΔ, heΔ⟩ := normalizeAmbient h hs p D hD (mul_nonneg he hb) hδ hd
  have hslope : 2 * budget η δ ≤ 4 * (blockDecodeConst * budget η δ) := by
    rw [← mul_assoc]
    exact mul_le_mul_of_nonneg_right (by norm_num [blockDecodeConst, sandwichConst]) hb
  obtain ⟨L, hpL, hL, heL⟩ := normalizeModel h hs p W hW (mul_nonneg hu hb) hslope hw
  refine ⟨Δ, L, hpΔ, hΔ, hpL, hL, ?_, ?_⟩
  · rw [show normalizedEncodeConst * budget η δ = 4 * (sumEncodeConst * budget η δ) by
      unfold normalizedEncodeConst sumEncodeConst; ring]
    exact heΔ
  · rw [show normalizedDecodeConst * budget η δ = 4 * (blockDecodeConst * budget η δ) by
      unfold normalizedDecodeConst blockDecodeConst; ring]
    exact heL

end AlmostIdempotent.Factorization
