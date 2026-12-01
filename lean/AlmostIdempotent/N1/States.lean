/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Ambient.Defs
public import Mathlib.Analysis.CStarAlgebra.GelfandNaimarkSegal

/-!
# States and their quadratic seminorms

## Implementation notes

A state is a normalized Mathlib positive linear functional. The tests for the norm are
implications with a nonnegative bound, including when there are no normalized states.
-/

@[expose] public section

namespace AlmostIdempotent.N1

open scoped ComplexOrder

variable (E : Type*) [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

/-- Normalized positive complex functionals on the operator algebra (n1-holes, preamble). -/
abbrev State := {ρ : B →ₚ[ℂ] ℂ // ρ 1 = 1}

variable {E}

/-- Real part of a state evaluation, equal to its real value on hermitians (n1-holes, preamble). -/
noncomputable def expect (ρ : State E) (x : B) : ℝ := (ρ.val x).re

/-- State seminorm on all operators, including nonhermitian products (n1-holes ⟨1⟩3). -/
noncomputable def stateSeminorm (ρ : State E) (x : B) : ℝ :=
  Real.sqrt (expect ρ (star x * x))

/-- The state obtained by precomposition with a unital positive map (n1-weighted-kadison ⟨1⟩1). -/
noncomputable def pullState {Φ : B →ₗ[ℂ] B} (hp : IsPositiveMap Φ) (hu : Φ 1 = 1)
    (ρ : State E) : State E :=
  ⟨ρ.val.comp (PositiveLinearMap.mk₀ Φ hp), by change ρ.val (Φ 1) = 1; rw [hu, ρ.property]⟩

/-- Contractivity of a state on hermitians (n1-holes preamble). -/
theorem expect_abs_le (ρ : State E) {x : B} (hx : IsSelfAdjoint x) :
    |expect ρ x| ≤ ‖x‖ := by
  sorry

/-- Hermitian norm recovered by normalized positive functionals (n1-holes preamble). -/
theorem norm_le_of_states {x : B} (hx : IsSelfAdjoint x) {c : ℝ} (hc : 0 ≤ c)
    (h : ∀ ρ : State E, |expect ρ x| ≤ c) :
    ‖x‖ ≤ c := by
  sorry

/-- Triangle inequality for the state seminorm (n1-holes preamble). -/
theorem stateSeminorm_add_le (ρ : State E) (x y : B) :
    stateSeminorm ρ (x + y) ≤ stateSeminorm ρ x + stateSeminorm ρ y := by
  exact norm_add_le (ρ.val.toPreGNS x) (ρ.val.toPreGNS y)

/-- Domination by the operator norm (n1-holes ⟨2⟩2). -/
theorem stateSeminorm_le_norm (ρ : State E) (x : B) :
    stateSeminorm ρ x ≤ ‖x‖ := by
  sorry

end AlmostIdempotent.N1
