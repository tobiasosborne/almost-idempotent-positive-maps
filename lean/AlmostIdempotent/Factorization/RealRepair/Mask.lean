/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.RealRepair.Column
public import AlmostIdempotent.Factorization.RealRepair.Bernoulli

/-!
# Retained-diagonal masks for real matrix columns

## Implementation notes

On the two complementary coordinate subspaces the cross term is bounded
using Cauchy–Schwarz and the identity for the sum of their squared lengths.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.RealRepair

open HermMat Matrix
open scoped Matrix

variable {n : ℕ}


/-- The diagonal embedding in the symmetric matrices. -/
noncomputable def diagMap : (Fin n → ℝ) →ₗ[ℝ] HermMat ℝ n where
  toFun z := ⟨diagonal z, isHermitian_diagonal_iff.mpr fun _ ↦ IsSelfAdjoint.all _⟩
  map_add' _ _ := HermMat.ext (diagonal_add _ _).symm
  map_smul' _ _ := HermMat.ext (diagonal_smul ..)

/-- The coordinate projection of a subset. -/
noncomputable def proj (q : Finset (Fin n)) : HermMat ℝ n :=
  diagMap (fun i ↦ if i ∈ q then 1 else 0)

/-- Symmetrize a real matrix by adding its transpose. -/
def symmMap : Matrix (Fin n) (Fin n) ℝ →ₗ[ℝ] HermMat ℝ n where
  toFun M := ⟨M + Mᵀ, isHermitian_iff_isSymm.mpr (by simp [Matrix.IsSymm, add_comm])⟩
  map_add' _ _ := HermMat.ext (by simp [add_add_add_comm])
  map_smul' _ _ := HermMat.ext (by simp [smul_add])

/-- The symmetric mask with the selected diagonal retained. -/
noncomputable def mask (B : Matrix (Fin n) (Fin n) ℝ) (q : Finset (Fin n)) : HermMat ℝ n :=
  symmMap ((proj qᶜ).val * B * (proj q).val) +
    diagMap (fun j ↦ if j ∈ q then B j j else 0)

/-- Moving a real symmetric factor across a matrix coefficient. -/
theorem real_dot_mulVec (a : HermMat ℝ n) (u v : (Fin n → ℝ)) :
    u ⬝ᵥ (a.val *ᵥ v) = (a.val *ᵥ u) ⬝ᵥ v := by
  rw [dotProduct_mulVec]
  congr 1
  simpa only [a.isHermitian.isSymm.eq] using vecMul_transpose a.val u

/-- The matrix acts on the Euclidean column space with norm at most its Jordan norm. -/
theorem norm_mulVec_le (a : HermMat ℝ n) (u : Fin n → ℝ) :
    ‖WithLp.toLp 2 (a.val *ᵥ u)‖ ≤ ‖a‖ * ‖WithLp.toLp 2 u‖ := by
  apply (sq_le_sq₀ (norm_nonneg _) (by positivity)).mp
  have he := (norm_le_iff_realEval (a * a) (norm_nonneg _)).mp le_rfl u
  rw [IsJBNorm.norm_sq] at he
  rw [mul_pow, ← realEval_one]
  have h2 : realEval (a.val *ᵥ u) 1 = realEval u (a * a) := by
    simp only [realEval, LinearMap.coe_mk, AddHom.coe_mk, square_val, one_val, one_mulVec]
    rw [← mulVec_mulVec, real_dot_mulVec a u]
  rw [h2]
  exact (le_abs_self _).trans he

/-- The norm bound survives a permutation of the columns. -/
private theorem norm_permuted_mulVec (a : HermMat ℝ n) (π : Equiv.Perm (Fin n))
    (u : Fin n → ℝ) :
    ‖WithLp.toLp 2 (a.val.submatrix id π *ᵥ u)‖ ≤ ‖a‖ * ‖WithLp.toLp 2 u‖ := by
  rw [submatrix_mulVec_equiv]
  apply (norm_mulVec_le a (u ∘ π.symm)).trans_eq
  congr 1
  apply (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
  simpa only [EuclideanSpace.real_norm_sq_eq, PiLp.toLp_apply, Function.comp_apply] using
    π.symm.sum_comp (fun j ↦ (u j) ^ 2)

/-- The complementary coordinate projections split the squared length. -/
private theorem norm_proj_split (q : Finset (Fin n)) (u : Fin n → ℝ) :
    ‖WithLp.toLp 2 ((proj q).val *ᵥ u)‖ ^ 2 +
      ‖WithLp.toLp 2 ((proj qᶜ).val *ᵥ u)‖ ^ 2 = ‖WithLp.toLp 2 u‖ ^ 2 := by
  simp only [EuclideanSpace.real_norm_sq_eq, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl fun j _ ↦ ?_
  by_cases hj : j ∈ q <;> simp [proj, diagMap, mulVec_diagonal, hj]

/-- Cauchy–Schwarz for the ordinary real dot product of two columns. -/
theorem abs_dot_le (u v : (Fin n → ℝ)) :
    |u ⬝ᵥ v| ≤ ‖WithLp.toLp 2 u‖ * ‖WithLp.toLp 2 v‖ := by
  simpa [EuclideanSpace.inner_toLp_toLp, dotProduct_comm v u] using
    abs_real_inner_le_norm (WithLp.toLp 2 u) (WithLp.toLp 2 v)

/-- A diagonal matrix has norm at most the maximum absolute diagonal entry. -/
theorem norm_diag_le (d : Fin n → ℝ) {t : ℝ} (ht : 0 ≤ t) (hd : ∀ i, |d i| ≤ t) :
    ‖diagMap d‖ ≤ t := by
  apply (norm_le_iff_realEval _ ht).2
  intro u
  change |∑ j, u j * (diagonal d *ᵥ u) j| ≤ _
  rw [EuclideanSpace.real_norm_sq_eq (WithLp.toLp 2 u), Finset.mul_sum]
  apply (Finset.abs_sum_le_sum_abs ..).trans
  apply Finset.sum_le_sum fun j _ ↦ ?_
  simp only [mulVec_diagonal, abs_mul, ← sq_abs (u j)]
  calc
    _ ≤ |u j| * (t * |u j|) := by gcongr; exact hd j
    _ = _ := by ring

/-- A coordinate projection is a contraction. -/
theorem norm_proj_le (q : Finset (Fin n)) : ‖proj q‖ ≤ 1 :=
  norm_diag_le _ zero_le_one fun j ↦ by split <;> norm_num

/-- The off-diagonal part has norm at most the column operator norm, at every subset size. -/
private theorem offdiag_bound (a : HermMat ℝ n) (π : Equiv.Perm (Fin n)) (q : Finset (Fin n)) :
    ‖symmMap ((proj qᶜ).val * a.val.submatrix id π * (proj q).val)‖ ≤ ‖a‖ := by
  apply (norm_le_iff_realEval _ (norm_nonneg _)).2
  intro u
  let v := (proj q).val *ᵥ u
  let w := (proj qᶜ).val *ᵥ u
  let B := a.val.submatrix id π
  let Z := (proj qᶜ).val * B * (proj q).val
  have hz : u ⬝ᵥ (Z *ᵥ u) = w ⬝ᵥ (B *ᵥ v) := by
    simp only [Z, ← mulVec_mulVec, real_dot_mulVec (proj qᶜ)]
    rfl
  change |u ⬝ᵥ ((Z + Zᵀ) *ᵥ u)| ≤ _
  rw [add_mulVec, dotProduct_add, dotProduct_transpose_mulVec, hz, ← two_mul, abs_mul, abs_two]
  calc
    _ ≤ 2 * (‖WithLp.toLp 2 w‖ * (‖a‖ * ‖WithLp.toLp 2 v‖)) := by
      gcongr
      exact (abs_dot_le ..).trans (mul_le_mul_of_nonneg_left (norm_permuted_mulVec ..)
        (norm_nonneg _))
    _ ≤ ‖a‖ * (‖WithLp.toLp 2 v‖ ^ 2 + ‖WithLp.toLp 2 w‖ ^ 2) := by
      have hsq := mul_nonneg (norm_nonneg a) (sq_nonneg (‖WithLp.toLp 2 v‖ - ‖WithLp.toLp 2 w‖))
      have key : ‖a‖ * (‖WithLp.toLp 2 v‖ ^ 2 + ‖WithLp.toLp 2 w‖ ^ 2) -
          2 * (‖WithLp.toLp 2 w‖ * (‖a‖ * ‖WithLp.toLp 2 v‖)) =
          ‖a‖ * (‖WithLp.toLp 2 v‖ - ‖WithLp.toLp 2 w‖) ^ 2 := by ring
      rw [← sub_nonneg, key]
      exact hsq
    _ = _ := congrArg (‖a‖ * ·) (norm_proj_split q u)

/-- The retained-diagonal mask costs a factor of two. -/
theorem norm_mask_le (a : HermMat ℝ n) (π : Equiv.Perm (Fin n)) (q : Finset (Fin n)) :
    ‖mask (a.val.submatrix id π) q‖ ≤ 2 * ‖a‖ := by
  apply (norm_add_le ..).trans
  rw [two_mul]
  apply add_le_add (offdiag_bound ..) (norm_diag_le _ (norm_nonneg _) ?_)
  intro j
  split
  · have hh := norm_mulVec_le a (Pi.single (π j) 1)
    rw [PiLp.toLp_single, PiLp.norm_single, norm_one, mul_one] at hh
    exact le_of_eq_of_le (by simp) ((PiLp.norm_apply_le _ j).trans hh)
  · simp

/-- Coordinatewise multiplication by a fixed vector on the diagonal. -/
private theorem polynomial_selected (c : Fin n → ℝ) :
    CubePolynomial 1 (fun q : Finset (Fin n) ↦ fun j ↦ if j ∈ q then c j else 0) := by
  have H := CubePolynomial.sum (Finset.univ : Finset (Fin n)) (d := 1)
    (fun j _ ↦ (CubePolynomial.term (d := 1) {j} (c j) (by simp)).map
      (LinearMap.single ℝ (fun _ : Fin n ↦ ℝ) j))
  convert H using 1
  funext q j
  simp [Finset.sum_apply, Pi.single_apply]

/-- A coordinate projection is a degree-one cube polynomial. -/
theorem polynomial_proj : CubePolynomial 1 (proj (n := n)) := by
  have H := (polynomial_selected (fun _ : Fin n ↦ (1 : ℝ))).map diagMap
  exact H

/-- Forgetting the symmetry of a real matrix is linear. -/
def valMap : HermMat ℝ n →ₗ[ℝ] Matrix (Fin n) (Fin n) ℝ where
  toFun := HermMat.val
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

/-- The mask is a cube polynomial of degree at most two. -/
theorem polynomial_mask (B : Matrix (Fin n) (Fin n) ℝ) : CubePolynomial 2 (mask B) := by
  have hQ := polynomial_proj.map (valMap (n := n))
  have hP : CubePolynomial 1 (fun q : Finset (Fin n) ↦ (proj qᶜ).val) := by
    convert (CubePolynomial.const (1 : Matrix (Fin n) (Fin n) ℝ) 1).add
      (hQ.map (-LinearMap.id)) using 1
    funext q
    ext k l
    by_cases h : k = l <;> by_cases hj : l ∈ q <;>
      simp [h, hj, proj, diagMap, diagonal, valMap]
  let M := LinearMap.mul ℝ (Matrix (Fin n) (Fin n) ℝ)
  exact ((hP.map (M.flip B)).bilin hQ M |>.map symmMap).add
    (((polynomial_selected fun j ↦ B j j).map diagMap).mono (by decide))

/-- The empty mask vanishes. -/
theorem mask_empty (B : Matrix (Fin n) (Fin n) ℝ) : mask B ∅ = 0 := by
  apply HermMat.ext
  simp [mask, proj, symmMap, diagMap]

/-- The singleton mask is exactly the symmetric lift of the selected column. -/
theorem mask_singleton (B : Matrix (Fin n) (Fin n) ℝ) (j : Fin n) :
    mask B {j} = lift j (fun k ↦ B k j) := by
  apply HermMat.ext
  ext k l
  by_cases hk : k = j <;> by_cases hl : l = j <;> by_cases hkl : k = l <;>
    subst_vars <;>
    simp_all [mask, proj, diagMap, symmMap, lift, Matrix.mul_diagonal, Matrix.diagonal_mul,
      Pi.single_apply, vecMulVec]

end AlmostIdempotent.Factorization.RealRepair
