/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Corners

/-!
# Threshold tests on a working diagonal

Writing the working defect as a multiple of the original defect allows direct use of the
simultaneous threshold tests.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- The diagonal tolerance lies in both reset radii and is strictly below one. -/
theorem diagonalTolerance :
    0 ≤ tau ∧ tau ≤ coordinateRadius ∧ tau ≤ bijectiveRadius ∧ tau < 1 := by
  have hc : 0 ≤ coordinateRadius := by unfold coordinateRadius; positivity
  have hb : 0 ≤ bijectiveRadius := by unfold bijectiveRadius sumK; positivity
  unfold tau splitRadius
  constructor
  · positivity
  exact ⟨(min_le_right _ _).trans ((min_le_left _ _).trans (by linarith)),
    (min_le_right _ _).trans ((min_le_right _ _).trans (by linarith)),
    lt_of_le_of_lt (min_le_left _ _) (by norm_num)⟩

/-- The threshold tests at the original defect which produces the chosen working defect. -/
theorem cornerThresholds (d : Diagonal m e h r) :
    resetBound * h ≤ splitRadius ∧ cornerD * h ≤ peirceRadius ∧
    spinTest * grid h ≤ tau ∧ triangleTest * triangle h ≤ tau ∧
    columnTest * (columnFactor * grid h + t h) ≤ tau ∧ mergeTest * grid h ≤ tau ∧ t h ≤ tau := by
  have he : workingDefect (h / workFactor) = h := by unfold workingDefect workFactor; ring
  have htt := thresholdTests (ε := h / workFactor) (div_nonneg d.nonneg (by norm_num [workFactor]))
    ((div_le_iff₀ (by norm_num [workFactor] : 0 < workFactor)).2
      (by simpa [workingDefect, mul_comm] using d.small))
  dsimp only at htt
  rw [he] at htt
  obtain ⟨_, hr, _, _, hD, _, _, hm, hs, ht, hroot, hc, _⟩ := htt
  exact ⟨hr, hD, hs.le, ht.le, hc.le, hm.le, hroot.le⟩

include d in
/-- All input errors used by block recognition and assembly fit the reset radius. -/
theorem cornerInputBounds :
    spinTest * grid h ≤ tau ∧ triangleTest * triangle h ≤ tau ∧
    columnTest * (columnFactor * grid h + t h) ≤ tau ∧ mergeTest * grid h ≤ tau ∧ t h ≤ tau :=
  (cornerThresholds d).2.2

include d in
/-- Common error scales are nonnegative for a working diagonal. -/
theorem cornerScalesNonneg : 0 ≤ t h ∧ 0 ≤ grid h ∧ 0 ≤ triangle h := by
  have hh := d.nonneg
  have hR : 0 ≤ resetBound := (by norm_num : (0 : ℝ) ≤ 1).trans (le_max_left _ _)
  dsimp only [triangle, tensorError, edgeError, grid, t, polarFactor, tensorFactor, edgeFactor,
    gridFactor, cornerD, cornerFactor, modFactor]
  exact ⟨by positivity, by positivity, by positivity⟩

end AlmostIdempotent.N2
