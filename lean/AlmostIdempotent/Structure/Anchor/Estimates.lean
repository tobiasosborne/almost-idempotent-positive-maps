/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.CornerBounds

/-!
# Ambient estimates for the anchor cut

For a diagonal atom in a larger support, the original coordinate inclusion directly estimates
the error of multiplication by the partial sum. The quadratic projection comparison then
controls its distance to the larger corner.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

/-- Bounds for the simultaneous error scales used in the cut. -/
structure AnchorBounds (h : ℝ) : Prop where
  /-- The rounded scale is small in absolute units. -/
  small : grid h ≤ 1 / 10000000
  /-- Every auxiliary error is nonnegative. -/
  nonneg : 0 ≤ grid h
  /-- The ambient defect is small. -/
  ambient : h ≤ 1 / 100
  /-- The old inclusion error is dominated by the grid scale. -/
  inclusion : t h ≤ grid h / 100
  /-- The diagonal inclusion error is dominated by the grid scale. -/
  diagonal : resetBound * h ≤ grid h / 100
  /-- The dictionary product discrepancy is dominated by the grid scale. -/
  corner : cornerD * h ≤ grid h / 100
  /-- Cost of the quadratic comparison. -/
  quadratic : projectionComparison * t h ≤ grid h / 100

include d in
/-- All estimates apply throughout the effective interval. -/
theorem anchorBounds : AnchorBounds h := by
  have hh := d.nonneg
  have hs := d.small
  have hreset := resetParameters.1
  -- The headline bound has the fixed exponent 1105.
  set_option exponentiation.threshold 1106 in
    constructor <;> norm_num [grid, gridFactor, t, cornerD, modFactor, cornerFactor,
      hreset, coordinateBound, projectionComparison, n2Threshold, workingDefect, workFactor] at *
    all_goals linarith

/-- Characteristic vector of a diagonal support. -/
private def ind (S : Finset (Fin r)) : Diag r := fun j ↦ if j ∈ S then 1 else 0

/-- A support indicator belongs to the unit ball. -/
private theorem norm_ind (S : Finset (Fin r)) : ‖ind S‖ ≤ 1 := by
  apply (pi_norm_le_iff_of_nonneg zero_le_one).2
  intro j
  by_cases hj : j ∈ S <;> simp [ind, hj]

/-- Every diagonal partial sum has norm at most two. -/
theorem partialSum_norm (S : Finset (Fin r)) : ‖d.p S‖ ≤ 2 := by
  have H := anchorBounds d
  have hs₀ := H.nonneg
  calc
    ‖d.p S‖ ≤ (1 + resetBound * h) * ‖ind S‖ := d.incl.norm_le _
    _ ≤ (1 + grid h / 100) * 1 := by
      gcongr
      · exact H.diagonal
      · exact norm_ind S
    _ ≤ 2 := by linarith [H.small]

/-- A diagonal atom stays bounded away from zero. -/
theorem atom_norm_ge (i : Fin r) : 1 - resetBound * h ≤ ‖d.p {i}‖ := by
  have hn : ‖ind {i}‖ = 1 := le_antisymm (norm_ind _) (by
    simpa [ind] using norm_le_pi_norm (ind {i}) i)
  change _ ≤ ‖d.map (ind {i})‖
  simpa only [hn, mul_one] using d.incl.norm_ge (ind {i})

/-- The diagonal map approximately preserves the product of a support and one of its atoms. -/
theorem partialSum_mul_atom (S : Finset (Fin r)) (i : Fin r) (hi : i ∈ S) :
    ‖m (d.p S) (d.p {i}) - d.p {i}‖ ≤ grid h / 100 := by
  have H := anchorBounds d
  have hs₀ := H.nonneg
  have he : ind S * ind {i} = ind {i} := by
    funext j
    by_cases hj : j = i
    · subst j
      simp [ind, hi]
    · simp [ind, hj]
  have hm := d.incl.map_mul (ind S) (ind {i})
  rw [he] at hm
  refine hm.trans ?_
  calc
    _ ≤ grid h / 100 * 1 * 1 := by
      gcongr
      · exact H.diagonal
      · exact norm_ind S
      · exact norm_ind {i}
    _ = _ := by ring

variable [FiniteDimensional ℝ A]

/-- A vector nearly fixed by the ambient partial-sum multiplier is near its corner projection. -/
theorem projection_sub (S : Finset (Fin r)) (x : A) :
    ‖d.Q S x - x‖ ≤ grid h / 100 * ‖x‖ + 7 * ‖m (d.p S) x - x‖ := by
  let T := m (d.p S)
  have H := anchorBounds d
  have hs₀ := H.nonneg
  have hT (y : A) : ‖T y‖ ≤ 3 * ‖y‖ := by
    refine (d.algebra.norm_mul_le _ _).trans ?_
    gcongr
    calc
      (1 + h) * ‖d.p S‖ ≤ (1 + (1 : ℝ) / 100) * 2 := by
        gcongr <;> first | exact H.ambient | exact partialSum_norm d S
      _ ≤ _ := by norm_num
  let g : Module.End ℝ A := 2 • T ^ 2 - T
  have hid : g x - x = (2 : ℝ) • T (T x - x) + (T x - x) := by
    simp [g, pow_two, two_smul, map_sub]
    abel
  calc
    _ ≤ ‖d.Q S x - g x‖ + ‖g x - x‖ := norm_sub_le_norm_sub_add_norm_sub ..
    _ ≤ _ := by
      have hp := (cornerProjection d S).2.2.2 x
      rw [hid]
      grw [hp, H.quadratic, norm_add_le, norm_smul, hT]
      norm_num [T]; linarith

end AlmostIdempotent.N2
