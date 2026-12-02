/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Links.Polarization
import Mathlib.Tactic.Module

/-!
# Localization of an edge square at its two endpoints

## Implementation notes

The even Jordan coefficient compares the action of one endpoint with its corner
projection on the square. The odd coefficient at the sum of the endpoints localizes
the square on their union.
-/

@[expose] public section

namespace AlmostIdempotent.N2.Links

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

/-- On a square of an approximate half eigenvector, the corner projection agrees with
the ambient multiplier up to the grid error. -/
theorem squareComponent (i : Fin r) (x : A) (hx : ‖x‖ = 1)
    (half : ‖m (d.p {i}) x - (1 / 2 : ℝ) • x‖ ≤ grid h) :
    ‖m (d.p {i}) (m x x) - d.Q {i} (m x x)‖ ≤ 80 * grid h := by
  let p := d.p {i}
  let y := m x x
  let C := commutator m
  have hc : C x x = 0 := sub_self _
  have he : C x (m p x - (1 / 2 : ℝ) • x) = C x (m p x) := by simp [hc]
  have hcx := commBound d x (m p x - (1 / 2 : ℝ) • x)
  change ‖C x (m p x - (1 / 2 : ℝ) • x)‖ ≤ _ at hcx
  rw [he, hx] at hcx
  have hcy : ‖C p y‖ ≤ 26 * grid h := by
    have H := norm_sub_le (C p y + (2 : ℝ) • C x (m p x)) ((2 : ℝ) • C x (m p x))
    rw [add_sub_cancel_right, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)] at H
    linarith [(polarBounds d {i} x hx).2, (gridBounds d).1]
  have hp : ‖p‖ ≤ 1.25 := by linarith [d.p_norm_le {i}, d.distortion_le]
  have hy : ‖y‖ ≤ 1.1 := by simpa [y, hx] using mulBound d x x
  have hb := ((C p y).le_opNorm p).trans (mul_le_mul hcy hp (norm_nonneg _)
    (mul_nonneg (by norm_num) (d.nonneg.trans (gridBounds d).1)))
  have hid : m p (m p y) - m p y = C p y p + m y (m p p - p) := by
    change _ = (m p (m y p) - m y (m p p)) + _
    rw [map_sub, d.algebra.comm y p]
    abel
  have hres : ‖m y (m p p - p)‖ ≤ 1.21 * grid h := by
    refine (mulBound d ..).trans ?_
    calc
      _ ≤ 1.1 * 1.1 * grid h := by
        gcongr
        exact (d.residual_le {i}).trans (gridBounds d).2.1
      _ = _ := by ring
  have hpol : ‖m p (m p y) - m p y‖ ≤ 35 * grid h := by
    rw [hid]
    linarith [norm_add_le (C p y p) (m y (m p p - p)), d.nonneg.trans (gridBounds d).1]
  have hg := (cornerProjection d {i}).2.2.2 y
  have hs : projectionComparison * t h * ‖y‖ ≤ grid h := by
    have ht : 0 ≤ t h := by
      have hh := d.nonneg.trans (gridBounds d).1
      unfold grid gridFactor at hh
      linarith
    unfold projectionComparison grid gridFactor
    nlinarith [mul_le_mul_of_nonneg_left hy ht]
  have hg' := hg.trans hs
  rw [two_smul] at hg'
  change ‖d.Q {i} y - (m p (m p y) + m p (m p y) - m p y)‖ ≤ _ at hg'
  have H := norm_sub_le_norm_sub_add_norm_sub (m p y)
    (m p (m p y) + m p (m p y) - m p y) (d.Q {i} y)
  have heq : m p y - (m p (m p y) + m p (m p y) - m p y) =
      (-2 : ℝ) • (m p (m p y) - m p y) := by module
  rw [heq, norm_smul, Real.norm_eq_abs,
    norm_sub_rev (m p (m p y) + m p (m p y) - m p y) (d.Q {i} y)] at H
  norm_num at H
  linarith [d.nonneg.trans (gridBounds d).1]

/-- At the union of the endpoints the multiplier acts by one on the square. -/
theorem pairSquareAction (i j : Fin r) (hij : i ≠ j) (x : A) (hx : ‖x‖ = 1)
    (hi : ‖m (d.p {i}) x - (1 / 2 : ℝ) • x‖ ≤ grid h)
    (hj : ‖m (d.p {j}) x - (1 / 2 : ℝ) • x‖ ≤ grid h) :
    ‖m (d.p {i, j}) (m x x) - m x x‖ ≤ 45 * grid h := by
  let p := d.p {i, j}
  have hid : m p x - x = (m (d.p {i}) x - (1 / 2 : ℝ) • x) +
      (m (d.p {j}) x - (1 / 2 : ℝ) • x) := by
    simp only [p, pairSum d hij, map_add, LinearMap.add_apply]
    module
  have he : ‖m p x - x‖ ≤ 2 * grid h := by
    rw [hid]
    exact (norm_add_le ..).trans (by linarith)
  have hC := endpointComm d {i, j} x hx 1 (Or.inr rfl)
  rw [one_smul] at hC
  have HC := (commutator m p x).le_opNorm x
  rw [hx, mul_one] at HC
  have Herr := mulBound d x (m p x - x)
  rw [hx] at Herr
  have hsplit : m p (m x x) - m x x = commutator m p x x + m x (m p x - x) := by
    change _ = (m p (m x x) - m x (m p x)) + _
    rw [map_sub]
    abel
  change ‖m p (m x x) - m x x‖ ≤ _
  rw [hsplit]
  linarith [norm_add_le (commutator m p x x) (m x (m p x - x)), d.nonneg.trans (gridBounds d).1]

/-- Scalar singleton corners give the two coefficients of a square; each is bounded
using the norm of the corresponding multiplier on the square. -/
theorem squareDecomposition (hm : d.Maximal) {i j : Fin r} (hij : i ≠ j) (x : A) (hx : ‖x‖ = 1)
    (hi : ‖m (d.p {i}) x - (1 / 2 : ℝ) • x‖ ≤ grid h)
    (hj : ‖m (d.p {j}) x - (1 / 2 : ℝ) • x‖ ≤ grid h) :
    ∃ a b : ℝ, |a| ≤ 4 ∧ |b| ≤ 4 ∧
      ‖m x x - (a • d.p {i} + b • d.p {j})‖ ≤ 205 * grid h := by
  let y := m x x
  have hy : ‖y‖ ≤ 1.1 := by simpa [y, hx] using mulBound d x x
  have single (k : Fin r) (hk : ‖m (d.p {k}) x - (1 / 2 : ℝ) • x‖ ≤ grid h) :
      ∃ a : ℝ, |a| ≤ 4 ∧ ‖m (d.p {k}) y - a • d.p {k}‖ ≤ 80 * grid h := by
    have H : d.Q {k} y ∈ d.B {k} := ⟨y, rfl⟩
    rw [scalarSingleton d hm k, Submodule.mem_span_singleton] at H
    obtain ⟨a, ha⟩ := H
    have hcomp := squareComponent d k x hx hk
    change ‖m (d.p {k}) y - d.Q {k} y‖ ≤ _ at hcomp
    rw [← ha] at hcomp
    refine ⟨a, ?_, hcomp⟩
    have H := norm_sub_norm_le (a • d.p {k}) (m (d.p {k}) y)
    rw [norm_smul, Real.norm_eq_abs, norm_sub_rev] at H
    have hp : ‖d.p {k}‖ ≤ 1.25 := by linarith [d.p_norm_le {k}, d.distortion_le]
    have Hp : 0.75 ≤ ‖d.p {k}‖ := by linarith [partialNormLower d {k} (by simp), d.distortion_le]
    have Hmul : ‖m (d.p {k}) y‖ ≤ 1.1 * 1.25 * 1.1 := (mulBound d ..).trans (by gcongr)
    linarith [mul_le_mul_of_nonneg_left Hp (abs_nonneg a), (gridBounds d).2.2]
  obtain ⟨a, ha, hp⟩ := single i hi
  obtain ⟨b, hb, hq⟩ := single j hj
  refine ⟨a, b, ha, hb, ?_⟩
  have H := pairSquareAction d i j hij x hx hi hj
  have hid : y - (a • d.p {i} + b • d.p {j}) = -(m (d.p {i, j}) y - y) +
      ((m (d.p {i}) y - a • d.p {i}) + (m (d.p {j}) y - b • d.p {j})) := by
    simp only [pairSum d hij, map_add, LinearMap.add_apply]
    abel
  change ‖y - _‖ ≤ _
  rw [hid]
  refine (norm_add_le ..).trans ?_
  rw [norm_neg]
  linarith [norm_add_le (m (d.p {i}) y - a • d.p {i}) (m (d.p {j}) y - b • d.p {j})]

end AlmostIdempotent.N2.Links
