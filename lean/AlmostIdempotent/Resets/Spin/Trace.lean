/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Linearization
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.Tactic.Module

/-!
# The trace-free vector cochain of a spin factor

## Implementation notes

Differentiate the cubic on the diagonal at a unit vector. The parallelogram law bounds the
sum of the cubes at the two signs by eight. Tracing the derivative over its increment then
recovers the whole diagonal value, without choosing a basis adapted to the unit vector.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped InnerProductSpace

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- The vector component of the spin variation on pure vectors. -/
def spinCubic (V : Product E) (x y : E) : E :=
  ⟪V x x, y⟫_ℝ • x - ⟪x, y⟫_ℝ • V x x

/-- Linear coefficient of the cubic in the increment. -/
private def spinTangent (V : Product E) (x u y : E) : E :=
  (2 * ⟪V x u, y⟫_ℝ) • x + ⟪V x x, y⟫_ℝ • u - ⟪u, y⟫_ℝ • V x x -
    (2 * ⟪x, y⟫_ℝ) • V x u

/-- The odd difference extracts the linear coefficient and one copy of the cubic. -/
private theorem spinTangentBound (V : Product E) (hs : ∀ x y, V x y = V y x)
    {D : ℝ} (h₀ : 0 ≤ D) (hD : ∀ x y, ‖spinCubic V x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖)
    {x u : E} (hx : ‖x‖ = 1) (hu : ‖u‖ = 1) (y : E) :
    ‖spinTangent V x u y‖ ≤ 5 * D * ‖y‖ := by
  have eqn : spinTangent V x u y =
      (1 / 2 : ℝ) • (spinCubic V (x + u) y - spinCubic V (x - u) y) - spinCubic V u y := by
    simp only [spinTangent, spinCubic, map_add, map_sub, LinearMap.add_apply, LinearMap.sub_apply,
      hs u x, inner_add_left, inner_sub_left]
    module
  have hp : ‖x + u‖ ≤ 2 := by linarith [norm_add_le x u]
  have hn : ‖x - u‖ ≤ 2 := by linarith [norm_sub_le x u]
  have hsum : ‖x + u‖ ^ 3 + ‖x - u‖ ^ 3 ≤ 8 := by
    have h := parallelogram_law_with_norm ℝ x u
    rw [hx, hu] at h
    nlinarith only [h, mul_nonneg (sq_nonneg ‖x + u‖) (sub_nonneg.mpr hp),
      mul_nonneg (sq_nonneg ‖x - u‖) (sub_nonneg.mpr hn)]
  rw [eqn]
  apply (norm_sub_le ..).trans
  rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2)]
  calc
    _ ≤ 1 / 2 * (D * ‖x + u‖ ^ 3 * ‖y‖ + D * ‖x - u‖ ^ 3 * ‖y‖) +
        D * ‖u‖ ^ 3 * ‖y‖ := by
      gcongr
      · exact norm_sub_le_of_le (hD _ _) (hD _ _)
      · exact hD _ _
    _ ≤ _ := by
      rw [hu]
      nlinarith only [mul_nonneg (mul_nonneg h₀ (norm_nonneg y)) (sub_nonneg.mpr hsum)]

/-- A trace-free symmetric vector cochain is controlled by its spin variation. -/
theorem spin_traceFree_bound {ι : Type*} [Fintype ι] (v : OrthonormalBasis ι ℝ E)
    (V : Product E) (hs : ∀ x y, V x y = V y x)
    (htr : ∀ x, ∑ i, ⟪v i, V x (v i)⟫_ℝ = 0) {D : ℝ} (h₀ : 0 ≤ D)
    (hD : ∀ x y, ‖spinCubic V x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖) (x y : E) :
    ‖V x y‖ ≤ 5 * D * ‖x‖ * ‖y‖ := by
  classical
  have unitSquare (a : E) (ha : ‖a‖ = 1) : ‖V a a‖ ≤ 5 * D := by
    let w := V a a
    have hsum (z : E) :
        ∑ i, ⟪v i, spinTangent V a (v i) z⟫_ℝ = (Fintype.card ι + 1 : ℝ) * ⟪w, z⟫_ℝ := by
      have hrepr := congrArg (fun t ↦ ⟪V a t, z⟫_ℝ) (v.sum_repr' a)
      simp only [map_sum, map_smul, sum_inner, real_inner_smul_left] at hrepr
      simp only [spinTangent, inner_sub_right, inner_add_right, real_inner_smul_right,
        real_inner_self_eq_norm_sq, v.orthonormal.norm_eq_one, one_pow, mul_one,
        Finset.sum_sub_distrib,
        Finset.sum_add_distrib, Finset.sum_const, nsmul_eq_mul]
      simp_rw [show ∀ i, 2 * ⟪V a (v i), z⟫_ℝ * ⟪v i, a⟫_ℝ =
          2 * (⟪v i, a⟫_ℝ * ⟪V a (v i), z⟫_ℝ) by intro i; ring,
        show ∀ i, ⟪v i, z⟫_ℝ * ⟪v i, V a a⟫_ℝ = ⟪V a a, v i⟫_ℝ * ⟪v i, z⟫_ℝ by
          intro i; rw [real_inner_comm (v i) (V a a), mul_comm]]
      rw [← Finset.mul_sum, hrepr, v.sum_inner_mul_inner, ← Finset.mul_sum, htr]
      simp [w]
      ring
    have estimate : (Fintype.card ι + 1 : ℝ) * ⟪w, w⟫_ℝ ≤ Fintype.card ι * (5 * D * ‖w‖) := by
      rw [← hsum]
      calc
        _ ≤ ∑ _i : ι, 5 * D * ‖w‖ := Finset.sum_le_sum fun i _ ↦ by
          simpa only [v.orthonormal.norm_eq_one i, one_mul] using
            (real_inner_le_norm (v i) (spinTangent V a (v i) w)).trans
              (mul_le_mul_of_nonneg_left (spinTangentBound V hs h₀ hD ha
                (v.orthonormal.norm_eq_one i) w) (norm_nonneg _))
        _ = _ := by simp
    rw [real_inner_self_eq_norm_sq] at estimate
    by_cases hw : ‖w‖ = 0
    · change ‖w‖ ≤ _
      rw [hw]
      positivity
    have hcard : (0 : ℝ) ≤ Fintype.card ι := by positivity
    by_contra! h
    change 5 * D < ‖w‖ at h
    have hp := mul_pos (lt_of_le_of_ne (norm_nonneg w) (Ne.symm hw)) (sub_pos.mpr h)
    nlinarith only [estimate, hp, mul_nonneg hcard hp.le, sq_nonneg ‖w‖,
      mul_nonneg (norm_nonneg w) (by positivity : 0 ≤ 5 * D)]
  have square (a : E) : ‖V a a‖ ≤ 5 * D * ‖a‖ ^ 2 := by
    by_cases ha : a = 0
    · simp [ha]
    have h := unitSquare _ (NormedSpace.norm_normalize ha)
    calc
      _ = ‖V (‖a‖ • NormedSpace.normalize a) (‖a‖ • NormedSpace.normalize a)‖ := by simp
      _ = ‖a‖ ^ 2 * ‖V (NormedSpace.normalize a) (NormedSpace.normalize a)‖ := by
        simp only [map_smul, LinearMap.smul_apply, norm_smul, norm_norm, sq, mul_assoc]
      _ ≤ ‖a‖ ^ 2 * (5 * D) := by gcongr
      _ = _ := by ring
  have unitPair (a b : E) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) : ‖V a b‖ ≤ 5 * D := by
    have eqn : (4 : ℝ) • V a b = V (a + b) (a + b) - V (a - b) (a - b) := by
      simp only [map_add, map_sub, LinearMap.add_apply, LinearMap.sub_apply, hs b a]
      module
    have h := norm_sub_le_of_le (square (a + b)) (square (a - b))
    rw [← eqn, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 4),
      ← mul_add, parallelogram_law_with_norm ℝ, ha, hb] at h
    linarith
  by_cases hx : x = 0
  · simp [hx]
  by_cases hy : y = 0
  · simp [hy]
  calc
    _ = ‖V (‖x‖ • NormedSpace.normalize x) (‖y‖ • NormedSpace.normalize y)‖ := by simp
    _ = ‖x‖ * (‖y‖ * ‖V (NormedSpace.normalize x) (NormedSpace.normalize y)‖) := by
      simp only [map_smul, LinearMap.smul_apply, norm_smul, norm_norm]
      ring
    _ ≤ ‖x‖ * (‖y‖ * (5 * D)) := by
      gcongr
      exact unitPair _ _ (NormedSpace.norm_normalize hx) (NormedSpace.norm_normalize hy)
    _ = _ := by ring

end AlmostIdempotent.N2
