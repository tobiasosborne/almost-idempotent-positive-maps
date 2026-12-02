/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.AlbertTransfer.Weighted

/-!
# Weighted right multiplication by a range contraction

## Implementation notes

For a Hermitian contraction z put c = √(1+z²) and d = c⁻¹. Center the spectral resolution
of dbd at Φ(b), with weights Φ(c pᵢ c). Their sum is 1+Φ(z²). This unnormalized form of
Kadison avoids a second functional calculus in the target.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
local notation "B" => Op E
variable {Φ : Op E →ₗ[ℂ] Op E} {η : ℝ}

/-- The centered second moment is positive for a positive map of arbitrary mass. -/
private theorem centered_variance (Ψ : B →ₗ[ℂ] B) (hp : IsPositiveMap Ψ)
    {a t : B} (ha : IsSelfAdjoint a) (ht : IsSelfAdjoint t) :
    0 ≤ Ψ (a*a) - t * Ψ a - (Ψ a * t - t * Ψ 1 * t) := by
  let hs := ContinuousLinearMap.isSelfAdjoint_iff_isSymmetric.mp ha
  let v := hs.eigenvectorBasis rfl
  let r := hs.eigenvalues rfl
  let p (i : Fin (Module.finrank ℂ E)) := InnerProductSpace.rankOne ℂ (v i) (v i)
  have hmass : ∑ i, p i = 1 := v.sum_rankOne_eq_id
  have hap (i : Fin (Module.finrank ℂ E)) : a * p i = r i • p i := by
    have hev : a (v i) = (r i : ℂ) • v i := hs.apply_eigenvectorBasis rfl i
    ext x
    simp only [p, mul_apply_eq_comp, InnerProductSpace.rankOne_apply, map_smul,
      hev, smul_apply, ← Complex.coe_smul (r i)]
    exact smul_comm _ _ _
  have hfirst : ∑ i, r i • p i = a := by simp_rw [← hap, ← Finset.mul_sum, hmass, mul_one]
  have hsecond : ∑ i, (r i)^2 • p i = a*a := by
    calc
      _ = ∑ i, a * (r i • p i) := by simp only [Algebra.mul_smul_comm, hap, smul_smul, sq]
      _ = _ := by rw [← Finset.mul_sum, hfirst]
  let q := fun i ↦ Ψ (p i)
  have h₀ : ∑ i, q i = Ψ 1 := by rw [← hmass, map_sum]
  have h₁ : ∑ i, r i • q i = Ψ a := by rw [← hfirst, map_sum]; simp [q, Ψ.map_smul_of_tower]
  have h₂ : ∑ i, (r i)^2 • q i = Ψ (a*a) := by
    rw [← hsecond, map_sum]; simp [q, Ψ.map_smul_of_tower]
  have centered i : IsSelfAdjoint (r i • (1 : B) - t) := by
    simp [IsSelfAdjoint, star_smul, ht.star_eq]
  have expand i : (r i • 1 - t) * q i * (r i • 1 - t) =
      (r i)^2 • q i - t * (r i • q i) - ((r i • q i) * t - t * q i * t) := by
    simp only [sub_mul, mul_sub, Algebra.smul_mul_assoc, Algebra.mul_smul_comm, one_mul, mul_one,
      smul_sub, smul_smul, sq]
  have hd := Finset.sum_nonneg (s := Finset.univ) (fun i _ ↦ (centered i).conjugate_nonneg
    (hp (p i) (ContinuousLinearMap.nonneg_iff_isPositive.mpr
      (InnerProductSpace.isPositive_rankOne_self _))))
  change 0 ≤ ∑ i, (r i • 1 - t) * q i * (r i • 1 - t) at hd
  simpa only [expand, Finset.sum_sub_distrib, ← Finset.sum_mul, ← Finset.mul_sum, h₀,h₁,h₂]
    using hd

/-- Scalar inequalities on the spectrum produce the two changes of weight. -/
private theorem weights [Nontrivial E] {z : B} (hz : IsSelfAdjoint z) (hz₁ : ‖z‖ ≤ 1) :
    ∃ c d : B, IsSelfAdjoint c ∧ IsSelfAdjoint d ∧ c*d = 1 ∧ d*c = 1 ∧
      c*c = 1 + z^2 ∧ (1/2 : ℝ) • z^2 ≤ 1 - d*d := by
  let f (x : ℝ) := Real.sqrt (1 + x^2)
  let g (x : ℝ) := (f x)⁻¹
  have hf : Continuous f := by fun_prop
  have hpos (x : ℝ) : 0 < f x := Real.sqrt_pos.mpr (by positivity)
  have hg : Continuous g := hf.inv₀ (fun x ↦ (hpos x).ne')
  let c := cfc f z
  let d := cfc g z
  refine ⟨c,d,cfc_predicate _ _,cfc_predicate _ _, ?_, ?_, ?_, ?_⟩
  · rw [show c*d = cfc (fun x ↦ f x * g x) z from
      (cfc_mul f g z hf.continuousOn hg.continuousOn).symm,
      ← cfc_const_one ℝ z]
    exact cfc_congr fun x _ ↦ mul_inv_cancel₀ (hpos x).ne'
  · rw [show d*c = cfc (fun x ↦ g x * f x) z from
      (cfc_mul g f z hg.continuousOn hf.continuousOn).symm,
      ← cfc_const_one ℝ z]
    exact cfc_congr fun x _ ↦ inv_mul_cancel₀ (hpos x).ne'
  · rw [show c*c = cfc (fun x ↦ f x * f x) z from
      (cfc_mul f f z hf.continuousOn hf.continuousOn).symm,
      ← cfc_const_one ℝ z, ← cfc_pow_id (R := ℝ) z,
      ← cfc_add (a := z) (fun _ : ℝ ↦ 1) (fun x ↦ x^2)]
    exact cfc_congr fun x _ ↦ Real.mul_self_sqrt (by positivity)
  · rw [show d*d = cfc (fun x ↦ g x * g x) z from
      (cfc_mul g g z hg.continuousOn hg.continuousOn).symm,
      ← cfc_const_one ℝ z, ← cfc_pow_id (R := ℝ) z, ← cfc_const_mul (1/2 : ℝ) (fun x ↦ x^2) z,
      ← cfc_sub (fun _ : ℝ ↦ 1) (fun x ↦ g x * g x) z continuousOn_const
        (hg.mul hg).continuousOn]
    apply (cfc_le_iff _ _ z (by fun_prop) (continuousOn_const.sub (hg.mul hg).continuousOn)).mpr
    intro x hx
    have hab := abs_le.mp (show |x| ≤ 1 from (spectrum.norm_le_norm_of_mem hx).trans hz₁)
    have hsq : x^2 ≤ 1 := by nlinarith [mul_nonneg (by linarith : 0 ≤ 1-x) (by linarith : 0 ≤ 1+x)]
    change 1/2 * x^2 ≤ 1 - (f x)⁻¹ * (f x)⁻¹
    rw [← mul_inv, show f x * f x = 1+x^2 from Real.mul_self_sqrt (by positivity)]
    field_simp [show 0 < 1+x^2 by positivity]
    nlinarith [mul_nonneg (sq_nonneg x) (sub_nonneg.mpr hsq)]

/-- The order inequality obtained by centering at Φ(b). -/
private theorem sandwich_order [Nontrivial E] (h : N1.Hypotheses Φ η) (r : rangeAlgebra Φ)
    {z : B} (hz : IsSelfAdjoint z) (hz₁ : ‖z‖ ≤ 1) :
    (1/2 : ℝ) • Φ ((r : B) * z^2 * r) ≤ N1.kadisonDifference r + Φ r * Φ (z^2) * Φ r := by
  let b : B := r
  have hb : IsSelfAdjoint b := N1.range_sa r
  obtain ⟨c,d,hc,hd,hcd,hdc,hcc,hle⟩ := weights hz hz₁
  let Ψ := Φ.comp (((LinearMap.mul ℂ B).flip c).comp (LinearMap.mul ℂ B c))
  have hp : IsPositiveMap Ψ := fun x hx ↦ h.positive _ (hc.conjugate_nonneg hx)
  let a := d*b*d
  have ha : IsSelfAdjoint a := by
    simp [a, IsSelfAdjoint, star_mul, hb.star_eq, hd.star_eq, mul_assoc]
  have hcanc (x : B) : c*(d*x*d)*c = x := by
    calc
      _ = (c*d)*x*(d*c) := by simp only [mul_assoc]
      _ = x := by rw [hcd, hdc, one_mul, mul_one]
  have ha₂ : a*a = d*(b*(d*d)*b)*d := by simp only [a,mul_assoc]
  have hv := centered_variance Ψ hp ha (h.positive.isSelfAdjoint_map hb)
  change 0 ≤ Φ (c*(a*a)*c) - Φ b * Φ (c*a*c) - (Φ (c*a*c) * Φ b -
    Φ b * Φ (c*1*c) * Φ b) at hv
  rw [ha₂, hcanc, show c*a*c = b from hcanc b, mul_one, hcc, map_add, h.unital,
    mul_add, add_mul, mul_one] at hv
  have ho := h.positive.monotone (hb.conjugate_le_conjugate hle)
  simp only [mul_smul_comm, smul_mul_assoc, Φ.map_smul_of_tower, mul_sub, mul_one, sub_mul,
    map_sub] at ho
  change _ ≤ Φ (b*b) - Φ b * Φ b + _
  change (1/2 : ℝ) • Φ (b*z^2*b) ≤ Φ (b*b) - Φ (b*(d*d)*b) at ho
  calc
    _ ≤ Φ (b*b) - Φ (b*(d*d)*b) := ho
    _ = _ + 0 := (add_zero _).symm
    _ ≤ _ := add_le_add_right hv (Φ (b*b) - Φ (b*(d*d)*b))
    _ = Φ (b*b) - Φ b * Φ b + Φ b * Φ (z^2) * Φ b := by abel

/-- The weighted right product of two contractions. -/
private theorem weighted_right [Nontrivial E] (h : N1.Hypotheses Φ η) (r : rangeAlgebra Φ)
    (hr : ‖r‖ ≤ 1) {z : B} (hz : IsSelfAdjoint z) (hz₁ : ‖z‖ ≤ 1) :
    weighted Φ (z*(r : B)) ≤ 3 * weighted Φ z + 20 * Real.sqrt η := by
  let b : B := r
  let S := b*z^2*b
  have hs : 0 ≤ S := (N1.range_sa r).conjugate_nonneg hz.sq_nonneg
  have ho := h.positive.monotone (sandwich_order h r hz hz₁)
  rw [Φ.map_smul_of_tower, map_add] at ho
  have hn := CStarAlgebra.norm_le_norm_of_le_of_nonneg ho
    (smul_nonneg (by norm_num) (h.positive _ (h.positive _ hs)))
  rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (by norm_num : (0 : ℝ) ≤ 1/2)] at hn
  have ht := hn.trans (norm_add_le _ _)
  have hb : ‖Φ r‖ ≤ 1 := (N1.norm_map_le h.positive h.unital _).trans hr
  have hm : ‖Φ (Φ r * Φ (z^2) * Φ r)‖ ≤ ‖Φ (z^2)‖ := calc
    _ ≤ _ := N1.norm_map_le h.positive h.unital _
    _ ≤ (‖Φ r‖ * ‖Φ (z^2)‖) * ‖Φ r‖ := (norm_mul_le _ _).trans (by gcongr; exact norm_mul_le _ _)
    _ ≤ 1 * ‖Φ (z^2)‖ * 1 := by gcongr
    _ = _ := by ring
  have hSn : ‖S‖ ≤ 1 := calc
    _ ≤ (‖b‖ * ‖z^2‖) * ‖b‖ := (norm_mul_le _ _).trans (by gcongr; exact norm_mul_le _ _)
    _ ≤ (1 * (1:ℝ)^2) * 1 := by
      rw [sq z, hz.norm_mul_self]
      gcongr <;> exact hr
    _ = _ := by norm_num
  have hdef := (h.defect S).trans (mul_le_of_le_one_right h.nonneg hSn)
  have hvar := N1.kadisonDifference_image_le h r hr
  change _ ≤ 9 * η at hvar
  have hSS : ‖Φ S‖ ≤ 19*η + 2*‖Φ (z^2)‖ := by
    change 1/2 * ‖Φ (Φ S)‖ ≤ _ at ht
    rw [norm_sub_rev] at hdef
    linarith [norm_sub_norm_le (Φ S) (Φ (Φ S))]
  have hsqrt : (weighted Φ z)^2 = ‖Φ (z^2)‖ := by
    simp only [weighted, hz.star_eq, ← sq, Real.sq_sqrt (norm_nonneg _)]
  have heq : star (z*b) * (z*b) = S := by
    simp only [S,star_mul, hz.star_eq, (show IsSelfAdjoint b from N1.range_sa r).star_eq,
      sq,mul_assoc]
  change Real.sqrt ‖Φ (star (z*b) * (z*b))‖ ≤ _
  rw [heq]
  apply Real.sqrt_le_iff.mpr
  have hw : 0 ≤ weighted Φ z := Real.sqrt_nonneg _
  have hη := h.nonneg
  refine ⟨by positivity, ?_⟩
  nlinarith [Real.sq_sqrt hη, mul_nonneg hw (Real.sqrt_nonneg η)]

/-- Weighted Jordan multiplication for an arbitrary Hermitian input. -/
theorem weighted_jordan_range [Nontrivial E] (h : N1.Hypotheses Φ η) (b z : SA E)
    (hb : (b : B) ∈ rangeAlgebra Φ) (hb₁ : ‖b‖ ≤ 1) :
    weighted Φ (jordanMul b z : B) ≤ 2 * weighted Φ (z : B) + 10 * Real.sqrt η * ‖z‖ := by
  let v := NormedSpace.normalize z
  have hv : ‖v‖ ≤ 1 := by
    by_cases hz : z = 0
    · simp [v, hz]
    · exact (NormedSpace.norm_normalize hz).le
  have hz : ‖z‖ • v = z := NormedSpace.norm_smul_normalize _
  have hr := weighted_right h (⟨b,hb⟩ : rangeAlgebra Φ) hb₁ v.property hv
  have hl := (weighted_mul_le h (b : B) v).trans (mul_le_of_le_one_left (Real.sqrt_nonneg _) hb₁)
  have hu := weighted_add h ((b : B)*v) ((v : B)*b)
  have hvz : (‖z‖ • (v : B)) = z := congrArg Subtype.val hz
  change weighted Φ ((2⁻¹ : ℝ) • ((b : B)*z + (z : B)*b)) ≤ _
  rw [← hvz]
  simp only [mul_smul_comm, smul_mul_assoc, ← smul_add, weighted_smul, abs_norm,
    abs_inv, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
  change weighted Φ ((v : B)*b) ≤ _ at hr
  have hh : 2⁻¹ * weighted Φ ((b : B)*v + (v : B)*b) ≤ 2 * weighted Φ v + 10 * Real.sqrt η := by
    linarith
  nlinarith [mul_le_mul_of_nonneg_left hh (norm_nonneg z)]

end AlmostIdempotent.Factorization
