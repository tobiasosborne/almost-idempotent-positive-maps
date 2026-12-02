/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.InnerProductSpace.Trace
public import Mathlib.Analysis.InnerProductSpace.StarOrder
public import Mathlib.Analysis.CStarAlgebra.ContinuousLinearMap
public import Mathlib.Analysis.SpecialFunctions.ContinuousFunctionalCalculus.Rpow.Basic
public import Mathlib.LinearAlgebra.Complex.FiniteDimensional

/-!
# Left and right actions on Hilbert–Schmidt column families

## Implementation notes

An orthonormal basis identifies operators linearly with an ℓ² family of columns.
The family carries the Hilbert–Schmidt inner product, while operators retain their
usual operator norm.
-/

@[expose] public section

namespace OrthonormalBasis

open scoped InnerProductSpace

variable {ι E : Type*} [Fintype ι] [NormedAddCommGroup E] [InnerProductSpace ℂ E]
  [FiniteDimensional ℂ E] (b : OrthonormalBasis ι ℂ E)

local notation "B" => (E →L[ℂ] E)
local notation "H" => (PiLp 2 (fun _ : ι ↦ E))

/-- The family of columns of an operator in the given orthonormal basis. -/
noncomputable def columns : B ≃ₗ[ℂ] H :=
  LinearMap.toContinuousLinearMap.symm ≪≫ₗ (b.toBasis.constr ℂ).symm ≪≫ₗ
    (WithLp.linearEquiv 2 ℂ (ι → E)).symm

/-- Each column is the image of the corresponding basis vector. -/
@[simp] theorem columns_apply (a : B) (i : ι) : b.columns a i = a (b i) := rfl

/-- The inner product of column families is the Hilbert–Schmidt trace pairing. -/
theorem inner_columns (a c : B) :
    ⟪b.columns a, b.columns c⟫_ℂ = LinearMap.trace ℂ E (star a * c).toLinearMap := by
  rw [PiLp.inner_apply, LinearMap.trace_eq_sum_inner _ b]
  exact Finset.sum_congr rfl fun i _ ↦ (a.adjoint_inner_right (b i) (c (b i))).symm

/-- Left multiplication on Hilbert–Schmidt columns. -/
noncomputable def leftMul (a : B) : H →L[ℂ] H :=
  LinearMap.toContinuousLinearMap (b.columns.conj (LinearMap.mulLeft ℂ a))

/-- Right multiplication on Hilbert–Schmidt columns. -/
noncomputable def rightMul (a : B) : H →L[ℂ] H :=
  LinearMap.toContinuousLinearMap (b.columns.conj (LinearMap.mulRight ℂ a))

/-- The left action on a column family represents the ordinary left product. -/
@[simp] theorem leftMul_columns (a x : B) : b.leftMul a (b.columns x) = b.columns (a * x) := by
  simp [leftMul, LinearEquiv.conj_apply]

/-- The right action on a column family represents the ordinary right product. -/
@[simp] theorem rightMul_columns (a x : B) : b.rightMul a (b.columns x) = b.columns (x * a) := by
  simp [rightMul, LinearEquiv.conj_apply]

/-- Endomorphisms of the column space agree if they agree on all operators' columns. -/
theorem columns_ext {f g : H →L[ℂ] H} (h : ∀ x : B, f (b.columns x) = g (b.columns x)) :
    f = g := ContinuousLinearMap.ext fun y ↦ by
  obtain ⟨x, rfl⟩ := b.columns.surjective y
  exact h x

/-- Left and right multiplication commute on column space. -/
theorem commute_leftMul_rightMul (a c : B) : Commute (b.leftMul a) (b.rightMul c) := by
  apply b.columns_ext
  intro x
  change b.leftMul a (b.rightMul c _) = b.rightMul c (b.leftMul a _)
  simp [mul_assoc]

/-- The adjoint of the left action is left multiplication by the adjoint. -/
theorem star_leftMul (a : B) : star (b.leftMul a) = b.leftMul (star a) := by
  symm
  apply (ContinuousLinearMap.eq_adjoint_iff _ _).mpr
  intro x y
  obtain ⟨x, rfl⟩ := b.columns.surjective x
  obtain ⟨y, rfl⟩ := b.columns.surjective y
  simp [b.inner_columns, mul_assoc]

/-- The adjoint of the right action is right multiplication by the adjoint. -/
theorem star_rightMul (a : B) : star (b.rightMul a) = b.rightMul (star a) := by
  symm
  apply (ContinuousLinearMap.eq_adjoint_iff _ _).mpr
  intro x y
  obtain ⟨x, rfl⟩ := b.columns.surjective x
  obtain ⟨y, rfl⟩ := b.columns.surjective y
  simp only [rightMul_columns, inner_columns, star_mul, star_star, ← mul_assoc]
  exact (LinearMap.trace_mul_cycle ℂ (star x).toLinearMap y.toLinearMap a.toLinearMap).symm

/-- The left action preserves addition. -/
theorem leftMul_add (a c : B) : b.leftMul (a + c) = b.leftMul a + b.leftMul c := by
  apply b.columns_ext
  simp [add_mul]

/-- The right action preserves addition. -/
theorem rightMul_add (a c : B) : b.rightMul (a + c) = b.rightMul a + b.rightMul c := by
  apply b.columns_ext
  simp [mul_add]

/-- The left action preserves multiplication. -/
theorem leftMul_mul (a c : B) : b.leftMul (a * c) = b.leftMul a * b.leftMul c := by
  apply b.columns_ext
  intro x
  change _ = b.leftMul a (b.leftMul c _)
  simp [mul_assoc]

/-- The right action reverses multiplication. -/
theorem rightMul_mul (a c : B) : b.rightMul (a * c) = b.rightMul c * b.rightMul a := by
  apply b.columns_ext
  intro x
  change _ = b.rightMul c (b.rightMul a _)
  simp [mul_assoc]

/-- Left multiplication by a positive operator is positive on column space. -/
theorem leftMul_nonneg {a : B} (ha : 0 ≤ a) : 0 ≤ b.leftMul a := by
  have he : star (CFC.sqrt a) * CFC.sqrt a = a := by
    rw [(CFC.sqrt_nonneg a).isSelfAdjoint.star_eq, CFC.sqrt_mul_sqrt_self _ ha]
  rw [← he, b.leftMul_mul, ← b.star_leftMul]
  exact star_mul_self_nonneg _

/-- Right multiplication by a positive operator is positive on column space. -/
theorem rightMul_nonneg {a : B} (ha : 0 ≤ a) : 0 ≤ b.rightMul a := by
  have he : CFC.sqrt a * star (CFC.sqrt a) = a := by
    rw [(CFC.sqrt_nonneg a).isSelfAdjoint.star_eq, CFC.sqrt_mul_sqrt_self _ ha]
  rw [← he, b.rightMul_mul, ← b.star_rightMul]
  exact star_mul_self_nonneg _

end OrthonormalBasis
