/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.Normed.Ring.Basic
public import Mathlib.Tactic.NoncommRing
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.Positivity

/-!
# Commutator control for the Jordan power recurrence

## Implementation notes

The sequence starts at the multiplier of the first power. The estimate uses the
Leibniz identity for a commutator in the associative operator ring.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {B : Type*} [NormedRing B]

/-- Commuting with the fixed operator on the right, as an additive map. -/
private def commRight (s : B) : B →+ B :=
  AddMonoidHom.mulRight s - AddMonoidHom.mulLeft s

/-- Operator norm estimate for the Leibniz identity. -/
private theorem commRight_mul (s x y : B) :
    ‖commRight s (x * y)‖ ≤ ‖x‖ * ‖commRight s y‖ + ‖commRight s x‖ * ‖y‖ := by
  have he : commRight s (x * y) = x * commRight s y + commRight s x * y := by
    change x * y * s - s * (x * y) = x * (y * s - s * y) + (x * s - s * x) * y
    noncomm_ring
  rw [he]
  exact (norm_add_le ..).trans (add_le_add (norm_mul_le ..) (norm_mul_le ..))

/-- If the two generators almost commute with a test operator, all terms of
the perturbed Jordan power recurrence almost commute with it. -/
theorem powerRecurrence_bound (T : ℕ → B) (s : B) {η β : ℝ} (hη : η ≤ β) (hβ : 0 ≤ β)
    (hs : ‖s‖ ≤ 2) (hT : ∀ n, ‖T n‖ ≤ 2) (hp : ‖T 0‖ ≤ 1) (hq : ‖T 1‖ ≤ 1)
    (hc₀ : ‖T 0 * s - s * T 0‖ ≤ β) (hc₁ : ‖T 1 * s - s * T 1‖ ≤ β)
    (hr : ∀ n, ‖T (n + 2) - (T 0 * T (n + 1) + T 0 * T (n + 1) + T n * T 1 -
      T n * (T 0 * T 0) - (T 0 * T 0) * T n)‖ ≤ 28 * η) (n : ℕ) :
    ‖T n * s - s * T n‖ ≤ 100 ^ (n + 1) * β := by
  let D := commRight s
  change ‖D (T n)‖ ≤ _
  change ‖D (T 0)‖ ≤ β at hc₀
  change ‖D (T 1)‖ ≤ β at hc₁
  have hpq : ‖T 0 * T 0‖ ≤ 1 := (norm_mul_le ..).trans <|
    (mul_le_mul hp hp (norm_nonneg _) zero_le_one).trans_eq (one_mul 1)
  have hcp : ‖D (T 0 * T 0)‖ ≤ 2 * β := (commRight_mul ..).trans (by
    nlinarith [mul_le_mul hp hc₀ (norm_nonneg _) zero_le_one,
      mul_le_mul hc₀ hp (norm_nonneg _) hβ])
  suffices ∀ k : ℕ, ‖D (T k)‖ ≤ 100 ^ (k + 1) * β ∧
      ‖D (T (k + 1))‖ ≤ 100 ^ (k + 2) * β from (this n).1
  intro k
  induction k with
  | zero => constructor <;> norm_num <;> linarith
  | succ k ih =>
    refine ⟨ih.2, ?_⟩
    let C : ℝ := 100 ^ (k + 2) * β
    have hβC : β ≤ C := le_mul_of_one_le_left hβ (one_le_pow₀ (by norm_num))
    have hx : ‖D (T k)‖ ≤ C := ih.1.trans (mul_le_mul_of_nonneg_right
      (pow_le_pow_right₀ (by norm_num) (by omega)) hβ)
    have hy : ‖D (T (k + 1))‖ ≤ C := ih.2
    have hpy : ‖D (T 0 * T (k + 1))‖ ≤ C + β * 2 := (commRight_mul ..).trans (by
      nlinarith [mul_le_mul hp hy (norm_nonneg _) zero_le_one,
        mul_le_mul hc₀ (hT (k + 1)) (norm_nonneg _) hβ])
    have hxq : ‖D (T k * T 1)‖ ≤ 2 * β + C := (commRight_mul ..).trans (by
      nlinarith [mul_le_mul (hT k) hc₁ (norm_nonneg _) (by norm_num : (0 : ℝ) ≤ 2),
        mul_le_mul hx hq (norm_nonneg _) (hβ.trans hβC)])
    have hxpp : ‖D (T k * (T 0 * T 0))‖ ≤ 4 * β + C := (commRight_mul ..).trans (by
      nlinarith [mul_le_mul (hT k) hcp (norm_nonneg _) (by norm_num : (0 : ℝ) ≤ 2),
        mul_le_mul hx hpq (norm_nonneg _) (hβ.trans hβC)])
    have hppx : ‖D ((T 0 * T 0) * T k)‖ ≤ C + 4 * β := (commRight_mul ..).trans (by
      nlinarith [mul_le_mul hpq hx (norm_nonneg _) zero_le_one,
        mul_le_mul hcp (hT k) (norm_nonneg _) (by positivity)])
    let R := T 0 * T (k + 1) + T 0 * T (k + 1) + T k * T 1 -
      T k * (T 0 * T 0) - (T 0 * T 0) * T k
    have hR : ‖D R‖ ≤ 5 * C + 14 * β := by
      dsimp only [R]
      simp only [map_sub, map_add]
      have tri (a b c d : B) : ‖a + a + b - c - d‖ ≤ 2 * ‖a‖ + ‖b‖ + ‖c‖ + ‖d‖ := by
        linarith [norm_add_le a a, norm_add_le (a + a) b, norm_sub_le (a + a + b) c,
          norm_sub_le (a + a + b - c) d]
      apply (tri ..).trans
      linarith
    let E := T (k + 2) - R
    have hE : ‖E‖ ≤ 28 * η := hr k
    have hDE : ‖D E‖ ≤ 112 * η := by
      change ‖E * s - s * E‖ ≤ _
      apply (norm_sub_le ..).trans
      have h := mul_le_mul_of_nonneg_left hs (norm_nonneg E)
      linarith [norm_mul_le E s, norm_mul_le s E, mul_comm ‖s‖ ‖E‖]
    change ‖D (T (k + 2))‖ ≤ 100 ^ ((k + 2) + 1) * β
    rw [show T (k + 2) = E + R by simp [E], map_add, pow_succ 100 (k + 2)]
    have hlarge : 100 * β ≤ C := by
      calc
        _ = 100 ^ 1 * β := by ring
        _ ≤ _ := mul_le_mul_of_nonneg_right (pow_le_pow_right₀ (by norm_num) (by omega)) hβ
    have heq : 100 ^ (k + 2) * 100 * β = 100 * C := by dsimp [C]; ring
    rw [heq]
    linarith [norm_add_le (D E) (D R)]

end AlmostIdempotent.N2
