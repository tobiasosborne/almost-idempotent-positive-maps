/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Coordinates
public import AlmostIdempotent.Factorization.CycleMoments

/-!
# The rectangular covariance encoder for large matrix blocks

## Implementation notes
Estimates are for one coordinate and hold on all inputs to the signed maps.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- The rectangular covariance encoder for large matrix blocks, t3-linear-general ⟨1⟩8, complex
block. -/
theorem complexCycleEncoder (h : Small v η δ) (hs : s.albert = 0)
    (p : Signed v)
    (i : Fin s.complex.length) (hr : 3 ≤ s.complex.get i) :
    LocalEncoder p (complexInsert i) (blockEncodeConst * budget η δ) := by
  sorry

/-- The rectangular covariance encoder for large matrix blocks, t3-linear-general ⟨1⟩8,
quaternion block. -/
theorem quaternionCycleEncoder (h : Small v η δ) (hs : s.albert = 0)
    (p : Signed v)
    (i : Fin s.quaternion.length) (hr : 3 ≤ s.quaternion.get i) :
    LocalEncoder p (quaternionInsert i) (blockEncodeConst * budget η δ) := by
  sorry

end AlmostIdempotent.Factorization
