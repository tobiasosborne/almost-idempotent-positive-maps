/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Analysis.Complex.Polynomial.UnitDiskFactor
public import Mathlib.Algebra.Polynomial.Expand
import Mathlib.Analysis.Complex.Polynomial.Basic

/-!
# Counting interior roots after squaring the variable

## Implementation notes

Factor into linear terms over ℂ. The same computation counts a double zero when
the two square roots coincide.
-/

@[expose] public section

namespace Polynomial

/-- Substitution of `z²` doubles the total multiplicity inside the open unit disk. -/
theorem card_unitDiskRoots_expand_two (p : ℂ[X]) :
    ((expand ℂ 2) p).unitDiskRoots.card = 2 * p.unitDiskRoots.card := by
  classical
  have hp := IsAlgClosed.splits p
  induction hp using Submonoid.closure_induction with
  | one => simp [unitDiskRoots]
  | mem q h =>
    obtain (⟨c, rfl⟩ | ⟨c, rfl⟩) := h
    · simp [unitDiskRoots]
    · obtain ⟨a, ha⟩ := IsAlgClosed.exists_pow_nat_eq (-c) (by decide : 0 < 2)
      have hc : c = -(a ^ 2) := by rw [ha, neg_neg]
      have hfactor : (X : ℂ[X]) ^ 2 + C c = (X - C a) * (X + C a) := by
        rw [hc, map_neg, map_pow]
        ring
      rw [map_add, expand_X, expand_C, hfactor, unitDiskRoots_mul (X_sub_C_ne_zero _)
        (X_add_C_ne_zero _)]
      simp only [unitDiskRoots, roots_X_add_C, roots_X_sub_C, Multiset.card_add,
        Multiset.filter_singleton, ← ha, norm_neg, norm_pow, sq_lt_one_iff₀ (norm_nonneg a)]
      split <;> simp
  | mul f g _ _ hf hg =>
    by_cases h₁ : f = 0
    · simp [h₁, unitDiskRoots]
    by_cases h₂ : g = 0
    · simp [h₂, unitDiskRoots]
    rw [map_mul, unitDiskRoots_mul ((expand_ne_zero (by decide : 0 < 2)).mpr h₁)
      ((expand_ne_zero (by decide : 0 < 2)).mpr h₂), unitDiskRoots_mul h₁ h₂]
    simp [hf, hg, Nat.mul_add]

end Polynomial
