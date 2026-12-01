/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products

/-!
# Bilinear perturbations in a working algebra

## Implementation notes

At each internal node of a Jordan word, first replace the inputs and then the product.
The two remaining product nodes contribute at most a factor of four.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
variable {m n : Product A} {e : A} {h c : ℝ}

/-- The error at a product node, including changes to both its arguments. -/
private theorem nodeError
    (hn : ∀ a b, ‖n a b‖ ≤ 2 * ‖a‖ * ‖b‖)
    (hd : ∀ a b, ‖n a b - m a b‖ ≤ c * ‖a‖ * ‖b‖) (x y u v : A) :
    ‖n x y - m u v‖ ≤ 2 * ‖x - u‖ * ‖y‖ + 2 * ‖u‖ * ‖y - v‖ + c * ‖u‖ * ‖v‖ := by
  calc
    _ = ‖(n (x - u) y + n u (y - v)) + (n u v - m u v)‖ := by
      congr 1
      simp only [map_sub, LinearMap.sub_apply]
      abel
    _ ≤ _ := (norm_add_le ..).trans <| add_le_add
      ((norm_add_le ..).trans (add_le_add (hn ..) (hn ..))) (hd ..)

/-- Stability of the norm-only axioms under a small commutative exact-unit perturbation. -/
theorem perturbCornerProduct (ha : IsNormApproxJB h m e) (hc : 0 ≤ c) (hs : h + c ≤ 1)
    (hu : UnitAction n e) (hcomm : ∀ a b, n a b = n b a)
    (hd : ∀ a b, ‖n a b - m a b‖ ≤ c * ‖a‖ * ‖b‖) {b : ℝ} (hb : h + 24 * c ≤ b) :
    IsNormApproxJB b n e := by
  have h₀ := (abs_nonneg _).trans ha.norm_unit
  have hb₀ : 0 ≤ b := by linarith
  have hprod (x y : A) : ‖n x y‖ ≤ (1 + h + c) * ‖x‖ * ‖y‖ := by
    have hh := norm_add_le (n x y - m x y) (m x y)
    rw [sub_add_cancel] at hh
    calc
      _ ≤ _ := hh.trans (add_le_add (hd ..) (ha.norm_mul_le ..))
      _ = _ := by ring
  have hn (x y : A) : ‖n x y‖ ≤ 2 * ‖x‖ * ‖y‖ := (hprod x y).trans (by gcongr; linarith)
  have hm (x y : A) : ‖m x y‖ ≤ 2 * ‖x‖ * ‖y‖ := (ha.norm_mul_le x y).trans (by gcongr; linarith)
  refine ⟨ha.finiteDimensional, hcomm, fun x y ↦ (hprod x y).trans (by gcongr ?_ * _ * _; linarith),
    ?_, ?_, ?_, fun x ↦ by simp [hu x, mul_nonneg hb₀ (norm_nonneg x)],
    ha.norm_unit.trans (by linarith)⟩
  · intro x
    have hh := norm_sub_le (n x x) (n x x - m x x)
    rw [sub_sub_cancel] at hh
    have hh' := (ha.norm_sq_ge x).trans (hh.trans (add_le_add_right (hd x x) _))
    nlinarith [mul_nonneg (show 0 ≤ b - h - c by linarith) (sq_nonneg ‖x‖)]
  · intro x y
    have H := norm_add_le (n x x - m x x) (m x x)
    rw [sub_add_cancel] at H
    have H' : ‖m x x + m y y‖ ≤ ‖n x x + n y y‖ + (‖n x x - m x x‖ + ‖n y y - m y y‖) := by
      calc
        _ = ‖(n x x + n y y) - ((n x x - m x x) + (n y y - m y y))‖ := by congr 1; abel
        _ ≤ _ := (norm_sub_le ..).trans (add_le_add_right (norm_add_le ..) _)
    nlinarith [hd x x, hd y y, ha.norm_sq_le_norm_add x y,
      mul_nonneg (show 0 ≤ b - h - 2 * c by linarith) (add_nonneg (sq_nonneg ‖x‖) (sq_nonneg ‖y‖)),
      mul_nonneg hc (sq_nonneg ‖y‖)]
  · intro x y
    have hmid : ‖n (n x x) y - m (m x x) y‖ ≤ 4 * c * ‖x‖ ^ 2 * ‖y‖ := by
      have hh := nodeError hn hd (n x x) y (m x x) y
      simp only [sub_self, norm_zero, mul_zero, add_zero] at hh
      calc
        _ ≤ _ := hh
        _ ≤ 2 * (c * ‖x‖ * ‖x‖) * ‖y‖ + c * (2 * ‖x‖ * ‖x‖) * ‖y‖ := by
          gcongr <;> first | apply hd | apply hm
        _ = _ := by ring
    have hleft : ‖n (n (n x x) y) x - m (m (m x x) y) x‖ ≤ 12 * c * ‖x‖ ^ 3 * ‖y‖ := by
      have hh := nodeError hn hd (n (n x x) y) x (m (m x x) y) x
      simp only [sub_self, norm_zero, mul_zero, add_zero] at hh
      calc
        _ ≤ _ := hh
        _ ≤ 2 * (4 * c * ‖x‖ ^ 2 * ‖y‖) * ‖x‖ + c * (2 * (2 * ‖x‖ * ‖x‖) * ‖y‖) * ‖x‖ := by
          gcongr
          exact (hm ..).trans (by gcongr; apply hm)
        _ = _ := by ring
    have hright : ‖n (n x x) (n y x) - m (m x x) (m y x)‖ ≤ 12 * c * ‖x‖ ^ 3 * ‖y‖ := by
      calc
        _ ≤ _ := nodeError hn hd (n x x) (n y x) (m x x) (m y x)
        _ ≤ 2 * (c * ‖x‖ * ‖x‖) * (2 * ‖y‖ * ‖x‖) + 2 * (2 * ‖x‖ * ‖x‖) * (c * ‖y‖ * ‖x‖) +
            c * (2 * ‖x‖ * ‖x‖) * (2 * ‖y‖ * ‖x‖) := by
          gcongr <;> first | apply hd | apply hn | apply hm
        _ = _ := by ring
    calc
      _ = ‖(n (n (n x x) y) x - m (m (m x x) y) x) +
          (m (m (m x x) y) x - m (m x x) (m y x)) -
          (n (n x x) (n y x) - m (m x x) (m y x))‖ := by congr 1; abel
      _ ≤ _ := (norm_sub_le ..).trans (add_le_add ((norm_add_le ..).trans
        (add_le_add hleft (ha.jordan x y))) hright)
      _ = (h + 24 * c) * ‖x‖ ^ 3 * ‖y‖ := by ring
      _ ≤ _ := by gcongr

end AlmostIdempotent.N2
