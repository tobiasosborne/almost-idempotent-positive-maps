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

## Interface status
The instance proofs marked `sorry` are interface obligations listed in `lean/STATUS.md`.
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

instance : Zero Octonion := ⟨⟨0, 0⟩⟩
instance : Add Octonion := ⟨fun x y ↦ ⟨x.fst + y.fst, x.snd + y.snd⟩⟩
instance : Neg Octonion := ⟨fun x ↦ ⟨-x.fst, -x.snd⟩⟩
instance : Sub Octonion := ⟨fun x y ↦ ⟨x.fst - y.fst, x.snd - y.snd⟩⟩
instance : SMul ℕ Octonion := ⟨fun k x ↦ ⟨k • x.fst, k • x.snd⟩⟩
instance : SMul ℤ Octonion := ⟨fun k x ↦ ⟨k • x.fst, k • x.snd⟩⟩
instance : SMul ℝ Octonion := ⟨fun t x ↦ ⟨t • x.fst, t • x.snd⟩⟩

instance : AddCommGroup Octonion :=
  Function.Injective.addCommGroup equivProd equivProd.injective rfl (fun _ _ ↦ rfl)
    (fun _ ↦ rfl) (fun _ _ ↦ rfl) (fun _ _ ↦ rfl) (fun _ _ ↦ rfl)

/-- `equivProd` as an additive homomorphism. -/
def equivProdAddHom : Octonion →+ ℍ[ℝ] × ℍ[ℝ] where
  toFun := equivProd
  map_zero' := rfl
  map_add' _ _ := rfl

instance : Module ℝ Octonion :=
  Function.Injective.module ℝ equivProdAddHom equivProd.injective (fun _ _ ↦ rfl)

@[simp] theorem add_fst (x y : Octonion) : (x + y).fst = x.fst + y.fst := rfl
@[simp] theorem add_snd (x y : Octonion) : (x + y).snd = x.snd + y.snd := rfl
@[simp] theorem zero_fst : (0 : Octonion).fst = 0 := rfl
@[simp] theorem zero_snd : (0 : Octonion).snd = 0 := rfl
@[simp] theorem smul_fst (t : ℝ) (x : Octonion) : (t • x).fst = t • x.fst := rfl
@[simp] theorem smul_snd (t : ℝ) (x : Octonion) : (t • x).snd = t • x.snd := rfl

/-- Cayley–Dickson multiplication. -/
instance : Mul Octonion :=
  ⟨fun x y ↦ ⟨x.fst * y.fst - star y.snd * x.snd, y.snd * x.fst + x.snd * star y.fst⟩⟩

instance : One Octonion := ⟨⟨1, 0⟩⟩

/-- Octonion conjugation. -/
instance : Star Octonion := ⟨fun x ↦ ⟨star x.fst, -x.snd⟩⟩

@[simp] theorem mul_fst (x y : Octonion) : (x * y).fst = x.fst * y.fst - star y.snd * x.snd := rfl
@[simp] theorem mul_snd (x y : Octonion) : (x * y).snd = y.snd * x.fst + x.snd * star y.fst := rfl
@[simp] theorem one_fst : (1 : Octonion).fst = 1 := rfl
@[simp] theorem one_snd : (1 : Octonion).snd = 0 := rfl
@[simp] theorem star_fst (x : Octonion) : (star x).fst = star x.fst := rfl
@[simp] theorem star_snd (x : Octonion) : (star x).snd = -x.snd := rfl

instance : NonAssocRing Octonion where
  left_distrib := sorry
  right_distrib := sorry
  zero_mul := sorry
  mul_zero := sorry
  one_mul := sorry
  mul_one := sorry

instance : StarRing Octonion where
  star_involutive := sorry
  star_mul := sorry
  star_add := sorry

instance : StarModule ℝ Octonion where
  star_smul := sorry

end Octonion

end AlmostIdempotent
