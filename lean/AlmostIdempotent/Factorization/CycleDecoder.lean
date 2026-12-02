/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Coordinates
public import AlmostIdempotent.Factorization.CycleReadout

/-!
# The phase-averaged quadratic-form decoder

## Implementation notes
Estimates are for one coordinate and hold on all inputs to the signed maps.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- The final precomposition costs at most the readout norm times the spectral error,
plus the model error times the norm of the signed decoder. -/
theorem Readout.localDecoder {B : Type*} [NormedAddCommGroup B] [NormedSpace ℝ B] [Mul B]
    {get : JBModel s → B} (h : Small v η δ) {p : Signed v}
    (hw : Readout p get (budget η δ)) :
    LocalDecoder h.data p get (blockDecodeConst * budget η δ) := by
  obtain ⟨W, hpos, hn, he⟩ := hw
  obtain ⟨_, _, _, hproj, _, ht⟩ := signedBounds h p
  have hρ : rho η ≤ budget η δ := by unfold budget; linarith [h.eta_nonneg, h.delta_nonneg]
  have hs := h.budget_nonneg
  have hsmall : 1 + 2 * budget η δ ≤ 2 := by
    have := h.small
    norm_num [normalizeThreshold, sandwichConst] at this
    linarith
  have hC : 0 ≤ (12 * sandwichConst + 12) * budget η δ :=
    mul_nonneg (by norm_num [sandwichConst]) hs
  refine ⟨W, hpos, fun X ↦ ?_⟩
  have hdist : ‖onSA h.data.positive X - p.D (p.T X)‖ ≤ budget η δ * ‖X‖ := by
    rw [norm_sub_rev]
    exact (hproj X).trans (mul_le_mul_of_nonneg_right hρ (norm_nonneg _))
  calc
    ‖W (onSA h.data.positive X) - get (p.T X)‖ ≤
        ‖W (onSA h.data.positive X) - W (p.D (p.T X))‖ +
        ‖W (p.D (p.T X)) - get (p.T X)‖ := norm_sub_le_norm_sub_add_norm_sub _ _ _
    _ ≤ readoutNorm * (budget η δ * ‖X‖) +
        ((12 * sandwichConst + 12) * budget η δ) * (2 * ‖X‖) := by
      rw [← map_sub]
      exact add_le_add ((hn _).trans (mul_le_mul_of_nonneg_left hdist (by norm_num [readoutNorm])))
        ((he _).trans (mul_le_mul_of_nonneg_left ((ht _).trans
          (mul_le_mul_of_nonneg_right hsmall (norm_nonneg _))) hC))
    _ ≤ blockDecodeConst * budget η δ * ‖X‖ := by
      calc
        _ = (readoutNorm + 2 * (12 * sandwichConst + 12)) * (budget η δ * ‖X‖) := by ring
        _ ≤ blockDecodeConst * (budget η δ * ‖X‖) :=
          mul_le_mul_of_nonneg_right (by norm_num [readoutNorm, blockDecodeConst, sandwichConst])
            (mul_nonneg hs (norm_nonneg _))
        _ = _ := (mul_assoc _ _ _).symm

/-- The phase-averaged quadratic-form decoder, t3-linear-general ⟨1⟩7, complex block. -/
theorem complexCycleDecoder (h : Small v η δ) (hs : s.albert = 0)
    (p : Signed v)
    (i : Fin s.complex.length) (hr : 3 ≤ s.complex.get i) :
    LocalDecoder h.data p (complexGet i) (blockDecodeConst * budget η δ) := by
  exact (complexReadout h hs p i hr).localDecoder h

/-- The phase-averaged quadratic-form decoder, t3-linear-general ⟨1⟩7, quaternion block. -/
theorem quaternionCycleDecoder (h : Small v η δ) (hs : s.albert = 0)
    (p : Signed v)
    (i : Fin s.quaternion.length) (hr : 3 ≤ s.quaternion.get i) :
    LocalDecoder h.data p (quaternionGet i) (blockDecodeConst * budget η δ) := by
  exact (quaternionReadout h hs p i hr).localDecoder h

end AlmostIdempotent.Factorization
