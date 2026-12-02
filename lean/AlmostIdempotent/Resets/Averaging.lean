/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Infinitesimal
import Mathlib.Analysis.Convex.Combination
import Mathlib.Analysis.Normed.Module.Convex
import Mathlib.Analysis.Normed.Module.Normalize

/-!
# Equivariant cochains and diagonal restriction (t2-reset-bijective 4–5)

The same decomposition is used for Albert automorphisms after bounded generation.

## Implementation notes

The correction evaluates the cochain at the complementary coordinate projection. Unit
normalization already kills constant inputs. The convex hull of a product of two-point
sets extends the sign estimate to the full coordinate face.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {J : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J] [Mul J] [One J]

/-- Linearized coboundary in the sign convention of t2-reset-bijective 1. -/
def coboundary (T : J →ₗ[ℝ] J) (x y : J) := T (x * y) - T x * y - x * T y

/-- Orbit-average output needed from the automorphism group (t2-reset-bijective 4,
t2-albert-reset-structural 5.1). -/
def AverageEstimate (G : Set (J ≃ₗ[ℝ] J)) (L : ℝ) : Prop :=
  ∀ (B : Product J) (b D : ℝ), 0 ≤ b → 0 ≤ D → (∀ x y, B x y = B y x) → (∀ x, B 1 x = 0) →
    (∀ x y, ‖B x y‖ ≤ b * ‖x‖ * ‖y‖) →
    (∀ x y, ‖firstVariation B x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖) →
    ∃ (C : Product J) (T : J →ₗ[ℝ] J), T 1 = 0 ∧ (∀ x, ‖T x‖ ≤ 4 * L * b * ‖x‖) ∧
      (∀ x y, ‖B x y + coboundary T x y - C x y‖ ≤ derivationFactor * L * D * ‖x‖ * ‖y‖) ∧
      (∀ x y, C x y = C y x) ∧ (∀ x, C 1 x = 0) ∧ (∀ x y, ‖C x y‖ ≤ b * ‖x‖ * ‖y‖) ∧
      (∀ x y, ‖firstVariation C x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖) ∧
      ∀ g ∈ G, ∀ x y, C (g x) (g y) = g (C x y)

/-- The diagonal projection complementary to the coordinate atom. -/
private def mask {n : ℕ} (i : Fin n) : Diag n := fun j ↦ if j = i then 0 else 1

/-- All entries of the complementary projection are contractions. -/
private theorem mask_norm {n : ℕ} (i : Fin n) : ‖mask i‖ ≤ 1 := by
  apply (pi_norm_le_iff_of_nonneg zero_le_one).2
  intro j
  by_cases h : j = i <;> simp [mask, h]

/-- A linear functional on a coordinate face is bounded by its values at the signs. -/
private theorem faceBound {n : ℕ} (i : Fin n) (L : Diag n →ₗ[ℝ] ℝ) {k : ℝ}
    (h : ∀ s : Diag n, s i = 0 → (∀ j, j ≠ i → s j = -1 ∨ s j = 1) → ‖L s‖ ≤ k)
    (x : Diag n) (hx : x i = 0) : ‖L x‖ ≤ ‖x‖ * k := by
  by_cases hz : x = 0
  · simp [hz]
  let t (j : Fin n) : Set ℝ := if j = i then {0} else {-1, 1}
  let v := NormedSpace.normalize x
  have hv : ‖v‖ = 1 := NormedSpace.norm_normalize hz
  have hvi : v i = 0 := by simp [v, NormedSpace.normalize, hx]
  have hvh : v ∈ convexHull ℝ (Set.univ.pi t) := by
    apply mem_convexHull_pi
    intro j _
    by_cases hj : j = i
    · simp [t, hj, hvi]
    · simp only [t, ite_eq_right hj, convexHull_pair, segment_eq_Icc (by norm_num : (-1 : ℝ) ≤ 1)]
      exact abs_le.mp ((norm_le_pi_norm v j).trans hv.le)
  have incl : Set.univ.pi t ⊆ L ⁻¹' Metric.closedBall 0 k := by
    intro s hs
    have hi : s i = 0 := by simpa [t] using hs i (Set.mem_univ _)
    have hj (j : Fin n) (hj : j ≠ i) : s j = -1 ∨ s j = 1 := by
      simpa [t, hj] using hs j (Set.mem_univ _)
    simpa [Metric.mem_closedBall, dist_zero_right] using h s hi hj
  have hvL := convexHull_min incl ((convex_closedBall (0 : ℝ) k).linear_preimage L) hvh
  have hL : ‖L v‖ ≤ k := by simpa [Metric.mem_closedBall, dist_zero_right] using hvL
  calc
    ‖L x‖ = ‖L (‖x‖ • v)‖ := by rw [show ‖x‖ • v = x from NormedSpace.norm_smul_normalize x]
    _ = ‖x‖ * ‖L v‖ := by rw [map_smul, norm_smul, Real.norm_of_nonneg (norm_nonneg x)]
    _ ≤ _ := by gcongr

/-- Evaluation of the first variation on a face controls the centered cochain. -/
private theorem centeredBound {n : ℕ} (C : Product (Diag n)) {D : ℝ} (h₀ : 0 ≤ D)
    (hD : ∀ x y, ‖firstVariation C x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖)
    (i : Fin n) (x y : Diag n) (hx : x i = 0) (hy : y i = 0) :
    ‖C x y i - C (mask i) (x * y) i‖ ≤ ‖x‖ * (D * ‖y‖) := by
  let L : Diag n →ₗ[ℝ] ℝ := (LinearMap.proj i).comp
    (C.flip y - (C (mask i)).comp (LinearMap.mulRight ℝ y))
  change ‖L x‖ ≤ _
  apply faceBound i L _ x hx
  intro s hi hs
  have hsq : s * s = mask i := by
    ext j
    by_cases hj : j = i
    · simp [Pi.mul_apply, mask, hj, hi]
    · rcases hs j hj with h | h <;> simp [Pi.mul_apply, mask, hj, h]
  have hqy : mask i * y = y := by
    ext j
    by_cases hj : j = i <;> simp [mask, hj, hy]
  have hnorm : ‖s‖ ≤ 1 := by
    apply (pi_norm_le_iff_of_nonneg zero_le_one).2
    intro j
    by_cases hj : j = i
    · simp [hj, hi]
    · rcases hs j hj with h | h <;> simp [h]
  have htest := (norm_le_pi_norm (firstVariation C s y) i).trans (hD s y)
  simp only [firstVariation, hsq, hqy, Pi.sub_apply, Pi.add_apply, Pi.mul_apply, hi, hy,
    show mask i i = 0 by simp [mask], zero_mul, mul_zero, add_zero] at htest
  change ‖C s y i - C (mask i) (s * y) i‖ ≤ _
  apply htest.trans
  calc
    _ ≤ D * 1 ^ 3 * ‖y‖ := by gcongr
    _ = _ := by ring

/-- Correction on the permutation-equivariant diagonal algebra (t2-reset-bijective 5.1).
The formula is coordinatewise, hence independent of rank. -/
theorem diagonalCorrection {n : ℕ} (C : Product (Diag n)) {b D : ℝ}
    (hs : ∀ x y, C x y = C y x) (he : ∀ x, C 1 x = 0)
    (hb : ∀ x y, ‖C x y‖ ≤ b * ‖x‖ * ‖y‖)
    (hD : ∀ x y, ‖firstVariation C x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖)
    (hc : ∀ (π : Equiv.Perm (Fin n)) x y, C (x ∘ π) (y ∘ π) = (C x y) ∘ π) :
    ∃ U : Diag n →ₗ[ℝ] Diag n, U 1 = 0 ∧ (∀ x, ‖U x‖ ≤ 2 * b * ‖x‖) ∧
      (∀ (π : Equiv.Perm (Fin n)) x, U (x ∘ π) = (U x) ∘ π) ∧
      ∀ x y, ‖C x y - coboundary U x y‖ ≤ 4 * D * ‖x‖ * ‖y‖ := by
  let U : Diag n →ₗ[ℝ] Diag n := LinearMap.pi fun i ↦ (LinearMap.proj i).comp (C (mask i))
  have hu (x : Diag n) (i : Fin n) : U x i = C (mask i) x i := rfl
  have hr (x : Diag n) : C x 1 = 0 := (hs x 1).trans (he x)
  refine ⟨U, ?_, ?_, ?_, ?_⟩
  · ext i
    simp [hu, hr]
  · intro x
    cases isEmpty_or_nonempty (Fin n) with
    | inl h => simp [Subsingleton.elim x 0]
    | inr h =>
      have h1 : ‖(1 : Diag n)‖ = 1 := norm_one
      have hb₀ := (norm_nonneg _).trans (hb 1 1)
      simp only [h1, mul_one] at hb₀
      apply (pi_norm_le_iff_of_nonneg (by positivity)).2
      intro i
      rw [hu]
      calc
        _ ≤ ‖C (mask i) x‖ := norm_le_pi_norm _ _
        _ ≤ b * ‖mask i‖ * ‖x‖ := hb _ _
        _ ≤ b * 1 * ‖x‖ := by gcongr; exact mask_norm i
        _ ≤ _ := by nlinarith [mul_nonneg hb₀ (norm_nonneg x)]
  · intro π x
    ext i
    have hmask : mask i = mask (π i) ∘ π := by
      funext j
      simp [mask]
    change C (mask i) (x ∘ π) i = C (mask (π i)) x (π i)
    rw [hmask, hc]
    rfl
  · intro x y
    cases isEmpty_or_nonempty (Fin n) with
    | inl h => simp [norm_of_subsingleton]
    | inr h =>
      have h₀ := (norm_nonneg _).trans (hD 1 1)
      simp only [norm_one, one_pow, mul_one] at h₀
      apply (pi_norm_le_iff_of_nonneg (by positivity)).2
      intro i
      let center (v : Diag n) := v - v i • (1 : Diag n)
      have hi (v : Diag n) : center v i = 0 := by simp [center]
      have hnorm (v : Diag n) : ‖center v‖ ≤ 2 * ‖v‖ := by
        apply (norm_sub_le ..).trans
        rw [norm_smul, norm_one, mul_one, two_mul]
        exact add_le_add le_rfl (norm_le_pi_norm v i)
      have hxy : center x * center y =
          x * y - x i • y - y i • x + (x i * y i) • (1 : Diag n) := by
        ext j
        simp [center]
        ring
      have eqn : (C x y - coboundary U x y) i =
          C (center x) (center y) i - C (mask i) (center x * center y) i := by
        rw [hxy]
        simp [center, coboundary, hu, he, hr]
        ring
      rw [eqn]
      calc
        _ ≤ ‖center x‖ * (D * ‖center y‖) := centeredBound C h₀ hD i _ _ (hi x) (hi y)
        _ ≤ (2 * ‖x‖) * (D * (2 * ‖y‖)) := by gcongr <;> exact hnorm _
        _ = _ := by ring

end AlmostIdempotent.N2
