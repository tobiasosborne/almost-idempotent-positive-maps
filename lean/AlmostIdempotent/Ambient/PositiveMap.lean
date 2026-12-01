/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Ambient.Defs
public import Mathlib.Analysis.CStarAlgebra.PositiveLinearMap
public import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Order

/-!
# Basic properties of positive unital maps on `B(H)`

For a positive linear `Φ` on `B(H)`, `dim H < ∞`:

* `Φ` commutes with the adjoint and maps hermitian elements to hermitian elements;
* if `Φ` is also unital, `-‖a‖ ≤ Φ a ≤ ‖a‖` and `‖Φ a‖ ≤ ‖a‖` for hermitian `a`
  (`dictionary.tex`, "Norms of maps"; node `n1-spectral` step ⟨1⟩2);
* `‖Φ X‖ ≤ 2 ‖X‖` for all `X` (split into hermitian and skew-hermitian parts).

## Implementation notes

Bundling the map as a `PositiveLinearMap` gives access to Mathlib’s star and order lemmas.
The operator norm of the identity is at most one even when the Hilbert space is zero.
-/

@[expose] public section

namespace AlmostIdempotent

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

/-- A positive map on `B(H)` commutes with the adjoint. -/
theorem IsPositiveMap.map_star {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} (hΦ : IsPositiveMap Φ)
    (X : E →L[ℂ] E) : Φ (star X) = star (Φ X) := by
  exact StarHomClass.map_star (PositiveLinearMap.mk₀ Φ hΦ) X

/-- A positive map on `B(H)` maps hermitian elements to hermitian elements. -/
theorem IsPositiveMap.isSelfAdjoint_map {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} (hΦ : IsPositiveMap Φ)
    {a : E →L[ℂ] E} (ha : IsSelfAdjoint a) : IsSelfAdjoint (Φ a) := by
  exact ha.map' (PositiveLinearMap.mk₀ Φ hΦ)

omit [FiniteDimensional ℂ E] in
/-- A positive map is monotone. -/
theorem IsPositiveMap.monotone [FiniteDimensional ℂ E] {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)}
    (hΦ : IsPositiveMap Φ) {a b : E →L[ℂ] E} (hab : a ≤ b) : Φ a ≤ Φ b := by
  exact (PositiveLinearMap.mk₀ Φ hΦ).monotone hab

/-- A positive unital map is contractive on hermitian elements. -/
theorem IsPositiveMap.norm_map_le_of_isSelfAdjoint {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)}
    (hΦ : IsPositiveMap Φ) (h1 : Φ 1 = 1) {a : E →L[ℂ] E} (ha : IsSelfAdjoint a) :
    ‖Φ a‖ ≤ ‖a‖ := by
  have hscalar : Φ (algebraMap ℝ (E →L[ℂ] E) ‖a‖) = ‖a‖ • 1 := by
    rw [Algebra.algebraMap_eq_smul_one, Φ.map_smul_of_tower, h1]
  have hlo := hΦ.monotone ha.neg_algebraMap_norm_le_self
  have hhi := hΦ.monotone ha.le_algebraMap_norm_self
  rw [map_neg, hscalar] at hlo
  rw [hscalar] at hhi
  have h := IsSelfAdjoint.norm_le_max_of_le_of_le hlo hhi (hΦ.isSelfAdjoint_map ha)
  simp only [norm_neg, max_self, norm_smul, norm_norm] at h
  exact h.trans ((mul_le_mul_of_nonneg_left ContinuousLinearMap.norm_id_le (norm_nonneg a)).trans_eq
    (mul_one _))

/-- A positive unital map has norm at most `2` on all of `B(H)`. -/
theorem IsPositiveMap.norm_map_le_two_mul {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)}
    (hΦ : IsPositiveMap Φ) (h1 : Φ 1 = 1) (X : E →L[ℂ] E) : ‖Φ X‖ ≤ 2 * ‖X‖ := by
  calc
    ‖Φ X‖ = ‖Φ (realPart X) + Complex.I • Φ (imaginaryPart X)‖ := by
      rw [← map_smul, ← map_add, realPart_add_I_smul_imaginaryPart]
    _ ≤ ‖Φ (realPart X)‖ + ‖Complex.I • Φ (imaginaryPart X)‖ := norm_add_le _ _
    _ ≤ ‖X‖ + ‖X‖ := by
      rw [norm_smul, Complex.norm_I, one_mul]
      exact add_le_add
        ((hΦ.norm_map_le_of_isSelfAdjoint h1 (realPart X).2).trans (realPart.norm_le X))
        ((hΦ.norm_map_le_of_isSelfAdjoint h1 (imaginaryPart X).2).trans (imaginaryPart.norm_le X))
    _ = 2 * ‖X‖ := (two_mul _).symm

end AlmostIdempotent
