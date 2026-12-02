/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Defs
public import AlmostIdempotent.Jordan.Models.SpecialModel

/-!
# Exact model facts used by factorization

## Implementation notes
A representation into a full operator algebra uses a separate finite-dimensional Hilbert space.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec}

/-- Isometric finite-dimensional special realization, `t3-linear-general` ⟨1⟩5. -/
theorem specialRealization (hs : s.albert = 0) :
    ∃ (n : ℕ) (j : JBModel s →ₗ[ℝ] SA (EuclideanSpace ℂ (Fin n))),
      j 1 = 1 ∧ (∀ x, ‖j x‖ = ‖x‖) ∧ ∀ x y, j (x * y) = jordanMul (j x) (j y) := by
  exact (MatrixRepresentation.specialModel s hs).exists_isometric_operator

open scoped OperatorJB

private theorem encoder_squarePositive (D : JBModel s →ₗ[ℝ] SA E) (hp : EncPos D) :
    RealJordanAlgebra.IsSquarePositive D := by
  rintro _ ⟨y, rfl⟩
  exact (OperatorJB.isSquare_iff_nonneg _).2 (hp y)

private theorem decoder_squarePositive (T : SA E →ₗ[ℝ] JBModel s) (hp : DecPos T) :
    RealJordanAlgebra.IsSquarePositive T := fun x hx =>
  hp x ((OperatorJB.isSquare_iff_nonneg x).1 hx)

/-- Positive unital encoders contract the order-unit norm, `t3-product-free` ⟨1⟩1. -/
theorem encoderContractive (D : JBModel s →ₗ[ℝ] SA E) (hp : EncPos D) (h₁ : D 1 = 1)
    (x : JBModel s) : ‖D x‖ ≤ ‖x‖ := by
  exact RealJordanAlgebra.norm_map_le D (encoder_squarePositive D hp) h₁ x

/-- Positive unital decoders contract the order-unit norm, `t3-product-free` ⟨1⟩1. -/
theorem decoderContractive (T : SA E →ₗ[ℝ] JBModel s) (hp : DecPos T) (h₁ : T 1 = 1)
    (x : SA E) : ‖T x‖ ≤ ‖x‖ := by
  exact RealJordanAlgebra.norm_map_le T (decoder_squarePositive T hp) h₁ x

/-- Finite-dimensional JB Kadison for encoders, `t3-product-free` ⟨1⟩1. -/
theorem encoderKadison (D : JBModel s →ₗ[ℝ] SA E) (hp : EncPos D) (h₁ : D 1 = 1)
    (x : JBModel s) : jordanMul (D x) (D x) ≤ D (x * x) := by
  exact sub_nonneg.mp ((OperatorJB.isSquare_iff_nonneg _).1
    (RealJordanAlgebra.kadison_square D (encoder_squarePositive D hp) h₁ x))

/-- Finite-dimensional JB Kadison for decoders, `t3-product-free` ⟨1⟩1. -/
theorem decoderKadison (T : SA E →ₗ[ℝ] JBModel s) (hp : DecPos T) (h₁ : T 1 = 1)
    (x : SA E) : Square (T (jordanMul x x) - T x * T x) := by
  exact RealJordanAlgebra.kadison_square T (decoder_squarePositive T hp) h₁ x

end AlmostIdempotent.Factorization
