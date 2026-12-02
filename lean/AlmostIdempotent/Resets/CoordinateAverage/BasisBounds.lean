/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
public import Mathlib.LinearAlgebra.StdBasis

/-!
# From cell estimates to norm estimates

## Implementation notes

Expanding in the coordinate basis costs at most eight summands per input
when estimating maps on a local partition.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] {r : ℕ}

/-- A linear bound on the cell indicators controls the whole coordinate algebra. -/
theorem cellBasis_bound (hr : r ≤ 8) (v : Diag r →ₗ[ℝ] A) {C : ℝ} (hC : 0 ≤ C)
    (hv : ∀ i, ‖v ((Pi.basisFun ℝ (Fin r)) i)‖ ≤ C) (x : Diag r) :
    ‖v x‖ ≤ 8 * C * ‖x‖ := by
  let b := Pi.basisFun ℝ (Fin r)
  calc
    ‖v x‖ = ‖∑ i, x i • v (b i)‖ := by
      conv_lhs => rw [← b.sum_repr x, map_sum]
      simp only [map_smul, b, Pi.basisFun_repr]
    _ ≤ ∑ _i : Fin r, ‖x‖ * C := by
      refine norm_sum_le_of_le _ fun i _ ↦ ?_
      rw [norm_smul]
      exact mul_le_mul (norm_le_pi_norm x i) (hv i) (norm_nonneg _) (norm_nonneg _)
    _ ≤ _ := by
      simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
      have h : (r : ℝ) ≤ 8 := by exact_mod_cast hr
      nlinarith [mul_le_mul_of_nonneg_right h (mul_nonneg (norm_nonneg x) hC)]

/-- Applying the linear estimate in each slot bounds a bilinear map from its table. -/
theorem cellTable_norm (hr : r ≤ 8) (B : Diag r →ₗ[ℝ] Diag r →ₗ[ℝ] A) {C : ℝ} (hC : 0 ≤ C)
    (hB : ∀ i j, ‖B ((Pi.basisFun ℝ (Fin r)) i) ((Pi.basisFun ℝ (Fin r)) j)‖ ≤ C)
    (x y : Diag r) : ‖B x y‖ ≤ 64 * C * ‖x‖ * ‖y‖ := by
  have hh (i : Fin r) := cellBasis_bound hr (B ((Pi.basisFun ℝ (Fin r)) i)) hC (hB i) y
  have h := cellBasis_bound hr (B.flip y) (by positivity) hh x
  change ‖B x y‖ ≤ _ at h
  linarith

end AlmostIdempotent.N2
