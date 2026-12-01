/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.SignedLegs
public import AlmostIdempotent.Inputs.Cohn

/-!
# Transfer of bracketed Jordan monomials

## Implementation notes
The auxiliary seminorm keeps the three estimates on each hole together.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Per-product growth in (1). -/
def monomialGrowth : ℝ := 100

/-- Product insertion in ⟨2⟩3. -/
def leafHoleConst : ℝ := 70

/-- Two-hole product in ⟨2⟩2. -/
def pairHoleConst : ℝ := 3

/-- Range multiplier in ⟨2⟩1. -/
def rangeHoleConst : ℝ := 11

/-- The weighted seminorm bₛ from `t3-linear-general` ⟨1⟩3. -/
noncomputable def holeNorm (Φ : Op E →ₗ[ℂ] Op E) (t : ℝ) (z : SA E) :=
  ‖z‖ + ‖Φ z‖ / t + weighted Φ z / Real.sqrt t

/-- Propagate a hole past a range contraction, ⟨2⟩1. -/
theorem holeRange (h : Small v η δ) (ht : 0 < budget η δ) (c z : SA E)
    (hc : (c : Op E) ∈ rangeAlgebra Φ) (hc₁ : ‖c‖ ≤ 1) (hz : holeNorm Φ (budget η δ) z ≤ 1) :
    holeNorm Φ (budget η δ) (jordanMul c z) ≤ rangeHoleConst := by
  sorry

/-- Product of two holes, ⟨2⟩2. -/
theorem holePair (h : Small v η δ) (ht : 0 < budget η δ) (z w : SA E)
    (hz : holeNorm Φ (budget η δ) z ≤ 1) (hw : holeNorm Φ (budget η δ) w ≤ 1) :
    holeNorm Φ (budget η δ) (jordanMul z w) ≤ pairHoleConst := by
  sorry

/-- Error at a single product of model contractions, ⟨2⟩3. -/
theorem holeLeaf (h : Small v η δ) (ht : 0 < budget η δ) (p : Signed v)
    (a b : JBModel s) (ha : ‖a‖ ≤ 1) (hb : ‖b‖ ≤ 1) :
    holeNorm Φ (budget η δ) (jordanMul (p.D a) (p.D b) - p.D (a * b)) ≤ leafHoleConst := by
  sorry

/-- Transfer estimate (1) by tree induction, ⟨2⟩4. -/
theorem monomialTransfer (h : Small v η δ) (ht : 0 < budget η δ) (p : Signed v)
    (a : Fin 3 → JBModel s) (ha : ∀ i, ‖a i‖ ≤ 1) (w : Inputs.Monomial (Fin 3)) :
    ‖Φ ((w.eval jordanMul (fun i ↦ p.D (a i)) : SA E) : Op E) - (p.D (w.eval (· * ·) a) : Op E)‖ ≤
      3 * monomialGrowth ^ (w.degree - 1) * budget η δ := by
  sorry

end AlmostIdempotent.Factorization
