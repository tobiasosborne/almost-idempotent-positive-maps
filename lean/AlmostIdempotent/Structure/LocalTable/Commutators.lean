/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.ClassUnit
import Mathlib.Tactic.Module

/-!
# Multiplication at complementary approximate Peirce endpoints

The odd part of the Jordan commutator at `r + v` and `r - v` bounds its
linear polarization. At either endpoint the coefficient of the desired
commutator has absolute value one.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
variable {m : Product A} {e : A} {h s : ℝ}

/-- Commutator of left multiplication evaluated on a vector. -/
private def bracket (m : Product A) (a b x : A) := m a (m b x) - m b (m a x)

/-- Odd polarization of the cubic Jordan commutator at two elements. -/
private theorem bracket_polarization (ha : IsNormApproxJB h m e) (r v x : A) :
    (2 : ℝ) • (bracket m v (m r r) x + (2 : ℝ) • bracket m r (m r v) x) =
      bracket m (r + v) (m (r + v) (r + v)) x - bracket m (r - v) (m (r - v) (r - v)) x -
        (2 : ℝ) • bracket m v (m v v) x := by
  simp only [bracket, map_add, map_sub, LinearMap.add_apply, LinearMap.sub_apply, ha.comm v r]
  module

/-- Product bound with the coarse multiplier constant two. -/
private theorem two_mul_bound (ha : IsNormApproxJB h m e) (hh : h ≤ 1) (x y : A) :
    ‖m x y‖ ≤ 2 * ‖x‖ * ‖y‖ := (ha.norm_mul_le x y).trans (by gcongr; linarith)

/-- Uniform trilinear estimate for the commutator. -/
private theorem bracket_bound (ha : IsNormApproxJB h m e) (hh : h ≤ 1) (r v x : A) :
    ‖bracket m r v x‖ ≤ 8 * ‖r‖ * ‖v‖ * ‖x‖ := calc
  _ ≤ ‖m r (m v x)‖ + ‖m v (m r x)‖ := norm_sub_le ..
  _ ≤ (2 * ‖r‖) * (2 * ‖v‖ * ‖x‖) + (2 * ‖v‖) * (2 * ‖r‖ * ‖x‖) := by
    apply add_le_add
    · exact (two_mul_bound ha hh ..).trans (by gcongr; exact two_mul_bound ha hh ..)
    · exact (two_mul_bound ha hh ..).trans (by gcongr; exact two_mul_bound ha hh ..)
  _ = _ := by ring

/-- The Jordan defect evaluated on a vector is the cubic commutator bound. -/
private theorem bracket_jordan (ha : IsNormApproxJB h m e) (r x : A) :
    ‖bracket m r (m r r) x‖ ≤ h * ‖r‖ ^ 3 * ‖x‖ := by
  simpa only [bracket, ha.comm (m (m r r) x) r, ha.comm x r] using ha.jordan r x

/-- Commutator estimate when `v` is near the zero or one endpoint of `L_r`. -/
private theorem endpoint_commutator (ha : IsNormApproxJB h m e) (hh : h ≤ 1)
    (r v x : A) (hr : ‖r‖ ≤ 4) (hv : ‖v‖ ≤ 2) {D : ℝ}
    (hrr : ‖m r r - r‖ ≤ 4 * D) {a : ℝ} (hea : a = 0 ∨ a = 1)
    (hrv : ‖m r v - a • v‖ ≤ 2 * D) :
    ‖bracket m r v x‖ ≤ (224 * h + 192 * D) * ‖x‖ := by
  have hn := (abs_nonneg _).trans ha.norm_unit
  have cubic (w : A) {N : ℝ} (hw : ‖w‖ ≤ N) :
      ‖bracket m w (m w w) x‖ ≤ h * N ^ 3 * ‖x‖ := (bracket_jordan ha ..).trans (by gcongr)
  have hp := cubic (r + v) (N := 6) (by linarith [norm_add_le r v])
  have hm := cubic (r - v) (N := 6) (by linarith [norm_sub_le r v])
  have hd := cubic v hv
  have pol : ‖bracket m v (m r r) x + (2 : ℝ) • bracket m r (m r v) x‖ ≤
      224 * h * ‖x‖ := by
    have H := norm_sub_le (bracket m (r + v) (m (r + v) (r + v)) x -
      bracket m (r - v) (m (r - v) (r - v)) x) ((2 : ℝ) • bracket m v (m v v) x)
    rw [← bracket_polarization ha] at H
    simp only [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)] at H
    linarith only [H, norm_sub_le (bracket m (r + v) (m (r + v) (r + v)) x)
      (bracket m (r - v) (m (r - v) (r - v)) x), hp, hm, hd]
  have err₁ : ‖bracket m v (m r r - r) x‖ ≤ 64 * D * ‖x‖ := calc
    _ ≤ 8 * ‖v‖ * ‖m r r - r‖ * ‖x‖ := bracket_bound ha hh ..
    _ ≤ 8 * 2 * (4 * D) * ‖x‖ := by gcongr
    _ = _ := by ring
  have err₂ : ‖bracket m r (m r v - a • v) x‖ ≤ 64 * D * ‖x‖ := calc
    _ ≤ 8 * ‖r‖ * ‖m r v - a • v‖ * ‖x‖ := bracket_bound ha hh ..
    _ ≤ 8 * 4 * (2 * D) * ‖x‖ := by gcongr
    _ = _ := by ring
  have id : (2 * a - 1) • bracket m r v x =
      (bracket m v (m r r) x + (2 : ℝ) • bracket m r (m r v) x) -
        bracket m v (m r r - r) x - (2 : ℝ) • bracket m r (m r v - a • v) x := by
    simp only [bracket, map_sub, map_smul, LinearMap.sub_apply, LinearMap.smul_apply]
    module
  have upper := norm_sub_le
    ((bracket m v (m r r) x + (2 : ℝ) • bracket m r (m r v) x) - bracket m v (m r r - r) x)
    ((2 : ℝ) • bracket m r (m r v - a • v) x)
  rw [← id] at upper
  have hab : |2 * a - 1| = 1 := by rcases hea with rfl | rfl <;> norm_num
  simp only [norm_smul, Real.norm_eq_abs, hab, one_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
    at upper
  linarith only [upper, norm_sub_le (bracket m v (m r r) x + (2 : ℝ) • bracket m r (m r v) x)
    (bracket m v (m r r - r) x), pol, err₁, err₂]

/-- A nonincident element and the real link have small doubled product if they are
localized at opposite endpoints of multiplication by the sum of the incident diagonals. -/
theorem nonincident_product (ha : IsNormApproxJB h m e) (hh : h ≤ 1) (hs : h ≤ s)
    (r z t : A) (hr : ‖r‖ ≤ 4) (hz : ‖z‖ ≤ 2) (ht : ‖t‖ ≤ 2)
    (hrr : ‖m r r - r‖ ≤ 4 * (relatorBound * s)) (hrz : ‖m r z‖ ≤ 2 * (relatorBound * s))
    (hrt : ‖m r t - t‖ ≤ 2 * (relatorBound * s)) :
    ‖(2 : ℝ) • m z t‖ ≤ seedBound * s := by
  let D := relatorBound * s
  have hn := (abs_nonneg _).trans ha.norm_unit
  have hD : 0 ≤ D := mul_nonneg (by norm_num [relatorBound]) (hn.trans hs)
  have C : 0 ≤ 224 * h + 192 * D := by positivity
  have zt := (endpoint_commutator ha hh r z t hr hz hrr (.inl rfl)
    (by simpa using hrz)).trans (mul_le_mul_of_nonneg_left ht C)
  have tz := (endpoint_commutator ha hh r t z hr ht hrr (.inr rfl)
    (by simpa using hrt)).trans (mul_le_mul_of_nonneg_left hz C)
  have er₁ : ‖m z (m r t - t)‖ ≤ 8 * D := calc
    _ ≤ 2 * ‖z‖ * ‖m r t - t‖ := two_mul_bound ha hh ..
    _ ≤ 2 * 2 * (2 * D) := by gcongr
    _ = _ := by ring
  have er₂ : ‖m t (m r z)‖ ≤ 8 * D := calc
    _ ≤ 2 * ‖t‖ * ‖m r z‖ := two_mul_bound ha hh ..
    _ ≤ 2 * 2 * (2 * D) := by gcongr
    _ = _ := by ring
  have id : m z t = bracket m r t z - bracket m r z t + m t (m r z) - m z (m r t - t) := by
    simp only [bracket, ha.comm t z, map_sub]
    abel
  have bound := (norm_sub_le (bracket m r t z - bracket m r z t + m t (m r z))
    (m z (m r t - t)))
  have add := norm_add_le (bracket m r t z - bracket m r z t) (m t (m r z))
  have sub := norm_sub_le (bracket m r t z) (bracket m r z t)
  rw [← id] at bound
  rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)]
  dsimp [D, relatorBound, seedBound] at *
  linarith

end AlmostIdempotent.N2
