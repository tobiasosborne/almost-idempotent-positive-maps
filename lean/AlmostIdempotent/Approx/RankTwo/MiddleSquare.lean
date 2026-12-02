/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.RankTwo.Polarization
import Mathlib.Tactic.Module

/-!
# Scalar approximation of a middle square

## Implementation notes

We apply the even polarization to bound the middle coordinate of the square and then use the
unpolarized Jordan defect to bound its symmetry coordinate.
-/

@[expose] public section

namespace AlmostIdempotent.N2.RankTwo

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e p : A} {ε δ : ℝ}

/-- The square of a unit middle vector lies within the scalar-square error of its scalar part. -/
theorem middle_square_unit (H : PeirceInput m e p ε δ)
    (hz : Module.finrank ℝ (zeroCluster (m p)).range = 1)
    (ho : Module.finrank ℝ (oneCluster (m p)).range = 1)
    (w z : (halfCluster (m p)).range) (hw : ‖w‖ = 1) (a b : ℝ)
    (hx : m w w = a • e + b • symm e p + (z : A)) :
    ‖m w w - a • e‖ ≤ 600 * (ε + δ) := by
  let s := symm e p
  let S := m s
  let k := S s - e
  let x := m (w : A) w
  let h := ε + δ
  have hw' : ‖(w : A)‖ = 1 := hw
  obtain ⟨hm, hs, hS⟩ := symm_bounds H
  have hSe : S e = s := (H.algebra.comm s e).trans (H.unit s)
  have hSs : S s = e + k := by dsimp [k]; abel
  have hk : ‖k‖ ≤ 4 * δ := symm_square H
  have hk' : ‖k‖ ≤ 4 * h := by linarith [(defects H).1]
  have hsk : ‖S k‖ ≤ 4.12 * h := by linarith [hS k]
  have hn : ‖x‖ ≤ 1.01 := by simpa [x, hw'] using hm (w : A) w
  have hδ := (defects H).2.1
  have ht : 0 ≤ h := add_nonneg (defects H).1 hδ
  have hsw : ‖S w‖ ≤ 17 * h := middle_unit H w hw
  have hC : ‖bracket m s w (S w)‖ ≤ 35.7 * h := by
    linarith [show ‖bracket m s w (S w)‖ ≤ 2.1 * ‖S w‖ by
      simpa [hw'] using bracket_bound H (w : A) (S w)]
  have heven := (coefficients H (w := (w : A)) hw).2
  have idC : x - S (S x) = (2 : ℝ) • bracket m s w (S w) -
      (bracket m s s x + (2 : ℝ) • bracket m s w (S w)) - m x k := by
    change x - S (S x) = _ - (S (S x) - m x (S s) + _) - _
    rw [hSs, map_add, H.algebra.comm x e, H.unit]
    abel
  have hmk : ‖m x k‖ ≤ 4.1 * h := by
    calc
      _ ≤ 1.01 * ‖x‖ * ‖k‖ := hm ..
      _ ≤ 1.01 * 1.01 * (4 * h) := by gcongr
      _ ≤ _ := by linarith
  have hxx : ‖x - S (S x)‖ ≤ 90 * h := by
    rw [idC]
    refine (norm_sub_le ..).trans ?_
    have hsub := norm_sub_le ((2 : ℝ) • bracket m s w (S w))
      (bracket m s s x + (2 : ℝ) • bracket m s w (S w))
    rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)] at hsub
    change ‖bracket m s s x + (2 : ℝ) • bracket m s w (S w)‖ ≤ 11 * ε at heven
    linarith [show ε ≤ h by dsimp [h]; linarith]
  have hab := (synthesis_bounds H hz ho a b z).1
  rw [← hx] at hab
  change |a| + |b| ≤ 6 * ‖x‖ at hab
  have hpert : ‖a • k + b • S k‖ ≤ 29 * h := by
    calc
      _ ≤ ‖a • k‖ + ‖b • S k‖ := norm_add_le _ _
      _ ≤ |a| * (4.12 * h) + |b| * (4.12 * h) := by
        simp only [norm_smul, Real.norm_eq_abs]
        gcongr; linarith
      _ = (|a| + |b|) * (4.12 * h) := by ring
      _ ≤ 7 * (4.12 * h) := by gcongr; linarith
      _ ≤ _ := by linarith
  have idz : (z : A) = (x - S (S x)) + S (S z) + (a • k + b • S k) := by
    change x = a • e + b • s + (z : A) at hx
    rw [hx]
    simp only [map_add, map_smul, hSe, hSs, smul_add]
    abel
  have hz' : ‖(z : A)‖ ≤ 145 * h := by
    have Htri := norm_add₃_le (a := x - S (S x)) (b := S (S z)) (c := a • k + b • S k)
    rw [← idz] at Htri
    have Hmid : ‖S z‖ ≤ 0.001 * ‖(z : A)‖ := middle_coarse H z
    linarith [show ‖S (S z)‖ ≤ 1.03 * ‖S z‖ from hS _, norm_nonneg (z : A)]
  have hbx : ‖bracket m s w x‖ ≤ 1.01 * ε := by
    have hh := bracket_square H (w : A)
    rw [hw'] at hh
    calc
      _ ≤ ε * 1 ^ 3 * ‖s‖ := hh
      _ ≤ _ := by nlinarith [mul_nonneg (defects H).1 (sub_nonneg.mpr hs)]
  have hbz : ‖bracket m s w z‖ ≤ 305 * h := by
    have hh := bracket_bound H (w : A) (z : A)
    rw [hw'] at hh
    linarith
  have he := H.algebra.comm (w : A) s
  have hid : b • (w : A) = bracket m s w x - bracket m s w z -
      b • (m (w : A) k - S (S w)) := by
    change x = a • e + b • s + (z : A) at hx
    dsimp only [bracket]
    change _ = (m (w : A) (S x) - m x (S w)) - _ - _
    rw [hx]
    simp only [map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply, hSe, hSs,
      H.unit _, H.algebra.comm (w : A) e, he, S]
    module
  have herr : ‖m (w : A) k - S (S w)‖ ≤ 0.01 := by
    have hh := hm (w : A) k
    rw [hw'] at hh
    have hsw' : ‖S w‖ ≤ 0.001 := by simpa only [hw, mul_one] using middle_coarse H w
    linarith [norm_sub_le (m (w : A) k) (S (S w)), hS (S w), (defects H).2.2, (defects H).1]
  have hb : |b| ≤ 400 * h := by
    have hh := norm_sub_le (bracket m s w x - bracket m s w z)
      (b • (m (w : A) k - S (S w)))
    rw [← hid, norm_smul, norm_smul, Real.norm_eq_abs, hw', mul_one] at hh
    linarith [norm_sub_le (bracket m s w x) (bracket m s w z),
      mul_le_mul_of_nonneg_left herr (abs_nonneg b), show ε ≤ h by dsimp [h]; linarith]
  have heq : m w w - a • e = b • s + (z : A) := by rw [hx]; abel
  rw [heq]
  calc
    _ ≤ ‖b • s‖ + ‖(z : A)‖ := norm_add_le _ _
    _ ≤ (400 * h) * 1.01 + 145 * h := by rw [norm_smul, Real.norm_eq_abs]; gcongr
    _ ≤ _ := by change _ ≤ 600 * h; linarith

end AlmostIdempotent.N2.RankTwo
