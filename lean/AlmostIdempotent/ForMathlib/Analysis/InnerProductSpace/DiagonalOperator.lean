/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.InnerProductSpace.Positive
public import Mathlib.Analysis.CStarAlgebra.ContinuousLinearMap

/-!
# Operators diagonal in an orthonormal basis with real entries

Given an orthonormal basis `b` and real numbers `σ i`, `OrthonormalBasis.realDiagonal b σ` is the
operator `∑ i, σ i • |b i⟩⟨b i|`. It is self-adjoint, and it has norm at most one when every
`σ i` is a sign (`σ i ^ 2 = 1`).

## Implementation notes

The operator is written as a finite sum of real multiples of rank-one projections, so
self-adjointness is termwise. The norm bound uses the C⋆-identity: the square of the operator
is the identity.
-/

@[expose] public section

namespace OrthonormalBasis

open scoped InnerProductSpace

variable {𝕜 E ι : Type*} [RCLike 𝕜] [NormedAddCommGroup E] [InnerProductSpace 𝕜 E] [Fintype ι]

/-- The operator `∑ i, σ i • |b i⟩⟨b i|`, diagonal in the orthonormal basis `b` with real
diagonal entries `σ`. -/
noncomputable def realDiagonal (b : OrthonormalBasis ι 𝕜 E) (σ : ι → ℝ) : E →L[𝕜] E :=
  ∑ i, (σ i : 𝕜) • InnerProductSpace.rankOne 𝕜 (b i) (b i)

/-- The diagonal operator acts on the basis vectors by its diagonal entries. -/
theorem realDiagonal_apply_self (b : OrthonormalBasis ι 𝕜 E) (σ : ι → ℝ) (j : ι) :
    b.realDiagonal σ (b j) = (σ j : 𝕜) • b j := by
  classical
  simp only [realDiagonal, FunLike.coe_sum, Finset.sum_apply, FunLike.coe_smul, Pi.smul_apply,
    InnerProductSpace.rankOne_apply, b.inner_eq_ite, ite_smul, one_smul, zero_smul, smul_ite,
    smul_zero, Finset.sum_ite_eq', Finset.mem_univ, ite_true]

variable [CompleteSpace E]

/-- A diagonal operator with real entries is self-adjoint. -/
theorem isSelfAdjoint_realDiagonal (b : OrthonormalBasis ι 𝕜 E) (σ : ι → ℝ) :
    IsSelfAdjoint (b.realDiagonal σ) :=
  isSelfAdjoint_sum _ fun i _ ↦ (isSelfAdjoint_iff.mpr (RCLike.conj_ofReal (σ i))).smul
    (InnerProductSpace.isPositive_rankOne_self (𝕜 := 𝕜) (b i)).isSelfAdjoint

/-- A diagonal operator whose entries are signs has norm at most one. -/
theorem norm_realDiagonal_le_one (b : OrthonormalBasis ι 𝕜 E) (σ : ι → ℝ)
    (hσ : ∀ i, σ i ^ 2 = 1) : ‖b.realDiagonal σ‖ ≤ 1 := by
  have hsq : star (b.realDiagonal σ) * b.realDiagonal σ = 1 := by
    rw [(b.isSelfAdjoint_realDiagonal σ).star_eq]
    refine ContinuousLinearMap.coe_injective (b.toBasis.ext fun j ↦ ?_)
    rw [OrthonormalBasis.coe_toBasis]
    change b.realDiagonal σ (b.realDiagonal σ (b j)) = b j
    rw [realDiagonal_apply_self, map_smul, realDiagonal_apply_self, smul_smul,
      ← RCLike.ofReal_mul, ← sq, hσ, RCLike.ofReal_one, one_smul]
  have h := CStarRing.norm_star_mul_self (x := b.realDiagonal σ)
  rw [hsq] at h
  have h1 : ‖(1 : E →L[𝕜] E)‖ ≤ 1 := ContinuousLinearMap.norm_id_le
  nlinarith [norm_nonneg (b.realDiagonal σ)]

end OrthonormalBasis
