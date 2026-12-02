/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Links.Transport
public import AlmostIdempotent.Structure.Links.Path
import Mathlib.Tactic.Module
import Mathlib.LinearAlgebra.Complex.FiniteDimensional

/-!
# Four-vertex test for the octonion dimension

## Implementation notes

We keep the Euclidean coordinates on the corrected triangle. A vector on the fourth
edge acts by two operators on these coordinates. Their approximate intertwining bounds
the associator of the corrected product. The witness is computed in the Cayley–Dickson
convention used by the model.
-/

@[expose] public section

namespace AlmostIdempotent.N2.Links

open scoped Quaternion

/-- The quaternion units and the doubling unit have an associator of squared norm four. -/
theorem octonionWitness : ∃ a b c : Octonion,
    a.normSq = 1 ∧ b.normSq = 1 ∧ c.normSq = 1 ∧ ((a * b) * c - a * (b * c)).normSq = 4 := by
  let a : Octonion := ⟨⟨0, 1, 0, 0⟩, 0⟩
  let b : Octonion := ⟨⟨0, 0, 1, 0⟩, 0⟩
  let c : Octonion := ⟨0, 1⟩
  refine ⟨a, b, c, ?_⟩
  norm_num [a, b, c, Octonion.normSq, Quaternion.normSq_def', Quaternion.re_mul,
    Quaternion.imI_mul, Quaternion.imJ_mul, Quaternion.imK_mul, show ∀ x y : Octonion,
      (x - y).fst = x.fst - y.fst from fun _ _ ↦ rfl, show ∀ x y : Octonion,
      (x - y).snd = x.snd - y.snd from fun _ _ ↦ rfl]

/-- On an eight-dimensional unital composition algebra some unit associator has norm two. -/
theorem largeAssociator (P : Product (ApproxHurwitz.V 8)) (u : ApproxHurwitz.V 8)
    (hu : ‖u‖ = 1) (hl : UnitAction P u) (hr : ∀ x, P x u = x)
    (hn : ∀ x y, ‖P x y‖ = ‖x‖ * ‖y‖) :
    ∃ a b c, ‖a‖ = 1 ∧ ‖b‖ = 1 ∧ ‖c‖ = 1 ∧ ‖P (P a b) c - P a (P b c)‖ = 2 := by
  rcases hurwitz P u hu hl hr hn with ⟨f, _⟩ | ⟨f, _⟩ | ⟨f, _⟩ | ⟨f, hnorm, hmul⟩
  · have := f.finrank_eq
    simp [ApproxHurwitz.V] at this
  · have := f.finrank_eq
    simp [ApproxHurwitz.V, Complex.finrank_real_complex] at this
  · have := f.finrank_eq
    simp [ApproxHurwitz.V, Quaternion.finrank_eq_four] at this
  obtain ⟨a, b, c, ha, hb, hc, habc⟩ := octonionWitness
  have H (v : Octonion) : v.normSq = ‖f.symm v‖ ^ 2 := by
    simpa [Octonion.normSq] using hnorm (f.symm v)
  have H₁ (v : Octonion) (hv : v.normSq = 1) : ‖f.symm v‖ = 1 := by
    nlinarith [H v, norm_nonneg (f.symm v)]
  refine ⟨f.symm a, f.symm b, f.symm c, H₁ _ ha, H₁ _ hb, H₁ _ hc, ?_⟩
  let z := P (P (f.symm a) (f.symm b)) (f.symm c) - P (f.symm a) (P (f.symm b) (f.symm c))
  have hz : f z = (a * b) * c - a * (b * c) := by simp [z, hmul]
  have hsq : (f z).normSq = ‖z‖ ^ 2 := hnorm z
  rw [hz, habc] at hsq
  change ‖z‖ = 2
  nlinarith [norm_nonneg z]

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

open ApproxHurwitz in
/-- Correct one ordered tensor and keep its bilinear error in the original coordinates. -/
private theorem correction {i j k : Fin r} (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k)
    (forms : ∀ a b : Fin r, a ≠ b → HasEdgeForm d (a, b))
    {f : Chart d (i, j) 8} {g : Chart d (j, k) 8} {v : Chart d (i, k) 8}
    (af : Adapted d f) (ag : Adapted d g) (av : Adapted d v) :
    ∃ B : Product (V 8), (∀ x y, ‖B x y‖ = ‖x‖ * ‖y‖) ∧
      ∀ x y, ‖B x y - tensor d f g v x y‖ ≤ triangle h * ‖x‖ * ‖y‖ := by
  obtain ⟨hu, hs⟩ := tensorSmall d.nonneg d.small
  apply correctTriangle (by simp [V]) _ hu _ (unitComposition d hij hjk hik forms af ag av)
  norm_num [radius] at hs
  unfold polarSmall
  linarith

open ApproxHurwitz in
/-- The corrected tensors give two-sided bounds for the right multipliers at the fourth edge. -/
private theorem twoSided {i j k : Fin r} (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k)
    (forms : ∀ a b : Fin r, a ≠ b → HasEdgeForm d (a, b))
    {f : Chart d (i, j) 8} {g : Chart d (j, k) 8} {v : Chart d (i, k) 8}
    (af : Adapted d f) (ag : Adapted d g) (av : Adapted d v) (x y : V 8) :
    ‖tensor d f g v x y‖ ≤ 2 * ‖y‖ * ‖x‖ ∧ ‖y‖ * ‖x‖ ≤ 2 * ‖tensor d f g v x y‖ := by
  obtain ⟨B, hn, hb⟩ := correction d hij hjk hik forms af ag av
  have H := (abs_norm_sub_norm_le (B x y) _).trans (hb x y)
  rw [hn] at H
  have H' := (ApproxHurwitz.tensorSmall d.nonneg d.small).2
  norm_num [radius] at H'
  have ht : triangle h ≤ 1 / 2 := by unfold triangle polarFactor; linarith
  have hxy := mul_le_mul_of_nonneg_right ht (mul_nonneg (norm_nonneg x) (norm_nonneg y))
  obtain ⟨h₁, h₂⟩ := abs_le.mp H
  constructor <;> linarith [mul_nonneg (norm_nonneg x) (norm_nonneg y)]

open ApproxHurwitz in
/-- Both directions of the change between ambient and Euclidean edge norms. -/
private theorem chartBounds {p : Fin r × Fin r} {n : ℕ} {f : Chart d p n}
    (af : Adapted d f) (x : V n) : ‖f x‖ ≤ 2 * ‖x‖ ∧ ‖x‖ ≤ 2 * ‖f x‖ := by
  obtain ⟨hl, hu⟩ := abs_le.mp (af x)
  have he : edgeError h ≤ 1 / 2 := by
    unfold edgeError edgeFactor
    linarith [(gridBounds d).2.2]
  have H := mul_le_mul_of_nonneg_right he (sq_nonneg ‖f x‖)
  constructor
  · by_contra! ht
    nlinarith [mul_self_lt_mul_self (by positivity) ht, sq_nonneg ‖x‖]
  · by_contra! ht
    nlinarith [mul_self_lt_mul_self (by positivity) ht, sq_nonneg ‖f x‖]

open ApproxHurwitz in
/-- Removing the output chart on one product leaves the doubled ambient product up to
the incident-edge projection error. -/
private theorem ambientTensor {i j k : Fin r} (hij : i ≠ j) (hjk : j ≠ k) (hik : i ≠ k)
    (form : HasEdgeForm d (i, j)) {n : ℕ}
    (f : Chart d (i, j) n) (g : Chart d (j, k) n) (v : Chart d (i, k) n) (a b : V n) :
    ‖(v (tensor d f g v a b) : A) - (2 : ℝ) • m (f a) (g b)‖ ≤
      1200 * grid h * ‖f a‖ * ‖g b‖ := by
  have H := (orderedCancellation d hij hjk hik (p := (i, j)) (q := (j, k)) (s := (i, k))
    (Or.inl rfl) (Or.inl rfl) (Or.inl rfl) form (f a) (g b)).1
  simpa [tensor, mixedProductBound] using H

omit [FiniteDimensional ℝ A] in
include d in
/-- Two successive incident-product approximations give the nested ambient product. -/
private theorem nestedBound (x y z u v : A)
    (hu : ‖u - (2 : ℝ) • m x y‖ ≤ 1200 * grid h * ‖x‖ * ‖y‖)
    (hv : ‖v - (2 : ℝ) • m u z‖ ≤ 1200 * grid h * ‖u‖ * ‖z‖) :
    ‖v - (4 : ℝ) • m (m x y) z‖ ≤ 7000 * grid h * ‖x‖ * ‖y‖ * ‖z‖ := by
  have hs := d.nonneg.trans (gridBounds d).1
  have hxy := mul_nonneg (norm_nonneg x) (norm_nonneg y)
  have H := norm_sub_norm_le u ((2 : ℝ) • m x y)
  rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)] at H
  have hu' : ‖u‖ ≤ 3 * (‖x‖ * ‖y‖) := by
    linarith [mulBound d x y, mul_le_mul_of_nonneg_right (gridBounds d).2.2 hxy, hxy]
  have H' := mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hu'
    (mul_nonneg (by norm_num : (0 : ℝ) ≤ 1200) hs)) (norm_nonneg z)
  have hm := mulBound d (u - (2 : ℝ) • m x y) z
  have he := mul_le_mul_of_nonneg_right hu (norm_nonneg z)
  have hid : v - (4 : ℝ) • m (m x y) z = (v - (2 : ℝ) • m u z) +
      (2 : ℝ) • m (u - (2 : ℝ) • m x y) z := by
    simp only [map_sub, map_smul, LinearMap.sub_apply, LinearMap.smul_apply]
    module
  rw [hid]
  refine (norm_add_le ..).trans ?_
  rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)]
  linarith [mul_nonneg hs (mul_nonneg hxy (norm_nonneg z))]

open ApproxHurwitz in
/-- Equation (6) on a four-vertex path. The endpoint multipliers almost commute on the
middle edge by the fully polarized Jordan identity at the sum of the first two atoms. -/
theorem pathEstimate {i j k l : Fin r} (hij : i ≠ j) (hik : i ≠ k) (hil : i ≠ l)
    (hjk : j ≠ k) (hjl : j ≠ l) (hkl : k ≠ l)
    (forms : ∀ a b : Fin r, a ≠ b → HasEdgeForm d (a, b))
    {f : Chart d (i, j) 8} {g : Chart d (j, k) 8} {v : Chart d (i, k) 8}
    {s : Chart d (k, l) 8} {t : Chart d (j, l) 8} {w : Chart d (i, l) 8}
    (af : Adapted d f) (ag : Adapted d g) (as' : Adapted d s) (aw : Adapted d w)
    (a b c : V 8) :
    ‖tensor d v s w (tensor d f g v a b) c - tensor d f t w a (tensor d g s t b c)‖ ≤
      triangle h * ‖a‖ * ‖b‖ * ‖c‖ := by
  let ab := tensor d f g v a b
  let bc := tensor d g s t b c
  let left := tensor d v s w ab c
  let right := tensor d f t w a bc
  let X : A := f a
  let Y : A := g b
  let Z : A := s c
  have hab := ambientTensor d hij hjk hik (forms i j hij) f g v a b
  have hbc := ambientTensor d hjk hkl hjl (forms j k hjk) g s t b c
  have hl := ambientTensor d hik hkl hil (forms i k hik) v s w ab c
  have hr := ambientTensor d hij hjl hil (forms i j hij) f t w a bc
  have hleft := nestedBound d X Y Z (v ab) (w left) hab hl
  have hright : ‖(w right : A) - (4 : ℝ) • m (m Z Y) X‖ ≤
      7000 * grid h * ‖Z‖ * ‖Y‖ * ‖X‖ := by
    apply nestedBound d Z Y X (t bc)
    · rw [d.algebra.comm Z Y, mul_right_comm]
      exact hbc
    · rw [d.algebra.comm (t bc : A) X, mul_right_comm]
      exact hr
  have hcom := pathComm d hij hik hil hjk hjl hkl (f a) (s c)
  change ‖commutator m Z X‖ ≤ 3000 * grid h * ‖X‖ * ‖Z‖ at hcom
  have H := (commutator m Z X).le_opNorm Y
  have H' := mul_le_mul_of_nonneg_right hcom (norm_nonneg Y)
  have he : ‖(4 : ℝ) • m (m X Y) Z - (4 : ℝ) • m (m Z Y) X‖ ≤
      12000 * grid h * ‖X‖ * ‖Y‖ * ‖Z‖ := by
    rw [← smul_sub, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 4),
      d.algebra.comm (m X Y) Z, d.algebra.comm (m Z Y) X]
    change 4 * ‖commutator m Z X Y‖ ≤ _
    calc
      _ ≤ 4 * (3000 * grid h * ‖X‖ * ‖Z‖ * ‖Y‖) := by
        exact mul_le_mul_of_nonneg_left (H.trans H') (by norm_num)
      _ = _ := by ring
  have hcon := (chartBounds d aw (left - right)).2
  rw [map_sub] at hcon
  have htr := norm_sub_le_norm_sub_add_norm_sub (w left : A) ((4 : ℝ) • m (m X Y) Z) (w right)
  have htr' := norm_sub_le_norm_sub_add_norm_sub ((4 : ℝ) • m (m X Y) Z)
    ((4 : ℝ) • m (m Z Y) X) (w right : A)
  rw [norm_sub_rev ((4 : ℝ) • m (m Z Y) X) (w right : A)] at htr'
  have hg := d.nonneg.trans (gridBounds d).1
  have hXYZ : ‖X‖ * ‖Y‖ * ‖Z‖ ≤ (2 * ‖a‖) * (2 * ‖b‖) * (2 * ‖c‖) := by
    gcongr
    · exact (chartBounds d af a).1
    · exact (chartBounds d ag b).1
    · exact (chartBounds d as' c).1
  have hscale := mul_le_mul_of_nonneg_left hXYZ hg
  have hnon := mul_nonneg hg
    (mul_nonneg (mul_nonneg (norm_nonneg a) (norm_nonneg b)) (norm_nonneg c))
  change ‖left - right‖ ≤ _
  unfold triangle polarFactor tensorError tensorFactor edgeError edgeFactor
  change ‖left - right‖ ≤ 2 * ‖(w left : A) - (w right : A)‖ at hcon
  linarith

open ApproxHurwitz in
/-- Transport along a four-vertex path in dimension eight (effective 3.2).
Equation (6) compares the two projected products on the path. Normalize a corrected
triangle tensor at two unit inputs, then conjugate by both multipliers of a fixed
unit vector on the last edge to obtain the intertwining bounds. -/
theorem quartetCoordinates {i j k l : Fin r} (hij : i ≠ j) (hik : i ≠ k) (hil : i ≠ l)
    (hjk : j ≠ k) (hjl : j ≠ l) (hkl : k ≠ l)
    (forms : ∀ a b : Fin r, a ≠ b → ApproxHurwitz.HasEdgeForm d (a, b))
    (h₁ : d.mixedDim {i} {j} = 8) (h₂ : d.mixedDim {j} {k} = 8) (h₃ : d.mixedDim {i} {k} = 8)
    (h₄ : d.mixedDim {k} {l} = 8) (h₅ : d.mixedDim {j} {l} = 8) (h₆ : d.mixedDim {i} {l} = 8) :
    ∃ (P : Product (ApproxHurwitz.V 8)) (u : ApproxHurwitz.V 8), ‖u‖ = 1 ∧ UnitAction P u ∧
      (∀ x, P x u = x) ∧ (∀ x y, ‖P x y‖ = ‖x‖ * ‖y‖) ∧
      Nonempty (QuartetTransport P u (triangle h)) := by
  obtain ⟨f, af⟩ := existsChart d (i, j) h₁ (forms i j hij)
  obtain ⟨g, ag⟩ := existsChart d (j, k) h₂ (forms j k hjk)
  obtain ⟨v, av⟩ := existsChart d (i, k) h₃ (forms i k hik)
  obtain ⟨s, as'⟩ := existsChart d (k, l) h₄ (forms k l hkl)
  obtain ⟨t, at'⟩ := existsChart d (j, l) h₅ (forms j l hjl)
  obtain ⟨w, aw⟩ := existsChart d (i, l) h₆ (forms i l hil)
  obtain ⟨B, hn, hb⟩ := correction d hij hjk hik forms af ag av
  obtain ⟨z, hz⟩ := exists_norm_eq (V 8) (zero_le_one : (0 : ℝ) ≤ 1)
  have left : Function.Injective (B z) := (injective_iff_map_eq_zero _).2 fun x hx ↦
    norm_eq_zero.mp (by simpa [hx, hz] using (hn z x).symm)
  have right : Function.Injective (B.flip z) := (injective_iff_map_eq_zero _).2 fun x hx ↦ by
    change B x z = 0 at hx
    exact norm_eq_zero.mp (by simpa [hx, hz] using (hn x z).symm)
  let L := LinearEquiv.ofInjectiveEndo (B z) left
  let R := LinearEquiv.ofInjectiveEndo (B.flip z) right
  have hL (x : V 8) : ‖L.symm x‖ = ‖x‖ := by
    have H := hn z (L.symm x)
    change ‖L (L.symm x)‖ = _ at H
    simpa [hz] using H.symm
  have hR (x : V 8) : ‖R.symm x‖ = ‖x‖ := by
    have H := hn (R.symm x) z
    change ‖R (R.symm x)‖ = _ at H
    simpa [hz] using H.symm
  let u := B z z
  have hu : ‖u‖ = 1 := by simp [u, hn, hz]
  let P := B.compl₁₂ R.symm.toLinearMap L.symm.toLinearMap
  have hl (x : V 8) : P u x = x := by
    change B (R.symm (R z)) (L.symm x) = x
    rw [R.symm_apply_apply]
    exact L.apply_symm_apply x
  have hr (x : V 8) : P x u = x := by
    change B (R.symm x) (L.symm (L z)) = x
    rw [L.symm_apply_apply]
    exact R.apply_symm_apply x
  refine ⟨P, u, hu, hl, hr, fun x y ↦ (hn (R.symm x) (L.symm y)).trans
    (congrArg₂ (· * ·) (hR x) (hL y)), ?_⟩
  let A := (tensor d f g v).compl₁₂ R.symm.toLinearMap L.symm.toLinearMap
  let D := (tensor d f t w).compl₁₂ R.symm.toLinearMap LinearMap.id
  let M := (tensor d v s w).flip
  let N := (tensor d g s t).flip.compl₂ L.symm.toLinearMap
  have ht : 0 ≤ triangle h :=
    mul_nonneg (by norm_num [polarFactor]) (tensorSmall d.nonneg d.small).1
  apply transportOfPath P A D M N u hu ht
  · intro a b
    change ‖tensor d f g v (R.symm a) (L.symm b) - B (R.symm a) (L.symm b)‖ ≤ _
    rw [norm_sub_rev]
    simpa only [hR, hL] using hb (R.symm a) (L.symm b)
  · intro a b c
    change ‖tensor d v s w (tensor d f g v (R.symm a) (L.symm b)) c -
      tensor d f t w (R.symm a) (tensor d g s t (L.symm b) c)‖ ≤ _
    simpa only [hR, hL] using pathEstimate d hij hik hil hjk hjl hkl forms
      (v := v) (t := t) af ag as' aw (R.symm a) (L.symm b) c
  · exact fun c a ↦ twoSided d hik hkl hil forms av as' aw a c
  · intro c b
    change ‖tensor d g s t (L.symm b) c‖ ≤ _ ∧ _ ≤ 2 * ‖tensor d g s t (L.symm b) c‖
    simpa only [hL] using twoSided d hjk hkl hjl forms ag as' at' (L.symm b) c

end AlmostIdempotent.N2.Links
