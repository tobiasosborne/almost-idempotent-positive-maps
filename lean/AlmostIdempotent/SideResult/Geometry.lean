/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.Corner

/-!
# Pauli generators and regular simplex frames

## Implementation notes
All Gram constraints use the Hilbert space inner product or the operator Jordan product.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

/-- Anticommuting Pauli strings and the vector deleted by hyperplane compression,
`s-spin` ⟨1⟩1 ⟨2⟩1–2. -/
theorem pauliSystem (k : ℕ) (hk : 4 ≤ k) :
    ∃ (G : Fin (2 * k) → Herm (2 ^ k)) (ξ : Hilb (2 ^ k)), ‖ξ‖ = 1 ∧
      (∀ i, inner ℂ ξ ((G i).val ξ) = 0) ∧
      (∀ i, LinearMap.trace ℂ _ (G i).val.toLinearMap = 0) ∧
      ∀ i j, jordanMul (G i) (G j) = if i = j then 1 else 0 := by
  sorry

/-- Gram matrix and tight frame identity of the regular simplex, `s-simplex` ⟨1⟩1. -/
theorem simplexFrame (n : ℕ) (hn : 256 ≤ n) :
    ∃ u : Fin n → Hilb (n - 1),
      (∀ i j, inner ℂ (u i) (u j) = if i = j then 1 else -1 / ((n : ℂ) - 1)) ∧
      ∀ x : Hilb (n - 1), ((n - 1 : ℕ) : ℂ) • (∑ i, inner ℂ (u i) x • u i) = (n : ℂ) • x := by
  sorry

end AlmostIdempotent.SideResult
