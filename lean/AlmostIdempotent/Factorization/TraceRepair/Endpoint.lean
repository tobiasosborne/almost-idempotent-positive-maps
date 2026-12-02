/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.StateRepair
public import AlmostIdempotent.Jordan.JBOrder
public import AlmostIdempotent.ForMathlib.Analysis.InnerProductSpace.TraceDual

/-!
# Endpoint functionals at a Jordan symmetry

## Implementation notes

The positive endpoint has weight `f ((1 + y) / 2)`. Working with unnormalized functionals
also covers zero weights, where the endpoint density is zero.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

open RealJordanAlgebra

variable {J : Type*} [UnitalJBAlgebra J]

/-- Restrict a tracial pairing to the positive spectral projection of a symmetry. -/
noncomputable def endpointFunctional (f : J →ₗ[ℝ] ℝ) (y : J) : J →ₗ[ℝ] ℝ :=
  f.comp (leftMul ((2 : ℝ)⁻¹ • (1 + y)))

/-- The order-unit bound on the positive endpoint, with its exact weight. -/
theorem endpointFunctional_bound (f : J →ₗ[ℝ] ℝ) (hf : ∀ a, 0 ≤ f (a * a))
    (htr : ∀ a b c, f ((a * b) * c) = f (a * (b * c))) {y : J} (hy : y * y = 1)
    (x : J) : |endpointFunctional f y x| ≤ endpointFunctional f y 1 * ‖x‖ := by
  let e := (2 : ℝ)⁻¹ • (1 + y)
  have he : e * e = e := by
    simp only [e, smul_mul_assoc, mul_smul_comm, add_mul, mul_add, one_mul, mul_one, hy]
    module
  let g := endpointFunctional f y
  have pos (z : J) (hz : IsSquare z) : 0 ≤ g z := by
    obtain ⟨b, hb⟩ := isSquare_quadraticRep e hz
    have H := congrArg f hb
    change f (2 • (e * (e * z)) - (e * e) * z) = f (b * b) at H
    rw [map_sub, map_nsmul, ← htr, he, two_nsmul] at H
    change 0 ≤ f (e * z)
    linarith [hf b]
  obtain ⟨hs, ha⟩ := (norm_le_iff_square_bounds x (norm_nonneg x)).1 le_rfl
  have hu := pos _ hs
  have hl := pos _ ha
  change |g x| ≤ g 1 * ‖x‖
  simp only [map_sub, map_add, map_smul, smul_eq_mul] at hu hl
  exact abs_le.mpr ⟨by linarith, by linarith⟩

/-- Adding the two endpoints recovers the original functional. -/
theorem endpointFunctional_add_neg (f : J →ₗ[ℝ] ℝ) (y x : J) :
    endpointFunctional f y x + endpointFunctional f (-y) x = f x := by
  change f (((2 : ℝ)⁻¹ • (1 + y)) * x) + f (((2 : ℝ)⁻¹ • (1 + -y)) * x) = f x
  rw [← map_add, ← add_mul, ← smul_add]
  have h : (1 + y) + (1 + -y) = (2 : ℝ) • (1 : J) := by rw [two_smul]; abel
  simp [h, smul_smul]

/-- A symmetry takes its upper endpoint value on the positive spectral projection. -/
theorem endpointFunctional_symmetry (f : J →ₗ[ℝ] ℝ) {y : J} (hy : y * y = 1) :
    endpointFunctional f y y = endpointFunctional f y 1 := by
  change f (((2 : ℝ)⁻¹ • (1 + y)) * y) = f (((2 : ℝ)⁻¹ • (1 + y)) * 1)
  simp [smul_mul_assoc, add_mul, hy, add_comm]

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

/-- A near-positive functional of mass `t` can be repaired at cost proportional to its mass. -/
theorem weightedDensityRepair (g : SA E →ₗ[ℝ] ℝ) {t a : ℝ} (ht : 0 ≤ t) (ha : 0 ≤ a)
    (hu : g 1 = t) (hn : ∀ X, |g X| ≤ t * (1 + a) * ‖X‖) :
    ∃ d : SA E, 0 ≤ d.val ∧ ContinuousLinearMap.reTraceLinear d.val = t ∧
      ∀ X : SA E, |ContinuousLinearMap.selfAdjointTracePairing d X - g X| ≤ t * a * ‖X‖ := by
  rcases ht.eq_or_lt with rfl | ht
  · refine ⟨0, le_rfl, by simp, fun X ↦ ?_⟩
    simpa using hn X
  let G := t⁻¹ • g
  have hG : G 1 = 1 := by change t⁻¹ * g 1 = 1; rw [hu, inv_mul_cancel₀ ht.ne']
  have hN (X : SA E) : |G X| ≤ (1 + a) * ‖X‖ := by
    change |t⁻¹ * g X| ≤ _
    rw [abs_mul, abs_of_pos (inv_pos.mpr ht), inv_mul_le_iff₀ ht]
    simpa [mul_assoc] using hn X
  obtain ⟨σ, hσ, hp, hc⟩ := stateRepair G hG ha hN
  obtain ⟨d, he⟩ := ContinuousLinearMap.selfAdjointTracePairing_surjective (t • σ)
  have hd (X : SA E) : ContinuousLinearMap.selfAdjointTracePairing d X = t * σ X :=
    DFunLike.congr_fun he X
  refine ⟨d, ContinuousLinearMap.nonneg_of_selfAdjointTracePairing_nonneg d
    (fun X hX ↦ (hd X).symm ▸ mul_nonneg ht.le (hp X hX)), ?_, fun X ↦ ?_⟩
  · simpa only [ContinuousLinearMap.selfAdjointTracePairing, LinearMap.coe_mk, AddHom.coe_mk,
      selfAdjoint.val_one, mul_one, hσ] using hd 1
  · rw [hd, show g X = t * G X by change _ = t * (t⁻¹ * g X); field_simp, ← mul_sub,
      abs_mul, abs_of_pos ht, mul_assoc]
    exact mul_le_mul_of_nonneg_left (hc X) ht.le

end AlmostIdempotent.Factorization
