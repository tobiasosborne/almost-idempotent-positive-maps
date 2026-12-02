/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.RealRepair.Column
public import AlmostIdempotent.Factorization.Coordinates
public import AlmostIdempotent.Factorization.QuadraticTransfer

/-!
# Supported column lifts in a model block

## Implementation notes

Block insertion is an isometry for the product norm. At the anchor its
quadratic representation acts by the ordinary matrix sandwich.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.RealRepair

open Matrix HermMat
open scoped Matrix

variable {n : ℕ} {s : ModelSpec}

/-- Real block inclusion as a linear map. -/
noncomputable def insert (i : Fin s.real.length) : HermMat ℝ (s.real.get i) →ₗ[ℝ] JBModel s :=
  LinearMap.prod 0
    ((LinearMap.single ℝ (fun j : Fin s.real.length ↦ HermMat ℝ (s.real.get j)) i).prod 0)

/-- Projection to a real block as a linear map. -/
def get (i : Fin s.real.length) : JBModel s →ₗ[ℝ] HermMat ℝ (s.real.get i) where
  toFun := realGet i
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

/-- Projection to a real block contracts the supremum norm. -/
theorem norm_get_le (i : Fin s.real.length) (y : JBModel s) : ‖get i y‖ ≤ ‖y‖ :=
  (norm_le_pi_norm y.2.1 i).trans ((norm_fst_le _).trans (norm_snd_le _))

/-- The supported inclusion preserves norm. -/
theorem norm_insert (i : Fin s.real.length) (a : HermMat ℝ (s.real.get i)) :
    ‖insert i a‖ = ‖a‖ := by
  classical
  change ‖((0, Pi.single i a, 0, 0, 0) : JBModel s)‖ = _
  simp only [Prod.norm_def, Pi.norm_single, norm_zero]
  simp only [max_eq_left (norm_nonneg _), max_eq_right (norm_nonneg _), max_self]
  rfl

/-- The Jordan quadratic representation on real matrices is the associative sandwich. -/
theorem quadratic_val (a b : HermMat ℝ n) :
    (quadratic a b).val = a.val * b.val * a.val := by
  simp only [quadratic, two_smul, sub_val, add_val, mul_val, smul_add, mul_add, add_mul,
    smul_mul_assoc, mul_smul_comm, smul_smul, mul_assoc]
  module

/-- Evaluating the supported quadratic representation at the anchor reads the input at `u`. -/
theorem eval_anchor_quadratic (i : Fin s.real.length) (j : Fin (s.real.get i))
    (u : Fin (s.real.get i) → ℝ) (y : JBModel s) :
    realEval (Pi.single j (1 : ℝ)) (get i (quadratic (insert i (lift j u)) y)) =
      realEval u (get i y) := by
  classical
  have h : get i (quadratic (insert i (lift j u)) y) = quadratic (lift j u) (get i y) := by
    change quadratic (Pi.single (M := fun k ↦ HermMat ℝ (s.real.get k)) i (lift j u) i)
      (get i y) = _
    rw [Pi.single_eq_same]
  rw [h]
  change _ ⬝ᵥ ((quadratic (lift j u) (get i y)).val *ᵥ _) = _
  rw [quadratic_val, ← mulVec_mulVec, lift_mulVec, ← mulVec_mulVec, dotProduct_mulVec,
    show (Pi.single j (1 : ℝ)) ᵥ* (lift j u).val = (lift j u).val *ᵥ Pi.single j (1 : ℝ) by
      simpa only [(lift j u).isHermitian.isSymm.eq] using
        vecMul_transpose (lift j u).val (Pi.single j (1 : ℝ)), lift_mulVec]
  rfl

end AlmostIdempotent.Factorization.RealRepair
