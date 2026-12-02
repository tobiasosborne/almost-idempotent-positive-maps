/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.CStarAlgebra.Matrix
public import Mathlib.Data.Matrix.Block

/-!
# Matrix coordinates for the Pauli strings

## Implementation notes

The induction writes X and Y in off-diagonal blocks. Tensoring each old
generator by Z changes the sign of its lower diagonal block.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

open Matrix

/-- A Pauli system in matrix coordinates, including its vanishing diagonal. -/
structure PauliMatrices (ι α : Type*) [Fintype α] [DecidableEq α] where
  /-- The generator indexed by a column label. -/
  gen : ι → Matrix α α ℂ
  /-- Every generator is hermitian. -/
  herm : ∀ i, (gen i).IsHermitian
  /-- Every generator flips a bit. -/
  diag : ∀ i a, gen i a a = 0
  /-- The generators are involutions. -/
  square : ∀ i, gen i * gen i = 1
  /-- Distinct generators anticommute. -/
  anti : ∀ i j, i ≠ j → gen i * gen j = -(gen j * gen i)

/-- The off-diagonal X and Y blocks and the Z-twisted old generators. -/
noncomputable def pauliBlock {ι α : Type*} [Fintype α] [DecidableEq α]
    (p : PauliMatrices ι α) : Fin 2 ⊕ ι → Matrix (α ⊕ α) (α ⊕ α) ℂ
  | .inl i => if i = 0 then fromBlocks 0 1 1 0
    else fromBlocks 0 (-(Complex.I • 1)) (Complex.I • 1) 0
  | .inr i => fromBlocks (p.gen i) 0 0 (-(p.gen i))

/-- Tensoring by one qubit adds exactly two anticommuting symmetries. -/
noncomputable def PauliMatrices.double {ι α : Type*} [Fintype α] [DecidableEq α]
    (p : PauliMatrices ι α) : PauliMatrices (Fin 2 ⊕ ι) (α ⊕ α) where
  gen := pauliBlock p
  diag := by
    rintro (i | j) (a | a)
    all_goals first
      | (fin_cases i <;> simp [pauliBlock, fromBlocks])
      | simp [pauliBlock, fromBlocks, p.diag]
  herm := by
    rintro (i | j)
    · fin_cases i <;> simp [IsHermitian, pauliBlock, fromBlocks_conjTranspose, conjTranspose_smul]
    · simp [IsHermitian, pauliBlock, fromBlocks_conjTranspose, (p.herm j).eq]
  square := by
    rintro (i | j)
    · fin_cases i <;> simp [pauliBlock, fromBlocks_multiply, smul_smul]
    · simp [pauliBlock, fromBlocks_multiply, p.square]
  anti := by
    rintro (i | j) (i' | j') h
    · fin_cases i <;> fin_cases i' <;>
        simp_all [pauliBlock, fromBlocks_multiply, fromBlocks_neg]
    · fin_cases i <;> simp [pauliBlock, fromBlocks_multiply, fromBlocks_neg]
    · fin_cases i' <;> simp [pauliBlock, fromBlocks_multiply, fromBlocks_neg]
    · have h' : j ≠ j' := fun hh ↦ h (congrArg Sum.inr hh)
      simp [pauliBlock, fromBlocks_multiply, fromBlocks_neg, p.anti j j' h']

/-- Relabel the generators and the matrix coordinates by finite equivalences. -/
noncomputable def PauliMatrices.relabel {ι α ι' α' : Type*}
    [Fintype α] [DecidableEq α] [Fintype α'] [DecidableEq α'] (p : PauliMatrices ι α)
    (e : ι' ≃ ι) (f : α ≃ α') : PauliMatrices ι' α' where
  gen i := reindexStarAlgEquiv ℂ ℂ f (p.gen (e i))
  herm i := by
    change IsSelfAdjoint (reindexStarAlgEquiv ℂ ℂ f _)
    exact (show IsSelfAdjoint (p.gen (e i)) from p.herm _).map _
  diag i a := p.diag _ _
  square i := by rw [← map_mul, p.square, map_one]
  anti i j h := by rw [← map_mul, ← map_mul, p.anti _ _ (e.injective.ne h), map_neg]

/-- Iterating the block construction gives the standard Pauli dimension. -/
noncomputable def pauliMatrices (k : ℕ) : PauliMatrices (Fin (2 * k)) (Fin (2 ^ k)) := by
  induction k with
  | zero =>
    exact { gen := fun i ↦ Fin.elim0 i
            herm := fun i ↦ Fin.elim0 i
            diag := fun i ↦ Fin.elim0 i
            square := fun i ↦ Fin.elim0 i
            anti := fun i ↦ Fin.elim0 i }
  | succ k p =>
    exact p.double.relabel ((finCongr (by omega)).trans finSumFinEquiv.symm)
      (finSumFinEquiv.trans (finCongr (by rw [pow_succ]; omega)))

end AlmostIdempotent.SideResult
