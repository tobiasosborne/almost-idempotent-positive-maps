/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Coordinates
public import AlmostIdempotent.Factorization.TracePairing
public import AlmostIdempotent.Factorization.QuadraticTransfer

/-!
# Trace-shift positivity and the trace-pairing decoder

## Implementation notes
Estimates are for one coordinate and hold on all inputs to the signed maps.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Trace decoder bound for rank at most two, ⟨1⟩5. -/
def traceDecodeConst : ℝ := 2000

/-- Trace-shift positivity and the trace-pairing decoder, t3-repair-sums ⟨1⟩3,5, spin block. -/
theorem spinTraceEncoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.spin.length) :
    LocalEncoder p (spinInsert i) (1 * budget η δ) := by
  sorry

/-- Trace-shift positivity and the trace-pairing decoder, t3-repair-sums ⟨1⟩3,5, spin block. -/
theorem spinTraceDecoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.spin.length) :
    LocalDecoder h.data p (spinGet i) (traceDecodeConst * budget η δ) := by
  sorry

/-- Trace-shift positivity and the trace-pairing decoder, t3-repair-sums ⟨1⟩3,5, complex block. -/
theorem complexTraceEncoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.complex.length) (hr : s.complex.get i ≤ 2) :
    LocalEncoder p (complexInsert i) (1 * budget η δ) := by
  sorry

/-- Trace-shift positivity and the trace-pairing decoder, t3-repair-sums ⟨1⟩3,5, complex block. -/
theorem complexTraceDecoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.complex.length) (hr : s.complex.get i ≤ 2) :
    LocalDecoder h.data p (complexGet i) (traceDecodeConst * budget η δ) := by
  sorry

/-- Trace-shift positivity and the trace-pairing decoder, t3-repair-sums ⟨1⟩3,5, quaternion
block. -/
theorem quaternionTraceEncoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.quaternion.length) (hr : s.quaternion.get i ≤ 2) :
    LocalEncoder p (quaternionInsert i) (1 * budget η δ) := by
  sorry

/-- Trace-shift positivity and the trace-pairing decoder, t3-repair-sums ⟨1⟩3,5, quaternion
block. -/
theorem quaternionTraceDecoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.quaternion.length) (hr : s.quaternion.get i ≤ 2) :
    LocalDecoder h.data p (quaternionGet i) (traceDecodeConst * budget η δ) := by
  sorry

end AlmostIdempotent.Factorization
