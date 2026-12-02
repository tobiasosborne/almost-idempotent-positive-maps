/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.AlgebraicTopology.EquivariantKTheory.SignSymbol
public import Mathlib.LinearAlgebra.Matrix.ConjTranspose

/-!
# Clutching the boundary and central fibers of a projection field

## Implementation notes

Constant coordinate frames at the center and over the boundary suffice. Each frame
has homogeneous columns. The ranks of the two gradings can differ.
-/

@[expose] public section

namespace EquivariantKTheory

/-- An orthonormal frame of homogeneous vectors in a graded complex coordinate space. -/
@[ext] structure GradedFrame {n : ℕ} (ambient : Fin n → Bool) (k : ℕ) where
  /-- Grading on the abstract fiber. -/
  grade : Fin k → Bool
  /-- The frame vectors are the columns. -/
  basisMatrix : Matrix (Fin n) (Fin k) ℂ
  /-- Orthonormal columns. -/
  orthonormal : basisMatrix.conjTranspose * basisMatrix = 1
  /-- Each column lies in the prescribed character summand. -/
  homogeneous : ∀ i j, ambient i ≠ grade j → basisMatrix i j = 0

/-- Constant orthogonal projection onto a frame's column span. -/
noncomputable def GradedFrame.projection {n k : ℕ} {a : Fin n → Bool} (F : GradedFrame a k) :=
  F.basisMatrix * F.basisMatrix.conjTranspose

/-- A continuous family of graded-equivariant orthogonal projections on a polydisk. -/
@[ext] structure DiskProjection (d n : ℕ) (ambient : Fin n → Bool) where
  /-- Ambient endomorphism at a parameter. -/
  matrix : (Fin d → ℂ) → Matrix (Fin n) (Fin n) ℂ
  /-- Continuity of the ambient endomorphisms. -/
  continuousOn : ContinuousOn matrix (Metric.closedBall 0 1)
  /-- Orthogonal projections are self-adjoint. -/
  selfAdjoint : ∀ x, ‖x‖ ≤ 1 → (matrix x).conjTranspose = matrix x
  /-- Projection identity. -/
  idempotent : ∀ x, ‖x‖ ≤ 1 → matrix x * matrix x = matrix x
  /-- Compatibility with the order-two group action. -/
  equivariant : ∀ x, ‖x‖ ≤ 1 → ∀ i j, matrix (-x) i j =
    if ambient i = ambient j then matrix x i j else -matrix x i j

/-- Parallel transport along radial segments compares the two frames by an invertible
boundary symbol. The adjoint gives the orientation from boundary to center. -/
theorem DiskProjection.exists_symbol {d n k : ℕ} {a : Fin n → Bool} (P : DiskProjection d n a)
    (center boundary : GradedFrame a k) (hc : P.matrix 0 = center.projection)
    (hb : ∀ x, ‖x‖ = 1 → P.matrix x = boundary.projection) :
    ∃ T : SignSymbol d k, T.source = boundary.grade ∧ T.target = center.grade := by
  sorry

end EquivariantKTheory
