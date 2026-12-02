/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Special
public import Mathlib.Data.Matrix.Block
public import Mathlib.LinearAlgebra.Matrix.Hermitian

/-!
# Finite complex matrix representations of real Jordan algebras

## Implementation notes

The matrix index type is retained so that binary and dependent products are represented on
sum and sigma types, including empty index types.
-/

@[expose] public section

noncomputable section

namespace AlmostIdempotent

open Matrix

/-- An injective unital Jordan representation by Hermitian complex matrices. -/
structure MatrixRepresentation (A : Type*) [AddCommGroup A] [Module ℝ A] [Mul A] [One A] where
  /-- Index type for the complex matrix rows and columns. -/
  Index : Type
  /-- The representation has finite degree. -/
  [finiteIndex : Fintype Index]
  /-- Coordinate equality for the matrix identity. -/
  [decIndex : DecidableEq Index]
  /-- Real-linear assignment of matrices. -/
  toLinearMap : A →ₗ[ℝ] Matrix Index Index ℂ
  /-- Matrices distinguish all elements of the domain. -/
  injective : Function.Injective toLinearMap
  /-- Every image is Hermitian. -/
  hermitian : ∀ x, (toLinearMap x).IsHermitian
  /-- The unit maps to the identity matrix. -/
  map_one : toLinearMap 1 = 1
  /-- The given product is represented by symmetrization. -/
  map_mul : ∀ x y, toLinearMap (x * y) = symmProduct (toLinearMap x) (toLinearMap y)

attribute [instance] MatrixRepresentation.finiteIndex MatrixRepresentation.decIndex

namespace MatrixRepresentation

/-- Block representation of a binary product. -/
def prod {A B : Type*} [AddCommGroup A] [Module ℝ A] [Mul A] [One A]
    [AddCommGroup B] [Module ℝ B] [Mul B] [One B]
    (p : MatrixRepresentation A) (q : MatrixRepresentation B) : MatrixRepresentation (A × B) where
  Index := p.Index ⊕ q.Index
  toLinearMap := {
    toFun := fun x => fromBlocks (p.toLinearMap x.1) 0 0 (q.toLinearMap x.2)
    map_add' := fun x y => by simp [fromBlocks_add]
    map_smul' := fun t x => by simp [fromBlocks_smul] }
  injective := by
    intro x y h
    obtain ⟨hl, _, _, hr⟩ := fromBlocks_inj.mp h
    exact Prod.ext (p.injective hl) (q.injective hr)
  hermitian := fun x => (p.hermitian x.1).fromBlocks (by simp) (q.hermitian x.2)
  map_one := by simp [p.map_one, q.map_one]
  map_mul := fun x y => by
    simp [p.map_mul, q.map_mul, symmProduct, fromBlocks_multiply, fromBlocks_smul, fromBlocks_add]

/-- Block representation of a finite dependent product. -/
def pi {ι : Type} [Fintype ι] [DecidableEq ι] {A : ι → Type*}
    [∀ i, AddCommGroup (A i)] [∀ i, Module ℝ (A i)] [∀ i, Mul (A i)] [∀ i, One (A i)]
    (p : ∀ i, MatrixRepresentation (A i)) : MatrixRepresentation (∀ i, A i) where
  Index := Σ i, (p i).Index
  toLinearMap := {
    toFun := fun x => blockDiagonal' fun i => (p i).toLinearMap (x i)
    map_add' := fun x y => by
      simp only [Pi.add_apply, map_add]
      exact blockDiagonal'_add (fun i => (p i).toLinearMap (x i)) fun i => (p i).toLinearMap (y i)
    map_smul' := fun t x => by
      simp only [Pi.smul_apply, map_smul, RingHom.id_apply]
      exact blockDiagonal'_smul (α := ℂ) (R := ℝ) t fun i => (p i).toLinearMap (x i) }
  injective := by
    intro x y h
    have h' : (blockDiagonal' fun i => (p i).toLinearMap (x i)) =
        blockDiagonal' fun i => (p i).toLinearMap (y i) := h
    exact funext fun i => (p i).injective (congrFun (blockDiagonal'_injective h') i)
  hermitian := fun x => isHermitian_blockDiagonal'_iff.2 fun i => (p i).hermitian (x i)
  map_one := by
    change (blockDiagonal' fun i => (p i).toLinearMap 1) = 1
    simp only [(p _).map_one]
    exact blockDiagonal'_one
  map_mul := fun x y => by
    change (blockDiagonal' fun i => (p i).toLinearMap (x i * y i)) =
      symmProduct (blockDiagonal' fun i => (p i).toLinearMap (x i))
        (blockDiagonal' fun i => (p i).toLinearMap (y i))
    simp only [(p _).map_mul, symmProduct]
    rw [← blockDiagonal'_mul, ← blockDiagonal'_mul, ← blockDiagonal'_add,
      ← blockDiagonal'_smul (α := ℂ) (R := ℝ)]
    rfl

/-- A zero-dimensional unital algebra acts on the zero-dimensional complex space. -/
def trivial (A : Type*) [AddCommGroup A] [Module ℝ A] [Mul A] [One A] [Subsingleton A] :
    MatrixRepresentation A where
  Index := Fin 0
  toLinearMap := 0
  injective := fun _ _ _ => Subsingleton.elim _ _
  hermitian := fun _ => Matrix.isHermitian_zero
  map_one := Subsingleton.elim _ _
  map_mul := fun _ _ => Subsingleton.elim _ _

end MatrixRepresentation
end AlmostIdempotent
