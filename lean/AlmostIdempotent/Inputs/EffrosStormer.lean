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

-- SideResult.Corner constructs the support corner and proves its product law directly.
-- The construction uses Projection and Support, both defined above.

end AlmostIdempotent.Inputs
