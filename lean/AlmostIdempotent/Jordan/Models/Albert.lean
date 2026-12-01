/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.Classical
public import AlmostIdempotent.Jordan.Models.OctonionNorm

/-!
# The exceptional Jordan algebra

## Implementation notes

All operations are the fixed three-by-three Hermitian matrix operations.
-/

@[expose] public section

namespace AlmostIdempotent.Albert

/-- The Jordan identity for the exceptional product. -/
theorem jordan_identity (x y : Albert) : (x * y) * (x * x) = x * (y * (x * x)) := by sorry

/-- The Albert algebra is formally real. -/
instance formallyReal : IsFormallyReal Albert := by sorry

/-- Three real diagonal entries and three octonion edges give dimension 27. -/
theorem finrank_eq : Module.finrank ℝ Albert = 27 := by sorry

end AlmostIdempotent.Albert
