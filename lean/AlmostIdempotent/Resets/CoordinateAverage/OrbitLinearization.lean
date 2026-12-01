/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.PowerCalculus
public import Mathlib.Tactic.Module

/-!
# Comparing the orbit correction to an inner derivation

## Implementation notes

The displacement from the polynomial map is linear in the original defect.
Thus only its linear contribution to the product test needs comparison with a
derivation. The product of two displacements is already quadratic.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
variable {m : Product A} {e : A} {η : ℝ}

/-- The inner derivation associated with two multipliers. -/
def innerMap (m : Product A) (a b : A) : Module.End ℝ A := m a * m b - m b * m a

/-- Each commutator satisfies the derivation identity on the ball of radius six. -/
private theorem innerMap_defect (H : PowerInput m e η) {a b x y : A}
    (ha : ‖a‖ ≤ 6) (hb : ‖b‖ ≤ 6) (hx : ‖x‖ ≤ 6) (hy : ‖y‖ ≤ 6) :
    let D := innerMap m a b
    ‖D (m x y) - m (D x) y - m x (D y)‖ ≤ 40000 * η := by
  let c : ℝ := 1 / 6
  have hn {v : A} (hv : ‖v‖ ≤ 6) : ‖c • v‖ ≤ 1 := by
    rw [norm_smul]
    norm_num [c, Real.norm_eq_abs]
    linarith
  have h := jordanDerivationRelation H.nonneg H.comm H.jordan (hn ha) (hn hb) (hn hx) (hn hy)
  let F (a b x y : A) := m a (m b (m x y)) - m b (m a (m x y)) -
    m (m a (m b x) - m b (m a x)) y - m x (m a (m b y) - m b (m a y))
  have he : F (c • a) (c • b) (c • x) (c • y) = c ^ 4 • F a b x y := by
    dsimp only [F]
    simp only [map_smul, LinearMap.smul_apply, map_sub, LinearMap.sub_apply ]
    module
  change ‖F (c • a) (c • b) (c • x) (c • y)‖ ≤ _ at h
  rw [he, norm_smul] at h
  norm_num [c, Real.norm_eq_abs] at h
  change ‖F a b x y‖ ≤ _
  linarith [H.nonneg]

/-- The sum of the four commutators appearing in an orbit correction. -/
noncomputable def orbitDerivation (m : Product A) (a b : Bool × Bool → A) : Module.End ℝ A :=
  (2 : ℝ) • ∑ i, innerMap m (a i) (b i)

/-- Quantitative norm and Leibniz bounds for the sum of commutators. -/
theorem orbitDerivation_bounds (H : PowerInput m e η) (a b : Bool × Bool → A) {l : ℝ}
    (hl : l ≤ 1) (ha : ∀ i, ‖a i‖ ≤ l) (hb : ∀ i, ‖b i‖ ≤ 6) :
    let D := orbitDerivation m a b
    (∀ x, ‖D x‖ ≤ 400 * l * ‖x‖) ∧ ∀ x y, ‖x‖ ≤ 6 → ‖y‖ ≤ 6 →
      ‖D (m x y) - m (D x) y - m x (D y)‖ ≤ 10 ^ 6 * η := by
  have hl₀ := (norm_nonneg _).trans (ha (false, false))
  have inner (i) (x : A) : ‖innerMap m (a i) (b i) x‖ ≤ 48 * l * ‖x‖ := by
    change ‖m (a i) (m (b i) x) - m (b i) (m (a i) x)‖ ≤ _
    apply (norm_sub_le ..).trans
    have h₁ := (H.bounded (a i) (m (b i) x)).trans (mul_le_mul
      (mul_le_mul_of_nonneg_left (ha i) (by norm_num : (0 : ℝ) ≤ 2)) ((H.bounded (b i) x).trans
        (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left (hb i) (by norm_num))
          (norm_nonneg x)))
      (norm_nonneg _) (by positivity))
    have h₂ := (H.bounded (b i) (m (a i) x)).trans (mul_le_mul
      (mul_le_mul_of_nonneg_left (hb i) (by norm_num : (0 : ℝ) ≤ 2)) ((H.bounded (a i) x).trans
        (mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left (ha i) (by norm_num))
          (norm_nonneg x)))
      (norm_nonneg _) (by norm_num))
    linarith
  dsimp only
  constructor
  · intro x
    simp only [orbitDerivation, LinearMap.smul_apply, LinearMap.sum_apply, norm_smul]
    have hh := norm_sum_le_of_le Finset.univ (fun i _ ↦ inner i x)
    norm_num [nsmul_eq_mul] at hh ⊢
    linarith [mul_nonneg hl₀ (norm_nonneg x)]
  · intro x y hx hy
    simp_rw [orbitDerivation, LinearMap.smul_apply, LinearMap.sum_apply, LinearMap.map_smul₂,
      map_smul, LinearMap.map_sum₂, map_sum, ← smul_sub, ← Finset.sum_sub_distrib]
    rw [norm_smul]
    have hh := norm_sum_le_of_le Finset.univ (fun i _ ↦ innerMap_defect H ((ha i).trans
      (hl.trans (by norm_num))) (hb i) hx hy)
    norm_num [nsmul_eq_mul] at hh ⊢
    linarith [H.nonneg]

/-- It suffices to approximate the corrections at the three product-test points
by the same derivation of the polynomial map. -/
theorem orbit_linearized_bound {r : ℕ} (H : PowerInput m e η)
    (w h : Diag r →ₗ[ℝ] A) (D : Module.End ℝ A) (x y : Diag r) {d : ℝ}
    (hd : 0 ≤ d) (hD : ∀ z, ‖D z‖ ≤ 400 * ‖z‖)
    (hder : ‖D (m (h x) (h y)) - m (D (h x)) (h y) - m (h x) (D (h y))‖ ≤ 10 ^ 6 * η)
    (hhx : ‖h x‖ ≤ 6) (hhy : ‖h y‖ ≤ 6)
    (hx : ‖w x - h x‖ ≤ 2 * cellMove * d) (hy : ‖w y - h y‖ ≤ 2 * cellMove * d)
    (hp : ‖m (h x) (h y) - h (x * y)‖ ≤ cellDefect * (d ^ 2 + η))
    (hnear : ∀ z ∈ ({x, y, x * y} : Set (Diag r)),
      ‖w z - h z - D (h z)‖ ≤ 10 ^ 244 * (d ^ 2 + η)) :
    ‖m (w x) (w y) - w (x * y)‖ ≤ 10 ^ 247 * (d ^ 2 + η) := by
  let T (z : Diag r) := w z - h z
  let E (z : Diag r) := T z - D (h z)
  let B := m (h x) (h y) - h (x * y)
  let R := D (m (h x) (h y)) - m (D (h x)) (h y) - m (h x) (D (h y))
  have he : m (w x) (w y) - w (x * y) =
      B + D B - R + m (E x) (h y) + m (h x) (E y) - E (x * y) + m (T x) (T y) := by
    dsimp only [T, E, B, R]
    simp only [map_sub, LinearMap.sub_apply]
    abel
  have hη := H.nonneg
  have hex := hnear x (by simp)
  have hey := hnear y (by simp)
  have hexy := hnear (x * y) (by simp)
  have herr := (H.bounded (E x) (h y)).trans (mul_le_mul
    (mul_le_mul_of_nonneg_left hex (by norm_num)) hhy (norm_nonneg _) (by positivity))
  have herr' := (H.bounded (h x) (E y)).trans (mul_le_mul
    (mul_le_mul_of_nonneg_left hhx (by norm_num)) hey (norm_nonneg _) (by norm_num))
  have hquad := (H.bounded (T x) (T y)).trans (mul_le_mul
    (mul_le_mul_of_nonneg_left hx (by norm_num)) hy (norm_nonneg _)
      (by unfold cellMove; positivity))
  have hDB := (hD B).trans (mul_le_mul_of_nonneg_left hp (by norm_num))
  have tri (a b c d e f g : A) : ‖a + b - c + d + e - f + g‖ ≤
      ‖a‖ + ‖b‖ + ‖c‖ + ‖d‖ + ‖e‖ + ‖f‖ + ‖g‖ := by
    linarith [norm_add_le a b, norm_sub_le (a + b) c, norm_add_le (a + b - c) d,
      norm_add_le (a + b - c + d) e, norm_sub_le (a + b - c + d + e) f,
      norm_add_le (a + b - c + d + e - f) g]
  rw [he]
  apply (tri ..).trans
  change ‖B‖ ≤ _ at hp
  change ‖R‖ ≤ _ at hder
  change ‖E (x * y)‖ ≤ _ at hexy
  unfold cellMove at hquad
  unfold cellDefect at hp hDB
  linarith [sq_nonneg d]

end AlmostIdempotent.N2
