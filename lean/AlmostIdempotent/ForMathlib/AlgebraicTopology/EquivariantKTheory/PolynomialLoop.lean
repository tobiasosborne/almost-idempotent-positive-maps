/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.AlgebraicTopology.EquivariantKTheory.SignSymbol
public import AlmostIdempotent.ForMathlib.Analysis.Complex.Polynomial.UnitDiskFactor
public import Mathlib.Algebra.Polynomial.Expand
public import Mathlib.Algebra.Polynomial.Inductions

/-!
# Polynomial loops with monomial boundary values

## Implementation notes

Multiplication by an even power clears negative Laurent coefficients without changing
either grading. A common degree bound is needed for continuity of the finite-dimensional
quotients. No hypothesis about the leading coefficient is needed.
-/

@[expose] public section

namespace EquivariantKTheory

open Polynomial

/-- Polynomial-loop data on a closed polydisk with prescribed source and target signs. -/
@[ext] structure PolynomialLoop (d k : ℕ) (s t : Fin k → Bool) where
  /-- Matrix polynomial in the last complex coordinate. -/
  entry : (Fin d → ℂ) → Matrix (Fin k) (Fin k) ℂ[X]
  /-- Uniform degree bound on the disk. -/
  bound : ℕ
  /-- Half the power used to clear negative frequencies. -/
  shift : ℕ
  /-- Every entry has bounded degree. -/
  degree_le : ∀ x, ‖x‖ ≤ 1 → ∀ i j, (entry x i j).natDegree ≤ bound
  /-- Continuous coefficient functions. -/
  continuous_coeff : ∀ i j a, ContinuousOn (fun x => (entry x i j).coeff a)
    (Metric.closedBall 0 1)
  /-- The joint action negates both the parameter and the polynomial variable. -/
  equivariant : ∀ x, ‖x‖ ≤ 1 → ∀ i j z, (entry (-x) i j).eval (-z) =
    if t i = s j then (entry x i j).eval z else -(entry x i j).eval z
  /-- No determinant zero on the integration circle. -/
  det_ne_zero : ∀ x, ‖x‖ ≤ 1 → ∀ z : ℂ, ‖z‖ = 1 → ((entry x).det).eval z ≠ 0
  /-- Boundary loops are monomials times constant invertible matrices. -/
  boundary : ∀ x, ‖x‖ = 1 → ∃ A : Matrix (Fin k) (Fin k) ℂ, A.det ≠ 0 ∧
    ∀ i j, entry x i j = C (A i j) * X ^ (2 * shift)

/-- Compress an entry on invariant polynomial vectors, using the variable `u = z²`.
The column basis contributes `z^a` and the row basis contributes `z^b`. -/
noncomputable def invariantEntry (p : ℂ[X]) (a b : Bool) : ℂ[X] :=
  let q := p * X ^ a.toNat
  contract 2 (if b then q.divX else q)

/-- The central matrix of the polynomial morphism on invariant polynomial vectors. -/
noncomputable def PolynomialLoop.invariantMatrix {d k : ℕ} {s t : Fin k → Bool}
    (P : PolynomialLoop d k s t) : Matrix (Fin k) (Fin k) ℂ[X] :=
  fun i j => invariantEntry (P.entry 0 i j) (s j) (t i)

/-- Number of determinant zeros of the invariant-sector matrix in the open unit disk,
counted with algebraic multiplicity. -/
noncomputable def PolynomialLoop.invariantZeros {d k : ℕ} {s t : Fin k → Bool}
    (P : PolynomialLoop d k s t) : ℕ :=
  P.invariantMatrix.det.unitDiskRoots.card

/-- Flatten the last circle at the boundary, approximate uniformly by finite Fourier
series and clear negative powers. -/
theorem SignSymbol.exists_polynomialLoop {d k : ℕ} (S : SignSymbol (d + 1) k) :
    Nonempty (PolynomialLoop d k S.source S.target) := by
  sorry

end EquivariantKTheory
