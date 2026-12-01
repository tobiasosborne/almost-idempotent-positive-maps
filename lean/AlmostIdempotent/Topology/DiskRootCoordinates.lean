/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Analysis.Complex.Polynomial.UnitDiskFactor
public import Mathlib.Analysis.Complex.Polynomial.Basic
public import Mathlib.Topology.Maps.Proper.Basic

/-!
# Compact coordinates for roots of bounded-degree polynomials

## Implementation notes

An exterior root is stored by its reciprocal. Zero in this chart contributes the
constant polynomial one, allowing a fixed number of coordinates across degree drops.
-/

@[expose] public section

namespace Polynomial.DiskRootCoordinates

open Polynomial

/-- Two closed charts for a linear factor, including the point at infinity. -/
noncomputable abbrev Chart := Metric.closedBall (0 : ℂ) 1 ⊕ Metric.closedBall (0 : ℂ) 1

/-- A representative of the homogeneous linear factor. -/
noncomputable def factor : Chart → ℂ[X] :=
  Sum.elim (fun a => X - C a.val) (fun b => 1 - C b.val * X)

/-- The root assigned to the interior chart. -/
noncomputable def inside : Chart → Multiset ℂ :=
  Sum.elim (fun a => {a.val}) (fun _ => 0)

/-- No chart representative is identically zero. -/
theorem factor_ne_zero (a : Chart) : factor a ≠ 0 := by
  cases a with
  | inl a => exact X_sub_C_ne_zero _
  | inr b =>
    intro h
    simpa [factor] using congrArg (eval 0) h

/-- Every nonzero polynomial admits compact root coordinates up to an overall scalar. -/
theorem exists_coordinates {n : ℕ} (p : ℂ[X]) (hp : p ≠ 0) (hn : p.natDegree ≤ n) :
    ∃ (a : Fin n → Chart) (c : ℂ), c ≠ 0 ∧ p = C c * ∏ i, factor (a i) := by
  classical
  induction n generalizing p with
  | zero =>
    have h := eq_C_of_natDegree_eq_zero (Nat.eq_zero_of_le_zero hn)
    exact ⟨Fin.elim0, p.coeff 0, fun hc => hp (by simpa [hc] using h), by simpa using h⟩
  | succ n ih =>
    by_cases h : p.natDegree ≤ n
    · obtain ⟨a, c, hc, he⟩ := ih p hp h
      exact ⟨Fin.cons (.inr ⟨0, by simp⟩) a, c, hc, by simpa [Fin.prod_univ_succ, factor] using he⟩
    obtain ⟨r, hr⟩ := IsAlgClosed.exists_root p (by
      rw [degree_eq_natDegree hp]
      exact_mod_cast (show p.natDegree ≠ 0 by omega))
    obtain ⟨q, hq⟩ := dvd_iff_isRoot.mpr hr
    have hq₀ : q ≠ 0 := fun h => hp (by simp [hq, h])
    have hd := natDegree_mul (X_sub_C_ne_zero r) hq₀
    rw [← hq, natDegree_X_sub_C] at hd
    obtain ⟨a, c, hc, he⟩ := ih q hq₀ (by omega)
    by_cases hr' : ‖r‖ ≤ 1
    · refine ⟨Fin.cons (.inl ⟨r, by simpa using hr'⟩) a, c, hc, ?_⟩
      simp [Fin.prod_univ_succ, factor, hq, he, mul_left_comm]
    · have hr₀ : r ≠ 0 := by rintro rfl; simp at hr'
      have hi : ‖r⁻¹‖ ≤ 1 := by rw [norm_inv]; exact inv_le_one_of_one_le₀ (le_of_not_ge hr')
      refine ⟨Fin.cons (.inr ⟨r⁻¹, by simpa using hi⟩) a, -r * c,
        mul_ne_zero (neg_ne_zero.mpr hr₀) hc, ?_⟩
      have hh : C (-r) * (1 - C r⁻¹ * X) = X - C r := by
        rw [mul_sub, mul_one, ← mul_assoc, ← C_mul]
        simp [hr₀] <;> ring
      rw [hq, he, Fin.prod_univ_succ, map_mul]
      simp only [Fin.cons_zero, Fin.cons_succ, factor, Sum.elim_inr]
      rw [← hh]
      ring

/-- Away from unit-circle zeros the chart determines exactly the interior roots. -/
theorem unitDiskRoots_factor (a : Chart) (h : ∀ z : ℂ, ‖z‖ = 1 → (factor a).eval z ≠ 0) :
    (factor a).unitDiskRoots = inside a := by
  classical
  cases a with
  | inl a =>
    have ha' : ‖a.val‖ ≤ 1 := by
      simpa only [Metric.mem_closedBall, dist_zero_right] using a.property
    have ha : ‖a.val‖ < 1 := lt_of_le_of_ne ha' fun he =>
      h a he (by simp [factor])
    simp [unitDiskRoots, factor, inside, ha, roots_X_sub_C, Multiset.filter_singleton]
  | inr a =>
    apply Multiset.eq_zero_of_forall_notMem
    intro z hz
    obtain ⟨hr, hz'⟩ := Multiset.mem_filter.mp hz
    have he := (mem_roots (factor_ne_zero (.inr a))).mp hr
    change (factor (.inr a)).eval z = 0 at he
    have hz₁ : a.val * z = 1 := by
      exact (sub_eq_zero.mp (by simpa only [factor, Sum.elim_inr, eval_sub, eval_one,
        eval_mul, eval_C, eval_X] using he : 1 - a.val * z = 0)).symm
    have ha : ‖a.val‖ ≤ 1 := by
      simpa only [Metric.mem_closedBall, dist_zero_right] using a.property
    have := calc ‖a.val * z‖ = ‖a.val‖ * ‖z‖ := norm_mul ..
                 _ ≤ 1 * ‖z‖ := mul_le_mul_of_nonneg_right ha (norm_nonneg _)
                 _ < 1 := by simpa using hz'
    simp [hz₁] at this

/-- Chart labels add with multiplicity for a product regular on the circle. -/
theorem roots_coordinates {n : ℕ} (a : Fin n → Chart) (c : ℂ) (hc : c ≠ 0)
    (hu : ∀ z : ℂ, ‖z‖ = 1 → (C c * ∏ i, factor (a i)).eval z ≠ 0) :
    (C c * ∏ i, factor (a i)).unitDiskRoots = ∑ i, inside (a i) := by
  classical
  have hf (i : Fin n) : (factor (a i)).unitDiskRoots = inside (a i) := by
    apply unitDiskRoots_factor
    intro z hz he
    apply hu z hz
    rw [eval_mul, eval_prod]
    exact mul_eq_zero_of_right _ (Finset.prod_eq_zero (Finset.mem_univ i) he)
  have hprod (s : Finset (Fin n)) :
      (∏ i ∈ s, factor (a i)).unitDiskRoots = ∑ i ∈ s, inside (a i) := by
    induction s using Finset.induction_on with
    | empty => simp [unitDiskRoots]
    | insert i s hi ih =>
      rw [Finset.prod_insert hi, Finset.sum_insert hi,
        unitDiskRoots_mul (factor_ne_zero _)
          (Finset.prod_ne_zero_iff.mpr fun _ _ => factor_ne_zero _), hf, ih]
  rw [unitDiskRoots_mul (C_ne_zero.mpr hc)
    (Finset.prod_ne_zero_iff.mpr fun _ _ => factor_ne_zero _), hprod]
  simp [unitDiskRoots]

end Polynomial.DiskRootCoordinates
