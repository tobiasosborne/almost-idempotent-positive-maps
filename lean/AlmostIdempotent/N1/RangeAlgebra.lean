/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.N1.SpectralIdempotent
public import AlmostIdempotent.Ambient.Kadison
public import AlmostIdempotent.OrderUnit.Defs

/-!
# Order and squares on the projected range

## Implementation notes

Words involving holes live in the ambient operator algebra. The operation `circ` below
is the underlying formula of `jordanMul` and of the fixed range product.
-/

@[expose] public section

namespace AlmostIdempotent.N1

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)

variable {Φ : (E →L[ℂ] E) →ₗ[ℂ] (E →L[ℂ] E)} {η : ℝ}

/-- Ambient symmetrized product, including on range-product errors (n1-spectral ⟨1⟩6). -/
noncomputable def circ (x y : B) : B := (2⁻¹ : ℝ) • (x * y + y * x)

/-- On hermitian operators this formula underlies the ambient Jordan product (n1-spectral ⟨1⟩6). -/
theorem coe_jordanMul_eq_circ (x y : selfAdjoint B) : (jordanMul x y : B) = circ (x : B) y := rfl

/-- Square-norm lower-bound coefficient (n1-spectral ⟨1⟩7). -/
def squareConst : ℝ := 12

/-- Submultiplicativity of the ambient symmetrized product (n1-spectral ⟨1⟩6). -/
theorem circ_norm_le (x y : B) :
    ‖circ x y‖ ≤ ‖x‖ * ‖y‖ := by
  sorry

/-- The hermitian part is always self-adjoint (n1-spectral ⟨1⟩5). -/
theorem hermPart_sa (x : B) : IsSelfAdjoint (hermPart x) := by
  refine IsSelfAdjoint.smul (by simp [IsSelfAdjoint]) ?_
  simp [IsSelfAdjoint, add_comm]

/-- The symmetrized range consists of hermitian operators (n1-spectral ⟨1⟩5). -/
theorem range_sa (a : rangeAlgebra Φ) :
    IsSelfAdjoint (a : B) := by
  obtain ⟨y, hy⟩ := a.property
  rw [← hy]
  exact hermPart_sa _

/-- The projection fixes each range element (n1-spectral ⟨1⟩6). -/
theorem range_fixed (h : Hypotheses Φ η) (a : rangeAlgebra Φ) :
    spectralIdempotent Φ a = a := by
  obtain ⟨y, hy⟩ := a.property
  rw [← hy]
  change spectralIdempotent Φ (hermPart (spectralIdempotent Φ (hermPart y))) =
    hermPart (spectralIdempotent Φ (hermPart y))
  rw [hermPart_eq_self (projection_sa h _ (hermPart_sa y))]
  exact projection_idem h _

/-- The range is exactly the image of the hermitian inputs under P (n1-spectral ⟨1⟩5). -/
theorem mem_rangeAlgebra_iff (h : Hypotheses Φ η) (x : B) :
    x ∈ rangeAlgebra Φ ↔ ∃ y : B, IsSelfAdjoint y ∧ spectralIdempotent Φ y = x := by
  constructor
  · intro hx
    exact ⟨x, range_sa (⟨x, hx⟩ : rangeAlgebra Φ), range_fixed h ⟨x, hx⟩⟩
  · rintro ⟨y, hy, rfl⟩
    exact ⟨y, projectionSA_eq h y hy⟩

/-- The range product evaluates to the projected ambient product (n1-spectral ⟨1⟩6). -/
theorem range_mul_coe (h : Hypotheses Φ η) (a b : rangeAlgebra Φ) :
    (rangeMul Φ a b : B) = spectralIdempotent Φ (circ (a : B) b) := by
  apply projectionSA_eq h
  exact (jordanMul (⟨a, range_sa a⟩ : selfAdjoint B) ⟨b, range_sa b⟩).property

/-- The range unit is the ambient identity (n1-spectral ⟨1⟩5). -/
theorem range_one_coe (h : Hypotheses Φ η) :
    (rangeOne Φ : B) = 1 := by
  exact (projectionSA_eq h 1 (IsSelfAdjoint.one B)).trans (projection_one h)

/-- Two-sided order bounds characterize the norm at nonnegative radii (n1-spectral ⟨1⟩5). -/
theorem range_order_interval (h : Hypotheses Φ η) (a : rangeAlgebra Φ) {t : ℝ} (ht : 0 ≤ t) :
    (-(t • rangeOne Φ) ≤ a ∧ a ≤ t • rangeOne Φ) ↔ ‖a‖ ≤ t := by
  sorry

/-- Archimedean order and identification of the order-unit norm (n1-spectral ⟨1⟩5). -/
theorem range_order_unit (h : Hypotheses Φ η) :
    IsOrderUnitNormed (rangeOne Φ) := by
  sorry

/-- Commutativity of the range product (n1-spectral ⟨1⟩6). -/
theorem range_comm (a b : rangeAlgebra Φ) :
    rangeMul Φ a b = rangeMul Φ b a := by
  apply Subtype.ext
  change spectralIdempotentSA Φ (_ • (_ + _)) = spectralIdempotentSA Φ (_ • (_ + _))
  rw [add_comm]

/-- The range product has an exact left unit (n1-spectral ⟨1⟩6). -/
theorem range_unit_mul (h : Hypotheses Φ η) (a : rangeAlgebra Φ) :
    rangeMul Φ (rangeOne Φ) a = a := by
  apply Subtype.ext
  rw [range_mul_coe h, range_one_coe h]
  simp only [circ, one_mul, mul_one, ← two_smul ℝ (a : B), smul_smul]
  simpa using range_fixed h a

/-- Bilinear norm estimate (n1-spectral ⟨1⟩6). -/
theorem range_norm_mul_le (h : Hypotheses Φ η) (a b : rangeAlgebra Φ) :
    ‖rangeMul Φ a b‖ ≤ (1 + spectralConst * η) * ‖a‖ * ‖b‖ := by
  sorry

/-- Square lower bound in the inherited order (n1-spectral ⟨1⟩7). -/
theorem range_square_order (h : Hypotheses Φ η) (a : rangeAlgebra Φ) :
    -((spectralConst * η * ‖a‖ ^ 2) • rangeOne Φ) ≤ rangeMul Φ a a := by
  sorry

/-- Comparison with the unprojected square (n1-spectral ⟨1⟩7). -/
theorem range_square_ge_ambient (h : Hypotheses Φ η) (a : rangeAlgebra Φ) :
    (a : B) ^ 2 - (squareConst * η * ‖a‖ ^ 2) • (1 : B) ≤ (rangeMul Φ a a : B) := by
  sorry

/-- Square-norm lower bound (n1-spectral QED). -/
theorem range_norm_square_ge (h : Hypotheses Φ η) (a : rangeAlgebra Φ) :
    (1 - squareConst * η) * ‖a‖ ^ 2 ≤ ‖rangeMul Φ a a‖ := by
  sorry

end AlmostIdempotent.N1
