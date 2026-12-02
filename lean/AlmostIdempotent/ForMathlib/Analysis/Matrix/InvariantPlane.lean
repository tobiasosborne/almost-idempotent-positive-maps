/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.InnerProductSpace.Spectrum
public import Mathlib.Analysis.InnerProductSpace.ProdL2
public import Mathlib.LinearAlgebra.Matrix.Determinant.Basic

/-!
# Invariant planes of a real orthogonal operator

## Implementation notes

An eigenvector of the symmetric part and its image span a cyclic plane unless
the vector itself is an eigenvector. The cyclic basis gives determinant one.
-/

@[expose] public section

noncomputable section

open Module Matrix Submodule
open scoped InnerProductSpace

namespace LinearIsometryEquiv

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]

/-- Restrict an isometry to a finite-dimensional invariant subspace. -/
def restrictInvariant (f : E ≃ₗᵢ[ℝ] E) (W : Submodule ℝ E)
    (h : ∀ x ∈ W, f x ∈ W) : W ≃ₗᵢ[ℝ] W :=
  let g : W →ₗᵢ[ℝ] W := ⟨f.toLinearMap.restrict h, fun x ↦ f.norm_map x⟩
  .ofSurjective g (LinearMap.injective_iff_surjective.mp g.injective)

/-- The restriction acts on ambient vectors by the original operator. -/
@[simp] theorem restrictInvariant_apply (f : E ≃ₗᵢ[ℝ] E) (W : Submodule ℝ E)
    (h : ∀ x ∈ W, f x ∈ W) (x : W) : (f.restrictInvariant W h x : E) = f x := rfl

/-- An orthogonal operator also preserves the orthogonal complement of an invariant subspace. -/
theorem invariant_orthogonal (f : E ≃ₗᵢ[ℝ] E) (W : Submodule ℝ E)
    (h : ∀ x ∈ W, f x ∈ W) : ∀ x ∈ Wᗮ, f x ∈ Wᗮ := by
  intro x hx y hy
  obtain ⟨z, hz⟩ := (f.restrictInvariant W h).surjective ⟨y, hy⟩
  have he : f z = y := congrArg Subtype.val hz
  rw [← he, f.inner_map_map]
  exact hx z z.prop

/-- A pair of independent columns on which the coordinate matrix has determinant one
spans an invariant oriented plane. -/
private theorem plane_of_columns (f : E ≃ₗᵢ[ℝ] E) (w : Fin 2 → E)
    (hw : LinearIndependent ℝ w) (A : Matrix (Fin 2) (Fin 2) ℝ) (hd : A.det = 1)
    (hf : ∀ j, f (w j) = ∑ i, A i j • w i) :
    ∃ (W : Submodule ℝ E) (h : ∀ x ∈ W, f x ∈ W),
      finrank ℝ W = 2 ∧ (f.restrictInvariant W h).toLinearMap.det = 1 := by
  classical
  let W := span ℝ (Set.range w)
  let b := Basis.span hw
  have hwW (i) : w i ∈ W := subset_span (Set.mem_range_self i)
  have hinv : ∀ x ∈ W, f x ∈ W := by
    change W ≤ W.comap f.toLinearMap
    apply span_le.mpr
    rintro _ ⟨j, rfl⟩
    change f (w j) ∈ W
    rw [hf]
    exact W.sum_mem fun i _ ↦ W.smul_mem _ (hwW i)
  let g := f.restrictInvariant W hinv
  have hb (j) : g (b j) = ∑ i, A i j • b i := by
    apply Subtype.ext
    simpa [g, b, Submodule.coe_sum] using hf j
  refine ⟨W, hinv, (finrank_eq_card_basis b).trans (Fintype.card_fin 2), ?_⟩
  change g.toLinearMap.det = 1
  rw [← LinearMap.det_toMatrix b]
  convert hd using 2
  ext i j
  fin_cases i <;> simp [LinearMap.toMatrix_apply, hb, Finsupp.single_apply]

end LinearIsometryEquiv
