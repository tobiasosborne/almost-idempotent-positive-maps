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
    simp only [A, vecMulVec]
    simp
    ring
  · intro t u
    apply HermMat.ext
    ext k l
    simp only [A, vecMulVec]
    simp
    ring

/-- Rank-one matrix multiplication written with real scalar multiplication. -/
private theorem outer_mulVec (u v w : Fin n → ℝ) :
    vecMulVec u v *ᵥ w = (v ⬝ᵥ w) • u := by
  ext j
  simp only [mulVec, dotProduct, vecMulVec_apply, Pi.smul_apply, smul_eq_mul, Finset.sum_mul]
  exact Finset.sum_congr rfl fun i _ ↦ by ring

/-- At the anchor the lift has its prescribed column. -/
theorem lift_mulVec (j : Fin n) (u : Fin n → ℝ) :
    (lift j u).val *ᵥ Pi.single j 1 = u := by
  change (vecMulVec u _ + vecMulVec _ u - u j • vecMulVec _ _) *ᵥ _ = u
  rw [sub_mulVec, add_mulVec, smul_mulVec, outer_mulVec, outer_mulVec, outer_mulVec]
  simp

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
      simp only [abs_mul, le_refl]
    _ ≤ _ := by
      have h0 := norm_nonneg (WithLp.toLp 2 w)
      have h1 := norm_nonneg (WithLp.toLp 2 u)
      have a1 : |w j| * |u ⬝ᵥ w| ≤ ‖WithLp.toLp 2 w‖ * (‖WithLp.toLp 2 u‖ * ‖WithLp.toLp 2 w‖) :=
        mul_le_mul hw hd (abs_nonneg _) h0
      have a3 : |u j| * (|w j| * |w j|) ≤
          ‖WithLp.toLp 2 u‖ * (‖WithLp.toLp 2 w‖ * ‖WithLp.toLp 2 w‖) :=
        mul_le_mul hu (mul_le_mul hw hw (abs_nonneg _) h0) (by positivity) h1
      nlinarith [a1, a3]

end AlmostIdempotent.Factorization.RealRepair
