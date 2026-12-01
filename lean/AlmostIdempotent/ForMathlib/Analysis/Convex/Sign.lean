/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Algebra.BigOperators.Ring.Finset
public import Mathlib.Algebra.Order.BigOperators.GroupWithZero.Finset
public import Mathlib.Basic.Real.Basic
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Convex weights on the vertices of a cube

## Implementation notes

The product of one-coordinate weights gives each sign its prescribed mean, also for an
empty index type.
-/

@[expose] public section

namespace Real

/-- Each point of a finite unit cube is the mean of a probability distribution on its
sign vectors. The weights can be chosen as a product of Bernoulli probabilities. -/
theorem exists_sign_weights {ι : Type*} [Fintype ι] [DecidableEq ι] (c : ι → ℝ)
    (hc : ∀ i, |c i| ≤ 1) :
    ∃ w : (ι → Bool) → ℝ, (∀ s, 0 ≤ w s) ∧ ∑ s, w s = 1 ∧
      ∀ i, ∑ s, w s * (if s i then 1 else -1) = c i := by
  let v (b : Bool) : ℝ := if b then 1 else -1
  let p (i : ι) (b : Bool) : ℝ := (1 + v b * c i) / 2
  have hsum (i : ι) : ∑ b, p i b = 1 := by
    rw [Fintype.sum_bool]
    simp [p, v]
    ring
  have hmoment (i : ι) : ∑ b, p i b * v b = c i := by
    rw [Fintype.sum_bool]
    simp [p, v]
    ring
  let w (s : ι → Bool) := ∏ i, p i (s i)
  refine ⟨w, ?_, ?_, ?_⟩
  · intro s
    apply Finset.prod_nonneg
    intro i _
    have hi := abs_le.mp (hc i)
    cases s i <;> simp [p, v] <;> linarith
  · simp only [w, ← Fintype.prod_sum, hsum, Finset.prod_const_one]
  · intro i
    calc
      ∑ s, w s * v (s i) = ∑ s : ι → Bool,
          ∏ j, p j (s j) * (if j = i then v (s j) else 1) := by
        simp only [Finset.prod_mul_distrib, Fintype.prod_ite_eq', w]
      _ = ∏ j, ∑ b, p j b * (if j = i then v b else 1) :=
        (Fintype.prod_sum (fun j b => p j b * (if j = i then v b else 1))).symm
      _ = c i := by
        rw [Finset.prod_eq_single i]
        · simpa using hmoment i
        · intro j _ hji
          simpa only [ite_eq_right hji, mul_one] using hsum j
        · simp

end Real
