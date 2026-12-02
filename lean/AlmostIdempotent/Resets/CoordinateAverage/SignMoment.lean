/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.CoordinateAverage.Mean

/-!
# Orthogonality of independent coordinate flips

## Implementation notes

Toggling one sign pairs the off-diagonal terms with their negatives.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open Fintype (realMean realMean_const map_realMean)

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- The factor on a cell when its sign is flipped. -/
def flipWeight (b : Bool) : ℝ := if b then -1 else 1

/-- Toggling one coordinate is a permutation of all sign choices. -/
private def toggle (i : ι) : Equiv.Perm (ι → Bool) where
  toFun s := Function.update s i (!s i)
  invFun s := Function.update s i (!s i)
  left_inv s := by ext j; by_cases h : j = i <;> simp [h]
  right_inv s := by ext j; by_cases h : j = i <;> simp [h]

/-- A mixed sign moment vanishes and a diagonal sign moment equals one. -/
theorem flipWeight_moment (i j : ι) :
    realMean (fun s : ι → Bool ↦ flipWeight (s i) * flipWeight (s j)) =
      if i = j then 1 else 0 := by
  by_cases h : i = j
  · subst j
    have hh (s : ι → Bool) : flipWeight (s i) * flipWeight (s i) = 1 := by
      cases s i <;> simp [flipWeight]
    simp [hh, realMean_const]
  · simp only [h, ↓reduceIte]
    let f := fun s : ι → Bool ↦ flipWeight (s i) * flipWeight (s j)
    have he (s : ι → Bool) : f (toggle i s) = -f s := by
      cases hi : s i <;> cases hj : s j <;> simp [f, toggle, hi, hj, flipWeight, Ne.symm h]
    have hm : realMean f = realMean (fun s ↦ -f s) := by
      simp only [realMean]
      conv_lhs => rw [← Equiv.sum_comp (toggle i) f]
      simp_rw [he]
    change realMean f = 0
    have hneg : realMean (fun s ↦ -f s) = -realMean f := by
      simp [realMean, Finset.sum_neg_distrib]
    linarith

/-- A bilinear map evaluated on independent signed sums averages to its
diagonal terms, also when the target product fails associativity. -/
theorem flipWeight_bilinear {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
    (m : Product A) (a b : ι → A) :
    realMean (fun s : ι → Bool ↦
      m (∑ i, flipWeight (s i) • a i) (∑ j, flipWeight (s j) • b j)) = ∑ i, m (a i) (b i) := by
  have swap (v : (ι → Bool) → ι → A) :
      realMean (fun s ↦ ∑ j, v s j) = ∑ j, realMean (fun s ↦ v s j) := by
    unfold realMean
    rw [Finset.sum_comm, Finset.smul_sum]
  have scale (i j : ι) :
      realMean (fun s : ι → Bool ↦ (flipWeight (s i) * flipWeight (s j)) • m (a i) (b j)) =
        (if i = j then (1 : ℝ) else 0) • m (a i) (b j) := by
    rw [← flipWeight_moment]
    exact (map_realMean ((LinearMap.id : ℝ →ₗ[ℝ] ℝ).smulRight (m (a i) (b j))) _).symm
  simp_rw [LinearMap.map_sum₂, map_sum, LinearMap.map_smul₂, map_smul, smul_smul, swap, scale]
  simp

end AlmostIdempotent.N2
