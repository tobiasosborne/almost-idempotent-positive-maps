/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.MatrixSpectrum

/-!
# Reflections of classical Hermitian lines

## Implementation notes

Right multiplication by a unit scalar aligns the second column with the first.
Reflecting in their sum then exchanges the lines, also when the columns are orthogonal.
-/

@[expose] public section

open Matrix
open scoped Matrix

namespace AlmostIdempotent.HermMat

variable {K : Type} [NormedDivisionRing K] [NormedAlgebra ℝ K] [StarRing K] [StarModule ℝ K]
variable {n : ℕ}

private theorem scalar_star (r : ℝ) : star (algebraMap ℝ K r) = algebraMap ℝ K r := by
  simp [Algebra.algebraMap_eq_smul_one]

/-- Divide a nonzero inner product by its length to obtain an aligning unitary scalar. -/
private theorem exists_phase (hn : ∀ c : K, star c * c = algebraMap ℝ K (‖c‖ ^ 2)) (s : K) :
    ∃ a : unitary K, star (a : K) * s = algebraMap ℝ K ‖s‖ := by
  by_cases hs : s = 0
  · exact ⟨1, by simp [hs]⟩
  let a := ‖s‖⁻¹ • s
  have hnz := norm_ne_zero_iff.mpr hs
  have h : star a * s = algebraMap ℝ K ‖s‖ := by
    change star (‖s‖⁻¹ • s) * s = _
    rw [star_smul, star_trivial, smul_mul_assoc, hn, Algebra.algebraMap_eq_smul_one,
      smul_smul, sq, inv_mul_cancel_left₀ hnz, Algebra.algebraMap_eq_smul_one]
  have hu : star a * a = 1 := by
    change star a * (‖s‖⁻¹ • s) = 1
    rw [mul_smul_comm, h, Algebra.algebraMap_eq_smul_one, smul_smul, inv_mul_cancel₀ hnz, one_smul]
  exact ⟨⟨a, hu, mul_eq_one_comm.mp hu⟩, h⟩

/-- A column and its adjoint define a Hermitian outer product. -/
private def outer (v : Fin n → K) : HermMat K n :=
  ⟨vecMulVec v (star v), by
    ext i j
    simp [conjTranspose_apply, vecMulVec_apply]⟩

/-- Reflect across the sum of two unit columns whose inner product is nonnegative real. -/
private theorem aligned_reflection (v w : Fin n → K)
    (hv : star v ⬝ᵥ v = 1) (hw : star w ⬝ᵥ w = 1)
    (c : ℝ) (hc : 0 ≤ c) (hvw : star w ⬝ᵥ v = algebraMap ℝ K c) :
    ∃ z : HermMat K n, z * z = 1 ∧ z.val * (outer v).val * z.val = (outer w).val := by
  let u := v + w
  let p := outer u
  let t := 1 + c
  have ht : t ≠ 0 := by dsimp [t]; positivity
  have huv : star u ⬝ᵥ v = algebraMap ℝ K t := by
    simp [u, t, star_add, add_dotProduct, hv, hvw]
  have hwu : star v ⬝ᵥ w = algebraMap ℝ K c := by rw [star_dotProduct, hvw, scalar_star]
  have huu : star u ⬝ᵥ u = algebraMap ℝ K (2 * t) := by
    simp only [u, star_add, add_dotProduct, dotProduct_add, hv, hw, hvw, hwu, t, map_mul, map_add,
      map_one, map_ofNat]
    noncomm_ring
  have hpp : p.val * p.val = (2 * t) • p.val := by
    change vecMulVec u (star u) * vecMulVec u (star u) = _
    rw [vecMulVec_mul_vecMulVec, huu]
    ext i j
    change u i * (algebraMap ℝ K (2 * t) * _) = (2 * t) • (u i * _)
    rw [Algebra.algebraMap_eq_smul_one, smul_mul_assoc, one_mul, mul_smul_comm]
  let z : HermMat K n := t⁻¹ • p - 1
  have hz : z * z = 1 := by
    apply val_injective
    rw [square_val]
    change (t⁻¹ • p.val - 1) * (t⁻¹ • p.val - 1) = 1
    rw [sub_mul, mul_sub, one_mul, mul_one, smul_mul_assoc, mul_smul_comm, hpp, smul_smul,
      smul_smul]
    have h : t⁻¹ * t⁻¹ * (2 * t) = 2 * t⁻¹ := by field_simp
    rw [h, mul_smul, two_smul]
    abel
  have hzv : z.val *ᵥ v = w := by
    change (t⁻¹ • vecMulVec u (star u) - 1) *ᵥ v = w
    rw [sub_mulVec, smul_mulVec, one_mulVec, vecMulVec_mulVec, huv]
    funext j
    change t⁻¹ • (u j * algebraMap ℝ K t) - v j = w j
    rw [Algebra.algebraMap_eq_smul_one, mul_smul_comm, mul_one, smul_smul, inv_mul_cancel₀ ht,
      one_smul]
    exact add_sub_cancel_left _ _
  refine ⟨z, hz, ?_⟩
  change z.val * vecMulVec v (star v) * z.val = vecMulVec w (star w)
  have hrow : star v ᵥ* z.val = star w := by
    simpa only [star_mulVec, z.isHermitian.eq] using congrArg star hzv
  rw [mul_vecMulVec, vecMulVec_mul, hzv, hrow]

/-- Any two normalized column projections are conjugate by a Hermitian involution. -/
theorem exists_column_reflection
    (hn : ∀ c : K, star c * c = algebraMap ℝ K (‖c‖ ^ 2))
    (v w : Fin n → K) (hv : star v ⬝ᵥ v = 1) (hw : star w ⬝ᵥ w = 1) :
    ∃ z : HermMat K n, z * z = 1 ∧
      z.val * vecMulVec v (star v) * z.val = vecMulVec w (star w) := by
  let s := star w ⬝ᵥ v
  obtain ⟨a, ha⟩ := exists_phase hn s
  let y (i : Fin n) := w i * a
  have hy : star y ⬝ᵥ y = 1 := by
    change ∑ i, star (w i * (a : K)) * (w i * a) = 1
    calc
      _ = star (a : K) * ((∑ i, star (w i) * w i) * a) := by
        simp [star_mul, Finset.mul_sum, Finset.sum_mul, mul_assoc]
      _ = 1 := by change star (a : K) * ((star w ⬝ᵥ w) * a) = 1; simp [hw]
  have hyv : star y ⬝ᵥ v = algebraMap ℝ K ‖s‖ := by
    simpa [y, s, dotProduct, star_mul, mul_assoc, Finset.mul_sum] using ha
  obtain ⟨z, hz, hm⟩ := aligned_reflection v y hv hy ‖s‖ (norm_nonneg _) hyv
  refine ⟨z, hz, hm.trans ?_⟩
  ext i j
  change w i * (a : K) * star (w j * a) = w i * star (w j)
  rw [star_mul, mul_assoc, ← mul_assoc (a : K), a.property.2, one_mul]

end AlmostIdempotent.HermMat
