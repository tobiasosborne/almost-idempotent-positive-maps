/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Basic
public import Mathlib.Algebra.Symmetrized
public import Mathlib.Analysis.InnerProductSpace.Adjoint

/-!
# Special Jordan algebras and operator realizations

## Implementation notes

The embedding may have a different unit from the target. Universe parameters allow larger targets.
-/

@[expose] public section

universe u v

namespace AlmostIdempotent

variable {B : Type v} [Ring B] [Algebra ℝ B]

/-- Symmetrization of a real associative product. -/
noncomputable def symmProduct (a b : B) : B := (2⁻¹ : ℝ) • (a * b + b * a)

/-- The associative symmetrization satisfies the Jordan identity. -/
theorem symmProduct_jordan (a b : B) :
    symmProduct (symmProduct a b) (symmProduct a a) =
      symmProduct a (symmProduct b (symmProduct a a)) := by sorry

/-- The special quadratic representation is the associative sandwich product. -/
theorem symmProduct_quadratic (a b : B) :
    (2 : ℝ) • symmProduct a (symmProduct a b) - symmProduct (symmProduct a a) b =
      a * b * a := by sorry

/-- Commuting two Jordan multipliers gives one quarter of a double commutator. -/
theorem symmProduct_commutator (a b c : B) :
    symmProduct a (symmProduct b c) - symmProduct b (symmProduct a c) =
      (4⁻¹ : ℝ) • ((a*b-b*a)*c-c*(a*b-b*a)) := by sorry

/-- Algebraic speciality, witnessed by an injective product-preserving real linear map. -/
def IsSpecial (A : Type u) [RealJordanAlgebra A] : Prop :=
  ∃ (B : Type v) (_ : Ring B) (_ : Algebra ℝ B) (f : A →ₗ[ℝ] B),
    Function.Injective f ∧ ∀ x y, f (x*y) = symmProduct (f x) (f y)

/-- A JC realization as a closed Jordan subspace of self-adjoint Hilbert space operators. -/
def IsJCRealizable (A : Type u) [NormedAddCommGroup A] [NormedSpace ℝ A] [Mul A] : Prop :=
  ∃ (H : Type v) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H)
    (f : A →ₗᵢ[ℝ] (H →L[ℂ] H)), IsClosed (Set.range f) ∧ (∀ x, IsSelfAdjoint (f x)) ∧
      ∀ x y, f (x*y) = symmProduct (f x) (f y)

end AlmostIdempotent
