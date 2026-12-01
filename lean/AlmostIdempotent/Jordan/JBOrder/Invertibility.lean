/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.JBOrder.Calculus

/-!
# Invertibility and the square cone

## Implementation notes

The fundamental formula gives a bounded inverse for the quadratic operator. The functions
`s ↦ 1 / (1 + k * s²)` detect a spectral zero when testing the resulting lower bound.
Scalar-centered balls give the perturbation estimate directly from the inverse coordinate.
-/

@[expose] public section

noncomputable section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [UnitalJBAlgebra A]

/-- Invertibility in the associative algebra C(a), HOS 3.2.9. -/
def JordanInvertible (a : A) : Prop := IsUnit (closedGenerator a)

/-- The inverse, viewed in the original Jordan algebra, HOS 3.2.9. -/
def jordanInverse (a : A) (ha : JordanInvertible a) : A :=
  ((↑(ha.unit⁻¹) : closedGenerated a) : A)

/-- On an associative generated algebra the quadratic operator is multiplication by a square. -/
theorem quadraticRep_closed (a : A) (u v : closedGenerated a) :
    quadraticRep (u : A) (v : A) = ((u * u * v : closedGenerated a) : A) := by
  change (2 : ℕ) • ((u * (u * v) : closedGenerated a) : A) -
    ((u * u * v : closedGenerated a) : A) = _
  rw [← mul_assoc, two_smul]
  abel

/-- The quadratic operator of the unit is the identity. -/
@[simp] theorem quadraticRep_one : quadraticRep (1 : A) = 1 := by
  ext x
  change (2 : ℕ) • (1 * (1 * x)) - (1 * 1) * x = x
  simp [two_smul]

/-- Applying the quadratic operator to the unit gives the square. -/
@[simp] theorem quadraticRep_apply_one (a : A) : quadraticRep a 1 = a * a := by
  change (2 : ℕ) • (a * (a * 1)) - (a * a) * 1 = _
  simp [two_smul]

/-- A Jordan inverse implements the inverse quadratic operator, HOS 3.2.10. -/
theorem quadraticRep_inverse (a : A) (ha : JordanInvertible a) :
    quadraticRep (jordanInverse a ha) * quadraticRep a = 1 ∧
      quadraticRep a * quadraticRep (jordanInverse a ha) = 1 := by
  let u := ha.unit
  let c : closedGenerated a := ↑u⁻¹
  have e : (↑u : closedGenerated a) = closedGenerator a := ha.unit_spec
  have h₁ : quadraticRep a (↑(c * c) : A) = 1 := by
    change quadraticRep ((closedGenerator a : closedGenerated a) : A) _ = _
    rw [quadraticRep_closed, ← e]
    exact congrArg Subtype.val (show (u : closedGenerated a) * u * (c * c) = 1 by
      rw [mul_mul_mul_comm]; simp [c])
  have h₂ : quadraticRep a (c : A) = a := by
    change quadraticRep ((closedGenerator a : closedGenerated a) : A) _ = ↑(closedGenerator a)
    rw [quadraticRep_closed, ← e]
    exact congrArg Subtype.val (by simp [mul_assoc, c] : (u : closedGenerated a) * u * c = u)
  have h₃ := fundamental_formula a (↑(c * c) : A)
  rw [h₁, quadraticRep_one] at h₃
  have hu : IsUnit (quadraticRep a) :=
    isUnit_iff_exists_and_exists.mpr
      ⟨⟨_, by simpa [mul_assoc] using h₃.symm⟩, ⟨_, h₃.symm⟩⟩
  have he := fundamental_formula a (c : A)
  rw [h₂] at he
  change quadraticRep (c : A) * quadraticRep a = 1 ∧ quadraticRep a * quadraticRep (c : A) = 1
  constructor
  · apply hu.mul_left_cancel
    simpa [mul_assoc] using he.symm
  · apply hu.mul_right_cancel
    simpa using he.symm

/-- The elementary product estimate for a quadratic compression. -/
theorem norm_quadraticRep_le (a x : A) : ‖quadraticRep a x‖ ≤ (3 * ‖a‖ ^ 2) * ‖x‖ := by
  change ‖(2 : ℕ) • (a * (a * x)) - (a * a) * x‖ ≤ _
  rw [two_smul]
  calc
    _ ≤ (‖a * (a * x)‖ + ‖a * (a * x)‖) + ‖(a * a) * x‖ :=
      (norm_sub_le _ _).trans (add_le_add_left (norm_add_le _ _) _)
    _ ≤ (‖a‖ * (‖a‖ * ‖x‖) + ‖a‖ * (‖a‖ * ‖x‖)) + ‖a * a‖ * ‖x‖ := by
      gcongr <;> first | exact IsJBNorm.norm_mul_le _ _ |
        exact (IsJBNorm.norm_mul_le _ _).trans (mul_le_mul_of_nonneg_left
          (IsJBNorm.norm_mul_le _ _) (norm_nonneg _))
    _ = _ := by rw [IsJBNorm.norm_sq]; ring

/-- Zero is absent from the spectrum exactly for a Jordan invertible element. -/
theorem jordanInvertible_iff_zero_notMem (a : A) :
    JordanInvertible a ↔ 0 ∉ jordanSpectrum a := (spectrum.zero_notMem_iff ℝ).symm

/-- A lower bound on multiplication by the squared coordinate excludes a spectral zero. -/
private theorem invertible_of_lower_bound (a : A) {M : ℝ} (hM : 0 ≤ M)
    (h : ∀ x : A, ‖x‖ ≤ M * ‖quadraticRep a x‖) : JordanInvertible a := by
  apply (jordanInvertible_iff_zero_notMem a).2
  intro hz
  let k := M + 1
  have hk : 0 < k := by dsimp [k]; linarith
  let f : C(jordanSpectrum a, ℝ) :=
    ⟨fun s => (1 + k * (s : ℝ) ^ 2)⁻¹, by
      apply Continuous.inv₀ (by fun_prop)
      intro s
      positivity⟩
  let u := spectralCoord a
  have h₁ := f.norm_coe_le_norm ⟨0, hz⟩
  have h₂ : ‖u * u * f‖ ≤ k⁻¹ := by
    refine (ContinuousMap.norm_le _ (by positivity)).2 fun s => ?_
    change |(s : ℝ) * s * (1 + k * (s : ℝ) ^ 2)⁻¹| ≤ _
    rw [abs_of_nonneg (mul_nonneg (mul_self_nonneg _) (by positivity)),
      ← div_eq_mul_inv, ← one_div k,
      div_le_div_iff₀ (by positivity) hk]
    nlinarith
  have he : quadraticRep a (jbCalc a f) = jbCalc a (u * u * f) := by
    change quadraticRep ((closedGenerator a : closedGenerated a) : A)
      (↑(continuousCalculus a f) : A) = _
    rw [quadraticRep_closed]
    change _ = ((continuousCalculus a (u * u * f)) : A)
    simp [u, spectralCoord, continuousCalculus_coord]
  have hb := h (jbCalc a f)
  rw [he, norm_jbCalc, norm_jbCalc] at hb
  have hx := hb.trans (mul_le_mul_of_nonneg_left h₂ hM)
  have hle : 1 ≤ ‖f‖ := by simpa [f] using h₁
  have := (div_lt_one hk).2 (show M < k by dsimp [k]; linarith)
  rw [div_eq_mul_inv] at this
  linarith

/-- Invertibility can be tested on the full quadratic operator, HOS 3.2.8. -/
theorem jordanInvertible_iff (a : A) : JordanInvertible a ↔ IsUnit (quadraticRep a) := by
  constructor
  · intro ha
    obtain ⟨hl, hr⟩ := quadraticRep_inverse a ha
    exact isUnit_iff_exists.mpr ⟨_, hr, hl⟩
  · intro hu
    let b := ((↑hu.unit⁻¹ : Module.End ℝ A) 1)
    have hb : quadraticRep a b = 1 := by
      exact DFunLike.congr_fun (hu.mul_val_inv) (1 : A)
    have he := fundamental_formula a b
    rw [hb, quadraticRep_one] at he
    apply invertible_of_lower_bound a (M := (3 * ‖a‖ ^ 2) * (3 * ‖b‖ ^ 2)) (by positivity)
    intro x
    have hx := DFunLike.congr_fun he x
    change x = quadraticRep a (quadraticRep b (quadraticRep a x)) at hx
    calc
      ‖x‖ = _ := congrArg norm hx
      _ ≤ _ := norm_quadraticRep_le _ _
      _ ≤ (3 * ‖a‖ ^ 2) * ((3 * ‖b‖ ^ 2) * ‖quadraticRep a x‖) :=
        mul_le_mul_of_nonneg_left (norm_quadraticRep_le b _) (by positivity)
      _ = _ := (mul_assoc ..).symm

/-- Quadratic compression by an invertible element preserves invertibility, HOS 3.2.11. -/
theorem invertible_quadraticRep {a b : A} (ha : JordanInvertible a) (hb : JordanInvertible b) :
    JordanInvertible (quadraticRep a b) := by
  rw [jordanInvertible_iff, fundamental_formula]
  exact (((jordanInvertible_iff a).mp ha).mul ((jordanInvertible_iff b).mp hb)).mul
    ((jordanInvertible_iff a).mp ha)

/-- Spectral mapping in the ambient Jordan spectrum, HOS 3.2.4 and 3.3.3. -/
theorem spectrum_continuousCalculus (a : A) (f : C(jordanSpectrum a, ℝ)) :
    jordanSpectrum (continuousCalculus a f : A) = Set.range f :=
  jordanSpectrum_jbCalc a f

/-- Being a square is equivalent to having nonnegative real spectrum, HOS 3.3.3. -/
theorem isSquare_iff_spectrum_nonneg (a : A) :
    IsSquare a ↔ ∀ t ∈ jordanSpectrum a, 0 ≤ t := by
  constructor
  · rintro ⟨b, rfl⟩ t ht
    have he : b * b = jbCalc b (spectralCoord b * spectralCoord b) := by simp
    rw [he, jordanSpectrum_jbCalc] at ht
    obtain ⟨s, rfl⟩ := ht
    exact mul_self_nonneg _
  · intro h
    rw [← jbCalc_coord a]
    exact isSquare_jbCalc fun s => h s s.property

/-- The inverse in the calculus multiplies the coordinate pointwise to one. -/
private theorem inverse_coord (a : A) (ha : JordanInvertible a) (s : jordanSpectrum a) :
    (continuousCalculus a).symm (↑ha.unit⁻¹) s * (s : ℝ) = 1 := by
  have h : (continuousCalculus a).symm (↑ha.unit⁻¹) * spectralCoord a = 1 := by
    apply (continuousCalculus a).injective
    simp only [map_mul, AlgEquiv.apply_symm_apply, map_one, spectralCoord, continuousCalculus_coord]
    exact ha.val_inv_mul
  exact DFunLike.congr_fun h s

/-- The norm of the inverse is the uniform norm of the inverse coordinate. -/
private theorem inverse_norm (a : A) (ha : JordanInvertible a) :
    ‖jordanInverse a ha‖ = ‖(continuousCalculus a).symm (↑ha.unit⁻¹)‖ := by
  rw [← norm_continuousCalculus a, AlgEquiv.apply_symm_apply]
  rfl

/-- Bounding the norm after translation by a scalar is a pointwise spectral test. -/
theorem norm_sub_unit_le_iff (a : A) (r : ℝ) {d : ℝ} (hd : 0 ≤ d) :
    ‖a - r • 1‖ ≤ d ↔ ∀ s : jordanSpectrum a, |(s : ℝ) - r| ≤ d := by
  have e : a - r • 1 = jbCalc a (spectralCoord a - r • 1) := by simp
  rw [e, norm_jbCalc, ContinuousMap.norm_le _ hd]
  simp [spectralCoord, Real.norm_eq_abs]

/-- Every spectral value lies between minus the norm and the norm. -/
theorem abs_spectralValue_le (a : A) (s : jordanSpectrum a) : |(s : ℝ)| ≤ ‖a‖ := by
  simpa [spectralCoord, Real.norm_eq_abs] using
    (spectralCoord a).norm_coe_le_norm s |>.trans_eq (norm_spectralCoord a)

/-- Distance to a scalar unit strictly below its positive coefficient excludes zero. -/
private theorem invertible_of_norm_sub_lt {a : A} {r : ℝ} (h : ‖a - r • 1‖ < r) :
    JordanInvertible a := by
  apply (jordanInvertible_iff_zero_notMem _).2
  intro hz
  have he := (norm_sub_unit_le_iff a r (norm_nonneg _)).mp le_rfl ⟨0, hz⟩
  have hr := lt_of_le_of_lt (norm_nonneg _) h
  simp [abs_of_pos hr] at he
  linarith

/-- An invertible square admits a neighborhood of invertibles whose radius depends only
on the inverse norm (HOS 3.3.4). -/
theorem invertible_of_near_square {a b : A} (ha : JordanInvertible a) (hs : IsSquare a)
    (h : 27 * ‖jordanInverse a ha‖ * ‖b - a‖ < 1) : JordanInvertible b := by
  by_cases hn : ‖jordanInverse a ha‖ = 0
  · apply (jordanInvertible_iff_zero_notMem _).2
    have hempty (s : jordanSpectrum a) : False := by
      rw [inverse_norm, norm_eq_zero] at hn
      simpa [hn] using inverse_coord a ha s
    have hzero : (1 : C(jordanSpectrum a, ℝ)) = 0 := ContinuousMap.ext fun s => (hempty s).elim
    have hu : (1 : A) = 0 := by simpa using congrArg (jbCalc a) hzero
    have hb : b = (1 : A) := by
      rw [hu]
      simpa only [hu, zero_mul] using (one_mul b).symm
    apply (jordanInvertible_iff_zero_notMem b).1
    have e : closedGenerator b = 1 := Subtype.ext hb
    change IsUnit (closedGenerator b)
    rw [e]
    exact isUnit_one
  have hi := lt_of_le_of_ne (norm_nonneg _) (Ne.symm hn)
  let d := ‖jordanInverse a ha‖⁻¹
  let r := ‖a‖ + d
  have hd : 0 < d := inv_pos.mpr hi
  have hb : ‖b - a‖ < d := by
    dsimp [d]
    rw [← one_div]
    apply (lt_div_iff₀ hi).2
    nlinarith [mul_nonneg hi.le (norm_nonneg (b - a))]
  have hbound : ‖a - r • 1‖ ≤ ‖a‖ := by
    apply (norm_sub_unit_le_iff _ _ (norm_nonneg _)).2
    intro s
    have hp := (isSquare_iff_spectrum_nonneg _).1 hs s s.property
    have he := inverse_coord a ha s
    have hm := ((continuousCalculus a).symm (↑ha.unit⁻¹)).apply_le_norm s
    rw [← inverse_norm] at hm
    have hds : d ≤ (s : ℝ) := by
      apply (inv_le_iff_one_le_mul₀ hi).2
      nlinarith [mul_le_mul_of_nonneg_right hm hp]
    have hsle := le_abs_self (s : ℝ) |>.trans (abs_spectralValue_le a s)
    rw [abs_le]
    dsimp [r]
    constructor <;> linarith
  apply invertible_of_norm_sub_lt (r := r)
  calc
    ‖b - r • 1‖ ≤ ‖b - a‖ + ‖a - r • 1‖ := norm_sub_le_norm_sub_add_norm_sub _ _ _
    _ < r := by dsimp [r]; linarith

/-- A positive scalar shift of a square is invertible, with a uniform resolvent bound
(HOS 3.3.5). -/
theorem square_shift {a : A} (ha : IsSquare a) {t : ℝ} (ht : 0 < t) :
    ∃ h : JordanInvertible (a + t • 1), ‖jordanInverse _ h‖ ≤ t⁻¹ := by
  let b := a + t • 1
  have hspec (s : jordanSpectrum b) : t ≤ (s : ℝ) := by
    have e : b = jbCalc a (spectralCoord a + t • 1) := by simp [b]
    obtain ⟨v, hs⟩ := s
    rw [e, jordanSpectrum_jbCalc] at hs
    obtain ⟨u, hu⟩ := hs
    have hp := (isSquare_iff_spectrum_nonneg _).1 ha u u.property
    change (u : ℝ) + t * 1 = _ at hu
    linarith
  have hi : JordanInvertible b := (jordanInvertible_iff_zero_notMem _).2
    (fun hz => (not_le_of_gt ht) (hspec ⟨0, hz⟩))
  refine ⟨hi, ?_⟩
  change ‖jordanInverse b hi‖ ≤ _
  rw [inverse_norm]
  apply (ContinuousMap.norm_le _ (inv_nonneg.mpr ht.le)).2
  intro s
  have hp := ht.trans_le (hspec s)
  have he := inverse_coord b hi s
  have hv := (eq_div_iff hp.ne').2 he
  rw [hv, one_div, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hp)]
  exact inv_anti₀ ht (hspec s)

end AlmostIdempotent.RealJordanAlgebra
