/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.AlgebraicTopology.EquivariantKTheory.PolynomialIndex

/-!
# The complex equivariant divisibility obstruction

## Implementation notes

Each successive polynomial index divides the virtual character multiplicity by two.
The last complex coordinate contributes no divisibility condition.
-/

@[expose] public section

namespace EquivariantKTheory.SignSymbol

/-- Remove one complex coordinate from a symbol and halve its multiplicity. -/
theorem exists_half_weight {d k : ℕ} (S : SignSymbol (d + 2) k) :
    ∃ (l : ℕ) (T : SignSymbol (d + 1) l), S.weight = 2 * T.weight := by
  obtain ⟨P⟩ := S.exists_polynomialLoop
  obtain ⟨l, T, hT⟩ := P.exists_indexSymbol
  exact ⟨l, T, P.twice_invariantZeros_sub.symm.trans (congrArg (2 * ·) hT.symm)⟩

/-- The order-two equivariant Euler class in `d + 1` complex coordinates
forces divisibility by `2 ^ d`. -/
theorem pow_two_dvd_weight {d k : ℕ} (S : SignSymbol (d + 1) k) : (2 : ℤ) ^ d ∣ S.weight := by
  induction d generalizing k with
  | zero => simp
  | succ d ih =>
    obtain ⟨l, T, hT⟩ := S.exists_half_weight
    rw [hT, pow_succ']
    exact mul_dvd_mul_left 2 (ih T)

end EquivariantKTheory.SignSymbol
