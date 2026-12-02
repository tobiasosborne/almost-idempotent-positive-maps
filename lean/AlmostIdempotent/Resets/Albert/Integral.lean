/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.AlbertRotations.Flow
public import AlmostIdempotent.Resets.Averaging
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.Calculus.Deriv.Comp
import Mathlib.Analysis.Calculus.Deriv.Mul

/-!
# Integration of the infinitesimal cochain correction

## Implementation notes

The correction is the negative integral of the conjugates of the varied derivation.
Evaluating the coboundary at fixed inputs is continuous linear in that operator.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open NormedSpace MeasureTheory

/-- The derivative of the conjugated bilinear map, before conjugation. -/
noncomputable def orbitTangent (P : Albert →L[ℝ] Albert →L[ℝ] Albert) (E : Albert →L[ℝ] Albert)
    (x y : Albert) : Albert := E (P x y) - P (E x) y - P x (E y)

/-- Differentiate the two backwards-moving inputs and the forwards-moving output. -/
private theorem derivative_conjugate (P : Albert →L[ℝ] Albert →L[ℝ] Albert)
    (E : Albert →L[ℝ] Albert) (x y : Albert) (s : ℝ) :
    let A (t : ℝ) := exp (t • E)
    HasDerivAt (fun t ↦ A t (P (A (-t) x) (A (-t) y)))
      (A s (orbitTangent P E (A (-s) x) (A (-s) y))) s := by
  let A (t : ℝ) := exp (t • E)
  have dn (z : Albert) : HasDerivAt (fun t ↦ A (-t) z) (-E (A (-s) z)) s := by
    have d := (hasDerivAt_exp_smul_const' E (-s)).clm_apply (hasDerivAt_const (-s) z)
    simpa [A, Function.comp_def] using d.scomp s (hasDerivAt_id s).neg
  have dP := (P.hasFDerivAt.comp_hasDerivAt s (dn x)).clm_apply (dn y)
  have d := (hasDerivAt_exp_smul_const E s).clm_apply dP
  simpa [A, orbitTangent, Function.comp_def, sub_eq_add_neg, add_assoc] using d

/-- Evaluate a coboundary at a fixed pair as a continuous linear map on endomorphisms. -/
private noncomputable def evalCoboundary (x y : Albert) :
    (Albert →L[ℝ] Albert) →L[ℝ] Albert :=
  let ev (a : Albert) := ContinuousLinearMap.apply ℝ Albert a
  ev (x * y) - (albertProduct.flip y).comp (ev x) - (albertProduct x).comp (ev y)

/-- Integrate a cochain orbit whose tangent is a coboundary up to a bounded residual. -/
theorem albertIntegrate (P : Albert →L[ℝ] Albert →L[ℝ] Albert) (E V : Albert →L[ℝ] Albert)
    (hE : ∀ a b, E (a * b) = E a * b + a * E b) (he : V 1 = 0)
    {k d : ℝ} (hV : ∀ x, ‖V x‖ ≤ k * ‖x‖)
    (hd : ∀ a b, ‖orbitTangent P E a b + coboundary V.toLinearMap a b‖ ≤ d * ‖a‖ * ‖b‖)
    (t : ℝ) : ∃ T : Albert →ₗ[ℝ] Albert, T 1 = 0 ∧ (∀ x, ‖T x‖ ≤ k * |t| * ‖x‖) ∧
      ∀ x y, ‖P x y + coboundary T x y -
        exp (t • E) (P (exp (-t • E) x) (exp (-t • E) y))‖ ≤ d * |t| * ‖x‖ * ‖y‖ := by
  let A (s : ℝ) := exp (s • E)
  have cA : Continuous A :=
    continuous_iff_continuousAt.mpr fun _ ↦ (hasDerivAt_exp_smul_const E _).continuousAt
  have Am (s : ℝ) (x y : Albert) : A s (x * y) = A s x * A s y := albertFlow_mul E hE s x y
  have An (s : ℝ) (x : Albert) : ‖A s x‖ = ‖x‖ := albertAut_norm (albertFlowEquiv E s) (Am s) x
  have Ae (s : ℝ) : A s 1 = 1 := albertAut_one (albertFlowEquiv E s) (Am s)
  let W (s : ℝ) := A s * V * A (-s)
  have cW : Continuous W := (cA.mul continuous_const).mul (cA.comp continuous_neg)
  have iW := cW.intervalIntegrable (μ := volume) 0 t
  let U := ∫ s in 0..t, W s
  refine ⟨-U.toLinearMap, ?_, ?_, ?_⟩
  · change -(U 1) = 0
    simp [U, ContinuousLinearMap.intervalIntegral_apply iW, W, Ae, he]
  · intro x
    change ‖-(U x)‖ ≤ _
    rw [show ‖-(U x)‖ = ‖U x‖ from norm_neg (U x)]
    have hn (s : ℝ) : ‖W s x‖ ≤ k * ‖x‖ := by
      change ‖A s (V (A (-s) x))‖ ≤ _
      simpa only [An] using (hV (A (-s) x)).trans_eq (by rw [An])
    have h := intervalIntegral.norm_integral_le_of_norm_le_const (a := 0) (b := t)
      fun s _ ↦ hn s
    change ‖(∫ s in 0..t, W s) x‖ ≤ _
    rw [ContinuousLinearMap.intervalIntegral_apply iW]
    exact h.trans_eq (by rw [sub_zero]; ring)
  · intro x y
    let J (s : ℝ) := A s (orbitTangent P E (A (-s) x) (A (-s) y))
    let L := evalCoboundary x y
    have cJ : Continuous J := by unfold J orbitTangent; fun_prop
    have iJ := cJ.intervalIntegrable (μ := volume) 0 t
    have iL : IntervalIntegrable (fun s ↦ L (W s)) volume 0 t :=
      (L.continuous.comp cW).intervalIntegrable 0 t
    have calcJ : ∫ s in 0..t, J s =
        A t (P (A (-t) x) (A (-t) y)) - P x y := by
      simpa [J, A] using! intervalIntegral.integral_eq_sub_of_hasDerivAt
        (fun s _ ↦ derivative_conjugate P E x y s) iJ
    have point (s : ℝ) : ‖J s + L (W s)‖ ≤ d * ‖x‖ * ‖y‖ := by
      let a := A (-s) x
      let b := A (-s) y
      have ha : A s a = x := albertFlow_cancel E s x
      have hb : A s b = y := albertFlow_cancel E s y
      have hL : L (W s) = A s (coboundary V.toLinearMap a b) := by
        change A s (V (A (-s) (x * y))) - A s (V a) * y - x * A s (V b) = _
        simp only [coboundary, ContinuousLinearMap.coe_coe, map_sub, Am, ha, hb]
        rfl
      change ‖A s (orbitTangent P E a b) + L (W s)‖ ≤ _
      rw [hL, ← map_add, An]
      exact (hd a b).trans_eq (by dsimp only [a, b]; rw [An, An])
    have hint := intervalIntegral.norm_integral_le_of_norm_le_const (a := 0) (b := t)
      fun s _ ↦ point s
    rw [intervalIntegral.integral_add iJ iL, L.intervalIntegral_comp_comm iW, calcJ,
      sub_zero] at hint
    have eq : P x y + coboundary (-U.toLinearMap) x y - A t (P (A (-t) x) (A (-t) y)) =
        -(A t (P (A (-t) x) (A (-t) y)) - P x y + L U) := by
      change P x y + (-U (x * y) - (-U x) * y - x * (-U y)) - _ =
        -(_ - P x y + (U (x * y) - U x * y - x * U y))
      rw [neg_mul, mul_neg]; abel
    have hn (z : Albert) : ‖-z‖ = ‖z‖ := norm_neg z
    rw [eq, hn]
    exact hint.trans_eq (by ring)

end AlmostIdempotent.N2
