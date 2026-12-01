/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Algebra.Order.Star.Real
public import Mathlib.Algebra.BigOperators.Ring.Finset

/-!
# Variance inequality for an operator-valued finite sum

## Implementation notes

Centering the scalar values at their operator-valued mean expresses the variance as a sum
of positive conjugates. The positive weights need only sum to the identity.
-/

@[expose] public section

namespace IsSelfAdjoint

/-- The square of a self-adjoint weighted mean is bounded by the weighted second moment
when the positive weights sum to one. -/
theorem mul_self_le_sum_sq_smul {A ι : Type*} [Ring A] [PartialOrder A] [StarRing A]
    [StarOrderedRing A] [Algebra ℝ A] [StarModule ℝ A] [Fintype ι]
    {b : A} (hb : IsSelfAdjoint b) (r : ι → ℝ) (q : ι → A) (hq : ∀ i, 0 ≤ q i)
    (h₀ : ∑ i, q i = 1) (h₁ : ∑ i, r i • q i = b) :
    b * b ≤ ∑ i, (r i ^ 2) • q i := by
  have centered (i : ι) : IsSelfAdjoint (r i • (1 : A) - b) := by
    simp [IsSelfAdjoint, star_smul, hb.star_eq]
  have expand (i : ι) :
      (r i • 1 - b) * q i * (r i • 1 - b) =
        (r i ^ 2) • q i - b * (r i • q i) - ((r i • q i) * b - b * q i * b) := by
    simp only [sub_mul, mul_sub, Algebra.smul_mul_assoc, Algebra.mul_smul_comm, one_mul, mul_one,
      smul_sub, smul_smul, sq]
  have h := Finset.sum_nonneg (s := Finset.univ)
    (fun i _ ↦ (centered i).conjugate_nonneg (hq i))
  simpa only [expand, Finset.sum_sub_distrib, ← Finset.sum_mul, ← Finset.mul_sum,
    h₀, h₁, mul_one, sub_self, sub_zero, sub_nonneg] using h

end IsSelfAdjoint
