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

## Implementation notes

The additive group and module are transferred through `equivProd`. The metric comes from
`addGroupNorm`, using the sum of the two component norms.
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

/-- The equivalence with `ℝ × ℝ^m` used to transfer the additive and module structure. -/
def equivProd (m : ℕ) : SpinFactor m ≃ ℝ × EuclideanSpace ℝ (Fin m) where
  toFun x := (x.scalar, x.vec)
  invFun p := ⟨p.1, p.2⟩

/-- The origin has both components zero. -/
instance : Zero (SpinFactor m) := ⟨⟨0, 0⟩⟩
/-- Addition is componentwise. -/
instance : Add (SpinFactor m) := ⟨fun x y ↦ ⟨x.scalar + y.scalar, x.vec + y.vec⟩⟩
/-- Negation is componentwise. -/
instance : Neg (SpinFactor m) := ⟨fun x ↦ ⟨-x.scalar, -x.vec⟩⟩
/-- Subtraction is componentwise. -/
instance : Sub (SpinFactor m) := ⟨fun x y ↦ ⟨x.scalar - y.scalar, x.vec - y.vec⟩⟩
/-- Natural multiples are taken componentwise. -/
instance : SMul ℕ (SpinFactor m) := ⟨fun k x ↦ ⟨k • x.scalar, k • x.vec⟩⟩
/-- Integer multiples are taken componentwise. -/
instance : SMul ℤ (SpinFactor m) := ⟨fun k x ↦ ⟨k • x.scalar, k • x.vec⟩⟩
/-- Real scalars act componentwise. -/
noncomputable instance : SMul ℝ (SpinFactor m) := ⟨fun t x ↦ ⟨t * x.scalar, t • x.vec⟩⟩

/-- The additive group structure transported from the product. -/
instance : AddCommGroup (SpinFactor m) :=
  Function.Injective.addCommGroup (equivProd m) (equivProd m).injective rfl (fun _ _ ↦ rfl)
    (fun _ ↦ rfl) (fun _ _ ↦ rfl) (fun _ _ ↦ rfl) (fun _ _ ↦ rfl)

/-- `equivProd` as an additive homomorphism. -/
def equivProdAddHom (m : ℕ) : SpinFactor m →+ ℝ × EuclideanSpace ℝ (Fin m) where
  toFun := equivProd m
  map_zero' := rfl
  map_add' _ _ := rfl

/-- The real module structure transported from the product. -/
noncomputable instance : Module ℝ (SpinFactor m) :=
  Function.Injective.module ℝ (equivProdAddHom m) (equivProd m).injective (fun _ _ ↦ rfl)

/-- The scalar part of zero. -/
@[simp] theorem zero_scalar : (0 : SpinFactor m).scalar = 0 := rfl
/-- The vector part of zero. -/
@[simp] theorem zero_vec : (0 : SpinFactor m).vec = 0 := rfl
/-- The scalar part of a sum. -/
@[simp] theorem add_scalar (x y : SpinFactor m) : (x + y).scalar = x.scalar + y.scalar := rfl
/-- The vector part of a sum. -/
@[simp] theorem add_vec (x y : SpinFactor m) : (x + y).vec = x.vec + y.vec := rfl
/-- The scalar part of a real scalar multiple. -/
@[simp] theorem smul_scalar (t : ℝ) (x : SpinFactor m) : (t • x).scalar = t * x.scalar := rfl
/-- The vector part of a real scalar multiple. -/
@[simp] theorem smul_vec (t : ℝ) (x : SpinFactor m) : (t • x).vec = t • x.vec := rfl

/-- The spin-factor (Jordan) product. -/
noncomputable instance : Mul (SpinFactor m) :=
  ⟨fun x y ↦ ⟨x.scalar * y.scalar + inner ℝ x.vec y.vec, x.scalar • y.vec + y.scalar • x.vec⟩⟩

/-- The unit `(1, 0)`. -/
instance : One (SpinFactor m) := ⟨⟨1, 0⟩⟩

/-- The scalar part of the Jordan product. -/
@[simp] theorem mul_scalar (x y : SpinFactor m) :
    (x * y).scalar = x.scalar * y.scalar + inner ℝ x.vec y.vec := rfl
/-- The vector part of the Jordan product. -/
@[simp] theorem mul_vec (x y : SpinFactor m) : (x * y).vec = x.scalar • y.vec + y.scalar • x.vec :=
  rfl
/-- The scalar part of the unit. -/
@[simp] theorem one_scalar : (1 : SpinFactor m).scalar = 1 := rfl
/-- The vector part of the unit. -/
@[simp] theorem one_vec : (1 : SpinFactor m).vec = 0 := rfl

/-- The spin-factor norm `|a| + ‖v‖`. -/
noncomputable instance : Norm (SpinFactor m) := ⟨fun x ↦ |x.scalar| + ‖x.vec‖⟩

/-- The spin-factor norm is the sum of the component norms. -/
theorem norm_def (x : SpinFactor m) : ‖x‖ = |x.scalar| + ‖x.vec‖ := rfl

/-- The spin-factor norm as an additive group norm. -/
noncomputable def addGroupNorm (m : ℕ) : AddGroupNorm (SpinFactor m) where
  toFun x := ‖x‖
  map_zero' := by simp [norm_def]
  add_le' x y := by
    simp only [norm_def, add_scalar, add_vec]
    rw [add_add_add_comm]
    exact add_le_add (abs_add_le _ _) (norm_add_le _ _)
  neg' x := by
    change |(-x.scalar)| + ‖-x.vec‖ = |x.scalar| + ‖x.vec‖
    rw [abs_neg, norm_neg]
  eq_zero_of_map_eq_zero' x h := by
    change |x.scalar| + ‖x.vec‖ = 0 at h
    obtain ⟨ha, hv⟩ := (add_eq_zero_iff_of_nonneg (abs_nonneg _) (norm_nonneg _)).mp h
    exact SpinFactor.ext (abs_eq_zero.mp ha) (norm_eq_zero.mp hv)

/-- The normed additive group for the sum norm. -/
noncomputable instance : NormedAddCommGroup (SpinFactor m) :=
  (addGroupNorm m).toNormedAddCommGroup

/-- The sum norm is homogeneous under real scaling. -/
noncomputable instance : NormedSpace ℝ (SpinFactor m) where
  norm_smul_le t x := by
    change |t * x.scalar| + ‖t • x.vec‖ ≤ ‖t‖ * (|x.scalar| + ‖x.vec‖)
    rw [abs_mul, norm_smul, Real.norm_eq_abs, mul_add]

end SpinFactor

end AlmostIdempotent
