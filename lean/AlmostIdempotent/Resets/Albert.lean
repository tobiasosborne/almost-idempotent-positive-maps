/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.AlbertRotations
public import AlmostIdempotent.Resets.Averaging
public import AlmostIdempotent.Resets.Albert.Invariant
public import AlmostIdempotent.Resets.Albert.Haar
public import AlmostIdempotent.Resets.Albert.Hull
public import AlmostIdempotent.Resets.Albert.Word

/-!
# t2-albert-reset-structural 1–5

The output is the normalized cochain estimate used in the direct sum.

## Implementation notes

The correction for an orbit point depends on its rotation word. Passing to the
closed convex hull preserves the existence and bounds of the correction, so Haar
averaging only requires integrating the orbit of the bilinear map itself.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- Evaluation and the first variation at fixed inputs are linear in the cochain. -/
private noncomputable def evalAt (x y : Albert) : AlbertCochain →ₗ[ℝ] Albert where
  toFun C := C x y
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

/-- Linear functional on cochains that evaluates the six first-order terms. -/
private noncomputable def variationAt (x y : Albert) : AlbertCochain →ₗ[ℝ] Albert where
  toFun C := firstVariation C.toLinearMap₁₂ x y
  map_add' C F := by
    simp [firstVariation, mul_add, add_mul]; abel
  map_smul' t C := by
    simp [firstVariation, smul_sub, smul_add, smul_mul_assoc, mul_smul_comm]

/-- Haar averaging in the structural Albert argument (t2-albert-reset-structural 5.1). -/
theorem albertAverage : AverageEstimate
    {g : Albert ≃ₗ[ℝ] Albert | ∀ x y, g (x * y) = g x * g y} albertAverageCost := by
  intro B b D hb hD hs he hbn hdn
  let B' := B.mkContinuous₂ b hbn
  obtain ⟨C, hC, hCg⟩ := albertHaar B'
  obtain ⟨T, hTe, hTb, hTr⟩ := albertHull_correction B hC
    (t := 4 * albertAverageCost * b) (r := derivationFactor * albertAverageCost * D)
    (by unfold albertAverageCost; positivity) (by
      rintro F ⟨g, hg, hF⟩
      obtain ⟨T, hTe, hTb, hTr⟩ := albertOrbitCorrection B hb hD hs he hbn hdn g hg
      refine ⟨T, hTe, hTb, ?_⟩
      intro x y
      obtain ⟨x, rfl⟩ := g.surjective x
      obtain ⟨y, rfl⟩ := g.surjective y
      rw [hF, albertAut_norm g hg, albertAut_norm g hg]
      exact hTr x y)
  refine ⟨C.toLinearMap₁₂, T, hTe, hTb, hTr, ?_, ?_, ?_, ?_, hCg⟩
  · intro x y
    apply sub_eq_zero.mp
    apply norm_le_zero_iff.mp
    apply albertHull_test hC (evalAt x y - evalAt y x)
    rintro F ⟨g, hg, hF⟩
    obtain ⟨u, rfl⟩ := g.surjective x
    obtain ⟨v, rfl⟩ := g.surjective y
    change ‖F (g u) (g v) - F (g v) (g u)‖ ≤ 0
    rw [hF, hF]
    change ‖g (B u v) - g (B v u)‖ ≤ 0
    rw [hs u v, sub_self]
    exact (norm_zero (E := Albert)).le
  · intro x
    apply norm_le_zero_iff.mp
    apply albertHull_test hC (evalAt 1 x)
    rintro F ⟨g, hg, hF⟩
    obtain ⟨v, rfl⟩ := g.surjective x
    change ‖F 1 (g v)‖ ≤ 0
    rw [← albertAut_one g hg, hF]
    change ‖g (B 1 v)‖ ≤ 0
    rw [he, map_zero]
    exact (norm_zero (E := Albert)).le
  · intro x y
    apply albertHull_test hC (evalAt x y)
    rintro F ⟨g, hg, hF⟩
    obtain ⟨u, rfl⟩ := g.surjective x
    obtain ⟨v, rfl⟩ := g.surjective y
    change ‖F (g u) (g v)‖ ≤ b * ‖g u‖ * ‖g v‖
    rw [hF, albertAut_norm g hg, albertAut_norm g hg, albertAut_norm g hg]
    exact hbn u v
  · intro x y
    apply albertHull_test hC (variationAt x y)
    rintro F ⟨g, hg, hF⟩
    obtain ⟨u, rfl⟩ := g.surjective x
    obtain ⟨v, rfl⟩ := g.surjective y
    have hF' (a z : Albert) : F (g a) (g z) = g (B a z) := hF a z
    have hvar : variationAt (g u) (g v) F = g (firstVariation B u v) := by
      simp only [variationAt, LinearMap.coe_mk, AddHom.coe_mk, firstVariation,
        ContinuousLinearMap.toLinearMap₁₂_apply_apply_apply, ← hg, hF', map_add, map_sub]
    change ‖variationAt (g u) (g v) F‖ ≤ D * ‖g u‖ ^ 3 * ‖g v‖
    rw [hvar, albertAut_norm g hg, albertAut_norm g hg, albertAut_norm g hg]
    exact hdn u v

/-- Structural correction on the exceptional block (t2-albert-reset-structural 5). -/
theorem albertEstimate : LinearEstimate Albert albertK := by
  intro B b D hb hD hs he hbn hdn
  obtain ⟨C, T, hTe, hTb, hTd, hCs, hCe, hCb, hCd, hCg⟩ :=
    albertAverage B b D hb hD hs he hbn hdn
  obtain ⟨V, hVe, hVb, hVd⟩ := albertInvariantCorrection C hD hCs hCe hCb hCd hCg
  refine ⟨T - V, by simp [hTe, hVe], fun x ↦ ?_, fun x y ↦ ?_⟩
  · have h := (norm_sub_le (T x) (V x)).trans (add_le_add (hTb x) (hVb x))
    have scale (r s : ℝ) (hr : 0 ≤ r) (hs : 0 ≤ s) :
        4 * albertAverageCost * r * s + 2 * r * s ≤ albertK * r * s := by
      dsimp [albertAverageCost, albertK]
      nlinarith [mul_nonneg hr hs]
    exact h.trans (scale b ‖x‖ hb (norm_nonneg x))
  · have eq : B x y + (T - V) (x * y) - (T - V) x * y - x * (T - V) y =
        (B x y + coboundary T x y - C x y) + (C x y - coboundary V x y) := by
      simp only [coboundary, LinearMap.sub_apply, sub_mul, mul_sub]; abel
    rw [eq]
    have scale (r s t : ℝ) (hr : 0 ≤ r) (hs : 0 ≤ s) (ht : 0 ≤ t) :
        derivationFactor * albertAverageCost * r * s * t + 8 * r * s * t ≤ albertK * r * s * t := by
      dsimp [derivationFactor, albertAverageCost, albertK]
      nlinarith [mul_nonneg (mul_nonneg hr hs) ht]
    exact (norm_add_le _ _).trans ((add_le_add (hTd x y) (hVd x y)).trans
      (scale D ‖x‖ ‖y‖ hD (norm_nonneg x) (norm_nonneg y)))

end AlmostIdempotent.N2
