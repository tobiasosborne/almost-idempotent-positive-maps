/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.WeightedKadison

/-!
# Square errors and their positive approximants

## Implementation notes

The sign of the square error is P(a²)−a². The bilinear hole in Holes has the opposite sign
on the diagonal.
-/

@[expose] public section

namespace AlmostIdempotent.N1

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

variable {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} {η : ℝ}

/-- Projected square minus ambient square (n1-holes ⟨1⟩1). -/
noncomputable def squareError (a : rangeAlgebra Φ) : B :=
  spectralIdempotent Φ ((a : B) ^ 2) - (a : B) ^ 2

/-- The positive Kadison difference used to approximate the square error (n1-holes ⟨1⟩1). -/
noncomputable def kadisonDifference (a : rangeAlgebra Φ) : B :=
  Φ ((a : B) ^ 2) - (Φ a) ^ 2

/-- State seminorm coefficient (n1-holes ⟨1⟩1). -/
def squareSeminormConst : ℝ := 6

/-- Uniform bound on the projected square and square error (n1-holes ⟨2⟩2). -/
noncomputable def squareBound : ℝ := 5 / 4

/-- The approximant is a positive contraction (n1-holes ⟨1⟩1, ⟨2⟩1). -/
theorem kadisonDifference_interval (h : Hypotheses Φ η) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    0 ≤ kadisonDifference a ∧ kadisonDifference a ≤ 1 := by
  sorry

/-- Small image of the approximant (n1-holes ⟨1⟩1, ⟨2⟩1). -/
theorem kadisonDifference_image_le (h : Hypotheses Φ η) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    ‖Φ (kadisonDifference a)‖ ≤ varianceConst * η := by
  sorry

/-- The approximant is close to the square error (n1-holes ⟨1⟩1, ⟨2⟩1). -/
theorem squareError_sub_le (h : Hypotheses Φ η) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    ‖squareError a - kadisonDifference a‖ ≤ squareConst * η := by
  sorry

/-- Small weighted seminorm of the square error (n1-holes ⟨1⟩1, ⟨2⟩2). -/
theorem squareError_state_le (h : Hypotheses Φ η) (ρ : State E) (a : rangeAlgebra Φ)
    (ha : ‖a‖ ≤ 1) :
    stateSeminorm (weightedState h ρ) (squareError a) ≤ squareSeminormConst * Real.sqrt η := by
  sorry

/-- Uniform norm bound on the square error (n1-holes ⟨1⟩1, ⟨2⟩2). -/
theorem squareError_norm_le (h : Hypotheses Φ η) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    ‖squareError a‖ ≤ squareBound := by
  sorry

end AlmostIdempotent.N1
