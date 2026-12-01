/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.Normed.Module.Basic
public import Mathlib.Topology.Order.Basic

/-!
# Order-unit spaces with their order-unit norm

Mathlib has no order-unit spaces. This file records, as a `Prop`-valued predicate on a real
normed space that also carries a partial order, that the order is a closed vector-space order,
that `e` is an Archimedean order unit, and that the given norm *is* the order-unit norm
(Hanche-Olsen–Størmer 1.2.1; project `dictionary.tex`, "Order-unit space").

Keeping this a predicate (rather than a class carrying the norm) means the norm and the order
always come from the existing instances on the type (for example the subtype norm and order on a
subspace of `B(H)_sa`), so no competing instance is ever created.
-/

@[expose] public section

namespace AlmostIdempotent

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [PartialOrder A]

/-- `(A, ≤, e)` is an Archimedean order-unit space whose order is closed and whose norm is the
order-unit norm `‖x‖ = inf {t | -t e ≤ x ≤ t e}`. -/
structure IsOrderUnitNormed (e : A) : Prop where
  /-- The order is translation invariant. -/
  add_le_add_left : ∀ x y : A, x ≤ y → ∀ z, z + x ≤ z + y
  /-- The positive cone is closed under nonnegative scalars. -/
  smul_nonneg : ∀ (t : ℝ) (x : A), 0 ≤ t → 0 ≤ x → 0 ≤ t • x
  /-- The positive cone is closed. -/
  isClosed_nonneg : IsClosed {x : A | 0 ≤ x}
  /-- `e` is an order unit. -/
  exists_bound : ∀ x : A, ∃ t : ℝ, -(t • e) ≤ x ∧ x ≤ t • e
  /-- The order is Archimedean. -/
  archimedean : ∀ x : A, (∀ t : ℝ, 0 < t → x ≤ t • e) → x ≤ 0
  /-- The norm is the order-unit norm. -/
  norm_eq : ∀ x : A, ‖x‖ = sInf {t : ℝ | -(t • e) ≤ x ∧ x ≤ t • e}

end AlmostIdempotent
