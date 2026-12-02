/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.CoordinateAverage

/-!
# Adjoining a coordinate to a non-unital diagonal map

## Implementation notes

The new first coordinate supplies the missing unit. Centering the remaining
coordinates by their first entry gives an exact formula for the extended defect.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] {r : ℕ}

/-- Subtract the new scalar coordinate from every old coordinate. -/
private def centered : Diag (r + 1) →ₗ[ℝ] Diag r :=
  LinearMap.pi fun i : Fin r ↦ (LinearMap.proj i.succ : Diag (r + 1) →ₗ[ℝ] ℝ) - LinearMap.proj 0

/-- Adjoin a coordinate and send the new diagonal unit to the target unit. -/
private noncomputable def augmented (v : Diag r →ₗ[ℝ] A) (e : A) : Diag (r + 1) →ₗ[ℝ] A :=
  v.comp centered + (LinearMap.proj 0).smulRight e

/-- Zero extension into the augmented domain. -/
private def padded : Diag r →ₗ[ℝ] Diag (r + 1) :=
  (Fin.consLinearEquiv ℝ (fun _ ↦ ℝ)).toLinearMap.comp (LinearMap.inr ℝ ℝ (Diag r))

/-- The factor two from subtracting the first coordinate. -/
private theorem centered_norm (x : Diag (r + 1)) : ‖centered x‖ ≤ 2 * ‖x‖ := by
  refine (pi_norm_le_iff_of_nonneg (by positivity)).2 fun i ↦ ?_
  change ‖x i.succ - x 0‖ ≤ _
  linarith [norm_sub_le (x i.succ) (x 0), norm_le_pi_norm x i.succ, norm_le_pi_norm x 0]

/-- Multiplication of centered coordinates expands into the two cross terms. -/
private theorem centered_mul (x y : Diag (r + 1)) :
    centered (x * y) = centered x * centered y + x 0 • centered y + y 0 • centered x := by
  ext i
  change x i.succ * y i.succ - x 0 * y 0 = (x i.succ - x 0) * (y i.succ - y 0) +
    x 0 * (y i.succ - y 0) + y 0 * (x i.succ - x 0)
  ring

/-- Apply the unital sign average to a possibly non-unital map and restrict back. -/
theorem averageNonunital {m : Product A} {e : A} {η d : ℝ} (H : PowerInput m e η)
    (v : Diag r →ₗ[ℝ] A) (hd : 0 ≤ d) (hs : 4 * d ≤ cellRadius) (hη : η ≤ cellRadius)
    (hv : ∀ x, ‖v x‖ ≤ (3 / 2 : ℝ) * ‖x‖)
    (hm : ∀ x y, ‖m (v x) (v y) - v (x * y)‖ ≤ d * ‖x‖ * ‖y‖) :
    ∃ w : Diag r →ₗ[ℝ] A, (v 1 = e → w 1 = e) ∧
      (∀ x, ‖w x - v x‖ ≤ averageMove * (4 * d) * ‖x‖) ∧
      ∀ x y, ‖m (w x) (w y) - w (x * y)‖ ≤
        averageDefect * ((4 * d) ^ 2 + η) * ‖x‖ * ‖y‖ := by
  have hsmall : 0 ≤ min (4 * d) η ∧ max (4 * d) η ≤ cellRadius :=
    ⟨le_min (by positivity) H.nonneg, max_le hs hη⟩
  by_cases hu : v 1 = e
  · have hin : CoordinateInput m e v (4 * d) η := {
      toPowerInput := H
      unital := hu
      mapBound x := (hv x).trans (by gcongr; norm_num)
      defect x y := (hm x y).trans (by gcongr; linarith)
      small := hsmall }
    obtain ⟨w, hw, hmove, hprod⟩ := averageCells hin
    exact ⟨w, fun _ ↦ hw, hmove, hprod⟩
  let f := augmented v e
  have hf (x : Diag (r + 1)) : f x = v (centered x) + x 0 • e := rfl
  have hdef (x y : Diag (r + 1)) :
      m (f x) (f y) - f (x * y) = m (v (centered x)) (v (centered y)) -
        v (centered x * centered y) := by
    rw [hf, hf, hf, centered_mul]
    have hunit : ∀ z, m e z = z := H.unit
    simp only [map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply, Pi.mul_apply,
      hunit, H.comm (v (centered x)) e, smul_add, smul_smul]
    rw [mul_comm (y 0) (x 0)]
    abel
  have hin : CoordinateInput m e f (4 * d) η := {
    toPowerInput := H
    unital := by
      have hc : centered (1 : Diag (r + 1)) = 0 := by ext i; exact sub_self _
      simp [hf, hc]
    mapBound x := by
      rw [hf]
      apply (norm_add_le ..).trans
      rw [norm_smul]
      have h := (hv (centered x)).trans (mul_le_mul_of_nonneg_left (centered_norm x) (by norm_num))
      linarith [mul_le_mul (norm_le_pi_norm x 0) H.normUnit (norm_nonneg _) (norm_nonneg _)]
    defect x y := by
      rw [hdef]
      apply (hm ..).trans
      calc
        _ ≤ d * (2 * ‖x‖) * (2 * ‖y‖) := by gcongr <;> apply centered_norm
        _ = _ := by ring
    small := hsmall }
  obtain ⟨g, _, hmove, hprod⟩ := averageCells hin
  have hp (x : Diag r) : f (padded x) = v x := by
    have hc : centered (padded x) = x := by ext i; change x i - 0 = x i; simp
    rw [hf, hc]
    change v x + (0 : ℝ) • e = _
    simp
  have hpn (x : Diag r) : ‖padded x‖ ≤ ‖x‖ := by
    refine (pi_norm_le_iff_of_nonneg (norm_nonneg _)).2 (Fin.cases ?_ fun i ↦ ?_)
    · change ‖(0 : ℝ)‖ ≤ _; simp
    · exact norm_le_pi_norm x i
  have hpm (x y : Diag r) : padded (x * y) = padded x * padded y := by
    ext i
    refine Fin.cases ?_ (fun _ ↦ rfl) i
    exact (zero_mul 0).symm
  have hη₀ := H.nonneg
  refine ⟨g.comp padded, fun h ↦ False.elim (hu h), fun x ↦ ?_, fun x y ↦ ?_⟩
  · change ‖g (padded x) - v x‖ ≤ _
    rw [← hp x]
    exact (hmove _).trans (mul_le_mul_of_nonneg_left (hpn x) (by unfold averageMove; positivity))
  · change ‖m (g (padded x)) (g (padded y)) - g (padded (x * y))‖ ≤ _
    rw [hpm]
    apply (hprod ..).trans
    unfold averageDefect
    gcongr <;> apply hpn

end AlmostIdempotent.N2
