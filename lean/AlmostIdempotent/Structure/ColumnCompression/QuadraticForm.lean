/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.JordanRequirements

/-!
# Quadratic form tests for classical Hermitian matrices

## Implementation notes

The diagonalization in the Hermitian spectral theorem bounds each quadratic form by the
supremum of the absolute eigenvalues. Testing its eigenvectors gives the converse. Using the
real part of the quaternionic inner product keeps the argument uniform over the three fields.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

section Scalars

variable {K : Type} [NonAssocRing K] [StarRing K] [Module ℝ K] [StarModule ℝ K]

/-- At rank zero the standard scalar type is one of the three classical fields. -/
private theorem spectralData (hc : HermMat.StandardCase K 0) (n : ℕ) (X : HermMat K n) :
    ∃ (U : Matrix (Fin n) (Fin n) K) (f : Fin n → ℝ),
      U * Uᴴ = 1 ∧ Uᴴ * U = 1 ∧ X.val = U * diagonal (fun i ↦ f i • (1 : K)) * Uᴴ ∧
        ‖X‖ = ‖f‖ := by
  cases hc
  · exact classicalSpectral.1 n X
  · exact classicalSpectral.2.1 n X
  · exact classicalSpectral.2.2 n X

/-- Every nonzero scalar has strictly positive square length. -/
theorem positiveSquare (hc : HermMat.StandardCase K 0) (z : K) :
    ∃ t : ℝ, 0 ≤ t ∧ (z ≠ 0 → 0 < t) ∧ star z * z = t • (1 : K) := by
  cases hc
  · exact ⟨z ^ 2, sq_nonneg _, fun hz ↦ sq_pos_of_ne_zero hz, by simp [sq]⟩
  · exact ⟨Complex.normSq z, Complex.normSq_nonneg _, Complex.normSq_pos.mpr,
      by simpa [Algebra.smul_def] using (Complex.normSq_eq_conj_mul_self (z := z)).symm⟩
  · exact ⟨Quaternion.normSq z, Quaternion.normSq_nonneg,
      fun h ↦ lt_of_le_of_ne Quaternion.normSq_nonneg (Quaternion.normSq_ne_zero.mpr h).symm,
      by simpa [Algebra.smul_def] using Quaternion.star_mul_self (a := z)⟩

end Scalars

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {p n : ℕ} (re : K →ₗ[ℝ] ℝ)

/-- The squared length of a column, evaluated by any unital real functional. -/
def mass (v : Fin n → K) : ℝ := re (star v ⬝ᵥ v)

/-- The real quadratic form of an arbitrary matrix. -/
def quadratic (M : Matrix (Fin n) (Fin n) K) (v : Fin n → K) : ℝ :=
  re (star v ⬝ᵥ (M *ᵥ v))

omit [Algebra ℝ K] [StarModule ℝ K] in
/-- Moving a rectangular matrix to the opposite side of the quaternionic inner product. -/
private theorem adjoint_left (U : Matrix (Fin n) (Fin p) K) (v : Fin n → K) (w : Fin p → K) :
    star v ⬝ᵥ (U *ᵥ w) = star (Uᴴ *ᵥ v) ⬝ᵥ w := by
  rw [star_mulVec, conjTranspose_conjTranspose, dotProduct_mulVec]

omit [StarModule ℝ K] in
/-- Orthonormal columns preserve squared length. -/
theorem mass_mulVec (U : Matrix (Fin n) (Fin p) K) (hu : Uᴴ * U = 1) (v : Fin p → K) :
    mass re (U *ᵥ v) = mass re v := by
  unfold mass
  rw [adjoint_left, mulVec_mulVec, hu, one_mulVec]

omit [StarModule ℝ K] in
/-- Pull a quadratic form through a rectangular matrix. -/
theorem quadratic_conjugate (U : Matrix (Fin n) (Fin p) K) (M : Matrix (Fin p) (Fin p) K)
    (v : Fin n → K) : quadratic re (U * M * Uᴴ) v = quadratic re M (Uᴴ *ᵥ v) := by
  unfold quadratic
  rw [← mulVec_mulVec, ← mulVec_mulVec, adjoint_left]

omit [StarModule ℝ K] in
/-- The diagonal quadratic form is the eigenvalue-weighted sum of the coordinate squares. -/
private theorem quadratic_diagonal (f : Fin n → ℝ) (v : Fin n → K) :
    quadratic re (diagonal (fun i ↦ f i • (1 : K))) v =
      ∑ i, f i * re (star (v i) * v i) := by
  simp [quadratic, dotProduct, mulVec_diagonal]

variable [∀ n, HermMat.StandardCase K n]

/-- The squared column length is nonnegative for a unital real functional. -/
theorem mass_nonneg (hr : re 1 = 1) (v : Fin n → K) : 0 ≤ mass re v := by
  simp only [mass, dotProduct, map_sum, Pi.star_apply]
  apply Finset.sum_nonneg
  intro i _
  obtain ⟨t, ht, _, he⟩ := positiveSquare (inferInstance : HermMat.StandardCase K 0) (v i)
  simpa [he, hr] using ht

/-- The adjoint of a frame is a contraction for the squared column length. -/
theorem mass_adjoint_le (hr : re 1 = 1) (U : Matrix (Fin n) (Fin p) K) (hu : Uᴴ * U = 1)
    (v : Fin n → K) : mass re (Uᴴ *ᵥ v) ≤ mass re v := by
  let w := Uᴴ *ᵥ v
  have H := mass_nonneg re hr (v - U *ᵥ w)
  have he : star (U *ᵥ w) ⬝ᵥ v = star w ⬝ᵥ w := by rw [star_mulVec, ← dotProduct_mulVec]
  have h' : star (U *ᵥ w) ⬝ᵥ (U *ᵥ w) = star w ⬝ᵥ w := by
    rw [adjoint_left, mulVec_mulVec, hu, one_mulVec]
  unfold mass at H ⊢
  rw [star_sub, sub_dotProduct, dotProduct_sub, dotProduct_sub, he, h', adjoint_left] at H
  simpa [w, map_sub] using H

/-- The Jordan norm of a Hermitian matrix is bounded exactly when all its quadratic forms
satisfy the corresponding bound in the squared column length. -/
theorem norm_le_iff_quadratic (hr : re 1 = 1) (X : HermMat K n) {C : ℝ} (hC : 0 ≤ C) :
    ‖X‖ ≤ C ↔ ∀ v, |quadratic re X.val v| ≤ C * mass re v := by
  obtain ⟨U, f, hu, hu', hx, hn⟩ := spectralData (inferInstance : HermMat.StandardCase K 0) n X
  have pos (z : K) : 0 ≤ re (star z * z) := by
    obtain ⟨t, ht, _, he⟩ := positiveSquare (inferInstance : HermMat.StandardCase K 0) z
    simpa [he, hr] using ht
  have unitary := mass_mulVec re U hu'
  have inverse := mass_mulVec re Uᴴ (by simpa using hu)
  rw [hn, pi_norm_le_iff_of_nonneg hC]
  constructor
  · intro hf v
    rw [hx, quadratic_conjugate, quadratic_diagonal, ← inverse v]
    let w := Uᴴ *ᵥ v
    change |∑ i, f i * re (star (w i) * w i)| ≤ C * mass re w
    calc
      _ ≤ ∑ i, |f i * re (star (w i) * w i)| := Finset.abs_sum_le_sum_abs ..
      _ ≤ ∑ i, C * re (star (w i) * w i) := by
        apply Finset.sum_le_sum
        intro i _
        rw [abs_mul, abs_of_nonneg (pos _)]
        exact mul_le_mul_of_nonneg_right (hf i) (pos _)
      _ = _ := by simp [mass, dotProduct, Finset.mul_sum]
  · intro h i
    let v : Fin n → K := Pi.single i 1
    have hh := h (U *ᵥ v)
    rw [hx, quadratic_conjugate, mulVec_mulVec, hu', one_mulVec, quadratic_diagonal,
      unitary] at hh
    have hv (j : Fin n) : re (star (v j) * v j) = if j = i then 1 else 0 := by
      by_cases hj : j = i <;> simp [v, hj, hr]
    have hm : mass re v = 1 := by simp [mass, dotProduct, hv]
    simpa [hv, hm, mul_ite] using hh

/-- Compression by an orthonormal frame contracts the Jordan norm. -/
theorem norm_compression_le (hr : re 1 = 1) (U : Matrix (Fin n) (Fin p) K) (hu : Uᴴ * U = 1)
    (X : HermMat K n) (Y : HermMat K p) (hy : Y.val = Uᴴ * X.val * U) : ‖Y‖ ≤ ‖X‖ := by
  apply (norm_le_iff_quadratic re hr _ (norm_nonneg X)).2
  intro v
  have he := quadratic_conjugate re Uᴴ X.val v
  rw [conjTranspose_conjTranspose] at he
  rw [hy, he, ← mass_mulVec re U hu v]
  exact (norm_le_iff_quadratic re hr X (norm_nonneg X)).1 le_rfl _

end AlmostIdempotent.N2.ColumnCompression
