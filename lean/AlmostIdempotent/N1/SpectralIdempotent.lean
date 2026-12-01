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
-/

@[expose] public section

namespace AlmostIdempotent.N1

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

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

/-- Idempotence (n1-spectral ⟨2⟩2). -/
theorem projection_idem (h : Hypotheses Φ η) (X : B) :
    spectralIdempotent Φ (spectralIdempotent Φ X) = spectralIdempotent Φ X := by
  sorry

/-- Unitality (n1-spectral ⟨2⟩2). -/
theorem projection_one (h : Hypotheses Φ η) :
    spectralIdempotent Φ 1 = 1 := by
  sorry

/-- Commutation with the input map (n1-spectral ⟨2⟩2). -/
theorem projection_comm (h : Hypotheses Φ η) (X : B) :
    spectralIdempotent Φ (Φ X) = Φ (spectralIdempotent Φ X) := by
  sorry

/-- Preservation of self-adjointness (n1-spectral ⟨2⟩2). -/
theorem projection_sa (h : Hypotheses Φ η) (X : B) (hX : IsSelfAdjoint X) :
    IsSelfAdjoint (spectralIdempotent Φ X) := by
  sorry

/-- The sharp series majorant on hermitian inputs (n1-spectral ⟨1⟩4). -/
theorem projection_sub_le_sqrt (h : Hypotheses Φ η) (X : B) (hX : IsSelfAdjoint X) :
    ‖spectralIdempotent Φ X - Φ X‖ ≤
      (3 / 2 * ((Real.sqrt (1 - 4 * η))⁻¹ - 1)) * ‖X‖ := by
  sorry

/-- Rationalization of the sharp bound (n1-spectral ⟨1⟩4). -/
theorem sqrt_bound_le_linear {t : ℝ} (ht : 0 ≤ t) (hs : t ≤ n1Threshold) :
    3 / 2 * ((Real.sqrt (1 - 4 * t))⁻¹ - 1) ≤ spectralConst * t := by
  sorry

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
