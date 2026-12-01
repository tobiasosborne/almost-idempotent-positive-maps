/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Coordinates
public import AlmostIdempotent.Factorization.SingletonInterpolation
public import AlmostIdempotent.Factorization.QuadraticTransfer

/-!
# Real singleton interpolation and the anchored real decoder

## Implementation notes
Estimates are for one coordinate and hold on all inputs to the signed maps.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Real anchor decoder coefficient, ⟨1⟩9. -/
def realDecodeConst : ℝ := 6300

/-- Singleton encoder coefficient, ⟨1⟩9. -/
def realEncodeConst : ℝ := 206000

/-- Real singleton interpolation and the anchored real decoder, t3-repair-sums ⟨1⟩9, real block. -/
theorem realEncoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.real.length) :
    LocalEncoder p (realInsert i) (realEncodeConst * budget η δ) := by
  sorry

/-- Real singleton interpolation and the anchored real decoder, t3-repair-sums ⟨1⟩9, real block. -/
theorem realDecoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.real.length) :
    LocalDecoder h.data p (realGet i) (realDecodeConst * budget η δ) := by
  sorry

end AlmostIdempotent.Factorization
