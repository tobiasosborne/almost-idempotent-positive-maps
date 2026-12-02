/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Coordinates
public import AlmostIdempotent.Factorization.RectangularLift
public import AlmostIdempotent.Jordan.Models.Instances
public import Mathlib.Analysis.Normed.Module.Normalize

/-!
# Extending square bounds and shifting projections

## Implementation notes

The square estimate extends to the ball by a difference of two squares. For the anchor
projection, bounding its symmetry controls the negative part of the signed image.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Subtracting the squares of (1+x)/2 and (1−x)/2 extends a square estimate to
all inputs with a factor of two. This avoids choosing positive and negative spectral parts. -/
theorem close_of_square_bound {B Y : Type*} [UnitalJBAlgebra B] [NormedAddCommGroup Y]
    [NormedSpace ℝ Y] (D V : B →ₗ[ℝ] Y) (c : ℝ)
    (hs : ∀ b : B, ‖b‖ ≤ 1 → ‖D (b * b) - V (b * b)‖ ≤ c) : Close (2 * c) D V := by
  have hn : ‖(1 : B)‖ ≤ 1 := by
    have := IsJBNorm.norm_sq (1 : B)
    rw [one_mul] at this
    nlinarith [sq_nonneg (‖(1 : B)‖ - 1)]
  have hunit (x : B) (hx : ‖x‖ ≤ 1) : ‖(D - V) x‖ ≤ 2 * c := by
    let a := (2 : ℝ)⁻¹ • (1 + x)
    let b := (2 : ℝ)⁻¹ • (1 - x)
    have ha : ‖a‖ ≤ 1 := by
      dsimp only [a]
      rw [norm_smul]
      norm_num
      linarith [norm_add_le (1 : B) x]
    have hb : ‖b‖ ≤ 1 := by
      dsimp only [b]
      rw [norm_smul]
      norm_num
      linarith [norm_sub_le (1 : B) x]
    have he : x = a * a - b * b := by
      simp only [a, b, smul_mul_assoc, mul_smul_comm, add_mul, sub_mul, mul_add,
        mul_sub, one_mul, mul_one]
      module
    calc
      _ = ‖(D - V) (a * a) - (D - V) (b * b)‖ := by rw [← map_sub, ← he]
      _ ≤ ‖(D - V) (a * a)‖ + ‖(D - V) (b * b)‖ := norm_sub_le _ _
      _ ≤ _ := (add_le_add (hs a ha) (hs b hb)).trans_eq (two_mul c).symm
  intro x
  by_cases hx : x = 0
  · simp [hx]
  change ‖(D - V) x‖ ≤ _
  calc
    _ = ‖(D - V) (‖x‖ • NormedSpace.normalize x)‖ := by rw [NormedSpace.norm_smul_normalize]
    _ = ‖x‖ * ‖(D - V) (NormedSpace.normalize x)‖ := by rw [map_smul, norm_smul, norm_norm]
    _ ≤ ‖x‖ * (2 * c) := mul_le_mul_of_nonneg_left
      (hunit _ (NormedSpace.norm_normalize hx).le) (norm_nonneg _)
    _ = _ := mul_comm _ _

/-- The order-unit norm of a model projection and of its associated symmetry is at
most one, including for a zero-dimensional realization. -/
theorem projection_bounds {s : ModelSpec} (hs : s.albert = 0) {q : JBModel s} (hq : q * q = q) :
    ‖q‖ ≤ 1 ∧ ‖(2 : ℝ) • q - 1‖ ≤ 1 := by
  obtain ⟨n, j, h₁, hn, hm⟩ := specialRealization hs
  let Q := (j q).val
  have hp : IsStarProjection Q := by
    refine ⟨?_, (j q).property⟩
    have he := congrArg Subtype.val (hm q q)
    rw [hq, coe_jordanMul] at he
    change Q * Q = Q
    calc
      _ = (2⁻¹ : ℝ) • (Q * Q + Q * Q) := by module
      _ = Q := he.symm
  have hu := Unitary.star_mul_self_of_mem hp.two_mul_sub_one_mem_unitary
  have hu' := congrArg norm hu
  rw [CStarRing.norm_star_mul_self] at hu'
  have hone : ‖(1 : Op (EuclideanSpace ℂ (Fin n)))‖ ≤ 1 := ContinuousLinearMap.norm_id_le
  have hz : ‖2 * Q - 1‖ ≤ 1 := by
    apply (sq_le_one_iff₀ (norm_nonneg _)).mp
    rw [sq, hu']
    exact hone
  refine ⟨(hn q).symm.le.trans hp.norm_le, ?_⟩
  rw [← hn, map_sub, map_smul, h₁]
  change ‖(2 : ℝ) • Q - 1‖ ≤ 1
  simpa only [two_smul, two_mul] using hz

/-- The signed image of a projection becomes positive after adding half the distortion
times the identity. The hypothesis on the symmetry uses the global model unit. -/
theorem signed_shift_nonneg (h : Small v η δ) (p : Signed v) (q : JBModel s)
    (hq : ‖(2 : ℝ) • q - 1‖ ≤ 1) :
    0 ≤ (p.D q : Op E) + (δ / 2) • (1 : Op E) := by
  let z := p.D ((2 : ℝ) • q - 1)
  have hz : ‖(z : Op E)‖ ≤ 1 + δ := by
    exact ((signedBounds h p).2.2.2.2.1 _).trans
      ((mul_le_mul_of_nonneg_left hq (by linarith [h.delta_nonneg])).trans_eq (mul_one _))
  have hl := z.property.neg_algebraMap_norm_le_self
  rw [Algebra.algebraMap_eq_smul_one] at hl
  have hm : ‖(z : Op E)‖ • (1 : Op E) ≤ (1 + δ) • 1 :=
    smul_le_smul_of_nonneg_right hz zero_le_one
  have he : 0 ≤ (1 + δ) • (1 : Op E) + (z : Op E) :=
    neg_le_iff_add_nonneg'.mp ((neg_le_neg hm).trans hl)
  have heq : (z : Op E) = (2 : ℝ) • (p.D q : Op E) - (1 : Op E) := by
    simp [z, (signedBounds h p).1]
  rw [heq] at he
  have h₀ := smul_nonneg (show (0 : ℝ) ≤ 2⁻¹ by norm_num) he
  convert h₀ using 1
  module

end AlmostIdempotent.Factorization
