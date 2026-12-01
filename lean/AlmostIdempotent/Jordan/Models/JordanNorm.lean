/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Order.ConditionallyCompleteLattice.Basic
public import Mathlib.Algebra.Order.Archimedean.Real.Basic

/-!
# The order-unit norm of a unital Jordan algebra

For a unital algebra `J` over `ℝ` (no associativity assumed), `jordanNorm x` is the order-unit
norm of `x` for the cone of squares: the infimum of the `t ≥ 0` such that `t • 1 - x` and
`t • 1 + x` are both squares. For a finite-dimensional formally real Jordan algebra this is its
unique JB-norm (Hanche-Olsen–Størmer 3.3.10 and §3.1); it is the norm of every concrete model
algebra of the project except the spin factors, whose norm `|a| + ‖v‖` is defined directly
(and agrees with this one).

This is a definition only; its properties are proved in the Jordan library.
-/

@[expose] public section

namespace AlmostIdempotent

/-- The order-unit norm for the cone of squares of a unital real algebra. -/
noncomputable def jordanNorm {J : Type*} [Mul J] [One J] [Add J] [Sub J] [SMul ℝ J] (x : J) : ℝ :=
  sInf {t : ℝ | 0 ≤ t ∧ (∃ a : J, t • (1 : J) - x = a * a) ∧ ∃ b : J, t • (1 : J) + x = b * b}

end AlmostIdempotent
