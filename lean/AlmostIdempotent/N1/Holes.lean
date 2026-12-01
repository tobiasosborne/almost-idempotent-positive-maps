/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.HoleMultipliers

/-!
# Projected products involving holes

## Implementation notes

All three final bounds are multilinear norm bounds on arbitrary range factors. They can
therefore be used directly on projected squares whose norms can exceed one.
-/

@[expose] public section

namespace AlmostIdempotent.N1

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

variable {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} {η : ℝ}

/-- The ambient error h(r,s) = (I−P)(r∘s) (n1-holes, statement). -/
noncomputable def hole (r s : rangeAlgebra Φ) : B :=
  circ (r : B) s - spectralIdempotent Φ (circ (r : B) s)

/-- One-multiplier coefficient C₁ (n1-holes QED). -/
def holeMulConst : ℝ := 78

/-- Two-multiplier coefficient C₂ (n1-holes QED). -/
def holeNestedConst : ℝ := 140

/-- General hole-pair coefficient (n1-holes QED). -/
def holePairConst : ℝ := 165

/-- Polarization into square errors (n1-holes QED). -/
theorem hole_polarization (r s : rangeAlgebra Φ) :
    hole r s = squareError ((2⁻¹ : ℝ) • (r - s)) - squareError ((2⁻¹ : ℝ) • (r + s)) := by
  sorry

/-- Uniform seminorm bound for a bilinear hole (n1-holes QED). -/
def holeSeminormConst : ℝ := 12

/-- Uniform norm bound for a bilinear hole (n1-holes QED). -/
noncomputable def holeBound : ℝ := 9 / 4

/-- Seminorm of a polarized hole (n1-holes QED). -/
theorem hole_state_le (h : Hypotheses Φ η) (ρ : State E) (r s : rangeAlgebra Φ) (hr : ‖r‖ ≤ 1)
    (hs : ‖s‖ ≤ 1) :
    stateSeminorm (weightedState h ρ) (hole r s) ≤ holeSeminormConst * Real.sqrt η := by
  sorry

/-- Operator norm of a polarized hole (n1-holes QED). -/
theorem hole_norm_le (h : Hypotheses Φ η) (r s : rangeAlgebra Φ) (hr : ‖r‖ ≤ 1) (hs : ‖s‖ ≤ 1) :
    ‖hole r s‖ ≤ holeBound := by
  sorry

/-- Projected product with one range multiplier (n1-holes QED). -/
theorem hole_mul_le (h : Hypotheses Φ η) (b r s : rangeAlgebra Φ) :
    ‖spectralIdempotent Φ (circ (b : B) (hole r s))‖ ≤
      holeMulConst * η * ‖b‖ * ‖r‖ * ‖s‖ := by
  sorry

/-- Projected product with two range multipliers (n1-holes QED). -/
theorem hole_nested_le (h : Hypotheses Φ η) (u b r s : rangeAlgebra Φ) :
    ‖spectralIdempotent Φ (circ (u : B) (circ (b : B) (hole r s)))‖ ≤
      holeNestedConst * η * ‖u‖ * ‖b‖ * ‖r‖ * ‖s‖ := by
  sorry

/-- Projected product of arbitrary holes (n1-holes QED). -/
theorem hole_pair_le (h : Hypotheses Φ η) (r s t v : rangeAlgebra Φ) :
    ‖spectralIdempotent Φ (circ (hole r s) (hole t v))‖ ≤
      holePairConst * η * ‖r‖ * ‖s‖ * ‖t‖ * ‖v‖ := by
  sorry

end AlmostIdempotent.N1
