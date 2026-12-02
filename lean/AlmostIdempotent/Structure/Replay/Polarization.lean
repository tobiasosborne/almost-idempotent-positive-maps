/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.ClassUnit
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Module

/-!
# The norm bound for the polarized six-term identity

The Jordan commutator is cubic in its first input. The four sign choices with the first
sign fixed give the same coefficient extraction as eight choices, by oddness.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- The anticommutator convention for a target with ordinary Jordan product `m`. -/
def doubled (m : Product A) : Product A := (2 : ℝ) • m

/-- Write out the six products of t2-effective (9). -/
def polarized (p : Product A) (a b c v : A) : A :=
  (p a (p (p b c) v) - p (p b c) (p a v)) +
  (p b (p (p c a) v) - p (p c a) (p b v)) +
  (p c (p (p a b) v) - p (p a b) (p c v))

/-- The Jordan commutator evaluated at the indicated vector. -/
private def jordanWord (m : Product A) (x v : A) : A :=
  m x (m (m x x) v) - m (m x x) (m x v)

/-- Four signed evaluations extract the part linear in each of the three letters. -/
private theorem polarized_eq (m : Product A) (comm : ∀ x y, m x y = m y x) (a b c v : A) :
    polarized (doubled m) a b c v =
      (jordanWord m (a + b + c) v - jordanWord m (a + b - c) v) -
      (jordanWord m (a - b + c) v - jordanWord m (a - b - c) v) := by
  simp only [polarized, doubled, jordanWord, LinearMap.smul_apply, map_add, map_sub, map_smul,
    LinearMap.add_apply, LinearMap.sub_apply, smul_smul]
  rw [comm b a, comm c a, comm c b]
  module

/-- The basis norm bound on the six doubled terms of (9). -/
theorem polarized_bound {m : Product A} {e : A} {h s : ℝ} (ha : IsNormApproxJB h m e)
    (hs : h ≤ s) {a b c v : A} (ha' : ‖a‖ ≤ 128) (hb : ‖b‖ ≤ 128)
    (hc : ‖c‖ ≤ 128) (hv : ‖v‖ ≤ 128) :
    ‖polarized (doubled m) a b c v‖ ≤ (108 * 128 ^ 4 : ℝ) * s := by
  have hh : 0 ≤ h := (abs_nonneg _).trans ha.norm_unit
  have hs₀ := hh.trans hs
  have hw (x : A) (hx : ‖x‖ ≤ 3 * 128) :
      ‖jordanWord m x v‖ ≤ ((3 * 128) ^ 3 * 128 : ℝ) * s := by
    calc
      _ ≤ h * ‖x‖ ^ 3 * ‖v‖ := by
        simpa only [jordanWord, ha.comm (m (m x x) v) x, ha.comm v x] using ha.jordan x v
      _ ≤ ((3 * 128) ^ 3 * 128 : ℝ) * s := by
        rw [mul_comm _ s, mul_assoc]
        gcongr
  have hab₁ : ‖a + b‖ ≤ 2 * 128 := by
    have := (norm_add_le a b).trans (add_le_add ha' hb)
    linarith
  have hab₂ : ‖a - b‖ ≤ 2 * 128 := by
    have := (norm_sub_le a b).trans (add_le_add ha' hb)
    linarith
  have hc' (x : A) (hx : ‖x‖ ≤ 2 * 128) : ‖x + c‖ ≤ 3 * 128 ∧ ‖x - c‖ ≤ 3 * 128 := by
    have h₁ := (norm_add_le x c).trans (add_le_add hx hc)
    have h₂ := (norm_sub_le x c).trans (add_le_add hx hc)
    constructor <;> linarith
  rw [polarized_eq m ha.comm]
  calc
    _ ≤ (‖jordanWord m (a + b + c) v‖ + ‖jordanWord m (a + b - c) v‖) +
        (‖jordanWord m (a - b + c) v‖ + ‖jordanWord m (a - b - c) v‖) :=
      (norm_sub_le _ _).trans (add_le_add (norm_sub_le _ _) (norm_sub_le _ _))
    _ ≤ _ := by
      have h₁ := hw _ (hc' _ hab₁).1
      have h₂ := hw _ (hc' _ hab₁).2
      have h₃ := hw _ (hc' _ hab₂).1
      have h₄ := hw _ (hc' _ hab₂).2
      norm_num at h₁ h₂ h₃ h₄ ⊢
      linarith

end AlmostIdempotent.N2
