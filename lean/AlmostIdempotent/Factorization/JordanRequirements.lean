/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Defs
import AlmostIdempotent.Factorization.LegContraction
import AlmostIdempotent.Jordan.Models.ModelLaws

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
  sorry

/-- Positive unital encoders contract the order-unit norm, `t3-product-free` ⟨1⟩1. -/
theorem encoderContractive (D : JBModel s →ₗ[ℝ] SA E) (hp : EncPos D) (h₁ : D 1 = 1)
    (x : JBModel s) : ‖D x‖ ≤ ‖x‖ :=
  letI := UnitalJBAlgebra.ofLaws (JBModel.unitalJBLaws s)
  jbEncoder_norm_le D hp h₁ x

/-- Positive unital decoders contract the order-unit norm, `t3-product-free` ⟨1⟩1. -/
theorem decoderContractive (T : SA E →ₗ[ℝ] JBModel s) (hp : DecPos T) (h₁ : T 1 = 1)
    (x : SA E) : ‖T x‖ ≤ ‖x‖ :=
  letI := UnitalJBAlgebra.ofLaws (JBModel.unitalJBLaws s)
  jbDecoder_norm_le T hp h₁ x

/-- Finite-dimensional JB Kadison for encoders, `t3-product-free` ⟨1⟩1. -/
theorem encoderKadison (D : JBModel s →ₗ[ℝ] SA E) (hp : EncPos D) (h₁ : D 1 = 1)
    (x : JBModel s) : jordanMul (D x) (D x) ≤ D (x * x) := by
  sorry

/-- Finite-dimensional JB Kadison for decoders, `t3-product-free` ⟨1⟩1. -/
theorem decoderKadison (T : SA E →ₗ[ℝ] JBModel s) (hp : DecPos T) (h₁ : T 1 = 1)
    (x : SA E) : Square (T (jordanMul x x) - T x * T x) := by
  sorry

end AlmostIdempotent.Factorization
