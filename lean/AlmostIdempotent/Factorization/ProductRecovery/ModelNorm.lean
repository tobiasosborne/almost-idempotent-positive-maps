/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Defs
public import AlmostIdempotent.Jordan.Models.Instances
public import AlmostIdempotent.Jordan.Products

/-!
# Elementary estimates for the model and ambient Jordan products

## Implementation notes

The existing sup-product JB instances supply the model norm inequality, including in
the empty model. The ambient product is the symmetrization on self-adjoint operators.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {s : ModelSpec}
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

/-- Canonical product norm on the whole model. -/
theorem model_mul_bound (x y : JBModel s) : ‖x * y‖ ≤ ‖x‖ * ‖y‖ :=
  IsJBNorm.norm_mul_le x y

/-- Left and right scalar multiplication commute with the ambient Jordan product. -/
theorem jordan_smul (r t : ℝ) (x y : SA E) :
    jordanMul (r • x) (t • y) = (r * t) • jordanMul x y := by
  apply Subtype.ext
  simp only [coe_jordanMul, selfAdjoint.val_smul, smul_mul_assoc, mul_smul_comm, smul_smul]
  simp only [smul_add, smul_smul]
  module

end AlmostIdempotent.Factorization
