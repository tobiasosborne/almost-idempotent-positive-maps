/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
import Mathlib.Analysis.Normed.Module.HahnBanach
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Linarith

/-!
# Normalizing a symmetric bilinear error at the unit

## Implementation notes

Centering both inputs by one norming functional gives a cochain which vanishes
at the designated unit. Its distance from the original is controlled solely
by the defect measured on the unit line.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {J : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J]

/-- Center both variables, at cost four in norm and three times the unit error in distance. -/
theorem centerCochain (B : Product J) (e : J) (he : ‖e‖ = 1) {b u : ℝ} (hb : 0 ≤ b)
    (hu : 0 ≤ u) (hs : ∀ x y, B x y = B y x)
    (hB : ∀ x y, ‖B x y‖ ≤ b * ‖x‖ * ‖y‖) (hunit : ∀ x, ‖B e x‖ ≤ u * ‖x‖) :
    ∃ C : Product J, (∀ x y, C x y = C y x) ∧ (∀ x, C e x = 0) ∧
      (∀ x y, ‖C x y‖ ≤ 4 * b * ‖x‖ * ‖y‖) ∧
      ∀ x y, ‖(B - C) x y‖ ≤ 3 * u * ‖x‖ * ‖y‖ := by
  obtain ⟨f, hf, hfe⟩ := exists_dual_vector ℝ e (by simp [he])
  have hf' (x : J) : ‖f x‖ ≤ ‖x‖ := by simpa [hf] using f.le_opNorm x
  let c : J →ₗ[ℝ] J := LinearMap.id - f.toLinearMap.smulRight e
  have hc (x : J) : c x = x - f x • e := rfl
  have hc' (x : J) : ‖c x‖ ≤ 2 * ‖x‖ := by
    rw [hc]
    apply (norm_sub_le _ _).trans
    rw [norm_smul, he, mul_one, two_mul]
    exact add_le_add le_rfl (hf' x)
  refine ⟨B.compl₁₂ c c, fun x y ↦ hs _ _, ?_, ?_, ?_⟩
  · intro x
    change B (c e) (c x) = 0
    simp [hc e, hfe, he]
  · intro x y
    calc
      _ ≤ b * ‖c x‖ * ‖c y‖ := hB _ _
      _ ≤ b * (2 * ‖x‖) * (2 * ‖y‖) := by gcongr <;> apply hc'
      _ = _ := by ring
  · intro x y
    change ‖B x y - B (c x) (c y)‖ ≤ _
    have hid : B x y - B (c x) (c y) = f x • B e y + f y • B e (c x) := by
      rw [hs e (c x)]
      simp only [hc, map_sub, LinearMap.sub_apply, map_smul, LinearMap.smul_apply]
      abel
    rw [hid]
    apply (norm_add_le _ _).trans
    simp only [norm_smul]
    calc
      _ ≤ ‖x‖ * (u * ‖y‖) + ‖y‖ * (u * (2 * ‖x‖)) :=
        add_le_add (mul_le_mul (hf' x) (hunit y) (norm_nonneg _) (norm_nonneg _))
          (mul_le_mul (hf' y) ((hunit _).trans (mul_le_mul_of_nonneg_left (hc' x) hu))
            (norm_nonneg _) (norm_nonneg _))
      _ = _ := by ring

end AlmostIdempotent.N2
