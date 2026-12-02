/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.ClassicalRepresentation
public import AlmostIdempotent.Jordan.Models.SpinRepresentation
public import AlmostIdempotent.Jordan.Models.OperatorJB
public import AlmostIdempotent.Jordan.Models.Instances
public import AlmostIdempotent.Jordan.Models.Model
public import AlmostIdempotent.Jordan.Products
public import AlmostIdempotent.Jordan.PositiveMap
public import AlmostIdempotent.Jordan.FiniteOrderNorm
public import Mathlib.Analysis.CStarAlgebra.Matrix

/-!
# Isometric operator realization of the special finite models

## Implementation notes

An injective unital Jordan representation preserves the norm because each spectral coefficient
is an eigenvalue on the image of its nonzero frame point. The direct sum construction also
covers empty products and zero-size matrix blocks.
-/

@[expose] public section

noncomputable section

namespace AlmostIdempotent

namespace RealJordanAlgebra

/-- An injective unital homomorphism out of a finite-dimensional JB-algebra preserves its norm. -/
theorem norm_map_of_injective {A B : Type*} [UnitalJBAlgebra A] [UnitalJBAlgebra B]
    [FiniteDimensional ℝ A] (f : A →ₗ[ℝ] B) (hf : Function.Injective f) (h₁ : f 1 = 1)
    (hm : ∀ a b, f (a * b) = f a * f b) (x : A) : ‖f x‖ = ‖x‖ := by
  apply le_antisymm (norm_map_le f (fun _ ⟨z, hz⟩ => hz ▸ ⟨f z, hm z z⟩) h₁ x)
  letI : IsFormallyReal A := jb_formallyReal
  obtain ⟨n, F, c, rfl⟩ := exists_spectral_frame x
  rw [norm_eq_jordanNorm (diagonal _ _), jordanNorm_diagonal]
  change ‖c‖ ≤ _
  apply (pi_norm_le_iff_of_nonneg (norm_nonneg _)).2
  intro i
  have hp : 0 < ‖f (F.point i)‖ :=
    norm_pos_iff.mpr (fun h => (F.minimal i).2.1 (hf (h.trans f.map_zero.symm)))
  have he := congrArg f (point_mul_diagonal F.toOrthogonalSystem c i)
  rw [hm, map_smul] at he
  have h := IsJBNorm.norm_mul_le (f (F.point i)) (f (diagonal F.toOrthogonalSystem c))
  rw [he, norm_smul, mul_comm ‖c i‖] at h
  exact le_of_mul_le_mul_left h hp

end RealJordanAlgebra

namespace MatrixRepresentation

/-- Block representation of all the special summands of a model specification. -/
def specialModel (s : ModelSpec) (hs : s.albert = 0) : MatrixRepresentation (JBModel s) := by
  letI : IsEmpty (Fin s.albert) := hs ▸ inferInstanceAs (IsEmpty (Fin 0))
  exact (pi fun i => spinFactor (s.spin.get i)).prod
    ((pi fun i => realFactor (s.real.get i)).prod
    ((pi fun i => complexFactor (s.complex.get i)).prod
    ((pi fun i => quaternionFactor (s.quaternion.get i)).prod (trivial (Fin s.albert → Albert)))))

open scoped OperatorJB

/-- Realize a finite complex matrix representation on complex Euclidean space, with its JB norm. -/
theorem exists_isometric_operator {A : Type*} [UnitalJBAlgebra A] (p : MatrixRepresentation A) :
    ∃ (n : ℕ) (f : A →ₗ[ℝ] selfAdjoint (EuclideanSpace ℂ (Fin n) →L[ℂ] EuclideanSpace ℂ (Fin n))),
      f 1 = 1 ∧ (∀ x, ‖f x‖ = ‖x‖) ∧ ∀ x y, f (x * y) = jordanMul (f x) (f y) := by
  let n := Fintype.card p.Index
  let e := (Matrix.reindexStarAlgEquiv ℂ ℂ (Fintype.equivFin p.Index)).trans Matrix.toEuclideanCLM
  let j : A →ₗ[ℝ] selfAdjoint (EuclideanSpace ℂ (Fin n) →L[ℂ] EuclideanSpace ℂ (Fin n)) := {
    toFun := fun x => ⟨e (p.toLinearMap x), (show IsSelfAdjoint _ from p.hermitian x).map e⟩
    map_add' := fun x y => Subtype.ext (by simp)
    map_smul' := fun t x => Subtype.ext (by simp [← Complex.coe_smul]) }
  have h1 : j 1 = 1 := Subtype.ext (by simp [j, p.map_one])
  have hm (x y : A) : j (x * y) = jordanMul (j x) (j y) := by
    apply Subtype.ext
    change e (p.toLinearMap (x * y)) = symmProduct _ _
    simp [p.map_mul, symmProduct, ← Complex.coe_smul, j]
  letI := FiniteDimensional.of_injective p.toLinearMap p.injective
  exact ⟨n, j, h1, RealJordanAlgebra.norm_map_of_injective j
    (fun _ _ h => p.injective (e.injective (congrArg Subtype.val h))) h1 hm, hm⟩

end MatrixRepresentation
end AlmostIdempotent
