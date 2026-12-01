/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Infinitesimal

/-!
# t2-reset-bijective 6

The output is the normalized cochain estimate used in the direct sum.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- Trace normalization on the Euclidean vector part (t2-reset-bijective 6). -/
theorem spinEstimate (n : ℕ) : LinearEstimate (SpinFactor n) spinK := by
  sorry

end AlmostIdempotent.N2
