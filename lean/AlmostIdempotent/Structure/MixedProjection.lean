/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.CornerBounds
public import AlmostIdempotent.Structure.MixedProjection.Polynomial

/-!
# Binomial rounding for disjoint supports (t2-effective 1.1)

## Implementation notes

The square of the signed indicator is the indicator of the union. Applying the Jordan
identity to its image controls the commutator of the two partial-sum multipliers.
A polynomial identity then bounds the idempotence defect before binomial rounding.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

namespace Diagonal

/-- The ambient multiplier at a partial sum in operator-norm coordinates. -/
noncomputable def L (S : Finset (Fin r)) := LinearMap.toContinuousLinearMap (m (d.p S))

include d in
/-- The product norm applied to either signed or unsigned partial sums. -/
private theorem multiplierNorm (z : A) (hz : ‖z‖ ≤ 1 + resetBound * h) :
    ‖LinearMap.toContinuousLinearMap (m z)‖ ≤ 2 := by
  have hr : 1 ≤ resetBound := le_max_left 1 _
  have hh : h ≤ 1 / 4 := by nlinarith [d.distortion_le, mul_nonneg (sub_nonneg.mpr hr) d.nonneg]
  apply ContinuousLinearMap.opNorm_le_bound _ (by norm_num)
  intro x
  refine (d.algebra.norm_mul_le z x).trans ?_
  gcongr ?_ * _
  calc
    (1 + h) * ‖z‖ ≤ (1 + 1 / 4) * (1 + 1 / 4) := by gcongr; linarith [d.distortion_le]
    _ ≤ _ := by norm_num

/-- Peirce cubic estimate before modification of the product. -/
private theorem cubicNorm (S : Finset (Fin r)) :
    ‖peirceWord (d.L S)‖ ≤ 56 * (h + resetBound * h) := by
  have hr : 1 ≤ resetBound := le_max_left 1 _
  have hh : h + resetBound * h ≤ modFactor * h := by
    unfold modFactor
    nlinarith [d.distortion_nonneg]
  have H : PeirceInput m e (d.p S) h (resetBound * h) :=
    ⟨d.algebra, d.exactUnit, by linarith [d.p_norm_le S, d.distortion_le],
      d.residual_le S, hh.trans d.modified_small⟩
  apply ContinuousLinearMap.opNorm_le_bound _ (by linarith [d.nonneg, d.distortion_nonneg])
  intro x
  change ‖(peirceWord (d.L S)).toLinearMap x‖ ≤ _
  simpa [peirceWord, L, peirceCubic] using peircePolynomial H x

/-- The square of the signed indicator is the unsigned union. The Jordan residual at its
image therefore controls the commutator of the two individual multipliers. -/
private theorem commutatorNorm (S T : Finset (Fin r)) (hst : Disjoint S T) :
    d.L (S ∪ T) = d.L S + d.L T ∧ ‖d.L S * d.L T - d.L T * d.L S‖ ≤ 56 * (h + resetBound * h) := by
  let a : Diag r := fun i ↦ if i ∈ S then 1 else 0
  let b : Diag r := fun i ↦ if i ∈ T then 1 else 0
  have hsum : (fun i ↦ if i ∈ S ∪ T then 1 else 0 : Diag r) = a + b := by
    ext i
    by_cases hi : i ∈ S
    · simp [a, b, hi, Finset.disjoint_left.mp hst hi]
    · simp [a, b, hi]
  have hu : d.p (S ∪ T) = d.p S + d.p T := by
    change d.map _ = d.map a + d.map b
    rw [hsum, map_add]
  have hL : d.L (S ∪ T) = d.L S + d.L T := by simp [L, hu]
  refine ⟨hL, ?_⟩
  let z := d.map (a - b)
  have hn : ‖a - b‖ ≤ 1 := by
    apply (pi_norm_le_iff_of_nonneg zero_le_one).2
    intro i
    by_cases hi : i ∈ S <;> by_cases hj : i ∈ T <;> norm_num [a, b, hi, hj]
  have hz : ‖z‖ ≤ 1 + resetBound * h := by
    refine (d.incl.norm_le _).trans ?_
    exact mul_le_of_le_one_right (by linarith [d.distortion_nonneg]) hn
  have hsquare : (a - b) * (a - b) = a + b := by
    ext i
    by_cases hi : i ∈ S
    · simp [a, b, hi, Finset.disjoint_left.mp hst hi]
    · by_cases hj : i ∈ T <;> simp [a, b, hi, hj]
  have herr : ‖m z z - d.p (S ∪ T)‖ ≤ resetBound * h := by
    have hh := d.incl.map_mul (a - b) (a - b)
    change ‖m z z - d.map ((a - b) * (a - b))‖ ≤ _ at hh
    rw [hsquare, ← hsum] at hh
    refine hh.trans ?_
    calc
      _ ≤ resetBound * h * 1 * 1 := by gcongr <;> simpa using d.distortion_nonneg
      _ = _ := by ring
  let Z := LinearMap.toContinuousLinearMap (m z)
  let W := LinearMap.toContinuousLinearMap (m (m z z))
  let U := d.L (S ∪ T)
  have hZ : Z = d.L S - d.L T := by simp [Z, z, a, b, L, p]
  have hZnorm : ‖Z‖ ≤ 2 := d.multiplierNorm z hz
  have h₀ : h ≤ 1 := by
    have hr : 1 ≤ resetBound := le_max_left 1 _
    nlinarith [d.distortion_le, mul_nonneg (sub_nonneg.mpr hr) d.nonneg]
  have hWU : ‖W - U‖ ≤ 2 * (resetBound * h) := by
    apply ContinuousLinearMap.opNorm_le_bound _ (by linarith [d.distortion_nonneg])
    intro x
    change ‖m (m z z) x - m (d.p (S ∪ T)) x‖ ≤ _
    rw [← LinearMap.sub_apply, ← map_sub]
    refine (d.algebra.norm_mul_le ..).trans ?_
    gcongr; linarith
  have hJ : ‖Z * W - W * Z‖ ≤ 8 * h := by
    apply ContinuousLinearMap.opNorm_le_bound _ (by linarith [d.nonneg])
    intro x
    change ‖m z (m (m z z) x) - m (m z z) (m z x)‖ ≤ _
    rw [d.algebra.comm z (m (m z z) x), d.algebra.comm z x]
    refine (d.algebra.jordan z x).trans ?_
    have hcube := pow_le_pow_left₀ (norm_nonneg z) (show ‖z‖ ≤ 2 by
      linarith [d.distortion_le]) 3
    gcongr ?_ * _
    nlinarith [mul_le_mul_of_nonneg_left hcube d.nonneg]
  have hcomm : 2 • (d.L S * d.L T - d.L T * d.L S) =
      (Z * W - W * Z) - Z * (W - U) + (W - U) * Z := by
    dsimp only [U]
    rw [hL, hZ, two_smul]
    noncomm_ring
  have hleft := (norm_mul_le Z (W - U)).trans
    (mul_le_mul hZnorm hWU (norm_nonneg _) (by norm_num))
  have hright := (norm_mul_le (W - U) Z).trans
    (mul_le_mul hWU hZnorm (norm_nonneg _) (by linarith [d.distortion_nonneg]))
  have hbound := (norm_add_le ((Z * W - W * Z) - Z * (W - U)) ((W - U) * Z)).trans
    (add_le_add ((norm_sub_le ..).trans (add_le_add hJ hleft)) hright)
  rw [← hcomm, ← Nat.cast_smul_eq_nsmul ℝ, norm_smul] at hbound
  norm_num at hbound
  linarith [d.nonneg, d.distortion_nonneg]

end Diagonal

/-- Binomial correction for a pair of disjoint supports (t2-effective 1.1, equation 3). -/
theorem mixedProjection (S T : Finset (Fin r)) (hst : Disjoint S T) :
    let F := 4 • (m (d.p S) * m (d.p T))
    (d.H S T) ^ 2 = d.H S T ∧ (∀ x, ‖d.H S T x‖ ≤ mixNorm * ‖x‖) ∧
      ∀ x, ‖d.H S T x - F x‖ ≤ mixMove * t h * ‖x‖ := by
  let X := d.L S
  let Y := d.L T
  let F := 4 • (X * Y)
  have hx : ‖X‖ ≤ 2 := d.multiplierNorm _ (d.p_norm_le S)
  have hy : ‖Y‖ ≤ 2 := d.multiplierNorm _ (d.p_norm_le T)
  obtain ⟨hsum, hc⟩ := d.commutatorNorm S T hst
  have hr : 1 ≤ resetBound := le_max_left 1 _
  have hh := d.nonneg
  have hh' := d.distortion_nonneg
  have hv : 0 ≤ 56 * (h + resetBound * h) := by positivity
  have hres := mixedPolynomial X Y hv hx hy hc (d.cubicNorm S) (d.cubicNorm T)
    (hsum ▸ d.cubicNorm (S ∪ T))
  have hscale : 1000 * (56 * (h + resetBound * h)) ≤ roundResidual * t h := by
    unfold roundResidual t cornerD cornerFactor modFactor
    nlinarith [mul_nonneg (sub_nonneg.mpr hr) hh, mul_nonneg hh' (sub_nonneg.mpr hr)]
  have hdef : ‖F - F ^ 2‖ ≤ roundResidual * t h := hres.trans hscale
  have hr₀ : 0 ≤ resetBound := by linarith
  have ht₀ : 0 ≤ t h := by unfold t cornerD cornerFactor modFactor; positivity
  have hmon : t h ≤ t (workingDefect n2Threshold) := by
    unfold t
    apply mul_le_mul_of_nonneg_left d.small
    unfold cornerD cornerFactor modFactor
    positivity
  have htest := auxiliaryTests (ε := n2Threshold) (by unfold n2Threshold; positivity) le_rfl
  have hsmall : 4 * (roundResidual * t h) < 1 / 2 := by
    rw [← mul_assoc]
    exact (mul_le_mul_of_nonneg_left hmon (by norm_num [roundResidual])).trans_lt htest.2.1
  have hF : ‖F‖ ≤ 16 := by
    calc
      _ ≤ (4 : ℝ) * ‖X * Y‖ := norm_nsmul_le
      _ ≤ 4 * (2 * 2) := by
        gcongr
        exact (norm_mul_le ..).trans (mul_le_mul hx hy (norm_nonneg _) (by norm_num))
      _ = _ := by norm_num
  have ⟨hid, hmove⟩ := roundOp_bounds (4 • (m (d.p S) * m (d.p T))) F rfl (by linarith)
  have hmove' : ‖cornerRounded F - F‖ ≤ 132 * (roundResidual * t h) := by
    calc
      _ ≤ _ := hmove
      _ ≤ 4 * (2 * 16 + 1) * (roundResidual * t h) := by gcongr
      _ = _ := by ring
  have hunit : ‖cornerRounded F - F‖ ≤ 1 := by
    -- The budget test also gives the stronger displacement bound used for the norm.
    have hτ : tau ≤ 1 / 4 := min_le_left ..
    have hcert : 1 ≤ certM + 1 := by norm_num [certM, tableCost]
    have hbudget := (le_div_iff₀ (by linarith : 0 < certM + 1)).mp (hmon.trans htest.1)
    have hle : t h ≤ budgetScale * tau := by nlinarith [mul_nonneg ht₀ (sub_nonneg.mpr hcert)]
    norm_num [budgetScale] at hle
    norm_num [roundResidual] at hmove'
    linarith
  have hnorm : ‖cornerRounded F‖ ≤ mixNorm := by
    have ht := norm_add_le (cornerRounded F - F) F
    rw [sub_add_cancel] at ht
    unfold mixNorm
    linarith
  refine ⟨hid, fun x ↦ ((cornerRounded F).le_opNorm x).trans (mul_le_mul_of_nonneg_right hnorm
    (norm_nonneg x)), fun x ↦ ((cornerRounded F - F).le_opNorm x).trans ?_⟩
  gcongr ?_ * _
  refine hmove'.trans ?_
  unfold mixMove roundResidual
  nlinarith

end AlmostIdempotent.N2
