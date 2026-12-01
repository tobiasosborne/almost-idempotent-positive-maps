/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Table

/-!
# Finite table replay (t2-effective 7.3–4)

The small presentations and the rank-five restrictions have independent worker interfaces.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable {m : Product A} {e : A} {h s : ℝ}

/-- Projection-free table estimate at one old rank and coefficient dimension (t2-effective 7.3). -/
def Replay (m : Product A) (s : ℝ) (n k : ℕ) : Prop :=
  ∀ V : Entry n k → A, (∀ a, ‖V a‖ ≤ basisNorm) →
    (∀ a b, Seed a b → ‖pairError m V a b‖ ≤ seedBound * s) →
    ∀ a b, ‖pairError m V a b‖ ≤ tableCost * s

/-- Nine exact certificates, with the six-tree residual and integer cost recurrence
(t2-effective 7.3–4; scratch/effective-A2/cert). -/
theorem replaySmall (ha : IsNormApproxJB h m e) (hh : h ≤ 1) (hs : h ≤ s)
    {n k : ℕ} (hn : n ∈ [3, 4, 5]) (hk : k ∈ [1, 2, 4]) : Replay m s n k := by
  sorry

/-- Restrict the two anchors and all active vertices to an old rank-five subframe
(t2-effective 7.4). -/
theorem replayRestriction {n k : ℕ} (hn : 5 ≤ n) (hk : k ∈ [1, 2, 4])
    (hs : 0 ≤ s) (hsmall : Replay m s 5 k) : Replay m s n k := by
  sorry

end AlmostIdempotent.N2
