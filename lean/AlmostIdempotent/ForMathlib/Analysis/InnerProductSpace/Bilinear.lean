/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.InnerProductSpace.PiL2

/-!
# Euclidean coordinates of a positive definite real bilinear form

## Implementation notes

The domain of the form only needs an algebraic module structure. Endowing it locally with the
norm induced by the form lets us apply the standard orthonormal basis construction.
-/

@[expose] public section

namespace LinearMap

/-- A symmetric positive definite real bilinear form is the Euclidean inner product in
suitable linear coordinates. -/
theorem exists_euclideanEquiv_of_posDef {V : Type*} [AddCommGroup V] [Module ℝ V]
    [FiniteDimensional ℝ V] (g : V →ₗ[ℝ] V →ₗ[ℝ] ℝ)
    (hs : ∀ x y, g x y = g y x) (hp : ∀ x, x ≠ 0 → 0 < g x x) :
    ∃ U : EuclideanSpace ℝ (Fin (Module.finrank ℝ V)) ≃ₗ[ℝ] V,
      ∀ x y, g (U x) (U y) = inner ℝ x y := by
  let c : InnerProductSpace.Core ℝ V :=
    { inner := fun x y ↦ g x y
      conj_inner_symm := fun x y ↦ hs y x
      re_inner_nonneg := fun x ↦ by
        by_cases hx : x = 0
        · simp [hx]
        · exact (hp x hx).le
      add_left := fun x y z ↦ by simp
      smul_left := fun x y r ↦ by simp
      definite := fun x h ↦ of_not_not (fun hx ↦ (hp x hx).ne' h) }
  let := c.toNormedAddCommGroup
  let := InnerProductSpace.ofCore (inferInstance : PreInnerProductSpace.Core ℝ V)
  let U := (stdOrthonormalBasis ℝ V).repr.symm
  exact ⟨U.toLinearEquiv, U.inner_map_map⟩

end LinearMap
