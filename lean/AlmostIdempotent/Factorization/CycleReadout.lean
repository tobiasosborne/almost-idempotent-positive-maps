/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.RectangularLift
public import AlmostIdempotent.Factorization.StateRepair
public import AlmostIdempotent.Factorization.Coordinates

/-!
# Testing the directed-cycle decoder on the model

## Implementation notes
Phase averaging recovers a genuine hermitian output before the last precomposition with Φ.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Uniform readout operator bound in ⟨1⟩7. -/
def readoutNorm : ℝ := 150 ^ 2 * 12

/-- Readout on model inputs prior to composing with Φ, ⟨1⟩7 ⟨2⟩1–2. -/
def Readout {B : Type*} [NormedAddCommGroup B] [NormedSpace ℝ B] [Mul B]
    (p : Signed v) (get : JBModel s → B) (t : ℝ) :=
  ∃ W : SA E →ₗ[ℝ] B, DecPos W ∧ (∀ X, ‖W X‖ ≤ readoutNorm * ‖X‖) ∧
    Close ((12 * sandwichConst + 12) * t) (fun y ↦ W (p.D y)) get

/-- Complex phase average in formula (3), `t3-linear-general` ⟨1⟩7. -/
theorem complexReadout (h : Small v η δ) (hs : s.albert = 0)
    (p : Signed v)
    (i : Fin s.complex.length) (hr : 3 ≤ s.complex.get i) :
    Readout p (complexGet i) (budget η δ) := by
  sorry

/-- Quaternionic phase average in formula (3), `t3-linear-general` ⟨1⟩7. -/
theorem quaternionReadout (h : Small v η δ) (hs : s.albert = 0)
    (p : Signed v)
    (i : Fin s.quaternion.length) (hr : 3 ≤ s.quaternion.get i) :
    Readout p (quaternionGet i) (budget η δ) := by
  sorry

end AlmostIdempotent.Factorization
