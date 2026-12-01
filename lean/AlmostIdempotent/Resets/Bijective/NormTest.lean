/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.DirectSum.ModelLaws
import Mathlib.Analysis.Normed.Module.RCLike.Real

/-!
# Norm distortion from the square test for a bijective reset

## Implementation notes

Apply the lower target square inequality at a maximizer of the norm on the
source sphere. At a minimizer use the upper target product bound instead.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- A unital bijection with small target product error recovers the dictionary norm bounds. -/
theorem resetNormTest {ε b : ℝ} {m : Product A} {e : A} (ha : IsNormApproxJB ε m e)
    (s : ModelSpec) (W : JBModel s ≃ₗ[ℝ] A) (hu : W 1 = e)
    (hl : ∀ x, 0.99 * ‖x‖ ≤ ‖W x‖) (hh : ∀ x, ‖W x‖ ≤ 1.01 * ‖x‖)
    (hb : b ≤ 2048 * sumK * ε)
    (hprod : ∀ x y, ‖m (W x) (W y) - W (x * y)‖ ≤ b * ‖x‖ * ‖y‖) :
    IsApproxIncl (resetConstB * ε) (· * ·) 1 (fun x y ↦ m x y) e W.toLinearMap := by
  have hε := (abs_nonneg _).trans ha.norm_unit
  have hk : 2048 * sumK * ε ≤ resetConstB * ε := by
    gcongr; norm_num [resetConstB, sumK]
  have hp (x y) := (hprod x y).trans
    (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right (hb.trans hk)
      (norm_nonneg x)) (norm_nonneg y))
  rcases subsingleton_or_nontrivial (JBModel s) with hs | hs
  · exact ⟨hu, fun x ↦ by simp [Subsingleton.elim x 0], fun x ↦ by simp [Subsingleton.elim x 0], hp⟩
  let _ := ha.finiteDimensional
  let _ := W.symm.finiteDimensional
  let _ := FiniteDimensional.proper_real (JBModel s)
  let S := Metric.sphere (0 : JBModel s) 1
  have hne : S.Nonempty := NormedSpace.sphere_nonempty.mpr zero_le_one
  have hcompact : IsCompact S := isCompact_sphere _ _
  have hc : Continuous (fun x ↦ ‖W x‖) := W.toLinearMap.continuous_of_finiteDimensional.norm
  obtain ⟨z, hz, hmin⟩ := hcompact.exists_isMinOn hne hc.continuousOn
  obtain ⟨v, hv, hmax⟩ := hcompact.exists_isMaxOn hne hc.continuousOn
  have hz' : ‖z‖ = 1 := by simpa [S, Metric.mem_sphere] using hz
  have hv' : ‖v‖ = 1 := by simpa [S, Metric.mem_sphere] using hv
  have hzz : z * z ∈ S := by simp [S, (modelJBNorm s).norm_sq, hz']
  have hvv : v * v ∈ S := by simp [S, (modelJBNorm s).norm_sq, hv']
  have h₁ := ha.norm_sq_ge (W v)
  have h₂ := ha.norm_mul_le (W z) (W z)
  have h₃ := hprod v v
  have h₄ := hprod z z
  rw [hv', mul_one, mul_one] at h₃
  rw [hz', mul_one, mul_one, norm_sub_rev] at h₄
  have h₅ := norm_le_norm_add_norm_sub' (m (W v) (W v)) (W (v * v))
  have h₆ := norm_le_norm_add_norm_sub' (W (z * z)) (m (W z) (W z))
  have hvlo := hl v
  have hzlo := hl z
  have hvhi := hh v
  have hzhi := hh z
  rw [hv', mul_one] at hvlo hvhi
  rw [hz', mul_one] at hzlo hzhi
  have hcst : ε * 1.1 + b ≤ 0.99 * (resetConstB * ε) := by
    norm_num [resetConstB, sumK] at hb ⊢
    linarith
  have hc₀ : 0 ≤ resetConstB * ε := mul_nonneg (by norm_num [resetConstB]) hε
  have hsquare (u : ℝ) (hu₀ : 0 ≤ u) (hu : u ≤ 1.01) : ε * u ^ 2 ≤ ε * 1.1 :=
    mul_le_mul_of_nonneg_left (by nlinarith only [pow_le_pow_left₀ hu₀ hu 2]) hε
  have hupper : ‖W v‖ ≤ 1 + resetConstB * ε := by
    have H : (1 - ε) * ‖W v‖ ^ 2 ≤ ‖W v‖ + b :=
      h₁.trans (h₅.trans (add_le_add (hmax hvv) h₃))
    apply (mul_le_mul_iff_left₀ (by linarith only [hvlo] : 0 < ‖W v‖)).mp
    nlinarith only [H, hsquare _ (norm_nonneg _) hvhi, hcst, mul_le_mul_of_nonneg_right hvlo hc₀]
  have hlower : 1 - resetConstB * ε ≤ ‖W z‖ := by
    have H : ‖W z‖ ≤ (1 + ε) * ‖W z‖ * ‖W z‖ + b :=
      (hmin hzz).trans (h₆.trans (add_le_add h₂ h₄))
    apply (mul_le_mul_iff_left₀ (by linarith only [hzlo] : 0 < ‖W z‖)).mp
    nlinarith only [H, hsquare _ (norm_nonneg _) hzhi, hcst, mul_le_mul_of_nonneg_right hzlo hc₀]
  have bounds (x : JBModel s) : (1 - resetConstB * ε) * ‖x‖ ≤ ‖W x‖ ∧
      ‖W x‖ ≤ (1 + resetConstB * ε) * ‖x‖ := by
    by_cases hx : x = 0
    · simp [hx]
    let y := ‖x‖⁻¹ • x
    have hy : y ∈ S := by simpa [S, Metric.mem_sphere, y] using (norm_smul_inv_norm (𝕜 := ℝ) hx)
    have hxy : ‖x‖ • y = x := by simp [y, smul_smul, norm_ne_zero_iff.mpr hx]
    have hn : ‖x‖ * ‖W y‖ = ‖W x‖ := by
      calc
        _ = ‖W (‖x‖ • y)‖ := by simp [norm_smul]
        _ = _ := by rw [hxy]
    rw [← hn, mul_comm ‖x‖]
    exact ⟨mul_le_mul_of_nonneg_right (hlower.trans (hmin hy)) (norm_nonneg _),
      mul_le_mul_of_nonneg_right ((hmax hy).trans hupper) (norm_nonneg _)⟩
  exact ⟨hu, fun x ↦ (bounds x).1, fun x ↦ (bounds x).2, hp⟩

end AlmostIdempotent.N2
