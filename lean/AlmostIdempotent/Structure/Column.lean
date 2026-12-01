/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression

/-!
# Whole-column extension (t2-effective 5.3, 6–7)

The new corner and the old support both use the original ambient space.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- Add one index using the same coefficient field and the dictionary one-projection
(t2-effective 6–7). -/
theorem extendBlock (hm : d.Maximal) (S : Finset (Fin r)) {j : Fin r} (hj : j ∉ S)
    (hc : Clique d (insert j S)) (hs : 3 ≤ S.card) {a b : Fin r} (ha : a ∈ S)
    (hb : b ∈ S) (hab : a ≠ b)
    (old : Recognized d S (matrixSpec (d.mixedDim {a} {b}) S.card) (t h)) :
    Recognized d (insert j S) (matrixSpec (d.mixedDim {a} {b}) (S.card + 1))
      (columnTest * (columnFactor * grid h + t h)) := by
  sorry

end AlmostIdempotent.N2
