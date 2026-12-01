/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.FunctionalCalculus
public import AlmostIdempotent.Jordan.Quadratic

/-!
# The continuous calculus as a map into the ambient JB algebra

## Implementation notes

A real number is omitted from the range of a function on a compact space precisely when
a quadratic polynomial centered at that number satisfies a strict uniform norm bound.
This test is intrinsic to the JB norm, so it compares spectra in different generated algebras.
-/

@[expose] public section

noncomputable section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [UnitalJBAlgebra A]

/-- The coordinate on the real spectrum. -/
def spectralCoord (a : A) : C(jordanSpectrum a, ℝ) :=
  ⟨Subtype.val, continuous_subtype_val⟩

/-- Functional calculus followed by the linear inclusion in the JB algebra. -/
def jbCalc (a : A) : C(jordanSpectrum a, ℝ) →ₗ[ℝ] A :=
  (closedGenerated a).toSubmodule.subtype.comp (continuousCalculus a).toLinearMap

/-- The calculus preserves the unit. -/
@[simp] theorem jbCalc_one (a : A) : jbCalc a 1 = 1 :=
  congrArg Subtype.val (map_one (continuousCalculus a))

/-- The calculus preserves products. -/
@[simp] theorem jbCalc_mul (a : A) (f g : C(jordanSpectrum a, ℝ)) :
    jbCalc a (f * g) = jbCalc a f * jbCalc a g :=
  congrArg Subtype.val (map_mul (continuousCalculus a) f g)

/-- The calculus is isometric for the ambient norm. -/
@[simp] theorem norm_jbCalc (a : A) (f : C(jordanSpectrum a, ℝ)) :
    ‖jbCalc a f‖ = ‖f‖ := norm_continuousCalculus a f

/-- The coordinate evaluates to the generator. -/
@[simp] theorem jbCalc_coord (a : A) : jbCalc a (spectralCoord a) = a :=
  congrArg Subtype.val (continuousCalculus_coord a)

/-- The coordinate has the norm of the generator. -/
theorem norm_spectralCoord (a : A) : ‖spectralCoord a‖ = ‖a‖ := by
  rw [← norm_jbCalc a, jbCalc_coord]

/-- A quadratic test for omission of a scalar, transported by any real JB calculus. -/
private theorem notMem_range_iff (a : A) (f : C(jordanSpectrum a, ℝ)) (t : ℝ) :
    t ∉ Set.range f ↔ ∃ r : ℝ, 0 < r ∧
      ‖r • (1 : A) - (jbCalc a f - t • 1) * (jbCalc a f - t • 1)‖ < r := by
  let g := f - t • 1
  have hnorm (r : ℝ) :
      ‖r • (1 : A) - (jbCalc a f - t • 1) * (jbCalc a f - t • 1)‖ =
        ‖r • 1 - g * g‖ := by
    rw [← norm_jbCalc a]
    simp [g]
  simp_rw [hnorm]
  constructor
  · intro ht
    let r := ‖g * g‖ + 1
    have hr : 0 < r := by dsimp [r]; positivity
    refine ⟨r, hr, (ContinuousMap.norm_lt_iff _ hr).2 fun s => ?_⟩
    have hne : g s ≠ 0 := by
      change f s - t * 1 ≠ 0
      simpa using sub_ne_zero.mpr (fun e => ht ⟨s, e⟩)
    have hle := (g * g).apply_le_norm s
    change g s * g s ≤ _ at hle
    change |r * 1 - g s * g s| < r
    rw [abs_lt]
    dsimp [r]
    constructor <;> nlinarith [mul_self_pos.mpr hne, norm_nonneg (g * g)]
  · rintro ⟨r, hr, h⟩ ⟨s, rfl⟩
    have hb := (ContinuousMap.norm_lt_iff _ hr).1 h s
    change |r * 1 - (f s - f s * 1) * (f s - f s * 1)| < r at hb
    simp [abs_of_pos hr] at hb

/-- Spectral mapping follows by applying the intrinsic polynomial test twice. -/
theorem jordanSpectrum_jbCalc (a : A) (f : C(jordanSpectrum a, ℝ)) :
    jordanSpectrum (jbCalc a f) = Set.range f := by
  let b := jbCalc a f
  have h : Set.range (spectralCoord b) = jordanSpectrum b := Subtype.range_coe
  change jordanSpectrum b = _
  rw [← h]
  ext t
  apply not_iff_not.mp
  rw [notMem_range_iff b, notMem_range_iff a, jbCalc_coord]

/-- Functional calculus of a pointwise nonnegative real function is a Jordan square. -/
theorem isSquare_jbCalc {a : A} {f : C(jordanSpectrum a, ℝ)} (hf : ∀ s, 0 ≤ f s) :
    IsSquare (jbCalc a f) := by
  let g : C(jordanSpectrum a, ℝ) := ⟨fun s => √(f s), Real.continuous_sqrt.comp f.continuous⟩
  have h : f = g * g := ContinuousMap.ext fun s => (Real.mul_self_sqrt (hf s)).symm
  exact ⟨jbCalc a g, by rw [h, jbCalc_mul]⟩

end AlmostIdempotent.RealJordanAlgebra
