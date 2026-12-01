/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.InitialBlocks

/-!
# Rank-one anchor cut (t2-effective 5.3)

The small residual and image estimate allow a proof to use any orthonormal basis adapted to the cut.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

open scoped Quaternion

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- Rank-one anchor assertion for a fixed concrete classical coefficient algebra
(t2-effective 5.3). The input is the particular reset map, before any basis change. -/
def AnchorTest (K : Type) [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
    [∀ n, HermMat.StandardCase K n] : Prop :=
  ∀ (S : Finset (Fin r)) (i : Fin r), i ∈ S → 3 ≤ S.card →
    ∀ α : HermMat K S.card ≃ₗ[ℝ] d.B S, IsApproxIncl (t h) (· * ·) 1
      (fun x y ↦ d.diamond S x y) (d.unit S) α.toLinearMap →
    ∃ c : HermMat K S.card, RankOne c ∧
      ‖c - α.symm ((d.Q S).rangeRestrict (d.p {i}))‖ ≤ cutMove * grid h ∧
      ‖(α c : A) - d.p {i}‖ ≤ anchorMove * grid h

/-- Spectral cut and rank comparison for all three classical sources (t2-effective 5.3). -/
theorem rankOneAnchor (hm : d.Maximal) : AnchorTest d ℝ ∧ AnchorTest d ℂ ∧ AnchorTest d ℍ[ℝ] := by
  sorry

end AlmostIdempotent.N2
