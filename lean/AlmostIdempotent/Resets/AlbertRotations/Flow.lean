/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.AlbertRotations.Orbit
public import Mathlib.Analysis.SpecialFunctions.Exponential
public import Mathlib.Analysis.Calculus.LocalExtr.Basic
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Comp
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Tactic.LinearCombination

/-!
# Stationarity along Albert inner derivations

## Implementation notes

Differentiate the product of two moving vectors after transport back by the inverse flow.
The Leibniz identity makes this transported product constant.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open NormedSpace

/-- The multiplier commutator is a derivation by the polarized Jordan identity. -/
theorem albertCommutator_leibniz (a b x y : Albert) :
    a * (b * (x * y)) - b * (a * (x * y)) =
    (a * (b * x) - b * (a * x)) * y + x * (a * (b * y) - b * (a * y)) := by
  have h := RealJordanAlgebra.linearized_apply a x y b
  have h' := RealJordanAlgebra.linearized_apply b x y a
  simp only [mul_sub, mul_comm] at h h' ⊢
  linear_combination (norm := abel) h - h'

/-- The flows at opposite times cancel. -/
theorem albertFlow_cancel (E : Albert →L[ℝ] Albert) (t : ℝ) (x : Albert) :
    exp (t • E) (exp (-t • E) x) = x := by
  let +nondep : NormedAlgebra ℚ (Albert →L[ℝ] Albert) := .restrictScalars ℚ ℝ _
  have h : exp (t • E) * exp (-t • E) = 1 := by
    rw [neg_smul, ← exp_add_of_commute (Commute.refl _).neg_right, add_neg_cancel, exp_zero]
  exact DFunLike.congr_fun h x

/-- The exponential of a bounded Albert derivation preserves multiplication. -/
theorem albertFlow_mul (E : Albert →L[ℝ] Albert)
    (hE : ∀ x y, E (x * y) = E x * y + x * E y) (t : ℝ) (x y : Albert) :
    exp (t • E) (x * y) = exp (t • E) x * exp (t • E) y := by
  let A (s : ℝ) := exp (s • E)
  let m := albertProduct
  have dA (s : ℝ) (z : Albert) : HasDerivAt (fun r ↦ A r z) (E (A s z)) s := by
    simpa [A] using (hasDerivAt_exp_smul_const' E s).clm_apply (hasDerivAt_const s z)
  have dneg (s : ℝ) : HasDerivAt (fun r ↦ A (-r)) (-(A (-s) * E)) s := by
    simpa [Function.comp_def, A] using
      (hasDerivAt_exp_smul_const E (-s)).scomp s (hasDerivAt_id s).neg
  let F (s : ℝ) := A (-s) (A s x * A s y)
  have dF (s : ℝ) : HasDerivAt F 0 s := by
    have dprod := (m.hasFDerivAt.comp_hasDerivAt s (dA s x)).clm_apply (dA s y)
    change HasDerivAt (fun r ↦ A r x * A r y)
      (E (A s x) * A s y + A s x * E (A s y)) s at dprod
    rw [← hE] at dprod
    simpa [F] using (dneg s).clm_apply dprod
  have h := is_const_of_deriv_eq_zero (fun s ↦ (dF s).differentiableAt)
    (fun s ↦ (dF s).deriv) t 0
  have hh : exp (-t • E) (exp (t • E) x * exp (t • E) y) = x * y := by
    simpa [F, A] using h
  rw [← hh, albertFlow_cancel]

/-- The linear equivalence of a single flow, with inverse at the opposite time. -/
noncomputable def albertFlowEquiv (E : Albert →L[ℝ] Albert) (t : ℝ) : Albert ≃ₗ[ℝ] Albert where
  toFun x := exp (t • E) x
  map_add' := (exp (t • E)).map_add
  map_smul' := (exp (t • E)).map_smul
  invFun x := exp (-t • E) x
  left_inv u := by simpa only [neg_neg] using albertFlow_cancel E (-t) u
  right_inv := albertFlow_cancel E t

/-- Differentiate the maximum inequality along an arbitrary derivation. -/
private theorem stationary_of_max (f : Albert →ₗ[ℝ] ℝ) (x : Albert) (g : Albert ≃ₗ[ℝ] Albert)
    (hg : ∀ a b, g (a * b) = g a * g b)
    (hmax : ∀ (h : Albert ≃ₗ[ℝ] Albert), (∀ a b, h (a * b) = h a * h b) → f (h x) ≤ f (g x))
    (E : Albert →L[ℝ] Albert) (hE : ∀ a b, E (a * b) = E a * b + a * E b) : f (E (g x)) = 0 := by
  let := albertFinite
  let F (t : ℝ) := f (exp (t • E) (g x))
  have hm : IsLocalMax F 0 := by
    apply Filter.Eventually.of_forall
    intro t
    have H (u v : Albert) : (g.trans (albertFlowEquiv E t)) (u * v) =
        (g.trans (albertFlowEquiv E t)) u * (g.trans (albertFlowEquiv E t)) v :=
      (congrArg (albertFlowEquiv E t) (hg u v)).trans (albertFlow_mul E hE t _ _)
    change f (exp (t • E) (g x)) ≤ f (exp ((0 : ℝ) • E) (g x))
    rw [zero_smul, exp_zero]
    exact hmax _ H
  have d := (hasDerivAt_exp_smul_const' E (0 : ℝ)).clm_apply (hasDerivAt_const 0 (g x))
  have df := (LinearMap.toContinuousLinearMap f).hasFDerivAt.comp_hasDerivAt 0 d
  apply hm.hasDerivAt_eq_zero
  simpa [F, Function.comp_def] using df

/-- At a maximizing orbit representative every inner-derivation direction is stationary. -/
theorem albertAut_stationary (f : Albert →ₗ[ℝ] ℝ) (x : Albert) :
    ∃ g : Albert ≃ₗ[ℝ] Albert, (∀ a b, g (a * b) = g a * g b) ∧
      ∀ a b : Albert, f (a * (b * g x) - b * (a * g x)) = 0 := by
  obtain ⟨g, hg, hmax⟩ := albertAut_max f x
  refine ⟨g, hg, fun a b ↦ ?_⟩
  let E : Albert →L[ℝ] Albert :=
    albertProduct a * albertProduct b - albertProduct b * albertProduct a
  have h (z : Albert) : E z = a * (b * z) - b * (a * z) := by
    change albertProduct a (albertProduct b z) - albertProduct b (albertProduct a z) = _
    simp only [albertProduct_apply]
  have hd (u v : Albert) : E (u * v) = E u * v + u * E v := by
    rw [h, h, h]
    exact albertCommutator_leibniz a b u v
  simpa only [h] using stationary_of_max f x g hg hmax E hd

end AlmostIdempotent.N2
