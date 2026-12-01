/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.RectangularLift

/-!
# Second moments of rectangular coordinate isometries

## Implementation notes
The identity on squares expresses linearity after averaging.
Bilinear maps may have operator-valued outputs.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

open scoped Quaternion

/-- Finite column distribution needed by `t3-linear-general` ⟨1⟩8.
Testing every real bilinear form packages all within-column and cross-column second moments. -/
structure ColumnDistribution (F : Type*) [Ring F] [StarRing F] [Algebra ℝ F] [StarModule ℝ F]
    (m r : ℕ) where
  /-- Number of equally likely signed or phased coordinate injections. -/
  count : ℕ
  /-- The finite sample space is nonempty. -/
  count_pos : 0 < count
  /-- Rectangular column isometry for each outcome. -/
  sample : Fin count → Matrix (Fin r) (Fin m) F
  /-- Each sample preserves the column norm. -/
  orthonormal : ∀ i, (sample i).conjTranspose * sample i = 1
  /-- The mean range projection equals the rank fraction times the identity. -/
  mean_projection : (count : ℝ)⁻¹ • (∑ i, sample i * (sample i).conjTranspose) =
    ((m : ℝ) / r) • (1 : Matrix (Fin r) (Fin r) F)
  /-- Every averaged real quadratic polynomial in bO is a real linear function of b². -/
  second_moment : ∀ (A : Type) [AddCommGroup A] [Module ℝ A]
    (Q : Matrix (Fin r) (Fin m) F →ₗ[ℝ] Matrix (Fin r) (Fin m) F →ₗ[ℝ] A),
    ∃ L : HermMat F r →ₗ[ℝ] A, ∀ b : HermMat F r, L (b * b) =
      (count : ℝ)⁻¹ • ∑ i, Q (b.val * sample i) (b.val * sample i)

/-- Complex phases give isotropic real column covariances, ⟨1⟩8 ⟨2⟩1. -/
theorem complexColumnDistribution {m r : ℕ} (hm : 1 ≤ m) (hr : m ≤ r) :
    Nonempty (ColumnDistribution ℂ m r) := by
  sorry

/-- Quaternion units give isotropic real four-coordinate covariances, ⟨1⟩8 ⟨2⟩1. -/
theorem quaternionColumnDistribution {m r : ℕ} (hm : 1 ≤ m) (hr : m ≤ r) :
    Nonempty (ColumnDistribution ℍ[ℝ] m r) := by
  sorry

end AlmostIdempotent.Factorization
