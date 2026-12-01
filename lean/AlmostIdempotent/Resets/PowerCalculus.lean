/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.ClassUnit
public import Mathlib.Algebra.Polynomial.Degree.Defs

/-!
# Polynomial calculus for a small generator (t2-reset-linf 1.1–3)

Powers have the parenthesization of iterated left multiplication. Coefficient norms are finite sums.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Evaluation with the specified left powers (t2-reset-linf 1.3). -/
noncomputable def polyValue (m : Product A) (e u : A) (p : Polynomial ℝ) : A :=
  ∑ j ∈ p.support, p.coeff j • ((m u) ^ j) e

/-- Coefficient one-norm from the power estimates (t2-reset-linf 1.3). -/
noncomputable def coefficientSum (p : Polynomial ℝ) : ℝ := ∑ j ∈ p.support, |p.coeff j|

/-- Analytic hypotheses for the unital power recurrence (t2-reset-linf 1.1). -/
structure PowerInput (m : Product A) (e : A) (η : ℝ) : Prop where
  /-- Nonnegative residual parameter. -/
  nonneg : 0 ≤ η
  /-- Exact unit for the chosen product. -/
  unit : UnitAction m e
  /-- Size of the unit. -/
  normUnit : ‖e‖ ≤ 2
  /-- Symmetry of the multiplication. -/
  comm : ∀ x y, m x y = m y x
  /-- Crude product estimate in the original norm. -/
  bounded : ∀ x y, ‖m x y‖ ≤ 2 * ‖x‖ * ‖y‖
  /-- Bound on the cubic commutator. -/
  jordan : ∀ x y, ‖m x (m (m x x) y) - m (m x x) (m x y)‖ ≤ η * ‖x‖ ^ 3 * ‖y‖

/-- Commutator recurrence for iterated powers of a small element (t2-reset-linf 1.2). -/
theorem powerCommutators {m : Product A} {e u : A} {η : ℝ} (H : PowerInput m e η)
    (hu : ‖u‖ ≤ 1 / 4) (i j : ℕ) (x : A) :
    let T := fun k : ℕ ↦ m (((m u) ^ k) e)
    ‖(T i * T j - T j * T i) x‖ ≤ powerGrowth ^ (i + j) * η * ‖x‖ := by
  sorry

/-- Approximate multiplication of bounded-degree power polynomials (t2-reset-linf 1.3). -/
theorem polyProduct {m : Product A} {e u : A} {η : ℝ} (H : PowerInput m e η)
    (hu : ‖u‖ ≤ 1 / 4) (p q : Polynomial ℝ) (hp : p.natDegree ≤ 32) (hq : q.natDegree ≤ 32) :
    ‖m (polyValue m e u p) (polyValue m e u q) - polyValue m e u (p * q)‖ ≤
      powerProductBound * η * coefficientSum p * coefficientSum q := by
  sorry

end AlmostIdempotent.N2
