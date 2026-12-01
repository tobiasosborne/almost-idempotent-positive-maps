/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Components

/-!
# Binary assembly and root transfer (t2-effective 4.3 and QED)

Internal resets have ambient defect bound D h. At the root the defect drops to h.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- The projected sum gives a bijection when all cross links vanish (t2-effective 4.3). -/
theorem mergeModels (S T : Finset (Fin r)) (hs : S.Nonempty) (ht : T.Nonempty)
    (hd : Disjoint S T) (hz : ∀ i ∈ S, ∀ j ∈ T, ¬ d.Linked i j) (a b : ModelSpec)
    (ha : Recognized d S a (t h)) (hb : Recognized d T b (t h)) :
    Recognized d (S ∪ T) (joinSpec a b) (mergeTest * grid h) := by
  sorry

/-- Induct over the partition by link equivalence, resetting after each merge
(t2-assembly 2, t2-effective QED). -/
theorem assembleComponents (hm : d.Maximal) (hr : 0 < r) :
    ∃ s : ModelSpec, Recognized d Finset.univ s (t h) := by
  sorry

/-- Transfer the full range of the identity to the ambient space and reset at defect h
(t2-assembly 2 QED). -/
theorem rootReset (hr : 0 < r) (s : ModelSpec) (hv : Recognized d Finset.univ s (t h)) :
    Models (JBModel s) (resetConstB * h) m e := by
  sorry

/-- Restore the original norm coordinates, product and unit (t2-assembly 3). -/
theorem restoreOriginal {ε : ℝ} (ha : IsNormApproxJB ε m e) (hs : ε ≤ unitRadius)
    (s : ModelSpec) (hv : Models (JBModel s) (resetConstB * (workingDefect ε))
      (workingMul m e) (workingUnit e)) :
    Models (JBModel s) (2 * (resetConstB * (workingDefect ε) + ε)) m e := by
  sorry

end AlmostIdempotent.N2
