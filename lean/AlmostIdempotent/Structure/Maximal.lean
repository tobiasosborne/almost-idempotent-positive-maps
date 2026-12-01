/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Maximal.Refinement

/-!
# Maximal diagonal and refinement (t2-uniformity 5, t2-effective 4.2)

The first step uses dimension as a bound on eligible sizes.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

omit [FiniteDimensional ℝ A] in
/-- At one coordinate, evaluation followed by scalar multiplication by the unit is exact. -/
private theorem unitLineEligible (hu : UnitAction m e) (hn : ‖e‖ = 1) :
    ∃ v : Diag 1 →ₗ[ℝ] A, IsApproxIncl tau (· * ·) 1 (fun x y ↦ m x y) e v := by
  let v : Diag 1 →ₗ[ℝ] A := (LinearMap.proj (R := ℝ) (φ := fun _ : Fin 1 ↦ ℝ) 0).smulRight e
  have hn' (x : Diag 1) : ‖v x‖ = ‖x‖ := by
    change ‖x 0 • e‖ = ‖x‖
    have hx : (fun _ : Fin 1 ↦ x 0) = x := funext fun i ↦ congrArg x (Subsingleton.elim _ i)
    rw [norm_smul, hn, mul_one, ← pi_norm_const (ι := Fin 1) (x 0), hx]
  refine ⟨v, ?_, ?_, ?_, ?_⟩
  · change (1 : ℝ) • e = e
    simp
  · intro x
    rw [hn']
    nlinarith [mul_nonneg diagonalTolerance.1 (norm_nonneg x)]
  · intro x
    rw [hn']
    nlinarith [mul_nonneg diagonalTolerance.1 (norm_nonneg x)]
  · intro x y
    change ‖m (x 0 • e) (y 0 • e) - (x 0 * y 0) • e‖ ≤ _
    simpa [hu e, smul_smul, mul_comm (y 0) (x 0)] using
      mul_nonneg (mul_nonneg diagonalTolerance.1 (norm_nonneg x)) (norm_nonneg y)

/-- Choose and reset a largest eligible diagonal (t2-uniformity 5). -/
theorem maximalDiagonal (ha : IsNormApproxJB h m e) (hu : UnitAction m e) (hn : ‖e‖ = 1)
    (hh : 0 ≤ h) (hs : h ≤ workingDefect n2Threshold) :
    ∃ (r : ℕ) (d : Diagonal m e h r), 0 < r ∧ d.Maximal := by
  classical
  let Eligible (k : ℕ) := ∃ v : Diag k →ₗ[ℝ] A,
    IsApproxIncl tau (· * ·) 1 (fun x y ↦ m x y) e v
  have hbound {k : ℕ} (hk : Eligible k) : k ≤ Module.finrank ℝ A := by
    obtain ⟨v, hv⟩ := hk
    have hinj : Function.Injective v := (injective_iff_map_eq_zero _).2 fun x hx ↦ by
      have hl := hv.norm_ge x
      rw [hx, norm_zero] at hl
      exact norm_le_zero_iff.mp (nonpos_of_mul_nonpos_right hl
        (sub_pos.mpr diagonalTolerance.2.2.2))
    simpa [Diag] using LinearMap.finrank_le_finrank_of_injective hinj
  have h1 : Eligible 1 := unitLineEligible hu hn
  let r := Nat.findGreatest Eligible (Module.finrank ℝ A)
  obtain ⟨v, hv⟩ := Nat.findGreatest_spec (hbound h1) h1
  obtain ⟨w, hw, hwe, _⟩ := coordinateReset ha
    ⟨fun x ↦ ⟨hv.norm_ge x, hv.norm_le x⟩, hv.map_mul⟩ diagonalTolerance.1
    diagonalTolerance.2.1
  refine ⟨r, ⟨w, ?_, ha, hu, hn, hh, hs⟩, Nat.le_findGreatest (hbound h1) h1, ?_⟩
  · rw [resetParameters.1]
    exact ⟨hwe hv.map_unit, fun x ↦ (hw.1 x).1, fun x ↦ (hw.1 x).2, hw.2⟩
  · intro k u hu'
    have hk : Eligible k := ⟨u, hu'⟩
    exact Nat.le_findGreatest (hbound hk) hk

/-- Splitting a nonscalar singleton contradicts maximality (t2-effective 4.2). -/
theorem scalarSingleton (hmax : d.Maximal) (i : Fin r) :
    d.B {i} = Submodule.span ℝ {d.p {i}} := by
  have hD : cornerD * h ≤ splitRadius := by
    exact (cornerThresholds d).2.1.trans (by norm_num [peirceRadius, splitRadius])
  have hfix := (cornerProjection d {i}).2.1
  have ⟨hA, hunit, _⟩ := cornerAlgebra d {i} (Finset.singleton_nonempty i)
  have hn : d.p {i} ≠ 0 := by
    intro hz
    have hzero : d.unit {i} = 0 := Subtype.ext (hfix.trans hz)
    have H := hA.norm_unit
    rw [hzero, norm_zero] at H
    norm_num at H
    unfold splitRadius at hD
    linarith
  by_contra hne
  have hdim : 1 < Module.finrank ℝ (d.B {i}) := by
    by_contra! hle
    apply hne
    symm
    apply Submodule.eq_of_le_of_finrank_le
    · exact Submodule.span_le.mpr (Set.singleton_subset_iff.mpr ⟨_, hfix⟩)
    · rwa [finrank_span_singleton hn]
  obtain ⟨u, v, _, _, hs, hsq, _, _, hnorm⟩ := splitUnit hA hunit hD hdim
  obtain ⟨w, hw⟩ := splitEligible d i u v hs hsq hnorm
  exact (Nat.not_succ_le_self r) (hmax _ w hw)

end AlmostIdempotent.N2
