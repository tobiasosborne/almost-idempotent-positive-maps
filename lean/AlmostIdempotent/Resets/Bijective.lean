/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Newton
public import AlmostIdempotent.Resets.Bijective.NormTest
public import AlmostIdempotent.Resets.Bijective.Minimum
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# B-reset onto the whole target (t2-reset-bijective 9–10)

The same theorem applies to a dictionary corner by using its range as the target type.

## Implementation notes

Minimize the target product error among maps with a displacement allowance
proportional to the improvement already obtained. Above the target error
one Newton step halves the error while staying within that allowance. This
also gives the exact reset when the ambient defect is zero.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- The bijective reset preserves the source and controls displacement (t2-reset-bijective 10). -/
theorem bijectiveReset {ε δ : ℝ} {m : Product A} {e : A} (ha : IsNormApproxJB ε m e)
    (s : ModelSpec) (v : JBModel s ≃ₗ[ℝ] A) (hv : IsApproxIncl δ (· * ·) 1
      (fun x y ↦ m x y) e v.toLinearMap) (hδ : δ ≤ bijectiveRadius) (hδ₀ : 0 ≤ δ) :
    ∃ w : JBModel s ≃ₗ[ℝ] A, IsApproxIncl (resetConstB * ε) (· * ·) 1 (fun x y ↦ m x y)
      e w.toLinearMap ∧ ∀ x, ‖w x - v x‖ ≤ bijectiveMove * δ * ‖x‖ := by
  let _ := ha.finiteDimensional
  let _ := v.symm.finiteDimensional
  let V := v.toContinuousLinearEquiv.toContinuousLinearMap
  obtain ⟨b, L, ⟨hb, hLu, hdist, hL⟩, hmin⟩ := leastResetCandidate ha V hv hδ₀
  have hk : 0 ≤ sumK := by norm_num [sumK]
  have hmove : 0 ≤ bijectiveMove := by norm_num [bijectiveMove, sumK]
  have hsmall : δ + bijectiveMove * δ ≤ 0.001 := by
    norm_num [bijectiveMove, bijectiveRadius, sumK] at hδ ⊢
    linarith
  have hdist' (x) : ‖L x - v x‖ ≤ bijectiveMove * δ * ‖x‖ :=
    ((L - V).le_opNorm x).trans (mul_le_mul_of_nonneg_right
      (hdist.trans (mul_le_mul_of_nonneg_left (sub_le_self _ hb.1) hmove)) (norm_nonneg _))
  have hhi (x) : ‖L x‖ ≤ 1.01 * ‖x‖ := by
    have H := norm_le_norm_add_norm_sub' (L x) (v x)
    have hvx : ‖v x‖ ≤ (1 + δ) * ‖x‖ := hv.norm_le x
    nlinarith only [H, hdist' x, hvx, mul_le_mul_of_nonneg_right hsmall (norm_nonneg x),
      norm_nonneg x]
  have hlo (x) : 0.99 * ‖x‖ ≤ ‖L x‖ := by
    have H := norm_le_norm_add_norm_sub (L x) (v x)
    have hvx : (1 - δ) * ‖x‖ ≤ ‖v x‖ := hv.norm_ge x
    nlinarith only [H, hdist' x, hvx, mul_le_mul_of_nonneg_right hsmall (norm_nonneg x),
      norm_nonneg x]
  have hinj : Function.Injective L := LinearMap.ker_eq_bot.mp (LinearMap.ker_eq_bot'.mpr
    (fun x hx ↦ norm_le_zero_iff.mp (by
      have H := hlo x
      change L x = 0 at hx
      rw [hx, norm_zero] at H
      linarith)))
  let W := LinearEquiv.ofBijective L.toLinearMap
    ⟨hinj, (LinearMap.injective_iff_surjective_of_finrank_eq_finrank v.finrank_eq).mp hinj⟩
  have hW (x) : W x = L x := rfl
  have hfloor : b ≤ 2048 * sumK * ε := by
    by_contra! hfloor
    have hinv (x) : ‖W.symm x‖ ≤ 2 * ‖x‖ := by
      have hh := hlo (W.symm x)
      rw [← hW, W.apply_symm_apply] at hh
      linarith [norm_nonneg x]
    have htrans : TransferBound s m W (2 * b) := by
      intro x y
      change ‖W.symm (m (W x) (W y)) - x * y‖ ≤ _
      rw [show W.symm (m (W x) (W y)) - x * y = W.symm (m (W x) (W y) - W (x * y)) by simp]
      calc
        _ ≤ 2 * _ := hinv _
        _ ≤ 2 * (b * ‖x‖ * ‖y‖) := mul_le_mul_of_nonneg_left (hL x y) (by norm_num)
        _ = _ := by ring
    have hb₀ : 0 ≤ b := hb.1
    have ht : 4 * sumK * (2 * b) ≤ 1 / 2 := by
      have := hb.2
      norm_num [sumK, bijectiveRadius] at hδ ⊢
      linarith
    have hb' : 2 * b ≤ 1 / 4 := by
      have := hb.2
      norm_num [sumK, bijectiveRadius] at hδ
      linarith
    obtain ⟨g, hgu, hg, herr⟩ := bijectiveStep ha s W hLu
      (fun x ↦ (hhi x).trans (by linarith [norm_nonneg x])) hinv (by linarith [hb.1])
      hb' ht htrans
    let U := g.symm.trans W
    have hginv (x) : ‖g.symm x‖ ≤ 2 * ‖x‖ := by
      have H := norm_le_norm_add_norm_sub (g (g.symm x)) (g.symm x)
      have hd := (hg (g.symm x)).trans (mul_le_mul_of_nonneg_right ht (norm_nonneg _))
      rw [g.apply_symm_apply] at H hd
      linarith
    have hinc (x) : ‖U x - W x‖ ≤ (1.01 * 16 * sumK * b) * ‖x‖ := by
      change ‖W (g.symm x) - W x‖ ≤ _
      rw [← map_sub, hW]
      apply (hhi _).trans
      have h := hg (g.symm x)
      rw [g.apply_symm_apply, norm_sub_rev] at h
      calc
        _ ≤ 1.01 * ((4 * sumK * (2 * b)) * (2 * ‖x‖)) :=
          mul_le_mul_of_nonneg_left (h.trans
            (mul_le_mul_of_nonneg_left (hginv x) (by positivity))) (by norm_num)
        _ = _ := by ring
    have hUhi (x) : ‖U x‖ ≤ 1.5 * ‖x‖ := by
      apply (norm_le_norm_add_norm_sub' (U x) (W x)).trans
      apply (add_le_add (hhi x) (hinc x)).trans
      have hcoef : 1.01 + 1.01 * 16 * sumK * b ≤ 1.5 := by
        have := hb.2
        norm_num [sumK, bijectiveRadius] at hδ ⊢
        linarith
      nlinarith only [mul_le_mul_of_nonneg_right hcoef (norm_nonneg x)]
    have herr' : 1.5 * (newtonLinear * sumK * ε +
        newtonQuadratic * sumK ^ 2 * (2 * b) ^ 2) ≤ b / 2 := by
      have hquad : sumK ^ 2 * b ≤ 1 / 10000 := by
        have := hb.2
        norm_num [sumK, bijectiveRadius] at hδ ⊢
        linarith
      unfold newtonLinear newtonQuadratic
      nlinarith only [mul_le_mul_of_nonneg_right hquad hb.1, hfloor, hb.1]
    have hUprod (x y) : ‖m (U x) (U y) - U (x * y)‖ ≤ b / 2 * ‖x‖ * ‖y‖ := by
      have hid : m (U x) (U y) - U (x * y) = U (transferred m U x y - x * y) := by
        rw [map_sub]; exact congrArg (· - U (x * y)) (U.apply_symm_apply _).symm
      rw [hid]
      apply (hUhi _).trans
      nlinarith only [mul_le_mul_of_nonneg_left (herr x y) (by norm_num : (0 : ℝ) ≤ 1.5),
        mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right herr' (norm_nonneg x))
          (norm_nonneg y)]
    have hUdist : ‖U.toContinuousLinearEquiv.toContinuousLinearMap - V‖ ≤
        bijectiveMove * (δ - b / 2) := by
      apply ContinuousLinearMap.opNorm_le_bound _ (mul_nonneg hmove (by linarith [hb.1, hb.2]))
      intro x
      change ‖U x - v x‖ ≤ _
      apply (norm_sub_le_norm_sub_add_norm_sub _ (W x) _).trans
      have h := ((L - V).le_opNorm x).trans (mul_le_mul_of_nonneg_right hdist (norm_nonneg x))
      change ‖W x - v x‖ ≤ _ at h
      unfold bijectiveMove at h ⊢
      nlinarith only [hinc x, h, mul_nonneg (mul_nonneg hk hb.1) (norm_nonneg x)]
    have hle := hmin (b / 2) U.toContinuousLinearEquiv.toContinuousLinearMap
      ⟨⟨by linarith [hb.1], by linarith [hb.1, hb.2]⟩,
        by change W (g.symm 1) = e; rw [g.symm_apply_eq.mpr hgu.symm]; exact hLu,
        hUdist, hUprod⟩
    have hε := (abs_nonneg _).trans ha.norm_unit
    linarith [mul_nonneg hk hε]
  exact ⟨W, resetNormTest ha s W hLu hlo hhi hfloor hL, hdist'⟩

end AlmostIdempotent.N2
