/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.Defs

/-!
# The central binomial series in the endomorphism algebra

## Implementation notes

The argument is the unscaled defect. The coefficients therefore agree definitionally with
those in `spectralIdempotentCLM`. Absolute summability controls the Cauchy product.
-/

@[expose] public section

namespace AlmostIdempotent.N1

variable {A : Type*} [NormedRing A] [NormedAlgebra ℂ A] [CompleteSpace A]

/-- The series at the unscaled defect (n1-spectral ⟨2⟩1). -/
noncomputable def binomialSum (d : A) : A :=
  ∑' k : ℕ, (Nat.choose (2 * k) k : ℂ) • d ^ k

/-- Coefficient of degree n in the square of the series (n1-spectral ⟨2⟩1). -/
theorem centralBinom_convolution (n : ℕ) :
    ∑ k ∈ Finset.range (n + 1), Nat.choose (2 * k) k * Nat.choose (2 * (n - k)) (n - k) =
      4 ^ n := by
  sorry

/-- Absolute convergence inside the scalar radius (n1-spectral ⟨2⟩1). -/
theorem summable_norm_binomial {d : A} (hd : 4 * ‖d‖ < 1) :
    Summable fun k : ℕ ↦ ‖(Nat.choose (2 * k) k : ℂ) • d ^ k‖ := by
  sorry

/-- The squared sum inverts the binomial denominator (n1-spectral ⟨2⟩1). -/
theorem binomialSum_sq {d : A} (hd : 4 * ‖d‖ < 1) :
    binomialSum d ^ 2 * (1 - (4 : ℕ) • d) = 1 := by
  sorry

/-- An element commuting with the defect commutes with the sum (n1-spectral ⟨2⟩1). -/
theorem commute_binomialSum {x d : A} (hx : Commute x d) (hd : 4 * ‖d‖ < 1) :
    Commute x (binomialSum d) := by
  sorry

/-- Scalar majorant for the nonconstant terms (n1-spectral ⟨1⟩4). -/
theorem binomialSum_tail_le {η : ℝ} {d : A} (hd : ‖d‖ ≤ η) (hη : 4 * η < 1) :
    ‖binomialSum d - 1‖ ≤ (Real.sqrt (1 - 4 * η))⁻¹ - 1 := by
  sorry

end AlmostIdempotent.N1
