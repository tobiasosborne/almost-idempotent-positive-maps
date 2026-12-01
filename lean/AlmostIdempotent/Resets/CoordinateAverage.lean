/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.PowerCalculus

/-!
# Polynomial correction and sign averaging (t2-reset-linf 1–2)

The local lemma needs only the algebra on the cells. Pulling back the domain by a partition
recovers the restriction map used in the orbit average.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Analytic hypotheses for local corrections; the map can lack a lower norm bound
(t2-reset-linf 1). -/
structure CoordinateInput {r : ℕ} (m : Product A) (e : A) (f : Diag r →ₗ[ℝ] A)
    (d η : ℝ) : Prop extends PowerInput m e η where
  /-- Unitality of the possibly unfaithful local map. -/
  unital : f 1 = e
  /-- Size of the local map. -/
  mapBound : ∀ x, ‖f x‖ ≤ 5 * ‖x‖
  /-- Input product defect. -/
  defect : ∀ x y, ‖m (f x) (f y) - f (x * y)‖ ≤ d * ‖x‖ * ‖y‖
  /-- Smallness required for the local estimates. -/
  small : 0 ≤ min d η ∧ max d η ≤ cellRadius

variable {r : ℕ} {m : Product A} {e : A} {f : Diag r →ₗ[ℝ] A} {d η : ℝ}

/-- Hermite interpolation in at most eight cells (t2-reset-linf 1.2–5). -/
theorem correctCells (H : CoordinateInput m e f d η) (hr : r ≤ 8) :
    ∃ g : Diag r →ₗ[ℝ] A, g 1 = e ∧ (∀ x, ‖g x - f x‖ ≤ cellMove * d * ‖x‖) ∧
      (∀ x y, ‖m (g x) (g y) - g (x * y)‖ ≤ cellDefect * (d ^ 2 + η) * ‖x‖ * ‖y‖) ∧
      ∀ x y z, ‖m (g x) (m (g y) z) - m (g y) (m (g x) z)‖ ≤
        cellDefect * η * ‖x‖ * ‖y‖ * ‖z‖ := by
  sorry

/-- Sign-orbit average over the unrestricted coordinate algebra (t2-reset-linf 2). -/
theorem averageCells (H : CoordinateInput m e f d η) :
    ∃ g : Diag r →ₗ[ℝ] A, g 1 = e ∧ (∀ x, ‖g x - f x‖ ≤ averageMove * d * ‖x‖) ∧
      ∀ x y, ‖m (g x) (g y) - g (x * y)‖ ≤ averageDefect * (d ^ 2 + η) * ‖x‖ * ‖y‖ := by
  sorry

end AlmostIdempotent.N2
