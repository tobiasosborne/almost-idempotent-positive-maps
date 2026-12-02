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
  fin_cases i <;> simp [LinearMap.toMatrix_apply, hb]


/-- Every orthogonal operator in dimension at least three has an invariant plane
on which it preserves orientation. -/
theorem exists_invariant_rotation_plane (f : E ≃ₗᵢ[ℝ] E) (hn : 2 < finrank ℝ E) :
    ∃ (W : Submodule ℝ E) (h : ∀ x ∈ W, f x ∈ W),
      finrank ℝ W = 2 ∧ (f.restrictInvariant W h).toLinearMap.det = 1 := by
  classical
  let S := f.toLinearMap + f.symm.toLinearMap
  have hs : S.IsSymmetric := by
    intro x y
    change ⟪f x + f.symm x, y⟫_ℝ = ⟪x, f y + f.symm y⟫_ℝ
    rw [inner_add_left, inner_add_right, f.inner_map_eq_flip, f.symm.inner_map_eq_flip, add_comm]
    rfl
  let b := hs.eigenvectorBasis rfl
  by_cases h : ∀ i, ∃ a : ℝ, a • b i = f (b i)
  · choose a ha using h
    have hab (i) : |a i| = 1 := by
      simpa [norm_smul, b.orthonormal.norm_eq_one] using congrArg norm (ha i)
    let i : Fin (finrank ℝ E) := ⟨0, by omega⟩
    let j : Fin (finrank ℝ E) := ⟨1, by omega⟩
    let k : Fin (finrank ℝ E) := ⟨2, hn⟩
    have sign (l) : a l = 1 ∨ a l = -1 := abs_eq_abs.mp ((hab l).trans (abs_one.symm))
    have pair : ∃ u v, u ≠ v ∧ a u = a v := by
      by_cases hij : a i = a j
      · exact ⟨i, j, by simp [i, j], hij⟩
      by_cases hik : a i = a k
      · exact ⟨i, k, by simp [i, k], hik⟩
      refine ⟨j, k, by simp [j, k], ?_⟩
      grind [sign i, sign j, sign k]
    obtain ⟨u, v, huv, heq⟩ := pair
    let e : Fin 2 → Fin (finrank ℝ E) := ![u,v]
    have hinj : Function.Injective e := by
      intro l m
      fin_cases l <;> fin_cases m <;> simp [e, huv, huv.symm]
    apply plane_of_columns f (b ∘ e) (b.toBasis.linearIndependent.comp _ hinj)
      (diagonal fun _ ↦ a u)
    · rcases sign u with h | h <;> simp [h]
    · intro l
      have hh : a (e l) = a u := by fin_cases l <;> simp [e, heq]
      simpa [diagonal, ite_smul, hh] using (ha (e l)).symm
  · push Not at h
    obtain ⟨i, hi⟩ := h
    let x := b i
    let c := hs.eigenvalues rfl i
    have he : f x + f.symm x = c • x := hs.apply_eigenvectorBasis rfl i
    have hrec : f (f x) + x = c • f x := by simpa using congrArg f he
    have hw : LinearIndependent ℝ ![f x, x] :=
      linearIndependent_fin2.mpr ⟨b.toBasis.ne_zero i, hi⟩
    apply plane_of_columns f ![f x, x] hw !![c, 1; -1, 0]
    · simp [det_fin_two]
    · intro l
      fin_cases l <;> simp [Fin.sum_univ_two]
      simpa only [sub_eq_add_neg] using eq_sub_of_add_eq hrec

/-- An orthogonal direct sum multiplies the determinants of the two restrictions. -/
theorem det_restrictInvariant_mul (f : E ≃ₗᵢ[ℝ] E) (W : Submodule ℝ E)
    (h : ∀ x ∈ W, f x ∈ W) :
    (f.restrictInvariant W h).toLinearMap.det *
      (f.restrictInvariant Wᗮ (f.invariant_orthogonal W h)).toLinearMap.det =
        f.toLinearMap.det := by
  let e := W.prodEquivOfIsCompl Wᗮ W.isCompl_orthogonal
  rw [← LinearMap.det_prodMap, ← LinearMap.det_conj f.toLinearMap e.symm]
  congr 1
  apply LinearMap.ext
  intro x
  apply e.injective
  change f x.1 + f x.2 = e (e.symm (f (e x)))
  rw [e.apply_symm_apply, ← map_add]
  rfl


end LinearIsometryEquiv
