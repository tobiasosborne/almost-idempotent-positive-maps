/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Coordinates
public import AlmostIdempotent.Factorization.CycleReadout

/-!
# The phase-averaged quadratic-form decoder

## Implementation notes
Estimates are for one coordinate and hold on all inputs to the signed maps.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- The phase-averaged quadratic-form decoder, t3-linear-general ⟨1⟩7, complex block. -/
theorem complexCycleDecoder (h : Small v η δ) (hs : s.albert = 0)
    (p : Signed v)
    (i : Fin s.complex.length) (hr : 3 ≤ s.complex.get i) :
    LocalDecoder h.data p (complexGet i) (blockDecodeConst * budget η δ) := by
  sorry

/-- The phase-averaged quadratic-form decoder, t3-linear-general ⟨1⟩7, quaternion block. -/
theorem quaternionCycleDecoder (h : Small v η δ) (hs : s.albert = 0)
    (p : Signed v)
    (i : Fin s.quaternion.length) (hr : 3 ≤ s.quaternion.get i) :
    LocalDecoder h.data p (quaternionGet i) (blockDecodeConst * budget η δ) := by
  sorry

end AlmostIdempotent.Factorization
