/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.FunctionalCalculus.Complexification

/-!
# Real continuous functional calculus for a JB element

## Implementation notes

The Gelfand transform takes the real axis of the complexification onto the real-valued
functions, since these are the fixed points of the two involutions. The real spectrum is
therefore the range of evaluation at the generator. Density makes this evaluation injective,
and the resulting homeomorphism gives the normalized calculus (HOS 3.2.2–4).
-/

@[expose] public section

noncomputable section

open WeakDual

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [UnitalJBAlgebra A]

/-- Restrict a complex character to the real part of the associative algebra (HOS 3.2.2). -/
def characterValue (a : A) (x : closedGenerated a) : C(characterSpace ℂ (Complexified a), ℝ) :=
  ⟨fun χ => (gelfandTransform ℂ (Complexified a) (QuadraticAlgebra.C x) χ).re,
    Complex.continuous_re.comp (map_continuous _)⟩

/-- The embedded real axis is pointwise fixed by the quadratic involution. -/
private theorem star_realAxis {a : A} (x : closedGenerated a) :
    star (QuadraticAlgebra.C x : Complexified a) = QuadraticAlgebra.C x := by
  ext <;> simp

/-- A character takes real values on the fixed real axis. -/
private theorem ofReal_characterValue {a : A} (x : closedGenerated a)
    (χ : characterSpace ℂ (Complexified a)) :
    (characterValue a x χ : ℂ) = χ (QuadraticAlgebra.C x) := by
  apply Complex.conj_eq_iff_re.mp
  change star (χ (QuadraticAlgebra.C x)) = _
  rw [← map_star, star_realAxis]
  rfl

/-- Restricting complex characters to the real axis gives a real algebra homomorphism. -/
private def realTransform (a : A) :
    closedGenerated a →ₐ[ℝ] C(characterSpace ℂ (Complexified a), ℝ) where
  toFun := characterValue a
  map_zero' := by ext1 χ; change (χ (QuadraticAlgebra.C 0)).re = 0; simp
  map_one' := by ext1 χ; change (χ (QuadraticAlgebra.C 1)).re = 1; simp
  map_add' x y := by
    ext1 χ
    change characterValue a (x + y) χ = characterValue a x χ + characterValue a y χ
    apply Complex.ofReal_injective
    simp only [Complex.ofReal_add, ofReal_characterValue, QuadraticAlgebra.C_add, map_add]
  map_mul' x y := by
    ext1 χ
    change characterValue a (x * y) χ = characterValue a x χ * characterValue a y χ
    apply Complex.ofReal_injective
    simp only [Complex.ofReal_mul, ofReal_characterValue, QuadraticAlgebra.C_mul, map_mul]
  commutes' r := by
    ext1 χ
    change characterValue a (algebraMap ℝ _ r) χ = r
    apply Complex.ofReal_injective
    rw [ofReal_characterValue]
    have h : (QuadraticAlgebra.C (algebraMap ℝ _ r) : Complexified a) =
        algebraMap ℂ _ (r : ℂ) := by
      change _ = complexScalars a (r : ℂ)
      ext <;> simp [complexScalars]
    rw [h, AlgHomClass.commutes, Algebra.algebraMap_self_apply]

/-- Restriction of the complex Gelfand representation to the conjugation-fixed real form,
HOS 3.2.2. -/
theorem exists_realGelfand (a : A) :
    ∃ e : closedGenerated a ≃ₐ[ℝ] C(characterSpace ℂ (Complexified a), ℝ),
      ∀ x, e x = characterValue a x := by
  let G := gelfandStarTransform (Complexified a)
  refine ⟨AlgEquiv.ofBijective (realTransform a) ⟨?_, ?_⟩, fun _ => rfl⟩
  · intro x y heq
    apply QuadraticAlgebra.C_injective (a := (-1 : closedGenerated a)) (b := 0)
    apply G.injective
    ext1 χ
    change χ (QuadraticAlgebra.C x) = χ (QuadraticAlgebra.C y)
    rw [← ofReal_characterValue, ← ofReal_characterValue]
    exact congrArg Complex.ofReal (DFunLike.congr_fun heq χ)
  · intro f
    let F : C(characterSpace ℂ (Complexified a), ℂ) :=
      ⟨fun χ => (f χ : ℂ), Complex.continuous_ofReal.comp f.continuous⟩
    obtain ⟨z, hz⟩ := G.surjective F
    have hs : star z = z := by
      apply G.injective
      change G (star z) = G z
      rw [map_star G, show G z = F from hz]
      ext1 χ
      exact Complex.conj_ofReal _
    have hi : -z.im = z.im := congrArg QuadraticAlgebra.im hs
    have him : z.im = 0 := calc
      z.im = (1 / 2 : ℝ) • (z.im - -z.im) := by module
      _ = 0 := by rw [hi, sub_self, smul_zero]
    have hc : QuadraticAlgebra.C z.re = z := QuadraticAlgebra.ext rfl him.symm
    refine ⟨z.re, ?_⟩
    ext1 χ
    change characterValue a z.re χ = f χ
    apply Complex.ofReal_injective
    rw [ofReal_characterValue, hc]
    exact DFunLike.congr_fun hz χ

/-- The restricted Gelfand transform preserves the norm, HOS 3.2.2. -/
theorem norm_characterValue (a : A) (x : closedGenerated a) : ‖characterValue a x‖ = ‖x‖ := by
  calc
    ‖characterValue a x‖ = ‖gelfandTransform ℂ (Complexified a) (QuadraticAlgebra.C x)‖ := by
      simp only [ContinuousMap.norm_eq_iSup_norm]
      apply iSup_congr
      intro χ
      change ‖characterValue a x χ‖ = ‖χ (QuadraticAlgebra.C x)‖
      rw [← ofReal_characterValue, Complex.norm_real]
    _ = ‖(QuadraticAlgebra.C x : Complexified a)‖ :=
      (gelfandTransform_isometry _).norm_map_of_map_zero (map_zero _) _
    _ = ‖x‖ := by
      change complexNorm (QuadraticAlgebra.C x : Complexified a) = _
      simp [complexNorm, show ‖x * x‖ = ‖x‖ ^ 2 from IsJBNorm.norm_sq (x : A)]

/-- Character values on the generator give its intrinsic spectrum, HOS 3.2.3–4. -/
theorem range_characterValue (a : A) :
    Set.range (characterValue a (closedGenerator a)) = jordanSpectrum a := by
  obtain ⟨e, he⟩ := exists_realGelfand a
  rw [← he, ← ContinuousMap.spectrum_eq_range]
  exact AlgEquiv.spectrum_eq e _

/-- Continuous real homomorphisms out of the closed subalgebra are determined by the generator. -/
private theorem eq_on_closedGenerated (a : A) (f g : closedGenerated a →ₐ[ℝ] ℝ)
    (hf : Continuous f) (hg : Continuous g) (hgen : f (closedGenerator a) = g (closedGenerator a)) :
    ∀ x, f x = g x := by
  have hd : DenseRange (Set.inclusion (s := (generated a : Set A))
      (t := (closedGenerated a : Set A)) (generated_le_closed a)) :=
    (denseRange_inclusion_iff _).2 (fun _ hx => hx)
  intro y
  refine hd.induction_on (p := fun b => f b = g b) y (isClosed_eq hf hg) ?_
  rintro ⟨x, hx⟩
  change x ∈ NonUnitalAlgebra.adjoin ℝ {1, a} at hx
  induction hx using NonUnitalAlgebra.adjoin_induction with
  | mem x hx =>
    rcases Set.mem_insert_iff.mp hx with rfl | ha
    · exact (map_one f).trans (map_one g).symm
    · obtain rfl := Set.mem_singleton_iff.mp ha
      exact hgen
  | zero => exact (map_zero f).trans (map_zero g).symm
  | add x y hx hy ih jh =>
    change f (⟨x, generated_le_closed a hx⟩ + ⟨y, generated_le_closed a hy⟩) =
      g (⟨x, generated_le_closed a hx⟩ + ⟨y, generated_le_closed a hy⟩)
    rw [map_add, map_add, ih, jh]
  | mul x y hx hy ih jh =>
    change f (⟨x, generated_le_closed a hx⟩ * ⟨y, generated_le_closed a hy⟩) =
      g (⟨x, generated_le_closed a hx⟩ * ⟨y, generated_le_closed a hy⟩)
    rw [map_mul, map_mul, ih, jh]
  | smul r x hx ih =>
    change f (r • ⟨x, generated_le_closed a hx⟩) = g (r • ⟨x, generated_le_closed a hx⟩)
    rw [map_smul, map_smul, ih]

/-- Density of polynomials makes the generator separate characters, HOS 3.2.4. -/
theorem injective_characterValue (a : A) :
    Function.Injective (characterValue a (closedGenerator a)) := by
  intro χ ψ hgen
  obtain ⟨e, he⟩ := exists_realGelfand a
  let f := (ContinuousMap.evalAlgHom ℝ ℝ χ).comp e.toAlgHom
  let g := (ContinuousMap.evalAlgHom ℝ ℝ ψ).comp e.toAlgHom
  have hcont : Continuous e :=
    (AddMonoidHomClass.isometry_of_norm e fun x =>
      (congrArg norm (he x)).trans (norm_characterValue a x)).continuous
  have hequal := eq_on_closedGenerated a f g ((continuous_eval_const χ).comp hcont)
    ((continuous_eval_const ψ).comp hcont) (by change e _ χ = e _ ψ; rwa [he])
  have hC (x : closedGenerated a) : χ (QuadraticAlgebra.C x) = ψ (QuadraticAlgebra.C x) := by
    rw [← ofReal_characterValue, ← ofReal_characterValue, ← he]
    exact congrArg Complex.ofReal (hequal x)
  apply Subtype.ext
  apply ContinuousLinearMap.ext
  intro z
  have hsplit : z = QuadraticAlgebra.C z.re + algebraMap ℂ (Complexified a) Complex.I *
      QuadraticAlgebra.C z.im := by
    change z = _ + complexScalars a Complex.I * _
    ext <;> simp [complexScalars]
  change χ z = ψ z
  rw [hsplit, map_add, map_add, map_mul, map_mul, AlgHomClass.commutes,
    AlgHomClass.commutes, hC, hC]

/-- The real spectrum is compact, including the empty spectrum of the zero algebra, HOS 3.2.4. -/
theorem isCompact_jordanSpectrum (a : A) : IsCompact (jordanSpectrum a) := by
  rw [← range_characterValue]
  exact isCompact_range (map_continuous _)

/-- The compact spectrum used for the sup norm on continuous functions, HOS 3.2.4. -/
instance (a : A) : CompactSpace (jordanSpectrum a) :=
  isCompact_iff_compactSpace.mp (isCompact_jordanSpectrum a)

/-- Real functional calculus with both its isometry and coordinate normalization, HOS 3.2.4. -/
theorem exists_continuousCalculus (a : A) :
    ∃ e : C(jordanSpectrum a, ℝ) ≃ₐ[ℝ] closedGenerated a,
      (∀ f, ‖e f‖ = ‖f‖) ∧ e ⟨Subtype.val, continuous_subtype_val⟩ = closedGenerator a := by
  let v := characterValue a (closedGenerator a)
  have hr : Set.range v = jordanSpectrum a := range_characterValue a
  let k (χ : characterSpace ℂ (Complexified a)) : jordanSpectrum a :=
    ⟨v χ, hr ▸ Set.mem_range_self χ⟩
  have hk : Continuous k := v.continuous.subtype_mk _
  have hb : Function.Bijective k := by
    refine ⟨fun _ _ h => injective_characterValue a (congrArg Subtype.val h), ?_⟩
    rintro ⟨t, ht⟩
    obtain ⟨χ, hχ⟩ := hr.symm ▸ ht
    exact ⟨χ, Subtype.ext hχ⟩
  let h := (Equiv.ofBijective k hb).toHomeomorphOfContinuousClosed hk hk.isClosedMap
  let p := (h.compStarAlgEquiv' ℝ ℝ).toAlgEquiv
  obtain ⟨e, he⟩ := exists_realGelfand a
  refine ⟨p.trans e.symm, ?_, ?_⟩
  · intro f
    change ‖e.symm (p f)‖ = ‖f‖
    rw [← norm_characterValue a, ← he, e.apply_symm_apply]
    simp only [ContinuousMap.norm_eq_iSup_norm]
    exact h.surjective.iSup_comp (fun t => ‖f t‖)
  · apply e.injective
    change e (e.symm _) = _
    rw [e.apply_symm_apply, he]
    rfl

/-- The unital multiplicative real calculus for C(a), HOS 3.2.4. -/
def continuousCalculus (a : A) : C(jordanSpectrum a, ℝ) ≃ₐ[ℝ] closedGenerated a :=
  (exists_continuousCalculus a).choose

/-- Supremum norm identity for functional calculus, HOS 3.2.4. -/
theorem norm_continuousCalculus (a : A) (f : C(jordanSpectrum a, ℝ)) :
    ‖continuousCalculus a f‖ = ‖f‖ := (exists_continuousCalculus a).choose_spec.1 f

/-- Applying the coordinate function recovers the element, HOS 3.2.4. -/
theorem continuousCalculus_coord (a : A) :
    continuousCalculus a ⟨Subtype.val, continuous_subtype_val⟩ = closedGenerator a :=
  (exists_continuousCalculus a).choose_spec.2

end AlmostIdempotent.RealJordanAlgebra
