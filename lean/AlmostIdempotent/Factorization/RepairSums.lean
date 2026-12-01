/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.TraceRepair
public import AlmostIdempotent.Factorization.RealRepair
public import AlmostIdempotent.Factorization.CycleEncoder
public import AlmostIdempotent.Factorization.CycleDecoder

/-!
# Assembly of local positive repairs

## Implementation notes
The decoder is stored before its final precomposition. Both global bounds are independent of the
number of blocks.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Two independent sign averages glue local encoders; the sup norm glues local decoders.
`t3-linear-general` ⟨1⟩9 ⟨2⟩1 and `t3-repair-sums` ⟨1⟩6. -/
theorem assembleRaw (h : Small v η δ) (hs : s.albert = 0) (p : Signed v) :
    ∃ (D : JBModel s →ₗ[ℝ] SA E) (W : SA E →ₗ[ℝ] JBModel s), EncPos D ∧ DecPos W ∧
      Close (sumEncodeConst * budget η δ) D p.D ∧
      Close (blockDecodeConst * budget η δ) (fun X ↦ W (onSA h.data.positive X)) p.T := by
  sorry

/-- Normalize the assembled maps at their units, preserving the decoder's factorization,
`t3-linear-general` ⟨1⟩9 ⟨2⟩2. -/
theorem normalizeLegs (h : Small v η δ) (hs : s.albert = 0) (p : Signed v)
    (D : JBModel s →ₗ[ℝ] SA E) (W : SA E →ₗ[ℝ] JBModel s) (hD : EncPos D) (hW : DecPos W)
    (hd : Close (sumEncodeConst * budget η δ) D p.D)
    (hw : Close (blockDecodeConst * budget η δ) (fun X ↦ W (onSA h.data.positive X)) p.T) :
    ∃ (Δ : JBModel s →ₗ[ℝ] SA E) (L : SA E →ₗ[ℝ] JBModel s),
      EncPos Δ ∧ Δ 1 = 1 ∧ DecPos L ∧ L 1 = 1 ∧
      Close (normalizedEncodeConst * budget η δ) Δ p.D ∧
      Close (normalizedDecodeConst * budget η δ) (fun X ↦ L (onSA h.data.positive X)) p.T := by
  sorry

end AlmostIdempotent.Factorization
