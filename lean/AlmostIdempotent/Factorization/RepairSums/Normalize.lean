/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Commutative.Normalize
public import AlmostIdempotent.Factorization.RepairSums.Square

/-!
# Unital completion of the assembled positive maps

Fill the defect of each map at the unit using a positive scalar state. A special realization
detects positivity on the model side.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.RepairSums

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- A positive ambient-valued map can be normalized with cost controlled by its unit
error. The bound is expressed in terms of its distance from the signed encoder. -/
theorem normalizeAmbient (h : Small v η δ) (hs : s.albert = 0) (p : Signed v)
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
    simp only [LinearMap.zero_apply, sub_self, norm_zero]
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
theorem normalizeModel (h : Small v η δ) (hs : s.albert = 0) (p : Signed v)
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
      (fun X ↦ (hfn _).trans
        (h.data.positive.norm_map_le_of_isSelfAdjoint h.data.unital X.property))
      hkn

end AlmostIdempotent.Factorization.RepairSums
