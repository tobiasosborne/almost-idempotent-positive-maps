/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Corners
public import AlmostIdempotent.Approx.Compression
public import AlmostIdempotent.Structure.CornerBounds.Perturbation
public import AlmostIdempotent.Structure.CornerBounds.Rounding

/-!
# Single-corner bounds (t2-uniformity 2–4)

All tolerances refer to the ambient working algebra.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

namespace Diagonal

omit [FiniteDimensional ℝ A]

include d in
/-- Distortion is nonnegative. -/
theorem distortion_nonneg : 0 ≤ resetBound * h :=
  mul_nonneg (le_trans zero_le_one (le_max_left 1 _)) d.nonneg

/-- The diagonal indicator has norm at most one, including empty supports. -/
private theorem indicator_bound (S : Finset (Fin r)) :
    ‖(fun i ↦ if i ∈ S then 1 else 0 : Diag r)‖ ≤ 1 := by
  apply (pi_norm_le_iff_of_nonneg zero_le_one).2
  intro i
  split <;> norm_num

/-- The full partial sum is the designated working unit. -/
theorem p_univ : d.p Finset.univ = e := by
  calc
    _ = d.map 1 := congrArg d.map (funext fun i ↦ by simp)
    _ = e := d.incl.map_unit

/-- Uniform norm bound on partial sums. -/
theorem p_norm_le (S : Finset (Fin r)) : ‖d.p S‖ ≤ 1 + resetBound * h := by
  refine (d.incl.norm_le _).trans ?_
  simpa only [mul_one] using mul_le_mul_of_nonneg_left (indicator_bound S)
    (show 0 ≤ 1 + resetBound * h by linarith [d.distortion_nonneg])

/-- Residual of the original product on a partial sum. -/
theorem residual_le (S : Finset (Fin r)) : ‖m (d.p S) (d.p S) - d.p S‖ ≤ resetBound * h := by
  let a : Diag r := fun i ↦ if i ∈ S then 1 else 0
  have ha : a * a = a := by
    ext i
    by_cases hi : i ∈ S <;> simp [a, hi]
  have hh := d.incl.map_mul a a
  change ‖m (d.map a) (d.map a) - d.map (a * a)‖ ≤ _ at hh
  rw [ha] at hh
  refine hh.trans ?_
  have hnorm : ‖a‖ ≤ 1 := indicator_bound S
  calc
    _ ≤ resetBound * h * 1 * 1 := by gcongr <;> simpa using d.distortion_nonneg
    _ = _ := by ring

/-- The chosen functional vanishes on the unit for all supports. -/
theorem functional_unit (S : Finset (Fin r)) : d.functional S e = 0 := by
  unfold functional
  split
  next hs => exact (d.existsFunctional S hs).choose_spec.1
  next => rfl

/-- The correction costs at most eight times the diagonal distortion. -/
theorem modified_sub_le (S : Finset (Fin r)) (x y : A) :
    ‖d.modified S x y - m x y‖ ≤ 8 * (resetBound * h) * ‖x‖ * ‖y‖ := by
  have hl (a : A) : ‖d.functional S a‖ ≤ (8 / 3) * ‖a‖ := by
    unfold functional
    split
    next hs =>
      refine ((d.existsFunctional S hs).choose_spec.2.2 a).trans ?_
      apply mul_le_mul_of_nonneg_right _ (norm_nonneg _)
      apply (div_le_iff₀ (by linarith [d.distortion_le] : 0 < 1 - resetBound * h)).2
      linarith [d.distortion_le]
    next => simp
  change ‖m x y - d.functional S x • d.functional S y • (m (d.p S) (d.p S) - d.p S) -
    m x y‖ ≤ _
  rw [show m x y - (d.functional S x • d.functional S y • (m (d.p S) (d.p S) - d.p S)) -
    m x y = -(d.functional S x • d.functional S y •
    (m (d.p S) (d.p S) - d.p S)) by abel, norm_neg, norm_smul, norm_smul]
  calc
    _ ≤ (8 / 3 * ‖x‖) * ((8 / 3 * ‖y‖) * (resetBound * h)) := by
      gcongr <;> first | apply hl | apply residual_le
    _ ≤ _ := by
      nlinarith [mul_nonneg (mul_nonneg d.distortion_nonneg (norm_nonneg x)) (norm_nonneg y)]

end Diagonal

/-- Modified product and exact idempotence (t2-uniformity 2). -/
theorem modifiedCorner (S : Finset (Fin r)) (hs : S.Nonempty) :
    IsNormApproxJB (modFactor * h) (d.modified S) e ∧
    d.modified S (d.p S) (d.p S) = d.p S ∧ UnitAction (d.modified S) e := by
  have hu : UnitAction (d.modified S) e := fun x ↦ by
    simp [Diagonal.modified, d.functional_unit S, d.exactUnit x]
  have hc : ∀ x y, d.modified S x y = d.modified S y x := fun x y ↦ by
    simp only [Diagonal.modified, LinearMap.sub_apply, LinearMap.smulRight_apply,
      LinearMap.smul_apply, smul_smul]
    rw [d.algebra.comm x y, mul_comm (d.functional S x) _]
  have hr : 1 ≤ resetBound := le_max_left 1 _
  have hsmall := (thresholdTests (ε := n2Threshold) (by unfold n2Threshold; positivity)
    le_rfl).2.2.1
  have hs' : h + 8 * (resetBound * h) ≤ 1 := by
    calc
      _ ≤ workingDefect n2Threshold + 8 * resetBound * workingDefect n2Threshold := by
        rw [← mul_assoc]
        gcongr <;> exact d.small
      _ ≤ _ := hsmall
  have hpert := perturbCornerProduct d.algebra (by linarith [d.distortion_nonneg]) hs' hu hc
    (d.modified_sub_le S) (b := modFactor * h) (by unfold modFactor; nlinarith)
  refine ⟨{ hpert with finiteDimensional := inferInstance }, ?_, hu⟩
  by_cases hfull : S = Finset.univ
  · subst S
    rw [d.p_univ]
    exact hu e
  · have hl : d.functional S (d.p S) = 1 := by
      simpa [Diagonal.functional, hs, hfull] using
        (d.existsFunctional S ⟨hs, hfull⟩).choose_spec.2.1
    simp [Diagonal.modified, hl]

namespace Diagonal

omit [FiniteDimensional ℝ A] in
include d in
/-- The modified corner defect passes the spectral smallness test. -/
theorem modified_small : modFactor * h ≤ peirceRadius := by
  have hr : 1 ≤ resetBound := le_max_left 1 _
  exact (mul_le_mul_of_nonneg_left d.small (show 0 ≤ modFactor by unfold modFactor; linarith)).trans
    (thresholdTests (ε := n2Threshold) (by unfold n2Threshold; positivity) le_rfl).2.2.2.1

/-- Single-idempotent input for the modified product. -/
theorem modifiedInput (S : Finset (Fin r)) (hs : S.Nonempty) :
    PeirceInput (d.modified S) e (d.p S) (modFactor * h) 0 := by
  obtain ⟨ha, hp, hu⟩ := modifiedCorner d S hs
  exact ⟨ha, hu, by linarith [d.p_norm_le S, d.distortion_le], by simp [hp],
    by simpa using d.modified_small⟩

/-- The full endpoint also agrees with binomial rounding. -/
theorem Q_eq_cluster (S : Finset (Fin r)) (hs : S.Nonempty) :
    d.Q S = oneCluster (d.multiplier S) := by
  simp only [Q, ite_eq_right hs.ne_empty]
  split
  next heq =>
    subst S
    have hu := (modifiedCorner d Finset.univ hs).2.2
    have ht : d.multiplier Finset.univ = 1 := by ext x; simp [multiplier, d.p_univ, hu x]
    rw [ht, oneCluster, one_pow, two_smul, add_sub_cancel_right]
    ext x
    exact (roundOp_fixed 1 (1 : A →L[ℝ] A) rfl (by simp) (x := x) rfl).symm
  next => rfl

end Diagonal

/-- Dictionary one-projection, its range unit, and its polynomial comparison
(t2-uniformity 3–4, t2-effective 1). -/
theorem cornerProjection (S : Finset (Fin r)) :
    (d.Q S) ^ 2 = d.Q S ∧ d.Q S (d.p S) = d.p S ∧
      (∀ x, ‖d.Q S x‖ ≤ projectionBound * ‖x‖) ∧ ∀ x,
        ‖d.Q S x - (2 • (m (d.p S)) ^ 2 - m (d.p S)) x‖ ≤ projectionComparison * t h * ‖x‖ := by
  have hr : 1 ≤ resetBound := le_max_left 1 _
  have hb : 1 ≤ modFactor := by unfold modFactor; linarith
  have hh := d.nonneg
  have hv : 0 ≤ modFactor * h := mul_nonneg (by linarith) hh
  have hc : modFactor * h ≤ (10 : ℝ) ^ (-14 : ℤ) := d.modified_small
  have htbig : 200000 * (modFactor * h) + 300 * (resetBound * h) ≤ projectionComparison * t h := by
    unfold projectionComparison t cornerD cornerFactor
    have hs : resetBound ≤ modFactor := by unfold modFactor; linarith
    have hh' := mul_le_mul_of_nonneg_right hs hh
    nlinarith [mul_nonneg (sub_nonneg.mpr hr) hv]
  by_cases hempty : S = ∅
  · subst S
    have hp : d.p ∅ = 0 := by simp [Diagonal.p, show (fun _ : Fin r ↦ (0 : ℝ)) = 0 from rfl]
    have hQ : d.Q ∅ = 0 := by simp [Diagonal.Q]
    simp [hp, hQ, projectionBound, show 0 ≤ projectionComparison * t h by
      linarith [d.distortion_nonneg], mul_nonneg]
  have hs := Finset.nonempty_iff_ne_empty.mpr hempty
  obtain ⟨ha, hp, _⟩ := modifiedCorner d S hs
  let T := LinearMap.toContinuousLinearMap (d.multiplier S)
  let U := LinearMap.toContinuousLinearMap (m (d.p S))
  let F := 2 • T ^ 2 - T
  have hp₂ : ‖d.p S‖ ≤ 2 := by linarith [d.p_norm_le S, d.distortion_le]
  have hT : ‖T‖ ≤ 4 := by
    apply T.opNorm_le_bound (by norm_num)
    intro x
    refine (ha.norm_mul_le _ _).trans ?_
    gcongr ?_ * _
    calc
      (1 + modFactor * h) * ‖d.p S‖ ≤ 2 * 2 := by gcongr; norm_num at hc; linarith
      _ = _ := by norm_num
  have hU : ‖U‖ ≤ 4 := by
    apply U.opNorm_le_bound (by norm_num)
    intro x
    refine (d.algebra.norm_mul_le _ _).trans ?_
    gcongr ?_ * _
    calc
      (1 + h) * ‖d.p S‖ ≤ 2 * 2 := by
        gcongr; norm_num at hc; nlinarith [mul_nonneg (sub_nonneg.mpr hb) hh]
      _ = _ := by norm_num
  have hTU : ‖T - U‖ ≤ 16 * (resetBound * h) := by
    apply ContinuousLinearMap.opNorm_le_bound _ (by linarith [d.distortion_nonneg])
    intro x
    refine (d.modified_sub_le S (d.p S) x).trans ?_
    gcongr ?_ * _
    nlinarith [mul_nonneg d.distortion_nonneg (sub_nonneg.mpr hp₂)]
  have hF : ‖F‖ ≤ 36 := by
    refine (norm_sub_le ..).trans ?_
    rw [two_smul, sq]
    have hsq := (norm_mul_le T T).trans (mul_self_le_mul_self (norm_nonneg T) hT)
    linarith [norm_add_le (T * T) (T * T)]
  have hpoly : ‖2 • T ^ 3 - 3 • T ^ 2 + T‖ ≤ 56 * (modFactor * h) := by
    apply ContinuousLinearMap.opNorm_le_bound _ (by positivity)
    intro x
    change ‖(2 • T ^ 3 - 3 • T ^ 2 + T).toLinearMap x‖ ≤ _
    simpa [T, Diagonal.multiplier, peirceCubic] using peircePolynomial (d.modifiedInput S hs) x
  have hdef : ‖F - F ^ 2‖ ≤ 504 * (modFactor * h) := by
    rw [norm_sub_rev]
    have hid : F ^ 2 - F = (2 • T + 1) * (2 • T ^ 3 - 3 • T ^ 2 + T) := by
      dsimp [F]; simp only [nsmul_eq_mul, Nat.cast_ofNat]; noncomm_ring
    rw [hid]
    have hn : ‖2 • T + 1‖ ≤ 9 := by
      have hh₁ : ‖(1 : A →L[ℝ] A)‖ ≤ 1 := ContinuousLinearMap.norm_id_le
      rw [two_smul]
      linarith [norm_add_le (T + T) (1 : A →L[ℝ] A), norm_add_le T T]
    calc
      _ ≤ _ := norm_mul_le ..
      _ ≤ 9 * (56 * (modFactor * h)) := by gcongr
      _ = _ := by ring
  have hsmall : 4 * ‖F - F ^ 2‖ < 1 / 2 := by norm_num at hc; linarith
  let f := 2 • (d.multiplier S) ^ 2 - d.multiplier S
  have hQ : d.Q S = roundOp f := d.Q_eq_cluster S hs
  have ⟨hid, hmove⟩ := roundOp_bounds f F rfl hsmall
  have hfix : f (d.p S) = d.p S := by
    simp [f, Diagonal.multiplier, sq, hp, two_smul]
  refine ⟨by rwa [hQ], ?_, ?_, ?_⟩
  · rw [hQ]
    exact roundOp_fixed f F rfl (by linarith) hfix
  · intro x
    rw [d.Q_eq_cluster S hs]
    exact ((peirceResolution (d.modifiedInput S hs)).2 2).2.2 x |>.1
  · have hmove' : ‖cornerRounded F - F‖ ≤ 200000 * (modFactor * h) := by
      calc
        _ ≤ _ := hmove
        _ ≤ 4 * (2 * 36 + 1) * (504 * (modFactor * h)) := by gcongr
        _ ≤ _ := by linarith
    have hcomp : ‖F - (2 • U ^ 2 - U)‖ ≤ 300 * (resetBound * h) := by
      have hid' : F - (2 • U ^ 2 - U) = 2 • (T * (T - U) + (T - U) * U) - (T - U) := by
        dsimp [F]; simp only [nsmul_eq_mul, Nat.cast_ofNat]; noncomm_ring
      rw [hid', two_smul]
      have hleft := (norm_mul_le T (T - U)).trans
        (mul_le_mul hT hTU (norm_nonneg _) (by norm_num))
      have hright := (norm_mul_le (T - U) U).trans
        (mul_le_mul hTU hU (norm_nonneg _) (by linarith [d.distortion_nonneg]))
      have hsum := (norm_add_le ..).trans (add_le_add hleft hright)
      exact ((norm_sub_le ..).trans
        (add_le_add ((norm_add_le ..).trans (add_le_add hsum hsum)) hTU)).trans
        (by linarith [d.distortion_nonneg])
    have hsum : ‖cornerRounded F - (2 • U ^ 2 - U)‖ ≤ projectionComparison * t h := by
      rw [← sub_add_sub_cancel (cornerRounded F) F (2 • U ^ 2 - U)]
      exact (norm_add_le ..).trans ((add_le_add hmove' hcomp).trans htbig)
    intro x
    rw [hQ]
    exact (ContinuousLinearMap.le_opNorm (cornerRounded F - (2 • U ^ 2 - U)) x).trans
      (mul_le_mul_of_nonneg_right hsum (norm_nonneg x))

omit [NormedSpace ℝ A] [FiniteDimensional ℝ A] in
/-- Add the compressed-product and perturbation comparisons with the same input norms. -/
private theorem combineComparisons {x y z : A} {a b k u v : ℝ}
    (hxy : ‖x - y‖ ≤ a * u * v) (hyz : ‖y - z‖ ≤ b * u * v)
    (hk : a + b ≤ k) (hu : 0 ≤ u) (hv : 0 ≤ v) : ‖x - z‖ ≤ k * u * v := by
  calc
    _ ≤ _ := (norm_sub_le_norm_sub_add_norm_sub x y z).trans (add_le_add hxy hyz)
    _ = (a + b) * u * v := by ring
    _ ≤ _ := by gcongr

/-- Reset-ready corner with comparison to the ambient product (t2-uniformity 3). -/
theorem cornerAlgebra (S : Finset (Fin r)) (hs : S.Nonempty) :
    IsNormApproxJB (cornerD * h) (d.diamond S) (d.unit S) ∧
      UnitAction (d.diamond S) (d.unit S) ∧ ∀ x y : d.B S,
        ‖(d.diamond S x y : A) - m x y‖ ≤ cornerD * h * ‖x‖ * ‖y‖ := by
  have hQ := d.Q_eq_cluster S hs
  have H := d.modifiedInput S hs
  let Q := oneCluster (d.multiplier S)
  have hfix : Q (d.p S) = d.p S := by
    simpa only [hQ] using (cornerProjection d S).2.1
  have hp : d.p S ≠ 0 := by
    obtain ⟨i, hi⟩ := hs
    let a : Diag r := fun j ↦ if j ∈ S then 1 else 0
    have hn : 1 ≤ ‖a‖ := by simpa [a, hi] using norm_le_pi_norm a i
    intro hz
    have hh := d.incl.norm_ge a
    change (1 - resetBound * h) * ‖a‖ ≤ ‖d.p S‖ at hh
    rw [hz, norm_zero] at hh
    exact (mul_pos (by linarith [d.distortion_le]) (by linarith)).not_ge hh
  have hn : Q.range ≠ ⊥ := by
    intro hz
    have hmem : d.p S ∈ Q.range := ⟨d.p S, hfix⟩
    rw [hz, Submodule.mem_bot] at hmem
    exact hp hmem
  have hid := (modifiedCorner d S hs).2.1
  obtain ⟨u, hu, hmove, hself⟩ := compressionUnit H hn
  specialize hself hid
  subst u
  obtain ⟨he, ha, hcomp⟩ := compressionAlgebra H hn _ hu hmove
  unfold Diagonal.diamond Diagonal.unit Diagonal.B
  change d.Q S = oneCluster ((d.modified S) (d.p S)) at hQ
  rw [hQ]
  refine ⟨?_, he, ?_⟩
  · rw [cornerD, mul_assoc]
    simpa only [add_zero] using ha
  intro x y
  have hr : 1 ≤ resetBound := le_max_left 1 _
  have hb : resetBound ≤ modFactor := by unfold modFactor; linarith
  have hconst :
      compressionComparison * (modFactor * h + 0) + 8 * (resetBound * h) ≤ cornerD * h := by
    unfold cornerD compressionComparison cornerFactor
    nlinarith [mul_le_mul_of_nonneg_right hb d.nonneg, d.distortion_nonneg]
  exact combineComparisons (hcomp x y) (d.modified_sub_le S x y) hconst
    (norm_nonneg x) (norm_nonneg y)

end AlmostIdempotent.N2
