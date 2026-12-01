/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Inputs.EffrosStormer
public import Mathlib.Analysis.CStarAlgebra.GelfandNaimarkSegal
public import Mathlib.Analysis.CStarAlgebra.Projection

/-!
# The null subspace of a positive projection

## Implementation notes

We construct the kernel of the density of the pulled-back trace without choosing matrix
coordinates. A vector belongs to this kernel precisely when every rank-one operator with
that output vector is killed. Cauchy–Schwarz for the pulled-back vector functionals gives
the equivalent square-null criterion used in the Kadison argument.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

open InnerProductSpace
open scoped ComplexOrder

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "A" => E →L[ℂ] E

/-- Vector evaluation of the output as a positive functional on the input. -/
private noncomputable def vectorFunctional {P : A →ₗ[ℂ] A} (h : Inputs.Projection P)
    (v : E) : A →ₚ[ℂ] ℂ :=
  PositiveLinearMap.mk₀
    { toFun := fun x => inner ℂ v (P x v)
      map_add' := by simp [inner_add_right]
      map_smul' := by simp [inner_smul_right] }
    fun x hx =>
      (ContinuousLinearMap.nonneg_iff_isPositive.mp (h.positive x hx)).inner_nonneg_right v

/-- Cauchy–Schwarz for each vector functional kills the entire mixed product. -/
private theorem map_mixed_zero {P : A →ₗ[ℂ] A} (h : Inputs.Projection P)
    {a : A} (ha : P (star a * a) = 0) (b : A) : P (star a * b) = 0 := by
  apply ContinuousLinearMap.coe_injective
  apply (inner_map_self_eq_zero _).mp
  intro v
  let f := vectorFunctional h v
  have hf : f (star a * a) = 0 := by change inner ℂ v (P _ v) = 0; simp [ha]
  have hb := PositiveLinearMap.norm_map_star_mul_le f a b
  rw [hf, norm_zero, Real.sqrt_zero, zero_mul, norm_le_zero_iff] at hb
  exact inner_eq_zero_symm.mp hb

/-- Vectors whose rank-one operators are invisible to the projection. -/
noncomputable def nullSubspace (P : A →ₗ[ℂ] A) : Submodule ℂ E where
  carrier := {v | ∀ w : E, P (rankOne ℂ v w) = 0}
  zero_mem' := by simp
  add_mem' {x y} hx hy w := by simp only [map_add, add_apply, hx w, hy w,
    add_zero]
  smul_mem' c x hx w := by simp only [map_smul, smul_apply, hx w, smul_zero]

/-- Every operator with range in the null subspace is killed. -/
private theorem map_zero_of_range_null {P : A →ₗ[ℂ] A} {a : A}
    (ha : ∀ v, a v ∈ nullSubspace P) : P a = 0 := by
  classical
  let b := stdOrthonormalBasis ℂ E
  have hid : ∑ i, rankOne ℂ (b i) (b i) = (1 : A) := b.sum_rankOne_eq_id
  conv_lhs => rw [← mul_one a, ← hid, Finset.mul_sum, map_sum]
  exact Finset.sum_eq_zero fun i _ => by
    change P (a ∘L rankOne ℂ (b i) (b i)) = 0
    rw [comp_rankOne]
    exact ha _ _

/-- The adjoint of a square-null operator has range in the null subspace. -/
private theorem adjoint_mem_null {P : A →ₗ[ℂ] A} (h : Inputs.Projection P)
    {a : A} (ha : P (star a * a) = 0) (v : E) : (star a) v ∈ nullSubspace P := by
  intro w
  rw [← comp_rankOne v w (star a)]
  exact map_mixed_zero h ha _

/-- The complementary projection is the largest killed projection. -/
theorem nullSubspace_support {P : A →ₗ[ℂ] A} (h : Inputs.Projection P) :
    Inputs.Support P (nullSubspace P)ᗮ.starProjection := by
  let K := nullSubspace P
  have he : IsStarProjection Kᗮ.starProjection := isStarProjection_starProjection
  have hq : 1 - Kᗮ.starProjection = K.starProjection := by
    rw [K.starProjection_orthogonal', sub_sub_cancel]
  refine ⟨he.isSelfAdjoint, he.isIdempotentElem, ?_, ?_⟩
  · rw [show (nullSubspace P) = K from rfl, hq]
    exact map_zero_of_range_null (K.starProjection_apply_mem)
  · intro p hsa hid hp
    change p ≤ 1 - Kᗮ.starProjection
    rw [hq]
    apply ((show IsStarProjection p from ⟨hid, hsa⟩).le_iff_mul_eq_right
      isStarProjection_starProjection).mpr
    apply ContinuousLinearMap.ext
    intro v
    exact K.starProjection_eq_self_iff.mpr (by
      have hh := adjoint_mem_null h (a := p) (by rwa [hsa.star_eq, hid]) v
      rwa [hsa.star_eq] at hh)

/-- Removing the null rows and columns leaves every output unchanged. -/
theorem map_nullSubspace_compression {P : A →ₗ[ℂ] A} (h : Inputs.Projection P) (x : A) :
    let e := (nullSubspace P)ᗮ.starProjection
    P (e * x * e) = P x := by
  let K := nullSubspace P
  let q := K.starProjection
  have hq : ∀ y : A, P (q * y) = 0 :=
    fun y => map_zero_of_range_null fun v => K.starProjection_apply_mem (y v)
  have hqr (y : A) : P (y * q) = 0 := by
    have hh := congrArg star (hq (star y))
    simpa only [← h.positive.map_star, star_mul, star_star, star_zero,
      (isSelfAdjoint_starProjection K).star_eq, q] using hh
  change P (Kᗮ.starProjection * x * Kᗮ.starProjection) = P x
  rw [K.starProjection_orthogonal']
  change P ((1 - q) * x * (1 - q)) = P x
  rw [mul_sub, mul_one, map_sub, hqr, sub_zero, sub_mul, one_mul, map_sub, hq, sub_zero]

/-- A square-null operator vanishes on the support. -/
theorem mul_support_zero {P : A →ₗ[ℂ] A} (h : Inputs.Projection P) {a : A}
    (ha : P (star a * a) = 0) : a * (nullSubspace P)ᗮ.starProjection = 0 := by
  let K := nullSubspace P
  have hh : K.starProjection * star a = star a := ContinuousLinearMap.ext fun v =>
    K.starProjection_eq_self_iff.mpr (adjoint_mem_null h ha v)
  have hh' : a * K.starProjection = a := by
    simpa only [star_mul, star_star, (isSelfAdjoint_starProjection K).star_eq] using
      congrArg star hh
  change a * Kᗮ.starProjection = 0
  rw [K.starProjection_orthogonal', mul_sub, mul_one, hh', sub_self]

end AlmostIdempotent.SideResult
