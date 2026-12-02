/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.RepairSums.Blocks

/-!
# Bilinear polarization of a positive compression

## Implementation notes

The real part packages the polarized product as a self-adjoint operator.
On the diagonal the product is already self-adjoint.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.RealRepair

open RepairSums

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {Φ : Op E →ₗ[ℂ] Op E} {η : ℝ} {n : ℕ}

/-- Real scalars commute on self-adjoint operators. Instance search for this times out through
the generic route, which blocks scalar multiples of linear maps into `SA E`. -/
scoped instance smulCommClass_SA : SMulCommClass ℝ ℝ (SA E) :=
  ⟨fun a b X ↦ Subtype.ext (by
    change a • b • (X : Op E) = b • a • (X : Op E)
    rw [smul_smul, smul_smul, mul_comm])⟩

/-- The operator norm is absolutely homogeneous on self-adjoint operators. -/
theorem norm_smul_SA (c : ℝ) (X : SA E) : ‖c • X‖ = |c| * ‖X‖ := by
  change ‖c • (X : Op E)‖ = |c| * ‖(X : Op E)‖
  rw [norm_smul, Real.norm_eq_abs]

/-- A nonnegative real multiple scales the operator norm. -/
theorem norm_smul_le_SA (c : ℝ) (X : SA E) (hc : 0 ≤ c) : ‖c • X‖ ≤ c * ‖X‖ :=
  (norm_smul_SA c X).trans_le (by rw [abs_of_nonneg hc])

/-- Real scalars pass through the inclusion of self-adjoint operators. -/
theorem coe_smul_SA (c : ℝ) (X : SA E) : ((c • X : SA E) : Op E) = c • (X : Op E) := rfl

/-- Differences pass through the inclusion of self-adjoint operators. -/
theorem coe_sub_SA (X Y : SA E) : ((X - Y : SA E) : Op E) = (X : Op E) - (Y : Op E) := rfl

/-- Finite sums pass through the inclusion of self-adjoint operators. -/
theorem coe_sum_SA {ι : Type*} (s : Finset ι) (f : ι → SA E) :
    ((∑ i ∈ s, f i : SA E) : Op E) = ∑ i ∈ s, (f i : Op E) :=
  map_sum (selfAdjoint (Op E)).subtype f s

/-- Real scalars distribute over finite sums of self-adjoint operators. -/
theorem smul_sum_SA {ι : Type*} (s : Finset ι) (c : ℝ) (f : ι → SA E) :
    c • ∑ i ∈ s, f i = ∑ i ∈ s, c • f i := by
  apply Subtype.ext
  rw [coe_smul_SA, coe_sum_SA, coe_sum_SA, Finset.smul_sum]
  rfl

/-- Polarization of a sandwich in its two column arguments. -/
noncomputable def sandwichBilin (h : Data Φ η) (L : (Fin n → ℝ) →ₗ[ℝ] SA E) (X : SA E) :
    (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ) →ₗ[ℝ] SA E :=
  let f := (onSA h.positive).comp (realPart : Op E →ₗ[ℝ] SA E)
  LinearMap.mk₂ ℝ (fun u w ↦ f ((L u : Op E) * (X : Op E) * (L w : Op E)))
    (fun a b c ↦ by simp only [map_add, AddMemClass.coe_add, add_mul])
    (fun t a b ↦ by simp only [map_smul, selfAdjoint.val_smul, smul_mul_assoc])
    (fun a b c ↦ by simp only [map_add, AddMemClass.coe_add, mul_add])
    (fun t a b ↦ by simp only [map_smul, selfAdjoint.val_smul, mul_smul_comm])

/-- On equal columns polarization evaluates the original compression. -/
theorem sandwichBilin_self (h : Data Φ η) (L : (Fin n → ℝ) →ₗ[ℝ] SA E)
    (X : SA E) (u : Fin n → ℝ) : sandwichBilin h L X u u = compress h (L u) X := by
  let Y : SA E := ⟨(L u : Op E) * (X : Op E) * (L u : Op E),
    X.property.conjugate_self (L u).property⟩
  change onSA h.positive (realPart (Y : Op E)) = onSA h.positive Y
  rw [selfAdjoint.realPart_coe]

/-- Contractivity of the positive map followed by two operator-norm inequalities. -/
theorem norm_compress_le (h : Data Φ η) (a X : SA E) :
    ‖compress h a X‖ ≤ ‖a‖ ^ 2 * ‖X‖ := by
  have hy := X.property.conjugate_self a.property
  calc
    _ ≤ ‖(a : Op E) * (X : Op E) * (a : Op E)‖ :=
      h.positive.norm_map_le_of_isSelfAdjoint h.unital hy
    _ ≤ (‖a‖ * ‖X‖) * ‖a‖ := (norm_mul_le ..).trans
      (mul_le_mul_of_nonneg_right (norm_mul_le ..) (norm_nonneg _))
    _ = _ := by ring

end AlmostIdempotent.Factorization.RealRepair
