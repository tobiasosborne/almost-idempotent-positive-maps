/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.JBAlgebra
public import AlmostIdempotent.Resets.Averaging
public import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
public import Mathlib.Topology.Algebra.Module.FiniteDimensionBilinear

/-!
# Integrating the first variation along an orbit

## Implementation notes

All norms are pointwise. Averaging the correction endomorphism commutes with the
coboundary because each Jordan multiplier is a continuous linear map.
-/

@[expose] public section

noncomputable section

open MeasureTheory

namespace AlmostIdempotent.N2

/-- The pushforward action on bilinear cochains. -/
def orbitCochain {J : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J] (g : J ≃ₗ[ℝ] J)
    (B : Product J) : Product J :=
  ((B.comp g.symm.toLinearMap).compl₂ g.symm.toLinearMap).compr₂ g.toLinearMap

variable {J : Type*} [UnitalJBAlgebra J] [FiniteDimensional ℝ J]

/-- The data needed to integrate a corrected first variation between two cochains. -/
structure CochainPath (B C : Product J) (b D : ℝ) where
  /-- The orbit evaluated at a pair of inputs. -/
  orbit : ℝ → J → J → J
  /-- The transported first-order correction. -/
  lift : ℝ → Module.End ℝ J
  /-- The transported infinitesimal defect. -/
  remainder : ℝ → J → J → J
  /-- The initial orbit value. -/
  start : ∀ x y, orbit 0 x y = B x y
  /-- The terminal orbit value. -/
  finish : ∀ x y, orbit 1 x y = C x y
  /-- Pointwise continuity of the lift. -/
  cont_lift : ∀ x, Continuous (fun t ↦ lift t x)
  /-- The lift vanishes on the unit. -/
  lift_one : ∀ t, lift t 1 = 0
  /-- Uniform pointwise cost along the path. -/
  lift_bound : ∀ t x, ‖lift t x‖ ≤ b * ‖x‖
  /-- Pointwise continuity of the infinitesimal remainder. -/
  cont_remainder : ∀ x y, Continuous (fun t ↦ remainder t x y)
  /-- The pointwise defect bound. -/
  remainder_bound : ∀ t x y, ‖remainder t x y‖ ≤ D * ‖x‖ * ‖y‖
  /-- Differentiating the cochain action gives the corrected first variation. -/
  deriv : ∀ t x y, HasDerivAt (fun s ↦ orbit s x y)
    (remainder t x y - coboundary (lift t) x y) t

/-- An orbit path gives a single normalized correction with the same norm and defect
bounds as its infinitesimal data (t2-reset-bijective 4). -/
theorem CochainPath.correction {B C : Product J} {b D : ℝ} (p : CochainPath B C b D) :
    ∃ T : Module.End ℝ J, T 1 = 0 ∧ (∀ x, ‖T x‖ ≤ b * ‖x‖) ∧
      ∀ x y, ‖B x y + coboundary T x y - C x y‖ ≤ D * ‖x‖ * ‖y‖ := by
  let V : Module.End ℝ J :=
    { toFun := fun x ↦ ∫ t in (0 : ℝ)..1, p.lift t x
      map_add' := fun x y ↦ by
        simp only [map_add, intervalIntegral.integral_add ((p.cont_lift x).intervalIntegrable ..)
          ((p.cont_lift y).intervalIntegrable ..)]
      map_smul' := fun a x ↦ by
        simp only [map_smul, intervalIntegral.integral_smul, RingHom.id_apply] }
  have hV (x : J) : V x = ∫ t in (0 : ℝ)..1, p.lift t x := rfl
  let m := fun x : J ↦ LinearMap.toContinuousLinearMap (LinearMap.mul ℝ J x)
  have hm (x y : J) : m x y = x * y := rfl
  refine ⟨-V, by simp [hV, p.lift_one], fun x ↦ ?_, fun x y ↦ ?_⟩
  · simpa [hV] using intervalIntegral.norm_integral_le_of_norm_le_const
      (a := 0) (b := 1) (fun t _ ↦ p.lift_bound t x)
  · let f := fun t ↦ p.remainder t x y - coboundary (p.lift t) x y
    have h₁ : IntervalIntegrable (fun t ↦ m y (p.lift t x)) volume 0 1 :=
      ((m y).continuous.comp (p.cont_lift x)).intervalIntegrable ..
    have h₂ : IntervalIntegrable (fun t ↦ m x (p.lift t y)) volume 0 1 :=
      ((m x).continuous.comp (p.cont_lift y)).intervalIntegrable ..
    let l := fun t ↦ p.lift t (x * y) - m y (p.lift t x) - m x (p.lift t y)
    have hl : IntervalIntegrable l volume 0 1 :=
      (((p.cont_lift (x * y)).intervalIntegrable ..).sub h₁).sub h₂
    have hf (t) : f t = p.remainder t x y - l t := by simp only [f, l, coboundary, hm, mul_comm y]
    have hsub := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (a := 0) (b := 1) (fun t _ ↦ p.deriv t x y) (show IntervalIntegrable f volume 0 1 by
        simpa only [funext hf] using ((p.cont_remainder x y).intervalIntegrable ..).sub hl)
    have hL : (∫ t in (0 : ℝ)..1, l t) = coboundary V x y := by
      dsimp only [l]
      erw [intervalIntegral.integral_sub (((p.cont_lift (x * y)).intervalIntegrable ..).sub h₁) h₂,
        intervalIntegral.integral_sub ((p.cont_lift (x * y)).intervalIntegrable ..) h₁,
        (m y).intervalIntegral_comp_comm ((p.cont_lift _).intervalIntegrable ..),
        (m x).intervalIntegral_comp_comm ((p.cont_lift _).intervalIntegrable ..)]
      simp only [hm, coboundary, hV, mul_comm y]
    change (∫ t in (0 : ℝ)..1, f t) = _ at hsub
    rw [funext hf, intervalIntegral.integral_sub ((p.cont_remainder x y).intervalIntegrable ..) hl,
      hL, p.finish, p.start] at hsub
    have he : B x y + coboundary (-V) x y - C x y = -(∫ t in (0 : ℝ)..1, p.remainder t x y) := by
      have hneg : coboundary (-V) x y = -coboundary V x y := by
        simp only [coboundary, LinearMap.neg_apply, neg_mul, mul_neg]
        abel
      rw [hneg]
      calc
        _ = -(C x y - B x y) - coboundary V x y := by abel
        _ = _ := by rw [← hsub]; abel
    rw [he, norm_neg]
    simpa only [sub_zero, abs_one, mul_one] using intervalIntegral.norm_integral_le_of_norm_le_const
      (a := 0) (b := 1) (fun t _ ↦ p.remainder_bound t x y)

end AlmostIdempotent.N2
