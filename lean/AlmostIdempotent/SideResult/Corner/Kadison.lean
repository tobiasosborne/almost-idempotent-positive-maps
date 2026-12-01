/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.Corner.Support
public import Mathlib.Analysis.SpecialFunctions.ContinuousFunctionalCalculus.Rpow.Basic
import Mathlib.Tactic.NoncommRing

/-!
# Kadison equality on the support

## Implementation notes

Both Kadison defects are positive. Applying the projection kills the defect for a fixed
square and the off-diagonal square of a fixed operator. Square-nullity then gives equality
on the support. Polarization yields the Jordan product.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "A" => E →L[ℂ] E
local notation:max "supp " P:max => Submodule.starProjection (Submodule.orthogonal (nullSubspace P))

/-- The positive defect of the fixed square vanishes on the support. -/
private theorem fixed_square_support {P : A →ₗ[ℂ] A} (h : Inputs.Projection P)
    {r : A} (hr : IsSelfAdjoint r) (hf : P r = r) :
    P (r * r) * supp P = r * r * supp P := by
  let a := P (r * r) - r * r
  have ha : 0 ≤ a := sub_nonneg.mpr (by simpa only [hf] using h.positive.kadison h.unital hr)
  have hz : P a = 0 := by simp [a, h.idem]
  have hs := CFC.sqrt_mul_sqrt_self a ha
  have hnull := mul_support_zero h (a := CFC.sqrt a) (by rwa [(CFC.sqrt_nonneg a).star_eq, hs])
  apply sub_eq_zero.mp
  rw [← sub_mul]
  change a * supp P = 0
  rw [← hs, mul_assoc, hnull, mul_zero]

/-- Fixed hermitians preserve the support Hilbert space. -/
theorem fixed_preserves_support {P : A →ₗ[ℂ] A} (h : Inputs.Projection P)
    {r : A} (hr : IsSelfAdjoint r) (hf : P r = r) :
    supp P * r * supp P = r * supp P := by
  let e := supp P
  let s := e * r * e
  let a := (1 - e) * r * e
  have he := nullSubspace_support h
  have hee : e * e = e := he.idempotent
  have herr : ∀ b : A, e * (e * b) = e * b := fun b => by rw [← mul_assoc, hee]
  have hs : P s = r := (map_nullSubspace_compression h r).trans hf
  have hk := h.positive.kadison h.unital (hr.conjugate_self he.selfAdjoint)
  change P s * P s ≤ P (s * s) at hk
  rw [hs] at hk
  have ha : star a * a = e * (r * r) * e - s * s := by
    have hstar : star e = e := he.selfAdjoint.star_eq
    simp only [a, s, star_mul, star_sub, star_one, hstar, hr.star_eq]
    noncomm_ring [herr, hee]
  have hz : P (star a * a) = 0 := le_antisymm (by
    rw [ha, map_sub, map_nullSubspace_compression h, sub_nonpos]
    exact (h.positive.monotone hk).trans_eq (h.idem _)) (h.positive _ (star_mul_self_nonneg _))
  have hz' := mul_support_zero h hz
  change ((1 - e) * r * e) * e = 0 at hz'
  rw [mul_assoc, hee, sub_mul, one_mul, sub_mul, sub_eq_zero] at hz'
  exact hz'.symm

/-- Polarization of the fixed-square equality on the support. -/
theorem fixed_jordan_support {P : A →ₗ[ℂ] A} (h : Inputs.Projection P) (x y : selfAdjoint A)
    (hx : P x = x) (hy : P y = y) :
    P (jordanMul x y) * supp P = (jordanMul x y : A) * supp P := by
  let a : A := x
  let b : A := y
  have hsum : P (a + b) = a + b := by rw [map_add, hx, hy]
  have h₁ := fixed_square_support h x.property hx
  have h₂ := fixed_square_support h y.property hy
  have h₃ := fixed_square_support h (x.property.add y.property) hsum
  change P ((a + b) * (a + b)) * supp P = _ at h₃
  have hex : (a + b) * (a + b) = a * a + (a * b + b * a) + b * b := by noncomm_ring
  rw [hex] at h₃
  simp only [map_add, add_mul] at h₃
  change P (a * a) * supp P = _ at h₁
  change P (b * b) * supp P = _ at h₂
  rw [h₁, h₂] at h₃
  change P ((2⁻¹ : ℝ) • (a * b + b * a)) * supp P = _
  rw [P.map_smul_of_tower, coe_jordanMul, smul_mul_assoc, smul_mul_assoc]
  apply congrArg ((2⁻¹ : ℝ) • ·)
  simpa only [map_add, add_mul] using add_left_cancel (add_right_cancel h₃)

end AlmostIdempotent.SideResult
