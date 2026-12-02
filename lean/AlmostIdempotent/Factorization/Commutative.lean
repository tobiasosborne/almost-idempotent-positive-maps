/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.StateRepair
public import AlmostIdempotent.Factorization.Commutative.Normalize
public import AlmostIdempotent.Factorization.Commutative.Signed
public import AlmostIdempotent.Factorization.Commutative.Errors
public import AlmostIdempotent.ForMathlib.Analysis.SignAverage

/-!
# Repair in a supplied diagonal model

## Implementation notes
The signed encoder is tested on signs. The decoder is repaired one scalar state at a time.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
/-- Coefficient for a supplied ℓ∞ model, `t3-repair-comm` QED. -/
def diagonalRepairConst : ℝ := 84

/-- The bilinear discrepancy before averaging signs. -/
private theorem diagonalDiscrepancy {n : ℕ} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
    (h : N1.Hypotheses Φ η) (hδ : 0 ≤ δ) (ht : η + δ < 1 / 32)
    (v : (Fin n → ℝ) ≃ₗ[ℝ] rangeAlgebra Φ)
    (hv : IsApproxIncl δ (· * ·) 1 (fun a b ↦ rangeMul Φ a b) (rangeOne Φ) v.toLinearMap)
    (x y : Fin n → ℝ) :
    ‖Φ (N1.circ (v x : Op E) (v y)) - (v (x * y) : Op E)‖ ≤
      5 * (η + δ) * ‖x‖ * ‖y‖ := by
  let z := N1.circ (v x : Op E) (v y)
  have hz : IsSelfAdjoint z :=
    (jordanMul (⟨v x, N1.range_sa _⟩ : SA E) ⟨v y, N1.range_sa _⟩).property
  have hn : ‖z‖ ≤ ((1 + δ) * ‖x‖) * ((1 + δ) * ‖y‖) :=
    (N1.circ_norm_le _ _).trans (mul_le_mul (hv.norm_le x) (hv.norm_le y)
      (norm_nonneg _) (by positivity))
  have hm := hv.map_mul x y
  change ‖(rangeMul Φ (v x) (v y) : Op E) - (v (x * y) : Op E)‖ ≤ _ at hm
  rw [N1.range_mul_coe h] at hm
  have he := N1.projection_sub_le h z hz
  rw [norm_sub_rev, N1.spectralConst] at he
  have hη := h.nonneg
  have hsq : (1 + δ) ^ 2 ≤ (33 / 32 : ℝ) ^ 2 := by
    gcongr; linarith
  have hc : 4 * η * (1 + δ) ^ 2 + δ ≤ 5 * (η + δ) := by
    nlinarith [mul_le_mul_of_nonneg_left hsq hη]
  calc
    _ ≤ ‖Φ z - spectralIdempotent Φ z‖ + ‖spectralIdempotent Φ z - (v (x * y) : Op E)‖ :=
      norm_sub_le_norm_sub_add_norm_sub _ _ _
    _ ≤ 4 * η * (((1 + δ) * ‖x‖) * ((1 + δ) * ‖y‖)) + δ * ‖x‖ * ‖y‖ :=
      add_le_add (he.trans (mul_le_mul_of_nonneg_left hn (by positivity))) hm
    _ = (4 * η * (1 + δ) ^ 2 + δ) * ‖x‖ * ‖y‖ := by ring
    _ ≤ _ := by gcongr

/-- Sign averaging yields a positive approximate encoder, `t3-repair-comm` ⟨1⟩3. -/
theorem diagonalEncoder {n : ℕ} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
    (h : Data Φ η) (hη : 0 ≤ η) (hδ : 0 ≤ δ) (ht : η + δ < 1 / 32)
    (v : (Fin n → ℝ) ≃ₗ[ℝ] rangeAlgebra Φ)
    (hv : IsApproxIncl δ (· * ·) 1 (fun a b ↦ rangeMul Φ a b) (rangeOne Φ) v.toLinearMap) :
    ∃ D : (Fin n → ℝ) →ₗ[ℝ] SA E, (∀ a, 0 ≤ a → 0 ≤ D a) ∧
      ∀ a, ‖(D a : Op E) - (v a : Op E)‖ ≤ 5 * (η + δ) * ‖a‖ := by
  classical
  let V := (rangeAlgebra Φ).subtype.comp v.toLinearMap
  let m := LinearMap.mul ℝ (Op E)
  let circ := (2⁻¹ : ℝ) • (m + m.flip)
  let B := ((circ.compl₁₂ V V).compr₂ (Φ.restrictScalars ℝ)) -
    (LinearMap.mul ℝ (Fin n → ℝ)).compr₂ V
  have hN : N1.Hypotheses Φ η :=
    ⟨h.positive, h.unital, hη, by unfold n1Threshold; linarith, h.defect⟩
  have hB (x y : Fin n → ℝ) : ‖B x y‖ ≤ 5 * (η + δ) * ‖x‖ * ‖y‖ :=
    diagonalDiscrepancy hN hδ ht v hv x y
  let e (i : Fin n) : Fin n → ℝ := Pi.single i 1
  let q (i : Fin n) : SA E := ⟨Φ (V (e i) * V (e i)),
    h.positive.isSelfAdjoint_map (by
      change IsSelfAdjoint ((v (e i) : Op E) ^ 2)
      exact (N1.range_sa _).pow 2)⟩
  let D : (Fin n → ℝ) →ₗ[ℝ] SA E := ∑ i, (LinearMap.proj i).smulRight (q i)
  have hD (x : Fin n → ℝ) : (D x : Op E) = ∑ i, x i • (q i : Op E) := by
    simp [D, LinearMap.sum_apply]
  refine ⟨D, ?_, ?_⟩
  · intro x hx
    change 0 ≤ (D x : Op E)
    rw [hD]
    apply Finset.sum_nonneg
    intro i _
    apply smul_nonneg (hx i)
    apply h.positive
    change 0 ≤ (v (e i) : Op E) * (v (e i) : Op E)
    simpa only [(N1.range_sa (v (e i))).star_eq] using star_mul_self_nonneg (v (e i) : Op E)
  · intro x
    have he (i : Fin n) : B (e i) (e i) = (q i : Op E) - V (e i) := by
      change Φ ((2⁻¹ : ℝ) • (V (e i) * V (e i) + V (e i) * V (e i))) -
        V (e i * e i) = _
      simp [e, ← Pi.single_mul, ← two_smul ℝ, smul_smul, q]
    have hx : ∑ i, x i • V (e i) = V x := by
      simp only [← map_smul, ← map_sum, e, ← Pi.single_smul, smul_eq_mul, mul_one,
        Finset.univ_sum_single]
    have havg := Fintype.norm_sum_smul_bilinear_diagonal_le B (by positivity) hB x
    change ‖∑ i, x i • B (e i) (e i)‖ ≤ _ at havg
    change ‖(D x : Op E) - V x‖ ≤ _
    simpa only [he, smul_sub, Finset.sum_sub_distrib, hx, ← hD] using havg

/-- The diagonal factorization conclusion with a named tolerance. -/
private abbrev DiagonalLegs (n : ℕ) {Φ : Op E →ₗ[ℂ] Op E} (hp : IsPositiveMap Φ) (c : ℝ) :=
  ∃ (D : (Fin n → ℝ) →ₗ[ℝ] SA E) (T : SA E →ₗ[ℝ] (Fin n → ℝ)),
    (∀ a, 0 ≤ a → 0 ≤ D a) ∧ D 1 = 1 ∧ (∀ X, 0 ≤ X → 0 ≤ T X) ∧ T 1 = 1 ∧
    Close c (fun X ↦ D (T X)) (onSA hp) ∧ Close c (fun x ↦ T (D x)) id ∧
    ∀ x y, ‖T (jordanMul (D x) (D y)) - x * y‖ ≤ c * ‖x‖ * ‖y‖

/-- Two vectors in a ball are at distance at most twice its radius. -/
private theorem twoNormBound {A : Type*} [NormedAddCommGroup A] (x y : A)
    {c r : ℝ} (hc : 2 ≤ c) (hr : 0 ≤ r)
    (hx : ‖x‖ ≤ r) (hy : ‖y‖ ≤ r) : ‖x - y‖ ≤ c * r := by
  exact (norm_sub_le _ _).trans ((add_le_add hx hy).trans
    ((two_mul r).symm.le.trans (mul_le_mul_of_nonneg_right hc hr)))

/-- Scalar-state legs have all errors bounded by two. -/
private theorem diagonalLarge [Nontrivial E] {n : ℕ} [Nonempty (Fin n)]
    {Φ : Op E →ₗ[ℂ] Op E} {η : ℝ} (h : Data Φ η) {c : ℝ} (hc : 2 ≤ c) :
    DiagonalLegs n h.positive c := by
  classical
  obtain ⟨f, hfu, hfp, hfn⟩ := ambientState (E := E)
  let i := Classical.choice (inferInstance : Nonempty (Fin n))
  let D : (Fin n → ℝ) →ₗ[ℝ] SA E := (LinearMap.proj i).smulRight 1
  let T : SA E →ₗ[ℝ] (Fin n → ℝ) := LinearMap.pi fun _ ↦ f
  have hD (x : Fin n → ℝ) : ‖D x‖ ≤ ‖x‖ := by
    change ‖x i • (1 : SA E)‖ ≤ ‖x‖
    rw [norm_smul, show ‖(1 : SA E)‖ = 1 from (norm_one : ‖(1 : Op E)‖ = 1), mul_one]
    exact norm_le_pi_norm x i
  have hT (X : SA E) : ‖T X‖ ≤ ‖X‖ :=
    (pi_norm_le_iff_of_nonneg (norm_nonneg X)).2 fun _ ↦ hfn X
  refine ⟨D, T, fun x hx ↦ ?_, ?_, fun X hX _ ↦ hfp X hX, funext (fun _ ↦ hfu),
    fun X ↦ twoNormBound _ _ hc (norm_nonneg X) ((hD _).trans (hT X))
      (h.positive.norm_map_le_of_isSelfAdjoint h.unital X.property),
    fun x ↦ twoNormBound _ _ hc (norm_nonneg x) ((hT _).trans (hD x)) le_rfl, ?_⟩
  · change 0 ≤ x i • (1 : Op E)
    exact smul_nonneg (hx i) zero_le_one
  · change (1 : ℝ) • (1 : SA E) = 1
    exact one_smul _ _
  · intro x y
    rw [mul_assoc]
    exact twoNormBound _ _ hc (mul_nonneg (norm_nonneg _) (norm_nonneg _))
      ((hT _).trans ((N1.circ_norm_le _ _).trans
        (mul_le_mul (hD _) (hD _) (norm_nonneg _) (norm_nonneg _)))) (norm_mul_le _ _)

/-- Normalize the sign encoder with a coordinate state. -/
private theorem diagonalUnitalEncoder {n : ℕ} [Nonempty (Fin n)] {Φ : Op E →ₗ[ℂ] Op E}
    {η δ : ℝ} (h : Data Φ η) (hη : 0 ≤ η) (hδ : 0 ≤ δ) (ht : η + δ < 1 / 32)
    (v : (Fin n → ℝ) ≃ₗ[ℝ] rangeAlgebra Φ)
    (hv : IsApproxIncl δ (· * ·) 1 (fun a b ↦ rangeMul Φ a b) (rangeOne Φ) v.toLinearMap) :
    ∃ D : (Fin n → ℝ) →ₗ[ℝ] SA E, (∀ a, 0 ≤ a → 0 ≤ D a) ∧ D 1 = 1 ∧
      Close (20 * (η + δ)) D (diagonalForward v) := by
  classical
  have hN : N1.Hypotheses Φ η := ⟨h.positive, h.unital, hη, by unfold n1Threshold; linarith,
    h.defect⟩
  let i := Classical.choice (inferInstance : Nonempty (Fin n))
  obtain ⟨R, hp, hr⟩ := diagonalEncoder h hη hδ ht v hv
  have hu : diagonalForward v 1 = 1 := Subtype.ext
    ((congrArg Subtype.val hv.map_unit).trans (N1.range_one_coe hN))
  obtain ⟨D, hpD, huD, hd⟩ := completeEncoder (P := fun x ↦ 0 ≤ x) R (diagonalForward v)
    (a := 5 * (η + δ)) (by positivity) (norm_one.le) hu hp hr
    (fun x ↦ (hv.norm_le x).trans (mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg x)))
    (LinearMap.proj i) rfl (fun _ hx ↦ hx i) (fun x ↦ norm_le_pi_norm x i)
  refine ⟨D, hpD, huD, ?_⟩
  rw [show 20 * (η + δ) = 4 * (5 * (η + δ)) by ring]
  exact hd

/-- Normalized diagonal legs and all three linear errors, `t3-repair-comm` QED. -/
theorem diagonalRepair {n : ℕ} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
    (h : Data Φ η) (hη : 0 ≤ η) (hη' : η < 1 / 4) (hδ : 0 ≤ δ)
    (v : (Fin n → ℝ) ≃ₗ[ℝ] rangeAlgebra Φ)
    (hv : IsApproxIncl δ (· * ·) 1 (fun a b ↦ rangeMul Φ a b) (rangeOne Φ) v.toLinearMap) :
    ∃ (D : (Fin n → ℝ) →ₗ[ℝ] SA E) (T : SA E →ₗ[ℝ] (Fin n → ℝ)),
      (∀ a, 0 ≤ a → 0 ≤ D a) ∧ D 1 = 1 ∧ (∀ X, 0 ≤ X → 0 ≤ T X) ∧ T 1 = 1 ∧
      Close (diagonalRepairConst * (η + δ)) (fun X ↦ D (T X)) (onSA h.positive) ∧
      Close (diagonalRepairConst * (η + δ)) (fun x ↦ T (D x)) id ∧
      ∀ x y, ‖T (jordanMul (D x) (D y)) - x * y‖ ≤ diagonalRepairConst * (η + δ) * ‖x‖ * ‖y‖ := by
  classical
  rcases subsingleton_or_nontrivial E with hE | hE
  · have : Subsingleton (Fin n → ℝ) := ⟨fun x y ↦ v.injective (Subsingleton.elim _ _)⟩
    refine ⟨0, 0, fun _ _ ↦ le_rfl, Subsingleton.elim _ _, fun _ _ ↦ le_rfl,
      Subsingleton.elim _ _, ?_, ?_, ?_⟩
    · intro X
      simp [Subsingleton.elim X 0]
    · intro x
      simp [Subsingleton.elim x 0]
    · intro x y
      simp [Subsingleton.elim x 0]
  have hunit := (congrArg Subtype.val hv.map_unit).trans (diagonalRangeOne h hη hη')
  have : Nonempty (Fin n) := by
    by_contra! hnone
    have hu : (1 : Fin n → ℝ) = 0 := Subsingleton.elim _ _
    simp [hu] at hunit
  by_cases ht : η + δ < 1 / 32
  · have hN : N1.Hypotheses Φ η :=
      ⟨h.positive, h.unital, hη, by unfold n1Threshold; linarith, h.defect⟩
    obtain ⟨D, hpD, huD, hd⟩ := diagonalUnitalEncoder h hη hδ ht v hv
    obtain ⟨T, hpT, huT, ht'⟩ := diagonalDecoder hN hδ ht v hv
    exact ⟨D, T, hpD, huD, hpT, huT, diagonalErrors hN hδ ht v hv D T hd ht'⟩
  · apply diagonalLarge h
    unfold diagonalRepairConst
    linarith

end AlmostIdempotent.Factorization
