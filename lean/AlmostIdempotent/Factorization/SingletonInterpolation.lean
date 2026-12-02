/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.QuadraticTransfer

/-!
# Interpolation for the real singleton repair

## Implementation notes
The derivative at zero is the first power coefficient of a vector-valued polynomial.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

/-- Derivative bound at zero in ⟨1⟩9. -/
def derivativeConst : ℝ := 75

/-- Derivative weights of the five Lagrange basis polynomials at the nonzero nodes. -/
private noncomputable def derivativeWeight (j : Fin 6) : ℝ :=
  ![0, 25, -25, 50 / 3, -25 / 4, 1] j

/-- The weights recover the coefficient of degree one, modulo the constant term. -/
private theorem derivativeWeight_moment (k : Fin 6) (hk : k ≠ 0) :
    (∑ j : Fin 6, derivativeWeight j * ((j : ℝ) / 5) ^ (k : ℕ)) =
      if k = 1 then 1 else 0 := by
  fin_cases k <;> first | exact (hk rfl).elim | norm_num [Fin.sum_univ_succ, derivativeWeight]

/-- The node at zero has been discarded and the remaining weights have mass below 75. -/
private theorem derivativeWeight_mass :
    (∑ j : Fin 6, |derivativeWeight j|) ≤ derivativeConst := by
  norm_num [Fin.sum_univ_succ, derivativeWeight, derivativeConst]

/-- Lagrange derivative estimate at the six nodes in `t3-repair-sums` ⟨1⟩9 ⟨2⟩3. -/
theorem firstCoeffBound {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
    (a : Fin 6 → A) (ha : a 0 = 0) {M : ℝ}
    (h : ∀ j : Fin 6, ‖∑ k : Fin 6, (((j : ℝ) / 5) ^ (k : ℕ)) • a k‖ ≤ M) :
    ‖a 1‖ ≤ derivativeConst * M := by
  have hM : 0 ≤ M := (norm_nonneg _).trans (h 0)
  let F (j : Fin 6) := ∑ k : Fin 6, (((j : ℝ) / 5) ^ (k : ℕ)) • a k
  have hrec : ∑ j : Fin 6, derivativeWeight j • F j = a 1 := by
    simp only [F, Finset.smul_sum, smul_smul]
    rw [Finset.sum_comm]
    simp only [← Finset.sum_smul]
    rw [Finset.sum_eq_single (1 : Fin 6)]
    · rw [derivativeWeight_moment 1 (by decide), ite_eq_left rfl, one_smul]
    · intro k _ hne
      by_cases hk : k = 0
      · simp [hk, ha]
      · simp [derivativeWeight_moment k hk, hne]
    · simp
  rw [← hrec]
  calc
    _ ≤ ∑ j : Fin 6, ‖derivativeWeight j • F j‖ := norm_sum_le _ _
    _ ≤ ∑ j : Fin 6, |derivativeWeight j| * M := by
      exact Finset.sum_le_sum fun j _ ↦ by
        rw [norm_smul, Real.norm_eq_abs]
        exact mul_le_mul_of_nonneg_left (h j) (abs_nonneg _)
    _ ≤ derivativeConst * M := by
      rw [← Finset.sum_mul]
      exact mul_le_mul_of_nonneg_right derivativeWeight_mass hM

end AlmostIdempotent.Factorization
