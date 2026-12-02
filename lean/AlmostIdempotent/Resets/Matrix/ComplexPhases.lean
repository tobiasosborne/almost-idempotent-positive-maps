/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.SpecialFunctions.Complex.Circle
public import Mathlib.Algebra.BigOperators.Fin
public import Mathlib.Analysis.CStarAlgebra.Basic
public import Mathlib.LinearAlgebra.UnitaryGroup

/-!
# Bounded partial sums for a logarithm of complex diagonal conjugation

## Implementation notes

After subtracting the mean angle the partial sums start and end at zero. Reducing
each partial sum modulo two pi preserves the exponential of its successive differences.
This avoids permuting the eigenbasis and gives nonnegative weights for the shift.
-/

@[expose] public section

open scoped Matrix
open Real Matrix

namespace AlmostIdempotent.N2

/-- After a common unit phase is removed, diagonal entries are the exponentials of
successive differences of a nonnegative path of height at most two pi. -/
theorem complexPhaseIncrements {n : ℕ} (hn : 0 < n) (d : Fin n → ℂ)
    (hd : diagonal d ∈ unitary _) :
    ∃ (c : unitary ℂ) (w : Fin (n + 1) → ℝ), w 0 = 0 ∧ w (Fin.last n) = 0 ∧
      (∀ j, 0 ≤ w j ∧ w j ≤ 2 * π) ∧ ∀ j,
      Complex.exp (((w j.succ - w j.castSucc : ℝ) : ℂ) * Complex.I) = c.val * d j := by
  let μ := (∑ j, (d j).arg) / n
  let θ := fun j ↦ (d j).arg - μ
  have hθ : ∑ j, θ j = 0 := by
    simp [θ, μ, Finset.sum_sub_distrib, field]
  let t := Fin.partialSum θ
  let w := fun j ↦ toIcoMod Real.two_pi_pos 0 (t j)
  have hlast : t (Fin.last n) = 0 := by
    change ((List.ofFn θ).take n).sum = 0
    rw [List.take_of_length_le (by simp), List.sum_ofFn, hθ]
  have hw (j) : Circle.exp (w j) = Circle.exp (t j) := by
    have hp := Circle.periodic_exp.zsmul (toIcoDiv Real.two_pi_pos 0 (t j)) (w j)
    rw [show w j + _ = t j from toIcoMod_add_toIcoDiv_zsmul Real.two_pi_pos 0 _] at hp
    exact hp.symm
  let u := Complex.exp ((-μ : ℂ) * Complex.I)
  have hu : u ∈ unitary ℂ := by
    have h : ‖u‖ = 1 := by
      simpa only [u, Circle.coe_exp, Complex.ofReal_neg] using (Circle.exp (-μ)).norm_coe
    change (starRingEnd ℂ u) * u = 1 ∧ u * (starRingEnd ℂ u) = 1
    simp [Complex.conj_mul', Complex.mul_conj', h]
  refine ⟨⟨u, hu⟩, w, by simp [w, t], by simp [w, hlast],
    fun j ↦ ⟨(toIcoMod_mem_Ico' Real.two_pi_pos (t j)).1,
      (toIcoMod_mem_Ico' Real.two_pi_pos (t j)).2.le⟩, fun j ↦ ?_⟩
  have hdiff : Circle.exp (w j.succ - w j.castSucc) = Circle.exp (θ j) := by
    rw [Circle.exp_sub, hw, hw, show t j.succ = _ from Fin.partialSum_succ θ j, Circle.exp_add]
    simp [t]
  have hnorm := CStarRing.norm_of_mem_unitary ((Pi.mem_unitary_iff.mp
    (diagonal_mem_unitary.mp hd)) j)
  have harg := Complex.norm_mul_exp_arg_mul_I (d j)
  simp only [hnorm, Complex.ofReal_one, one_mul] at harg
  change Complex.exp _ = Complex.exp _ * d j
  calc
    _ = Complex.exp ((θ j : ℂ) * Complex.I) :=
      congrArg (fun z : Circle ↦ (z : ℂ)) hdiff
    _ = _ := by
      rw [show (θ j : ℂ) = - (μ : ℂ) + ((d j).arg : ℂ) by
        simp [θ, sub_eq_add_neg, add_comm], add_mul, Complex.exp_add, harg]

end AlmostIdempotent.N2
