/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Inputs.Lieb
public import AlmostIdempotent.Inputs.PowersStormer

/-!
# Hilbert–Schmidt estimates for a mixture of two endpoint densities

## Implementation notes

Convexity of skew information combines the two endpoint variances. Powers–Størmer
transfers the resulting estimate to any nearby density in the dual trace norm.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.TraceMixture

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

local notation "B" => (E →L[ℂ] E)
local notation "tr" => ContinuousLinearMap.reTraceLinear (E := E)

/-- The unnormalized Hilbert–Schmidt norm in column form. -/
private noncomputable abbrev H (a : B) := Real.sqrt (tr (star a * a))

/-- The column family in an orthonormal basis realizes the Hilbert–Schmidt norm. -/
private theorem columns_norm (A : B) (b : OrthonormalBasis (Fin (Module.finrank ℂ E)) ℂ E) :
    H A = ‖WithLp.toLp 2 (fun i ↦ A (b i))‖ := by
  change Real.sqrt (LinearMap.trace ℂ E (star A * A).toLinearMap).re = _
  rw [norm_eq_sqrt_re_inner (𝕜 := ℂ), LinearMap.trace_eq_sum_inner _ b, PiLp.inner_apply]
  congr 2
  exact Finset.sum_congr rfl fun i _ ↦ A.adjoint_inner_right _ _

omit [FiniteDimensional ℂ E] in
/-- Trace rotation for two factors. -/
private theorem rotate (a b : B) : tr (a * b) = tr (b * a) :=
  congrArg Complex.re (LinearMap.trace_mul_comm ℂ a.toLinearMap b.toLinearMap)

/-- Adjoint invariance of the column norm. -/
private theorem adj_norm (a : B) : H (star a) = H a := by
  simp only [H, star_star, rotate a (star a)]

/-- The column norm satisfies the triangle inequality for subtraction. -/
private theorem sub_norm (a b : B) : H (a - b) ≤ H a + H b := by
  let e := stdOrthonormalBasis ℂ E
  let col (x : B) := WithLp.toLp 2 (fun i ↦ x (e i))
  have hc : col (a - b) = col a - col b := by ext i; simp [col]
  simp only [columns_norm _ e]
  change ‖col (a - b)‖ ≤ _
  rw [hc]
  exact norm_sub_le _ _

/-- Left multiplication acts on each column with its operator norm. -/
private theorem left_norm (a b : B) : H (a * b) ≤ ‖a‖ * H b := by
  let e := stdOrthonormalBasis ℂ E
  have hn (T : B) : H T = Real.sqrt (∑ i, ‖T (e i)‖ ^ 2) := by
    rw [columns_norm _ e, PiLp.norm_eq_of_L2]
  rw [hn, hn, ← Real.sqrt_sq (norm_nonneg a), ← Real.sqrt_mul (sq_nonneg _), Finset.mul_sum]
  apply Real.sqrt_le_sqrt (Finset.sum_le_sum fun i _ ↦ ?_)
  rw [← mul_pow]
  exact pow_le_pow_left₀ (norm_nonneg _) (a.le_opNorm _) 2

/-- The square of the column norm is the trace of the Gram operator. -/
private theorem square_norm (a : B) : H a ^ 2 = tr (star a * a) :=
  Real.sq_sqrt (Complex.re_le_re ((ContinuousLinearMap.nonneg_iff_isPositive.mp
    (star_mul_self_nonneg a)).toLinearMap.trace_nonneg))

/-- Bounding the commutator by twice the column norm of a centered endpoint. -/
private theorem endpoint_variance (a : B) (ha : 0 ≤ a) (b : selfAdjoint B) :
    let S := CFC.sqrt a
    H (S * b.val - b.val * S) ^ 2 ≤ 4 * tr (a * ((b.val - 1) * (b.val - 1))) := by
  let S := CFC.sqrt a
  let x := b.val - 1
  have hS : star S = S := (CFC.sqrt_nonneg a).isSelfAdjoint.star_eq
  have hx : star x = x := by simp [x, b.property.star_eq]
  have h₁ : H (S * b.val - b.val * S) ≤ 2 * H (x * S) := by
    have eq : S * b.val - b.val * S = S * x - x * S := by dsimp [x]; noncomm_ring
    have eq' : S * x = star (x * S) := by rw [star_mul, hS, hx]
    simpa only [eq, eq', adj_norm, two_mul] using sub_norm (S * x) (x * S)
  have he : H (x * S) ^ 2 = tr (a * (x * x)) := by
    rw [square_norm, star_mul, hS, hx, ← mul_assoc (S * x) x, mul_assoc S x x,
      rotate _ S, ← mul_assoc, CFC.sqrt_mul_sqrt_self a ha]
  exact (pow_le_pow_left₀ (Real.sqrt_nonneg _) h₁ 2).trans_eq (by rw [mul_pow, he]; norm_num [x])

/-- The upper endpoint moment controls the variance of a hermitian near-contraction. -/
theorem variance_le (a : B) (ha : 0 ≤ a) (b : selfAdjoint B) {t δ s : ℝ} (ht : 0 ≤ t)
    (hu : tr a = t) (hδ : 0 ≤ δ) (hδ₁ : δ ≤ 1) (hs : δ ≤ s) (hb : ‖b‖ ≤ 1 + δ)
    (hm : t - 4 * (t * s) ≤ tr (a * b.val)) :
    tr (a * ((b.val - 1) * (b.val - 1))) ≤ 40 * (t * s) := by
  let S := CFC.sqrt a
  have hS : star S = S := (CFC.sqrt_nonneg a).isSelfAdjoint.star_eq
  have hSS : S * S = a := CFC.sqrt_mul_sqrt_self a ha
  have he : H (b.val * S) ^ 2 = tr (a * (b.val * b.val)) := by
    rw [square_norm, star_mul, hS, b.property.star_eq, ← mul_assoc (S * b.val) b.val,
      mul_assoc S b.val b.val, rotate _ S, ← mul_assoc, hSS]
  have htr : H S ^ 2 = t := by rw [square_norm, hS, hSS, hu]
  have hbound := (left_norm b.val S).trans (mul_le_mul_of_nonneg_right
    (show ‖b.val‖ ≤ 1 + δ from hb) (Real.sqrt_nonneg _))
  have hsq := pow_le_pow_left₀ (Real.sqrt_nonneg _) hbound 2
  rw [he, mul_pow, htr] at hsq
  have expand : a * ((b.val - 1) * (b.val - 1)) =
      a * (b.val * b.val) - a * b.val - a * b.val + a := by noncomm_ring
  rw [expand, map_add, map_sub, map_sub, hu]
  have hscale : (1 + δ) ^ 2 ≤ 1 + 3 * s := by nlinarith [mul_le_mul_of_nonneg_left hδ₁ hδ]
  nlinarith [mul_le_mul_of_nonneg_right hscale ht, mul_nonneg ht (hδ.trans hs)]

/-- A nearby two-endpoint mixture bounds the commutator with the square root of the density. -/
theorem commutator_le (d a m : B) (hd : 0 ≤ d) (ha : 0 ≤ a) (hm : 0 ≤ m)
    (b : selfAdjoint B) (hb : ‖b‖ ≤ 2) {s : ℝ} (hs : 0 ≤ s)
    (hdist : ∀ X : selfAdjoint B, |tr ((d - (a + m)) * X.val)| ≤ 4 * s * ‖X‖)
    (hv : tr (a * ((b.val - 1) * (b.val - 1))) +
      tr (m * (((-b).val - 1) * ((-b).val - 1))) ≤ 40 * s) :
    Real.sqrt (tr (star (CFC.sqrt d * b.val - b.val * CFC.sqrt d) *
      (CFC.sqrt d * b.val - b.val * CFC.sqrt d))) ≤ 24 * Real.sqrt s := by
  let u := CFC.sqrt (a + m)
  let z := CFC.sqrt d - u
  let comm (x : B) := x * b.val - b.val * x
  have hmneg : H (CFC.sqrt m * (-b).val - (-b).val * CFC.sqrt m) = H (comm (CFC.sqrt m)) := by
    change H (CFC.sqrt m * -b.val - -b.val * CFC.sqrt m) = _
    rw [mul_neg, neg_mul, show -(CFC.sqrt m * b.val) - -(b.val * CFC.sqrt m) =
      -(comm (CFC.sqrt m)) by dsimp [comm]; abel]
    simp [H]
  have hmix := Inputs.lieb_skewInformation_add a m b.val ha hm b.property
  change tr (star (comm u) * comm u) ≤ _ at hmix
  have hsum : H (comm u) ^ 2 ≤ 160 * s := by
    have h₁ := endpoint_variance a ha b
    have h₂ := endpoint_variance m hm (-b)
    dsimp only at h₂
    rw [hmneg] at h₂
    rw [← square_norm] at hmix
    change _ ≤ tr (star (comm (CFC.sqrt a)) * _) + tr (star (comm (CFC.sqrt m)) * _) at hmix
    rw [← square_norm, ← square_norm] at hmix
    change H (comm (CFC.sqrt a)) ^ 2 ≤ _ at h₁
    linarith
  have hdist' := Inputs.powersStormer_sqrt_sub d (a + m) hd (add_nonneg ha hm)
    (show 0 ≤ 4 * s by positivity) hdist
  change tr (star z * z) ≤ _ at hdist'
  rw [← square_norm] at hdist'
  have hz : H z ≤ 2 * Real.sqrt s := by nlinarith [Real.sq_sqrt hs, Real.sqrt_nonneg s]
  have hμ : H (comm u) ≤ 13 * Real.sqrt s := by nlinarith [Real.sq_sqrt hs, Real.sqrt_nonneg s]
  have hsym (x : B) (hx : star x = x) : H (x * b.val) = H (b.val * x) := by
    rw [← adj_norm (x * b.val), star_mul, b.property.star_eq, hx]
  have hzstar : star z = z := by
    simp only [z, u, star_sub, (CFC.sqrt_nonneg d).isSelfAdjoint.star_eq,
      (CFC.sqrt_nonneg (a + m)).isSelfAdjoint.star_eq]
  have hdiff : H (comm z) ≤ 2 * (‖b‖ * H z) := by
    change _ ≤ 2 * (‖b.val‖ * H z)
    simpa only [comm, two_mul] using (sub_norm (z * b.val) (b.val * z)).trans
      (add_le_add ((hsym z hzstar).le.trans (left_norm b.val z)) (left_norm b.val z))
  have eq : comm (CFC.sqrt d) = comm u - -(comm z) := by dsimp [comm, z]; noncomm_ring
  have negnorm (x : B) : H (-x) = H x := by simp [H]
  change H (comm (CFC.sqrt d)) ≤ _
  rw [eq]
  have hh := sub_norm (comm u) (-(comm z))
  rw [negnorm] at hh
  nlinarith [mul_le_mul_of_nonneg_right hb (Real.sqrt_nonneg (tr (star z * z))),
    Real.sqrt_nonneg s]

end AlmostIdempotent.Factorization.TraceMixture
