/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Inputs.Cohn

/-!
# Quantitative three-letter reversal

## Implementation notes
Cohn gives membership. The numerical coefficient bound is a separate finite-length lemma.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

/-- Reversal mass growth in ⟨1⟩4. -/
def reversalGrowth : ℝ := 4000

/-- Rotation and endpoint-exchange estimate, `t3-linear-general` ⟨1⟩4. -/
theorem boundedReversal (w : List (Fin 3)) (h : w ≠ []) (hk : w.length ≤ 11) :
    ∃ ts, Inputs.Represents w ts ∧ (∀ t ∈ ts, t.2.degree = w.length) ∧
      (ts.map fun t ↦ |t.1|).sum ≤ reversalGrowth ^ w.length := by
  sorry

end AlmostIdempotent.Factorization
