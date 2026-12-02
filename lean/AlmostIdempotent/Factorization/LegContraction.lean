/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Defs
public import AlmostIdempotent.Jordan.JBOrder

/-!
# Positive unital legs through a unital JB-algebra are contractive

For a unital JB-algebra `J`, a square-positive unital real-linear encoder `Δ : J → B(H)_sa` and
a positive unital decoder `Υ : B(H)_sa → J` (positive elements go to squares) both contract the
norm (`t3-product-free` ⟨1⟩1).

## Implementation notes

The JB norm is the order-unit norm of the cone of squares
(`RealJordanAlgebra.norm_le_iff_square_bounds`), and the operator norm of a self-adjoint operator
is its order-unit norm for the Loewner order; each leg maps one pair of order bounds to the other.
No finite dimension is needed.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {J : Type*} [UnitalJBAlgebra J]

/-- A square-positive unital encoder carries the JB order interval into the Loewner interval,
so it contracts the norm. -/
theorem jbEncoder_norm_le (Δ : J →ₗ[ℝ] SA E) (hp : ∀ x, 0 ≤ Δ (x * x))
    (hu : Δ 1 = 1) (x : J) : ‖Δ x‖ ≤ ‖x‖ := by
  have pos : ∀ z, IsSquare z → 0 ≤ Δ z := by
    rintro _ ⟨y, rfl⟩
    exact hp y
  obtain ⟨hsub, hadd⟩ := (RealJordanAlgebra.norm_le_iff_square_bounds x (norm_nonneg x)).1 le_rfl
  have hhi : Δ x ≤ ‖x‖ • 1 := sub_nonneg.mp (by simpa [hu] using pos _ hsub)
  have hlo : -(‖x‖ • 1) ≤ Δ x := neg_le_iff_add_nonneg'.mpr (by simpa [hu] using pos _ hadd)
  have h := IsSelfAdjoint.norm_le_max_of_le_of_le
    (show -(‖x‖ • (1 : Op E)) ≤ (Δ x : Op E) from hlo)
    (show (Δ x : Op E) ≤ ‖x‖ • 1 from hhi) (Δ x).property
  simp only [norm_neg, max_self, norm_smul, norm_norm] at h
  exact h.trans ((mul_le_mul_of_nonneg_left ContinuousLinearMap.norm_id_le (norm_nonneg x)).trans_eq
    (mul_one _))

/-- A positive unital decoder takes both operator norm bounds to squares in the JB-algebra,
so it contracts the norm. -/
theorem jbDecoder_norm_le (Υ : SA E →ₗ[ℝ] J)
    (hp : ∀ X, 0 ≤ X → ∃ y, Υ X = y * y) (hu : Υ 1 = 1) (X : SA E) : ‖Υ X‖ ≤ ‖X‖ := by
  have hhi : X ≤ ‖X‖ • 1 := X.property.le_algebraMap_norm_self
  have hlo : -(‖X‖ • 1) ≤ X := X.property.neg_algebraMap_norm_le_self
  apply (RealJordanAlgebra.norm_le_iff_square_bounds _ (norm_nonneg X)).2
  constructor
  · have h : IsSquare (Υ (‖X‖ • 1 - X)) := hp _ (sub_nonneg.mpr hhi)
    simpa [hu] using h
  · have h : IsSquare (Υ (‖X‖ • 1 + X)) := hp _ (neg_le_iff_add_nonneg'.mp hlo)
    simpa [hu] using h

end AlmostIdempotent.Factorization
