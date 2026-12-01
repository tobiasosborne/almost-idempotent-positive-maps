/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Quaternion
public import Mathlib.LinearAlgebra.Matrix.Hermitian
public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic

/-!
# Spectral theorems for quaternionic matrices

Hermitian quaternionic matrices are unitarily diagonalizable with real eigenvalues, and
quaternionic unitary matrices are unitarily diagonalizable with eigenvalues `cos θ + i sin θ`
in the fixed complex slice `ℂ = ℝ + ℝ i ⊂ ℍ` (Loring, arXiv:1107.0500, Cor. 2.6 via Thm 2.4;
local copy refs/loring-1107.0500/; Wiegmann 1955, refs/wiegmann-1955/). Mathlib's matrix
spectral theorem assumes an `RCLike` field and does not cover `ℍ[ℝ]`.

Suggested route: realise `ℍⁿ` as `ℂ²ⁿ` with the commuting antiunitary `J`, take a complex
eigenvector of the complex realisation, split off its quaternionic line and induct.

## Interface status
Statements fixed by the orchestrator; proofs are literature-input obligations.
-/

@[expose] public section

open scoped Quaternion

namespace AlmostIdempotent.Inputs

/-- A quaternionic matrix is unitary. -/
def IsQuatUnitary {n : ℕ} (U : Matrix (Fin n) (Fin n) ℍ[ℝ]) : Prop :=
  U * U.conjTranspose = 1 ∧ U.conjTranspose * U = 1

/-- **Hermitian quaternionic matrices are unitarily diagonalizable with real eigenvalues.** -/
theorem quat_hermitian_diagonalize {n : ℕ} (x : Matrix (Fin n) (Fin n) ℍ[ℝ])
    (hx : x.IsHermitian) :
    ∃ (Q : Matrix (Fin n) (Fin n) ℍ[ℝ]) (l : Fin n → ℝ), IsQuatUnitary Q ∧
      Q.conjTranspose * x * Q = Matrix.diagonal (fun j ↦ (l j : ℍ[ℝ])) := by
  sorry

/-- **Quaternionic unitary matrices are unitarily diagonalizable** with eigenvalues
`cos θⱼ + i sin θⱼ`, `θⱼ ∈ [-π, π]`. -/
theorem quat_unitary_diagonalize {n : ℕ} (U : Matrix (Fin n) (Fin n) ℍ[ℝ])
    (hU : IsQuatUnitary U) :
    ∃ (Q : Matrix (Fin n) (Fin n) ℍ[ℝ]) (θ : Fin n → ℝ), IsQuatUnitary Q ∧
      (∀ j, |θ j| ≤ Real.pi) ∧
      Q.conjTranspose * U * Q =
        Matrix.diagonal (fun j ↦ (⟨Real.cos (θ j), Real.sin (θ j), 0, 0⟩ : ℍ[ℝ])) := by
  sorry

end AlmostIdempotent.Inputs
