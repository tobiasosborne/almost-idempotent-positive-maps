/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Peirce
public import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.Module

/-!
# Estimates for the symmetry and its coordinates

## Implementation notes

We test scalar coefficients on a nonzero vector in each endpoint range. Localization gives
the required approximate eigenvector inequality directly, without choosing an eigenbasis.
-/

@[expose] public section

namespace AlmostIdempotent.N2.RankTwo

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
variable {m : Product A} {e p : A} {ε δ : ℝ}

/-- The approximate symmetry associated to a Peirce splitting. -/
noncomputable abbrev symm (e p : A) := (2 : ℝ) • p - e

/-- Both defects are nonnegative, and their sum is small. -/
theorem defects (H : PeirceInput m e p ε δ) :
    0 ≤ ε ∧ 0 ≤ δ ∧ ε + δ ≤ 1 / 10 ^ 14 :=
  ⟨(abs_nonneg _).trans H.algebra.norm_unit, (norm_nonneg _).trans H.residual,
    by simpa [peirceRadius, zpow_neg, one_div] using H.small⟩

/-- The multiplier of the symmetry is the affine rescaling of the Peirce multiplier. -/
theorem symm_apply (H : PeirceInput m e p ε δ) (x : A) :
    m (symm e p) x = (2 : ℝ) • m p x - x := by
  simp [symm, H.unit x]

/-- Squaring the symmetry multiplies the idempotence defect by four. -/
theorem symm_square (H : PeirceInput m e p ε δ) :
    ‖m (symm e p) (symm e p) - e‖ ≤ 4 * δ := by
  have heq : m (symm e p) (symm e p) - e = (4 : ℝ) • (m p p - p) := by
    rw [symm_apply H]
    simp only [symm, map_sub, map_smul, H.algebra.comm p e, H.unit p]
    module
  rw [heq, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 4)]
  linarith [H.residual]

/-- Uniform product and symmetry bounds at the Peirce radius. -/
theorem symm_bounds (H : PeirceInput m e p ε δ) :
    (∀ x y, ‖m x y‖ ≤ 1.01 * ‖x‖ * ‖y‖) ∧ ‖symm e p‖ ≤ 1.01 ∧
      ∀ x, ‖m (symm e p) x‖ ≤ 1.03 * ‖x‖ := by
  obtain ⟨hε, hδ, ht⟩ := defects H
  have hprod (x y : A) : ‖m x y‖ ≤ 1.01 * ‖x‖ * ‖y‖ := by
    refine (H.algebra.norm_mul_le x y).trans ?_
    gcongr; linarith
  have hunit := (abs_le.mp H.algebra.norm_unit).2
  have hs := H.algebra.norm_sq_ge (symm e p)
  have hsq := norm_le_insert' (m (symm e p) (symm e p)) e
  have hlo : (0.999 : ℝ) ≤ 1 - ε := by linarith
  have hb : ‖symm e p‖ ≤ 1.01 := by
    nlinarith [mul_nonneg (sub_nonneg.mpr hlo) (sq_nonneg ‖symm e p‖), symm_square H]
  refine ⟨hprod, hb, fun x ↦ (hprod _ _).trans ?_⟩
  gcongr
  linarith

/-- A localized vector in a spectral range is fixed by its spectral projection. -/
private theorem range_fixed {Q : Module.End ℝ A} (h : Q * Q = Q) (w : Q.range) :
    Q w = w := by
  obtain ⟨v, hv⟩ := w.property
  rw [← hv]
  exact LinearMap.congr_fun h v

variable [FiniteDimensional ℝ A]

/-- The symmetry multiplier is small on the middle range. -/
theorem middle_coarse (H : PeirceInput m e p ε δ)
    (w : (halfCluster (m p)).range) : ‖m (symm e p) w‖ ≤ 0.001 * ‖w‖ := by
  have hr := (peirceResolution H).2 (1 : Fin 3)
  have hfix := range_fixed (Q := halfCluster (m p)) (by simpa using hr.2.1 1) w
  have hloc := (hr.2.2 w).2
  have hi : (((1 : Fin 3).val : ℝ)) = 1 := by norm_num
  rw [hi] at hloc
  change ‖m p (halfCluster (m p) w) - ((1 : ℝ) / 2) • halfCluster (m p) w‖ ≤ _ at hloc
  rw [hfix] at hloc
  have heq : m (symm e p) w = (2 : ℝ) • (m p w - (1 / 2 : ℝ) • (w : A)) := by
    rw [symm_apply H]
    module
  rw [heq, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)]
  calc
    _ ≤ 2 * (clusterResidual * (ε + δ)) * ‖w‖ := by
      rw [mul_assoc]; exact mul_le_mul_of_nonneg_left hloc (by norm_num)
    _ ≤ _ := by
      gcongr
      unfold clusterResidual
      linarith [(defects H).2.2]

omit [FiniteDimensional ℝ A] in
/-- Test the multiplier of a diagonal element on one approximate eigenvector. -/
private theorem endpoint_test (H : PeirceInput m e p ε δ) (a b t : ℝ) {v : A}
    (hv : v ≠ 0) (ht : ‖m (symm e p) v - t • v‖ ≤ 0.001 * ‖v‖) :
    |a + b * t| ≤ 1.01 * ‖a • e + b • symm e p‖ + 0.001 * |b| := by
  apply le_of_mul_le_mul_right (a := ‖v‖) _ (norm_pos_iff.mpr hv)
  have eqn : (a + b * t) • v = m (a • e + b • symm e p) v -
      b • (m (symm e p) v - t • v) := by
    simp [H.unit v]
    module
  calc
    |a + b * t| * ‖v‖ = ‖(a + b * t) • v‖ := by rw [norm_smul, Real.norm_eq_abs]
    _ ≤ ‖m (a • e + b • symm e p) v‖ + ‖b • (m (symm e p) v - t • v)‖ :=
      eqn ▸ norm_sub_le _ _
    _ ≤ _ := by
      rw [norm_smul, Real.norm_eq_abs]
      nlinarith [(symm_bounds H).1 (a • e + b • symm e p) v,
        mul_nonneg (abs_nonneg b) (sub_nonneg.mpr ht)]

/-- Nonzero endpoints test both signs of a diagonal element. -/
theorem diagonal_bounds (H : PeirceInput m e p ε δ)
    (hz : Module.finrank ℝ (zeroCluster (m p)).range = 1)
    (ho : Module.finrank ℝ (oneCluster (m p)).range = 1) (a b : ℝ) :
    |a| + |b| ≤ 1.02 * ‖a • e + b • symm e p‖ := by
  let Q : Fin 3 → Module.End ℝ A :=
    ![zeroCluster (m p), halfCluster (m p), oneCluster (m p)]
  have test (i : Fin 3) (hd : Module.finrank ℝ (Q i).range = 1) :
      |a + b * ((i.val : ℝ) - 1)| ≤ 1.01 * ‖a • e + b • symm e p‖ + 0.001 * |b| := by
    obtain ⟨v, hv⟩ := (Module.finrank_pos_iff_exists_ne_zero (R := ℝ) (M := (Q i).range)).mp
      (by omega)
    have hr := (peirceResolution H).2 i
    have hfix := range_fixed (Q := Q i) (by simpa [Q] using hr.2.1 i) v
    have hloc := (hr.2.2 v).2
    change ‖m p (Q i v) - _ • Q i v‖ ≤ _ at hloc
    rw [hfix] at hloc
    apply endpoint_test H a b _ (v := (v : A)) (fun h ↦ hv (Subtype.ext h))
    have heq : m (symm e p) v - ((i.val : ℝ) - 1) • (v : A) =
        (2 : ℝ) • (m p v - ((i.val : ℝ) / 2) • (v : A)) := by
      rw [symm_apply H]
      module
    rw [heq, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)]
    calc
      _ ≤ (2 * (clusterResidual * (ε + δ))) * ‖(v : A)‖ := by
        rw [mul_assoc]; exact mul_le_mul_of_nonneg_left hloc (by norm_num)
      _ ≤ _ := by
        gcongr
        unfold clusterResidual
        linarith [(defects H).2.2]
  have h₀ := test 0 hz
  have h₁ := test 2 ho
  norm_num at h₀ h₁
  obtain ⟨_, _⟩ := abs_le.mp h₀
  obtain ⟨_, _⟩ := abs_le.mp h₁
  rcases le_total 0 a with ha | ha <;> rcases le_total 0 b with hb | hb <;>
    simp_all only [abs_of_nonneg, abs_of_nonpos] <;> linarith [norm_nonneg (a • e + b • symm e p)]

/-- Bounds for the coefficients of any proposed decomposition. -/
theorem synthesis_bounds (H : PeirceInput m e p ε δ)
    (hz : Module.finrank ℝ (zeroCluster (m p)).range = 1)
    (ho : Module.finrank ℝ (oneCluster (m p)).range = 1) (a b : ℝ)
    (w : (halfCluster (m p)).range) :
    let x := a • e + b • symm e p + (w : A)
    |a| + |b| ≤ 6 * ‖x‖ ∧ ‖w‖ ≤ 3 * ‖x‖ := by
  let s := symm e p
  let S := m s
  let k := S s - e
  let x := a • e + b • s + (w : A)
  change |a| + |b| ≤ 6 * ‖x‖ ∧ ‖w‖ ≤ 3 * ‖x‖
  have hSe : S e = s := (H.algebra.comm s e).trans (H.unit s)
  have hSs : S s = e + k := by dsimp [k]; abel
  have idw : (w : A) = (x - S (S x)) + S (S w) + (a • k + b • S k) := by
    simp only [x, map_add, map_smul, hSe, hSs, smul_add]
    abel
  have hS (z : A) : ‖S z‖ ≤ 1.03 * ‖z‖ := (symm_bounds H).2.2 z
  have h₁ : ‖x - S (S x)‖ ≤ 2.07 * ‖x‖ := by
    linarith [norm_sub_le x (S (S x)), hS (S x), hS x, norm_nonneg x]
  have h₂ : ‖S (S w)‖ ≤ 0.002 * ‖(w : A)‖ := by
    have hmid : ‖S w‖ ≤ 0.001 * ‖(w : A)‖ := middle_coarse H w
    linarith [hS (S w), norm_nonneg (w : A)]
  have hk : ‖k‖ ≤ 0.001 := by
    linarith [symm_square H, (defects H).2.2, (defects H).1]
  have h₃ : ‖a • k + b • S k‖ ≤ 0.002 * (|a| + |b|) := by
    calc
      _ ≤ ‖a • k‖ + ‖b • S k‖ := norm_add_le _ _
      _ ≤ |a| * 0.002 + |b| * 0.002 := by
        simp only [norm_smul, Real.norm_eq_abs]
        gcongr <;> linarith [hS k]
      _ = _ := by ring
  have hw : ‖(w : A)‖ ≤ 2.07 * ‖x‖ + 0.002 * ‖(w : A)‖ + 0.002 * (|a| + |b|) := by
    calc
      _ = _ := congrArg norm idw
      _ ≤ _ := norm_add₃_le.trans (add_le_add (add_le_add h₁ h₂) h₃)
  have hd := diagonal_bounds H hz ho a b
  have hx : a • e + b • s = x - (w : A) := by simp [x]
  change |a| + |b| ≤ 1.02 * ‖a • e + b • s‖ at hd
  rw [hx] at hd
  change _ ∧ ‖(w : A)‖ ≤ _
  constructor <;> linarith [norm_sub_le x (w : A), norm_nonneg x]

/-- The three projections together separate points, bounding the dimension by the sum of
the three spectral dimensions. -/
theorem finrank_le (T : Module.End ℝ A) :
    Module.finrank ℝ A ≤ Module.finrank ℝ (zeroCluster T).range +
      (Module.finrank ℝ (oneCluster T).range + Module.finrank ℝ (halfCluster T).range) := by
  let f := (zeroCluster T).rangeRestrict.prod
    ((oneCluster T).rangeRestrict.prod (halfCluster T).rangeRestrict)
  have hf : Function.Injective f := by
    apply (LinearMap.ker_eq_bot.mp ?_)
    rw [LinearMap.ker_eq_bot']
    intro x hx
    have hz : zeroCluster T x = 0 := congrArg (fun y ↦ (y.1 : A)) hx
    have ho : oneCluster T x = 0 := congrArg (fun y ↦ (y.2.1 : A)) hx
    have hh : halfCluster T x = 0 := congrArg (fun y ↦ (y.2.2 : A)) hx
    simpa [halfCluster, hz, ho] using hh
  simpa only [Module.finrank_prod] using f.finrank_le_finrank_of_injective hf

end AlmostIdempotent.N2.RankTwo
