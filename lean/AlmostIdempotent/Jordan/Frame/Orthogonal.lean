/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Peirce
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Module

/-!
# Multiplication by orthogonal idempotents

## Implementation notes

The polarized multiplier identity gives the half-space equation for the composition of
two orthogonal multipliers. These local formulas do not require a resolution of the unit.
-/

@[expose] public section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [RealJordanAlgebra A] {p q : A}

/-- The sum of orthogonal idempotents is idempotent. -/
theorem idem_add_of_orthogonal (hp : IsIdempotentElem p) (hq : IsIdempotentElem q)
    (hpq : p * q = 0) : IsIdempotentElem (p + q) := by
  change (p + q) * (p + q) = _
  simp [add_mul, mul_add, hp.eq, hq.eq, hpq, mul_comm q p]

/-- Multiplication by an idempotent commutes with multiplication by an orthogonal element. -/
theorem mul_mul_of_orthogonal (hp : IsIdempotentElem p) (hpq : p * q = 0) (x : A) :
    p * (q * x) = q * (p * x) := by
  have hq : q ∈ peirceSpace p 0 := mem_peirceSpace_iff.mpr (by simpa using hpq)
  exact LinearMap.congr_fun (commute_leftMul_of_mem_peirceSpace hp (Or.inl rfl) hq).eq x

/-- Two orthogonal multipliers compose into the half-space of the first idempotent. -/
theorem mul_mul_mem_half_of_orthogonal (hp : IsIdempotentElem p) (hpq : p * q = 0) (x : A) :
    p * (q * x) ∈ peirceSpace p (1 / 2) := by
  have h := LinearMap.congr_fun (leftMul_mul_mul q p p) x
  change (q * (p * p)) * x = q * ((p * p) * x) + p * ((p * q) * x) + p * ((q * p) * x) -
    p * (q * (p * x)) - p * (q * (p * x)) at h
  simp only [hp.eq, mul_comm q p, hpq, zero_mul, mul_zero, add_zero,
    ← mul_mul_of_orthogonal hp hpq x] at h
  apply mem_peirceSpace_iff.mpr
  linear_combination (norm := module) (1 / 2 : ℝ) • h

/-- An element annihilating the idempotent also annihilates its one-space. -/
theorem mul_eq_zero_of_orthogonal_one (hp : IsIdempotentElem p) (hpq : p * q = 0)
    {x : A} (hx : x ∈ peirceSpace p 1) : q * x = 0 :=
  mul_eq_zero_of_mem_peirceSpace hp (mem_peirceSpace_iff.mpr (by simpa using hpq)) hx

end AlmostIdempotent.RealJordanAlgebra
