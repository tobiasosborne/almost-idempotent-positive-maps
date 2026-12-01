/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Sandwich
public import Mathlib.Analysis.Quaternion

/-!
# Directed three-cycle lift of rectangular matrices

## Implementation notes
Rectangular norm bounds are stated on columns. The product and norm instances of the square
model are unchanged.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

open scoped Quaternion

/-- Operator norm upper bound on a rectangular map over ℂ or ℍ, `t3-linear-general` ⟨1⟩6. -/
def ColumnBound {F : Type*} [Ring F] [Norm F] {m r : ℕ}
    (C : Matrix (Fin r) (Fin m) F) (t : ℝ) :=
  ∀ x : Fin m → F, (∑ i, ‖(C.mulVec x) i‖ ^ 2) ≤ t ^ 2 * ∑ j, ‖x j‖ ^ 2

/-- A common anchor V, directed selector b, and linear hermitian lift A(C), ⟨1⟩6.
The identity ZV=C includes the imaginary diagonal components. -/
structure RectLift (F : Type*) [Ring F] [StarRing F] [Norm F] [Algebra ℝ F] [StarModule ℝ F]
    (m r : ℕ) where
  /-- Isometric column anchor in the selected coordinates. -/
  V : Matrix (Fin r) (Fin m) F
  /-- Orthogonality of the anchor columns. -/
  isometry : V.conjTranspose * V = 1
  /-- Selector with three spectral values. -/
  b : HermMat F r
  /-- The selector is a contraction. -/
  b_bound : ‖b‖ ≤ 1
  /-- Real-linear hermitian lift of each rectangular input. -/
  lift : Matrix (Fin r) (Fin m) F →ₗ[ℝ] HermMat F r
  /-- The directed cycle agrees with the input on the anchor. -/
  recovers : ∀ C, cycleZ b.val (lift C).val * V = C
  /-- Operator norm control of the hermitian lift. -/
  bound : ∀ C t, 0 ≤ t → ColumnBound C t → ‖lift C‖ ≤ 2 * Real.sqrt 3 * t
  /-- Sharper bound on the selected directed part. -/
  selected_bound : ∀ C t, 0 ≤ t → ColumnBound C t →
    ColumnBound (cycleZ b.val (lift C).val) (Real.sqrt 3 * t)

/-- Complex coordinate isometries on three disjoint pieces, ⟨1⟩6. -/
theorem complexRectLift {m r : ℕ} (hm : 1 ≤ m) (hr : 3 * m ≤ r) : Nonempty (RectLift ℂ m r) := by
  sorry

/-- Quaternionic right-module coordinate isometries on three pieces, ⟨1⟩6. -/
theorem quaternionRectLift {m r : ℕ} (hm : 1 ≤ m) (hr : 3 * m ≤ r) :
    Nonempty (RectLift ℍ[ℝ] m r) := by
  sorry

end AlmostIdempotent.Factorization
