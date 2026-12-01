/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Ambient.Kadison

/-!
# Finite-dimensional support projections of positive projections

## Implementation notes
The support is the complement of the largest killed projection, as on p. 129.
-/

@[expose] public section

namespace AlmostIdempotent.Inputs

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
/-- Hypotheses of Effros–Størmer Lemma 1.2 for a full finite matrix algebra. -/
structure Projection (P : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)) : Prop where
  /-- Preservation of the positive cone. -/
  positive : IsPositiveMap P
  /-- Preservation of the ambient unit. -/
  unital : P 1 = 1
  /-- Every range element is fixed. -/
  idem : ∀ X, P (P X) = P X

/-- Support of a projection, Effros–Størmer p. 129, `refs/effros-stormer-1979/`. -/
structure Support (P : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)) (e : E →L[ℂ] E) : Prop where
  /-- Self-adjoint support. -/
  selfAdjoint : IsSelfAdjoint e
  /-- The support is a projection. -/
  idempotent : e * e = e
  /-- Its complementary projection is killed. -/
  killed : P (1 - e) = 0
  /-- Every killed projection lies under the complement. -/
  greatest : ∀ q : E →L[ℂ] E, IsSelfAdjoint q → q * q = q → P q = 0 → q ≤ 1 - e

/-- Effros–Størmer Lemma 1.2(2), range elements commute with the support,
`refs/effros-stormer-1979/positive-projections-jordan-structure.pdf`, pp. 129–130. -/
theorem support_commutes {P : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} (h : Projection P)
    {e : E →L[ℂ] E} (he : Support P e) (x : selfAdjoint (E →L[ℂ] E)) (hx : P x = x) :
    e * (x : E →L[ℂ] E) = x * e := by
  sorry

/-- Effros–Størmer Lemma 1.2(3), specialization to a Jordan product of two range elements,
`refs/effros-stormer-1979/positive-projections-jordan-structure.pdf`, pp. 129–130. -/
theorem support_product {P : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} (h : Projection P)
    {e : E →L[ℂ] E} (he : Support P e) (x y : selfAdjoint (E →L[ℂ] E))
    (hx : P x = x) (hy : P y = y) :
    e * P (jordanMul x y) * e = e * (jordanMul x y : E →L[ℂ] E) * e := by
  sorry

/-- Effros–Størmer Theorem 1.4(1),
`refs/effros-stormer-1979/positive-projections-jordan-structure.pdf`,
p. 131. Finite matrix specialization: the projected product has a faithful JC realization.
The support lemma allows the concrete realization here to use a corner in the same space. -/
theorem projectionRangeJC {P : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} (h : Projection P) :
    ∃ π : selfAdjoint (E →L[ℂ] E) →ₗ[ℝ] selfAdjoint (E →L[ℂ] E),
      (∀ x : selfAdjoint (E →L[ℂ] E), P x = x → ‖π x‖ = ‖x‖) ∧
      ∀ x y z : selfAdjoint (E →L[ℂ] E), P x = x → P y = y →
        P (jordanMul x y) = z → π z = jordanMul (π x) (π y) := by
  sorry

end AlmostIdempotent.Inputs
