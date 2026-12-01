/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Ambient.PositiveMap

/-!
# Full-space contractivity for positive unital maps

## Implementation notes

The finite-dimensional proof uses the spectral decomposition on unitaries and a two-unitary
representation of arbitrary contractions. Neither estimate uses approximate idempotence.
-/

@[expose] public section

namespace AlmostIdempotent.N1

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

variable {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} {η : ℝ}

/-- A positive unital map sends unitaries to contractions (n1-spectral ⟨1⟩2). -/
theorem unitary_image_le (hp : IsPositiveMap Φ) (hu : Φ 1 = 1) (u : unitary B) :
    ‖Φ u‖ ≤ 1 := by
  sorry

/-- Two-unitary representation of a contraction (n1-spectral ⟨1⟩2). -/
theorem contraction_unitary_average (x : B) (hx : ‖x‖ ≤ 1) :
    ∃ u v : unitary B, x = (2⁻¹ : ℝ) • ((u : B) + (v : B)) := by
  sorry

/-- Full-space contractivity of a positive unital map (n1-spectral ⟨1⟩2). -/
theorem norm_map_le (hpos : IsPositiveMap Φ) (hunit : Φ 1 = 1) (X : B) :
    ‖Φ X‖ ≤ ‖X‖ := by
  sorry

end AlmostIdempotent.N1
