/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
public import AlmostIdempotent.Approx.EffectiveConstants
import Mathlib.Analysis.Normed.Operator.BoundedLinearMaps

/-!
# Compact minimization of the reset error

## Implementation notes

The candidates form a closed subset of a compact interval times a closed
operator-norm ball. The displacement condition leaves room for a correction
whenever the minimizing error is above the Newton floor.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Minimize the product error subject to a reserve of displacement proportional to the
remaining error. Compactness also covers the zero-defect limit. -/
theorem leastResetCandidate {J : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J]
    [FiniteDimensional ℝ J] [FiniteDimensional ℝ A] [Mul J] [One J]
    {ε δ : ℝ} {e : A} {m : Product A} (ha : IsNormApproxJB ε m e)
    (v : J →L[ℝ] A) (hv : IsApproxIncl δ (· * ·) 1 (fun x y ↦ m x y) e v.toLinearMap)
    (hδ : 0 ≤ δ) :
    let feasible := fun (b : ℝ) (W : J →L[ℝ] A) ↦
      b ∈ Set.Icc 0 δ ∧ W 1 = e ∧ ‖W - v‖ ≤ bijectiveMove * (δ - b) ∧
        ∀ x y, ‖m (W x) (W y) - W (x * y)‖ ≤ b * ‖x‖ * ‖y‖
    ∃ b W, feasible b W ∧ ∀ c U, feasible c U → b ≤ c := by
  let S : Set (ℝ × (J →L[ℝ] A)) := {p | p.1 ∈ Set.Icc 0 δ ∧ p.2 1 = e ∧
    ‖p.2 - v‖ ≤ bijectiveMove * (δ - p.1) ∧
    ∀ x y, ‖m (p.2 x) (p.2 y) - p.2 (x * y)‖ ≤ p.1 * ‖x‖ * ‖y‖}
  have hclosed : IsClosed S := by
    dsimp only [S]
    simp only [Set.ofPred_and, Set.ofPred_forall]
    refine IsClosed.inter ?_ (IsClosed.inter ?_ (IsClosed.inter ?_ ?_))
    · exact isClosed_Icc.preimage
        (show Continuous (Prod.fst : ℝ × (J →L[ℝ] A) → ℝ) from continuous_fst)
    · exact isClosed_eq (f := fun p : ℝ × (J →L[ℝ] A) ↦ p.2 1) (by fun_prop) continuous_const
    · exact isClosed_le (f := fun p : ℝ × (J →L[ℝ] A) ↦ ‖p.2 - v‖) (by fun_prop) (by fun_prop)
    · apply isClosed_iInter; intro x
      apply isClosed_iInter; intro y
      let F := m.mkContinuous₂ (1 + ε) ha.norm_mul_le
      have heval (a : J) : Continuous (fun p : ℝ × (J →L[ℝ] A) ↦ p.2 a) := by fun_prop
      exact isClosed_le ((F.continuous₂.comp₂ (heval x) (heval y)).sub (heval (x * y))).norm
        (by fun_prop)
  have hk : 0 ≤ bijectiveMove := by norm_num [bijectiveMove, sumK]
  have hs : IsCompact S := (isCompact_Icc.prod
      (isCompact_closedBall v (bijectiveMove * δ))).of_isClosed_subset hclosed (by
    rintro ⟨b, W⟩ ⟨hb, _, hmove, _⟩
    refine ⟨hb, Metric.mem_closedBall.mpr ?_⟩
    rw [dist_eq_norm]
    exact hmove.trans (mul_le_mul_of_nonneg_left (sub_le_self _ hb.1) hk))
  have hv' : (δ, v) ∈ S := ⟨⟨hδ, le_rfl⟩, hv.map_unit, by simp, hv.map_mul⟩
  obtain ⟨p, hp, hmin⟩ := hs.exists_isMinOn ⟨_, hv'⟩ continuous_fst.continuousOn
  exact ⟨p.1, p.2, hp, fun c U hc ↦ (isMinOn_iff.mp hmin) (c, U) hc⟩

end AlmostIdempotent.N2
