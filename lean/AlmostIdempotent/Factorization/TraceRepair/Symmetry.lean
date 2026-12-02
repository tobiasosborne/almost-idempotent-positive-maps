/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.TraceRepair.Endpoint
public import AlmostIdempotent.Factorization.TraceRepair.Mixture

/-!
# Trace commutators at model symmetries

## Implementation notes

The signed inverse is exact on the model. Thus each repaired endpoint density takes a value
close to its mass on the corresponding signed image. Adding the two endpoints recovers the
trace state, including when one endpoint has weight zero.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E J : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable [UnitalJBAlgebra J]

/-- At a symmetry, the two repaired endpoint states control the trace commutator. -/
theorem endpoint_commutator_le (D : J →ₗ[ℝ] SA E) (T : SA E →ₗ[ℝ] J)
    {δ r : ℝ} (hδ : 0 ≤ δ) (hδ₁ : δ ≤ 1) (hδr : δ ≤ r)
    (hD : ∀ x, ‖D x‖ ≤ (1 + δ) * ‖x‖) (hT : ∀ X, ‖T X‖ ≤ (1 + 2 * r) * ‖X‖)
    (hT1 : T 1 = 1) (hinv : ∀ x, T (D x) = x)
    (f : J →ₗ[ℝ] ℝ) (hf : ∀ x, 0 ≤ f (x * x)) (hunit : f 1 = 1)
    (htAssoc : ∀ x y z, f ((x * y) * z) = f (x * (y * z)))
    (d : Op E) (hd : 0 ≤ d)
    (hc : ∀ X : SA E, |ContinuousLinearMap.reTraceLinear (d * X.val) - f (T X)| ≤ 2 * r * ‖X‖)
    (y : J) (hy : y * y = 1) (hy₁ : ‖y‖ ≤ 1) :
    let c := CFC.sqrt d * (D y).val - (D y).val * CFC.sqrt d
    Real.sqrt (ContinuousLinearMap.reTraceLinear (star c * c)) ≤ 24 * Real.sqrt r := by
  have hr := hδ.trans hδr
  let g := endpointFunctional f
  let t (z : J) := g z 1
  let tr := ContinuousLinearMap.reTraceLinear (E := E)
  have bound (z : J) (hz : z * z = 1) (x : J) :
      |g z x| ≤ t z * ‖x‖ := endpointFunctional_bound f hf htAssoc hz x
  have forward (z : J) (hz : ‖z‖ ≤ 1) : ‖D z‖ ≤ 1 + δ :=
    (hD z).trans (by
      nlinarith [mul_le_mul_of_nonneg_left hz hδ])
  have endpoint (z : J) (hz : z * z = 1) (hn : ‖z‖ ≤ 1) :
      ∃ a : SA E, 0 ≤ a.val ∧
        (∀ X : SA E, |tr (a.val * X.val) - g z (T X)| ≤ t z * (2 * r) * ‖X‖) ∧
        tr (a.val * (((D z).val - 1) * ((D z).val - 1))) ≤ 40 * (t z * r) := by
    have ht : 0 ≤ t z := by
      by_contra! hneg
      have hh := bound z hz 1
      change |t z| ≤ t z * ‖(1 : J)‖ at hh
      linarith [abs_of_neg hneg, mul_nonpos_of_nonpos_of_nonneg hneg.le (norm_nonneg (1 : J))]
    let G := (g z).comp T
    have hG : G 1 = t z := by simp [G, t, hT1]
    have hnG (X : SA E) : |G X| ≤ t z * (1 + 2 * r) * ‖X‖ := by
      rw [mul_assoc]
      exact (bound z hz _).trans (mul_le_mul_of_nonneg_left (hT X) ht)
    obtain ⟨a, ha, hau, hac⟩ := weightedDensityRepair G ht (show 0 ≤ 2 * r by positivity) hG hnG
    refine ⟨a, ha, hac, TraceMixture.variance_le a.val ha (D z) ht hau hδ
      hδ₁ hδr (forward z hn) ?_⟩
    have hb := hac (D z)
    change |tr (a.val * (D z).val) - g z (T (D z))| ≤ _ at hb
    rw [hinv, show g z z = t z from endpointFunctional_symmetry f hz] at hb
    have hn₂ : ‖D z‖ ≤ 2 := (forward z hn).trans (by linarith [hδ₁])
    linarith [(abs_le.mp hb).1,
      mul_le_mul_of_nonneg_left hn₂ (mul_nonneg ht (by positivity : 0 ≤ 2 * r))]
  obtain ⟨a, ha, hac, hav⟩ := endpoint y hy hy₁
  obtain ⟨m, hm, hmc, hmv⟩ := endpoint (-y) (by simpa using hy) (by simpa using hy₁)
  have ht : t y + t (-y) = 1 := (endpointFunctional_add_neg f y 1).trans hunit
  apply TraceMixture.commutator_le d a.val m.val hd ha hm (D y)
    ((forward y hy₁).trans (by linarith [hδ₁])) hr
  · intro X
    have H := hc X
    change |tr (d * X.val) - f (T X)| ≤ 2 * r * ‖X‖ at H
    have hg : g y (T X) + g (-y) (T X) = f (T X) := endpointFunctional_add_neg f y _
    have hs : t y * (2 * r) * ‖X‖ + t (-y) * (2 * r) * ‖X‖ = 2 * r * ‖X‖ := by
      rw [← add_mul, ← add_mul, ht, one_mul]
    change |tr ((d - (a.val + m.val)) * X.val)| ≤ _
    rw [sub_mul, add_mul, map_sub, map_add]
    rcases abs_le.mp (hac X) with ⟨hal, hau⟩
    rcases abs_le.mp (hmc X) with ⟨hml, hmu⟩
    rcases abs_le.mp H with ⟨hl, hu'⟩
    exact abs_le.mpr ⟨by linarith, by linarith⟩
  · rw [map_neg] at hmv
    nlinarith only [hav, hmv, congrArg (· * r) ht]

end AlmostIdempotent.Factorization
