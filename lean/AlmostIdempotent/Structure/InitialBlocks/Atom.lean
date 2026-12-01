/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.BlockTypes

/-!
# Projected atoms inside a larger corner

The coordinate map controls multiplication of nested partial sums. Applying the
quadratic polynomial for the corner projection then controls the displacement of
each atom under projection.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

omit [FiniteDimensional ℝ A] in
include d in
/-- Corner and diagonal errors are bounded by the common comparison scale. -/
theorem atomScales : 0 ≤ t h ∧ h ≤ t h ∧ resetBound * h ≤ t h ∧ cornerD * h ≤ t h ∧
    31 * grid h ≤ peirceRadius := by
  have hr : 1 ≤ resetBound := le_max_left _ _
  have hn := d.nonneg
  have hD : 1 ≤ cornerD := by unfold cornerD cornerFactor modFactor; nlinarith
  have hr₀ := zero_le_one.trans hr
  have hD₀ := zero_le_one.trans hD
  have hv := mul_nonneg hD₀ hn
  have hs : t h ≤ t (workingDefect n2Threshold) := by unfold t; gcongr; exact d.small
  have hs' : grid h ≤ grid (workingDefect n2Threshold) := by
    unfold grid; gcongr; norm_num [gridFactor]
  have tests := (thresholdTests (ε := n2Threshold) (by unfold n2Threshold; positivity)
    le_rfl).2.2.2.2.2.1
  refine ⟨mul_nonneg (mul_nonneg hr₀ hD₀) hn, ?_, ?_, ?_, ?_⟩
  · apply le_mul_of_one_le_left hn
    nlinarith only [mul_nonneg (sub_nonneg.mpr hr) hD₀, hD]
  · unfold t
    gcongr
    exact le_mul_of_one_le_right hr₀ hD
  · unfold t
    rw [mul_assoc]
    exact le_mul_of_one_le_left hv hr
  · exact (mul_le_mul_of_nonneg_left hs' (by norm_num : (0 : ℝ) ≤ 31)).trans tests

omit [FiniteDimensional ℝ A] in
/-- All partial sums have norm close to one from above. -/
theorem partialSum_norm_le (S : Finset (Fin r)) : ‖d.p S‖ ≤ 1 + resetBound * h := by
  let a : Diag r := fun j ↦ if j ∈ S then 1 else 0
  have ha : ‖a‖ ≤ 1 := (pi_norm_le_iff_of_nonneg zero_le_one).mpr (fun j ↦ by
    by_cases hj : j ∈ S <;> simp [a, hj])
  have hr : 0 ≤ resetBound := zero_le_one.trans (le_max_left _ _)
  have hh : 0 ≤ 1 + resetBound * h := by linarith [mul_nonneg hr d.nonneg]
  change ‖d.map a‖ ≤ _
  exact (d.incl.norm_le a).trans (by simpa using mul_le_mul_of_nonneg_left ha hh)

omit [FiniteDimensional ℝ A] in
/-- Lower norm of an individual diagonal atom. -/
theorem atom_norm_ge (i : Fin r) : 1 - resetBound * h ≤ ‖d.p {i}‖ := by
  let a : Diag r := fun j ↦ if j ∈ ({i} : Finset _) then 1 else 0
  have hn : ‖a‖ = 1 := le_antisymm ((pi_norm_le_iff_of_nonneg zero_le_one).mpr (fun j ↦ by
    by_cases h : j = i <;> simp [a, h])) (by simpa [a] using norm_le_pi_norm a i)
  change _ ≤ ‖d.map a‖
  simpa only [hn, mul_one] using d.incl.norm_ge a

omit [FiniteDimensional ℝ A] in
/-- An atom supported inside a diagonal sum is almost fixed by its multiplier. -/
theorem nestedAtom_product (S : Finset (Fin r)) {i : Fin r} (hi : i ∈ S) :
    ‖m (d.p S) (d.p {i}) - d.p {i}‖ ≤ resetBound * h := by
  let a : Diag r := fun j ↦ if j ∈ S then 1 else 0
  let b : Diag r := fun j ↦ if j ∈ ({i} : Finset _) then 1 else 0
  have hn (T : Finset (Fin r)) : ‖(fun j ↦ if j ∈ T then (1 : ℝ) else 0)‖ ≤ 1 :=
    (pi_norm_le_iff_of_nonneg zero_le_one).mpr (fun j ↦ by
      by_cases hj : j ∈ T <;> simp [hj])
  have eq : a * b = b := by ext j; by_cases h : j = i <;> simp [a, b, h, hi]
  have H := d.incl.map_mul a b
  rw [eq] at H
  refine H.trans ?_
  have hR : 0 ≤ resetBound * h := mul_nonneg (zero_le_one.trans (le_max_left _ _)) d.nonneg
  calc
    _ ≤ resetBound * h * 1 * 1 := by gcongr <;> apply hn
    _ = _ := by ring

/-- Acting by the quadratic projection on a vector already nearly fixed by the multiplier. -/
theorem cornerProjection_near_fixed (S : Finset (Fin r)) (x : A) (hn : ‖d.p S‖ ≤ 2)
    (hh : h ≤ 1) : ‖d.Q S x - x‖ ≤ projectionComparison * t h * ‖x‖ +
      9 * ‖m (d.p S) x - x‖ := by
  let T := m (d.p S)
  have hT (z : A) : ‖T z‖ ≤ 4 * ‖z‖ := (d.algebra.norm_mul_le _ _).trans (by
    gcongr; nlinarith [d.nonneg, mul_nonneg (sub_nonneg.mpr hh) (norm_nonneg (d.p S))])
  let y := T x - x
  have eq : (2 • T ^ 2 - T) x - x = (2 : ℝ) • T y + y := by
    simp [y, pow_two, two_smul, map_sub]
    abel
  have hP := (cornerProjection d S).2.2.2 x
  have H := norm_sub_le_norm_sub_add_norm_sub (d.Q S x) ((2 • T ^ 2 - T) x) x
  rw [eq] at H
  have hy := norm_add_le ((2 : ℝ) • T y) y
  rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)] at hy
  change _ ≤ projectionComparison * t h * ‖x‖ + 9 * ‖y‖
  linarith only [H, hP, hy, hT y]

/-- Basic norm and displacement estimates for a projected atom in any containing corner. -/
theorem projectedAtom (S : Finset (Fin r)) {i : Fin r} (hi : i ∈ S) :
    let x := d.p {i}
    let p := (d.Q S).rangeRestrict x
    ‖d.p S‖ ≤ 2 ∧ ‖x‖ ≤ 2 ∧ ‖(p : A) - x‖ ≤ grid h ∧ 1 / 2 ≤ ‖p‖ ∧ ‖p‖ ≤ 2 := by
  obtain ⟨ht, hh, hr, _, hsmall⟩ := atomScales d
  norm_num [peirceRadius] at hsmall
  have hgrid : grid h = 10 ^ 50 * t h := rfl
  have hs := partialSum_norm_le d S
  have hx := partialSum_norm_le d {i}
  have hs' : ‖d.p S‖ ≤ 2 := by linarith
  have hx' : ‖d.p {i}‖ ≤ 2 := by linarith
  have H := cornerProjection_near_fixed d S (d.p {i}) hs' (by linarith)
  have move : ‖d.Q S (d.p {i}) - d.p {i}‖ ≤ grid h := by
    have H' := nestedAtom_product d S hi
    have hn' := mul_le_mul_of_nonneg_left hx' (mul_nonneg
      (by norm_num [projectionComparison]) ht : 0 ≤ projectionComparison * t h)
    unfold projectionComparison at H hn'
    linarith
  refine ⟨hs', hx', move, ?_, ?_⟩
  · change 1 / 2 ≤ ‖d.Q S (d.p {i})‖
    have H' := norm_sub_norm_le (d.p {i}) (d.Q S (d.p {i}))
    rw [norm_sub_rev] at H'
    linarith [atom_norm_ge d i]
  · change ‖d.Q S (d.p {i})‖ ≤ 2
    linarith [norm_sub_norm_le (d.Q S (d.p {i})) (d.p {i})]

end AlmostIdempotent.N2
