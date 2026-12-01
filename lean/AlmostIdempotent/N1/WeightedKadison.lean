/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.RangeAlgebra
public import AlmostIdempotent.N1.States

/-!
# The state-weighted Kadison estimate

## Implementation notes

The scalar covariance is evaluated in the pulled-back state, including the outer application
of the map in its first term. Its diagonal controls the mixed term by real Cauchy–Schwarz.
-/

@[expose] public section

namespace AlmostIdempotent.N1

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

variable {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} {η : ℝ}

/-- The state ω = ρΦ (n1-weighted-kadison ⟨1⟩1). -/
noncomputable abbrev weightedState (h : Hypotheses Φ η) (ρ : State E) : State E :=
  pullState h.positive h.unital ρ

/-- Scalar Kadison covariance, used on hermitian inputs (n1-weighted-kadison ⟨1⟩2). -/
noncomputable def covariance (Φ : B →ₗ[ℂ] B) (ω : State E) (x y : B) : ℝ :=
  expect ω (Φ (circ x y) - circ (Φ x) (Φ y))

/-- Range variance coefficient (n1-weighted-kadison ⟨1⟩2). -/
def varianceConst : ℝ := 9

/-- Mixed square-root coefficient (n1-weighted-kadison ⟨1⟩2). -/
def weightedConst : ℝ := 3

/-- Linear cost after replacing Φ by P (n1-weighted-kadison QED). -/
def weightedProjectionConst : ℝ := 8

/-- State Cauchy–Schwarz on the hermitian Jordan product (n1-holes preamble). -/
theorem expect_circ_le (ρ : State E) {x y : B} (hx : IsSelfAdjoint x) (hy : IsSelfAdjoint y) :
    |expect ρ (circ x y)| ≤ stateSeminorm ρ x * stateSeminorm ρ y := by
  sorry

/-- Pointwise invariance error (n1-weighted-kadison ⟨1⟩1). -/
theorem weighted_almost_invariant (h : Hypotheses Φ η) (ρ : State E) {z : B}
    (hz : IsSelfAdjoint z) :
    |expect (weightedState h ρ) (Φ z) - expect (weightedState h ρ) z| ≤ η * ‖z‖ := by
  sorry

/-- Cauchy–Schwarz for the positive semidefinite covariance (n1-weighted-kadison ⟨1⟩2). -/
theorem covariance_cauchy_schwarz (hp : IsPositiveMap Φ) (hu : Φ 1 = 1) (ω : State E)
    {x y : B} (hx : IsSelfAdjoint x) (hy : IsSelfAdjoint y) :
    |covariance Φ ω x y| ≤ Real.sqrt (covariance Φ ω x x) * Real.sqrt (covariance Φ ω y y) := by
  sorry

/-- Diagonal bound for a range contraction (n1-weighted-kadison ⟨1⟩2). -/
theorem range_variance_le (h : Hypotheses Φ η) (ρ : State E) (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1) :
    covariance Φ (weightedState h ρ) b b ≤ varianceConst * η := by
  sorry

/-- General diagonal bound (n1-weighted-kadison ⟨1⟩2). -/
theorem variance_le (h : Hypotheses Φ η) (ρ : State E) {z : B} (hz : IsSelfAdjoint z) :
    covariance Φ (weightedState h ρ) z z ≤ expect (weightedState h ρ) (z ^ 2) + η * ‖z‖ ^ 2 := by
  sorry

/-- Mixed estimate with the norm of Φz (n1-weighted-kadison QED). -/
theorem weighted_kadison (h : Hypotheses Φ η) (ρ : State E) (b : rangeAlgebra Φ) (hb : ‖b‖ ≤ 1)
    {z : B} (hz : IsSelfAdjoint z) :
    |expect (weightedState h ρ) (circ (b : B) z)| ≤
      ‖Φ z‖ + weightedConst * Real.sqrt η * stateSeminorm (weightedState h ρ) z +
        spectralConst * η * ‖z‖ := by
  sorry

/-- Mixed estimate with the norm of Pz (n1-weighted-kadison QED). -/
theorem weighted_kadison_projection (h : Hypotheses Φ η) (ρ : State E) (b : rangeAlgebra Φ)
    (hb : ‖b‖ ≤ 1)
    {z : B} (hz : IsSelfAdjoint z) :
    |expect (weightedState h ρ) (circ (b : B) z)| ≤
      ‖spectralIdempotent Φ z‖ + weightedConst * Real.sqrt η * stateSeminorm (weightedState h ρ) z +
        weightedProjectionConst * η * ‖z‖ := by
  sorry

end AlmostIdempotent.N1
