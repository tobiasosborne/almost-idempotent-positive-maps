/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.InnerProductSpace.Adjoint
public import Mathlib.Analysis.CStarAlgebra.ContinuousLinearMap

/-!
# Compression of hermitian operators

## Implementation notes

The domain and codomain may be different Hilbert spaces. The norm bound also applies to the
extension of a corner operator by zero, with the two coordinate maps exchanged.
-/

@[expose] public section

namespace ContinuousLinearMap

variable {E F : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [CompleteSpace E]
  [NormedAddCommGroup F] [InnerProductSpace ℂ F] [CompleteSpace F]

/-- The real-linear map on hermitian operators sending `x` to `V† x V`. -/
noncomputable def compressHerm (V : F →L[ℂ] E) :
    selfAdjoint (E →L[ℂ] E) →ₗ[ℝ] selfAdjoint (F →L[ℂ] F) where
  toFun x := ⟨V.adjoint ∘L (x : E →L[ℂ] E) ∘L V, x.property.adjoint_conj V⟩
  map_add' x y := Subtype.ext (by simp [comp_add, add_comp])
  map_smul' c x := Subtype.ext (by simp [comp_smul, smul_comp])

omit [CompleteSpace E] [CompleteSpace F] in
/-- Composition on either side with contractions preserves a norm upper bound. -/
theorem norm_comp_comp_le_of_contracting (V : F →L[ℂ] E) (W : E →L[ℂ] F)
    (hV : ‖V‖ ≤ 1) (hW : ‖W‖ ≤ 1) (x : E →L[ℂ] E) : ‖W ∘L x ∘L V‖ ≤ ‖x‖ := by
  calc
    _ ≤ ‖W‖ * ‖x ∘L V‖ := W.opNorm_comp_le _
    _ ≤ 1 * (‖x‖ * 1) := by
      exact mul_le_mul hW ((x.opNorm_comp_le _).trans
        (mul_le_mul_of_nonneg_left hV (norm_nonneg _))) (norm_nonneg _) zero_le_one
    _ = _ := by simp

end ContinuousLinearMap
