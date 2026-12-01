/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.DirectSum

/-!
# One step of B-reset (t2-reset-bijective 9)

The error is measured after transport to the source, including for approximate ambient units.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Product transported back by the current bijection (t2-reset-bijective 9). -/
noncomputable def transferred {J : Type*} [AddCommGroup J] [Module ℝ J]
    (m : Product A) (W : J ≃ₗ[ℝ] A) : Product J :=
  (m.compl₁₂ W.toLinearMap W.toLinearMap).compr₂ W.symm.toLinearMap

/-- Pointwise estimate for a transferred product (t2-reset-bijective 9). -/
def TransferBound (s : ModelSpec) (m : Product A) (w : JBModel s ≃ₗ[ℝ] A) (b : ℝ) :=
  ∀ x y, ‖transferred m w x y - x * y‖ ≤ b * ‖x‖ * ‖y‖

/-- Normalize the transported cochain, apply the linear estimate and change coordinates by
the inverse of identity plus the correction (t2-reset-bijective 9.1–2). -/
theorem bijectiveStep {ε b : ℝ} {m : Product A} {e : A} (ha : IsNormApproxJB ε m e)
    (s : ModelSpec) (W : JBModel s ≃ₗ[ℝ] A) (hu : W 1 = e)
    (hm : ∀ x, ‖W x‖ ≤ 2 * ‖x‖) (hi : ∀ x, ‖W.symm x‖ ≤ 2 * ‖x‖)
    (hb₀ : 0 ≤ b) (hb : b ≤ 1 / 4) (ht : 4 * sumK * b ≤ 1 / 2)
    (herr : TransferBound s m W b) :
    ∃ g : JBModel s ≃ₗ[ℝ] JBModel s, g 1 = 1 ∧ (∀ x, ‖g x - x‖ ≤ 4 * sumK * b * ‖x‖) ∧
      TransferBound s m (g.symm.trans W)
        (newtonLinear * sumK * ε + newtonQuadratic * sumK ^ 2 * b ^ 2) := by
  sorry

end AlmostIdempotent.N2
