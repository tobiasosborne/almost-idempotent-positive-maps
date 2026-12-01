/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Special
public import AlmostIdempotent.Jordan.Models.HermMat
public import Mathlib.Algebra.Ring.IsFormallyReal

/-!
# Classical Hermitian Jordan algebras

## Implementation notes

The underlying matrix inclusion preserves the symmetrized product in every size.
-/

@[expose] public section

open scoped Quaternion

namespace AlmostIdempotent.HermMat

variable {𝕜 : Type*} {n : ℕ}

/-- The fixed Hermitian product over an associative real star algebra is Jordan. -/
theorem classical_jordan [Ring 𝕜] [StarRing 𝕜] [Algebra ℝ 𝕜] [StarModule ℝ 𝕜]
    (x y : HermMat 𝕜 n) : (x * y) * (x * x) = x * (y * (x * x)) := by sorry

/-- Real symmetric matrices are formally real. -/
instance realFormallyReal (n : ℕ) : IsFormallyReal (HermMat ℝ n) := by sorry

/-- Complex Hermitian matrices are formally real. -/
instance complexFormallyReal (n : ℕ) : IsFormallyReal (HermMat ℂ n) := by sorry

/-- Quaternionic Hermitian matrices are formally real. -/
instance quaternionFormallyReal (n : ℕ) : IsFormallyReal (HermMat ℍ[ℝ] n) := by sorry

end AlmostIdempotent.HermMat
