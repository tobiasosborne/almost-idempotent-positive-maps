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
      symmProduct a (symmProduct b (symmProduct a a)) := by
  simp only [symmProduct, smul_mul_assoc, mul_smul_comm, add_mul, mul_add, smul_add, mul_assoc]
  module

/-- The special quadratic representation is the associative sandwich product. -/
theorem symmProduct_quadratic (a b : B) :
    (2 : ℝ) • symmProduct a (symmProduct a b) - symmProduct (symmProduct a a) b =
      a * b * a := by
  simp only [symmProduct, smul_mul_assoc, mul_smul_comm, add_mul, mul_add, smul_add, mul_assoc]
  module

/-- Commuting two Jordan multipliers gives one quarter of a double commutator. -/
theorem symmProduct_commutator (a b c : B) :
    symmProduct a (symmProduct b c) - symmProduct b (symmProduct a c) =
      (4⁻¹ : ℝ) • ((a * b - b * a) * c - c * (a * b - b * a)) := by
  simp only [sub_mul, mul_sub, symmProduct, smul_mul_assoc, mul_smul_comm, add_mul, mul_add,
    smul_add, mul_assoc]
  module

/-- A real associative algebra has an invertible two, including in dimension zero. -/
noncomputable abbrev symmInvertibleTwo (B : Type v) [Ring B] [Algebra ℝ B] : Invertible (2 : B) :=
  (Invertible.map (algebraMap ℝ B) (2 : ℝ)).copy _ (map_ofNat _ _).symm

section Symmetrization

variable [Invertible (2 : B)]

/-- Forgetting the symmetrization gives the real bilinear product. -/
theorem unsym_mul_eq (x y : SymAlg B) :
    SymAlg.unsym (x * y) = symmProduct (SymAlg.unsym x) (SymAlg.unsym y) := by
  rw [SymAlg.unsym_mul, symmProduct, Algebra.smul_def]
  congr 1
  apply invOf_eq_right_inv
  rw [← map_ofNat (algebraMap ℝ B) 2, ← map_mul]
  norm_num

/-- The real Jordan algebra on Mathlib's associative symmetrization. -/
noncomputable instance : RealJordanAlgebra (SymAlg B) where
  mul_comm := SymAlg.mul_comm
  lmul_comm_rmul_rmul := IsCommJordan.lmul_comm_rmul_rmul
  smul_assoc t x y := by
    change (t • x) * y = t • (x * y)
    apply SymAlg.unsym_injective
    simp [unsym_mul_eq, symmProduct, smul_add, smul_comm t (2⁻¹ : ℝ)]
  smul_comm t x y := by
    change t • (x * y) = x * (t • y)
    apply SymAlg.unsym_injective
    simp [unsym_mul_eq, symmProduct, smul_add, smul_comm t (2⁻¹ : ℝ)]

/-- Forgetting the Jordan product sends the quadratic representation to the sandwich map. -/
theorem unsym_quadraticRep (a b : SymAlg B) :
    SymAlg.unsym (RealJordanAlgebra.quadraticRep a b) =
      SymAlg.unsym a * SymAlg.unsym b * SymAlg.unsym a := by
  change SymAlg.unsym ((2 : ℕ) • (a * (a * b)) - ((a * a) * b)) = _
  rw [two_smul, ← two_smul ℝ]
  simpa only [SymAlg.unsym_sub, SymAlg.unsym_smul, unsym_mul_eq] using
    symmProduct_quadratic (SymAlg.unsym a) (SymAlg.unsym b)

end Symmetrization

/-- Algebraic speciality, witnessed by an injective product-preserving real linear map. -/
def IsSpecial (A : Type u) [RealJordanAlgebra A] : Prop :=
  ∃ (B : Type v) (_ : Ring B) (_ : Algebra ℝ B) (f : A →ₗ[ℝ] B),
    Function.Injective f ∧ ∀ x y, f (x * y) = symmProduct (f x) (f y)

/-- A JC realization as a closed Jordan subspace of self-adjoint Hilbert space operators. -/
def IsJCRealizable (A : Type u) [NormedAddCommGroup A] [NormedSpace ℝ A] [Mul A] : Prop :=
  ∃ (H : Type v) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H) (_ : CompleteSpace H)
    (f : A →ₗᵢ[ℝ] (H →L[ℂ] H)), IsClosed (Set.range f) ∧ (∀ x, IsSelfAdjoint (f x)) ∧
      ∀ x y, f (x * y) = symmProduct (f x) (f y)

end AlmostIdempotent
