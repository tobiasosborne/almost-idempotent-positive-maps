/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.SignedLegs

/-!
# Repair of signed states

## Implementation notes
Normalize the positive part of the trace density on hermitians. This step is common to the trace
and directed-cycle decoders.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
/-- Repair a unital real functional of norm at most 1+a at cost a.
`t3-repair-sums` ⟨1⟩4 ⟨2⟩1 and `t3-repair-comm` decoder step. -/
theorem stateRepair (f : SA E →ₗ[ℝ] ℝ) (hu : f 1 = 1) {a : ℝ} (ha : 0 ≤ a)
    (hf : ∀ X, |f X| ≤ (1 + a) * ‖X‖) :
    ∃ σ : SA E →ₗ[ℝ] ℝ, σ 1 = 1 ∧ (∀ X, 0 ≤ X → 0 ≤ σ X) ∧ Close a σ f := by
  sorry

end AlmostIdempotent.Factorization
