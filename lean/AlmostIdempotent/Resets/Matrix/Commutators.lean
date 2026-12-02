/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Matrix.Actions
public import Mathlib.Analysis.Normed.Algebra.MatrixExponential

/-!
# Bounded logarithms of matrix conjugations

## Implementation notes

The bound is on ordinary associative commutators. The factor of four in the generator
of the conjugation action is accounted for when passing to Jordan multipliers.
-/

@[expose] public section

noncomputable section

open scoped Matrix
open Matrix NormedSpace

namespace AlmostIdempotent.N2

variable {K : Type} [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K] {n : ℕ}

/-- The associative skew-adjoint matrix generating a conjugation. -/
def commutatorLog (S : List (HermMat K n × HermMat K n)) : Matrix (Fin n) (Fin n) K :=
  (S.map fun ab ↦ ab.1.val * ab.2.val - ab.2.val * ab.1.val).sum

/-- A uniformly bounded commutator presentation up to equality of conjugation actions. -/
def BoundedMatrixLogs [TopologicalSpace K] [IsTopologicalRing K] [HermMat.StandardCase K n]
    (G : Set (HermMat K n ≃ₗ[ℝ] HermMat K n)) : Prop :=
  ∀ g ∈ G, ∃ S : List (HermMat K n × HermMat K n),
    (S.map fun ab ↦ ‖ab.1‖ * ‖ab.2‖).sum ≤ 50 ∧
    ∀ x, (g x).val = exp (commutatorLog S) * x.val * (exp (commutatorLog S))ᴴ

omit [Module ℝ K] [StarModule ℝ K] in
/-- The logarithm is skew-adjoint because each of its factors is Hermitian. -/
theorem commutatorLog_conjTranspose (S : List (HermMat K n × HermMat K n)) :
    (commutatorLog S)ᴴ = -commutatorLog S := by
  induction S with
  | nil => simp [commutatorLog]
  | cons ab S ih =>
    change (_ - _ + commutatorLog S)ᴴ = -(_ - _ + commutatorLog S)
    rw [conjTranspose_add, conjTranspose_sub, conjTranspose_mul, conjTranspose_mul,
      ab.1.isHermitian.eq, ab.2.isHermitian.eq, ih]
    abel

/-- All points of the exponential path of a commutator logarithm are unitary. -/
theorem commutatorLog_exp_mem {F : Type} [NormedRing F] [StarRing F] [ContinuousStar F]
    [NormedAlgebra ℝ F] [StarModule ℝ F] [CompleteSpace F]
    (S : List (HermMat F n × HermMat F n)) (t : ℝ) :
    exp (t • commutatorLog S) ∈ unitary _ := by
  let +nondep : NormedAlgebra ℚ F := .restrictScalars ℚ ℝ _
  let M := t • commutatorLog S
  have hm : Mᴴ = -M := by
    simp [M, conjTranspose_smul, commutatorLog_conjTranspose]
  change (exp M)ᴴ * exp M = 1 ∧ exp M * (exp M)ᴴ = 1
  rw [← exp_conjTranspose, hm, ← Matrix.exp_add_of_commute _ _ (Commute.neg_left (Commute.refl M)),
    ← Matrix.exp_add_of_commute _ _ (Commute.neg_right (Commute.refl M)), neg_add_cancel,
    add_neg_cancel, exp_zero]
  exact ⟨rfl, rfl⟩

/-- Conjugating every factor in a commutator logarithm preserves its total Jordan cost
and conjugates its exponential by the same unitary. -/
theorem conjugateCommutatorLog {F : Type} [NormedRing F] [StarRing F] [NormedAlgebra ℝ F]
    [NormedAlgebra ℚ F] [StarModule ℝ F] [CompleteSpace F] [HermMat.StandardCase F n]
    (V : unitary (Matrix (Fin n) (Fin n) F)) (S : List (HermMat F n × HermMat F n)) :
    ∃ S' : List (HermMat F n × HermMat F n),
      (S'.map fun ab ↦ ‖ab.1‖ * ‖ab.2‖).sum = (S.map fun ab ↦ ‖ab.1‖ * ‖ab.2‖).sum ∧
      exp (commutatorLog S') = V.val * exp (commutatorLog S) * V.val.conjTranspose := by
  let f := Unitary.conjStarAlgAut ℝ _ V
  let A := hermitianAction f
  let S' := S.map fun ab ↦ (A ab.1, A ab.2)
  have hsum : commutatorLog S' = f (commutatorLog S) := by
    simp only [S', commutatorLog, List.map_map, map_list_sum]
    congr 1
    apply List.map_congr_left
    rintro ⟨a,b⟩ _
    simp only [Function.comp_apply, map_sub, map_mul]
    rfl
  refine ⟨S', ?_, ?_⟩
  · simp [S', List.map_map, Function.comp_def, A, hermitianAction_norm]
  · rw [hsum]
    exact Matrix.exp_units_conj (Unitary.toUnits V) _

end AlmostIdempotent.N2
