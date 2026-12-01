/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.OrderUnit.Defs
public import Mathlib.Analysis.Normed.Module.FiniteDimension

/-!
# Approximate JB-algebras, approximate inclusions and isomorphisms

The definitions of `dictionary.tex`, section "Approximate objects".

All approximate structures are *predicates on an explicit product*: the product is a real
bilinear map `m : A →ₗ[ℝ] A →ₗ[ℝ] A` (or, for approximate inclusions, a plain function), never a
`Mul` instance. The same carrier routinely carries several products (the original one, the
unit-exactified one, corner products, transported products), and explicit data keeps them apart.

## Main definitions

* `IsNormApproxJB ε m e`: the norm-only `ε`-JB-algebra (the class of the structure theorem N2).
* `IsOrderedApproxJB ε m e`: the ordered `ε`-JB-algebra (the output of N1).
* `IsApproxIncl δ mJ eJ mA eA v`: `v` is a `δ`-inclusion; with `v` a linear equivalence it is a
  `δ`-isomorphism.
-/

@[expose] public section

namespace AlmostIdempotent

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- The *norm-only `ε`-JB-algebra* of `dictionary.tex`: a finite-dimensional real Banach space
with a commutative bilinear product `m` and an approximate unit `e` satisfying the JB-algebra
axioms up to `ε`. -/
structure IsNormApproxJB (ε : ℝ) (m : A →ₗ[ℝ] A →ₗ[ℝ] A) (e : A) : Prop where
  finiteDimensional : FiniteDimensional ℝ A
  comm : ∀ x y, m x y = m y x
  norm_mul_le : ∀ x y, ‖m x y‖ ≤ (1 + ε) * ‖x‖ * ‖y‖
  norm_sq_ge : ∀ x, (1 - ε) * ‖x‖ ^ 2 ≤ ‖m x x‖
  norm_sq_le_norm_add : ∀ x y, ‖m x x‖ ≤ ‖m x x + m y y‖ + ε * (‖x‖ ^ 2 + ‖y‖ ^ 2)
  jordan : ∀ x y, ‖m (m (m x x) y) x - m (m x x) (m y x)‖ ≤ ε * ‖x‖ ^ 3 * ‖y‖
  unit : ∀ x, ‖m e x - x‖ ≤ ε * ‖x‖
  norm_unit : |‖e‖ - 1| ≤ ε

/-- The *ordered `ε`-JB-algebra* ("approximate JB-algebra with defect `ε`") of `dictionary.tex`:
a finite-dimensional Archimedean order-unit space with its order-unit norm and a commutative
bilinear product with exact unit `e`, satisfying the JB-algebra axioms up to `ε`. -/
structure IsOrderedApproxJB [PartialOrder A] (ε : ℝ) (m : A →ₗ[ℝ] A →ₗ[ℝ] A) (e : A) : Prop where
  finiteDimensional : FiniteDimensional ℝ A
  orderUnitNormed : IsOrderUnitNormed e
  comm : ∀ x y, m x y = m y x
  unit : ∀ x, m e x = x
  norm_mul_le : ∀ x y, ‖m x y‖ ≤ (1 + ε) * ‖x‖ * ‖y‖
  norm_sq_ge : ∀ x, (1 - ε) * ‖x‖ ^ 2 ≤ ‖m x x‖
  sq_ge : ∀ x, -((ε * ‖x‖ ^ 2) • e) ≤ m x x
  jordan : ∀ x y, ‖m (m (m x x) y) x - m (m x x) (m y x)‖ ≤ ε * ‖x‖ ^ 3 * ‖y‖

variable {J : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J]

/-- A (unital) `δ`-inclusion `v : J → A` between algebras with products `mJ`, `mA` and units
`eJ`, `eA` (`dictionary.tex`). Positivity of `v` is not part of the definition. A `δ`-isomorphism
is a `δ`-inclusion that is a linear equivalence. -/
structure IsApproxIncl (δ : ℝ) (mJ : J → J → J) (eJ : J) (mA : A → A → A) (eA : A)
    (v : J →ₗ[ℝ] A) : Prop where
  map_unit : v eJ = eA
  norm_ge : ∀ x, (1 - δ) * ‖x‖ ≤ ‖v x‖
  norm_le : ∀ x, ‖v x‖ ≤ (1 + δ) * ‖x‖
  map_mul : ∀ x y, ‖mA (v x) (v y) - v (mJ x y)‖ ≤ δ * ‖x‖ * ‖y‖

end AlmostIdempotent
