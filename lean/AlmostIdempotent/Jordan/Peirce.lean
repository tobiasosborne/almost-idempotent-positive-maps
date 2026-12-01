/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Basic
public import Mathlib.Algebra.Group.Idempotent
public import Mathlib.LinearAlgebra.Eigenspace.Basic

/-!
# Peirce decomposition for one idempotent

## Implementation notes

The projections are the Lagrange polynomials at 0, ½ and 1 acting on the multiplier.
The inverse to the decomposition adds the three components. All hypotheses here are algebraic.
-/

@[expose] public section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [RealJordanAlgebra A]

/-- The subspace on which multiplication by `p` has eigenvalue `r`. -/
abbrev peirceSpace (p : A) (r : ℝ) : Submodule ℝ A := (leftMul p).eigenspace r

/-- Projection to the Peirce one-space when `p` is idempotent. -/
def peirceOne (p : A) : Module.End ℝ A := 2 • (leftMul p ^ 2) - leftMul p

/-- The Peirce one-projection is the quadratic representation of the idempotent. -/
theorem peirceOne_eq_quadraticRep {p : A} (hp : IsIdempotentElem p) :
    peirceOne p = quadraticRep p := by
  rw [quadraticRep, hp.eq]
  rfl

/-- Projection to the Peirce half-space when `p` is idempotent. -/
def peirceHalf (p : A) : Module.End ℝ A := 4 • (leftMul p - leftMul p ^ 2)

/-- Projection to the Peirce zero-space when `p` is idempotent. -/
def peirceZero (p : A) : Module.End ℝ A := 1 - peirceHalf p - peirceOne p

/-- The annihilating cubic for the multiplier of an idempotent. -/
theorem peirce_cubic {p : A} (hp : IsIdempotentElem p) :
    2 • (leftMul p ^ 3) - 3 • (leftMul p ^ 2) + leftMul p = 0 := by
  ext x
  have h := LinearMap.congr_fun (linearized p p x) p
  change p * ((p * x) * p) + p * ((x * p) * p) + x * ((p * p) * p) =
    (p * x) * (p * p) + (x * p) * (p * p) + (p * p) * (x * p) at h
  simp only [hp.eq, mul_comm x p, mul_comm (p * x) p] at h
  change (2 : ℕ) • (p * (p * (p * x))) - (3 : ℕ) • (p * (p * x)) + p * x = 0
  calc
    _ = (p * (p * (p * x)) + p * (p * (p * x)) + p * x) -
        (p * (p * x) + p * (p * x) + p * (p * x)) := by abel
    _ = 0 := sub_eq_zero.mpr h

/-- The three Peirce components give unique linear coordinates on the algebra. -/
def peirceDecomposition (p : A) (hp : IsIdempotentElem p) :
    A ≃ₗ[ℝ] peirceSpace p 0 × peirceSpace p (1 / 2) × peirceSpace p 1 where
  toFun x :=
    (⟨peirceZero p x, by sorry⟩, ⟨peirceHalf p x, by sorry⟩, ⟨peirceOne p x, by sorry⟩)
  invFun x := x.1.val + x.2.1.val + x.2.2.val
  left_inv := by sorry
  right_inv := by sorry
  map_add' := by sorry
  map_smul' := by sorry

/-- Each of the extreme Peirce spaces is closed under the Jordan product. -/
theorem mul_mem_peirceSpace {p x y : A} (hp : IsIdempotentElem p) {r : ℝ}
    (hr : r = 0 ∨ r = 1) (hx : x ∈ peirceSpace p r) (hy : y ∈ peirceSpace p r) :
    x * y ∈ peirceSpace p r := by
  sorry

/-- The zero-space annihilates the one-space. -/
theorem mul_eq_zero_of_mem_peirceSpace {p x y : A} (hp : IsIdempotentElem p)
    (hx : x ∈ peirceSpace p 0) (hy : y ∈ peirceSpace p 1) : x * y = 0 := by
  sorry

/-- Multiplication by either extreme Peirce space preserves the half-space. -/
theorem mul_mem_peirceHalf {p x y : A} (hp : IsIdempotentElem p)
    (hx : x ∈ peirceSpace p 0 ⊔ peirceSpace p 1) (hy : y ∈ peirceSpace p (1 / 2)) :
    x * y ∈ peirceSpace p (1 / 2) := by
  sorry

/-- The product of two half-space elements has no half-space component. -/
theorem mul_mem_sup_peirceSpace {p x y : A} (hp : IsIdempotentElem p)
    (hx : x ∈ peirceSpace p (1 / 2)) (hy : y ∈ peirceSpace p (1 / 2)) :
    x * y ∈ peirceSpace p 0 ⊔ peirceSpace p 1 := by
  sorry

end AlmostIdempotent.RealJordanAlgebra
