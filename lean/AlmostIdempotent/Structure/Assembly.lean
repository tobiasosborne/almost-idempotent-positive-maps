/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Components
public import AlmostIdempotent.Structure.Assembly.MergeEstimates

/-!
# Binary assembly and root transfer (t2-effective 4.3 and QED)

Internal resets have ambient defect bound D h. At the root the defect drops to h.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- The projected sum gives a bijection when all cross links vanish (t2-effective 4.3). -/
theorem mergeModels (S T : Finset (Fin r)) (hs : S.Nonempty) (ht : T.Nonempty)
    (hd : Disjoint S T) (hz : ∀ i ∈ S, ∀ j ∈ T, ¬ d.Linked i j) (a b : ModelSpec)
    (ha : Recognized d S a (t h)) (hb : Recognized d T b (t h)) :
    Recognized d (S ∪ T) (joinSpec a b) (mergeTest * grid h) := by
  obtain ⟨u, hu⟩ := ha
  obtain ⟨v, hv⟩ := hb
  obtain ⟨f, hf, hfm⟩ := joinModelCoords a b
  let G := projectedSum d u.toLinearMap v.toLinearMap
  let w := G.comp f.symm.toLinearEquiv.toLinearMap
  have hwapp (z) : w z = projectedSum d u.toLinearMap v.toLinearMap (f.symm z) := rfl
  have hw : w 1 = d.unit (S ∪ T) := by
    change G (f.symm 1) = _
    rw [show f.symm 1 = 1 from f.injective (by simpa using hf.symm)]
    exact projectedSumUnit d hd _ _ hu.map_unit hv.map_unit
  have hprod (x y) : ‖d.diamond (S ∪ T) (w x) (w y) - w (x * y)‖ ≤
      1000 * grid h * ‖x‖ * ‖y‖ := by
    have H := mergeProduct d _ _ hs ht hd hu hv (f.symm x) (f.symm y)
    have hmul : f.symm x * f.symm y = f.symm (x * y) := f.injective (by simp [hfm])
    simpa only [hwapp, hmul, f.symm.norm_map] using H
  have hl (x) (hx : ‖x‖ = 1) : 1 / 640 ≤ ‖w x‖ :=
    mergeNormLower d _ _ hd hu hv (f.symm x) (by rwa [f.symm.norm_map])
  obtain ⟨hC, _, _⟩ := cornerAlgebra d (S ∪ T) (hs.mono Finset.subset_union_left)
  have hg := (cornerScalesNonneg d).2.1
  have hg' := (cornerInputBounds d).2.2.2.1
  have hτ : tau ≤ 1 / 4 := min_le_left _ _
  have hR : 1 ≤ resetBound := le_max_left _ _
  have hD : 0 ≤ cornerD := by unfold cornerD cornerFactor modFactor; linarith
  have hc := mul_nonneg hD d.nonneg
  have hcg : cornerD * h ≤ grid h := by
    have H : cornerD * h ≤ t h := by rw [t, mul_assoc]; exact le_mul_of_one_le_left hc hR
    exact H.trans (le_mul_of_one_le_left (hc.trans H) (by norm_num [gridFactor]))
  unfold mergeTest at hg' ⊢
  have hsml : cornerD * h ≤ 1 / 4 := by linarith
  have H := projectionNormTest hC hsml (by positivity : 0 ≤ 1000 * grid h)
    (by norm_num : (0 : ℝ) < 1 / 640) w hw hprod (spectralSigns _) (fun x hx ↦ by
      obtain ⟨p, hp, _, hxp⟩ := spectralAtom _ x hx
      exact ⟨p, hp, hxp, hl p hp⟩)
  have hlow : 1 - 10 ^ 6 * grid h ≤ (1 - 1000 * grid h / (1 / 640)) / (1 + cornerD * h) := by
    apply (le_div_iff₀ (by linarith)).2
    nlinarith [mul_nonneg hg hc]
  have hupp : Real.sqrt ((1 + cornerD * h + 1000 * grid h) / (1 - cornerD * h)) ≤
      1 + 10 ^ 6 * grid h := by
    apply Real.sqrt_le_iff.mpr
    refine ⟨by positivity, (div_le_iff₀ (by linarith)).2 ?_⟩
    nlinarith [mul_nonneg (sq_nonneg (grid h)) (show 0 ≤ 1 - cornerD * h by linarith),
      mul_nonneg hg (show 0 ≤ 1 / 2 - cornerD * h by linarith)]
  have hw' : IsApproxIncl (10 ^ 6 * grid h) (· * ·) 1
      (fun x y ↦ d.diamond (S ∪ T) x y) (d.unit (S ∪ T)) w :=
    ⟨hw, fun x ↦ (mul_le_mul_of_nonneg_right hlow (norm_nonneg x)).trans (H x).1,
      fun x ↦ (H x).2.trans (mul_le_mul_of_nonneg_right hupp (norm_nonneg x)),
      fun x y ↦ (hprod x y).trans (by gcongr; norm_num)⟩
  have hinj : Function.Injective w := (injective_iff_map_eq_zero _).2 fun x hx ↦ by
    have H' := hw'.norm_ge x
    rw [hx, norm_zero] at H'
    exact norm_le_zero_iff.mp (nonpos_of_mul_nonpos_right H' (by linarith))
  let := u.symm.finiteDimensional
  let := v.symm.finiteDimensional
  let := f.toLinearEquiv.finiteDimensional
  have hdim := (gridDimensions d S T ∅ hd (by simp) (by simp)).1
  rw [mixedDimZero d S T hd hz, add_zero] at hdim
  have hdim' : Module.finrank ℝ (JBModel (joinSpec a b)) = Module.finrank ℝ (d.B (S ∪ T)) := by
    rw [← f.toLinearEquiv.finrank_eq, Module.finrank_prod, u.finrank_eq, v.finrank_eq, hdim]
  exact ⟨w.linearEquivOfInjective hinj hdim', hw'⟩

/-- Peel off one equivalence class inside the support and merge it with the remainder. -/
private theorem assembleSupport (hm : d.Maximal) (S : Finset (Fin r)) (hs : S.Nonempty) :
    ∃ s : ModelSpec, Recognized d S s (t h) := by
  classical
  obtain ⟨i, hi⟩ := hs
  have he := linkEquivalence d hm
  let C := S.filter (d.Linked i)
  have hc : C.Nonempty := ⟨i, Finset.mem_filter.mpr ⟨hi, he.refl i⟩⟩
  have hsub : C ⊆ S := Finset.filter_subset _ _
  have hcl : Clique d C := fun _ ha _ hb ↦
    he.trans (he.symm (Finset.mem_filter.mp ha).2) (Finset.mem_filter.mp hb).2
  obtain ⟨a, ha⟩ := componentModel d hm C hc hcl
  by_cases hn : (S \ C).Nonempty
  · obtain ⟨b, hb⟩ := assembleSupport hm (S \ C) hn
    have hz (j) (hj : j ∈ C) (k) (hk : k ∈ S \ C) (hl : d.Linked j k) : False :=
      (Finset.mem_sdiff.mp hk).2 (Finset.mem_filter.mpr
        ⟨(Finset.mem_sdiff.mp hk).1, he.trans (Finset.mem_filter.mp hj).2 hl⟩)
    have H := mergeModels d C (S \ C) hc hn disjoint_sdiff_self_right hz a b ha hb
    rw [Finset.union_sdiff_of_subset hsub] at H
    exact ⟨_, resetCorner d ⟨i, hi⟩ H
      (mul_nonneg (by norm_num [mergeTest]) (cornerScalesNonneg d).2.1)
      (cornerInputBounds d).2.2.2.1⟩
  · have hCS : C = S := Finset.Subset.antisymm hsub (by
      intro k hk
      by_contra h
      exact hn ⟨k, Finset.mem_sdiff.mpr ⟨hk, h⟩⟩)
    exact ⟨a, hCS ▸ ha⟩
termination_by S.card
decreasing_by exact Finset.card_lt_card (Finset.sdiff_ssubset hsub hc)

/-- Induct over the partition by link equivalence, resetting after each merge
(t2-assembly 2, t2-effective QED). -/
theorem assembleComponents (hm : d.Maximal) (hr : 0 < r) :
    ∃ s : ModelSpec, Recognized d Finset.univ s (t h) := by
  exact assembleSupport d hm _ ⟨⟨0, hr⟩, Finset.mem_univ _⟩

/-- Transfer the full range of the identity to the ambient space and reset at defect h
(t2-assembly 2 QED). -/
theorem rootReset (hr : 0 < r) (s : ModelSpec) (hv : Recognized d Finset.univ s (t h)) :
    Models (JBModel s) (resetConstB * h) m e := by
  let U : Finset (Fin r) := Finset.univ
  have hU : U.Nonempty := ⟨⟨0, hr⟩, Finset.mem_univ _⟩
  have hQ : d.Q U = 1 := by simp [Diagonal.Q, hU.ne_empty, U]
  have hp : d.p U = e := by simpa [Diagonal.p, U, Pi.one_def] using d.incl.map_unit
  have hunit : (d.unit U : A) = e := by
    change d.Q U (d.p U) = e
    simp only [hQ, hp, one_apply_eq_self]
  have hmod : d.modified U = m := by simp [Diagonal.modified, Diagonal.functional, U]
  have hprod (x y : d.B U) : (compress (d.Q U) (d.modified U) x y : A) = m x y := by
    change d.Q U (d.modified U x y) = m x y
    simp only [hQ, hmod, one_apply_eq_self]
  have hu : compress (d.Q U) (d.modified U) (d.unit U) = 1 := by
    apply LinearMap.ext
    intro x
    apply Subtype.ext
    simp only [hprod, hunit, d.exactUnit x, one_apply_eq_self]
  have hdia (x y : d.B U) : (d.diamond U x y : A) = m x y := by
    unfold Diagonal.diamond unitalize
    simp [LinearMap.compr₂_apply, hu, hprod]
  let f : d.B U ≃ₗ[ℝ] A := LinearEquiv.ofBijective (d.B U).subtype
    ⟨Subtype.val_injective, fun x ↦ ⟨⟨x, ⟨x, by simp only [hQ, one_apply_eq_self]⟩⟩, rfl⟩⟩
  obtain ⟨v, hvi⟩ := hv
  have H : IsApproxIncl (t h) (· * ·) 1 (fun x y ↦ m x y) e (v.trans f).toLinearMap := by
    refine ⟨?_, hvi.norm_ge, hvi.norm_le, ?_⟩
    · change (v 1 : A) = e
      exact (congrArg Subtype.val hvi.map_unit).trans hunit
    · intro x y
      change ‖m (v x) (v y) - (v (x * y) : A)‖ ≤ _
      rw [← hdia]
      exact hvi.map_mul x y
  obtain ⟨w, hw, _⟩ := bijectiveReset d.algebra s _ H
    ((cornerInputBounds d).2.2.2.2.trans diagonalTolerance.2.2.1) (cornerScalesNonneg d).1
  exact ⟨w, hw⟩

/-- Restore the original norm coordinates, product and unit (t2-assembly 3). -/
theorem restoreOriginal {ε : ℝ} (ha : IsNormApproxJB ε m e) (hs : ε ≤ unitRadius)
    (s : ModelSpec) (hv : Models (JBModel s) (resetConstB * (workingDefect ε))
      (workingMul m e) (workingUnit e)) :
    Models (JBModel s) (2 * (resetConstB * (workingDefect ε) + ε)) m e := by
  obtain ⟨v, hvi⟩ := hv
  let ρ := resetConstB * workingDefect ε
  have heps := (abs_nonneg _).trans ha.norm_unit
  have hρ : 0 ≤ ρ := by dsimp only [ρ]; unfold resetConstB workingDefect workFactor; positivity
  have ⟨hal, hau⟩ := abs_le.mp ha.norm_unit
  have hε : ε ≤ 1 / 8 := hs
  have hpos : 0 < ‖e‖ := by linarith
  let f := v.trans (LinearEquiv.smulOfUnit (M := A) (Units.mk0 ‖e‖ hpos.ne'))
  have hf (x) : f x = ‖e‖ • v x := rfl
  have hn (x) : ‖f x‖ = ‖e‖ * ‖v x‖ := by rw [hf, norm_smul, Real.norm_of_nonneg (norm_nonneg e)]
  have hi : IsUnit (m e) := by
    rw [LinearMap.isUnit_iff_ker_eq_bot, LinearMap.ker_eq_bot]
    apply (injective_iff_map_eq_zero _).2
    intro z hz
    have H := ha.unit z
    rw [hz, zero_sub, norm_neg] at H
    apply norm_le_zero_iff.mp
    nlinarith [mul_nonneg (by linarith : 0 ≤ 1 / 8 - ε) (norm_nonneg z)]
  have hcancel (x y : A) : m e (workingMul m e x y) = ‖e‖ • m x y := by
    change m e (‖e‖ • Ring.inverse (m e) (m x y)) = _
    rw [map_smul]
    exact congrArg (‖e‖ • ·) (DFunLike.congr_fun (Ring.mul_inverse_cancel _ hi) (m x y))
  have hl (z : A) : ‖m e z‖ ≤ (1 + ε) * ‖z‖ := by
    calc
      _ ≤ ‖m e z - z‖ + ‖z‖ := by linarith [norm_sub_norm_le (m e z) z]
      _ ≤ _ := by linarith [ha.unit z]
  refine ⟨f, ?_, ?_, ?_, ?_⟩
  · change f 1 = e
    rw [hf, show v 1 = workingUnit e from hvi.map_unit, workingUnit, smul_smul,
      mul_inv_cancel₀ hpos.ne', one_smul]
  · intro x
    change (1 - 2 * (ρ + ε)) * ‖x‖ ≤ ‖f x‖
    rw [hn]
    have H := hvi.norm_ge x
    change (1 - ρ) * ‖x‖ ≤ ‖v x‖ at H
    calc
      _ ≤ (‖e‖ * (1 - ρ)) * ‖x‖ := by
        apply mul_le_mul_of_nonneg_right _ (norm_nonneg _)
        nlinarith [mul_nonneg (by linarith : 0 ≤ 2 - ‖e‖) hρ]
      _ ≤ _ := by rw [mul_assoc]; gcongr
  · intro x
    change ‖f x‖ ≤ (1 + 2 * (ρ + ε)) * ‖x‖
    rw [hn]
    calc
      _ ≤ ‖e‖ * ((1 + ρ) * ‖x‖) := mul_le_mul_of_nonneg_left (hvi.norm_le x) hpos.le
      _ ≤ _ := by
        rw [← mul_assoc]
        apply mul_le_mul_of_nonneg_right _ (norm_nonneg _)
        nlinarith [mul_nonneg (by linarith : 0 ≤ 2 - ‖e‖) hρ]
  · intro x y
    let z := v (x * y)
    let err := workingMul m e (v x) (v y) - z
    have H : m (f x) (f y) - f (x * y) = ‖e‖ • (m e err + (m e z - z)) := by
      simp [hf, err, hcancel, z, smul_sub]
    change ‖m (f x) (f y) - f (x * y)‖ ≤ _
    rw [H, norm_smul, Real.norm_of_nonneg hpos.le]
    have hZ : ‖z‖ ≤ (1 + ρ) * (‖x‖ * ‖y‖) :=
      (hvi.norm_le _).trans (mul_le_mul_of_nonneg_left (modelMulLe s x y) (by linarith))
    calc
      _ ≤ ‖e‖ * ((1 + ε) * (ρ * ‖x‖ * ‖y‖) + ε * ((1 + ρ) * (‖x‖ * ‖y‖))) := by
        apply mul_le_mul_of_nonneg_left _ hpos.le
        exact (norm_add_le _ _).trans (add_le_add
          ((hl err).trans (mul_le_mul_of_nonneg_left (hvi.map_mul x y) (by linarith)))
          ((ha.unit z).trans (mul_le_mul_of_nonneg_left hZ heps)))
      _ = (‖e‖ * (1 + 2 * ε) * ρ + ‖e‖ * ε) * ‖x‖ * ‖y‖ := by ring
      _ ≤ _ := by
        apply mul_le_mul_of_nonneg_right _ (norm_nonneg y)
        apply mul_le_mul_of_nonneg_right _ (norm_nonneg x)
        have hcoeff : ‖e‖ * (1 + 2 * ε) ≤ 2 :=
          (mul_le_mul (by linarith : ‖e‖ ≤ 9 / 8) (by linarith : 1 + 2 * ε ≤ 5 / 4)
            (by linarith) (by norm_num)).trans (by norm_num)
        change _ ≤ 2 * (ρ + ε)
        nlinarith [mul_le_mul_of_nonneg_right hcoeff hρ,
          mul_nonneg (by linarith : 0 ≤ 2 - ‖e‖) heps]

end AlmostIdempotent.N2
