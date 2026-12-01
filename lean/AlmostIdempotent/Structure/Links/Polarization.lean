/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Links.Grid
import Mathlib.Tactic.Module

/-!
# Polarization of the Jordan commutator

## Implementation notes

We view the multiplier as a continuous linear operator. Bilinearity of its commutator
keeps the polarization identities independent of the order of operator composition.
-/

@[expose] public section

namespace AlmostIdempotent.N2.Links

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]

/-- Ambient multiplication viewed as an operator-valued linear map. -/
noncomputable def multiplier (m : Product A) : A →ₗ[ℝ] (A →L[ℝ] A) :=
  LinearMap.toContinuousLinearMap.toLinearMap.comp m

/-- Operator commutator of two ambient multipliers. -/
noncomputable def commutator (m : Product A) : A →ₗ[ℝ] A →ₗ[ℝ] (A →L[ℝ] A) :=
  let μ := LinearMap.mul ℝ (A →L[ℝ] A)
  (μ - μ.flip).compl₁₂ (multiplier m) (multiplier m)

variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

omit [FiniteDimensional ℝ A] in
include d in
/-- A convenient working norm bound for the ambient multiplication. -/
theorem mulBound (x y : A) : ‖m x y‖ ≤ 1.1 * ‖x‖ * ‖y‖ := by
  refine (d.algebra.norm_mul_le ..).trans ?_
  gcongr
  linarith [(gridBounds d).1, (gridBounds d).2.2]

include d in
/-- Two multipliers give a commutator of norm at most three times the product of the
vector norms. -/
theorem commBound (x y : A) : ‖commutator m x y‖ ≤ 3 * ‖x‖ * ‖y‖ := by
  have H (v : A) : ‖multiplier m v‖ ≤ 1.1 * ‖v‖ :=
    ContinuousLinearMap.opNorm_le_bound _ (by positivity) (mulBound d v)
  change ‖multiplier m x * multiplier m y - multiplier m y * multiplier m x‖ ≤ _
  refine (norm_sub_le ..).trans ?_
  have HH (a b : A) := (norm_mul_le (multiplier m a) (multiplier m b)).trans
    (mul_le_mul (H a) (H b) (norm_nonneg _) (by positivity))
  linarith [HH x y, HH y x, mul_nonneg (norm_nonneg x) (norm_nonneg y)]

include d in
/-- Diagonal value of the cubic polynomial, in operator norm. -/
theorem jordanBound (x : A) : ‖commutator m x (m x x)‖ ≤ h * ‖x‖ ^ 3 := by
  apply ContinuousLinearMap.opNorm_le_bound _ (mul_nonneg d.nonneg (by positivity))
  intro y
  change ‖m x (m (m x x) y) - m (m x x) (m x y)‖ ≤ _
  rw [d.algebra.comm x (m (m x x) y), d.algebra.comm x y]
  exact d.algebra.jordan x y

/-- Odd and even coefficients of the cubic at a partial sum in a unit direction. -/
theorem polarBounds (S : Finset (Fin r)) (x : A) (hx : ‖x‖ = 1) :
    let p := d.p S
    let C := commutator m
    ‖C x (m p p) + (2 : ℝ) • C p (m p x)‖ ≤ 20 * h ∧
      ‖C p (m x x) + (2 : ℝ) • C x (m p x)‖ ≤ 20 * h := by
  let p := d.p S
  let C := commutator m
  let J := fun a ↦ C a (m a a)
  have hc := d.algebra.comm x p
  have odd : C x (m p p) + (2 : ℝ) • C p (m p x) =
      (1 / 2 : ℝ) • (J (p + x) - J (p - x)) - J x := by
    simp only [J, map_add, map_sub, LinearMap.add_apply, LinearMap.sub_apply, hc]
    module
  have even : C p (m x x) + (2 : ℝ) • C x (m p x) =
      (1 / 2 : ℝ) • (J (p + x) + J (p - x)) - J p := by
    simp only [J, map_add, map_sub, LinearMap.add_apply, LinearMap.sub_apply, hc]
    module
  have hp : ‖p‖ ≤ 1.25 := by linarith [d.p_norm_le S, d.distortion_le]
  have bound (z : A) (t : ℝ) (hz : ‖z‖ ≤ t) : ‖J z‖ ≤ h * t ^ 3 :=
    (jordanBound d z).trans
      (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (norm_nonneg _) hz _) d.nonneg)
  have h₁ := bound (p + x) 2.25 (by linarith [norm_add_le p x])
  have h₂ := bound (p - x) 2.25 (by linarith [norm_sub_le p x])
  change ‖C x _ + _‖ ≤ _ ∧ ‖C p _ + _‖ ≤ _
  rw [odd, even]
  constructor
  · refine (norm_sub_le ..).trans ?_
    rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2)]
    linarith [norm_sub_le (J (p + x)) (J (p - x)), bound x 1 hx.le, d.nonneg]
  · refine (norm_sub_le ..).trans ?_
    rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2)]
    linarith [norm_add_le (J (p + x)) (J (p - x)), bound p 1.25 hp, d.nonneg]

/-- An approximate eigenvector at either endpoint gives a small commutator with
the partial-sum multiplier (effective (2)). -/
theorem endpointComm (S : Finset (Fin r)) (x : A) (hx : ‖x‖ = 1) (a : ℝ)
    (ha : a = 0 ∨ a = 1) :
    ‖commutator m (d.p S) x‖ ≤ 23 * grid h + 8 * ‖m (d.p S) x - a • x‖ := by
  let p := d.p S
  let C := commutator m
  have hs : C x p = -C p x := neg_sub .. |>.symm
  have id : (2 * a - 1) • C p x = (C x (m p p) + (2 : ℝ) • C p (m p x)) -
      C x (m p p - p) - (2 : ℝ) • C p (m p x - a • x) := by
    simp only [map_sub, map_smul, hs]
    module
  have hnorm : |2 * a - 1| = 1 := by rcases ha with rfl | rfl <;> norm_num
  have h₁ := (polarBounds d S x hx).1
  have h₂ : ‖C x (m p p - p)‖ ≤ 3 * grid h := by
    refine (commBound d ..).trans ?_
    rw [hx, mul_one]
    gcongr
    exact (d.residual_le S).trans (gridBounds d).2.1
  have hp : ‖p‖ ≤ 1.25 := by linarith [d.p_norm_le S, d.distortion_le]
  have h₃ : ‖C p (m p x - a • x)‖ ≤ 3 * 1.25 * ‖m p x - a • x‖ :=
    (commBound d ..).trans (by gcongr)
  have H := norm_sub_le (C x (m p p) + (2 : ℝ) • C p (m p x) - C x (m p p - p))
    ((2 : ℝ) • C p (m p x - a • x))
  rw [← id, norm_smul, Real.norm_eq_abs, hnorm, one_mul, norm_smul,
    Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)] at H
  linarith [norm_sub_le (C x (m p p) + (2 : ℝ) • C p (m p x)) (C x (m p p - p)),
    (gridBounds d).1, norm_nonneg (m p x - a • x)]

end AlmostIdempotent.N2.Links
