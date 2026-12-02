/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Corners

/-!
# Dimension comparison for a family of projections

The coordinate map and the sum map give injections in opposite directions.
Each injection follows from an error strictly smaller than the norm of the input.
-/

@[expose] public section

namespace AlmostIdempotent.N2.GridRank

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

omit [FiniteDimensional ℝ A] in
/-- An idempotent acts identically on its range. -/
theorem fixes_range (P : Module.End ℝ A) (hP : P ^ 2 = P) (x : P.range) :
    P x = x := by
  obtain ⟨y, hy⟩ := x.property
  rw [← hy]
  exact LinearMap.congr_fun (by simpa only [pow_two] using hP) y

/-- Dimension comparison for a row of projections. The sum followed by the target
projection is injective by the block estimates. The coordinate projections give an
injection in the opposite direction by the sum estimate. -/
theorem finrank_range_row {k : ℕ} (P : Module.End ℝ A) (Q : Fin k → Module.End ℝ A)
    {s : ℝ} (hs : 0 ≤ s) (hsmall : k * s < 1) (hs₁ : s < 1)
    (hP : P ^ 2 = P) (hQ : ∀ i, Q i ^ 2 = Q i)
    (hblock : ∀ i j x, ‖Q i (P (Q j x)) - (if i = j then Q j x else 0)‖ ≤ s * ‖x‖)
    (hsum : ∀ x, ‖P x - ∑ i, Q i x‖ ≤ s * ‖x‖) :
    Module.finrank ℝ P.range = ∑ i, Module.finrank ℝ (Q i).range := by
  classical
  let U := (i : Fin k) → (Q i).range
  let f : U →ₗ[ℝ] P.range := P.rangeRestrict.comp
    (∑ i, (Q i).range.subtype.comp (LinearMap.proj i))
  let g : P.range →ₗ[ℝ] U := LinearMap.pi fun i ↦ (Q i).rangeRestrict.comp P.range.subtype
  have hf : Function.Injective f := by
    apply LinearMap.ker_eq_bot.mp
    apply LinearMap.ker_eq_bot'.mpr
    intro x hx
    have hz : P (∑ j, (x j : A)) = 0 := by
      have hh := congrArg Subtype.val hx
      simpa [f, LinearMap.sum_apply, LinearMap.proj] using hh
    have he (i j : Fin k) :
        ‖Q i (P (x j)) - (if i = j then (x j : A) else 0)‖ ≤ s * ‖x j‖ := by
      change _ ≤ s * ‖(x j : A)‖
      simpa only [fixes_range _ (hQ j) (x j)] using hblock i j (x j)
    have hbound : ‖x‖ ≤ (k * s) * ‖x‖ := by
      apply (pi_norm_le_iff_of_nonneg (by positivity)).mpr
      intro i
      calc
        ‖x i‖ = ‖∑ j, (Q i (P (x j)) - (if i = j then (x j : A) else 0))‖ := by
          simp [Finset.sum_sub_distrib, ← map_sum, hz]
        _ ≤ ∑ j, s * ‖x j‖ := (norm_sum_le _ _).trans (Finset.sum_le_sum fun j _ ↦ he i j)
        _ ≤ ∑ _j : Fin k, s * ‖x‖ := Finset.sum_le_sum fun j _ ↦
          mul_le_mul_of_nonneg_left (norm_le_pi_norm x j) hs
        _ = _ := by simp [nsmul_eq_mul, mul_assoc]
    exact norm_eq_zero.mp (by nlinarith [norm_nonneg x])
  have hg : Function.Injective g := by
    apply LinearMap.ker_eq_bot.mp
    apply LinearMap.ker_eq_bot'.mpr
    intro x hx
    have hz (i : Fin k) : Q i x = 0 := congrArg (fun z : U ↦ (z i : A)) hx
    have hh := hsum (x : A)
    simp only [fixes_range _ hP x, hz, Finset.sum_const_zero, sub_zero] at hh
    apply Subtype.ext
    exact norm_eq_zero.mp (by nlinarith [norm_nonneg (x : A)])
  rw [← Module.finrank_pi_fintype]
  exact le_antisymm (LinearMap.finrank_le_finrank_of_injective hg)
    (LinearMap.finrank_le_finrank_of_injective hf)

include d in
omit [FiniteDimensional ℝ A] in
/-- The three-block error is small enough to invert both comparison maps. -/
theorem grid_small : 0 ≤ grid h ∧ 3 * grid h < 1 := by
  have hr : 0 ≤ resetBound := by rw [resetParameters.1]; norm_num [coordinateBound]
  have hD : 0 ≤ cornerD := by
    unfold cornerD cornerFactor modFactor
    positivity
  have ht : 0 ≤ grid h := by
    unfold grid t gridFactor
    have := d.nonneg
    positivity
  refine ⟨ht, ?_⟩
  have hh := d.small
  have hle : grid h ≤ grid (workingDefect n2Threshold) := by
    unfold grid gridFactor t
    gcongr
  have htest := (thresholdTests (ε := n2Threshold) (by unfold n2Threshold; positivity)
    le_rfl).2.2.2.2.2.2.1
  have htau : tau ≤ 1 := by
    unfold tau
    exact (min_le_left _ _).trans (by norm_num [splitRadius])
  unfold refineTest at htest
  linarith

end AlmostIdempotent.N2.GridRank
