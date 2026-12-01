/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Column
public import AlmostIdempotent.Resets.Bijective

/-!
# Block induction with a reset at each enlargement (t2-effective QED)

The old map need not preserve its old frame after a reset.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- Recognize any nonempty clique by induction on its cardinality (t2-blocks QED;
t2-effective 5–8). -/
theorem componentModel (hm : d.Maximal) (S : Finset (Fin r)) (hs : S.Nonempty)
    (hc : Clique d S) : ∃ s : ModelSpec, Recognized d S s (t h) := by
  sorry

end AlmostIdempotent.N2
