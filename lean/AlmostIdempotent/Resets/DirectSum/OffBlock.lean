/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.JBAlgebra
public import AlmostIdempotent.Resets.Linearization
import Mathlib.Analysis.Normed.Module.RCLike.Basic
import Mathlib.Tactic.Module

/-!
# Off-diagonal part of the central-coordinate correction

## Implementation notes

On an input vanishing at the chosen coordinate the lift of the central unit
only contributes through the row of the cochain at that unit. Polarization at
the coordinate unit gives the commutator bound directly on this row.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {ι : Type*} [Fintype ι] [DecidableEq ι] {X : ι → Type*} [∀ i, UnitalJBAlgebra (X i)]

omit [Fintype ι] in
/-- Multiplication by a coordinate unit keeps just that coordinate. -/
theorem coordinateUnit_mul (i : ι) (x : ∀ j, X j) :
    Pi.single i (1 : X i) * x = Pi.single i (x i) := by
  ext j
  by_cases h : j = i
  · subst j; simp
  · simp [Pi.single_eq_of_ne h]

/-- Reflection fixing one coordinate and negating its complement. -/
def coordinateReflection (i : ι) (x : ∀ j, X j) : ∀ j, X j :=
  2 • Pi.single i (x i) - x

/-- Coordinate reflection preserves the closed unit ball. -/
private theorem reflection_bound (i : ι) (x : ∀ j, X j) :
    ‖coordinateReflection i x‖ ≤ ‖x‖ := by
  apply (pi_norm_le_iff_of_nonneg (norm_nonneg _)).2
  intro j
  by_cases h : j = i
  · subst j; simpa [coordinateReflection, two_nsmul] using norm_le_pi_norm x i
  · simpa [coordinateReflection, Pi.single_eq_of_ne h] using norm_le_pi_norm x j

/-- The odd coefficient of the Jordan polynomial at the coordinate unit, evaluated off block. -/
private theorem centralCoefficient (B : Product (∀ i, X i)) (i : ι) (z y : ∀ j, X j)
    (hy : y i = 0) :
    let p : ∀ j, X j := Pi.single i (1 : X i)
    let w := 2 • (p * z) - z
    ((firstVariation B (p + z) y - firstVariation B (p - z) y) -
      2 • firstVariation B z y) i =
      2 • (B w y i + B p (w * y) i - w i * B p y i) := by
  let p : ∀ j, X j := Pi.single i (1 : X i)
  have hp : p i = 1 := Pi.single_eq_same i _
  have hpp : p * p = p := by simp [p, coordinateUnit_mul]
  have hpy : p * y = 0 := by simp [p, coordinateUnit_mul, hy]
  have hpzy : (p * z) * y = 0 := by
    funext j
    by_cases h : j = i
    · subst j; simp [hy]
    · simp [p, Pi.single_eq_of_ne h]
  change ((firstVariation B (p + z) y - firstVariation B (p - z) y) -
      2 • firstVariation B z y) i = 2 • (B (2 • (p * z) - z) y i +
        B p ((2 • (p * z) - z) * y) i - (2 • (p * z) - z) i * B p y i)
  simp only [firstVariation, add_mul, sub_mul, mul_add, mul_sub, mul_comm z p, hpp, hpy, hpzy,
    zero_add, zero_sub, add_zero, sub_zero, two_nsmul, map_add, map_sub, map_neg,
    LinearMap.add_apply, LinearMap.sub_apply,
    Pi.sub_apply, Pi.add_apply, Pi.neg_apply, Pi.mul_apply, hp, hy, mul_zero, mul_neg,
    one_mul]
  abel

/-- The corrected row has size at most nine times the Jordan defect whenever its second input
vanishes on the selected block. No nontriviality assumption on the other blocks is needed. -/
theorem offBlockBound (B : Product (∀ i, X i)) (i : ι) {D : ℝ} (hD₀ : 0 ≤ D)
    (hD : ∀ x y, ‖firstVariation B x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖)
    (hp : ‖(1 : X i)‖ = 1) (x y : ∀ j, X j) (hy : y i = 0) :
    let p : ∀ j, X j := Pi.single i (1 : X i)
    ‖B x y i + B p (x * y) i - x i * B p y i‖ ≤ 9 * D * ‖x‖ * ‖y‖ := by
  let p : ∀ j, X j := Pi.single i (1 : X i)
  let row : (∀ j, X j) →ₗ[ℝ] X i :=
    (LinearMap.proj i ∘ₗ B.flip y) + ((LinearMap.proj i ∘ₗ B p) ∘ₗ (LinearMap.pi fun j ↦
      ((LinearMap.mul ℝ (X j)).flip (y j)) ∘ₗ LinearMap.proj j)) -
      ((LinearMap.mul ℝ (X i)).flip (B p y i)) ∘ₗ LinearMap.proj i
  have hr (a) : row a = B a y i + B p (a * y) i - a i * B p y i := rfl
  suffices hh : ∀ a, ‖a‖ = 1 → ‖row a‖ ≤ 9 * D * ‖y‖ by
    by_cases hx : x = 0
    · subst x; simp
    have H := hh (‖x‖⁻¹ • x) (norm_smul_inv_norm (𝕜 := ℝ) hx)
    rw [row.map_smul, norm_smul, Real.norm_eq_abs, abs_inv, abs_norm,
      inv_mul_le_iff₀ (norm_pos_iff.mpr hx)] at H
    change ‖row x‖ ≤ _
    linarith only [H]
  intro a ha
  let z := coordinateReflection i a
  have hz : ‖z‖ ≤ 1 := (reflection_bound _ _).trans_eq ha
  have hp' : ‖p‖ = 1 := (Pi.norm_single _).trans hp
  have hplus : ‖p + z‖ ≤ 2 := (norm_add_le _ _).trans (by linarith)
  have hminus : ‖p - z‖ ≤ 2 := (norm_sub_le _ _).trans (by linarith)
  have hbound (v : ∀ j, X j) {r : ℝ} (hv : ‖v‖ ≤ r) :
      ‖firstVariation B v y‖ ≤ D * r ^ 3 * ‖y‖ :=
    (hD v y).trans (by gcongr)
  have hinv : 2 • (p * z) - z = a := by
    rw [show p * z = Pi.single i (a i) by
      simp [p, z, coordinateUnit_mul, coordinateReflection, two_nsmul]]
    dsimp only [z, coordinateReflection]; abel
  have hid := centralCoefficient B i z y hy
  change _ = 2 • (B (2 • (p * z) - z) y i + B p ((2 • (p * z) - z) * y) i -
    (2 • (p * z) - z) i * B p y i) at hid
  rw [hinv, ← hr] at hid
  have h := (norm_le_pi_norm ((firstVariation B (p + z) y - firstVariation B (p - z) y) -
    2 • firstVariation B z y) i).trans ((norm_sub_le _ _).trans (add_le_add
    ((norm_sub_le _ _).trans (add_le_add (hbound _ hplus) (hbound _ hminus)))
    (norm_nsmul_le (n := 2))))
  rw [hid, two_nsmul, ← two_smul ℝ, norm_smul] at h
  norm_num at h
  linarith only [h, hbound _ hz]

end AlmostIdempotent.N2
