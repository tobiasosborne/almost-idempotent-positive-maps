/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.Normed.Module.Basic
public import Mathlib.Algebra.BigOperators.Module

/-!
# Finite means in real modules

## Implementation notes

Using real scalar weights gives the same formula in a real normed space and
in its module of linear maps, so evaluation commutes with the mean.
-/

@[expose] public section

namespace Fintype

open scoped BigOperators

/-- The arithmetic mean with real scalar weights. -/
noncomputable def realMean {ι B : Type*} [Fintype ι] [AddCommGroup B] [Module ℝ B]
    (f : ι → B) : B :=
  (Fintype.card ι : ℝ)⁻¹ • ∑ i, f i

variable {ι A : Type*} [Fintype ι] [AddCommGroup A] [Module ℝ A]

/-- Arithmetic means preserve constants on nonempty index sets. -/
theorem realMean_const [Nonempty ι] (a : A) : realMean (fun _ : ι ↦ a) = a := by
  have hc : (Fintype.card ι : ℝ) ≠ 0 := by exact_mod_cast Fintype.card_ne_zero
  simp [realMean, ← Nat.cast_smul_eq_nsmul ℝ, smul_smul, hc]

/-- Difference of real means, used to center the orbit maps. -/
theorem realMean_sub (f g : ι → A) :
    realMean (fun i ↦ f i - g i) = realMean f - realMean g := by
  simp [realMean, Finset.sum_sub_distrib, smul_sub]

/-- Independent finite means can be exchanged. -/
theorem realMean_comm {κ : Type*} [Fintype κ] (f : ι → κ → A) :
    realMean (fun i ↦ realMean (f i)) = realMean (fun j ↦ realMean (fun i ↦ f i j)) := by
  simp only [realMean, ← Finset.smul_sum]
  rw [smul_comm, Finset.sum_comm]

/-- A real linear map commutes with the finite expectation. -/
theorem map_realMean {B : Type*} [AddCommGroup B] [Module ℝ B] (L : A →ₗ[ℝ] B) (x : ι → A) :
    L (realMean x) = realMean (fun i ↦ L (x i)) := by
  simp only [realMean, map_smul, map_sum]

/-- A pointwise ball is closed under arithmetic means. -/
theorem norm_realMean_le {E : Type*} [SeminormedAddCommGroup E] [NormedSpace ℝ E] [Nonempty ι]
    (f : ι → E) {c : ℝ} (hf : ∀ i, ‖f i‖ ≤ c) :
    ‖realMean f‖ ≤ c := by
  have hc : 0 < (Fintype.card ι : ℝ) := by exact_mod_cast Fintype.card_pos
  rw [realMean, norm_smul, Real.norm_of_nonneg (inv_nonneg.mpr hc.le)]
  calc
    _ ≤ (Fintype.card ι : ℝ)⁻¹ * ∑ _i : ι, c :=
      mul_le_mul_of_nonneg_left (norm_sum_le_of_le _ fun i _ ↦ hf i) (inv_nonneg.mpr hc.le)
    _ = _ := by simp [nsmul_eq_mul, hc.ne']

end Fintype
