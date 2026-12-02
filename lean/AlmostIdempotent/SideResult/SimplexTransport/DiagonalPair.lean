/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.SimplexTransport.Product

/-!
# Square and product estimates for a near-inverse diagonal pair

## Implementation notes
Each readout coordinate is a state. Positivity on a centered square bounds its variance
from below. The operator variance inequality for the preparation map and the two inverse
estimates bound it from above. Polarization then controls the bilinear error.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

open scoped ComplexOrder

/-- A positive unital approximately inverse pair on a concrete Jordan subspace,
`s-simplex` ⟨1⟩4 ⟨2⟩1. -/
structure DiagonalPair {d : ℕ} (C : Submodule ℝ (Herm d)) (n : ℕ) (r : ℝ) where
  /-- Forward map from the diagonal algebra. -/
  v : (Fin n → ℝ) →ₗ[ℝ] C
  /-- Readout on the represented corner. -/
  f : C →ₗ[ℝ] (Fin n → ℝ)
  /-- The concrete Jordan algebra contains its identity. -/
  unit : 1 ∈ C
  /-- The forward map preserves the unit. -/
  v_unit : (v 1 : Herm d) = 1
  /-- The readout preserves the unit. -/
  f_unit : f ⟨1, unit⟩ = 1
  /-- Order preservation on nonnegative diagonal inputs. -/
  v_pos : ∀ a, 0 ≤ a → 0 ≤ (v a : Herm d)
  /-- Each coordinate functional is positive. -/
  f_pos : ∀ x : C, 0 ≤ (x : Herm d) → 0 ≤ f x
  /-- Corner inverse error. -/
  vf : ∀ x, ‖v (f x) - x‖ ≤ r * ‖x‖
  /-- Diagonal inverse error. -/
  fv : ∀ a, ‖f (v a) - a‖ ≤ r * ‖a‖

namespace DiagonalPair

variable {n d : ℕ} {C : Submodule ℝ (Herm d)} {r : ℝ} (p : DiagonalPair C n r)

/-- The readout is monotone for the order inherited from the operators. -/
theorem mono_f {x y : C} (h : x.val ≤ y.val) : p.f x ≤ p.f y := by
  have hp := p.f_pos (y - x) (sub_nonneg.mpr h)
  rwa [map_sub, sub_nonneg] at hp

/-- Order bounds by scalar multiples of the identity give contractivity of the readout. -/
theorem norm_f (x : C) : ‖p.f x‖ ≤ ‖x‖ := by
  let e : C := ⟨1, p.unit⟩
  have hi : x.val ≤ (‖x‖ • e).val := x.val.2.le_algebraMap_norm_self
  have lo : x.val ≥ (-(‖x‖ • e)).val := x.val.2.neg_algebraMap_norm_le_self
  have h₁ := p.mono_f hi
  have h₂ := p.mono_f lo
  rw [map_smul, show p.f e = 1 from p.f_unit] at h₁
  rw [map_neg, map_smul, show p.f e = 1 from p.f_unit] at h₂
  apply (pi_norm_le_iff_of_nonneg (norm_nonneg _)).mpr
  intro i
  simpa [Real.norm_eq_abs, abs_le] using And.intro (h₂ i) (h₁ i)

/-- The preparation map sends the diagonal order interval to the operator order interval. -/
theorem norm_v (a : Fin n → ℝ) : ‖p.v a‖ ≤ ‖a‖ := by
  have mono {b c : Fin n → ℝ} (h : b ≤ c) : (p.v b).val ≤ (p.v c).val := by
    have := p.v_pos (c - b) (sub_nonneg.mpr h)
    rwa [map_sub, Submodule.coe_sub, sub_nonneg] at this
  have hb (i : Fin n) : -‖a‖ ≤ a i ∧ a i ≤ ‖a‖ :=
    abs_le.mp (norm_le_pi_norm a i)
  have hlo := mono (b := -(‖a‖ • 1)) (c := a) (fun i ↦ by simpa using (hb i).1)
  have hhi := mono (b := a) (c := ‖a‖ • 1) (fun i ↦ by simpa using (hb i).2)
  simp only [map_neg, map_smul, Submodule.coe_neg, Submodule.coe_smul, p.v_unit] at hlo hhi
  have h := IsSelfAdjoint.norm_le_max_of_le_of_le (show _ ≤ ((p.v a).val : Mat d) from hlo)
    (show ((p.v a).val : Mat d) ≤ _ from hhi) (p.v a).val.2
  change ‖((p.v a).val : Mat d)‖ ≤ _
  change ‖((p.v a).val : Mat d)‖ ≤ max ‖ - (‖a‖ • (1 : Mat d))‖ ‖‖a‖ • (1 : Mat d)‖ at h
  simp only [norm_neg, max_self, norm_smul, norm_norm] at h
  have hunit : ‖(1 : Mat d)‖ ≤ 1 := ContinuousLinearMap.norm_id_le
  exact h.trans ((mul_le_mul_of_nonneg_left hunit (norm_nonneg a)).trans_eq (mul_one _))

variable (hm : ∀ x ∈ C, ∀ y ∈ C, jordanMul x y ∈ C)

/-- Positivity of the square centered at the value of the coordinate state gives Jensen's
inequality for that state. -/
theorem f_square (x : C) (i : Fin n) : p.f x i * p.f x i ≤ p.f (prod hm x x) i := by
  let t := p.f x i
  let e : C := ⟨1, p.unit⟩
  have hex : prod hm (x - t • e) (x - t • e) =
      prod hm x x - (2 * t) • x + (t * t) • e := by
    apply Subtype.ext
    apply Subtype.ext
    rw [coe_prod_self]
    change (x.val.val - t • 1) * (x.val.val - t • 1) =
      ((prod hm x x).val : Mat d) - (2 * t) • x.val.val + (t * t) • 1
    rw [coe_prod_self]
    simp only [sub_mul, mul_sub, Algebra.mul_smul_comm, Algebra.smul_mul_assoc,
      one_mul, mul_one]
    module
  have hp : (0 : Mat d) ≤ ((prod hm (x - t • e) (x - t • e)).val : Mat d) := by
    rw [coe_prod_self]
    exact (x - t • e).val.2.mul_self_nonneg
  have hh := p.f_pos _ hp i
  rw [hex, map_add, map_sub, map_smul, map_smul, show p.f e = 1 from p.f_unit] at hh
  change 0 ≤ p.f (prod hm x x) i - (2 * t) * t + (t * t) * 1 at hh
  change t * t ≤ _
  linarith

/-- Apply the operator variance inequality to the images of the coordinate effects. -/
theorem v_square (a : Fin n → ℝ) : (prod hm (p.v a) (p.v a)).val ≤ (p.v (a * a)).val := by
  let e (i : Fin n) : Fin n → ℝ := Pi.single i 1
  have expand (b : Fin n → ℝ) : ∑ i, b i • e i = b := by
    ext j
    simp [e, Finset.sum_apply, Pi.single_apply, apply_ite]
  let q (i : Fin n) : Mat d := (p.v (e i)).val
  have moment (b : Fin n → ℝ) : ∑ i, b i • q i = ((p.v b).val : Mat d) := by
    have H := congrArg (fun x : C ↦ (x.val : Mat d)) (congrArg p.v (expand b))
    simpa [q, map_sum] using H
  have hpos (i) : 0 ≤ q i := p.v_pos _ (fun j ↦ by simp [e, Pi.single_apply, apply_ite])
  have hmass : ∑ i, q i = 1 := by
    calc
      ∑ i, q i = ∑ i, (1 : ℝ) • q i := by simp only [one_smul]
      _ = ((p.v (1 : Fin n → ℝ)).val : Mat d) := moment 1
      _ = 1 := congrArg (fun x : Herm d ↦ x.val) p.v_unit
  change (↑(prod hm (p.v a) (p.v a)).val : Mat d) ≤ _
  rw [coe_prod_self]
  exact ((p.v a).val.2.mul_self_le_sum_sq_smul a q hpos hmass (moment a)).trans_eq
    (by simpa only [Pi.mul_apply, sq] using moment (a * a))

end DiagonalPair

end AlmostIdempotent.SideResult
