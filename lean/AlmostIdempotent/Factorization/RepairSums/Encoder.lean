/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.TraceRepair
public import AlmostIdempotent.Factorization.RealRepair
public import AlmostIdempotent.Factorization.CycleEncoder
public import AlmostIdempotent.Factorization.RepairSums.Blocks
public import AlmostIdempotent.ForMathlib.Analysis.SignAverage

/-!
# The block-sandwiched positive encoder

## Implementation notes

A local encoder is precomposed with its coordinate projection, compressed by the signed
image of the block unit, and postcomposed with the given positive map.
-/

@[expose] public section

open scoped Quaternion

namespace AlmostIdempotent.Factorization

open RepairSums

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Extend a local encoder to the full input by a contractive coordinate projection. -/
private theorem extendEncoder {B : Type*} [NormedAddCommGroup B] [NormedSpace ℝ B] [Mul B]
    (p : Signed v) (G : JBModel s →ₗ[ℝ] B) (insert : B → JBModel s)
    (hG : ∀ x, G (x * x) = G x * G x) (hGn : ∀ x, ‖G x‖ ≤ ‖x‖) {a b : ℝ}
    (h : LocalEncoder p insert a) (ha : a ≤ b) (hb : 0 ≤ b) :
    ∃ D : JBModel s →ₗ[ℝ] SA E, EncPos D ∧ Close b D (fun x ↦ p.D (insert (G x))) := by
  obtain ⟨D, hp, hd⟩ := h
  refine ⟨D.comp G, fun x ↦ ?_, fun x ↦ (hd _).trans ?_⟩
  · change 0 ≤ D (G (x * x))
    rw [hG]; exact hp _
  · exact mul_le_mul ha (hGn x) (norm_nonneg _) hb

/-- Extend the spin-block encoder to a map on the whole model. -/
private theorem spinBlockEncoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.spin.length) :
    ∃ D : JBModel s →ₗ[ℝ] SA E, EncPos D ∧
      Close (blockEncodeConst * budget η δ) D (fun x ↦ p.D (part (.inl i) x)) := by
  have ht := h.repairBudget_bounds.1
  have hb : 0 ≤ blockEncodeConst * budget η δ :=
    mul_nonneg (by norm_num [blockEncodeConst, sandwichConst]) ht
  have hsmall : 1 * budget η δ ≤ blockEncodeConst * budget η δ :=
    mul_le_mul_of_nonneg_right (by norm_num [blockEncodeConst, sandwichConst]) ht
  let G : JBModel s →ₗ[ℝ] SpinFactor (s.spin.get i) :=
    (LinearMap.proj i).comp (LinearMap.fst ℝ _ _)
  apply extendEncoder p G (spinInsert i) (fun _ ↦ rfl) _ (spinTraceEncoder h p i) hsmall hb
  intro x
  exact (norm_le_pi_norm x.1 i).trans (norm_fst_le x)

/-- Extend the real-block encoder to a map on the whole model. -/
private theorem realBlockEncoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.real.length) :
    ∃ D : JBModel s →ₗ[ℝ] SA E, EncPos D ∧
      Close (blockEncodeConst * budget η δ) D (fun x ↦ p.D (part (.inr (.inl i)) x)) := by
  have ht := h.repairBudget_bounds.1
  have hb : 0 ≤ blockEncodeConst * budget η δ :=
    mul_nonneg (by norm_num [blockEncodeConst, sandwichConst]) ht
  let G : JBModel s →ₗ[ℝ] HermMat ℝ (s.real.get i) :=
    (LinearMap.proj i).comp ((LinearMap.fst ℝ _ _).comp (LinearMap.snd ℝ _ _))
  apply extendEncoder p G (realInsert i) (fun _ ↦ rfl) _ (realEncoder h p i) _ hb
  · intro x
    exact (norm_le_pi_norm x.2.1 i).trans ((norm_fst_le _).trans (norm_snd_le x))
  · exact mul_le_mul_of_nonneg_right (by norm_num [realEncodeConst, blockEncodeConst,
      sandwichConst]) ht

/-- Extend the complex-block encoder to a map on the whole model. -/
private theorem complexBlockEncoder (h : Small v η δ) (hs : s.albert = 0) (p : Signed v)
    (i : Fin s.complex.length) :
    ∃ D : JBModel s →ₗ[ℝ] SA E, EncPos D ∧
      Close (blockEncodeConst * budget η δ) D (fun x ↦ p.D (part (.inr (.inr (.inl i))) x)) := by
  have ht := h.repairBudget_bounds.1
  have hb : 0 ≤ blockEncodeConst * budget η δ :=
    mul_nonneg (by norm_num [blockEncodeConst, sandwichConst]) ht
  have hsmall : 1 * budget η δ ≤ blockEncodeConst * budget η δ :=
    mul_le_mul_of_nonneg_right (by norm_num [blockEncodeConst, sandwichConst]) ht
  let G : JBModel s →ₗ[ℝ] HermMat ℂ (s.complex.get i) :=
    { toFun := complexGet i, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  have hn (x : JBModel s) : ‖G x‖ ≤ ‖x‖ :=
    (norm_le_pi_norm x.2.2.1 i).trans ((norm_fst_le _).trans
      ((norm_snd_le _).trans (norm_snd_le x)))
  change ∃ D : JBModel s →ₗ[ℝ] SA E, EncPos D ∧
    Close (blockEncodeConst * budget η δ) D (fun x ↦ p.D (complexInsert i (G x)))
  apply extendEncoder p G (complexInsert i) (fun _ ↦ rfl) hn ?_ le_rfl hb
  rcases le_or_gt (s.complex.get i) 2 with hi | hi
  · obtain ⟨D, hp, hd⟩ := complexTraceEncoder h p i hi
    exact ⟨D, hp, fun x ↦ (hd x).trans (mul_le_mul_of_nonneg_right hsmall (norm_nonneg x))⟩
  · exact complexCycleEncoder h hs p i hi

/-- Extend the quaternion-block encoder to a map on the whole model. -/
private theorem quaternionBlockEncoder (h : Small v η δ) (hs : s.albert = 0) (p : Signed v)
    (i : Fin s.quaternion.length) :
    ∃ D : JBModel s →ₗ[ℝ] SA E, EncPos D ∧
      Close (blockEncodeConst * budget η δ) D (fun x ↦ p.D (part (.inr (.inr (.inr i))) x)) := by
  have ht := h.repairBudget_bounds.1
  have hb : 0 ≤ blockEncodeConst * budget η δ :=
    mul_nonneg (by norm_num [blockEncodeConst, sandwichConst]) ht
  have hsmall : 1 * budget η δ ≤ blockEncodeConst * budget η δ :=
    mul_le_mul_of_nonneg_right (by norm_num [blockEncodeConst, sandwichConst]) ht
  let G : JBModel s →ₗ[ℝ] HermMat ℍ[ℝ] (s.quaternion.get i) :=
    { toFun := quaternionGet i, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  have hn (x : JBModel s) : ‖G x‖ ≤ ‖x‖ :=
    (norm_le_pi_norm x.2.2.2.1 i).trans ((norm_fst_le _).trans
      ((norm_snd_le _).trans ((norm_snd_le _).trans (norm_snd_le x))))
  change ∃ D : JBModel s →ₗ[ℝ] SA E, EncPos D ∧
    Close (blockEncodeConst * budget η δ) D (fun x ↦ p.D (quaternionInsert i (G x)))
  apply extendEncoder p G (quaternionInsert i) (fun _ ↦ rfl) hn ?_ le_rfl hb
  rcases le_or_gt (s.quaternion.get i) 2 with hi | hi
  · obtain ⟨D, hp, hd⟩ := quaternionTraceEncoder h p i hi
    exact ⟨D, hp, fun x ↦ (hd x).trans (mul_le_mul_of_nonneg_right hsmall (norm_nonneg x))⟩
  · exact quaternionCycleEncoder h hs p i hi

/-- Select the field- and rank-appropriate encoder at each actual coordinate. -/
private theorem blockEncoder (h : Small v η δ) (hs : s.albert = 0) (p : Signed v) (i : Block s) :
    ∃ D : JBModel s →ₗ[ℝ] SA E, EncPos D ∧
      Close (blockEncodeConst * budget η δ) D (fun x ↦ p.D (part i x)) := by
  rcases i with i | i | i | i
  · exact spinBlockEncoder h p i
  · exact realBlockEncoder h p i
  · exact complexBlockEncoder h hs p i
  · exact quaternionBlockEncoder h hs p i

/-- The squared block effects have total mass at most four, uniformly in the number of blocks. -/
private theorem blockMass (h : Small v η δ) (hs : s.albert = 0) (p : Signed v) :
    ‖∑ i, compress h.data (p.D (part i 1)) 1‖ ≤ 4 := by
  classical
  obtain ⟨n, j, hj, hjn, _⟩ := specialRealization hs
  have hu : ‖(1 : JBModel s)‖ ≤ 1 := by rw [← hjn, hj]; exact ContinuousLinearMap.norm_id_le
  let V := (rangeAlgebra Φ).subtype.comp (v.toLinearMap.comp (weights 1))
  let m := LinearMap.mul ℝ (Op E)
  let B := (((2⁻¹ : ℝ) • (m + m.flip)).compl₁₂ V V).compr₂ (Φ.restrictScalars ℝ)
  have hn (a : Block s → ℝ) : ‖V a‖ ≤ 2 * ‖a‖ := by
    calc
      _ ≤ (1 + δ) * ‖weights (1 : JBModel s) a‖ := h.iso.norm_le _
      _ ≤ 2 * (‖a‖ * 1) := mul_le_mul (by linarith [h.delta_lt])
        ((weights_bound _ _).trans (mul_le_mul_of_nonneg_left hu (norm_nonneg _)))
        (norm_nonneg _) (by norm_num)
      _ = _ := by ring
  have hB (a b) : ‖B a b‖ ≤ 4 * ‖a‖ * ‖b‖ := by
    let x := p.D (weights 1 a)
    let y := p.D (weights 1 b)
    have hxy : IsSelfAdjoint (N1.circ (V a) (V b)) := by
      change IsSelfAdjoint (N1.circ (v (weights 1 a) : Op E) (v (weights 1 b)))
      rw [← p.forward, ← p.forward]
      exact (jordanMul x y).property
    calc
      _ ≤ ‖N1.circ (V a) (V b)‖ := h.data.positive.norm_map_le_of_isSelfAdjoint h.data.unital hxy
      _ ≤ ‖V a‖ * ‖V b‖ := N1.circ_norm_le _ _
      _ ≤ (2 * ‖a‖) * (2 * ‖b‖) :=
        mul_le_mul (hn _) (hn _) (norm_nonneg _) (by positivity)
      _ = _ := by ring
  have hd := Fintype.norm_sum_smul_bilinear_diagonal_le B (by norm_num) hB 1
  have he (i : Block s) :
      B (Pi.single i 1) (Pi.single i 1) = (compress h.data (p.D (part i 1)) 1 : Op E) := by
    let u : Block s → ℝ := Pi.single i 1
    change Φ ((2⁻¹ : ℝ) • (V u * V u + V u * V u)) =
      Φ ((p.D (part i 1) : Op E) * 1 * (p.D (part i 1) : Op E))
    simp [V, u, weights_single, p.forward, ← two_smul ℝ, smul_smul]
  change ‖((∑ i, compress h.data (p.D (part i 1)) 1 : SA E) : Op E)‖ ≤ 4
  rw [AddSubmonoidClass.coe_finsetSum]
  simp only [Pi.one_apply, one_smul, he] at hd
  refine hd.trans ?_
  have h₁ : ‖(1 : Block s → ℝ)‖ ≤ 1 :=
    (pi_norm_le_iff_of_nonneg zero_le_one).2 fun _ ↦ (norm_one : ‖(1 : ℝ)‖ = 1).le
  linarith

/-- Replacing the signed block values costs the common error times the total squared mass. -/
private theorem sandwichSumBound (h : Small v η δ) (hs : s.albert = 0) (p : Signed v)
    (hSigned : ∀ x : JBModel s,
      ‖(∑ i, compress h.data (p.D (part i 1)) (p.D (part i x))) - p.D x‖ ≤
        680 * budget η δ * ‖x‖)
    (L : Block s → JBModel s →ₗ[ℝ] SA E)
    (hL : ∀ i, Close (blockEncodeConst * budget η δ) (L i) (fun x ↦ p.D (part i x)))
    (x : JBModel s) :
    ‖(∑ i, compress h.data (p.D (part i 1)) (L i x)) - p.D x‖ ≤
      sumEncodeConst * budget η δ * ‖x‖ := by
  let c := blockEncodeConst * budget η δ * ‖x‖
  let C (i : Block s) := compress h.data (p.D (part i 1))
  let z (i : Block s) := L i x - p.D (part i x)
  let w := ∑ i, C i (z i)
  let g := ∑ i, C i 1
  have hbudget := h.repairBudget_bounds.1
  have hc : 0 ≤ c := mul_nonneg (mul_nonneg (by norm_num [blockEncodeConst, sandwichConst])
    hbudget) (norm_nonneg x)
  have hbound (i) : ‖z i‖ ≤ c := hL i x
  have hm (i) {a b : SA E} (hab : (a : Op E) ≤ b) : (C i a : Op E) ≤ C i b := by
    have hh := compress_pos h.data (p.D (part i 1)) (b - a) (sub_nonneg.mpr hab)
    change 0 ≤ (C i (b - a) : Op E) at hh
    rw [map_sub] at hh
    exact sub_nonneg.mp hh
  have hhi (i) : (C i (z i) : Op E) ≤ c • (C i 1 : Op E) := by
    change (C i (z i) : Op E) ≤ (c • C i 1 : SA E)
    rw [← map_smul]
    apply hm
    exact ((z i).property.le_algebraMap_norm_self.trans (by
      rw [Algebra.algebraMap_eq_smul_one]
      exact smul_le_smul_of_nonneg_right (hbound i) zero_le_one))
  have hlo (i) : -(c • (C i 1 : Op E)) ≤ C i (z i) := by
    change (-(c • C i 1) : SA E) ≤ C i (z i)
    rw [← map_smul, ← map_neg]
    apply hm
    refine le_trans ?_ (z i).property.neg_algebraMap_norm_le_self
    rw [Algebra.algebraMap_eq_smul_one]
    exact neg_le_neg (smul_le_smul_of_nonneg_right (hbound i) zero_le_one)
  have hw : ‖w‖ ≤ c * ‖g‖ := by
    have hi : (w : Op E) ≤ c • (g : Op E) := by
      simpa only [w, g, AddSubmonoidClass.coe_finsetSum, Finset.smul_sum] using Finset.sum_le_sum
        (s := Finset.univ) (fun i _ ↦ hhi i)
    have lo : -(c • (g : Op E)) ≤ (w : Op E) := by
      simpa only [w, g, AddSubmonoidClass.coe_finsetSum, Finset.smul_sum, Finset.sum_neg_distrib]
        using Finset.sum_le_sum (s := Finset.univ) (fun i _ ↦ hlo i)
    change ‖(w : Op E)‖ ≤ c * ‖(g : Op E)‖
    simpa only [norm_neg, max_self, norm_smul, Real.norm_of_nonneg hc] using
      IsSelfAdjoint.norm_le_max_of_le_of_le lo hi w.property
  have he : (∑ i, C i (L i x)) - ∑ i, C i (p.D (part i x)) = w := by
    simp only [w, z, map_sub, Finset.sum_sub_distrib]
  calc
    _ ≤ ‖(∑ i, C i (L i x)) - ∑ i, C i (p.D (part i x))‖ +
        ‖(∑ i, C i (p.D (part i x))) - p.D x‖ := norm_sub_le_norm_sub_add_norm_sub ..
    _ ≤ c * 4 + 680 * budget η δ * ‖x‖ := by
      rw [he]; exact add_le_add (hw.trans (mul_le_mul_of_nonneg_left (blockMass h hs p) hc))
        (hSigned x)
    _ = (4 * blockEncodeConst + 680) * budget η δ * ‖x‖ := by dsimp [c]; ring
    _ ≤ _ := mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right
      (by norm_num [sumEncodeConst, blockEncodeConst, sandwichConst]) hbudget) (norm_nonneg x)

/-- Assemble the compressed coordinate encoders with a dimension-independent bound. -/
theorem assembleEncoder (h : Small v η δ) (hs : s.albert = 0) (p : Signed v)
    (hSigned : ∀ x : JBModel s,
      ‖(∑ i, compress h.data (p.D (part i 1)) (p.D (part i x))) - p.D x‖ ≤
        680 * budget η δ * ‖x‖) :
    ∃ D : JBModel s →ₗ[ℝ] SA E, EncPos D ∧ Close (sumEncodeConst * budget η δ) D p.D := by
  classical
  choose L hp hL using blockEncoder h hs p
  let D := ∑ i, (compress h.data (p.D (part i 1))).comp (L i)
  have he (x : JBModel s) : D x = ∑ i, compress h.data (p.D (part i 1)) (L i x) := by
    simp [D, LinearMap.sum_apply]
  refine ⟨D, fun x ↦ ?_, fun x ↦ ?_⟩
  · rw [he]
    change 0 ≤ ((∑ i, compress h.data (p.D (part i 1)) (L i (x * x)) : SA E) : Op E)
    rw [AddSubmonoidClass.coe_finsetSum]
    exact Finset.sum_nonneg fun i _ ↦ compress_pos h.data _ _ (hp i x)
  · simp only [he]
    exact sandwichSumBound h hs p hSigned L hL x

end AlmostIdempotent.Factorization
