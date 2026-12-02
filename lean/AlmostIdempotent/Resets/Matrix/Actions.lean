/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.Instances
public import Mathlib.Algebra.Star.UnitaryStarAlgAut

/-!
# Unitary conjugations of Hermitian matrices

## Implementation notes

Preservation of the Jordan norm follows directly by transporting square witnesses in
the definition of the order-unit norm. This works over the quaternions without a
matrix operator norm instance.
-/

@[expose] public section

noncomputable section

open scoped Matrix
open Matrix

namespace AlmostIdempotent.N2

/-- Unitary conjugations form a subgroup of the real-linear automorphisms. -/
def matrixActionGroup (K : Type) [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
    (n : ℕ) [HermMat.StandardCase K n] : Subgroup (HermMat K n ≃ₗ[ℝ] HermMat K n) where
  carrier := {g | ∃ U : Matrix (Fin n) (Fin n) K,
    U * U.conjTranspose = 1 ∧ U.conjTranspose * U = 1 ∧
      ∀ x, (g x).val = U * x.val * U.conjTranspose}
  one_mem' := ⟨1, by simp, by simp, by simp⟩
  mul_mem' := by
    rintro g h ⟨U, hU, hU', hg⟩ ⟨V, hV, hV', hh⟩
    refine ⟨U * V, ?_, ?_, fun x ↦ ?_⟩
    · rw [Matrix.conjTranspose_mul, Matrix.mul_assoc, ← Matrix.mul_assoc V, hV, one_mul, hU]
    · rw [Matrix.conjTranspose_mul, Matrix.mul_assoc, ← Matrix.mul_assoc U.conjTranspose, hU',
        one_mul, hV']
    · change (g (h x)).val = _
      rw [hg, hh, Matrix.conjTranspose_mul]
      simp only [Matrix.mul_assoc]
  inv_mem' := by
    rintro g ⟨U, hU, hU', hg⟩
    refine ⟨U.conjTranspose, by simpa using hU', by simpa using hU, fun x ↦ ?_⟩
    obtain ⟨z, rfl⟩ := g.surjective x
    change (g.symm (g z)).val = _
    rw [g.symm_apply_apply, hg, Matrix.conjTranspose_conjTranspose, ← Matrix.mul_assoc,
      ← Matrix.mul_assoc, hU', one_mul, Matrix.mul_assoc, hU', mul_one]

/-- The real group appearing in the averaging statement. -/
def specialOrthogonalActions (n : ℕ) : Set (HermMat ℝ n ≃ₗ[ℝ] HermMat ℝ n) :=
  {g | ∃ U : Matrix (Fin n) (Fin n) ℝ, U.det = 1 ∧ U * U.transpose = 1 ∧
    ∀ x, (g x).val = U * x.val * U.transpose}

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K] {n : ℕ}

/-- An associative star-algebra automorphism acts linearly on Hermitians. -/
def hermitianAction (f : Matrix (Fin n) (Fin n) K ≃⋆ₐ[ℝ] Matrix (Fin n) (Fin n) K) :
    HermMat K n ≃ₗ[ℝ] HermMat K n where
  toFun x := ⟨f x.val, (x.isHermitian.isSelfAdjoint.map f).isHermitian⟩
  invFun x := ⟨f.symm x.val, (x.isHermitian.isSelfAdjoint.map f.symm).isHermitian⟩
  left_inv _ := HermMat.ext (f.symm_apply_apply _)
  right_inv _ := HermMat.ext (f.apply_symm_apply _)
  map_add' _ _ := HermMat.ext (map_add f _ _)
  map_smul' t _ := HermMat.ext (map_smul f t _)

/-- The induced action fixes the unit. -/
theorem hermitianAction_one (f : Matrix (Fin n) (Fin n) K ≃⋆ₐ[ℝ] Matrix (Fin n) (Fin n) K) :
    hermitianAction f 1 = 1 := HermMat.ext (map_one f)

/-- The induced action preserves the symmetrized product. -/
theorem hermitianAction_mul (f : Matrix (Fin n) (Fin n) K ≃⋆ₐ[ℝ] Matrix (Fin n) (Fin n) K)
    (x y : HermMat K n) :
    hermitianAction f (x * y) = hermitianAction f x * hermitianAction f y := by
  apply HermMat.ext
  change f ((2⁻¹ : ℝ) • (x.val * y.val + y.val * x.val)) = _
  rw [map_smul, map_add, map_mul, map_mul]
  rfl

/-- Unital Jordan isomorphisms preserve the set of admissible order-unit bounds. -/
theorem hermitianAction_norm [HermMat.StandardCase K n]
    (f : Matrix (Fin n) (Fin n) K ≃⋆ₐ[ℝ] Matrix (Fin n) (Fin n) K) (x : HermMat K n) :
    ‖hermitianAction f x‖ = ‖x‖ := by
  let g := hermitianAction f
  have sq (z : HermMat K n) :
      (∃ a : HermMat K n, g z = a * a) ↔ ∃ a : HermMat K n, z = a * a := by
    constructor
    · rintro ⟨a, ha⟩
      obtain ⟨y, rfl⟩ := g.surjective a
      exact ⟨y, g.injective (ha.trans (hermitianAction_mul f y y).symm)⟩
    · rintro ⟨a, rfl⟩
      exact ⟨g a, hermitianAction_mul f a a⟩
  change jordanNorm (g x) = jordanNorm x
  unfold jordanNorm
  congr 1
  ext t
  change (0 ≤ t ∧ (∃ a, t • 1 - g x = a * a) ∧ ∃ a, t • 1 + g x = a * a) ↔
    (0 ≤ t ∧ (∃ a, t • 1 - x = a * a) ∧ ∃ a, t • 1 + x = a * a)
  have h1 : g 1 = 1 := hermitianAction_one f
  simpa only [map_sub, map_add, map_smul, h1] using
    (and_congr_right (fun (_ : 0 ≤ t) ↦ and_congr (sq (t • 1 - x)) (sq (t • 1 + x))))

end AlmostIdempotent.N2
