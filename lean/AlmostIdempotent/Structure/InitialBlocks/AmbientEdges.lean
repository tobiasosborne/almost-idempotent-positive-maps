/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.InitialBlocks.CoordinateMap
import Mathlib.Tactic.Module

/-!
# Ambient product estimates on the triangle edges

## Implementation notes

Remove the output chart with its norm comparison. The error from the mixed projection
and the correction of the Euclidean tensor are then measured in the same ambient norm.
-/

@[expose] public section

namespace AlmostIdempotent.N2.TriangleFrame

open ApproxHurwitz TriangleMatrix

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} {d : Diagonal m e h r}
variable {I : Fin 3 ↪ Fin r} {n : ℕ} (T : TriangleFrame d I n)

/-- An adapted chart converts a squared Euclidean coefficient into the correct multiple
of the sum of endpoint atoms. -/
theorem square_bound (hm : d.Maximal) (s : Fin 3) (a : V n) :
    ‖m (T.image s a) (T.image s a) - ‖a‖ ^ 2 • (d.p {I (row s)} + d.p {I (col s)})‖ ≤
      triangle h * ‖a‖ ^ 2 := by
  let p := d.p {I (row s)} + d.p {I (col s)}
  let x := T.chart s a
  obtain ⟨_, _, hform⟩ := edgeForm d hm _ _ (I.injective.ne (row_ne_col s))
  have hs : ‖m (x : A) x - ‖x‖ ^ 2 • p‖ ≤ edgeError h * ‖x‖ ^ 2 := (hform x).2.2
  have af : Adapted d (T.chart s) := by fin_cases s <;> first | exact T.af | exact T.ag | exact T.av
  have hp : ‖p‖ ≤ 4 := (norm_add_le ..).trans (by linarith [(d.partial_bounds {I (row s)}).1,
    (d.partial_bounds {I (col s)}).1])
  have ht := norm_sub_le_norm_sub_add_norm_sub (m (x : A) x) (‖x‖ ^ 2 • p) (‖a‖ ^ 2 • p)
  rw [← sub_smul, norm_smul, Real.norm_eq_abs, abs_sub_comm] at ht
  have he := (edgeScales d.nonneg d.small).1
  have H := mul_le_mul (af a) hp (norm_nonneg p) (by positivity :
    0 ≤ edgeError h * ‖x‖ ^ 2)
  have hn : ‖x‖ ^ 2 ≤ 2 * ‖a‖ ^ 2 := by
    have H' : ‖x‖ ≤ 1.1 * ‖a‖ := (T.chart_norm s a).2
    nlinarith [sq_le_sq' (by linarith [norm_nonneg x, norm_nonneg a]) H', sq_nonneg ‖a‖]
  change ‖m (x : A) x - ‖a‖ ^ 2 • p‖ ≤ _
  unfold triangle polarFactor tensorError tensorFactor
  linarith [mul_le_mul_of_nonneg_left hn he, mul_nonneg he (sq_nonneg ‖a‖)]

/-- A Euclidean table entry within three triangle tolerances yields an ambient Jordan
entry within ten, for either ordering of each of the three edge projections. -/
private theorem incident {i j k : Fin r} (hm : d.Maximal) (hij : i ≠ j) (hjk : j ≠ k)
    (hik : i ≠ k) {p q s : Fin r × Fin r} (hp : Orders p i j) (hq : Orders q j k)
    (hs : Orders s i k) {f : Chart d p n} {g : Chart d q n} {v : Chart d s n}
    (af : Adapted d f) (ag : Adapted d g) (av : Adapted d v) (a b c : V n)
    (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (hc : ‖tensor d f g v a b - c‖ ≤ 3 * triangle h) :
    ‖m (f a) (g b) - (2⁻¹ : ℝ) • (v c : A)‖ ≤ 10 * triangle h := by
  have form : HasEdgeForm d p := by
    rcases hp with rfl | rfl
    · exact edgeForm d hm i j hij
    · exact edgeForm d hm j i hij.symm
  have H := (orderedCancellation d hij hjk hik hp hq hs form (f a) (g b)).1
  let z := tensor d f g v a b
  have hz : (v z : A) = (2 : ℝ) • d.H {s.1} {s.2} (m (f a) (g b)) := by simp [z, tensor]
  rw [← hz, norm_sub_rev] at H
  obtain ⟨_, hl, _⟩ := edgeScales d.nonneg d.small
  have cmp {p' : Fin r × Fin r} {k : Chart d p' n} (ak : Adapted d k) (t : V n) :=
    (normComparison (norm_nonneg _) (norm_nonneg _) hl (ak t)).2
  have hs₀ := d.nonneg.trans (Links.gridBounds d).1
  have H' : ‖(2 : ℝ) • m (f a) (g b) - (v z : A)‖ ≤ 4800 * grid h := by
    unfold mixedProductBound at H
    have hfa : ‖f a‖ ≤ 2 := by linarith [cmp af a]
    have hgb : ‖g b‖ ≤ 2 := by linarith [cmp ag b]
    exact H.trans (by calc
      _ ≤ 1200 * grid h * 2 * 2 := by gcongr
      _ = _ := by ring)
  have hv := cmp av (z - c)
  rw [map_sub] at hv
  have hr := norm_sub_le_norm_sub_add_norm_sub ((2 : ℝ) • m (f a) (g b)) (v z : A) (v c : A)
  have half : m (f a) (g b) - (2⁻¹ : ℝ) • (v c : A) =
      (2⁻¹ : ℝ) • ((2 : ℝ) • m (f a) (g b) - (v c : A)) := by module
  rw [half, norm_smul]
  change ‖(v z : A) - (v c : A)‖ ≤ 1.1 * ‖z - c‖ at hv
  change ‖z - c‖ ≤ _ at hc
  norm_num
  unfold triangle polarFactor tensorError tensorFactor edgeError edgeFactor at *
  linarith

variable {K : Type} [NonAssocRing K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
variable [HermMat.StandardCase K 3] (F : TriangleCoefficients T.P K)

/-- All three incident ambient products have the Hermitian coefficients: ordinary forward
multiplication, left conjugate multiplication and right conjugate multiplication. -/
theorem incident_table (hm : d.Maximal) (a b : V n) (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) :
    ‖m (T.image 0 a) (T.image 1 b) - (2⁻¹ : ℝ) • T.image 2 (T.P a b)‖ ≤ 10 * triangle h ∧
    ‖m (T.image 0 a) (T.image 2 b) - (2⁻¹ : ℝ) • T.image 1
      (F.coord.symm (star (F.coord a) * F.coord b))‖ ≤ 10 * triangle h ∧
    ‖m (T.image 1 a) (T.image 2 b) - (2⁻¹ : ℝ) • T.image 0
      (F.coord.symm (F.coord b * star (F.coord a)))‖ ≤ 10 * triangle h := by
  have h₀₁ : I 0 ≠ I 1 := I.injective.ne (by decide)
  have h₁₂ : I 1 ≠ I 2 := I.injective.ne (by decide)
  have h₀₂ : I 0 ≠ I 2 := I.injective.ne (by decide)
  let l := F.coord.symm (star (F.coord a) * F.coord b)
  let r' := F.coord.symm (F.coord b * star (F.coord a))
  have hl : T.P a l = b := by
    apply F.coord.injective
    simp [F.mul, l, F.left, ha]
  have hr : T.P r' a = b := by
    apply F.coord.injective
    simp [F.mul, r', F.right, ha]
  obtain ⟨hl', hr'⟩ := triangleDivisionEstimates d hm h₀₁ h₁₂ h₀₂ T.af T.ag T.av T.P T.normP
    T.near a b l r' ha hl hr
  rw [hb, mul_one] at hl' hr'
  have ht : 0 ≤ triangle h :=
    mul_nonneg (by norm_num [polarFactor]) (tensorSmall d.nonneg d.small).1
  constructor
  · apply incident hm h₀₁ h₁₂ h₀₂ (Or.inl rfl) (Or.inl rfl) (Or.inl rfl) T.af T.ag T.av
      a b (T.P a b) ha hb
    have H := T.near a b
    rw [ha, hb, mul_one, mul_one] at H
    linarith
  constructor
  · exact incident hm h₀₁.symm h₀₂ h₁₂ (Or.inr rfl) (Or.inl rfl) (Or.inl rfl) T.af T.av T.ag
      a b l ha hb hl'
  · apply incident hm h₁₂ h₀₂.symm h₀₁.symm (Or.inl rfl) (Or.inr rfl) (Or.inr rfl) T.ag T.av T.af
      a b r' ha hb
    simpa [tensor, d.algebra.comm (T.v b) (T.g a)] using hr'

end AlmostIdempotent.N2.TriangleFrame
