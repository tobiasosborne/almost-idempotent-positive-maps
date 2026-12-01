/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.MonomialTransfer

/-!
# Transfer of the quadratic representation

## Implementation notes
The real and trace repairs and the two-sign assembly use the sharper degree-three bound.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Coefficient in t3-repair-sums (1). -/
def quadraticConst : ℝ := 340

/-- Uₐb in the ordinary Jordan product, dictionary. -/
def quadratic {A : Type*} [AddCommGroup A] [Mul A] (a b : A) := 2 • (a * (a * b)) - (a * a) * b

/-- The sandwich estimate (1) of `t3-repair-sums` ⟨1⟩2 and `t3-repair-matrix` ⟨1⟩3. -/
theorem quadraticTransfer (h : Small v η δ) (p : Signed v) (a b : JBModel s) :
    ‖Φ ((p.D a : Op E) * (p.D b : Op E) * (p.D a : Op E)) - (p.D (quadratic a b) : Op E)‖ ≤
      quadraticConst * budget η δ * ‖a‖ ^ 2 * ‖b‖ := by
  sorry

end AlmostIdempotent.Factorization
