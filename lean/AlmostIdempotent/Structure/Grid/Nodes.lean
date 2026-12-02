/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Algebra.BigOperators.Fin
public import Mathlib.Data.Fin.VecNotation
import Mathlib.Tactic.FinCases

/-!
# The ten retained triples in the three-block interpolation

A retained triple has total weight at most two. Enumerating its three finite
coordinates once gives a case principle for the scalar projection identities.
-/

@[expose] public section

namespace AlmostIdempotent.N2.GridRank

/-- The nonnegative triples of integers with coordinate sum at most two. -/
def retainedNodes : List (Fin 3 × Fin 3 × Fin 3) :=
  [(0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1), (2, 0, 0),
    (0, 2, 0), (0, 0, 2), (1, 1, 0), (1, 0, 1), (0, 1, 1)]

/-- Check a scalar statement on the retained nodes by evaluating it on this list. -/
theorem retained_cases {P : (Fin 3 → Fin 3) → Prop} (a : Fin 3 → Fin 3)
    (ha : (∑ i, (a i).val) ≤ 2)
    (hp : ∀ t ∈ retainedNodes, P ![t.1, t.2.1, t.2.2]) : P a := by
  have hm : ∀ i j k : Fin 3, i.val + j.val + k.val ≤ 2 → (i, j, k) ∈ retainedNodes := by
    decide
  have h := hp _ (hm (a 0) (a 1) (a 2) (by simpa [Fin.sum_univ_three] using ha))
  have he : ![a 0, a 1, a 2] = a := by funext i; fin_cases i <;> rfl
  exact he ▸ h

end AlmostIdempotent.N2.GridRank
