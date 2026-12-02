/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.InnerProductSpace.Positive
public import Mathlib.Analysis.Matrix.PosDef

/-!
# Faithfulness of the trace on positive operators

## Implementation notes

An orthonormal basis identifies a positive endomorphism with a positive semidefinite
matrix, to which the matrix trace criterion applies.
-/

@[expose] public section

namespace LinearMap

/-- A positive endomorphism in finite dimension has trace zero exactly when it vanishes. -/
theorem IsPositive.trace_eq_zero_iff {𝕜 E : Type*} [RCLike 𝕜] [NormedAddCommGroup E]
    [InnerProductSpace 𝕜 E] [FiniteDimensional 𝕜 E] {a : E →ₗ[𝕜] E} (ha : a.IsPositive) :
    trace 𝕜 E a = 0 ↔ a = 0 := by
  classical
  let b := stdOrthonormalBasis 𝕜 E
  have hpos := (posSemidef_toMatrix_iff b).mpr ha
  rw [trace_eq_matrix_trace 𝕜 b.toBasis, hpos.trace_eq_zero_iff]
  exact (toMatrix b.toBasis b.toBasis).map_eq_zero_iff

end LinearMap
