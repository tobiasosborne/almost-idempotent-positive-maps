/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.Holes

/-!
# The projected Jordan identity

## Implementation notes

The sharper mixed-hole estimate pairs a diagonal hole with a polarized one. In the word
expansions the leading terms are ambient Jordan words, so they cancel exactly.
-/

@[expose] public section

namespace AlmostIdempotent.N1

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

variable {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} {η : ℝ}

/-- Square moment coefficient in units of η (5δ for δ=4η) (n1-jordan ⟨1⟩1). -/
def diagonalMomentConst : ℝ := 20

/-- Mixed-hole coefficient used in the Jordan identity (n1-jordan ⟨1⟩2). -/
def jordanPairConst : ℝ := 52

/-- Interval and first moment for the negative diagonal hole (n1-jordan ⟨1⟩1, ⟨2⟩1). -/
theorem diagonalHole_bounds (h : Hypotheses Φ η) (ρ : State E) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    let δ := spectralConst * η
    let q := squareError a
    (-((3 * δ) • (1 : B))) ≤ q ∧ q ≤ (1 + δ) • (1 : B) ∧
      |expect (weightedState h ρ) q| ≤ δ * (1 + δ) := by
  sorry

/-- Square moment of a diagonal hole (n1-jordan ⟨1⟩1, ⟨2⟩2). -/
theorem diagonalHole_moment (h : Hypotheses Φ η) (ρ : State E) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1) :
    expect (weightedState h ρ) (hole a a ^ 2) ≤ diagonalMomentConst * η := by
  sorry

/-- Sharp pair estimate for the Jordan word (n1-jordan ⟨1⟩2). -/
theorem jordan_hole_pair_le (h : Hypotheses Φ η) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1)
    (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1) :
    ‖spectralIdempotent Φ (circ (hole a a) (hole a b))‖ ≤ jordanPairConst * η := by
  sorry

/-- Expansion of the left projected word (n1-jordan ⟨1⟩3). -/
theorem jordan_left_expansion (h : Hypotheses Φ η) (a b : rangeAlgebra Φ) :
    let p := rangeMul Φ a a
    (rangeMul Φ (rangeMul Φ p b) a : B) =
      spectralIdempotent Φ (circ (circ ((a : B) ^ 2) b) a) -
      spectralIdempotent Φ (circ (circ (hole a a) b) a) -
      spectralIdempotent Φ (circ (hole p b) a) := by
  sorry

/-- Expansion of the right projected word (n1-jordan ⟨1⟩3). -/
theorem jordan_right_expansion (h : Hypotheses Φ η) (a b : rangeAlgebra Φ) :
    let p := rangeMul Φ a a
    let v := rangeMul Φ a b
    (rangeMul Φ p (rangeMul Φ b a) : B) =
      spectralIdempotent Φ (circ ((a : B) ^ 2) (circ (b : B) a)) -
      spectralIdempotent Φ (circ (p : B) (hole a b)) -
      spectralIdempotent Φ (circ (hole a a) (v : B)) -
      spectralIdempotent Φ (circ (hole a a) (hole a b)) := by
  sorry

/-- The error coefficients fit under the headline constant (n1-jordan ⟨1⟩4). -/
theorem jordan_coefficients_le :
    3 * squareBound * holeMulConst + holeNestedConst + jordanPairConst ≤ n1Const := by
  norm_num [squareBound, holeMulConst, holeNestedConst, jordanPairConst, n1Const]

/-- Exact cancellation of the leading terms (n1-jordan ⟨1⟩4). -/
theorem ambient_jordan_identity (a b : B) :
    circ (circ (a ^ 2) b) a = circ (a ^ 2) (circ b a) := by
  sorry

/-- Defect on the two unit balls (n1-jordan ⟨1⟩4). -/
theorem jordan_contractions (h : Hypotheses Φ η) (a : rangeAlgebra Φ) (ha : ‖a‖ ≤ 1)
    (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1) :
    ‖rangeMul Φ (rangeMul Φ (rangeMul Φ a a) b) a - rangeMul Φ (rangeMul Φ a a) (rangeMul Φ b a)‖ ≤
      n1Const * η := by
  sorry

/-- Homogeneous defect bound on the whole range (n1-jordan ⟨1⟩4). -/
theorem jordan_defect (h : Hypotheses Φ η) (a b : rangeAlgebra Φ) :
    ‖rangeMul Φ (rangeMul Φ (rangeMul Φ a a) b) a - rangeMul Φ (rangeMul Φ a a) (rangeMul Φ b a)‖ ≤
      n1Const * η * ‖a‖ ^ 3 * ‖b‖ := by
  sorry

end AlmostIdempotent.N1
