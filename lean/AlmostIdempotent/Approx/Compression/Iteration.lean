/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
public import Mathlib.Topology.MetricSpace.Contracting
public import Mathlib.Tactic.Module

/-!
# An idempotent near an approximate unit

## Implementation notes

The iteration takes place on a closed ball, which is complete for the inherited norm.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {B : Type*} [NormedAddCommGroup B] [NormedSpace ℝ B] [CompleteSpace B]

/-- A commutative product whose multiplier at the center is close to identity has an
idempotent in the indicated ball, provided the quadratic iteration contracts there. -/
theorem exists_idempotent_in_ball (n : Product B) (b : B) (α ρ : ℝ) (hρ : 0 ≤ ρ)
    (hsmall : 2 * α + 4 * ρ ≤ 1 / 2) (hmove : α * ‖b‖ ≤ ρ / 2)
    (hc : ∀ x y, n x y = n y x) (hb : ∀ x, ‖n b x - x‖ ≤ α * ‖x‖)
    (hn : ∀ x y, ‖n x y‖ ≤ 2 * ‖x‖ * ‖y‖) :
    ∃ u, n u u = u ∧ ‖u - b‖ ≤ ρ := by
  let G (x : B) := (2 : ℝ) • x - n x x
  let S := Metric.closedBall b ρ
  have hbS : b ∈ S := Metric.mem_closedBall_self hρ
  have hdisp : ‖G b - b‖ ≤ ρ / 2 := by
    have he : G b - b = -(n b b - b) := by dsimp [G]; module
    rw [he, norm_neg]
    exact (hb b).trans hmove
  have hL (x : B) (hx : x ∈ S) (y : B) (hy : y ∈ S) :
      ‖G x - G y‖ ≤ 1 / 2 * ‖x - y‖ := by
    have he : G x - G y = -(2 : ℝ) • (n b (x - y) - (x - y)) -
        n ((x - b) + (y - b)) (x - y) := by
      simp only [G, map_sub, LinearMap.sub_apply, map_add, LinearMap.add_apply, hc y x]
      module
    have hx' : ‖x - b‖ ≤ ρ := by simpa [S, dist_eq_norm] using hx
    have hy' : ‖y - b‖ ≤ ρ := by simpa [S, dist_eq_norm] using hy
    rw [he]
    calc
      _ ≤ 2 * (α * ‖x - y‖) + 2 * (ρ + ρ) * ‖x - y‖ := by
        grw [norm_sub_le, norm_smul, norm_neg, Real.norm_ofNat, hb, hn, norm_add_le, hx', hy']
      _ ≤ _ := by nlinarith [mul_le_mul_of_nonneg_right hsmall (norm_nonneg (x - y))]
  have hmaps : Set.MapsTo G S S := by
    intro x hx
    have hx' : ‖x - b‖ ≤ ρ := by simpa [S, dist_eq_norm] using hx
    have h := dist_triangle (G x) (G b) b
    simp only [dist_eq_norm] at h
    change dist (G x) b ≤ ρ
    rw [dist_eq_norm]
    linarith [hL x hx b hbS]
  have hctr : ContractingWith (1 / 2 : NNReal) (hmaps.restrict G S S) := by
    refine ⟨by norm_num, LipschitzWith.of_dist_le_mul fun x y ↦ ?_⟩
    change dist (G x) (G y) ≤ ((1 / 2 : NNReal) : ℝ) * dist (x : B) (y : B)
    simpa [dist_eq_norm] using hL x x.property y y.property
  obtain ⟨u, hu, hfix, _⟩ := hctr.exists_fixedPoint' Metric.isClosed_closedBall.isComplete
    hmaps hbS (edist_ne_top _ _)
  have he : (2 : ℝ) • u - n u u = u := hfix
  refine ⟨u, ?_, ?_⟩
  · rw [two_smul] at he
    calc
      _ = u + u - (u + u - n u u) := by abel
      _ = u := by rw [he]; abel
  · simpa [S, dist_eq_norm] using hu

end AlmostIdempotent.N2
