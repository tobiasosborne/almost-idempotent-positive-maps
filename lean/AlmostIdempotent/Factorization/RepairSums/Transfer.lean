/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.RepairSums.Blocks
public import AlmostIdempotent.Factorization.QuadraticTransfer
public import AlmostIdempotent.Factorization.JordanRequirements
public import AlmostIdempotent.ForMathlib.Analysis.SignAverage

/-!
# Two independent sign averages for signed block sandwiches

## Implementation notes

Polarize the quadratic transfer in its two outer arguments. The trilinear diagonal estimate
retains precisely the terms with all three indices equal.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.RepairSums

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- The polarized discrepancy between the ambient sandwiches and the weighted model value. -/
private noncomputable def triple (A Z : (Block s → ℝ) →ₗ[ℝ] Op E) (Φ : Op E →ₗ[ℂ] Op E) :
    (Block s → ℝ) →ₗ[ℝ] (Block s → ℝ) →ₗ[ℝ] (Block s → ℝ) →ₗ[ℝ] Op E := by
  let f (a b d : Block s → ℝ) := (2⁻¹ : ℝ) • Φ (A a * Z b * A d + A d * Z b * A a) -
    Z (a * b * d)
  let L (a : Block s → ℝ) := LinearMap.mk₂ ℝ (f a)
    (fun b c d ↦ by
      simp only [f, map_add, add_mul, mul_add, smul_add]; abel)
    (fun t b d ↦ by
      simp only [f, map_smul, smul_mul_assoc, mul_smul_comm, ← smul_add, Φ.map_smul_of_tower,
        smul_sub, smul_comm (2⁻¹ : ℝ) t])
    (fun b c d ↦ by
      simp only [f, map_add, add_mul, mul_add, smul_add]; abel)
    (fun t b d ↦ by
      simp only [f, map_smul, smul_mul_assoc, mul_smul_comm, ← smul_add, Φ.map_smul_of_tower,
        smul_sub, smul_comm (2⁻¹ : ℝ) t])
  exact
    { toFun := L
      map_add' := fun a b ↦ LinearMap.ext fun c ↦ LinearMap.ext fun d ↦ by
        change f (a + b) c d = f a c d + f b c d
        simp only [f, map_add, add_mul, mul_add, smul_add]; abel
      map_smul' := fun t a ↦ LinearMap.ext fun b ↦ LinearMap.ext fun d ↦ by
        change f (t • a) b d = t • f a b d
        simp only [f, map_smul, smul_mul_assoc, mul_smul_comm, ← smul_add, Φ.map_smul_of_tower,
          smul_sub, smul_comm (2⁻¹ : ℝ) t] }

/-- In the center the quadratic representation just squares the weight. -/
private theorem quadratic_weights (a b : Block s → ℝ) (x : JBModel s) :
    quadratic (weights (1 : JBModel s) a) (weights x b) = weights x (a * a * b) := by
  simp only [quadratic, weights_one_mul, ← mul_assoc, two_smul, add_sub_cancel_right]

/-- Each quadratic transfer costs at most 340s times the input norm. -/
private theorem weightedQuadratic (h : Small v η δ) (p : Signed v) (x : JBModel s)
    (hu : ‖(1 : JBModel s)‖ ≤ 1) (a b : Block s → ℝ) (ha : ‖a‖ ≤ 1) (hb : ‖b‖ ≤ 1)
    (hc : 0 ≤ budget η δ) :
    let A := (rangeAlgebra Φ).subtype.comp (v.toLinearMap.comp (weights 1))
    let Z := (rangeAlgebra Φ).subtype.comp (v.toLinearMap.comp (weights x))
    ‖Φ (A a * Z b * A a) - Z (a * a * b)‖ ≤ 340 * budget η δ * ‖x‖ := by
  have hh := quadraticTransfer h p (weights 1 a) (weights x b)
  simp only [quadratic_weights, p.forward] at hh
  have h₁ := (weights_bound (1 : JBModel s) a).trans
    ((mul_le_of_le_one_left (norm_nonneg _) ha).trans hu)
  have h₂ := (weights_bound x b).trans (mul_le_of_le_one_left (norm_nonneg x) hb)
  refine hh.trans ?_
  unfold quadraticConst
  calc
    _ ≤ 340 * budget η δ * 1 ^ 2 * ‖x‖ := by gcongr
    _ = _ := by ring

/-- Polarization at the half-sum and half-difference bounds the trilinear discrepancy. -/
private theorem triple_bound (h : Small v η δ) (p : Signed v) (x : JBModel s)
    (hu : ‖(1 : JBModel s)‖ ≤ 1) (hc : 0 ≤ budget η δ)
    (a b d : Block s → ℝ) (ha : ‖a‖ ≤ 1) (hb : ‖b‖ ≤ 1) (hd : ‖d‖ ≤ 1) :
    let A := (rangeAlgebra Φ).subtype.comp (v.toLinearMap.comp (weights 1))
    let Z := (rangeAlgebra Φ).subtype.comp (v.toLinearMap.comp (weights x))
    ‖triple A Z Φ a b d‖ ≤ 680 * budget η δ * ‖x‖ := by
  intro A Z
  let l := (2⁻¹ : ℝ) • (a + d)
  let r := (2⁻¹ : ℝ) • (a - d)
  have hl : ‖l‖ ≤ 1 := by
    change ‖(2⁻¹ : ℝ) • (a + d)‖ ≤ 1
    rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2⁻¹)]
    linarith [norm_add_le a d]
  have hr : ‖r‖ ≤ 1 := by
    change ‖(2⁻¹ : ℝ) • (a - d)‖ ≤ 1
    rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2⁻¹)]
    linarith [norm_sub_le a d]
  have hm : l * l * b - r * r * b = a * b * d := by
    ext i
    change (2⁻¹ * (a i + d i)) * (2⁻¹ * (a i + d i)) * b i -
      (2⁻¹ * (a i - d i)) * (2⁻¹ * (a i - d i)) * b i = a i * b i * d i
    ring
  have ho : A l * Z b * A l - A r * Z b * A r =
      (2⁻¹ : ℝ) • (A a * Z b * A d + A d * Z b * A a) := by
    simp only [l, r, map_smul, map_add, map_sub, smul_mul_assoc, mul_smul_comm, smul_smul,
      add_mul, mul_add, mul_sub, sub_mul, smul_add, smul_sub]
    module
  have he : triple A Z Φ a b d =
      (Φ (A l * Z b * A l) - Z (l * l * b)) - (Φ (A r * Z b * A r) - Z (r * r * b)) := by
    change (2⁻¹ : ℝ) • Φ _ - Z (a * b * d) = _
    rw [← Φ.map_smul_of_tower, ← ho, map_sub, ← hm, map_sub]; abel
  rw [he]
  refine (norm_sub_le _ _).trans ((add_le_add (weightedQuadratic h p x hu l b hl hb hc)
    (weightedQuadratic h p x hu r b hr hb hc)).trans_eq ?_)
  ring

/-- The signed sandwiches follow the two-sign estimate uniformly in the number of blocks. -/
theorem signedSandwichSum (h : Small v η δ) (hs : s.albert = 0) (p : Signed v) (x : JBModel s)
    (hc : 0 ≤ budget η δ) :
    ‖(∑ i, compress h.data (p.D (part i 1)) (p.D (part i x))) - p.D x‖ ≤
      680 * budget η δ * ‖x‖ := by
  classical
  obtain ⟨n, j, hj, hjn, _⟩ := specialRealization hs
  have hu : ‖(1 : JBModel s)‖ ≤ 1 := by rw [← hjn, hj]; exact ContinuousLinearMap.norm_id_le
  let A := (rangeAlgebra Φ).subtype.comp (v.toLinearMap.comp (weights 1))
  let Z := (rangeAlgebra Φ).subtype.comp (v.toLinearMap.comp (weights x))
  let e (i : Block s) : Block s → ℝ := Pi.single i 1
  have he (i) : triple A Z Φ (e i) (e i) (e i) =
      (compress h.data (p.D (part i 1)) (p.D (part i x)) : Op E) - Z (e i) := by
    change (2⁻¹ : ℝ) • Φ (_ + _) - Z (e i * e i * e i) =
      Φ ((p.D (part i 1) : Op E) * (p.D (part i x) : Op E) * (p.D (part i 1) : Op E)) - _
    simp [A, Z, e, weights_single, p.forward, ← Pi.single_mul, ← two_smul ℝ, smul_smul,
      Φ.map_smul_of_tower]
  have hsum : ∑ i, Z (e i) = (p.D x : Op E) := by
    rw [← map_sum, p.forward]
    have hunit : ∑ i, e i = 1 := Finset.univ_sum_single (1 : Block s → ℝ)
    rw [hunit]
    change (v (weights x 1) : Op E) = _
    rw [weights_one hs]
  have ht := Fintype.norm_sum_trilinear_diagonal_le (triple A Z Φ) (by positivity)
    (triple_bound h p x hu hc)
  change ‖∑ i, triple A Z Φ (e i) (e i) (e i)‖ ≤ _ at ht
  change ‖((∑ i, compress h.data (p.D (part i 1)) (p.D (part i x)) : SA E) : Op E) -
    (p.D x : Op E)‖ ≤ _
  rw [AddSubmonoidClass.coe_finsetSum]
  simpa only [he, Finset.sum_sub_distrib, hsum] using ht

end AlmostIdempotent.Factorization.RepairSums
