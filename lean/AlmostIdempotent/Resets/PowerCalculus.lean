/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.ClassUnit
public import AlmostIdempotent.Resets.PowerCalculus.Polarization
public import AlmostIdempotent.Resets.PowerCalculus.Recurrence
public import Mathlib.Algebra.Polynomial.Degree.Support

/-!
# Polynomial calculus for a small generator (t2-reset-linf 1.1–3)

Powers have the parenthesization of iterated left multiplication. Coefficient norms are finite sums.

## Implementation notes

Polarizing the cubic Jordan defect gives a recurrence for the multipliers of the left powers.
The small generator contracts by one half, so product errors remain bounded along each power.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Evaluation with the specified left powers (t2-reset-linf 1.3). -/
noncomputable def polyValue (m : Product A) (e u : A) (p : Polynomial ℝ) : A :=
  ∑ j ∈ p.support, p.coeff j • ((m u) ^ j) e

/-- Coefficient one-norm from the power estimates (t2-reset-linf 1.3). -/
noncomputable def coefficientSum (p : Polynomial ℝ) : ℝ := ∑ j ∈ p.support, |p.coeff j|

/-- Analytic hypotheses for the unital power recurrence (t2-reset-linf 1.1). -/
structure PowerInput (m : Product A) (e : A) (η : ℝ) : Prop where
  /-- Nonnegative residual parameter. -/
  nonneg : 0 ≤ η
  /-- Exact unit for the chosen product. -/
  unit : UnitAction m e
  /-- Size of the unit. -/
  normUnit : ‖e‖ ≤ 2
  /-- Symmetry of the multiplication. -/
  comm : ∀ x y, m x y = m y x
  /-- Crude product estimate in the original norm. -/
  bounded : ∀ x y, ‖m x y‖ ≤ 2 * ‖x‖ * ‖y‖
  /-- Bound on the cubic commutator. -/
  jordan : ∀ x y, ‖m x (m (m x x) y) - m (m x x) (m x y)‖ ≤ η * ‖x‖ ^ 3 * ‖y‖

/-- The multiplier of a small generator contracts by a factor of two. -/
private theorem small_mul {m : Product A} {e u : A} {η : ℝ} (H : PowerInput m e η)
    (hu : ‖u‖ ≤ 1 / 4) (x : A) : ‖m u x‖ ≤ (1 / 2 : ℝ) * ‖x‖ := by
  apply (H.bounded u x).trans
  gcongr
  linarith

/-- All the left powers, including the unit, have norm at most two. -/
theorem leftPower_norm_le {m : Product A} {e u : A} {η : ℝ} (H : PowerInput m e η)
    (hu : ‖u‖ ≤ 1 / 4) (j : ℕ) : ‖((m u) ^ j) e‖ ≤ 2 := by
  induction j with
  | zero => simpa using H.normUnit
  | succ j ih =>
    rw [pow_succ', mul_apply_eq_comp]
    linarith [small_mul H hu (((m u) ^ j) e)]

/-- Commutator recurrence for iterated powers of a small element (t2-reset-linf 1.2). -/
theorem powerCommutators {m : Product A} {e u : A} {η : ℝ} (H : PowerInput m e η)
    (hu : ‖u‖ ≤ 1 / 4) (i j : ℕ) (x : A) :
    let T := fun k : ℕ ↦ m (((m u) ^ k) e)
    ‖(T i * T j - T j * T i) x‖ ≤ powerGrowth ^ (i + j) * η * ‖x‖ := by
  let a := fun k : ℕ ↦ ((m u) ^ k) e
  have ha (k : ℕ) : a (k + 1) = m u (a k) := by simp [a, pow_succ']
  have ha₁ : a 1 = u := by rw [show 1 = 0 + 1 by rfl, ha, H.comm]; exact H.unit _
  let T (k : ℕ) : A →L[ℝ] A := (m (a (k + 1))).mkContinuous _ (H.bounded _)
  have ht (k : ℕ) : ‖T k‖ ≤ 2 * ‖a (k + 1)‖ :=
    LinearMap.mkContinuous_norm_le _ (by positivity) _
  have hn := H.nonneg
  have hb (k : ℕ) : ‖a (k + 1)‖ ≤ 1 := by
    rw [ha]
    linarith [small_mul H hu (a k), leftPower_norm_le H hu k]
  have hT (k : ℕ) : ‖T k‖ ≤ 2 := by linarith [ht k, hb k]
  have hP : ‖T 0‖ ≤ 1 := by have := ht 0; rw [ha₁] at this; linarith
  have hQ : ‖T 1‖ ≤ 1 := by
    have := ht 1
    rw [ha, ha₁] at this
    linarith [small_mul H hu u]
  have hPQ : ‖T 0 * T 1 - T 1 * T 0‖ ≤ η := by
    apply ContinuousLinearMap.opNorm_le_of_unit_norm hn
    intro k hk
    change ‖m (a 1) (m (a 2) k) - m (a 2) (m (a 1) k)‖ ≤ η
    rw [show a 2 = m u (a 1) from ha 1, ha₁]
    have hJ := H.jordan u k
    rw [hk, mul_one] at hJ
    exact hJ.trans (mul_le_of_le_one_right hn (pow_le_one₀ (norm_nonneg _) (by linarith)))
  have hr (k : ℕ) : ‖T (k + 2) - (T 0 * T (k + 1) + T 0 * T (k + 1) + T k * T 1 -
      T k * (T 0 * T 0) - (T 0 * T 0) * T k)‖ ≤ 28 * η := by
    apply ContinuousLinearMap.opNorm_le_of_unit_norm (by positivity)
    intro z hz
    change ‖m (a (k + 3)) z - (m (a 1) (m (a (k + 2)) z) + m (a 1) (m (a (k + 2)) z) +
      m (a (k + 1)) (m (a 2) z) - m (a (k + 1)) (m (a 1) (m (a 1) z)) -
      m (a 1) (m (a 1) (m (a (k + 1)) z)))‖ ≤ _
    rw [ha (k + 2), ha (k + 1), ha 1, ha₁]
    exact jordanPowerRelation hn H.comm H.jordan (by linarith) (hb k) hz.le
  have hPP : ‖T 0 * T 0 - T 0 * T 0‖ ≤ η := by simpa using hn
  have hQQ : ‖T 1 * T 1 - T 1 * T 1‖ ≤ η := by simpa using hn
  have hQP : ‖T 1 * T 0 - T 0 * T 1‖ ≤ η := by rwa [norm_sub_rev]
  dsimp only
  cases i with
  | zero =>
    simpa [powerGrowth, show m e = 1 from LinearMap.ext H.unit] using
      (show 0 ≤ (100 : ℝ) ^ j * η * ‖x‖ by positivity)
  | succ i =>
    cases j with
    | zero =>
      simpa [powerGrowth, show m e = 1 from LinearMap.ext H.unit] using
        (show 0 ≤ (100 : ℝ) ^ (i + 1) * η * ‖x‖ by positivity)
    | succ j =>
      let β : ℝ := 100 ^ (j + 1) * η
      have hηβ : η ≤ β := le_mul_of_one_le_left hn (one_le_pow₀ (by norm_num))
      have c₀ := powerRecurrence_bound T (T 0) le_rfl hn (hT 0) hT hP hQ hPP hQP hr j
      have c₁ := powerRecurrence_bound T (T 1) le_rfl hn (hT 1) hT hP hQ hPQ hQQ hr j
      rw [norm_sub_rev] at c₀ c₁
      have hi := powerRecurrence_bound T (T j) hηβ (hn.trans hηβ) (hT j) hT hP hQ c₀ c₁ hr i
      calc
        _ ≤ ‖T i * T j - T j * T i‖ * ‖x‖ := (T i * T j - T j * T i).le_opNorm x
        _ ≤ (100 ^ (i + 1) * β) * ‖x‖ := by gcongr
        _ = _ := by simp [β, powerGrowth, pow_add, mul_assoc]

/-- Commuting one small multiplier at a time gives a geometric sum, uniformly
in the exponent of the second factor. -/
private theorem power_product {m : Product A} {e u : A} {η : ℝ} (H : PowerInput m e η)
    (hu : ‖u‖ ≤ 1 / 4) {i : ℕ} (hi : i ≤ 32) (j : ℕ) :
    ‖m (((m u) ^ i) e) (((m u) ^ j) e) - ((m u) ^ (i + j)) e‖ ≤ powerProductBound * η := by
  let a := fun k : ℕ ↦ ((m u) ^ k) e
  have hs (k : ℕ) : a (k + 1) = m u (a k) := by
    simp [a, pow_succ']
  have h1 : a 1 = u := by rw [show 1 = 0 + 1 by rfl, hs, H.comm]; exact H.unit _
  have hn := H.nonneg
  have hc : powerGrowth ^ (i + 1) ≤ 100 ^ 33 := by
    unfold powerGrowth
    exact pow_le_pow_right₀ (by norm_num) (by omega)
  change ‖m (a i) (a j) - a (i + j)‖ ≤ _
  induction j with
  | zero =>
    change ‖m (a i) e - a i‖ ≤ _
    rw [H.comm, H.unit, sub_self, norm_zero]
    unfold powerProductBound
    positivity
  | succ j ih =>
    have hcomm := powerCommutators H hu i 1 (a j)
    change ‖m (a i) (m (a 1) (a j)) - m (a 1) (m (a i) (a j))‖ ≤ _ at hcomm
    rw [h1] at hcomm
    have hc' : ‖m (a i) (m u (a j)) - m u (m (a i) (a j))‖ ≤ 100 ^ 33 * η * 2 :=
      hcomm.trans (by gcongr; exact leftPower_norm_le H hu j)
    change ‖m (a i) (a (j + 1)) - a ((i + j) + 1)‖ ≤ _
    rw [hs (i + j), hs j]
    have htri := norm_sub_le_norm_sub_add_norm_sub (m (a i) (m u (a j)))
      (m u (m (a i) (a j))) (m u (a (i + j)))
    rw [← map_sub] at htri
    have hcontract := small_mul H hu (m (a i) (a j) - a (i + j))
    unfold powerProductBound at ih ⊢
    linarith

/-- Expand evaluation on a product as a double sum without multiplying any
elements of the target algebra. -/
private theorem polyValue_mul (m : Product A) (e u : A) (p q : Polynomial ℝ) :
    polyValue m e u (p * q) =
      ∑ i ∈ p.support, ∑ j ∈ q.support, (p.coeff i * q.coeff j) • ((m u) ^ (i + j)) e := by
  let L : Polynomial ℝ →ₗ[ℝ] A := Polynomial.lsum
    (fun k ↦ (LinearMap.id : ℝ →ₗ[ℝ] ℝ).smulRight (((m u) ^ k) e))
  have mono (k : ℕ) (c : ℝ) : L (Polynomial.monomial k c) = c • ((m u) ^ k) e := by
    change (Polynomial.monomial k c).sum (fun n b ↦ b • ((m u) ^ n) e) = _
    exact Polynomial.sum_monomial_index c _ (zero_smul _ _)
  change L (p * q) = _
  rw [Polynomial.mul_eq_sum_sum]
  simp only [Polynomial.sum_def, map_sum, mono]

/-- Approximate multiplication of bounded-degree power polynomials (t2-reset-linf 1.3). -/
theorem polyProduct {m : Product A} {e u : A} {η : ℝ} (H : PowerInput m e η)
    (hu : ‖u‖ ≤ 1 / 4) (p q : Polynomial ℝ) (hp : p.natDegree ≤ 32) (hq : q.natDegree ≤ 32) :
    ‖m (polyValue m e u p) (polyValue m e u q) - polyValue m e u (p * q)‖ ≤
      powerProductBound * η * coefficientSum p * coefficientSum q := by
  have hdeg := max_le hp hq
  rw [polyValue_mul]
  let a := fun k : ℕ ↦ ((m u) ^ k) e
  change ‖m (∑ i ∈ p.support, p.coeff i • a i) (∑ j ∈ q.support, q.coeff j • a j) - _‖ ≤ _
  rw [LinearMap.map_sum₂]
  simp_rw [map_sum, LinearMap.map_smul₂, map_smul,
    smul_smul, ← Finset.sum_sub_distrib, ← smul_sub]
  calc
    _ ≤ ∑ i ∈ p.support, ∑ j ∈ q.support,
        |p.coeff i| * |q.coeff j| * (powerProductBound * η) := by
      refine norm_sum_le_of_le _ fun i hi ↦ norm_sum_le_of_le _ fun j _ ↦ ?_
      rw [norm_smul, Real.norm_eq_abs, abs_mul]
      gcongr
      exact power_product H hu
        ((p.le_natDegree_of_mem_supp i hi).trans ((le_max_left _ _).trans hdeg)) j
    _ = _ := by simp [coefficientSum, Finset.mul_sum, mul_assoc, mul_comm,
        mul_left_comm]

/-- The coefficient sum bounds the norm of polynomial evaluation. -/
theorem polyValue_norm {m : Product A} {e u : A} {η : ℝ} (H : PowerInput m e η)
    (hu : ‖u‖ ≤ 1 / 4) (p : Polynomial ℝ) :
    ‖polyValue m e u p‖ ≤ 2 * coefficientSum p := by
  unfold polyValue coefficientSum
  rw [Finset.mul_sum]
  refine norm_sum_le_of_le _ fun i _ ↦ ?_
  rw [norm_smul, Real.norm_eq_abs, mul_comm 2]
  gcongr
  exact leftPower_norm_le H hu i

/-- Two polynomial multipliers almost commute, with a bound in their degrees
and coefficient sums. -/
theorem polyValue_comm {m : Product A} {e u : A} {η : ℝ} (H : PowerInput m e η)
    (hu : ‖u‖ ≤ 1 / 4) (p q : Polynomial ℝ) (x : A) :
    ‖m (polyValue m e u p) (m (polyValue m e u q) x) -
      m (polyValue m e u q) (m (polyValue m e u p) x)‖ ≤
      powerGrowth ^ (p.natDegree + q.natDegree) * η * ‖x‖ *
        coefficientSum p * coefficientSum q := by
  let a := fun k : ℕ ↦ ((m u) ^ k) e
  have he (v w : Polynomial ℝ) : m (polyValue m e u v) (m (polyValue m e u w) x) =
      ∑ i ∈ v.support, ∑ j ∈ w.support,
        (v.coeff i * w.coeff j) • m (a i) (m (a j) x) := by
    unfold polyValue
    simp_rw [LinearMap.map_sum₂, map_sum, LinearMap.map_smul₂, map_smul, smul_smul]
    rfl
  rw [he, he, Finset.sum_comm (s := q.support) (t := p.support)]
  simp_rw [← Finset.sum_sub_distrib, mul_comm (q.coeff _) (p.coeff _), ← smul_sub]
  let C := powerGrowth ^ (p.natDegree + q.natDegree) * η * ‖x‖
  calc
    _ ≤ ∑ i ∈ p.support, ∑ j ∈ q.support, |p.coeff i| * |q.coeff j| * C := by
      refine norm_sum_le_of_le _ fun i hi ↦ norm_sum_le_of_le _ fun j hj ↦ ?_
      rw [norm_smul, Real.norm_eq_abs, abs_mul]
      apply mul_le_mul_of_nonneg_left _ (by positivity)
      apply (powerCommutators H hu i j x).trans
      have hη := H.nonneg
      unfold C powerGrowth
      gcongr <;> first | (solve | norm_num) | exact p.le_natDegree_of_mem_supp i hi |
        exact q.le_natDegree_of_mem_supp j hj
    _ = _ := by simp [C, coefficientSum, Finset.mul_sum, mul_assoc, mul_comm, mul_left_comm]

end AlmostIdempotent.N2
