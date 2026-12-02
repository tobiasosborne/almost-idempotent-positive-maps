/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Infinitesimal
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Ring

/-!
# Remainder of the cubic Jordan polynomial under bilinear perturbation

## Implementation notes

Each of the two words has three internal products. Terms with two or three
perturbations make up the remainder after subtracting the first variation.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {J : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J]

/-- Difference of the two Jordan words in the indicated product. -/
def jordanWord (m : Product J) (x y : J) : J := m x (m (m x x) y) - m (m x x) (m x y)

/-- The first variation is linear in the perturbation. -/
theorem jordanVariation_sub (m B C : Product J) (x y : J) :
    jordanVariation m (B - C) x y = jordanVariation m B x y - jordanVariation m C x y := by
  simp only [jordanVariation, LinearMap.sub_apply, map_sub, LinearMap.sub_apply]
  abel

/-- The two Jordan words with an independently specified product at each insertion. -/
private def mixedWord (p q r : Product J) (x y : J) : J :=
  p x (q (r x x) y) - p (r x x) (q x y)

/-- The difference of the two words costs two products of the input bounds. -/
private theorem mixedWord_bound {p q r : Product J} {a b c : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hc : 0 ≤ c) (hp : ∀ x y, ‖p x y‖ ≤ a * ‖x‖ * ‖y‖)
    (hq : ∀ x y, ‖q x y‖ ≤ b * ‖x‖ * ‖y‖) (hr : ∀ x y, ‖r x y‖ ≤ c * ‖x‖ * ‖y‖)
    (x y : J) : ‖mixedWord p q r x y‖ ≤ (2 * a * b * c) * ‖x‖ ^ 3 * ‖y‖ := by
  apply (norm_sub_le _ _).trans
  calc
    _ ≤ a * ‖x‖ * (b * (c * ‖x‖ * ‖x‖) * ‖y‖) +
        a * (c * ‖x‖ * ‖x‖) * (b * ‖x‖ * ‖y‖) := by
      apply add_le_add ((hp _ _).trans _) ((hp _ _).trans _)
      · gcongr
        apply (hq _ _).trans
        gcongr
        apply hr
      · gcongr
        · apply hr
        · apply hq
    _ = _ := by ring

/-- After subtracting the constant and linear coefficients, only eight words remain. -/
theorem jordanRemainder (m B : Product J) {b : ℝ} (hb : 0 ≤ b) (hb' : b ≤ 1)
    (hm : ∀ x y, ‖m x y‖ ≤ ‖x‖ * ‖y‖) (hB : ∀ x y, ‖B x y‖ ≤ b * ‖x‖ * ‖y‖)
    (x y : J) :
    ‖jordanWord (m + B) x y - jordanWord m x y - jordanVariation m B x y‖ ≤
      8 * b ^ 2 * ‖x‖ ^ 3 * ‖y‖ := by
  have hm' : ∀ u v, ‖m u v‖ ≤ 1 * ‖u‖ * ‖v‖ := by simpa using hm
  have h₁ := mixedWord_bound hb hb zero_le_one hB hB hm' x y
  have h₂ := mixedWord_bound hb zero_le_one hb hB hm' hB x y
  have h₃ := mixedWord_bound zero_le_one hb hb hm' hB hB x y
  have h₄ := mixedWord_bound hb hb hb hB hB hB x y
  calc
    _ = ‖mixedWord B B m x y + mixedWord B m B x y +
        mixedWord m B B x y + mixedWord B B B x y‖ := by
      congr 1
      simp only [mixedWord, jordanWord, jordanVariation, LinearMap.add_apply, map_add]
      abel
    _ ≤ _ := ((norm_add_le _ _).trans (add_le_add
      ((norm_add_le _ _).trans (add_le_add
        ((norm_add_le _ _).trans (add_le_add h₁ h₂)) h₃)) h₄)).trans (by
          calc
            _ = (6 + 2 * b) * b ^ 2 * ‖x‖ ^ 3 * ‖y‖ := by ring
            _ ≤ _ := by gcongr; linarith)

end AlmostIdempotent.N2
