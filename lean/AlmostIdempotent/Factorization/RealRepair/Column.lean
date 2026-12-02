/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.MatrixStates

/-!
# Symmetric column lifts

## Implementation notes

The correction at the anchor retains the diagonal entry of the column exactly.
The norm estimate uses scalar matrix coefficients throughout.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.RealRepair

open Matrix HermMat
open scoped Matrix

variable {n : ℕ}

/-- The symmetric linear lift of a real column at coordinate `j`. -/
noncomputable def lift (j : Fin n) : (Fin n → ℝ) →ₗ[ℝ] HermMat ℝ n := by
  let e : Fin n → ℝ := Pi.single j 1
  let A (u : Fin n → ℝ) := vecMulVec u e + vecMulVec e u - u j • vecMulVec e e
  refine { toFun := fun u ↦ ⟨A u, isHermitian_iff_isSymm.mpr ?_⟩
           map_add' := ?_, map_smul' := ?_ }
  · ext k l
    change u l * e k + e l * u k - u j * (e l * e k) =
      u k * e l + e k * u l - u j * (e k * e l)
    ring
  · intro u v
    apply HermMat.ext
    ext k l
    simp [A, vecMulVec, add_mul, mul_add]
    all_goals ring
  · intro t u
    apply HermMat.ext
    ext k l
    simp [A, vecMulVec, mul_assoc]
    all_goals ring

/-- Rank-one matrix multiplication written with real scalar multiplication. -/
private theorem outer_mulVec (u v w : Fin n → ℝ) :
    vecMulVec u v *ᵥ w = (v ⬝ᵥ w) • u := by
  ext j
  simp [mulVec, dotProduct, vecMulVec, Finset.sum_mul, mul_comm, mul_left_comm]

/-- At the anchor the lift has its prescribed column. -/
theorem lift_mulVec (j : Fin n) (u : Fin n → ℝ) :
    (lift j u).val *ᵥ Pi.single j 1 = u := by
  simp [lift, sub_mulVec, add_mulVec, smul_mulVec, outer_mulVec]

/-- The order-unit norm of the lift is at most three times the length of the column. -/
theorem norm_lift_le (j : Fin n) (u : Fin n → ℝ) :
    ‖lift j u‖ ≤ 3 * ‖WithLp.toLp 2 u‖ := by
  apply (norm_le_iff_realEval _ (by positivity)).2
  intro w
  have hw : |w j| ≤ ‖WithLp.toLp 2 w‖ := PiLp.norm_apply_le (WithLp.toLp 2 w) j
  have hu : |u j| ≤ ‖WithLp.toLp 2 u‖ := PiLp.norm_apply_le (WithLp.toLp 2 u) j
  have hd : |u ⬝ᵥ w| ≤ ‖WithLp.toLp 2 u‖ * ‖WithLp.toLp 2 w‖ := by
    simpa [EuclideanSpace.inner_toLp_toLp, dotProduct_comm w u] using
      abs_real_inner_le_norm (WithLp.toLp 2 u) (WithLp.toLp 2 w)
  simp only [realEval, lift, LinearMap.coe_mk, AddHom.coe_mk, sub_mulVec, add_mulVec,
    outer_mulVec, smul_mulVec, dotProduct_sub, dotProduct_add, dotProduct_smul,
    single_dotProduct, dotProduct_single, one_mul, mul_one, smul_eq_mul, dotProduct_comm w u]
  calc
    _ ≤ (|w j| * |u ⬝ᵥ w| + |u ⬝ᵥ w| * |w j|) + |u j| * (|w j| * |w j|) := by
      grw [abs_sub, abs_add_le]
      simp only [abs_mul]
    _ ≤ _ := by
      grw [hw, hu, hd]
      ring_nf

end AlmostIdempotent.Factorization.RealRepair
