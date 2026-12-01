/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.StateRepair

/-!
# Signed maps and repaired coordinate states for a diagonal model

## Implementation notes

The inverse is defined on all hermitians by first applying the spectral projection.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {n : ℕ} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}

/-- The diagonal range inclusion with self-adjoint codomain. -/
noncomputable def diagonalForward (v : (Fin n → ℝ) ≃ₗ[ℝ] rangeAlgebra Φ) :
    (Fin n → ℝ) →ₗ[ℝ] SA E where
  toFun x := ⟨v x, N1.range_sa _⟩
  map_add' x y := Subtype.ext (congrArg (fun z : rangeAlgebra Φ ↦ z.val) (v.map_add x y))
  map_smul' t x := Subtype.ext (congrArg (fun z : rangeAlgebra Φ ↦ z.val) (v.map_smul t x))

/-- The diagonal inverse on the range extended by the spectral projection. -/
noncomputable def diagonalInverse (v : (Fin n → ℝ) ≃ₗ[ℝ] rangeAlgebra Φ) :
    SA E →ₗ[ℝ] (Fin n → ℝ) := by
  let P : SA E →ₗ[ℝ] rangeAlgebra Φ :=
    { toFun := fun X ↦ ⟨spectralIdempotentSA Φ X, LinearMap.mem_range_self _ _⟩
      map_add' := fun _ _ ↦ Subtype.ext (map_add _ _ _)
      map_smul' := fun _ _ ↦ Subtype.ext (map_smul _ _ _) }
  exact v.symm.toLinearMap.comp P

/-- The diagonal range contains the unit throughout the convergence interval, including
the part above the smaller quantitative N1 threshold. -/
theorem diagonalRangeOne (h : Data Φ η) (hη : 0 ≤ η) (ht : η < 1 / 4) :
    (rangeOne Φ : Op E) = 1 := by
  let T := Φ.toContinuousLinearMap
  let d := T - T ^ 2
  have hd : 4 * ‖d‖ < 1 := by
    have hh := N1.defect_norm_le (T := T) hη h.defect
    change 4 * ‖T - T ^ 2‖ < 1
    linarith
  have hT : T 1 = 1 := h.unital
  have hd₁ : d 1 = 0 := by
    change T 1 - T (T 1) = 0
    simp [hT]
  have hS : N1.binomialSum d 1 = 1 := by
    change (ContinuousLinearMap.apply ℂ (Op E) 1) (N1.binomialSum d) = 1
    rw [N1.binomialSum, (ContinuousLinearMap.apply ℂ (Op E) 1).map_tsum
      (N1.summable_norm_binomial hd).of_norm, tsum_eq_single 0]
    · simp
    · intro k hk
      obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hk
      change ((Nat.choose _ _ : ℂ) • d ^ (k + 1)) 1 = 0
      rw [pow_succ, smul_apply, mul_apply_eq_comp,
        hd₁, map_zero, smul_zero]
  have hP : spectralIdempotent Φ 1 = 1 := by
    change ((2⁻¹ : ℂ) • (1 + ((2 : ℕ) • T - 1) * N1.binomialSum d)) 1 = 1
    simp only [smul_apply, add_apply,
      one_apply_eq_self, mul_apply_eq_comp, hS,
      sub_apply, two_smul, hT, add_sub_cancel_right]
    rw [← two_smul ℂ, smul_smul]
    norm_num
  change hermPart (spectralIdempotent Φ (hermPart 1)) = 1
  have h₁ : hermPart (1 : Op E) = 1 := N1.hermPart_eq_self (IsSelfAdjoint.one _)
  rw [h₁, hP, h₁]

/-- The signed maps compose to the projection in one order and the identity in the other. -/
theorem diagonalIdentities (h : N1.Hypotheses Φ η) (v : (Fin n → ℝ) ≃ₗ[ℝ] rangeAlgebra Φ) :
    (∀ X, (diagonalForward v (diagonalInverse v X) : Op E) = spectralIdempotent Φ X) ∧
    ∀ x, diagonalInverse v (diagonalForward v x) = x := by
  have hproj (X : SA E) : (diagonalForward v (diagonalInverse v X) : Op E) =
      spectralIdempotent Φ X := by
    let y : rangeAlgebra Φ := ⟨spectralIdempotentSA Φ X, LinearMap.mem_range_self _ _⟩
    change (v (v.symm y) : Op E) = _
    rw [v.apply_symm_apply]
    exact N1.projectionSA_eq h X X.property
  refine ⟨hproj, fun x ↦ v.injective (Subtype.ext ?_)⟩
  exact (hproj (diagonalForward v x)).trans (N1.range_fixed h (v x))

/-- The inverse leg has norm at most one plus five times the diagonal repair error. -/
theorem diagonalInverseBound (h : N1.Hypotheses Φ η) (hδ : 0 ≤ δ) (ht : η + δ < 1 / 32)
    (v : (Fin n → ℝ) ≃ₗ[ℝ] rangeAlgebra Φ)
    (hv : IsApproxIncl δ (· * ·) 1 (fun a b ↦ rangeMul Φ a b) (rangeOne Φ) v.toLinearMap)
    (X : SA E) : ‖diagonalInverse v X‖ ≤ (1 + 5 * (η + δ)) * ‖X‖ := by
  have hη := h.nonneg
  apply le_of_mul_le_mul_left _ (show 0 < 1 - δ by linarith)
  have he := N1.projection_sub_le h (X : Op E) X.property
  have hn := h.positive.norm_map_le_of_isSelfAdjoint h.unital X.property
  have hproj := (diagonalIdentities h v).1 X
  have hcoef : 1 + 4 * η ≤ (1 - δ) * (1 + 5 * (η + δ)) := by
    nlinarith [mul_nonneg (show 0 ≤ 1 / 32 - δ by linarith) (add_nonneg hη hδ)]
  calc
    _ ≤ ‖(diagonalForward v (diagonalInverse v X) : Op E)‖ := hv.norm_ge _
    _ = ‖spectralIdempotent Φ X‖ := congrArg norm hproj
    _ ≤ ‖spectralIdempotent Φ X - Φ X‖ + ‖Φ X‖ := norm_le_norm_sub_add _ _
    _ ≤ (1 + 4 * η) * ‖X‖ := by
      change _ ≤ (1 + 4 * η) * ‖(X : Op E)‖
      unfold N1.spectralConst at he
      nlinarith only [he, hn]
    _ ≤ _ := by rw [← mul_assoc]; exact mul_le_mul_of_nonneg_right hcoef (norm_nonneg _)

/-- Apply scalar state repair separately to each coordinate of the signed inverse. -/
theorem diagonalDecoder (h : N1.Hypotheses Φ η) (hδ : 0 ≤ δ) (ht : η + δ < 1 / 32)
    (v : (Fin n → ℝ) ≃ₗ[ℝ] rangeAlgebra Φ)
    (hv : IsApproxIncl δ (· * ·) 1 (fun a b ↦ rangeMul Φ a b) (rangeOne Φ) v.toLinearMap) :
    ∃ T : SA E →ₗ[ℝ] (Fin n → ℝ), (∀ X, 0 ≤ X → 0 ≤ T X) ∧ T 1 = 1 ∧
      Close (5 * (η + δ)) T (diagonalInverse v) := by
  classical
  have hη := h.nonneg
  have hu : diagonalForward v 1 = 1 := Subtype.ext
    ((congrArg Subtype.val hv.map_unit).trans (N1.range_one_coe h))
  have hI := (diagonalIdentities h v).2 1
  rw [hu] at hI
  let f (i : Fin n) := (LinearMap.proj i).comp (diagonalInverse v)
  have hf (i : Fin n) : f i 1 = 1 := congrFun hI i
  have hb (i : Fin n) (X : SA E) : |f i X| ≤ (1 + 5 * (η + δ)) * ‖X‖ :=
    (norm_le_pi_norm (diagonalInverse v X) i).trans (diagonalInverseBound h hδ ht v hv X)
  choose g hgu hgp hgc using fun i ↦ stateRepair (f i) (hf i) (by positivity) (hb i)
  refine ⟨LinearMap.pi g, fun X hX i ↦ hgp i X hX, funext hgu, fun X ↦ ?_⟩
  exact (pi_norm_le_iff_of_nonneg (by positivity)).2 fun i ↦ hgc i X

end AlmostIdempotent.Factorization
