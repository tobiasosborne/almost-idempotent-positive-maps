/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Ambient.Defs
public import AlmostIdempotent.Jordan.JBAlgebra
public import AlmostIdempotent.Jordan.Special
public import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Order

/-!
# Self-adjoint operators as a unital JB-algebra

## Implementation notes

The scoped instance uses the ambient operator norm and the symmetrized product. Continuous
functional calculus identifies its squares with the positive operators.
-/

@[expose] public section

namespace AlmostIdempotent.OperatorJB

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => E →L[ℂ] E
local notation "J" => selfAdjoint (E →L[ℂ] E)

private theorem square_coe (x : J) : ((jordanMul x x : J) : B) = (x : B) ^ 2 := by
  rw [coe_jordanMul, ← two_smul ℝ, smul_smul, inv_mul_cancel₀ (by norm_num), one_smul, pow_two]

/-- The symmetrized product on Hermitian operators. -/
noncomputable local instance : Mul J := ⟨jordanMul⟩

/-- The real JB-algebra of Hermitian operators with the operator norm. -/
noncomputable scoped instance : UnitalJBAlgebra J := .ofLaws {
  toCompleteSpace := (isClosed_eq (continuous_star : Continuous (star : B → B))
    continuous_id).completeSpace_coe
  mul_comm := fun x y => Subtype.ext (congrArg ((2⁻¹ : ℝ) • ·) (add_comm _ _))
  mul_add := fun x y z => by
    apply Subtype.ext
    change symmProduct (x : B) (y + z : B) = symmProduct (x : B) y + symmProduct (x : B) z
    simp [symmProduct, mul_add, add_mul, smul_add, add_add_add_comm]
  mul_smul := fun t x y => by
    apply Subtype.ext
    change symmProduct (x : B) (t • (y : B)) = t • symmProduct (x : B) y
    simp [symmProduct, smul_mul_assoc, mul_smul_comm, ← smul_add, smul_comm t (2⁻¹ : ℝ)]
  one_mul := fun x => by
    apply Subtype.ext
    change symmProduct (1 : B) x = x
    rw [symmProduct, one_mul, mul_one, ← two_smul ℝ, smul_smul, inv_mul_cancel₀ (by norm_num),
      one_smul]
  jordan_identity := fun x y => Subtype.ext (symmProduct_jordan (x : B) y)
  norm_mul_le := fun x y => by
    change ‖(2⁻¹ : ℝ) • ((x : B) * y + (y : B) * x)‖ ≤ ‖(x : B)‖ * ‖(y : B)‖
    have h := (norm_add_le ((x : B) * y) ((y : B) * x)).trans
      (add_le_add (norm_mul_le _ _) (norm_mul_le _ _))
    rw [norm_smul]
    norm_num
    linarith
  norm_sq := fun x => by
    change ‖((jordanMul x x : J) : B)‖ = ‖(x : B)‖ ^ 2
    simpa only [square_coe, pow_two] using x.property.norm_mul_self
  norm_sq_le := fun x y => by
    change ‖((jordanMul x x : J) : B)‖ ≤ ‖((jordanMul x x : J) : B) + ((jordanMul y y : J) : B)‖
    simp only [square_coe]
    exact CStarAlgebra.norm_le_norm_of_le_of_nonneg (le_add_of_nonneg_right y.property.sq_nonneg)
      x.property.sq_nonneg }

/-- The cone of Jordan squares is the ambient Loewner cone. -/
theorem isSquare_iff_nonneg (x : J) : IsSquare x ↔ 0 ≤ x := by
  constructor
  · rintro ⟨y, rfl⟩
    change 0 ≤ ((jordanMul y y : J) : B)
    rw [square_coe]
    exact y.property.sq_nonneg
  · intro hx
    let y : J := ⟨CFC.sqrt (x : B), (CFC.sqrt_nonneg _).isSelfAdjoint⟩
    refine ⟨y, Subtype.ext ?_⟩
    change (x : B) = ((jordanMul y y : J) : B)
    rw [square_coe, pow_two]
    exact (CFC.sqrt_mul_sqrt_self _ hx).symm

end AlmostIdempotent.OperatorJB
