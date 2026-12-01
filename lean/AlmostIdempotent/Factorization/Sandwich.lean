/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.MonomialTransfer
public import AlmostIdempotent.Factorization.Reversal
public import AlmostIdempotent.Factorization.JordanRequirements

/-!
# Three-cycle sandwich transfer

## Implementation notes
Both orientations are needed because the same polynomial repairs maps in opposite directions.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- The cyclic extraction polynomial Z(b,A) from `t3-linear-general` ⟨1⟩5. -/
noncomputable def cycleZ {A : Type*} [Ring A] [Algebra ℝ A] (b x : A) :=
  let p := (2⁻¹ : ℝ) • (b * (b - 1))
  let q := 1 - b * b
  let r := (2⁻¹ : ℝ) • (b * (b + 1))
  p * x * q + q * x * r + r * x * p

/-- The two inequalities (2) in one statement, with the model sandwich identified by j. -/
theorem sandwichTransfer (h : Small v η δ) (ht : 0 < budget η δ) (p : Signed v)
    {n : ℕ} (j : JBModel s →ₗ[ℝ] SA (EuclideanSpace ℂ (Fin n))) (h₁ : j 1 = 1)
    (hj : ∀ x, ‖j x‖ = ‖x‖) (hm : ∀ x y, j (x * y) = jordanMul (j x) (j y))
    (b a y : JBModel s) (hb : ‖b‖ ≤ 1) (reverse : Bool) :
    let Z := cycleZ (j b).val (j a).val
    let W := cycleZ (p.D b : Op E) (p.D a : Op E)
    let z := if reverse then star Z else Z
    let w := if reverse then star W else W
    ∃ q : JBModel s, (j q).val = star z * (j y).val * z ∧
      ‖Φ (star w * (p.D y : Op E) * w) - (p.D q : Op E)‖ ≤
        sandwichConst * budget η δ * ‖a‖ ^ 2 * ‖y‖ := by
  sorry

end AlmostIdempotent.Factorization
