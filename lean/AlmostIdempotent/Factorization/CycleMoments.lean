/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.RectangularLift
public import AlmostIdempotent.Factorization.CycleMoments.Covariance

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

open CycleMoments

/-- Turn cyclic signed samples into the equal-weight distribution indexed by an initial
segment of the naturals. The linear extension tests (xO,O) at x. -/
private theorem ofPhaseBasis {F : Type*} [Ring F] [StarRing F] [Algebra ℝ F] [StarModule ℝ F]
    {d m r : ℕ} [NeZero d] (u : PhaseBasis F d) (hm : 1 ≤ m) (hr : m ≤ r) :
    Nonempty (ColumnDistribution F m r) := by
  classical
  have : NeZero r := ⟨by omega⟩
  let Ω := Fin d × Fin r × (Fin m → Bool)
  let e := (Fintype.equivFin Ω).symm
  let O := fun p : Ω ↦ sample u hr p.2.1 p.1 p.2.2
  refine ⟨{ count := Fintype.card Ω, count_pos := Fintype.card_pos, sample := O ∘ e,
            orthonormal := fun i ↦ sample_isometry u hr _ _ _, mean_projection := ?_,
            second_moment := ?_ }⟩
  · simp only [Function.comp_apply]
    rw [e.sum_comp (fun p ↦ O p * (O p).conjTranspose)]
    change _ • (∑ p : Fin d × Fin r × (Fin m → Bool), _) = _
    simp only [O, Fintype.sum_prod_type]
    simp_rw [Finset.sum_comm (γ := Fin r) (α := Fin m → Bool), sum_projection]
    simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, ← Nat.cast_smul_eq_nsmul ℝ,
      smul_smul, Ω, Fintype.card_prod, Nat.cast_mul, Fintype.card_fin]
    congr 1
    have hd := NeZero.ne d
    have hr₀ := NeZero.ne r
    have hε := Fintype.card_pos (α := Fin m → Bool)
    field_simp
  · intro A _ _ Q
    let L : HermMat F r →ₗ[ℝ] A :=
      { toFun := fun x ↦ ∑ p : Ω, Q (x.val * O p) (O p)
        map_add' := fun x y ↦ by simp [Matrix.add_mul, Finset.sum_add_distrib]
        map_smul' := fun t x ↦ by simp [Matrix.smul_mul, Finset.smul_sum] }
    refine ⟨(Fintype.card Ω : ℝ)⁻¹ • L, fun b ↦ ?_⟩
    simp only [LinearMap.smul_apply, Function.comp_apply]
    rw [e.sum_comp (fun p ↦ Q (b.val * O p) (b.val * O p))]
    exact congrArg (fun x : A ↦ (Fintype.card Ω : ℝ)⁻¹ • x) (sample_covariance u hr b Q)

/-- Coordinates of the four quaternion basis vectors. -/
private theorem quaternionBasis_apply (i : Fin 4) :
    (QuaternionAlgebra.basisOneIJK (-1 : ℝ) 0 (-1)) i =
      (let v : Fin 4 → ℝ := Pi.single i 1
       (⟨v 0, v 1, v 2, v 3⟩ : ℍ[ℝ])) := by
  rw [QuaternionAlgebra.basisOneIJK, Module.Basis.coe_ofEquivFun]
  rfl

/-- Complex phases give isotropic real column covariances, ⟨1⟩8 ⟨2⟩1. -/
theorem complexColumnDistribution {m r : ℕ} (hm : 1 ≤ m) (hr : m ≤ r) :
    Nonempty (ColumnDistribution ℂ m r) := by
  refine ofPhaseBasis (d := 2) ?_ hm hr
  refine ⟨Complex.basisOneI, ?_, ?_, ?_⟩
  · intro i
    fin_cases i <;> norm_num [Complex.coe_basisOneI, Complex.star_def]
  · intro i
    fin_cases i <;> norm_num [Complex.coe_basisOneI, Complex.star_def]
  · intro a i j
    fin_cases i <;> fin_cases j <;> simp [Complex.mul_re, Complex.mul_im]

/-- Quaternion units give isotropic real four-coordinate covariances, ⟨1⟩8 ⟨2⟩1. -/
theorem quaternionColumnDistribution {m r : ℕ} (hm : 1 ≤ m) (hr : m ≤ r) :
    Nonempty (ColumnDistribution ℍ[ℝ] m r) := by
  refine ofPhaseBasis (d := 4) ?_ hm hr
  refine ⟨QuaternionAlgebra.basisOneIJK (-1) 0 (-1), ?_, ?_, ?_⟩
  · intro i
    fin_cases i <;> ext <;> norm_num [quaternionBasis_apply, Pi.single_apply,
      Quaternion.re_mul, Quaternion.imI_mul, Quaternion.imJ_mul, Quaternion.imK_mul]
  · intro i
    fin_cases i <;> ext <;> norm_num [quaternionBasis_apply, Pi.single_apply,
      Quaternion.re_mul, Quaternion.imI_mul, Quaternion.imJ_mul, Quaternion.imK_mul]
  · intro a i j
    fin_cases i <;> fin_cases j <;> norm_num [quaternionBasis_apply, Pi.single_apply,
      QuaternionAlgebra.coe_basisOneIJK_repr, Quaternion.re_mul, Quaternion.imI_mul,
      Quaternion.imJ_mul, Quaternion.imK_mul]

end AlmostIdempotent.Factorization
