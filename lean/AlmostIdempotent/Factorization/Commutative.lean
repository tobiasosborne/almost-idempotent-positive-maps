/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.StateRepair

/-!
# Repair in a supplied diagonal model

## Implementation notes
The signed encoder is tested on signs. The decoder is repaired one scalar state at a time.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
/-- Coefficient for a supplied ℓ∞ model, `t3-repair-comm` QED. -/
def diagonalRepairConst : ℝ := 84

/-- Sign averaging yields a positive approximate encoder, `t3-repair-comm` ⟨1⟩3. -/
theorem diagonalEncoder {n : ℕ} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
    (h : Data Φ η) (hη : 0 ≤ η) (hδ : 0 ≤ δ) (ht : η + δ < 1 / 32)
    (v : (Fin n → ℝ) ≃ₗ[ℝ] rangeAlgebra Φ)
    (hv : IsApproxIncl δ (· * ·) 1 (fun a b ↦ rangeMul Φ a b) (rangeOne Φ) v.toLinearMap) :
    ∃ D : (Fin n → ℝ) →ₗ[ℝ] SA E, (∀ a, 0 ≤ a → 0 ≤ D a) ∧
      ∀ a, ‖(D a : Op E) - (v a : Op E)‖ ≤ 5 * (η + δ) * ‖a‖ := by
  sorry

/-- Normalized diagonal legs and all three linear errors, `t3-repair-comm` QED. -/
theorem diagonalRepair {n : ℕ} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
    (h : Data Φ η) (hη : 0 ≤ η) (hη' : η < 1 / 4) (hδ : 0 ≤ δ)
    (v : (Fin n → ℝ) ≃ₗ[ℝ] rangeAlgebra Φ)
    (hv : IsApproxIncl δ (· * ·) 1 (fun a b ↦ rangeMul Φ a b) (rangeOne Φ) v.toLinearMap) :
    ∃ (D : (Fin n → ℝ) →ₗ[ℝ] SA E) (T : SA E →ₗ[ℝ] (Fin n → ℝ)),
      (∀ a, 0 ≤ a → 0 ≤ D a) ∧ D 1 = 1 ∧ (∀ X, 0 ≤ X → 0 ≤ T X) ∧ T 1 = 1 ∧
      Close (diagonalRepairConst * (η + δ)) (fun X ↦ D (T X)) (onSA h.positive) ∧
      Close (diagonalRepairConst * (η + δ)) (fun x ↦ T (D x)) id ∧
      ∀ x y, ‖T (jordanMul (D x) (D y)) - x * y‖ ≤ diagonalRepairConst * (η + δ) * ‖x‖ * ‖y‖ := by
  sorry

end AlmostIdempotent.Factorization
