/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.InnerProductSpace.PiL2

/-!
# Spin factors

The spin factor `S_m = ℝ ⊕ ℝ^m` with product `(a, v) ∘ (b, w) = (a b + ⟪v, w⟫, a w + b v)`,
unit `(1, 0)` and norm `|a| + ‖v‖` (Hanche-Olsen–Størmer 6.1.3, 6.1.6; `dictionary.tex`).

It is a one-field-per-component structure (not `ℝ × EuclideanSpace ℝ (Fin m)`), because the
product norm on `ℝ × _` in Mathlib is the max norm, not the spin-factor norm.

## Interface status
The instance proofs marked `sorry` are interface obligations listed in `lean/STATUS.md`.
-/

@[expose] public section

namespace AlmostIdempotent

/-- The spin factor `S_m = ℝ ⊕ ℝ^m`. -/
@[ext]
structure SpinFactor (m : ℕ) where
  /-- The scalar part `a`. -/
  scalar : ℝ
  /-- The vector part `v ∈ ℝ^m`. -/
  vec : EuclideanSpace ℝ (Fin m)

namespace SpinFactor

variable {m : ℕ}

/-- The linear equivalence with `ℝ × ℝ^m` used to transfer the additive and module structure. -/
def equivProd (m : ℕ) : SpinFactor m ≃ ℝ × EuclideanSpace ℝ (Fin m) where
  toFun x := (x.scalar, x.vec)
  invFun p := ⟨p.1, p.2⟩

instance : Zero (SpinFactor m) := ⟨⟨0, 0⟩⟩
instance : Add (SpinFactor m) := ⟨fun x y ↦ ⟨x.scalar + y.scalar, x.vec + y.vec⟩⟩
instance : Neg (SpinFactor m) := ⟨fun x ↦ ⟨-x.scalar, -x.vec⟩⟩
instance : Sub (SpinFactor m) := ⟨fun x y ↦ ⟨x.scalar - y.scalar, x.vec - y.vec⟩⟩
instance : SMul ℕ (SpinFactor m) := ⟨fun k x ↦ ⟨k • x.scalar, k • x.vec⟩⟩
instance : SMul ℤ (SpinFactor m) := ⟨fun k x ↦ ⟨k • x.scalar, k • x.vec⟩⟩
noncomputable instance : SMul ℝ (SpinFactor m) := ⟨fun t x ↦ ⟨t * x.scalar, t • x.vec⟩⟩

instance : AddCommGroup (SpinFactor m) :=
  Function.Injective.addCommGroup (equivProd m) (equivProd m).injective rfl (fun _ _ ↦ rfl)
    (fun _ ↦ rfl) (fun _ _ ↦ rfl) (fun _ _ ↦ rfl) (fun _ _ ↦ rfl)

/-- `equivProd` as an additive homomorphism. -/
def equivProdAddHom (m : ℕ) : SpinFactor m →+ ℝ × EuclideanSpace ℝ (Fin m) where
  toFun := equivProd m
  map_zero' := rfl
  map_add' _ _ := rfl

noncomputable instance : Module ℝ (SpinFactor m) :=
  Function.Injective.module ℝ (equivProdAddHom m) (equivProd m).injective (fun _ _ ↦ rfl)

@[simp] theorem zero_scalar : (0 : SpinFactor m).scalar = 0 := rfl
@[simp] theorem zero_vec : (0 : SpinFactor m).vec = 0 := rfl
@[simp] theorem add_scalar (x y : SpinFactor m) : (x + y).scalar = x.scalar + y.scalar := rfl
@[simp] theorem add_vec (x y : SpinFactor m) : (x + y).vec = x.vec + y.vec := rfl
@[simp] theorem smul_scalar (t : ℝ) (x : SpinFactor m) : (t • x).scalar = t * x.scalar := rfl
@[simp] theorem smul_vec (t : ℝ) (x : SpinFactor m) : (t • x).vec = t • x.vec := rfl

/-- The spin-factor (Jordan) product. -/
noncomputable instance : Mul (SpinFactor m) :=
  ⟨fun x y ↦ ⟨x.scalar * y.scalar + inner ℝ x.vec y.vec, x.scalar • y.vec + y.scalar • x.vec⟩⟩

/-- The unit `(1, 0)`. -/
instance : One (SpinFactor m) := ⟨⟨1, 0⟩⟩

@[simp] theorem mul_scalar (x y : SpinFactor m) :
    (x * y).scalar = x.scalar * y.scalar + inner ℝ x.vec y.vec := rfl
@[simp] theorem mul_vec (x y : SpinFactor m) : (x * y).vec = x.scalar • y.vec + y.scalar • x.vec :=
  rfl
@[simp] theorem one_scalar : (1 : SpinFactor m).scalar = 1 := rfl
@[simp] theorem one_vec : (1 : SpinFactor m).vec = 0 := rfl

/-- The spin-factor norm `|a| + ‖v‖`. -/
noncomputable instance : Norm (SpinFactor m) := ⟨fun x ↦ |x.scalar| + ‖x.vec‖⟩

theorem norm_def (x : SpinFactor m) : ‖x‖ = |x.scalar| + ‖x.vec‖ := rfl

/-- The spin-factor norm as an additive group norm. -/
noncomputable def addGroupNorm (m : ℕ) : AddGroupNorm (SpinFactor m) where
  toFun x := ‖x‖
  map_zero' := sorry
  add_le' := sorry
  neg' := sorry
  eq_zero_of_map_eq_zero' := sorry

noncomputable instance : NormedAddCommGroup (SpinFactor m) :=
  (addGroupNorm m).toNormedAddCommGroup

noncomputable instance : NormedSpace ℝ (SpinFactor m) where
  norm_smul_le := sorry

end SpinFactor

end AlmostIdempotent
