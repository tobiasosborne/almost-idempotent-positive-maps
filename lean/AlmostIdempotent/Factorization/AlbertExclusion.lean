/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.AlbertTransfer

/-!
# Effective exclusion of an exceptional coordinate

## Implementation notes
Restriction to one coordinate does not preserve the full model unit.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
/-- The scaled octonionic witness, `t3-albert-effective` ⟨2⟩3. -/
theorem albertWitness : ∃ x y z : Albert, ‖x‖ ≤ 1 ∧ ‖y‖ ≤ 1 ∧ ‖z‖ ≤ 1 ∧
    ‖Inputs.glennie (· * ·) x y z‖ = 1 / 27 := by
  sorry

/-- Contradiction between (A5) and the Kadison lower bound, ⟨2⟩4. -/
theorem noAlbertTest {Φ : Op E →ₗ[ℂ] Op E} {η : ℝ} (h : Data Φ η) (hη : η ≤ albertEta)
    (u : Albert →ₗ[ℝ] rangeAlgebra Φ) : ¬ AlbertTest u := by
  sorry

/-- Restrict the given isomorphism to a putative Albert coordinate, ⟨1⟩3. -/
theorem noAlbert {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ} (h : Data Φ η) (hη : η ≤ albertEta)
    {s : ModelSpec} (v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ) (hv : RangeIso δ v)
    (hδ : δ ≤ albertDelta) : s.albert = 0 := by
  sorry

/-- The nonunital δ₁-inclusion is impossible, `t3-albert-effective` ⟨1⟩2.
The norm and product inequalities are all that the argument uses. -/
theorem noAlbertInclusion {Φ : Op E →ₗ[ℂ] Op E} {η : ℝ} (h : Data Φ η) (he : η ≤ albertEta)
    (u : Albert →ₗ[ℝ] rangeAlgebra Φ)
    (hl : ∀ x, (1 - albertDelta) * ‖x‖ ≤ ‖u x‖)
    (hu : ∀ x, ‖u x‖ ≤ (1 + albertDelta) * ‖x‖)
    (hm : ∀ x y, ‖rangeMul Φ (u x) (u y) - u (x * y)‖ ≤ albertDelta * ‖x‖ * ‖y‖) : False := by
  sorry

/-- Invert a reverse-oriented isomorphism using δ/(1−δ)³,
`t3-no-albert` QED and `t3-albert-effective` ⟨1⟩3. -/
theorem noAlbertReverse {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ} (h : Data Φ η) (he : η ≤ albertEta)
    {s : ModelSpec} (w : rangeAlgebra Φ ≃ₗ[ℝ] JBModel s)
    (hw : IsApproxIncl δ (fun x y ↦ rangeMul Φ x y) (rangeOne Φ) (· * ·) 1 w.toLinearMap)
    (h₀ : 0 ≤ δ) (hd : δ ≤ albertDelta) : s.albert = 0 := by
  sorry

end AlmostIdempotent.Factorization
