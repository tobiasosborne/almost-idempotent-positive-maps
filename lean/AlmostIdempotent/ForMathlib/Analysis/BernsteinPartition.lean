/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.SpecialFunctions.Bernstein
public import Mathlib.Topology.ContinuousMap.Compact
import Mathlib.Algebra.BigOperators.Field

/-!
# Bernstein partitions with prescribed first moment

## Implementation notes

Rescale the range to the unit interval. The Bernstein partition reproduces affine
functions exactly, and its approximation of their square converges uniformly.
-/

@[expose] public section

open Filter Topology
open scoped unitInterval

namespace bernstein

/-- Bernstein weights have first moment equal to the coordinate. -/
theorem firstMoment {n : ℕ} (hn : n ≠ 0) (x : I) :
    ∑ i : Fin (n + 1), (z i : ℝ) * bernstein n i x = (x : ℝ) := by
  have he := congrArg (Polynomial.aeval (x : ℝ)) (bernsteinPolynomial.sum_smul ℝ n)
  have he' : (∑ i : Fin (n + 1), (i : ℝ) * bernstein n i x) = (n : ℝ) * x := by
    simpa [Finset.sum_range, bernstein, Polynomial.toContinuousMapOn, Polynomial.toContinuousMap,
      nsmul_eq_mul] using he
  simp only [z, div_mul_eq_mul_div₀, ← Finset.sum_div, he']
  exact mul_div_cancel_left₀ _ (Nat.cast_ne_zero.mpr hn)

end bernstein

namespace ContinuousMap

/-- A finite continuous positive partition reproduces a real function exactly in first
moment and its square to arbitrary uniform accuracy in second moment. -/
theorem exists_partition_firstMoment {K : Type*} [TopologicalSpace K] [CompactSpace K]
    (g : C(K, ℝ)) {ε : ℝ} (hε : 0 < ε) :
    ∃ (n : ℕ) (f : Fin n → C(K, ℝ)) (c : Fin n → ℝ), (∀ i t, 0 ≤ f i t) ∧
      ∑ i, f i = 1 ∧ ∑ i, c i • f i = g ∧ ‖(∑ i, c i ^ 2 • f i) - g ^ 2‖ < ε := by
  let r := ‖g‖ + 1
  have hr : 0 < r := by dsimp [r]; positivity
  let u : C(K, I) := ⟨fun t => ⟨(g t + r) / (2 * r), by
    constructor
    · apply div_nonneg _ (by positivity)
      dsimp [r]
      linarith [g.neg_norm_le_apply t]
    · apply (div_le_one (by positivity)).2
      dsimp [r]
      linarith [g.apply_le_norm t]⟩, by fun_prop⟩
  let p (x : ℝ) := 2 * r * x - r
  let q : C(I, ℝ) := ⟨fun x => p x ^ 2, by dsimp [p]; fun_prop⟩
  have he (t : K) : p (u t) = g t := by
    change 2 * r * ((g t + r) / (2 * r)) - r = _
    field_simp
    ring
  have hlim := (Metric.tendsto_nhds.mp (bernsteinApproximation_uniform q)) ε hε
  obtain ⟨n, hn, hnpos⟩ := (hlim.and (eventually_gt_atTop 0)).exists
  have hap := (norm_lt_iff _ hε).1 (show ‖bernsteinApproximation n q - q‖ < ε by
    simpa [dist_eq_norm] using hn)
  refine ⟨n + 1, fun i => (bernstein n i).comp u, fun i => p (bernstein.z i),
    fun _ _ => bernstein_nonneg, ?_, ?_, (norm_lt_iff _ hε).2 fun t => ?_⟩
  · ext t
    simp [ContinuousMap.sum_apply, bernstein.probability]
  · ext t
    simp only [sum_apply, smul_apply, smul_eq_mul, comp_apply]
    rw [← he t]
    simp only [p, sub_mul, mul_assoc, Finset.sum_sub_distrib, ← Finset.mul_sum,
      bernstein.firstMoment hnpos.ne', bernstein.probability, mul_one]
  · have hb := hap (u t)
    simpa [bernsteinApproximation.apply, ContinuousMap.sum_apply, smul_eq_mul, q,
      he, mul_comm] using hb

end ContinuousMap
