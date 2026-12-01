/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Basic
public import Mathlib.Algebra.Algebra.NonUnitalHom
public import Mathlib.LinearAlgebra.Eigenspace.Basic

/-!
# Jordan homomorphisms

## Implementation notes

The homomorphism can land in a corner with a different unit (HOS 2.8.5).
-/

@[expose] public section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A B : Type*} [RealJordanAlgebra A] [RealJordanAlgebra B]

/-- A faithful Jordan representation (HOS 2.3.1). -/
abbrev Embedding (A B : Type*) [RealJordanAlgebra A] [RealJordanAlgebra B] :=
  {f : A →ₙₐ[ℝ] B // Function.Injective f}

/-- A Jordan isomorphism (HOS 2.1), with the original hom available by projection. -/
abbrev Iso (A B : Type*) [RealJordanAlgebra A] [RealJordanAlgebra B] :=
  {f : A →ₙₐ[ℝ] B // Function.Bijective f}

/-- A surjective Jordan homomorphism sends the unit to the unit (HOS 2.1.2).
A corner embedding can instead carry its own explicit unit equation. -/
theorem map_one_of_surjective [One A] [One B]
    [Std.LawfulIdentity (α := A) (· * ·) 1] [Std.LawfulIdentity (α := B) (· * ·) 1]
    (f : A →ₙₐ[ℝ] B) (hf : Function.Surjective f) : f 1 = 1 := by
  obtain ⟨x, hx⟩ := hf 1
  calc
    f 1 = f 1 * 1 := (Std.LawfulRightIdentity.right_id _).symm
    _ = f (1 * x) := by rw [← hx, f.map_mul]
    _ = 1 := (congrArg f (Std.LawfulLeftIdentity.left_id x)).trans hx

/-- The underlying linear map of a Jordan homomorphism (HOS 2.1). -/
def homLinear (f : A →ₙₐ[ℝ] B) : A →ₗ[ℝ] B where
  toFun := f
  map_add' := f.map_add
  map_smul' := f.map_smul

/-- The linear equivalence underlying a Jordan isomorphism (HOS 2.1). -/
noncomputable def Iso.linearEquiv (f : Iso A B) : A ≃ₗ[ℝ] B :=
  LinearEquiv.ofBijective (homLinear f.val) f.property

/-- The quadratic operator is natural under every homomorphism (HOS 2.4.16). -/
theorem map_quadraticRep (f : A →ₙₐ[ℝ] B) (a b : A) :
    f (quadraticRep a b) = quadraticRep (f a) (f b) := by
  change f ((2 : ℕ) • (a * (a * b)) - (a * a) * b) = _
  simp [quadraticRep, leftMul, two_smul, map_sub, LinearMap.mulLeft_apply]

/-- A homomorphism carries every multiplier eigenspace into its counterpart (HOS 2.5.5). -/
theorem map_mem_eigenspace (f : A →ₙₐ[ℝ] B) {p x : A} {r : ℝ}
    (hx : x ∈ (leftMul p).eigenspace r) : f x ∈ (leftMul (f p)).eigenspace r := by
  rw [Module.End.mem_eigenspace_iff] at hx ⊢
  exact (f.map_mul p x).symm.trans ((congrArg f hx).trans (f.map_smul r x))

/-- An isomorphism identifies the whole multiplier eigenspace, HOS 2.5.5. -/
theorem Iso.map_eigenspace (f : Iso A B) (p : A) (r : ℝ) :
    ((leftMul p).eigenspace r).map (homLinear f.val) = (leftMul (f.val p)).eigenspace r := by
  ext y
  constructor
  · rintro ⟨x, hx, rfl⟩
    exact map_mem_eigenspace f.val hx
  · intro hy
    obtain ⟨x, rfl⟩ := f.property.surjective y
    refine ⟨x, ?_, rfl⟩
    change x ∈ (leftMul p).eigenspace r
    rw [Module.End.mem_eigenspace_iff] at hy ⊢
    apply f.property.injective
    change f.val (p * x) = f.val (r • x)
    rw [f.val.map_mul, f.val.map_smul]
    exact hy

/-- The group of product-preserving linear automorphisms, with composition (HOS 2.8.6). -/
def automorphismGroup (A : Type*) [RealJordanAlgebra A] : Subgroup (A ≃ₗ[ℝ] A) where
  carrier := {f | ∀ x y, f (x * y) = f x * f y}
  one_mem' := fun _ _ => rfl
  mul_mem' {f g} hf hg x y := (congrArg f (hg x y)).trans (hf _ _)
  inv_mem' {f} hf x y := by
    apply f.injective
    simpa using (hf (f.symm x) (f.symm y)).symm

end AlmostIdempotent.RealJordanAlgebra
