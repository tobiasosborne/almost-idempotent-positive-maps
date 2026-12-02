/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.Albert.ConceptualTrace

/-!
# Linearization of the degree-three characteristic identity

## Implementation notes

The determinant need not be differentiated explicitly. Polarizing the characteristic
polynomial modulo the scalar matrices determines its derivative up to a scalar;
taking traces recovers that scalar. Applying the derivative at two arguments gives
the Jordan associator as a scalar matrix of trace zero.
-/

@[expose] public section

namespace AlmostIdempotent.Albert

/-- Second elementary symmetric coefficient of a Hermitian matrix. -/
noncomputable def cubicSecond (x : Albert) : ℝ :=
  (cubicTrace x ^ 2 - cubicTrace (x * x)) / 2

/-- The nonconstant terms of the monic characteristic polynomial evaluated at the matrix. -/
noncomputable def cubicPolynomial (x : Albert) : Albert :=
  x * (x * x) - cubicTrace x • (x * x) + cubicSecond x • x

/-- The part of the characteristic polynomial linear in the increment. -/
private noncomputable def differential (x y : Albert) : Albert :=
  y * (x * x) + (2 : ℝ) • (x * (x * y)) - cubicTrace y • (x * x) -
  (2 * cubicTrace x) • (x * y) + cubicSecond x • y +
  (cubicTrace x * cubicTrace y - cubicTrace (x * y)) • x

/-- Odd polarization extracts the linear term in the increment. -/
private theorem polar (x y : Albert) :
    differential x y = (2⁻¹ : ℝ) •
      (cubicPolynomial (x + y) - cubicPolynomial (x - y)) - cubicPolynomial y := by
  simp only [differential, cubicPolynomial, cubicSecond, add_mul, mul_add, sub_mul, mul_sub,
    map_add, map_sub, mul_comm y x, smul_add, smul_sub]
  module

/-- The scalar coefficient obtained by taking the trace of the differential. -/
private noncomputable def derivativeScalar (x y : Albert) : ℝ :=
  cubicTrace (y * (x * x)) - cubicTrace x * cubicTrace (x * y) + cubicSecond x * cubicTrace y

/-- A scalar characteristic polynomial has a scalar differential. -/
private theorem differential_eq (h : ∀ x, ∃ n : ℝ, cubicPolynomial x = n • 1)
    (x y : Albert) : differential x y = derivativeScalar x y • 1 := by
  obtain ⟨p, hp⟩ := h (x + y)
  obtain ⟨m, hm⟩ := h (x - y)
  obtain ⟨v, hv⟩ := h y
  have he : differential x y = ((p - m) / 2 - v) • 1 := by
    rw [polar, hp, hm, hv]
    module
  have ht := congrArg cubicTrace he
  simp only [differential, map_add, map_sub, map_smul, smul_eq_mul, cubicTrace_one,
    ← cubicTrace_assoc x x y, mul_comm (x * x) y] at ht
  rw [he]
  congr 1
  unfold derivativeScalar cubicSecond at *
  linarith only [ht]

/-- A scalar-valued cubic characteristic polynomial implies the Jordan identity. -/
theorem jordan_of_cubic (h : ∀ x, ∃ n : ℝ, cubicPolynomial x = n • 1) (x y : Albert) :
    (x * y) * (x * x) = x * (y * (x * x)) := by
  obtain ⟨n, hn⟩ := h x
  let c := derivativeScalar x (x * y) - cubicTrace y * n
  have he : (x * y) * (x * x) - x * (y * (x * x)) = c • 1 := by
    have h₁ := differential_eq h x (x * y)
    have h₂ := congrArg (x * ·) (differential_eq h x y)
    simp only [differential, mul_add, mul_sub, mul_smul_comm, mul_one] at h₁ h₂
    unfold cubicPolynomial at hn
    dsimp only [c]
    simp only [derivativeScalar, ← cubicTrace_assoc x x y, mul_comm (x * x) y] at *
    linear_combination (norm := module) h₁ - h₂ - cubicTrace y • hn
  have ht := congrArg cubicTrace he
  simp only [map_sub, map_smul, cubicTrace_one, smul_eq_mul] at ht
  rw [cubicTrace_assoc] at ht
  have hc : c = 0 := by linarith
  exact sub_eq_zero.mp (by simpa [hc] using he)

end AlmostIdempotent.Albert
