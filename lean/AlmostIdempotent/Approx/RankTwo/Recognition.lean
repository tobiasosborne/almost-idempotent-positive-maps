/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.RankTwo.Form
public import AlmostIdempotent.Jordan.Models.SpinFactor
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.Tactic.Module

/-!
# Recognition in Euclidean coordinates

## Implementation notes

We normalize the vector argument in the Euclidean source. The lower norm test uses the
positive scalar case, since negating both coordinates preserves the source and target norms.
-/

@[expose] public section

namespace AlmostIdempotent.N2.RankTwo

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
variable {m : Product A} {e p : A} {ε δ : ℝ} {n : ℕ}

local notation "E" => EuclideanSpace ℝ (Fin n)

/-- Consequences of the form estimates in Euclidean coordinates. -/
theorem euclidean_bounds (H : PeirceInput m e p ε δ) (T : E →ₗ[ℝ] A)
    (hlen : ∀ x, |‖x‖ ^ 2 - ‖T x‖ ^ 2| ≤ spinFormBound * (ε + δ) * ‖T x‖ ^ 2)
    (hsq : ∀ x, ‖m (T x) (T x) - ‖x‖ ^ 2 • e‖ ≤ spinSquareBound * (ε + δ) * ‖T x‖ ^ 2)
    (x : E) :
    ‖T x‖ ≤ (1 + 10000 * (ε + δ)) * ‖x‖ ∧
      ‖m (T x) (T x) - ‖x‖ ^ 2 • e‖ ≤ 7000 * (ε + δ) * ‖x‖ ^ 2 := by
  let h := ε + δ
  obtain ⟨hε, hδ, ht⟩ := defects H
  have hh : 0 ≤ h := add_nonneg hε hδ
  have aux (y : E) : ‖T y‖ ^ 2 ≤ 1.1 * ‖y‖ ^ 2 := by
    have H₀ := (abs_le.mp (hlen y)).1
    change -(10000 * h * _) ≤ _ at H₀
    change h ≤ _ at ht
    linarith [mul_le_mul_of_nonneg_right ht (sq_nonneg ‖T y‖), sq_nonneg ‖T y‖]
  constructor
  · have unit (y : E) (hy : ‖y‖ = 1) : ‖T y‖ ≤ 1 + 10000 * h := by
      have hb := aux y
      have hf := (abs_le.mp (hlen y)).1
      rw [hy] at hb hf
      change -(10000 * h * _) ≤ _ at hf
      nlinarith [mul_le_mul_of_nonneg_left hb hh, sq_nonneg (‖T y‖ - 1)]
    by_cases hz : x = 0
    · simp [hz]
    have hunit := unit _ (NormedSpace.norm_normalize hz)
    have heq : T x = ‖x‖ • T (NormedSpace.normalize x) := by
      rw [← map_smul, NormedSpace.norm_smul_normalize]
    rw [heq, norm_smul, norm_norm, mul_comm]
    exact mul_le_mul_of_nonneg_right hunit (norm_nonneg x)
  · have hs := hsq x
    change ‖_‖ ≤ 6200 * h * ‖T x‖ ^ 2 at hs
    linarith [mul_le_mul_of_nonneg_left (aux x) hh, mul_nonneg hh (sq_nonneg ‖x‖)]

/-- Norm comparison on the spin coordinates from the scalar-coordinate test and the square
approximation on the vector part. -/
theorem spin_norm (H : PeirceInput m e p ε δ) (T : E →ₗ[ℝ] A)
    (hscalar : ∀ (a : ℝ) (x : E), |a| ≤ 6 * ‖a • e + T x‖)
    (hvec : ∀ x, ‖T x‖ ≤ (1 + 10000 * (ε + δ)) * ‖x‖ ∧
      ‖m (T x) (T x) - ‖x‖ ^ 2 • e‖ ≤ 7000 * (ε + δ) * ‖x‖ ^ 2)
    (a : ℝ) (x : E) :
    (1 - spinFactorBound * (ε + δ)) * (|a| + ‖x‖) ≤ ‖a • e + T x‖ ∧
      ‖a • e + T x‖ ≤ (1 + spinFactorBound * (ε + δ)) * (|a| + ‖x‖) := by
  let h := ε + δ
  obtain ⟨hε, hδ, ht⟩ := defects H
  have he := abs_le.mp H.algebra.norm_unit
  have hh : 0 ≤ h := add_nonneg hε hδ
  have heh : ε ≤ h := le_add_of_nonneg_right hδ
  have upper (b : ℝ) (y : E) :
      ‖b • e + T y‖ ≤ (1 + 10000 * h) * (|b| + ‖y‖) := by
    refine (norm_add_le ..).trans ?_
    rw [norm_smul, Real.norm_eq_abs]
    have he₁ : ‖e‖ ≤ 1 + 10000 * h := by linarith
    linarith [mul_le_mul_of_nonneg_left he₁ (abs_nonneg b), (hvec y).1]
  have lower (b : ℝ) (hb : 0 ≤ b) (y : E) :
      (1 - spinFactorBound * h) * (b + ‖y‖) ≤ ‖b • e + T y‖ := by
    by_cases hy : y = 0
    · simp only [hy, map_zero, norm_zero, add_zero, norm_smul, Real.norm_eq_abs, abs_of_nonneg hb]
      rw [mul_comm b]
      apply mul_le_mul_of_nonneg_right _ hb
      unfold spinFactorBound
      linarith
    let u := NormedSpace.normalize y
    let r := ‖y‖
    let X := b • e + T y
    let Y := e + T u
    have hu : ‖u‖ = 1 := NormedSpace.norm_normalize hy
    have hr : 0 ≤ r := norm_nonneg y
    have hy' : T y = r • T u := by rw [← map_smul, NormedSpace.norm_smul_normalize]
    have hY : 1 ≤ 6 * ‖Y‖ := by simpa [Y] using hscalar 1 u
    have herr : ‖m (T u) (T u) - e‖ ≤ 7000 * h := by simpa [hu] using (hvec u).2
    have hid : (b + r) • Y = m X Y - r • (m (T u) (T u) - e) := by
      simp only [X, Y, hy', map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply,
        H.unit _, H.algebra.comm (T u) e]
      module
    have htri := norm_sub_le (m X Y) (r • (m (T u) (T u) - e))
    rw [← hid, norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
      abs_of_nonneg (add_nonneg hb hr), abs_of_nonneg hr] at htri
    have htest : b + r ≤ (1 + ε) * ‖X‖ + 42000 * h * r := by
      apply le_of_mul_le_mul_right (a := ‖Y‖) _ (by linarith)
      have hrerr := mul_le_mul_of_nonneg_left herr hr
      have := mul_le_mul_of_nonneg_left hY (show 0 ≤ 7000 * h * r by positivity)
      linarith [H.algebra.norm_mul_le X Y]
    have hupp : ‖X‖ ≤ 2 * (b + r) := by
      refine (upper b y).trans ?_
      rw [abs_of_nonneg hb]
      gcongr; linarith
    have heX := mul_le_mul_of_nonneg_left hupp hε
    have hsc := mul_le_mul_of_nonneg_right heh (add_nonneg hb hr)
    change (1 - 130000 * h) * (b + r) ≤ ‖X‖
    linarith [mul_nonneg hh hb, mul_nonneg hh hr]
  constructor
  · rcases le_total 0 a with ha | ha
    · simpa [abs_of_nonneg ha] using lower a ha x
    · have hneg := lower (-a) (neg_nonneg.mpr ha) (-x)
      rw [norm_neg, map_neg, neg_smul, ← neg_add, norm_neg] at hneg
      rwa [abs_of_nonpos ha]
  · refine (upper a x).trans ?_
    gcongr
    norm_num [spinFactorBound]

/-- Polarization and rescaling of the diagonal Euclidean square error. -/
theorem vector_product (H : PeirceInput m e p ε δ) (T : E →ₗ[ℝ] A)
    (hs : ∀ x, ‖m (T x) (T x) - ‖x‖ ^ 2 • e‖ ≤ 7000 * (ε + δ) * ‖x‖ ^ 2)
    (x y : E) :
    ‖m (T x) (T y) - inner ℝ x y • e‖ ≤ spinFactorBound * (ε + δ) * ‖x‖ * ‖y‖ := by
  let h := ε + δ
  have hh : 0 ≤ h := add_nonneg (defects H).1 (defects H).2.1
  let B := fun x y : E ↦ m (T x) (T y) - inner ℝ x y • e
  have hB (z : E) : ‖B z z‖ ≤ 7000 * h * ‖z‖ ^ 2 := by
    simpa [B, real_inner_self_eq_norm_sq] using hs z
  have unit (u v : E) (hu : ‖u‖ = 1) (hv : ‖v‖ = 1) :
      ‖B u v‖ ≤ spinFactorBound * h := by
    have hid : (4 : ℝ) • B u v = B (u + v) (u + v) - B (u - v) (u - v) := by
      simp only [B, map_add, map_sub, LinearMap.add_apply, LinearMap.sub_apply,
        inner_add_left, inner_add_right, inner_sub_left, inner_sub_right,
        H.algebra.comm (T v) (T u), real_inner_comm v u]
      module
    have hp : ‖u + v‖ ^ 2 ≤ 2 ^ 2 := by gcongr; linarith [norm_add_le u v]
    have hn : ‖u - v‖ ^ 2 ≤ 2 ^ 2 := by gcongr; linarith [norm_sub_le u v]
    have ht := norm_sub_le (B (u + v) (u + v)) (B (u - v) (u - v))
    rw [← hid, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 4)] at ht
    unfold spinFactorBound
    linarith [hB (u + v), hB (u - v), mul_le_mul_of_nonneg_left hp hh,
      mul_le_mul_of_nonneg_left hn hh]
  by_cases hx : x = 0
  · simp [hx]
  by_cases hy : y = 0
  · simp [hy]
  let u := NormedSpace.normalize x
  let v := NormedSpace.normalize y
  have hid : B x y = (‖x‖ * ‖y‖) • B u v := by
    have eqn (a b : ℝ) : B (a • u) (b • v) = (a * b) • B u v := by
      simp only [B, map_smul, LinearMap.smul_apply, real_inner_smul_left, real_inner_smul_right]
      module
    simpa [u, v] using eqn ‖x‖ ‖y‖
  change ‖B x y‖ ≤ _
  rw [hid, norm_smul, Real.norm_of_nonneg (mul_nonneg (norm_nonneg _) (norm_nonneg _))]
  linarith [mul_le_mul_of_nonneg_left (unit u v (NormedSpace.norm_normalize hx)
    (NormedSpace.norm_normalize hy)) (mul_nonneg (norm_nonneg x) (norm_nonneg y))]

end AlmostIdempotent.N2.RankTwo
