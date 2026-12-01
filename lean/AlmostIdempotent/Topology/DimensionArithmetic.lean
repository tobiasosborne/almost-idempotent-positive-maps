/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Algebra.Order.Ring.Nat
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.NormNum

/-!
# Arithmetic endpoint of the complex division-dimension obstruction

## Implementation notes

From exponent four onward the power of two grows faster than twice the
successor of the exponent. The remaining cases are finite.
-/

@[expose] public section

namespace AlmostIdempotent.Topology

/-- Arithmetic endpoint of complex equivariant index descent. -/
theorem twice_succ_mem_of_pow_two_dvd {d : ℕ} (hd : 2 ^ d ∣ 2 * (d + 1)) :
    2 * (d + 1) ∈ [1, 2, 4, 8] := by
  have large (a : ℕ) : 2 * (a + 4 + 1) < 2 ^ (a + 4) := by
    induction a with
    | zero => decide
    | succ a ih =>
      rw [show a + 1 + 4 = a + 4 + 1 by omega, pow_succ]
      omega
  have small : d < 4 := by
    by_contra! h
    obtain ⟨a, rfl⟩ := Nat.exists_eq_add_of_le h
    have := Nat.le_of_dvd (by omega : 0 < 2 * (4 + a + 1)) hd
    have := large a
    rw [Nat.add_comm a 4] at this
    omega
  interval_cases d <;> norm_num at *

end AlmostIdempotent.Topology
