/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Algebra.Quaternion
public import Mathlib.Basic.Real.Star

/-!
# The octonions

The real octonions `𝕆`, built by the Cayley–Dickson construction from the quaternions `ℍ[ℝ]`:
pairs `(a, b)` with
`(a, b) (c, d) = (a c - star d * b, d * a + b * star c)` and `star (a, b) = (star a, -b)`.

`𝕆` is a non-associative (alternative) real algebra; Mathlib has no octonions.

## Implementation notes

The ring and star laws are proved on the two quaternion components. The same multiplication
and unit supply `MulOneClass`, which also gives the generic `star_one` lemma.
-/

@[expose] public section

open scoped Quaternion

namespace AlmostIdempotent

/-- The real octonions, as Cayley–Dickson pairs of quaternions. -/
@[ext]
structure Octonion where
  /-- First quaternion component. -/
  fst : ℍ[ℝ]
  /-- Second quaternion component. -/
  snd : ℍ[ℝ]

namespace Octonion

/-- The equivalence with `ℍ[ℝ] × ℍ[ℝ]` used to transfer the additive and module structure. -/
def equivProd : Octonion ≃ ℍ[ℝ] × ℍ[ℝ] where
  toFun x := (x.fst, x.snd)
  invFun p := ⟨p.1, p.2⟩

/-- The origin has both quaternion components zero. -/
instance : Zero Octonion := ⟨⟨0, 0⟩⟩
/-- Addition is componentwise. -/
instance : Add Octonion := ⟨fun x y ↦ ⟨x.fst + y.fst, x.snd + y.snd⟩⟩
/-- Negation is componentwise. -/
instance : Neg Octonion := ⟨fun x ↦ ⟨-x.fst, -x.snd⟩⟩
/-- Subtraction is componentwise. -/
instance : Sub Octonion := ⟨fun x y ↦ ⟨x.fst - y.fst, x.snd - y.snd⟩⟩
/-- Natural multiples are taken componentwise. -/
instance : SMul ℕ Octonion := ⟨fun k x ↦ ⟨k • x.fst, k • x.snd⟩⟩
/-- Integer multiples are taken componentwise. -/
instance : SMul ℤ Octonion := ⟨fun k x ↦ ⟨k • x.fst, k • x.snd⟩⟩
/-- Real scalars act componentwise. -/
instance : SMul ℝ Octonion := ⟨fun t x ↦ ⟨t • x.fst, t • x.snd⟩⟩

/-- The additive group structure transported from the quaternion pair. -/
instance : AddCommGroup Octonion :=
  Function.Injective.addCommGroup equivProd equivProd.injective rfl (fun _ _ ↦ rfl)
    (fun _ ↦ rfl) (fun _ _ ↦ rfl) (fun _ _ ↦ rfl) (fun _ _ ↦ rfl)

/-- `equivProd` as an additive homomorphism. -/
def equivProdAddHom : Octonion →+ ℍ[ℝ] × ℍ[ℝ] where
  toFun := equivProd
  map_zero' := rfl
  map_add' _ _ := rfl

/-- The real module structure transported from the quaternion pair. -/
instance : Module ℝ Octonion :=
  Function.Injective.module ℝ equivProdAddHom equivProd.injective (fun _ _ ↦ rfl)

/-- The first component of a sum. -/
@[simp] theorem add_fst (x y : Octonion) : (x + y).fst = x.fst + y.fst := rfl
/-- The second component of a sum. -/
@[simp] theorem add_snd (x y : Octonion) : (x + y).snd = x.snd + y.snd := rfl
/-- The first component of zero. -/
@[simp] theorem zero_fst : (0 : Octonion).fst = 0 := rfl
/-- The second component of zero. -/
@[simp] theorem zero_snd : (0 : Octonion).snd = 0 := rfl
/-- The first component of a real scalar multiple. -/
@[simp] theorem smul_fst (t : ℝ) (x : Octonion) : (t • x).fst = t • x.fst := rfl
/-- The second component of a real scalar multiple. -/
@[simp] theorem smul_snd (t : ℝ) (x : Octonion) : (t • x).snd = t • x.snd := rfl

/-- Cayley–Dickson multiplication. -/
instance : Mul Octonion :=
  ⟨fun x y ↦ ⟨x.fst * y.fst - star y.snd * x.snd, y.snd * x.fst + x.snd * star y.fst⟩⟩

/-- The unit is the quaternion pair `(1, 0)`. -/
instance : One Octonion := ⟨⟨1, 0⟩⟩

/-- Octonion conjugation. -/
instance : Star Octonion := ⟨fun x ↦ ⟨star x.fst, -x.snd⟩⟩

/-- The first component of the Cayley–Dickson product. -/
@[simp] theorem mul_fst (x y : Octonion) : (x * y).fst = x.fst * y.fst - star y.snd * x.snd := rfl
/-- The second component of the Cayley–Dickson product. -/
@[simp] theorem mul_snd (x y : Octonion) : (x * y).snd = y.snd * x.fst + x.snd * star y.fst := rfl
/-- The first component of the unit. -/
@[simp] theorem one_fst : (1 : Octonion).fst = 1 := rfl
/-- The second component of the unit. -/
@[simp] theorem one_snd : (1 : Octonion).snd = 0 := rfl
/-- Conjugation acts by quaternion conjugation on the first component. -/
@[simp] theorem star_fst (x : Octonion) : (star x).fst = star x.fst := rfl
/-- Conjugation acts by negation on the second component. -/
@[simp] theorem star_snd (x : Octonion) : (star x).snd = -x.snd := rfl

/-- Cayley–Dickson multiplication is distributive and has zero as an absorbing element. -/
instance : NonUnitalNonAssocRing Octonion where
  left_distrib x y z := by
    apply Octonion.ext
    · simp [mul_add, add_mul, sub_add_sub_comm]
    · simp [mul_add, add_mul, add_add_add_comm]
  right_distrib x y z := by
    apply Octonion.ext
    · simp [mul_add, add_mul, sub_add_sub_comm]
    · simp [mul_add, add_mul, add_add_add_comm]
  zero_mul x := by apply Octonion.ext <;> simp
  mul_zero x := by apply Octonion.ext <;> simp

/-- The Cayley–Dickson unit is a two-sided identity. -/
instance : MulOneClass Octonion where
  one_mul x := by apply Octonion.ext <;> simp
  mul_one x := by apply Octonion.ext <;> simp

/-- The octonions are a (non-associative) unital ring. -/
instance : NonAssocRing Octonion :=
  { (inferInstance : NonUnitalNonAssocRing Octonion), (inferInstance : MulOneClass Octonion) with }

/-- Conjugation is an additive involution that reverses multiplication. -/
instance : StarRing Octonion where
  star_involutive x := by apply Octonion.ext <;> simp
  star_mul x y := by
    apply Octonion.ext
    · simp
    · simp [add_comm]
  star_add x y := by
    apply Octonion.ext
    · simp
    · simp [add_comm]

/-- Conjugation commutes with real scalar multiplication. -/
instance : StarModule ℝ Octonion where
  star_smul t x := by apply Octonion.ext <;> simp

/-- Octonion multiplication is real linear in its first argument. -/
instance : IsScalarTower ℝ Octonion Octonion where
  smul_assoc t x y := by
    change (t • x) * y = t • (x * y)
    apply Octonion.ext <;> simp [smul_add, smul_sub]

/-- Octonion multiplication is real linear in its second argument. -/
instance : SMulCommClass ℝ Octonion Octonion where
  smul_comm t x y := by
    change t • (x * y) = x * (t • y)
    apply Octonion.ext <;> simp [smul_add, smul_sub]

/-- The squared octonion norm is the sum of the squared quaternion norms. -/
def normSq (x : Octonion) : ℝ :=
  Quaternion.normSq x.fst + Quaternion.normSq x.snd

/-- Multiplication by the conjugate gives the squared norm times the unit. -/
theorem self_mul_star (x : Octonion) : x * star x = normSq x • 1 := by
  apply Octonion.ext
  · simp [normSq, Quaternion.self_mul_star, Quaternion.star_mul_self, Quaternion.coe_add,
      ← Quaternion.coe_mul_eq_smul]
  · simp

end Octonion

end AlmostIdempotent
