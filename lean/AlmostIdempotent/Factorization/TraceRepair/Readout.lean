/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.TraceRepair.BlockDuality

/-!
# Reconstructing a small coordinate from its trace pairing

## Implementation notes

The only coordinate-specific facts are finite-dimensional duality, testing positivity on
squares, and the factor of two from the normalized trace at a primitive projection.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}
variable {B : Type*} [NormedAddCommGroup B] [NormedSpace ℝ B] [Mul B]

/-- A positive trace readout on the model range yields the final ambient decoder after
precomposition with the input map. The two errors are evaluated at different arguments. -/
private theorem localDecoder_of_readout {B : Type*} [NormedAddCommGroup B] [NormedSpace ℝ B] [Mul B]
    (h : Small v η δ) (p : Signed v) (get : JBModel s → B) (W : SA E →ₗ[ℝ] B)
    (hp : DecPos W) (hn : ∀ X, ‖W X‖ ≤ 6 * ‖X‖)
    (hw : Close (604 * budget η δ) (fun y ↦ W (p.D y)) get) :
    LocalDecoder h.data p get (2000 * budget η δ) := by
  refine ⟨W, hp, fun X ↦ ?_⟩
  let t := budget η δ
  have ht : 0 ≤ t := h.delta_nonneg.trans h.delta_le_budget
  have hr : rho η ≤ t := by dsimp [t, budget]; linarith [h.eta_nonneg, h.delta_nonneg]
  have ht' : 1 + 2 * t ≤ 2 := by
    have hu : t ≤ 1 / 2 := h.small.trans (by norm_num [normalizeThreshold, sandwichConst])
    linarith
  obtain ⟨_, _, _, hP, _, hT⟩ := signedBounds h p
  let X' := onSA h.data.positive X
  have e₁ : ‖W X' - W (p.D (p.T X))‖ ≤ 6 * (t * ‖X‖) := by
    rw [← map_sub]
    refine (hn _).trans (mul_le_mul_of_nonneg_left ?_ (by norm_num : (0 : ℝ) ≤ 6))
    rw [norm_sub_rev]
    exact (hP X).trans (mul_le_mul_of_nonneg_right hr (norm_nonneg X))
  have e₂ := (hw (p.T X)).trans (mul_le_mul_of_nonneg_left
    ((hT X).trans (mul_le_mul_of_nonneg_right ht' (norm_nonneg X))) (by positivity))
  exact (norm_sub_le_norm_sub_add_norm_sub _ (W (p.D (p.T X))) _).trans (by
    change _ ≤ 2000 * t * ‖X‖
    linarith only [e₁, e₂, mul_nonneg ht (norm_nonneg X)])

/-- The sandwich pairing, with the density on both sides of the encoder, is bilinear. -/
private noncomputable def sandwichPairing (d : Op E) (D : B →ₗ[ℝ] SA E) :
    SA E →ₗ[ℝ] Module.Dual ℝ B where
  toFun X := {
    toFun := fun b ↦ ContinuousLinearMap.reTraceLinear (CFC.sqrt d * (D b).val * CFC.sqrt d * X.val)
    map_add' := fun a b ↦ by simp [mul_add, add_mul]
    map_smul' := fun t b ↦ by simp [Algebra.mul_smul_comm, Algebra.smul_mul_assoc] }
  map_add' X Y := by ext b; simp [mul_add]
  map_smul' t X := by ext b; simp [Algebra.mul_smul_comm]

/-- Trace duality turns a positive local encoder into a decoder through the original map. -/
theorem BlockTraceDual.localDecoder {ins : B → JBModel s} {get : JBModel s → B}
    (c : BlockTraceDual ins get) (h : Small v η δ) (p : Signed v)
    (enc : LocalEncoder p ins (1 * budget η δ)) :
    LocalDecoder h.data p get (2000 * budget η δ) := by
  obtain ⟨D, hpD, he⟩ := enc
  obtain ⟨d, hd, hu, hc⟩ := densityRepair h p c.trace c.isState
  let W := c.pair.symm.toLinearMap.comp (sandwichPairing d D)
  let t := budget η δ
  have ht : 0 ≤ t := h.delta_nonneg.trans h.delta_le_budget
  have ht' : t ≤ 1 := h.small.trans (by norm_num [normalizeThreshold, sandwichConst])
  have herr (b : B) : ‖D b - p.D (ins b)‖ ≤ t * ‖b‖ := by simpa only [one_mul] using he b
  have hD (y : JBModel s) : ‖p.D y‖ ≤ 2 * ‖y‖ := ((signedBounds h p).2.2.2.2.1 y).trans
    (mul_le_mul_of_nonneg_right (by linarith [h.delta_lt]) (norm_nonneg y))
  have hv (X : SA E) (b : B) : c.pair (W X) b =
      realTrace (CFC.sqrt d * (D b).val * CFC.sqrt d * X.val) := by
    change c.pair (c.pair.symm _) b = _
    rw [c.pair.apply_symm_apply]
    rfl
  apply localDecoder_of_readout h p get W
  · intro X hX
    apply c.square_of_pair
    intro b
    rw [hv]
    exact trace_sandwich_nonneg _ _ (hpD b) hX
  · intro X
    have hn (b : B) : ‖D b‖ ≤ 3 * ‖b‖ := by
      linarith only [norm_sub_norm_le (D b) (p.D (ins b)), herr b, hD (ins b), c.norm_insert b,
        mul_le_mul_of_nonneg_right ht' (norm_nonneg b)]
    calc
      _ ≤ 2 * (3 * ‖X‖) := c.norm_of_pair _ _ (by positivity) fun b ↦ by
        rw [hv]
        apply (abs_trace_sandwich_le hd hu _ _).trans
        linarith only [mul_le_mul_of_nonneg_right (hn b) (norm_nonneg X)]
      _ = _ := by ring
  · intro y
    calc
      _ ≤ 2 * (302 * t * ‖y‖) := c.norm_of_pair _ _ (by positivity) fun b ↦ by
        rw [map_sub, LinearMap.sub_apply, hv, c.eval]
        let S := CFC.sqrt d
        let a := p.D (ins b)
        have hdist := abs_trace_sandwich_le hd hu (D b - a) (p.D y)
        change |ContinuousLinearMap.reTraceLinear (S * ((D b).val - a.val) * S * (p.D y).val)| ≤ _
          at hdist
        simp only [mul_sub, sub_mul, map_sub] at hdist
        have hpair := tracePair h p c.trace c.isState d hd hu hc (ins b) y
        refine (abs_sub_le _ (realTrace (S * a.val * S * (p.D y).val)) _).trans ?_
        change |realTrace (S * (D b).val * S * (p.D y).val) -
          realTrace (S * a.val * S * (p.D y).val)| ≤ _ at hdist
        unfold tracePairConst at hpair
        have e₁ := mul_le_mul (herr b) (hD y) (norm_nonneg _) (mul_nonneg ht (norm_nonneg b))
        have e₂ := mul_le_mul_of_nonneg_right
          (mul_le_mul_of_nonneg_left (c.norm_insert b)
            (mul_nonneg (by norm_num : (0 : ℝ) ≤ 300) ht))
          (norm_nonneg y)
        change _ ≤ 300 * t * ‖ins b‖ * ‖y‖ at hpair
        nlinarith only [hdist.trans e₁, hpair.trans e₂]
      _ = _ := by ring

end AlmostIdempotent.Factorization
