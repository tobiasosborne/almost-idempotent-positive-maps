/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.Complex.Basic
public import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
public import Mathlib.Topology.Instances.Matrix

/-!
# Equivariant matrix symbols on complex sign representations

## Implementation notes

The parameter disk has the sup norm on complex coordinates. Each Boolean grading
lists the negative characters of the order-two group in a diagonal basis.
-/

@[expose] public section

namespace EquivariantKTheory

/-- Difference of negative-character multiplicities in two diagonal representations. -/
def signWeight {k : ℕ} (source target : Fin k → Bool) : ℤ :=
  (Finset.univ.filter (fun j => source j = true)).card -
    ((Finset.univ.filter (fun i => target i = true)).card : ℤ)

/-- A morphism between two constant graded bundles, invertible on the boundary of
the polydisk. The involution on the parameter space is simultaneous negation. -/
@[ext] structure SignSymbol (d k : ℕ) where
  /-- Grading on columns. -/
  source : Fin k → Bool
  /-- Grading on rows. -/
  target : Fin k → Bool
  /-- Matrix in the chosen bases. Only values on the closed polydisk are used. -/
  matrix : (Fin d → ℂ) → Matrix (Fin k) (Fin k) ℂ
  /-- Continuity on the closed polydisk. -/
  continuousOn : ContinuousOn matrix (Metric.closedBall 0 1)
  /-- Entries change sign precisely between different characters. -/
  equivariant : ∀ x, ‖x‖ ≤ 1 → ∀ i j, matrix (-x) i j =
    if target i = source j then matrix x i j else -matrix x i j
  /-- Invertibility along the boundary. -/
  det_ne_zero : ∀ x, ‖x‖ = 1 → (matrix x).det ≠ 0

/-- Coefficient of the sign character in the virtual source minus target. -/
def SignSymbol.weight {d k : ℕ} (S : SignSymbol d k) : ℤ := signWeight S.source S.target

end EquivariantKTheory
