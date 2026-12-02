/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.HermMat.Defs
public import Mathlib.Analysis.Normed.Group.Seminorm
public import Mathlib.Analysis.Normed.Module.Basic
import AlmostIdempotent.Jordan.FiniteOrderNorm
import AlmostIdempotent.Jordan.Models.Albert
import Mathlib.LinearAlgebra.Complex.FiniteDimensional

/-!
# The order-unit norm on the standard Hermitian matrix algebras

## Implementation notes

Eliminating `StandardCase` in the proof fields supplies formal reality and finite dimension.
The norm function itself is the raw `jordanNorm` at every index.
-/

@[expose] public section

namespace AlmostIdempotent.HermMat

open RealJordanAlgebra

variable {n : ℕ}

/-- `jordanNorm` as an additive group norm, in the JB cases. -/
noncomputable def addGroupNorm (𝕜 : Type) [NonAssocRing 𝕜] [StarRing 𝕜]
    [Module ℝ 𝕜] [StarModule ℝ 𝕜] (n : ℕ) [StandardCase 𝕜 n] : AddGroupNorm (HermMat 𝕜 n) where
  toFun x := ‖x‖
  map_zero' := by
    cases ‹StandardCase 𝕜 n› <;> exact (finiteGroupNorm (A := HermMat _ _)).map_zero'
  add_le' := by
    cases ‹StandardCase 𝕜 n› <;> exact jordanNorm_add_le
  neg' := by
    cases ‹StandardCase 𝕜 n› <;> exact (finiteGroupNorm (A := HermMat _ _)).neg'
  eq_zero_of_map_eq_zero' := by
    cases ‹StandardCase 𝕜 n› <;> exact fun _ ↦ eq_zero_of_jordanNorm

noncomputable instance {𝕜 : Type} [NonAssocRing 𝕜] [StarRing 𝕜] [Module ℝ 𝕜] [StarModule ℝ 𝕜]
    [StandardCase 𝕜 n] : NormedAddCommGroup (HermMat 𝕜 n) :=
  (addGroupNorm 𝕜 n).toNormedAddCommGroup

noncomputable instance {𝕜 : Type} [NonAssocRing 𝕜] [StarRing 𝕜] [Module ℝ 𝕜] [StarModule ℝ 𝕜]
    [StandardCase 𝕜 n] : NormedSpace ℝ (HermMat 𝕜 n) where
  norm_smul_le := by
    cases ‹StandardCase 𝕜 n› <;> exact fun t x ↦ (jordanNorm_smul t x).le

end AlmostIdempotent.HermMat
