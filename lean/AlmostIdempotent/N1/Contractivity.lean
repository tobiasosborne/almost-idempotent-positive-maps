/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Ambient.PositiveMap
public import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Unitary
public import Mathlib.Analysis.CStarAlgebra.Unitary.Span
public import Mathlib.Analysis.Normed.Module.Normalize
public import Mathlib.Analysis.SpecialFunctions.ContinuousFunctionalCalculus.Abs
public import Mathlib.LinearAlgebra.Eigenspace.Minpoly

/-!
# Full-space contractivity for positive unital maps

## Implementation notes

The images of the spectral projections of a unitary are positive weights summing to one.
Centering the spectral values at their operator-valued mean bounds the norm of the image.
For a contraction, extend the polar isometry to a unitary and write the absolute value as
the real part of a unitary.
-/

@[expose] public section

namespace AlmostIdempotent.N1

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

variable {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)}

/-- A mean of unit scalars with positive operator weights summing to one is contractive. -/
private theorem norm_weighted_mean_le_one {ι : Type*} [Fintype ι] (z : ι → ℂ) (q : ι → B)
    (hz : ∀ i, star (z i) * z i = 1) (hq : ∀ i, 0 ≤ q i) (hmass : ∑ i, q i = 1)
    (b : B) (hmean : ∑ i, z i • q i = b) : ‖b‖ ≤ 1 := by
  have hstar : ∑ i, star (z i) • q i = star b := by
    simpa only [star_sum, star_smul, fun i ↦ (hq i).isSelfAdjoint.star_eq] using congrArg star hmean
  have expand (i : ι) :
      star (z i • 1 - b) * q i * (z i • 1 - b) =
        q i - star b * (z i • q i) - ((star (z i) • q i) * b - star b * q i * b) := by
    simp only [star_sub, star_smul, star_one, sub_mul, mul_sub, Algebra.smul_mul_assoc,
      Algebra.mul_smul_comm, one_mul, mul_one, smul_sub, smul_smul, mul_comm (z i), hz, one_smul]
  have h := Finset.sum_nonneg (s := Finset.univ)
    (fun i _ ↦ star_left_conjugate_nonneg (hq i) (z i • 1 - b))
  simp only [expand, Finset.sum_sub_distrib, ← Finset.sum_mul, ← Finset.mul_sum, hmass, hmean,
    hstar, mul_one, sub_self, sub_zero, sub_nonneg] at h
  have hn := (CStarAlgebra.norm_le_one_iff_of_nonneg (star b * b) (star_mul_self_nonneg b)).2 h
  rwa [CStarRing.norm_star_mul_self, ← sq, sq_le_one_iff₀ (norm_nonneg _)] at hn

/-- A positive unital map sends unitaries to contractions (n1-spectral ⟨1⟩2). -/
theorem unitary_image_le (hp : IsPositiveMap Φ) (hu : Φ 1 = 1) (u : unitary B) :
    ‖Φ u‖ ≤ 1 := by
  classical
  let S := spectrum ℂ (u : B)
  have hfin : S.Finite := by
    rw [show S = spectrum ℂ (u : B).toLinearMap from ContinuousLinearMap.spectrum_eq]
    exact Module.End.finite_spectrum _
  let := hfin.fintype
  let d (i : S) : C(S, ℂ) := ⟨fun j ↦ if i = j then 1 else 0, continuous_of_discreteTopology⟩
  let f := cfcHom (R := ℂ) (isStarNormal_of_mem_unitary u.2)
  let q (i : S) := Φ (f (d i))
  have hpos (i : S) : 0 ≤ q i := by
    apply hp
    have hd : star (d i) * d i = d i := by
      ext j : 1
      change star (if i = j then (1 : ℂ) else 0) * _ = _
      by_cases h : i = j <;> simp [d, h]
    rw [← hd, map_mul, map_star]
    exact star_mul_self_nonneg _
  have hone : ∑ i, d i = 1 := by
    ext j : 1
    simp [ContinuousMap.sum_apply, d]
  have hid : ∑ i : S, (i : ℂ) • d i = (ContinuousMap.id ℂ).restrict S := by
    ext j : 1
    simp [ContinuousMap.sum_apply, d]
  have hmass : ∑ i, q i = 1 := by
    change ∑ i, Φ (f (d i)) = 1
    rw [← map_sum, ← map_sum, hone, map_one, hu]
  have hmean : ∑ i : S, (i : ℂ) • q i = Φ u := by
    simp only [q, ← map_smul, ← map_sum, hid, f, S, cfcHom_id]
  exact norm_weighted_mean_le_one _ q
    (fun i ↦ (spectrum_subset_unitary_of_mem_unitary u.2 i.2).1) hpos hmass _ hmean

/-- Extend the isometry from the range of the absolute value to obtain a unitary polar factor. -/
private theorem exists_unitary_mul_abs (x : B) : ∃ w : unitary B, x = (w : B) * CFC.abs x := by
  let s := CFC.abs x
  have hgram : star s * s = star x * x := by
    rw [(CFC.abs_nonneg x).isSelfAdjoint.star_eq, CFC.abs_mul_abs]
  have hn (v : E) : ‖x v‖ = ‖s v‖ := by
    rw [norm_eq_sqrt_re_inner (𝕜 := ℂ) (x v), norm_eq_sqrt_re_inner (𝕜 := ℂ) (s v),
      ← x.adjoint_inner_right, ← s.adjoint_inner_right]
    exact congrArg (fun T : B ↦ Real.sqrt (inner ℂ v (T v)).re) hgram.symm
  let r := s.toLinearMap.rangeRestrict
  obtain ⟨g, hg⟩ := r.exists_rightInverse_of_surjective s.toLinearMap.range_rangeRestrict
  have hr (v : s.toLinearMap.range) : s (g v) = v :=
    congrArg Subtype.val (LinearMap.congr_fun hg v)
  let l : s.toLinearMap.range →ₗᵢ[ℂ] E :=
    { x.toLinearMap.comp g with norm_map' := fun v ↦ (hn (g v)).trans (congrArg norm (hr v)) }
  let e := LinearIsometryEquiv.ofSurjective l.extend
    (LinearMap.surjective_of_injective l.extend.injective)
  refine ⟨Unitary.linearIsometryEquiv.symm e, ?_⟩
  ext v : 1
  change x v = l.extend (r v : E)
  rw [l.extend_apply]
  change x v = x (g (r v))
  apply sub_eq_zero.mp
  rw [← map_sub, ← norm_eq_zero, hn, map_sub, hr]
  simp [r]

/-- Two-unitary representation of a contraction (n1-spectral ⟨1⟩2). -/
theorem contraction_unitary_average (x : B) (hx : ‖x‖ ≤ 1) :
    ∃ u v : unitary B, x = (2⁻¹ : ℝ) • ((u : B) + (v : B)) := by
  obtain ⟨w, hw⟩ := exists_unitary_mul_abs x
  let a : selfAdjoint B := ⟨CFC.abs x, (CFC.abs_nonneg x).isSelfAdjoint⟩
  have ha : ‖a‖ ≤ 1 := CFC.norm_abs.trans_le hx
  let u := selfAdjoint.unitarySelfAddISMul a ha
  have havg : (a : B) = (2⁻¹ : ℝ) • ((u : B) + star (u : B)) := by
    rw [← realPart_apply_coe]
    exact congrArg Subtype.val (selfAdjoint.realPart_unitarySelfAddISMul a ha).symm
  refine ⟨w * u, w * star u, hw.trans ?_⟩
  change (w : B) * (a : B) = _
  rw [havg, Algebra.mul_smul_comm, mul_add]
  rfl

/-- Full-space contractivity of a positive unital map (n1-spectral ⟨1⟩2). -/
theorem norm_map_le (hpos : IsPositiveMap Φ) (hunit : Φ 1 = 1) (X : B) :
    ‖Φ X‖ ≤ ‖X‖ := by
  obtain rfl | hX := eq_or_ne X 0
  · simp
  obtain ⟨u, v, huv⟩ := contraction_unitary_average (NormedSpace.normalize X)
    (NormedSpace.norm_normalize hX).le
  have hn : ‖Φ (NormedSpace.normalize X)‖ ≤ 1 := by
    rw [huv, Φ.map_smul_of_tower, map_add, norm_smul]
    norm_num
    linarith [norm_add_le (Φ u) (Φ v), unitary_image_le hpos hunit u, unitary_image_le hpos hunit v]
  calc
    ‖Φ X‖ = ‖Φ (‖X‖ • NormedSpace.normalize X)‖ := by rw [NormedSpace.norm_smul_normalize]
    _ = ‖X‖ * ‖Φ (NormedSpace.normalize X)‖ := by rw [Φ.map_smul_of_tower, norm_smul, norm_norm]
    _ ≤ ‖X‖ := mul_le_of_le_one_right (norm_nonneg _) hn

end AlmostIdempotent.N1
