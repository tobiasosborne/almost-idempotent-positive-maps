/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Peirce
import Mathlib.Tactic.NoncommRing

/-!
# A two-multiplier polynomial identity

## Implementation notes

Modulo the commutator and the Peirce cubics at X, Y and X+Y, the ordered product 4XY
is idempotent. We exhibit a noncommutative polynomial identity for three times its residual.
This avoids introducing simultaneous spectral subspaces.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {V : Type*} [NormedRing V]

/-- The Peirce cubic with integer coefficients. -/
def peirceWord (X : V) : V := 2 • X ^ 3 - 3 • X ^ 2 + X

/-- Additive propagation of a word bound. -/
private theorem addBound {a b : V} {s t : ℝ} (ha : ‖a‖ ≤ s) (hb : ‖b‖ ≤ t) :
    ‖a + b‖ ≤ s + t := (norm_add_le ..).trans (add_le_add ha hb)

/-- Subtractive propagation of a word bound. -/
private theorem subBound {a b : V} {s t : ℝ} (ha : ‖a‖ ≤ s) (hb : ‖b‖ ≤ t) :
    ‖a - b‖ ≤ s + t := (norm_sub_le ..).trans (add_le_add ha hb)

/-- Multiplicative propagation of a word bound. -/
private theorem mulBound {a b : V} {s t : ℝ} (ha : ‖a‖ ≤ s) (hb : ‖b‖ ≤ t) :
    ‖a * b‖ ≤ s * t :=
  (norm_mul_le ..).trans (mul_le_mul ha hb (norm_nonneg _) ((norm_nonneg _).trans ha))

/-- Scaling propagation of a word bound. -/
private theorem scaleBound (n : ℕ) {a : V} {s : ℝ} (ha : ‖a‖ ≤ s) :
    ‖n • a‖ ≤ n * s := norm_nsmul_le.trans (mul_le_mul_of_nonneg_left ha (Nat.cast_nonneg n))

/-- Residual of the ordered mixed multiplier from the three cubics and one commutator. -/
theorem mixedPolynomial {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
    (X Y : A →L[ℝ] A) {v : ℝ} (hv : 0 ≤ v) (hx : ‖X‖ ≤ 2) (hy : ‖Y‖ ≤ 2)
    (hc : ‖X * Y - Y * X‖ ≤ v) (hp : ‖peirceWord X‖ ≤ v) (hq : ‖peirceWord Y‖ ≤ v)
    (hr : ‖peirceWord (X + Y)‖ ≤ v) :
    let F := 4 • (X * Y)
    ‖F - F ^ 2‖ ≤ 1000 * v := by
  let C := X * Y - Y * X
  let P := peirceWord X
  let Q := peirceWord Y
  let R := peirceWord (X + Y)
  let F := 4 • (X * Y)
  change ‖F - F ^ 2‖ ≤ _
  rw [norm_sub_rev]
  have hid : 3 • (F ^ 2 - F) =
      8 • (C * X) - 2 • C - 8 • (C * Y) - 8 • (C * X * X) + 8 • (C * X * Y) + 8 • (C * Y * Y) -
      8 • (X * C) + 8 • (Y * C) - 16 • (X * C * Y) + 8 • (X * X * C) + 8 • (X * Y * C) -
      8 • (Y * Y * C) +
      2 • P - 4 • (P * X) - 12 • (P * Y) - 4 • (Y * P) + 2 • Q - 4 • (Q * X) -
      4 • (Q * Y) - 12 • (X * Q) - 2 • R + 4 • (R * Y) + 4 • (X * R) := by
    dsimp [F, C, P, Q, R, peirceWord]
    simp only [nsmul_eq_mul, Nat.cast_ofNat]
    noncomm_ring
  have hbound : ‖3 • (F ^ 2 - F)‖ ≤ 3000 * v := by
    rw [hid]
    calc
      _ ≤ 8 * (v * 2) + 2 * v + 8 * (v * 2) + 8 * (v * 2 * 2) + 8 * (v * 2 * 2) +
          8 * (v * 2 * 2) + 8 * (2 * v) + 8 * (2 * v) + 16 * (2 * v * 2) + 8 * (2 * 2 * v) +
          8 * (2 * 2 * v) + 8 * (2 * 2 * v) + 2 * v + 4 * (v * 2) + 12 * (v * 2) +
          4 * (2 * v) + 2 * v + 4 * (v * 2) + 4 * (v * 2) + 12 * (2 * v) + 2 * v +
          4 * (v * 2) + 4 * (2 * v) := by
        repeat' first | assumption | apply addBound | apply subBound | apply scaleBound
                      | apply mulBound
      _ ≤ _ := by linarith
  rw [← Nat.cast_smul_eq_nsmul ℝ, norm_smul] at hbound
  norm_num at hbound
  linarith

end AlmostIdempotent.N2
