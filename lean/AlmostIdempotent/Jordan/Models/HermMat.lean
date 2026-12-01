/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.JordanNorm
public import AlmostIdempotent.Jordan.Models.Octonion
public import AlmostIdempotent.ForMathlib.Quaternion
public import Mathlib.LinearAlgebra.Matrix.Hermitian
public import Mathlib.Analysis.Normed.Group.Seminorm
public import Mathlib.Analysis.Normed.Module.Basic
public import Mathlib.Analysis.Complex.Basic

/-!
# Hermitian matrices as Jordan algebras

`HermMat 𝕜 n` is the space of hermitian `n × n` matrices over a star ring `𝕜` with the Jordan
product `x ∘ y = (x y + y x) / 2` and unit the identity matrix. For `𝕜 = ℝ, ℂ, ℍ[ℝ]` (any `n`)
and `𝕜 = 𝕆` with `n = 3` (the Albert algebra) this is a JB-algebra with the order-unit norm
`jordanNorm`; this is recorded by the closed inductive class `HermMat.StandardCase`, which gates the norm
instances.

`HermMat` is its own structure, not `selfAdjoint (Matrix _ _ 𝕜)`: Mathlib's matrix norms and
matrix order are scoped, and the Jordan product is not the matrix product, so a wrapper type
carries exactly one product, one norm and one order.

## Interface status
The instance proofs marked `sorry` are interface obligations listed in `lean/STATUS.md`.
-/

@[expose] public section

open scoped Quaternion

namespace AlmostIdempotent

/-- Hermitian `n × n` matrices over `𝕜`. -/
@[ext]
structure HermMat (𝕜 : Type*) [Star 𝕜] (n : ℕ) where
  /-- The underlying matrix. -/
  val : Matrix (Fin n) (Fin n) 𝕜
  /-- It is hermitian. -/
  isHermitian : val.IsHermitian

/-- The Albert algebra `H₃(𝕆)`. -/
abbrev Albert : Type := HermMat Octonion 3

namespace HermMat

variable {𝕜 : Type*} {n : ℕ}

section Additive

variable [AddCommGroup 𝕜] [StarAddMonoid 𝕜]

theorem val_injective : Function.Injective (val : HermMat 𝕜 n → Matrix (Fin n) (Fin n) 𝕜) :=
  fun _ _ h ↦ HermMat.ext h

instance : Zero (HermMat 𝕜 n) := ⟨⟨0, Matrix.isHermitian_zero⟩⟩
instance : Add (HermMat 𝕜 n) := ⟨fun x y ↦ ⟨x.val + y.val, x.isHermitian.add y.isHermitian⟩⟩
instance : Neg (HermMat 𝕜 n) := ⟨fun x ↦ ⟨-x.val, x.isHermitian.neg⟩⟩
instance : Sub (HermMat 𝕜 n) := ⟨fun x y ↦ ⟨x.val - y.val, x.isHermitian.sub y.isHermitian⟩⟩
instance : SMul ℕ (HermMat 𝕜 n) :=
  ⟨fun k x ↦ ⟨k • x.val, by rw [Matrix.IsHermitian, Matrix.conjTranspose_nsmul, x.isHermitian.eq]⟩⟩
instance : SMul ℤ (HermMat 𝕜 n) :=
  ⟨fun k x ↦ ⟨k • x.val, by rw [Matrix.IsHermitian, Matrix.conjTranspose_zsmul, x.isHermitian.eq]⟩⟩
instance : AddCommGroup (HermMat 𝕜 n) :=
  Function.Injective.addCommGroup val val_injective rfl (fun _ _ ↦ rfl)
    (fun _ ↦ rfl) (fun _ _ ↦ rfl) (fun _ _ ↦ rfl) (fun _ _ ↦ rfl)

variable (𝕜 n) in
/-- `val` as an additive homomorphism. -/
def valAddHom : HermMat 𝕜 n →+ Matrix (Fin n) (Fin n) 𝕜 where
  toFun := val
  map_zero' := rfl
  map_add' _ _ := rfl

variable [Module ℝ 𝕜] [StarModule ℝ 𝕜]

instance : SMul ℝ (HermMat 𝕜 n) :=
  ⟨fun t x ↦ ⟨t • x.val, by
    rw [Matrix.IsHermitian, Matrix.conjTranspose_smul, x.isHermitian.eq, star_trivial]⟩⟩

instance : Module ℝ (HermMat 𝕜 n) :=
  Function.Injective.module ℝ (valAddHom 𝕜 n) val_injective (fun _ _ ↦ rfl)

@[simp] theorem add_val (x y : HermMat 𝕜 n) : (x + y).val = x.val + y.val := rfl
@[simp] theorem sub_val (x y : HermMat 𝕜 n) : (x - y).val = x.val - y.val := rfl
@[simp] theorem neg_val (x : HermMat 𝕜 n) : (-x).val = -x.val := rfl
@[simp] theorem zero_val : (0 : HermMat 𝕜 n).val = 0 := rfl
@[simp] theorem smul_val (t : ℝ) (x : HermMat 𝕜 n) : (t • x).val = t • x.val := rfl

end Additive

section Product

variable [NonAssocRing 𝕜] [StarRing 𝕜] [Module ℝ 𝕜] [StarModule ℝ 𝕜]

/-- The Jordan product `x ∘ y = (x y + y x) / 2`. -/
noncomputable instance : Mul (HermMat 𝕜 n) :=
  ⟨fun x y ↦ ⟨(2⁻¹ : ℝ) • (x.val * y.val + y.val * x.val), by
    rw [Matrix.IsHermitian, Matrix.conjTranspose_smul, Matrix.conjTranspose_add,
      Matrix.conjTranspose_mul, Matrix.conjTranspose_mul, x.isHermitian.eq, y.isHermitian.eq,
      star_trivial, add_comm]⟩⟩

/-- The identity matrix. -/
instance : One (HermMat 𝕜 n) := ⟨⟨1, Matrix.isHermitian_one⟩⟩

@[simp] theorem mul_val (x y : HermMat 𝕜 n) :
    (x * y).val = (2⁻¹ : ℝ) • (x.val * y.val + y.val * x.val) := rfl
@[simp] theorem one_val : (1 : HermMat 𝕜 n).val = 1 := rfl

/-- The norm of a hermitian matrix: the order-unit norm for the cone of squares. -/
noncomputable instance : Norm (HermMat 𝕜 n) := ⟨jordanNorm⟩

theorem norm_def (x : HermMat 𝕜 n) : ‖x‖ = jordanNorm x := rfl

/-- The four standard hermitian models: `𝕜 = ℝ, ℂ, ℍ[ℝ]` with any `n`, and `𝕜 = 𝕆` with
`n = 3`. A closed inductive proposition, indexing the scalar type together with all its
operations, so that proofs can eliminate it by cases (a `Prop` class with a trivial field would
also admit degenerate coefficient structures, e.g. dual numbers, where `jordanNorm` is not a
norm). -/
class inductive StandardCase : (𝕜 : Type) → [NonAssocRing 𝕜] → [StarRing 𝕜] → [Module ℝ 𝕜] →
    [StarModule ℝ 𝕜] → ℕ → Prop where
  /-- Real symmetric matrices of every size. -/
  | real (n : ℕ) : StandardCase ℝ n
  /-- Complex hermitian matrices of every size. -/
  | complex (n : ℕ) : StandardCase ℂ n
  /-- Quaternionic hermitian matrices of every size. -/
  | quaternion (n : ℕ) : StandardCase ℍ[ℝ] n
  /-- The Albert algebra. -/
  | albert : StandardCase Octonion 3

attribute [instance] StandardCase.real StandardCase.complex StandardCase.quaternion
  StandardCase.albert



/-- `jordanNorm` as an additive group norm, in the JB cases. -/
noncomputable def addGroupNorm (𝕜 : Type) [NonAssocRing 𝕜] [StarRing 𝕜]
    [Module ℝ 𝕜] [StarModule ℝ 𝕜] (n : ℕ) [StandardCase 𝕜 n] : AddGroupNorm (HermMat 𝕜 n) where
  toFun x := ‖x‖
  map_zero' := sorry
  add_le' := sorry
  neg' := sorry
  eq_zero_of_map_eq_zero' := sorry

noncomputable instance {𝕜 : Type} [NonAssocRing 𝕜] [StarRing 𝕜] [Module ℝ 𝕜] [StarModule ℝ 𝕜]
    [StandardCase 𝕜 n] : NormedAddCommGroup (HermMat 𝕜 n) :=
  (addGroupNorm 𝕜 n).toNormedAddCommGroup

noncomputable instance {𝕜 : Type} [NonAssocRing 𝕜] [StarRing 𝕜] [Module ℝ 𝕜] [StarModule ℝ 𝕜]
    [StandardCase 𝕜 n] : NormedSpace ℝ (HermMat 𝕜 n) where
  norm_smul_le := sorry

end Product

end HermMat

end AlmostIdempotent
