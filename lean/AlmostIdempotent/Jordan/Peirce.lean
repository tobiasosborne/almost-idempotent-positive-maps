/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Basic
public import Mathlib.Algebra.Group.Idempotent
public import Mathlib.LinearAlgebra.Eigenspace.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Module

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

/-- The eigenvector equation defining membership in a Peirce space. -/
theorem mem_peirceSpace_iff {p x : A} {r : ℝ} :
    x ∈ peirceSpace p r ↔ p * x = r • x := Module.End.mem_eigenspace_iff

/-- The one-projection evaluated as a polynomial in the multiplier. -/
theorem peirceOne_apply (p x : A) :
    peirceOne p x = (2 : ℝ) • (p * (p * x)) - p * x := by
  change (2 : ℕ) • (p * (p * x)) - p * x = _
  module

/-- The half-projection evaluated as a polynomial in the multiplier. -/
theorem peirceHalf_apply (p x : A) :
    peirceHalf p x = (4 : ℝ) • (p * x - p * (p * x)) := by
  change (4 : ℕ) • (p * x - p * (p * x)) = _
  module

/-- The zero-projection is the residual component. -/
theorem peirceZero_apply (p x : A) :
    peirceZero p x = x - peirceHalf p x - peirceOne p x := rfl

/-- The cubic relation, evaluated at one vector with real coefficients. -/
private theorem cubic_apply {p : A} (hp : IsIdempotentElem p) (x : A) :
    (2 : ℝ) • (p * (p * (p * x))) - (3 : ℝ) • (p * (p * x)) + p * x = 0 := by
  have h := LinearMap.congr_fun (peirce_cubic hp) x
  change (2 : ℕ) • (p * (p * (p * x))) - (3 : ℕ) • (p * (p * x)) + p * x = 0 at h
  linear_combination (norm := module) h

/-- The Lagrange projections take values in the three prescribed eigenspaces. -/
theorem peirceProjections_mem {p : A} (hp : IsIdempotentElem p) (x : A) :
    peirceZero p x ∈ peirceSpace p 0 ∧ peirceHalf p x ∈ peirceSpace p (1 / 2) ∧
      peirceOne p x ∈ peirceSpace p 1 := by
  simp only [mem_peirceSpace_iff, peirceZero_apply, peirceHalf_apply, peirceOne_apply,
    mul_sub, mul_smul_comm, zero_smul, one_smul]
  refine ⟨?_, ?_, ?_⟩
  · linear_combination (norm := module) cubic_apply hp x
  · linear_combination (norm := module) (-2 : ℝ) • cubic_apply hp x
  · linear_combination (norm := module) cubic_apply hp x

/-- The coordinates of a sum of three eigenvectors recover its summands. -/
private theorem projections_add {p x y z : A} (hx : x ∈ peirceSpace p 0)
    (hy : y ∈ peirceSpace p (1 / 2)) (hz : z ∈ peirceSpace p 1) :
    peirceZero p (x + y + z) = x ∧ peirceHalf p (x + y + z) = y ∧
      peirceOne p (x + y + z) = z := by
  simp only [mem_peirceSpace_iff, zero_smul, one_smul] at hx hy hz
  simp only [peirceZero_apply, peirceHalf_apply, peirceOne_apply, mul_add, hx, hy, hz,
    mul_zero, mul_smul_comm]
  exact ⟨by module, by module, by module⟩

/-- The three Peirce components give unique linear coordinates on the algebra. -/
def peirceDecomposition (p : A) (hp : IsIdempotentElem p) :
    A ≃ₗ[ℝ] peirceSpace p 0 × peirceSpace p (1 / 2) × peirceSpace p 1 where
  toFun x :=
    (⟨peirceZero p x, (peirceProjections_mem hp x).1⟩,
      ⟨peirceHalf p x, (peirceProjections_mem hp x).2.1⟩,
      ⟨peirceOne p x, (peirceProjections_mem hp x).2.2⟩)
  invFun x := x.1.val + x.2.1.val + x.2.2.val
  left_inv x := by
    change peirceZero p x + peirceHalf p x + peirceOne p x = x
    rw [peirceZero_apply]
    abel
  right_inv := fun ⟨x, y, z⟩ ↦ by
    obtain ⟨h₀, hh, h₁⟩ := projections_add x.property y.property z.property
    exact Prod.ext (Subtype.ext h₀) (Prod.ext (Subtype.ext hh) (Subtype.ext h₁))
  map_add' x y := Prod.ext (Subtype.ext (map_add _ x y))
    (Prod.ext (Subtype.ext (map_add _ x y)) (Subtype.ext (map_add _ x y)))
  map_smul' r x := Prod.ext (Subtype.ext (map_smul _ r x))
    (Prod.ext (Subtype.ext (map_smul _ r x)) (Subtype.ext (map_smul _ r x)))

/-- The multiplier of an extreme eigenvector commutes with the idempotent's multiplier. -/
theorem commute_leftMul_of_mem_peirceSpace {p x : A} (hp : IsIdempotentElem p) {r : ℝ}
    (hr : r = 0 ∨ r = 1) (hx : x ∈ peirceSpace p r) : Commute (leftMul p) (leftMul x) := by
  ext y
  change p * (x * y) = x * (p * y)
  have h := linearized_apply p p x y
  have he := mem_peirceSpace_iff.mp hx
  rcases hr with rfl | rfl
  · rw [zero_smul] at he
    simpa only [hp.eq, mul_comm x p, he, zero_mul, mul_zero, zero_add] using h.symm
  · rw [one_smul] at he
    simp only [hp.eq, mul_comm x p, he] at h
    linear_combination (norm := abel) h

/-- An extreme eigenvector multiplies each Peirce space into itself. -/
private theorem extreme_mul_mem {p x y : A} (hp : IsIdempotentElem p) {r s : ℝ}
    (hr : r = 0 ∨ r = 1) (hx : x ∈ peirceSpace p r) (hy : y ∈ peirceSpace p s) :
    x * y ∈ peirceSpace p s := by
  apply mem_peirceSpace_iff.mpr
  calc
    p * (x * y) = x * (p * y) :=
      LinearMap.congr_fun (commute_leftMul_of_mem_peirceSpace hp hr hx).eq y
    _ = s • (x * y) := by rw [mem_peirceSpace_iff.mp hy, mul_smul_comm]

/-- Each of the extreme Peirce spaces is closed under the Jordan product. -/
theorem mul_mem_peirceSpace {p x y : A} (hp : IsIdempotentElem p) {r : ℝ}
    (hr : r = 0 ∨ r = 1) (hx : x ∈ peirceSpace p r) (hy : y ∈ peirceSpace p r) :
    x * y ∈ peirceSpace p r := by
  exact extreme_mul_mem hp hr hx hy

/-- The zero-space annihilates the one-space. -/
theorem mul_eq_zero_of_mem_peirceSpace {p x y : A} (hp : IsIdempotentElem p)
    (hx : x ∈ peirceSpace p 0) (hy : y ∈ peirceSpace p 1) : x * y = 0 := by
  have h₁ := mem_peirceSpace_iff.mp (extreme_mul_mem hp (Or.inl rfl) hx hy)
  have h₀ := mem_peirceSpace_iff.mp (extreme_mul_mem hp (Or.inr rfl) hy hx)
  rw [one_smul] at h₁
  rw [mul_comm y x, zero_smul] at h₀
  exact h₁.symm.trans h₀

/-- Multiplication by either extreme Peirce space preserves the half-space. -/
theorem mul_mem_peirceHalf {p x y : A} (hp : IsIdempotentElem p)
    (hx : x ∈ peirceSpace p 0 ⊔ peirceSpace p 1) (hy : y ∈ peirceSpace p (1 / 2)) :
    x * y ∈ peirceSpace p (1 / 2) := by
  obtain ⟨u, hu, v, hv, rfl⟩ := Submodule.mem_sup.mp hx
  rw [add_mul]
  exact Submodule.add_mem _ (extreme_mul_mem hp (Or.inl rfl) hu hy)
    (extreme_mul_mem hp (Or.inr rfl) hv hy)

/-- The product of two half-space elements has no half-space component. -/
theorem mul_mem_sup_peirceSpace {p x y : A} (hp : IsIdempotentElem p)
    (hx : x ∈ peirceSpace p (1 / 2)) (hy : y ∈ peirceSpace p (1 / 2)) :
    x * y ∈ peirceSpace p 0 ⊔ peirceSpace p 1 := by
  have h := linearized_apply x y p p
  have ex := mem_peirceSpace_iff.mp hx
  have ey := mem_peirceSpace_iff.mp hy
  simp only [hp.eq, mul_comm x p, mul_comm y p, mul_comm (x * y) p, ex, ey,
    smul_mul_assoc, mul_smul_comm, mul_comm y x] at h
  have hh : peirceHalf p (x * y) = 0 := by
    rw [peirceHalf_apply]
    linear_combination (norm := module) (-4 : ℝ) • h
  obtain ⟨h₀, _, h₁⟩ := peirceProjections_mem hp (x * y)
  refine Submodule.mem_sup.mpr ⟨_, h₀, _, h₁, ?_⟩
  rw [peirceZero_apply, hh, sub_zero, sub_add_cancel]

end AlmostIdempotent.RealJordanAlgebra
