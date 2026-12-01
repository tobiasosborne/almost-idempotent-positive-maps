/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Analysis.Complex.Polynomial.UnitDiskFactor
public import AlmostIdempotent.ForMathlib.RingTheory.Polynomial.CoprimeFactors
public import Mathlib.LinearAlgebra.Matrix.Determinant.Basic

/-!
# Continuity of the interior part of a polynomial determinant

## Implementation notes

Matrix entries have a uniform degree bound. Their leading coefficients can vanish
at individual parameters. The degree of the interior factor takes values in the
discrete natural numbers.
-/

@[expose] public section

namespace Polynomial

/-- In a bounded-degree continuous family of polynomial matrices invertible on the
unit circle, the interior determinant factor has locally constant degree and
continuous coefficients. -/
theorem continuousOn_unitDiskFactor_det {Y : Type*} [TopologicalSpace Y] {s : Set Y}
    {k b : ℕ} (M : Y → Matrix (Fin k) (Fin k) ℂ[X])
    (hdeg : ∀ x ∈ s, ∀ i j, (M x i j).natDegree ≤ b)
    (hc : ∀ i j a, ContinuousOn (fun x => (M x i j).coeff a) s)
    (hu : ∀ x ∈ s, ∀ z : ℂ, ‖z‖ = 1 → (M x).det.eval z ≠ 0) :
    ContinuousOn (fun x => (M x).det.unitDiskRoots.card) s ∧
    ∀ a, ContinuousOn (fun x => (M x).det.unitDiskFactor.coeff a) s := by
  sorry

end Polynomial
