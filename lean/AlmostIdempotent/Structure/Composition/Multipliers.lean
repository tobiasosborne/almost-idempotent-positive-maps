/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
public import AlmostIdempotent.Approx.EffectiveConstants
public import Mathlib.Analysis.InnerProductSpace.PiL2

/-!
# Reassembling the corrected Euclidean multipliers

On each common input the corrected coordinate multipliers give an orthogonal
family of equal lengths. Parseval then gives norm composition of the tensor.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped RealInnerProductSpace

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

/-- An orthogonal multiplier family with bounded coordinate displacements gives a
norm-composition product close to the given bilinear tensor (t2-effective 3.1). -/
theorem tensor_of_orthogonal_multipliers {n : ℕ} (hn : n ≤ 8) (b : OrthonormalBasis (Fin n) ℝ V)
    (B : Product V) (J : Fin n → Module.End ℝ V) {u : ℝ} (hu : 0 ≤ u)
    (hj : ∀ i j y, ⟪J i y, J j y⟫ = if i = j then ‖y‖ ^ 2 else 0)
    (he : ∀ i y, ‖J i y - B (b i) y‖ ≤ 10 ^ 16 * u * ‖y‖) :
    ∃ M : Product V, (∀ x y, ‖M x y‖ = ‖x‖ * ‖y‖) ∧
      ∀ x y, ‖M x y - B x y‖ ≤ polarFactor * u * ‖x‖ * ‖y‖ := by
  let M : Product V := ∑ i, (innerSL ℝ (b i)).toLinearMap.smulRight (J i)
  have hM (x y : V) : M x y = ∑ i, ⟪b i, x⟫ • J i y := by
    simp [M, LinearMap.sum_apply]
  refine ⟨M, ?_, ?_⟩
  · intro x y
    have hh : ‖M x y‖ ^ 2 = ‖x‖ ^ 2 * ‖y‖ ^ 2 := by
      rw [← real_inner_self_eq_norm_sq, hM, sum_inner]
      simp_rw [inner_sum, real_inner_smul_left, real_inner_smul_right, hj]
      simp only [mul_ite, mul_zero, Finset.sum_ite_eq, Finset.mem_univ, ite_true]
      simp_rw [← mul_assoc, ← sq]
      rw [← Finset.sum_mul, b.sum_sq_inner_right]
    nlinarith [norm_nonneg (M x y), mul_nonneg (norm_nonneg x) (norm_nonneg y),
      sq_nonneg (‖M x y‖ - ‖x‖ * ‖y‖)]
  · intro x y
    have hB : B x y = ∑ i, ⟪b i, x⟫ • B (b i) y := by
      conv_lhs => rw [← b.sum_repr' x]
      simp [map_sum, LinearMap.sum_apply]
    rw [hM, hB, ← Finset.sum_sub_distrib]
    apply (norm_sum_le ..).trans
    calc
      _ ≤ ∑ _i : Fin n, ‖x‖ * (10 ^ 16 * u * ‖y‖) := by
        apply Finset.sum_le_sum
        intro i _
        rw [← smul_sub, norm_smul]
        gcongr
        · simpa using norm_inner_le_norm (𝕜 := ℝ) (b i) x
        · apply he
      _ ≤ polarFactor * u * ‖x‖ * ‖y‖ := by
        simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
        have hn' : (n : ℝ) ≤ 8 := by exact_mod_cast hn
        calc
          _ ≤ 8 * (‖x‖ * (10 ^ 16 * u * ‖y‖)) := by gcongr
          _ ≤ _ := by
            unfold polarFactor
            nlinarith [mul_nonneg (mul_nonneg hu (norm_nonneg x)) (norm_nonneg y)]

end AlmostIdempotent.N2
