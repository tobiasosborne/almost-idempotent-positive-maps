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

The character space of the complexification is parametrized by the real spectrum of the
generator (HOS 3.2.2–4).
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

/-- Character values on the generator give its intrinsic spectrum, HOS 3.2.3–4. -/
theorem range_characterValue (a : A) :
    Set.range (characterValue a (closedGenerator a)) = jordanSpectrum a := by
  sorry

/-- Density of polynomials makes the generator separate characters, HOS 3.2.4. -/
theorem injective_characterValue (a : A) :
    Function.Injective (characterValue a (closedGenerator a)) := by
  sorry

/-- The real spectrum is compact, including the empty spectrum of the zero algebra, HOS 3.2.4. -/
theorem isCompact_jordanSpectrum (a : A) : IsCompact (jordanSpectrum a) := by
  rw [← range_characterValue]
  exact isCompact_range (map_continuous _)

/-- The compact spectrum used for the sup norm on continuous functions, HOS 3.2.4. -/
instance (a : A) : CompactSpace (jordanSpectrum a) :=
  isCompact_iff_compactSpace.mp (isCompact_jordanSpectrum a)

/-- Restriction of the complex Gelfand representation to the conjugation-fixed real form,
HOS 3.2.2. -/
theorem exists_realGelfand (a : A) :
    ∃ e : closedGenerated a ≃ₐ[ℝ] C(characterSpace ℂ (Complexified a), ℝ),
      ∀ x, e x = characterValue a x := by
  sorry

/-- The restricted Gelfand transform preserves the norm, HOS 3.2.2. -/
theorem norm_characterValue (a : A) (x : closedGenerated a) : ‖characterValue a x‖ = ‖x‖ := by
  sorry

/-- Real functional calculus with both its isometry and coordinate normalization, HOS 3.2.4. -/
theorem exists_continuousCalculus (a : A) :
    ∃ e : C(jordanSpectrum a, ℝ) ≃ₐ[ℝ] closedGenerated a,
      (∀ f, ‖e f‖ = ‖f‖) ∧ e ⟨Subtype.val, continuous_subtype_val⟩ = closedGenerator a := by
  sorry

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
