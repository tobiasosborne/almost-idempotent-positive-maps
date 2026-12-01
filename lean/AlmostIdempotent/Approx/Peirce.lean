/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Spectral
public import AlmostIdempotent.Approx.EffectiveConstants

/-!
# Estimates at a single approximate idempotent (t2-peirce 1–3)

The three maps are real endomorphisms; bounds use the inherited Banach norm.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e p : A} {ε δ : ℝ}

/-- Hypotheses for the three-cluster calculation (t2-peirce 1). -/
structure PeirceInput (m : Product A) (e p : A) (ε δ : ℝ) : Prop where
  /-- Ambient defect. -/
  algebra : IsNormApproxJB ε m e
  /-- Exact ambient unit. -/
  unit : UnitAction m e
  /-- Size of the element. -/
  norm_le : ‖p‖ ≤ 2
  /-- Absolute idempotence defect. -/
  residual : ‖m p p - p‖ ≤ δ
  /-- Common spectral radius test. -/
  small : ε + δ ≤ peirceRadius

/-- Linearization at the approximate idempotent (t2-peirce 1). -/
theorem peircePolynomial (H : PeirceInput m e p ε δ) (x : A) :
    ‖(2 • (m p) ^ 3 - 3 • (m p) ^ 2 + m p) x‖ ≤ peirceCubic * (ε + δ) * ‖x‖ := by
  sorry

/-- Binomial summability for rounding the one-cluster Lagrange polynomial (t2-peirce 2).
The spectral projection is computed by the same series as the mixed projection. -/
theorem oneClusterSummable (H : PeirceInput m e p ε δ) :
    let T := LinearMap.toContinuousLinearMap (m p)
    let F := 2 • T ^ 2 - T
    Summable (fun k : ℕ ↦ (Nat.choose (2 * k) k : ℝ) • (F - F ^ 2) ^ k) := by
  sorry

/-- Complementarity and localization of the three spectral ranges (t2-peirce 2). -/
theorem peirceResolution (H : PeirceInput m e p ε δ) :
    let T := m p
    let P : Fin 3 → Module.End ℝ A := ![zeroCluster T, halfCluster T, oneCluster T]
    (∑ i, P i) = 1 ∧ ∀ i, Commute (P i) T ∧ (∀ j, P i * P j = if i = j then P i else 0) ∧
      ∀ x, ‖P i x‖ ≤ projectionBound * ‖x‖ ∧
        ‖T (P i x) - ((i.val : ℝ) / 2) • P i x‖ ≤ clusterResidual * (ε + δ) * ‖x‖ := by
  sorry

end AlmostIdempotent.N2
