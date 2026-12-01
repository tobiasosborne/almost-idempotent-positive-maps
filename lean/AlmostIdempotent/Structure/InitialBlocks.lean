/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.BlockTypes
public import AlmostIdempotent.Approx.RankTwo

/-!
# Recognition of one-, two- and three-vertex corners (t2-effective 5)

Triple recognition accepts any clique; the clique can be part of a larger component.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- Scalar corner recognition (t2-effective 5.1). -/
theorem singletonModel (hm : d.Maximal) (i : Fin r) :
    Recognized d {i} scalarSpec (cornerD * h) := by
  sorry

/-- The two perturbed endpoint projections have rank one; apply spin recognition
(t2-effective 5.1). -/
theorem pairModel (hm : d.Maximal) {i j : Fin r} (hne : i ≠ j) (hl : d.Linked i j) :
    Recognized d {i, j} (spinSpec (d.mixedDim {i} {j})) (spinTest * grid h) := by
  sorry

/-- Six coordinate summands and the Jordan multiplication table (t2-effective 5.2). -/
theorem tripleModel (hm : d.Maximal) (S : Finset (Fin r)) (hc : Clique d S) (hs : S.card = 3)
    {i j : Fin r} (hi : i ∈ S) (hj : j ∈ S) (hne : i ≠ j) :
    Recognized d S (matrixSpec (d.mixedDim {i} {j}) 3) (triangleTest * triangle h) := by
  sorry

end AlmostIdempotent.N2
