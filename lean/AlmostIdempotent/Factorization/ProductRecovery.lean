/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.JordanRequirements

/-!
# Product error from round-trip error

## Implementation notes
The square inequalities are expressed in the model cone, including exceptional factors.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec}

/-- The asymmetric order interval for the square error in `t3-product-free` ⟨1⟩3. -/
theorem squareInterval (D : JBModel s →ₗ[ℝ] SA E) (T : SA E →ₗ[ℝ] JBModel s)
    (hD : EncPos D) (hD₁ : D 1 = 1) (hT : DecPos T) (hT₁ : T 1 = 1)
    {t : ℝ} (ht : Close t (fun x ↦ T (D x)) id) (z : JBModel s) :
    let Q := T (jordanMul (D z) (D z)) - z * z
    Square (Q + (2 * t * ‖z‖ ^ 2) • (1 : JBModel s)) ∧ Square ((t * ‖z‖ ^ 2) •
    (1 : JBModel s) - Q) := by
  sorry

/-- Polarize the two order endpoints, `t3-product-free` QED. -/
theorem productRecovery (D : JBModel s →ₗ[ℝ] SA E) (T : SA E →ₗ[ℝ] JBModel s)
    (hD : EncPos D) (hD₁ : D 1 = 1) (hT : DecPos T) (hT₁ : T 1 = 1)
    {t : ℝ} (ht : Close t (fun x ↦ T (D x)) id) (x y : JBModel s) :
    ‖T (jordanMul (D x) (D y)) - x * y‖ ≤ 3 * t * ‖x‖ * ‖y‖ := by
  sorry

end AlmostIdempotent.Factorization
