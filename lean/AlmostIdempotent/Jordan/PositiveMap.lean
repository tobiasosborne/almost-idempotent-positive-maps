/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.JBOrder

/-!
# Square-positive unital linear maps

## Implementation notes

The estimates use the order norm and a finite partition of the generator spectrum (HOS 3.2.4,
3.3.6 and 3.3.10, and t3-product-free, step 1).
-/

@[expose] public section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A B : Type*} [UnitalJBAlgebra A] [UnitalJBAlgebra B]

/-- Positivity for the intrinsic JB order, HOS 3.3.3. -/
def IsSquarePositive (S : A →ₗ[ℝ] B) : Prop := ∀ x : A, IsSquare x → IsSquare (S x)

/-- A unital positive linear map preserves the unit ball (HOS 3.3.10), pointwise in every
dimension. -/
theorem norm_map_le (S : A →ₗ[ℝ] B) (hS : IsSquarePositive S) (h1 : S 1 = 1) (x : A) :
    ‖S x‖ ≤ ‖x‖ := by
  apply (norm_le_iff_square_bounds _ (norm_nonneg x)).2
  obtain ⟨hl, hr⟩ := (norm_le_iff_square_bounds x (norm_nonneg x)).1 le_rfl
  exact ⟨by simpa [h1] using hS _ hl, by simpa [h1] using hS _ hr⟩

/-- A unital multiplicative linear equivalence preserves the JB norm (HOS 3.3.10). -/
theorem norm_map_iso (e : A ≃ₗ[ℝ] B) (h1 : e 1 = 1) (hm : ∀ x y, e (x * y) = e x * e y)
    (x : A) : ‖e x‖ = ‖x‖ := by
  have he : IsSquarePositive e.toLinearMap := by
    rintro _ ⟨z, rfl⟩
    exact ⟨e z, hm z z⟩
  have hi : IsSquarePositive e.symm.toLinearMap := by
    rintro _ ⟨z, rfl⟩
    refine ⟨e.symm z, e.injective ?_⟩
    simp [hm]
  exact le_antisymm (norm_map_le _ he h1 x) (by
    simpa using norm_map_le _ hi (show e.symm 1 = 1 by rw [← h1, e.symm_apply_apply]) (e x))

/-- Finite variance identity for a resolution of one (HOS 2.4.16, t3-product-free step 2.1). -/
theorem finite_variance {n : ℕ} (F : Fin n → B) (c : Fin n → ℝ) (h : ∑ i, F i = 1) :
    let b := ∑ i, c i • F i
    (∑ i, c i ^ 2 • F i) - b * b = ∑ i, quadraticRep (b - c i • 1) (F i) := by
  sorry

/-- Uniform linear interpolation of the identity and square on a compact real set,
as used with HOS 3.2.4 in t3-product-free step 2.2. -/
theorem exists_hat_partition (K : Set ℝ) [CompactSpace K] {ε : ℝ} (hε : 0 < ε) :
    ∃ (n : ℕ) (f : Fin n → C(K, ℝ)) (c : Fin n → ℝ), (∀ i t, 0 ≤ f i t) ∧
      ∑ i, f i = 1 ∧ ∑ i, c i • f i = ⟨Subtype.val, continuous_subtype_val⟩ ∧
      ‖(∑ i, c i ^ 2 • f i) - (⟨Subtype.val, continuous_subtype_val⟩ : C(K, ℝ)) ^ 2‖ < ε := by
  sorry

/-- Finite positive partition reproducing the first moment and approximating the second,
HOS 3.2.4 and t3-product-free step 2.2. -/
theorem exists_square_partition (x : A) {ε : ℝ} (hε : 0 < ε) :
    ∃ (n : ℕ) (F : Fin n → A) (c : Fin n → ℝ), (∀ i, IsSquare (F i)) ∧
      ∑ i, F i = 1 ∧ ∑ i, c i • F i = x ∧ ‖(∑ i, c i ^ 2 • F i) - x * x‖ < ε := by
  sorry

/-- Kadison's square inequality for abstract unital JB algebras, including all finite models.
HOS 3.2.4, 3.3.6, 3.3.10 and t3-product-free step 1. -/
theorem kadison_square (S : A →ₗ[ℝ] B) (hS : IsSquarePositive S) (h1 : S 1 = 1) (x : A) :
    IsSquare (S (x * x) - S x * S x) := by
  sorry

end AlmostIdempotent.RealJordanAlgebra
