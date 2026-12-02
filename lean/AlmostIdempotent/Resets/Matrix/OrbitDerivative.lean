/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Matrix.Generator
public import AlmostIdempotent.Resets.Matrix.OrbitIntegration
public import Mathlib.Topology.Algebra.Module.FiniteDimensionBilinear
public import Mathlib.Analysis.Calculus.Deriv.Mul
public import Mathlib.Analysis.SpecialFunctions.Exponential

/-!
# Differentiating the exponential action on a Jordan cochain

## Implementation notes

The two inverse factors contribute the negative input terms in the derivative. The
positive output term is the generator applied to the cochain's value.
-/

@[expose] public section

noncomputable section

open NormedSpace

namespace AlmostIdempotent.N2

variable {J : Type*} [UnitalJBAlgebra J] [FiniteDimensional ℝ J]

/-- The exponential of the endomorphism generator, with real time. -/
def generatorFlow (E : Module.End ℝ J) (t : ℝ) : J →L[ℝ] J :=
  exp (t • LinearMap.toContinuousLinearMap E)

/-- The corrected derivative transports along a one-parameter group of isometric Jordan
automorphisms. Together with integration this gives the orbit comparison in step 4. -/
theorem cochainPathOfFlow (B : Product J) (E V : Module.End ℝ J) (g : J ≃ₗ[ℝ] J) {b D : ℝ}
    (h1 : V 1 = 0) (hn : ∀ x, ‖V x‖ ≤ b * ‖x‖)
    (hr : ∀ x y, ‖cochainDerivative E B x y + coboundary V x y‖ ≤ D * ‖x‖ * ‖y‖)
    (hunit : ∀ t, generatorFlow E t 1 = 1)
    (hmul : ∀ t x y, generatorFlow E t (x * y) = generatorFlow E t x * generatorFlow E t y)
    (hiso : ∀ t x, ‖generatorFlow E t x‖ = ‖x‖)
    (hend : ∀ x, generatorFlow E 1 x = g x) :
    Nonempty (CochainPath B (orbitCochain g B) b D) := by
  let +nondep : NormedAlgebra ℚ (J →L[ℝ] J) := .restrictScalars ℚ ℝ _
  let L := LinearMap.toContinuousLinearMap E
  let P := generatorFlow E
  change ∀ t, P t 1 = 1 at hunit
  change ∀ t x y, P t (x * y) = P t x * P t y at hmul
  change ∀ t x, ‖P t x‖ = ‖x‖ at hiso
  change ∀ x, P 1 x = g x at hend
  have inv (t : ℝ) (x : J) : P t (P (-t) x) = x := by
    change (exp (t • L) * exp (-t • L)) x = x
    rw [← exp_add_of_commute (((Commute.refl L).smul_left t).smul_right (-t)), ← add_smul,
      add_neg_cancel, zero_smul, exp_zero]
    rfl
  have back (x : J) : P (-1) x = g.symm x :=
    g.injective (by rw [← hend, inv, g.apply_symm_apply])
  have dP (t : ℝ) : HasDerivAt P (P t * L) t := hasDerivAt_exp_smul_const L t
  have dQ (t : ℝ) (x : J) : HasDerivAt (fun s : ℝ ↦ P (-s) x) (-E (P (-t) x)) t := by
    have hh := (hasDerivAt_exp_smul_const' L (-t)).scomp t (hasDerivAt_id t).neg
    convert hh.clm_apply (hasDerivAt_const t x) using 1 <;> simp [P, generatorFlow, L]
  let W := fun (t : ℝ) ↦ (P t).toLinearMap.comp (V.comp (P (-t)).toLinearMap)
  have hcP : Continuous P := continuous_iff_continuousAt.mpr fun t ↦ (dP t).continuousAt
  have hcQ (x) : Continuous (fun t ↦ P (-t) x) :=
    continuous_iff_continuousAt.mpr fun t ↦ (dQ t x).continuousAt
  let R := B.compr₂ E - B.comp E - B.compl₂ E + differential (LinearMap.mul ℝ J) V
  have hR (x y : J) : R x y = cochainDerivative E B x y + coboundary V x y := rfl
  refine ⟨{
    orbit := fun t x y ↦ P t (B (P (-t) x) (P (-t) y))
    lift := W
    remainder := fun t x y ↦ P t (R (P (-t) x) (P (-t) y))
    start := fun x y ↦ by simp [P, generatorFlow]
    finish := fun x y ↦ by rw [hend, back, back]; rfl
    cont_lift := fun x ↦ hcP.clm_apply (V.continuous_of_finiteDimensional.comp (hcQ x))
    lift_one := fun t ↦ by change P t (V (P (-t) 1)) = 0; rw [hunit, h1, map_zero]
    lift_bound := fun t x ↦ by
      change ‖P t (V (P (-t) x))‖ ≤ _
      simpa only [hiso] using hn (P (-t) x)
    cont_remainder := fun x y ↦
      hcP.clm_apply ((R.toContinuousBilinearMap.continuous.comp (hcQ x)).clm_apply (hcQ y))
    remainder_bound := fun t x y ↦ by
      simpa only [hiso, hR] using hr (P (-t) x) (P (-t) y)
    deriv := fun t x y ↦ ?_ }⟩
  have h := (dP t).clm_apply <| ContinuousLinearMap.hasDerivAt_of_bilinear
    (B := B.toContinuousBilinearMap) (fun _ ↦ dQ t x) (fun _ ↦ dQ t y)
  convert h using 1
  · funext s
    simp
  change P t (R (P (-t) x) (P (-t) y)) - coboundary (W t) x y =
    P t (E (B (P (-t) x) (P (-t) y))) +
      P t (B (P (-t) x) (-E (P (-t) y)) + B (-E (P (-t) x)) (P (-t) y))
  simp only [hR, cochainDerivative, coboundary, W, LinearMap.comp_apply,
    ContinuousLinearMap.coe_coe,
    hmul, inv, map_add, map_sub, map_neg, LinearMap.neg_apply]
  abel

end AlmostIdempotent.N2
