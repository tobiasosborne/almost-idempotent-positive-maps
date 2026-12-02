/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.JordanRequirements

/-!
# The sign and maximizing projection tests (t2-effective 4.1)

The lower bound tests nonzero projections only.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- The two inequalities of equation (7) (t2-effective 4.1).
Only one maximizing projection per input needs a lower bound. On a diagonal use a coordinate
atom, including when a maximizing spectral value has multiplicity greater than one. -/
theorem projectionNormTest {J : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J] [Mul J] [One J]
    {v β c : ℝ} {m : Product A} {e : A} (ha : IsNormApproxJB v m e)
    (hv : v ≤ 1 / 4) (hβ : 0 ≤ β) (hc : 0 < c) (w : J →ₗ[ℝ] A)
    (hu : w 1 = e) (hp : ∀ x y, ‖m (w x) (w y) - w (x * y)‖ ≤ β * ‖x‖ * ‖y‖)
    (hs : ∀ x : J, ‖x‖ ≤ 1 → x ∈ convexHull ℝ {z : J | z * z = 1 ∧ ‖z‖ ≤ 1})
    (hl : ∀ x : J, ‖x‖ = 1 → ∃ f : J, ‖f‖ = 1 ∧ (x * f = f ∨ x * f = -f) ∧ c ≤ ‖w f‖) :
    ∀ x, (1 - β / c) / (1 + v) * ‖x‖ ≤ ‖w x‖ ∧
      ‖w x‖ ≤ Real.sqrt ((1 + v + β) / (1 - v)) * ‖x‖ := by
  have hv₀ := (abs_nonneg _).trans ha.norm_unit
  have hden : 0 < 1 - v := by linarith
  let R := Real.sqrt ((1 + v + β) / (1 - v))
  have hsign : {z : J | z * z = 1 ∧ ‖z‖ ≤ 1} ⊆ w ⁻¹' Metric.closedBall 0 R := by
    intro z ⟨hz, hz'⟩
    change dist (w z) 0 ≤ R
    rw [dist_zero_right]
    apply Real.le_sqrt_of_sq_le
    apply (le_div_iff₀ hden).2
    have herr := hp z z
    rw [hz, hu] at herr
    have hβz : β * ‖z‖ * ‖z‖ ≤ β * 1 * 1 := by gcongr
    have htri := norm_add_le (m (w z) (w z) - e) e
    rw [sub_add_cancel] at htri
    linarith [ha.norm_sq_ge (w z), (abs_le.mp ha.norm_unit).2,
      mul_comm (1 - v) (‖w z‖ ^ 2)]
  have hupper (z : J) (hz : ‖z‖ ≤ 1) : ‖w z‖ ≤ R := by
    have hz' := convexHull_min hsign ((convex_closedBall (0 : A) R).linear_preimage w) (hs z hz)
    change dist (w z) 0 ≤ R at hz'
    simpa using hz'
  have hlower (z : J) (hz : ‖z‖ = 1) : (1 - β / c) / (1 + v) ≤ ‖w z‖ := by
    obtain ⟨f, hf, heig, hcf⟩ := hl z hz
    have hn : ‖w (z * f)‖ = ‖w f‖ := by rcases heig with he | he <;> simp [he]
    have herr := hp z f
    rw [hz, hf, mul_one, mul_one] at herr
    have htri := norm_sub_le (m (w z) (w f)) (m (w z) (w f) - w (z * f))
    rw [sub_sub_cancel, hn] at htri
    have hmul := ha.norm_mul_le (w z) (w f)
    have hratio : 1 - (1 + v) * ‖w z‖ ≤ β / ‖w f‖ := by
      apply (le_div_iff₀ (hc.trans_le hcf)).2
      linarith [sub_mul 1 ((1 + v) * ‖w z‖) ‖w f‖]
    have hbc := div_le_div_of_nonneg_left hβ hc hcf
    apply (div_le_iff₀ (by linarith)).2
    linarith [mul_comm (1 + v) ‖w z‖]
  intro x
  by_cases hx : x = 0
  · simp [hx]
  have hn : ‖‖x‖⁻¹ • x‖ = 1 := by
    rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ (norm_ne_zero_iff.mpr hx)]
  have hl' := hlower _ hn
  have hu' := hupper _ hn.le
  have hx₀ := norm_pos_iff.mpr hx
  simp only [map_smul, norm_smul, Real.norm_eq_abs, abs_inv, abs_norm] at hl' hu'
  rw [← div_eq_inv_mul] at hl' hu'
  exact ⟨(le_div_iff₀ hx₀).mp hl', (div_le_iff₀ hx₀).mp hu'⟩

end AlmostIdempotent.N2
