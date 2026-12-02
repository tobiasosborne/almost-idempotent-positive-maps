/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.CycleMoments

/-!
# Mean Gram matrix of sampled columns

## Implementation notes

The rank factor in the mean range projection propagates through hermitian sandwiches and
arbitrary real linear images.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

/-- The expected model sandwich for a hermitian square has exactly the rank fraction
as coefficient. Both factors are kept in matrix multiplication order over the quaternions. -/
theorem ColumnDistribution.mean_sandwich
    {F : Type*} [Ring F] [StarRing F] [Algebra ℝ F] [StarModule ℝ F] {m r : ℕ}
    (o : ColumnDistribution F m r) (b : HermMat F r) :
    (o.count : ℝ)⁻¹ • ∑ i, (b.val * o.sample i) * (b.val * o.sample i).conjTranspose =
      ((m : ℝ) / r) • (b * b).val := by
  have he (i) : (b.val * o.sample i) * (b.val * o.sample i).conjTranspose =
      b.val * (o.sample i * (o.sample i).conjTranspose) * b.val := by
    rw [Matrix.conjTranspose_mul, b.isHermitian.eq]
    simp only [Matrix.mul_assoc]
  simp_rw [he]
  rw [← Matrix.sum_mul, ← Matrix.mul_sum, ← Matrix.smul_mul, ← Matrix.mul_smul, o.mean_projection,
    Matrix.mul_smul, Matrix.mul_one, Matrix.smul_mul, HermMat.mul_val]
  congr 1
  module

/-- The model output of a rectangular sandwich. -/
def columnGram {F : Type*} [Ring F] [StarRing F] {m r : ℕ}
    (C : Matrix (Fin r) (Fin m) F) : HermMat F r :=
  ⟨C * C.conjTranspose, Matrix.isHermitian_mul_conjTranspose_self C⟩

/-- The Gram matrix of an isometric frame is a Jordan projection. -/
theorem columnGram_idempotent {F : Type*} [Ring F] [StarRing F] [Algebra ℝ F] [StarModule ℝ F]
    {m r : ℕ} (u : Matrix (Fin r) (Fin m) F) (hu : u.conjTranspose * u = 1) :
    columnGram u * columnGram u = columnGram u := by
  have he : (u * u.conjTranspose) * (u * u.conjTranspose) = u * u.conjTranspose := calc
    _ = u * (u.conjTranspose * u) * u.conjTranspose := by simp only [Matrix.mul_assoc]
    _ = _ := by rw [hu, Matrix.mul_one]
  apply HermMat.ext
  rw [HermMat.mul_val]
  let P := u * u.conjTranspose
  change (2⁻¹ : ℝ) • (P * P + P * P) = P
  change P * P = P at he
  rw [he]
  module

/-- Averaging the signed model images of the Gram matrices commutes with the inclusion
and produces the same rank fraction as the mean range projection. -/
theorem ColumnDistribution.mean_gram {F : Type*} [Ring F] [StarRing F] [Algebra ℝ F]
    [StarModule ℝ F] {m r : ℕ} (o : ColumnDistribution F m r) (b : HermMat F r)
    {Y : Type*} [AddCommGroup Y] [Module ℝ Y] (V : HermMat F r →ₗ[ℝ] Y) :
    (o.count : ℝ)⁻¹ • ∑ i, V (columnGram (b.val * o.sample i)) =
      ((m : ℝ) / r) • V (b * b) := by
  rw [← map_sum, ← map_smul, ← map_smul]
  apply congrArg V
  apply HermMat.ext
  rw [HermMat.smul_val, HermMat.smul_val]
  change _ • (HermMat.valAddHom F r) _ = _
  rw [map_sum]
  exact o.mean_sandwich b

end AlmostIdempotent.Factorization
