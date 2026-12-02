/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Topology.CubicalDegree
public import Mathlib.Analysis.Normed.Module.FiniteDimension
public import Mathlib.Tactic.FieldSimp
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.Positivity

/-!
# An even boundary map cannot enclose a single zero of index one

## Implementation notes

We compare sign tests with the coordinate half-spaces. Near the origin the two sets of
tests coincide. Away from the origin each map has a coordinate of constant sign locally.
A Lebesgue number for this open cover gives a single cubical mesh on which to count.
-/

@[expose] public section

open Filter Metric Set
open scoped Topology

namespace CubicalParity

variable {ι : Type*} [Fintype ι]

/-- Rescale a grid center into real coordinates. -/
private noncomputable def sample (N : ℕ) (x : ι → ℤ) (i : ι) : ℝ := (x i : ℝ) / N

/-- Grid points in the integer box rescale into the closed unit ball. -/
private theorem sample_norm_le {N : ℕ} (hN : 0 < N) {x : ι → ℤ} (h : ∀ i, |x i| ≤ N) :
    ‖sample N x‖ ≤ 1 := by
  apply (pi_norm_le_iff_of_nonneg zero_le_one).2
  intro i
  simp only [sample, Real.norm_eq_abs, abs_div, abs_of_nonneg (show (0 : ℝ) ≤ N by positivity)]
  rw [div_le_one (by exact_mod_cast hN)]
  exact_mod_cast h i

/-- A face center lies within one rescaled grid step of its cell center. -/
private theorem sample_near {N : ℕ} {x y : ι → ℤ} (h : IsFace y x) :
    dist (sample N y) (sample N x) ≤ 1 / (N : ℝ) := by
  rw [dist_eq_norm]
  apply (pi_norm_le_iff_of_nonneg (by positivity)).2
  intro i
  simp only [Pi.sub_apply, sample, Real.norm_eq_abs, ← sub_div, abs_div,
    abs_of_nonneg (show (0 : ℝ) ≤ N by positivity)]
  apply div_le_div_of_nonneg_right _ (Nat.cast_nonneg _)
  have := h i
  have hb : |y i - x i| ≤ 1 := by rw [abs_le]; omega
  exact_mod_cast hb

/-- The sign of a continuous real function is locally constant at a nonzero value. -/
private theorem locally_constant_sign {X : Type*} [TopologicalSpace X] {f : X → ℝ} {x : X}
    (hc : ContinuousAt f x) (hx : f x ≠ 0) :
    ∀ᶠ y in 𝓝 x, decide (0 < f y) = decide (0 < f x) := by
  rcases lt_or_gt_of_ne hx with h | h
  · filter_upwards [hc.eventually_lt continuousAt_const h] with y hy
    simp [not_lt.mpr hy.le, not_lt.mpr h.le]
  · filter_upwards [continuousAt_const.eventually_lt hc h] with y hy
    simp [h, hy]

variable [Nonempty ι]

/-- A map on a finite-dimensional cube, equal to the identity near zero and even on
the boundary, has a second zero provided it is continuous away from the origin. -/
theorem exists_ne_zero_of_even_boundary (f : (ι → ℝ) → ι → ℝ)
    (hc : ∀ x ≠ 0, ContinuousAt f x) (h0 : f =ᶠ[𝓝 0] id)
    (he : ∀ x, ‖x‖ = 1 → f x = f (-x)) :
    ∃ x ≠ 0, ‖x‖ ≤ 1 ∧ f x = 0 := by
  classical
  by_contra! hno
  let good (U : Set (ι → ℝ)) := (∀ y ∈ U, f y = y) ∨
    ∃ (i j : ι) (b c : Bool), ∀ y ∈ U,
      decide (0 < f y i) = b ∧ decide (0 < y j) = c
  let 𝒰 := {U : Set (ι → ℝ) // IsOpen U ∧ good U}
  have cover : closedBall (0 : ι → ℝ) 1 ⊆ ⋃ U : 𝒰, U.val := by
    intro x hx
    apply mem_iUnion.mpr
    by_cases hz : x = 0
    · subst x
      obtain ⟨U, hU, ho, hm⟩ := _root_.mem_nhds_iff.mp h0
      exact ⟨⟨U, ho, Or.inl (fun y hy ↦ hU hy)⟩, hm⟩
    · have hfx := hno x hz (by simpa using hx)
      obtain ⟨i, hi⟩ : ∃ i, f x i ≠ 0 := by simpa [funext_iff] using hfx
      obtain ⟨j, hj⟩ : ∃ j, x j ≠ 0 := by simpa [funext_iff] using hz
      have h₁ := locally_constant_sign ((continuous_apply i).continuousAt.comp (hc x hz)) hi
      have h₂ := locally_constant_sign (f := fun z : ι → ℝ ↦ z j)
        (continuous_apply j).continuousAt hj
      obtain ⟨U, hU, ho, hm⟩ := _root_.mem_nhds_iff.mp (h₁.and h₂)
      exact ⟨⟨U, ho, Or.inr ⟨i, j, _, _, fun _ hy ↦ hU hy⟩⟩, hm⟩
  obtain ⟨δ, hδ, hcover⟩ := lebesgue_number_lemma_of_metric (isCompact_closedBall _ _)
    (fun U : 𝒰 ↦ U.property.1) cover
  obtain ⟨k, hk⟩ := exists_nat_one_div_lt hδ
  let m := k + 1
  let N := 2 * m
  have hm : 0 < m := Nat.zero_lt_succ _
  have hN : 0 < N := by dsimp [N]; omega
  have hmesh : 1 / (N : ℝ) < δ := by
    apply lt_of_le_of_lt _ hk
    apply one_div_le_one_div_of_le (by positivity)
    dsimp [N, m]
    push_cast
    linarith
  let s (i : ι) (x : ι → ℤ) := decide (0 < f (sample N x) i)
  have hs (i : ι) (x : ι → ℤ) (hb : ∀ j, |x j| ≤ 2 * (m : ℤ))
      (hb' : ∃ j, x j = 2 * (m : ℤ)) : s i x = s i (-x) := by
    have hu := sample_norm_le (x := x) hN (by simpa [N] using hb)
    obtain ⟨j, hj⟩ := hb'
    have hcj : sample N x j = 1 := by
      simp only [sample, hj, N, Nat.cast_mul, Nat.cast_ofNat, Int.cast_mul, Int.cast_ofNat,
        Int.cast_natCast]
      field_simp
    have hl := norm_le_pi_norm (sample N x) j
    rw [hcj, norm_one] at hl
    have hn : sample N (-x) = -sample N x := by ext a; simp [sample, neg_div]
    simp only [s, hn, ← he _ (le_antisymm hu hl)]
  obtain ⟨a, ha⟩ := exists_index_ne_of_even_boundary m hm s hs
  have hb : ‖sample N (center a)‖ ≤ 1 := by
    apply sample_norm_le hN
    intro j
    have := (a j).isLt
    simp only [center, abs_le]
    dsimp [N] at *
    omega
  obtain ⟨U, hU⟩ := hcover _ (by simpa using hb)
  have hmem {y} (hy : IsFace y (center a)) : sample N y ∈ U.val :=
    hU (lt_of_le_of_lt (sample_near (N := N) hy) hmesh)
  have hsign (i : ι) (y : ι → ℤ) : decide (0 < sample N y i) = decide (0 < y i) := by
    simp [sample, div_pos_iff_of_pos_right (show (0 : ℝ) < N by exact_mod_cast hN)]
  apply ha
  rcases U.property.2 with hid | ⟨i, j, b, c, huv⟩
  · exact index_congr _ fun i y hy ↦ by simp [s, hid _ (hmem hy), hsign]
  · rw [index_eq_zero_of_constant (i := i) (b := b) (by simp)
        (fun y hy ↦ (huv _ (hmem hy)).1),
      index_eq_zero_of_constant (i := j) (b := c) (by simp)
        (fun y hy ↦ (hsign j y).symm.trans (huv _ (hmem hy)).2)]

end CubicalParity
