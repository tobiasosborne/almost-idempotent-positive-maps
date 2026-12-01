/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.BinomialSeries
public import AlmostIdempotent.N1.Contractivity
public import AlmostIdempotent.Constants

/-!
# The spectral projection and its distance from the input map

## Implementation notes

Quantitative lemmas use a predicate with a pointwise defect bound. The headline theorem
handles the degenerate negative-bound case separately.

The projection identities take place in the composition algebra of continuous endomorphisms.
Continuous evaluation transfers the binomial series to the underlying operators.
-/

@[expose] public section

namespace AlmostIdempotent.N1

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)
local notation "D" => (B →L[ℂ] B)

/-- Hypotheses on the map in the quantitative range (n1-spectral, statement). -/
structure Hypotheses (Φ : B →ₗ[ℂ] B) (η : ℝ) : Prop where
  /-- Positivity of the input map (n1-spectral ⟨1⟩1). -/
  positive : IsPositiveMap Φ
  /-- Preservation of the identity (n1-spectral ⟨1⟩2). -/
  unital : Φ 1 = 1
  /-- Lower endpoint of the defect interval (n1-weighted-kadison ⟨1⟩1). -/
  nonneg : 0 ≤ η
  /-- Upper endpoint of the defect interval (n1-spectral ⟨1⟩4). -/
  small : η ≤ n1Threshold
  /-- Full induced norm bound, tested on every operator (n1-spectral ⟨1⟩3). -/
  defect : ∀ X, ‖Φ (Φ X) - Φ X‖ ≤ η * ‖X‖

variable {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} {η : ℝ}

/-- Coefficient in the linear projection bound (n1-spectral ⟨1⟩4). -/
def spectralConst : ℝ := 4

/-- The operator-norm input to the binomial series (n1-spectral ⟨1⟩3). -/
theorem defect_norm_le {T : B →L[ℂ] B} (hη : 0 ≤ η)
    (hd : ∀ X, ‖T (T X) - T X‖ ≤ η * ‖X‖) :
    ‖T - T ^ 2‖ ≤ η := by
  apply ContinuousLinearMap.opNorm_le_bound _ hη
  intro X
  change ‖T X - T (T X)‖ ≤ _
  rw [norm_sub_rev]
  exact hd X

/-- The quantitative threshold lies inside the radius of the unscaled binomial series. -/
private theorem four_mul_lt_one_of_le_threshold (hη : η ≤ n1Threshold) : 4 * η < 1 := by
  unfold n1Threshold at hη
  linarith

/-- The defect of the continuous extension is in the binomial convergence range. -/
private theorem defect_in_binomial_radius (h : Hypotheses Φ η) :
    4 * ‖Φ.toContinuousLinearMap - Φ.toContinuousLinearMap ^ 2‖ < 1 := by
  have hd := defect_norm_le (T := Φ.toContinuousLinearMap) h.nonneg h.defect
  calc
    _ ≤ 4 * η := mul_le_mul_of_nonneg_left hd (by norm_num)
    _ < 1 := four_mul_lt_one_of_le_threshold h.small

/-- The binomial sum of the defect commutes with the original endomorphism. -/
private theorem commute_binomialSum_defect (T : D) (hT : 4 * ‖T - T ^ 2‖ < 1) :
    Commute T (binomialSum (T - T ^ 2)) :=
  commute_binomialSum ((Commute.refl T).sub_right ((Commute.refl T).pow_right 2)) hT

/-- Continuous evaluation can be moved inside the convergent binomial series. -/
private theorem binomialSum_apply {d : D} (hd : 4 * ‖d‖ < 1) (X : B) :
    binomialSum d X = ∑' k : ℕ, (Nat.choose (2 * k) k : ℂ) • (d ^ k) X :=
  (ContinuousLinearMap.apply ℂ B X).map_tsum (summable_norm_binomial hd).of_norm

/-- Idempotence (n1-spectral ⟨2⟩2). -/
theorem projection_idem (h : Hypotheses Φ η) (X : B) :
    spectralIdempotent Φ (spectralIdempotent Φ X) = spectralIdempotent Φ X := by
  let T := Φ.toContinuousLinearMap
  let S := binomialSum (T - T ^ 2)
  let Q := ((2 : ℕ) • T - 1) * S
  have hTS : Commute T S := commute_binomialSum_defect T (defect_in_binomial_radius h)
  have hQS : Commute ((2 : ℕ) • T - 1) S := by
    rw [two_smul]
    exact (hTS.add_left hTS).sub_left (Commute.one_left S)
  have hsq : ((2 : ℕ) • T - 1) ^ 2 = 1 - (4 : ℕ) • (T - T ^ 2) := by
    simp only [nsmul_eq_mul, Nat.cast_ofNat]
    noncomm_ring
  have hQ : Q ^ 2 = 1 := by
    change (((2 : ℕ) • T - 1) * S) ^ 2 = 1
    rw [hQS.mul_pow, (hQS.pow_pow 2 2).eq, hsq]
    exact binomialSum_sq (defect_in_binomial_radius h)
  have hadd : (1 + Q) ^ 2 = (2 : ℂ) • (1 + Q) := by
    rw [sq, add_mul, one_mul, mul_add, mul_one, ← sq, hQ, two_smul]
    abel
  have hidem : spectralIdempotentCLM Φ ^ 2 = spectralIdempotentCLM Φ := by
    change ((2⁻¹ : ℂ) • (1 + Q)) ^ 2 = (2⁻¹ : ℂ) • (1 + Q)
    rw [smul_pow, hadd, smul_smul]
    norm_num
  exact congrArg (fun P : D ↦ P X) hidem

/-- Unitality (n1-spectral ⟨2⟩2). -/
theorem projection_one (h : Hypotheses Φ η) :
    spectralIdempotent Φ 1 = 1 := by
  let T := Φ.toContinuousLinearMap
  let d := T - T ^ 2
  have hT : T 1 = 1 := h.unital
  have hd : d 1 = 0 := by
    change T 1 - T (T 1) = 0
    simp only [hT, sub_self]
  have hS : binomialSum d 1 = 1 := by
    rw [binomialSum_apply (defect_in_binomial_radius h), tsum_eq_single 0]
    · simp
    · intro k hk
      obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hk
      rw [pow_succ, mul_apply_eq_comp, hd, map_zero, smul_zero]
  change ((2⁻¹ : ℂ) • (1 + ((2 : ℕ) • T - 1) * binomialSum d)) 1 = 1
  simp only [smul_apply, add_apply, one_apply_eq_self, mul_apply_eq_comp, hS, sub_apply,
    two_smul, hT, add_sub_cancel_right]
  rw [← two_smul ℂ, smul_smul]
  norm_num

/-- Commutation with the input map (n1-spectral ⟨2⟩2). -/
theorem projection_comm (h : Hypotheses Φ η) (X : B) :
    spectralIdempotent Φ (Φ X) = Φ (spectralIdempotent Φ X) := by
  let T := Φ.toContinuousLinearMap
  let S := binomialSum (T - T ^ 2)
  have hTS : Commute T S := commute_binomialSum_defect T (defect_in_binomial_radius h)
  have hT : Commute T ((2 : ℕ) • T - 1) := by
    rw [two_smul]
    exact ((Commute.refl T).add_right (Commute.refl T)).sub_right (Commute.one_right T)
  have hTP : Commute T (spectralIdempotentCLM Φ) :=
    ((Commute.one_right T).add_right (hT.mul_right hTS)).smul_right (2⁻¹ : ℂ)
  exact congrArg (fun P : D ↦ P X) hTP.eq.symm

/-- All terms of the defect series preserve self-adjointness, as does their sum. -/
private theorem binomialSum_isSelfAdjoint (h : Hypotheses Φ η) (X : B) (hX : IsSelfAdjoint X) :
    IsSelfAdjoint (binomialSum (Φ.toContinuousLinearMap - Φ.toContinuousLinearMap ^ 2) X) := by
  let d := Φ.toContinuousLinearMap - Φ.toContinuousLinearMap ^ 2
  have hd {Y : B} (hY : IsSelfAdjoint Y) : IsSelfAdjoint (d Y) :=
    (h.positive.isSelfAdjoint_map hY).sub
      (h.positive.isSelfAdjoint_map (h.positive.isSelfAdjoint_map hY))
  have hpow (k : ℕ) : IsSelfAdjoint ((d ^ k) X) := by
    induction k with
    | zero => simpa only [pow_zero, one_apply_eq_self] using hX
    | succ k ih =>
      rw [pow_succ', mul_apply_eq_comp]
      exact hd ih
  change IsSelfAdjoint (binomialSum d X)
  rw [binomialSum_apply (defect_in_binomial_radius h)]
  exact IsSelfAdjoint.tsum fun k ↦ (IsSelfAdjoint.natCast _).smul (hpow k)

/-- Preservation of self-adjointness (n1-spectral ⟨2⟩2). -/
theorem projection_sa (h : Hypotheses Φ η) (X : B) (hX : IsSelfAdjoint X) :
    IsSelfAdjoint (spectralIdempotent Φ X) := by
  let T := Φ.toContinuousLinearMap
  let S := binomialSum (T - T ^ 2)
  have hS : IsSelfAdjoint (S X) := binomialSum_isSelfAdjoint h X hX
  have hTS : IsSelfAdjoint (T (S X)) := h.positive.isSelfAdjoint_map hS
  change IsSelfAdjoint ((2⁻¹ : ℂ) • (X + ((2 : ℕ) • T - 1) (S X)))
  rw [sub_apply, two_smul, add_apply, one_apply_eq_self]
  exact (IsSelfAdjoint.ofNat 2).inv₀.smul (hX.add ((hTS.add hTS).sub hS))

/-- The sharp series majorant on hermitian inputs (n1-spectral ⟨1⟩4). -/
theorem projection_sub_le_sqrt (h : Hypotheses Φ η) (X : B) (hX : IsSelfAdjoint X) :
    ‖spectralIdempotent Φ X - Φ X‖ ≤
      (3 / 2 * ((Real.sqrt (1 - 4 * η))⁻¹ - 1)) * ‖X‖ := by
  let T := Φ.toContinuousLinearMap
  let S := binomialSum (T - T ^ 2)
  let Y := (S - 1) X
  have hY : IsSelfAdjoint Y := (binomialSum_isSelfAdjoint h X hX).sub hX
  have hfactor : spectralIdempotent Φ X - Φ X = (2⁻¹ : ℂ) • ((2 : ℕ) • Φ Y - Y) := by
    change (2⁻¹ : ℂ) • (X + ((2 : ℕ) • T - 1) (S X)) - T X =
      (2⁻¹ : ℂ) • ((2 : ℕ) • T (S X - X) - (S X - X))
    simp only [sub_apply, two_smul, add_apply, one_apply_eq_self, map_sub]
    module
  have htail : ‖S - 1‖ ≤ (Real.sqrt (1 - 4 * η))⁻¹ - 1 :=
    binomialSum_tail_le (defect_norm_le h.nonneg h.defect) (four_mul_lt_one_of_le_threshold h.small)
  calc
    _ = ‖(2⁻¹ : ℂ)‖ * ‖(2 : ℕ) • Φ Y - Y‖ := by rw [hfactor, norm_smul]
    _ ≤ 3 / 2 * ‖Y‖ := by
      rw [norm_inv, Complex.norm_two, two_smul]
      have hΦ := h.positive.norm_map_le_of_isSelfAdjoint h.unital hY
      have htriangle := (norm_sub_le (Φ Y + Φ Y) Y).trans
        (add_le_add (norm_add_le (Φ Y) (Φ Y)) (le_refl ‖Y‖))
      linarith
    _ ≤ _ := by
      rw [mul_assoc]
      exact mul_le_mul_of_nonneg_left
        (((S - 1).le_opNorm X).trans (mul_le_mul_of_nonneg_right htail (norm_nonneg X)))
        (by norm_num)

/-- Rationalization of the sharp bound (n1-spectral ⟨1⟩4). -/
theorem sqrt_bound_le_linear {t : ℝ} (ht : 0 ≤ t) (hs : t ≤ n1Threshold) :
    3 / 2 * ((Real.sqrt (1 - 4 * t))⁻¹ - 1) ≤ spectralConst * t := by
  let s := Real.sqrt (1 - 4 * t)
  have harg : 0 < 1 - 4 * t := sub_pos.mpr (four_mul_lt_one_of_le_threshold hs)
  have hs_pos : 0 < s := Real.sqrt_pos.2 harg
  have hs_sq : s ^ 2 = 1 - 4 * t := Real.sq_sqrt harg.le
  have hs_sq_le : 3 / 4 ≤ s ^ 2 := by
    rw [hs_sq]
    unfold n1Threshold at hs
    linarith
  have hs_le : 3 / 4 ≤ s :=
    Real.le_sqrt_of_sq_le (by linarith [hs_sq_le, hs_sq])
  have hdenom : 3 / 2 ≤ s + s ^ 2 := by linarith
  have hrat : (s⁻¹ - 1) * (s + s ^ 2) = 4 * t := by
    calc
      _ = (s⁻¹ * s - s) * (1 + s) := by ring
      _ = _ := by
        rw [inv_mul_cancel₀ hs_pos.ne']
        nlinarith
  change 3 / 2 * (s⁻¹ - 1) ≤ spectralConst * t
  refine le_of_mul_le_mul_right ?_ (show 0 < s + s ^ 2 by positivity)
  rw [mul_assoc, hrat, spectralConst]
  nlinarith [mul_nonneg ht (sub_nonneg.mpr hdenom)]

/-- Linear distance bound on hermitian inputs (n1-spectral ⟨1⟩4). -/
theorem projection_sub_le (h : Hypotheses Φ η) (X : B) (hX : IsSelfAdjoint X) :
    ‖spectralIdempotent Φ X - Φ X‖ ≤ spectralConst * η * ‖X‖ := by
  exact (projection_sub_le_sqrt h X hX).trans
    (mul_le_mul_of_nonneg_right (sqrt_bound_le_linear h.nonneg h.small) (norm_nonneg X))

/-- Symmetrization fixes a hermitian input (n1-spectral ⟨2⟩2). -/
theorem hermPart_eq_self {x : B} (hx : IsSelfAdjoint x) : hermPart x = x := by
  change (2⁻¹ : ℝ) • (x + star x) = x
  rw [hx.star_eq, ← two_smul ℝ x, smul_smul]
  norm_num

/-- Hermitian symmetrization agrees on hermitian inputs (n1-spectral ⟨2⟩2). -/
theorem projectionSA_eq (h : Hypotheses Φ η) (X : B) (hX : IsSelfAdjoint X) :
    spectralIdempotentSA Φ X = spectralIdempotent Φ X := by
  change hermPart (spectralIdempotent Φ (hermPart X)) = _
  rw [hermPart_eq_self hX, hermPart_eq_self (projection_sa h X hX)]

end AlmostIdempotent.N1
