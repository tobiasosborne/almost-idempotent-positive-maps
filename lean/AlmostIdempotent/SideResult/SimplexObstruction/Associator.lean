/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.SimplexTransport
public import AlmostIdempotent.SideResult.SimplexObstruction.Spectral

/-!
# The associator bound for the simplex channel

## Implementation notes

Apply the diagonal product estimate to each parenthesization and use the nearly inverse
preparation map to recover the norm before readout.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

/-- The near-inverse positive legs yield the small associator estimate, ⟨1⟩4. -/
theorem simplexAssoc {n d : ℕ} (hn : 256 ≤ n) (p : SimplexLegs n)
    {P : Mat (n - 1) →ₗ[ℂ] Mat (n - 1)} (h : Inputs.Projection P) (C : Corner P d)
    {t : ℝ} (ht : t < simplexGap) (hc : Near t (fun X ↦ p.A (p.B X)) P)
    (x y z : C.image) (hx : ‖x‖ ≤ 1) (hy : ‖y‖ ≤ 1) (hz : ‖z‖ ≤ 1) :
    (1 - (t + 4 / n)) * ‖assoc x.val y.val z.val‖ ≤ 24 * (t + 4 / n) := by
  obtain ⟨D⟩ := simplexPair p hn h C hc
  let r := t + 4 / (n : ℝ)
  let m : C.image → C.image → C.image := DiagonalPair.prod C.mul_mem
  have : NeZero n := ⟨by omega⟩
  have hr : 0 ≤ r := by simpa [r] using (norm_nonneg _).trans (D.fv (1 : Fin n → ℝ))
  have hr₁ : 0 < 1 - r := by
    have hn' : 256 ≤ (n : ℝ) := by exact_mod_cast hn
    have h₄ : (4 : ℝ) / n ≤ 1 / 64 := (div_le_iff₀ (by linarith : 0 < (n : ℝ))).mpr
      (by linarith)
    dsimp [r]
    unfold simplexGap at ht
    linarith
  have hm (a b : C.image) (ha : ‖a‖ ≤ 1) (hb : ‖b‖ ≤ 1) : ‖m a b‖ ≤ 1 := by
    let A := a.val.val
    let B := b.val.val
    change ‖(2⁻¹ : ℝ) • (A * B + B * A)‖ ≤ _
    rw [norm_smul]
    norm_num
    have hAB : ‖A‖ * ‖B‖ ≤ 1 :=
      (mul_le_mul ha hb (norm_nonneg b) zero_le_one).trans_eq (mul_one 1)
    linarith [norm_add_le (A * B) (B * A), norm_mul_le A B, norm_mul_le B A,
      mul_comm ‖A‖ ‖B‖]
  have err (a b : C.image) (ha : ‖a‖ ≤ 1) (hb : ‖b‖ ≤ 1) :
      ‖D.f (m a b) - D.f a * D.f b‖ ≤ 6 * r := diagonalProduct D hr C.mul_mem a b ha hb
  have step (a b c : Fin n → ℝ) (ha : ‖a - b‖ ≤ 6 * r) (hc : ‖c‖ ≤ 1) :
      ‖a * c - b * c‖ ≤ 6 * r := by
    rw [← sub_mul]
    exact (norm_mul_le _ _).trans ((mul_le_mul ha hc (norm_nonneg _) (by positivity)).trans_eq
      (mul_one _))
  have recover (w : C.image) : ‖w‖ ≤ ‖D.f w‖ / (1 - r) := by
    apply (le_div_iff₀ hr₁).mpr
    have hround : ‖D.v (D.f w) - w‖ ≤ r * ‖w‖ := D.vf w
    have htri := norm_sub_le_norm_sub_add_norm_sub w (D.v (D.f w)) 0
    simp only [sub_zero] at htri
    rw [norm_sub_rev w] at htri
    calc
      ‖w‖ * (1 - r) = ‖w‖ - r * ‖w‖ := by ring
      _ ≤ ‖D.v (D.f w)‖ := by linarith only [htri, hround]
      _ ≤ ‖D.f w‖ := D.norm_v _
  let w := m (m x y) z - m x (m y z)
  change (1 - r) * ‖w‖ ≤ 24 * r
  rw [mul_comm (1 - r), ← le_div_iff₀ hr₁]
  apply (recover w).trans
  apply div_le_div_of_nonneg_right _ hr₁.le
  change ‖D.f (m (m x y) z - m x (m y z))‖ ≤ 24 * r
  rw [map_sub]
  have hl := step _ _ _ (err x y hx hy) ((D.norm_f z).trans hz)
  have hR := step _ _ _ (err y z hy hz) ((D.norm_f x).trans hx)
  let target := D.f x * D.f y * D.f z
  have left : ‖D.f (m (m x y) z) - target‖ ≤ 12 * r := by
    exact (norm_sub_le_norm_sub_add_norm_sub _ (D.f (m x y) * D.f z) _).trans
      ((add_le_add (err (m x y) z (hm x y hx hy) hz) hl).trans_eq (by ring))
  have right : ‖D.f (m x (m y z)) - target‖ ≤ 12 * r := by
    have hR' : ‖D.f x * D.f (m y z) - target‖ ≤ 6 * r := by
      have hcyc : D.f y * D.f z * D.f x = target := by dsimp [target]; ac_rfl
      rwa [mul_comm (D.f (m y z)), hcyc] at hR
    exact (norm_sub_le_norm_sub_add_norm_sub _ (D.f x * D.f (m y z)) _).trans
      ((add_le_add (err x (m y z) hx (hm y z hy hz)) hR').trans_eq (by ring))
  have ht' := norm_sub_le_norm_sub_add_norm_sub (D.f (m (m x y) z)) target (D.f (m x (m y z)))
  rw [norm_sub_rev target] at ht'
  exact ht'.trans ((add_le_add left right).trans_eq (by ring))

end AlmostIdempotent.SideResult
