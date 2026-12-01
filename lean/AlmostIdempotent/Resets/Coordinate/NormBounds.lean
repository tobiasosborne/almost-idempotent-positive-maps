/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
public import Mathlib.Analysis.CStarAlgebra.Basic
public import Mathlib.Analysis.Normed.Module.RCLike.Basic

/-!
# Norm recovery from the coordinate product test

## Implementation notes

Squaring preserves the coordinate unit sphere. Testing at the minimum and maximum
of the image norm on the sphere turns a rough norm bound into a sharp one.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
variable {m : Product A} {e : A} {r : ℕ} {ε g : ℝ}

/-- The product defect controls distortion as soon as both coarse norm bounds hold. -/
theorem coordinateNormTest (H : IsNormApproxJB ε m e) (w : Diag r →ₗ[ℝ] A) (hg : 0 ≤ g)
    (hrough : ∀ x, ‖x‖ = 1 → 1 / 2 ≤ ‖w x‖ ∧ ‖w x‖ ≤ 2)
    (hprod : ∀ x y, ‖m (w x) (w y) - w (x * y)‖ ≤ g * ‖x‖ * ‖y‖) (x : Diag r) :
    (1 - (2 * g + 2 * ε)) * ‖x‖ ≤ ‖w x‖ ∧ ‖w x‖ ≤ (1 + (2 * g + 2 * ε)) * ‖x‖ := by
  by_cases hx : x = 0
  · simp [hx]
  let z := ‖x‖⁻¹ • x
  have hz : ‖z‖ = 1 := norm_smul_inv_norm (𝕜 := ℝ) hx
  let S := Metric.sphere (0 : Diag r) 1
  have mem (y : Diag r) : y ∈ S ↔ ‖y‖ = 1 := by simp [S]
  have hne : S.Nonempty := ⟨z, (mem z).2 hz⟩
  have hs : IsCompact S := isCompact_sphere _ _
  have hc := w.continuous_of_finiteDimensional.norm.continuousOn (s := S)
  obtain ⟨lo, hlo, hmin⟩ := hs.exists_isMinOn hne hc
  obtain ⟨hi, hhi, hmax⟩ := hs.exists_isMaxOn hne hc
  have sqmem (y : Diag r) (hy : y ∈ S) : y * y ∈ S := by
    have hsa : IsSelfAdjoint y := IsSelfAdjoint.all _
    simp [mem, hsa.norm_mul_self, (mem _).mp hy]
  have bound (y : Diag r) (hy : y ∈ S) : ‖m (w y) (w y) - w (y * y)‖ ≤ g := by
    simpa [(mem _).mp hy] using hprod y y
  have hε := (abs_nonneg _).trans H.norm_unit
  have err (y : Diag r) (hy : y ∈ S) :
      ε * ‖w y‖ ^ 2 + g ≤ (2 * g + 2 * ε) * ‖w y‖ := by
    obtain ⟨hy₁, hy₂⟩ := hrough y ((mem _).mp hy)
    nlinarith [mul_le_mul_of_nonneg_left hy₁ hg,
      mul_le_mul_of_nonneg_left hy₂ (mul_nonneg hε (norm_nonneg (w y)))]
  have low : 1 - (2 * g + 2 * ε) ≤ ‖w lo‖ := by
    have h₁ : ‖w lo‖ ≤ ‖w (lo * lo)‖ := hmin (sqmem lo hlo)
    have h₂ := norm_le_norm_add_norm_sub' (w (lo * lo)) (m (w lo) (w lo))
    rw [norm_sub_rev] at h₂
    have hpos : 0 < ‖w lo‖ := lt_of_lt_of_le (by norm_num) (hrough lo ((mem _).mp hlo)).1
    apply le_of_mul_le_mul_right _ hpos
    nlinarith [H.norm_mul_le (w lo) (w lo), bound lo hlo, err lo hlo]
  have high : ‖w hi‖ ≤ 1 + (2 * g + 2 * ε) := by
    have h₁ : ‖w (hi * hi)‖ ≤ ‖w hi‖ := hmax (sqmem hi hhi)
    have h₂ := norm_le_norm_add_norm_sub' (m (w hi) (w hi)) (w (hi * hi))
    have hpos : 0 < ‖w hi‖ := lt_of_lt_of_le (by norm_num) (hrough hi ((mem _).mp hhi)).1
    apply le_of_mul_le_mul_right _ hpos
    nlinarith [H.norm_sq_ge (w hi), bound hi hhi, err hi hhi]
  have he : x = ‖x‖ • z := by simp [z, smul_smul, norm_ne_zero_iff.mpr hx]
  have hw : ‖w x‖ = ‖x‖ * ‖w z‖ := by
    conv_lhs => rw [he, map_smul, norm_smul, Real.norm_of_nonneg (norm_nonneg x)]
  rw [hw, mul_comm ‖x‖]
  exact ⟨mul_le_mul_of_nonneg_right (low.trans (hmin ((mem z).mpr hz))) (norm_nonneg _),
    mul_le_mul_of_nonneg_right ((hmax ((mem z).mpr hz)).trans high) (norm_nonneg _)⟩

end AlmostIdempotent.N2
