/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Ambient.Defs

/-!
# Basic properties of positive unital maps on `B(H)`

For a positive linear `Φ` on `B(H)`, `dim H < ∞`:

* `Φ` commutes with the adjoint and maps hermitian elements to hermitian elements;
* if `Φ` is also unital, `-‖a‖ ≤ Φ a ≤ ‖a‖` and `‖Φ a‖ ≤ ‖a‖` for hermitian `a`
  (`dictionary.tex`, "Norms of maps"; node `n1-spectral` step ⟨1⟩2);
* `‖Φ X‖ ≤ 2 ‖X‖` for all `X` (split into hermitian and skew-hermitian parts).

## Interface status
Statements fixed by the orchestrator; proofs are worker obligations (`lean/STATUS.md`).
-/

@[expose] public section

namespace AlmostIdempotent

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

/-- A positive map on `B(H)` commutes with the adjoint. -/
theorem IsPositiveMap.map_star {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} (hΦ : IsPositiveMap Φ)
    (X : E →L[ℂ] E) : Φ (star X) = star (Φ X) := by
  sorry

/-- A positive map on `B(H)` maps hermitian elements to hermitian elements. -/
theorem IsPositiveMap.isSelfAdjoint_map {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} (hΦ : IsPositiveMap Φ)
    {a : E →L[ℂ] E} (ha : IsSelfAdjoint a) : IsSelfAdjoint (Φ a) := by
  sorry

/-- A positive map is monotone. -/
theorem IsPositiveMap.monotone {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} (hΦ : IsPositiveMap Φ)
    {a b : E →L[ℂ] E} (hab : a ≤ b) : Φ a ≤ Φ b := by
  sorry

/-- A positive unital map is contractive on hermitian elements. -/
theorem IsPositiveMap.norm_map_le_of_isSelfAdjoint {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)}
    (hΦ : IsPositiveMap Φ) (h1 : Φ 1 = 1) {a : E →L[ℂ] E} (ha : IsSelfAdjoint a) :
    ‖Φ a‖ ≤ ‖a‖ := by
  sorry

/-- A positive unital map has norm at most `2` on all of `B(H)`. -/
theorem IsPositiveMap.norm_map_le_two_mul {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)}
    (hΦ : IsPositiveMap Φ) (h1 : Φ 1 = 1) (X : E →L[ℂ] E) : ‖Φ X‖ ≤ 2 * ‖X‖ := by
  sorry

end AlmostIdempotent
