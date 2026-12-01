/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.HoleSquares

/-!
# One and two range multipliers against a positive contraction

## Implementation notes

The scalar sandwich estimate is local to each state. Keeping the same state throughout the
quadratic estimate avoids interchanging a supremum and a square root.
-/

@[expose] public section

namespace AlmostIdempotent.N1

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

variable {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} {η : ℝ}

/-- One multiplier at a positive contraction (n1-holes ⟨1⟩2). -/
def positiveMulConst : ℝ := 22

/-- Pairing against a range square (n1-holes ⟨1⟩2). -/
def squarePairConst : ℝ := 46

/-- Constant term in the quadratic sandwich estimate (n1-holes ⟨2⟩2). -/
def sandwichBaseConst : ℝ := 107

/-- Closed sandwich bound (n1-holes ⟨1⟩3). -/
def sandwichConst : ℝ := 223

/-- Two multipliers at a positive contraction (n1-holes ⟨1⟩3). -/
def positiveNestedConst : ℝ := 53

/-- One multiplier at a square error (n1-holes ⟨1⟩4). -/
def squareMulConst : ℝ := 39

/-- Two multipliers at a square error (n1-holes ⟨1⟩4). -/
def squareNestedConst : ℝ := 70

/-- Image of one multiplication (n1-holes ⟨1⟩2). -/
theorem positive_mul_image_le (h : Hypotheses Φ η) (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1) {Z : B}
    (hZ₀ : 0 ≤ Z) (hZ₁ : Z ≤ 1)
    (hZΦ : ‖Φ Z‖ ≤ varianceConst * η) :
    ‖Φ (circ (b : B) Z)‖ ≤ positiveMulConst * η := by
  sorry

/-- Testing the ambient square against the contraction (n1-holes ⟨1⟩2). -/
theorem square_pair_le (h : Hypotheses Φ η) (ρ : State E) (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1)
    {Z : B} (hZ₀ : 0 ≤ Z) (hZ₁ : Z ≤ 1)
    (hZΦ : ‖Φ Z‖ ≤ varianceConst * η) :
    |expect (weightedState h ρ) (circ ((b : B) ^ 2) Z)| ≤ squarePairConst * η := by
  sorry

/-- State seminorm before closing the sandwich inequality (n1-holes ⟨1⟩3, ⟨2⟩1). -/
theorem positive_mul_seminorm_le (h : Hypotheses Φ η) (ρ : State E) (b : rangeAlgebra Φ)
    (hb : ‖b‖ ≤ 1) {Z : B} (hZ₀ : 0 ≤ Z) (hZ₁ : Z ≤ 1)
    (hZΦ : ‖Φ Z‖ ≤ varianceConst * η) :
    stateSeminorm (weightedState h ρ) (circ (b : B) Z) ≤
      (weightedConst * Real.sqrt η +
        Real.sqrt (expect (weightedState h ρ) ((b : B) * Z * b))) / 2 := by
  sorry

/-- Scalar quadratic inequality (n1-holes ⟨1⟩3, ⟨2⟩2). -/
theorem sandwich_self_bound (h : Hypotheses Φ η) (ρ : State E) (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1)
    {Z : B} (hZ₀ : 0 ≤ Z) (hZ₁ : Z ≤ 1)
    (hZΦ : ‖Φ Z‖ ≤ varianceConst * η) :
    (expect (weightedState h ρ) ((b : B) * Z * b)) ≤
      sandwichBaseConst * η +
        weightedConst * Real.sqrt (η * (expect (weightedState h ρ) ((b : B) * Z * b))) := by
  sorry

/-- Closed scalar sandwich bound (n1-holes ⟨1⟩3, ⟨2⟩3). -/
theorem sandwich_le (h : Hypotheses Φ η) (ρ : State E) (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1) {Z : B}
    (hZ₀ : 0 ≤ Z) (hZ₁ : Z ≤ 1)
    (hZΦ : ‖Φ Z‖ ≤ varianceConst * η) :
    (expect (weightedState h ρ) ((b : B) * Z * b)) ≤ sandwichConst * η := by
  sorry

/-- Image after a second multiplication (n1-holes ⟨1⟩3, ⟨2⟩3). -/
theorem positive_nested_image_le (h : Hypotheses Φ η) (u : rangeAlgebra Φ) (hu : ‖u‖ ≤ 1)
    (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1) {Z : B} (hZ₀ : 0 ≤ Z) (hZ₁ : Z ≤ 1)
    (hZΦ : ‖Φ Z‖ ≤ varianceConst * η) :
    ‖Φ (circ (u : B) (circ (b : B) Z))‖ ≤ positiveNestedConst * η := by
  sorry

/-- One multiplier on a square error (n1-holes ⟨1⟩4). -/
theorem square_mul_le (h : Hypotheses Φ η) (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1)
    (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    ‖spectralIdempotent Φ (circ (b : B) (squareError a))‖ ≤ squareMulConst * η := by
  sorry

/-- Two multipliers on a square error (n1-holes ⟨1⟩4). -/
theorem square_nested_le (h : Hypotheses Φ η) (u : rangeAlgebra Φ) (hu : ‖u‖ ≤ 1)
    (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1)
    (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    ‖spectralIdempotent Φ (circ (u : B) (circ (b : B) (squareError a)))‖ ≤
      squareNestedConst * η := by
  sorry

end AlmostIdempotent.N1
