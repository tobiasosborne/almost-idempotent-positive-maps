/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.SimplexTransport
public import AlmostIdempotent.SideResult.SimplexObstruction.Spectral

/-!
# Associator obstruction for the simplex channel

## Implementation notes
Associators use the ordinary operator Jordan product only after faithful compression.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

open scoped CStarAlgebra

/-- Rank stability under a perturbation of norm < 1, `s-simplex` ⟨1⟩3. -/
theorem simplexRank {n : ℕ} (hn : 256 ≤ n) (p : SimplexLegs n) {P : Mat (n - 1) →ₗ[ℂ] Mat (n - 1)}
    (h : Inputs.Projection P) {t : ℝ} (ht : t < simplexGap) (hc : Near t (fun X ↦ p.A (p.B X)) P) :
    Module.finrank ℝ (fixed P) = n := by
  obtain ⟨Q, hQ, hdim, he⟩ := simplexProjection hn p
  letI : FiniteDimensional ℝ (Herm (n - 1)) :=
    inferInstanceAs (FiniteDimensional ℝ (selfAdjoint.submodule ℝ (Mat (n - 1))))
  let R : Herm (n - 1) →ₗ[ℝ] fixed P :=
    { toFun := fun x ↦ ⟨⟨P x, h.positive.isSelfAdjoint_map x.2⟩, h.idem x⟩
      map_add' := fun x y ↦ Subtype.ext (Subtype.ext (map_add P _ _))
      map_smul' := fun a x ↦ Subtype.ext (Subtype.ext (P.map_smul_of_tower a _)) }
  have hn' : 256 ≤ (n : ℝ) := by exact_mod_cast hn
  have hc' : 2 / ((n : ℝ) - 2) + t < 1 := by
    have := (div_le_iff₀ (by linarith : 0 < (n : ℝ) - 2)).mpr
      (show 2 ≤ 1 / 64 * ((n : ℝ) - 2) by linarith)
    unfold simplexGap at ht
    linarith
  have close (x : Herm (n - 1)) :
      ‖Q x - (R x).val‖ ≤ (2 / ((n : ℝ) - 2) + t) * ‖x‖ := by
    change ‖(Q x : Mat _) - P x‖ ≤ _
    rw [add_mul]
    exact (norm_sub_le_norm_sub_add_norm_sub _ (p.A (p.B x)) _).trans
      (add_le_add (he x) (hc x))
  have vanish (x : Herm (n - 1)) (hx : ‖x‖ ≤ (2 / ((n : ℝ) - 2) + t) * ‖x‖) : x = 0 := by
    by_contra hne
    exact (not_lt_of_ge hx) (by simpa using mul_lt_mul_of_pos_right hc' (norm_pos_iff.mpr hne))
  let F := R.comp (LinearMap.range Q).subtype
  let G := Q.rangeRestrict.comp (fixed P).subtype
  have hF : Function.Injective F := by
    apply (injective_iff_map_eq_zero _).2
    rintro ⟨x, y, rfl⟩ hx
    apply Subtype.ext
    apply vanish
    have hz : (R (Q y)).val = 0 := congrArg Subtype.val hx
    simpa only [hQ, hz, sub_zero] using close (Q y)
  have hG : Function.Injective G := by
    apply (injective_iff_map_eq_zero _).2
    intro x hx
    apply Subtype.ext
    apply vanish
    have hz : Q x = 0 := congrArg Subtype.val hx
    have hR : (R x).val = x.val := Subtype.ext x.property
    simpa only [hz, hR, zero_sub, norm_neg] using close x
  exact (le_antisymm (LinearMap.finrank_le_finrank_of_injective hG)
    (LinearMap.finrank_le_finrank_of_injective hF)).trans hdim

/-- The near-inverse positive legs yield the small associator estimate, ⟨1⟩4. -/
theorem simplexAssoc {n d : ℕ} (hn : 256 ≤ n) (p : SimplexLegs n)
    {P : Mat (n - 1) →ₗ[ℂ] Mat (n - 1)} (h : Inputs.Projection P) (C : Corner P d)
    {t : ℝ} (ht : t < simplexGap) (hc : Near t (fun X ↦ p.A (p.B X)) P)
    (x y z : C.image) (hx : ‖x‖ ≤ 1) (hy : ‖y‖ ≤ 1) (hz : ‖z‖ ≤ 1) :
    (1 - (t + 4 / n)) * ‖assoc x.val y.val z.val‖ ≤ 24 * (t + 4 / n) := by
  obtain ⟨D⟩ := simplexPair p hn h C hc
  let r := t + 4 / (n : ℝ)
  let m := DiagonalPair.prod C.mul_mem
  haveI : NeZero n := ⟨by omega⟩
  have hr : 0 ≤ r := by simpa [r] using (norm_nonneg _).trans (D.fv (1 : Fin n → ℝ))
  have hm (a b : C.image) (ha : ‖a‖ ≤ 1) (hb : ‖b‖ ≤ 1) : ‖m a b‖ ≤ 1 := by
    let A := a.val.val
    let B := b.val.val
    change ‖(2⁻¹ : ℝ) • (A*B + B*A)‖ ≤ _
    rw [norm_smul]
    norm_num
    have hAB : ‖A‖ * ‖B‖ ≤ 1 := by simpa using
      mul_le_mul ha hb (norm_nonneg b) zero_le_one
    linarith [norm_add_le (A*B) (B*A), norm_mul_le A B, norm_mul_le B A,
      mul_comm ‖A‖ ‖B‖]
  have err (a b : C.image) (ha : ‖a‖ ≤ 1) (hb : ‖b‖ ≤ 1) :
      ‖D.f (m a b) - D.f a * D.f b‖ ≤ 6*r := diagonalProduct D hr C.mul_mem a b ha hb
  have step (a b c : Fin n → ℝ) (ha : ‖a-b‖ ≤ 6*r) (hc : ‖c‖ ≤ 1) :
      ‖a*c-b*c‖ ≤ 6*r := by
    rw [← sub_mul]
    exact (norm_mul_le _ _).trans ((mul_le_mul ha hc (norm_nonneg _) (by positivity)).trans_eq
      (mul_one _))
  let w := m (m x y) z - m x (m y z)
  have lower : (1-r) * ‖w‖ ≤ ‖D.f w‖ := by
    have hh := D.vf w
    have hi := D.norm_v (D.f w)
    have ht := norm_sub_le_norm_sub_add_norm_sub w (D.v (D.f w)) 0
    rw [sub_zero, sub_zero, norm_sub_rev] at ht
    linarith
  apply lower.trans
  rw [map_sub]
  have hl := step _ _ _ (err x y hx hy) ((D.norm_f z).trans hz)
  have hR := step _ _ _ (err y z hy hz) ((D.norm_f x).trans hx)
  let target := D.f x * D.f y * D.f z
  have left : ‖D.f (m (m x y) z) - target‖ ≤ 12*r := by
    exact (norm_sub_le_norm_sub_add_norm_sub _ (D.f (m x y) * D.f z) _).trans
      (by linarith [err (m x y) z (hm x y hx hy) hz])
  have right : ‖D.f (m x (m y z)) - target‖ ≤ 12*r := by
    have hR' : ‖D.f x * D.f (m y z) - target‖ ≤ 6*r := by
      simpa only [target, mul_comm (D.f x) (D.f (m y z)), mul_assoc, mul_comm (D.f x)] using hR
    exact (norm_sub_le_norm_sub_add_norm_sub _ (D.f x * D.f (m y z)) _).trans
      (by linarith [err x (m y z) hx (hm y z hy hz)])
  have ht' := norm_sub_le_norm_sub_add_norm_sub (D.f (m (m x y) z)) target (D.f (m x (m y z)))
  rw [norm_sub_rev target] at ht'
  linarith

/-- Compare n independent coordinates with a corner of dimension ≤ n−1, QED. -/
theorem simplexSeparated {n : ℕ} (hn : 256 ≤ n) (p : SimplexLegs n)
    {P : Mat (n - 1) →ₗ[ℂ] Mat (n - 1)} (h : Inputs.Projection P)
    (Ψ : Mat (n - 1) →CP Mat (n - 1)) (hΨ : ∀ X, Ψ X = p.A (p.B X)) :
    Separated simplexGap Ψ P := by
  by_contra hsep
  have hn₀ : 0 < n - 1 := by omega
  obtain ⟨t, _, ht, hnear⟩ := near_of_not_separated hn₀ Ψ.toLinearMap P hsep
  have hc : Near t (fun X ↦ p.A (p.B X)) P := by
    intro X
    change ‖p.A (p.B X) - P X‖ ≤ t * ‖X‖
    rw [← hΨ]
    exact hnear X
  obtain ⟨d, _, hd, ⟨C⟩⟩ := cornerExists hn₀ h
  have hr := C.equiv.finrank_eq.symm.trans (simplexRank hn p h ht hc)
  have hc' : ∀ a b : C.image, Commute (a.val : Mat d) (b.val : Mat d) := by
    intro a b
    by_contra hnc
    obtain ⟨u, z, hu, hz, he⟩ := assocWitness C.image C.one_mem C.mul_mem ⟨a, b, hnc⟩
    have ha := simplexAssoc hn p h C ht hc u u z hu hu hz
    rw [he, mul_one] at ha
    have h₄ : (4 : ℝ) / n ≤ 1 / 64 := by
      have hreal : (256 : ℝ) ≤ n := by exact_mod_cast hn
      apply (div_le_iff₀ (by linarith : 0 < (n : ℝ))).mpr
      linarith
    unfold simplexGap at ht
    linarith
  have hdim := commutingDimension C.image hc'
  omega

end AlmostIdempotent.SideResult
