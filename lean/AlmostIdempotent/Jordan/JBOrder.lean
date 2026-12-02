/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.JBOrder.Cone
public import AlmostIdempotent.Jordan.Models.JordanNorm
public import AlmostIdempotent.OrderUnit.Defs

/-!
# The order-unit structure of a unital JB algebra

## Implementation notes

The partial order is installed only by a local choice. The interval formula includes a
nonnegative radius, so it also covers the zero algebra (HOS 3.3.10).
-/

@[expose] public section

noncomputable section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [UnitalJBAlgebra A]

/-- Named square order, HOS 3.3.7. Its comparison unfolds to the original product. -/
abbrev jbOrder (A : Type*) [UnitalJBAlgebra A] : PartialOrder A where
  le x y := IsSquare (y - x)
  le_refl x := ⟨0, by simp⟩
  le_trans x y z hxy hyz := by
    simpa [sub_add_sub_cancel'] using isSquare_add hxy hyz
  le_antisymm x y hxy hyx := by
    exact (sub_eq_zero.mp (squares_salient hxy (by simpa using hyx))).symm

/-- The order bounds at an arbitrary real radius are pointwise coordinate bounds. -/
private theorem square_bounds_iff (x : A) (t : ℝ) :
    IsSquare (t • 1 - x) ∧ IsSquare (t • 1 + x) ↔
      ∀ s : jordanSpectrum x, |(s : ℝ)| ≤ t := by
  have he : t • 1 - x = jbCalc x (t • 1 - spectralCoord x) := by simp
  have he' : t • 1 + x = jbCalc x (t • 1 + spectralCoord x) := by simp
  rw [isSquare_iff_spectrum_nonneg, isSquare_iff_spectrum_nonneg, he, he',
    jordanSpectrum_jbCalc, jordanSpectrum_jbCalc]
  constructor
  · intro ⟨hl, hr⟩ s
    have h₁ := hl _ ⟨s, rfl⟩
    have h₂ := hr _ ⟨s, rfl⟩
    change 0 ≤ t * 1 - (s : ℝ) at h₁
    change 0 ≤ t * 1 + (s : ℝ) at h₂
    exact abs_le.mpr ⟨by linarith, by linarith⟩
  · intro h
    constructor <;> rintro _ ⟨s, rfl⟩
    · change 0 ≤ t * 1 - (s : ℝ)
      linarith [(abs_le.mp (h s)).2]
    · change 0 ≤ t * 1 + (s : ℝ)
      linarith [(abs_le.mp (h s)).1]

/-- The given norm is detected by the closed order interval, HOS 3.3.10. -/
theorem norm_le_iff_square_bounds (x : A) {t : ℝ} (ht : 0 ≤ t) :
    ‖x‖ ≤ t ↔ IsSquare (t • 1 - x) ∧ IsSquare (t • 1 + x) := by
  rw [square_bounds_iff, ← norm_spectralCoord, ContinuousMap.norm_le _ ht]
  rfl

/-- The given norm agrees with the prescribed infimum over nonnegative bounds, HOS 3.3.10. -/
theorem norm_eq_jordanNorm (x : A) : ‖x‖ = jordanNorm x := by
  have h : {t : ℝ | 0 ≤ t ∧ IsSquare (t • 1 - x) ∧ IsSquare (t • 1 + x)} =
      Set.Ici ‖x‖ := by
    ext t
    exact ⟨fun ⟨ht, hb⟩ => (norm_le_iff_square_bounds x ht).2 hb, fun ht =>
      ⟨(norm_nonneg x).trans ht, (norm_le_iff_square_bounds _ ((norm_nonneg x).trans ht)).1 ht⟩⟩
  change _ = sInf {t : ℝ | 0 ≤ t ∧ IsSquare (t • 1 - x) ∧ IsSquare (t • 1 + x)}
  rw [h, csInf_Ici]

/-- The unit makes the named order an Archimedean order-unit space, HOS 3.3.10. -/
theorem jbOrderUnit :
    letI := jbOrder A
    IsOrderUnitNormed (1 : A) := by
  let := jbOrder A
  constructor
  · intro x y h z
    change IsSquare ((z + y) - (z + x))
    change IsSquare (y - x) at h
    simpa using h
  · intro t x ht hx
    change IsSquare (t • x - 0)
    change IsSquare (x - 0) at hx
    simpa using isSquare_smul_nonneg (by simpa using hx : IsSquare x) ht
  · change IsClosed {x : A | IsSquare (x - 0)}
    simpa using (isClosed_squares (A := A))
  · intro x
    obtain ⟨hl, hr⟩ := (norm_le_iff_square_bounds x (norm_nonneg x)).1 le_rfl
    refine ⟨‖x‖, ?_, hl⟩
    change IsSquare (x - -(‖x‖ • 1))
    simpa [add_comm] using hr
  · intro x h
    have hc : Continuous (fun t : ℝ => t • (1 : A) - x) := by fun_prop
    have hl := (hc.continuousAt (x := 0)).continuousWithinAt (s := Set.Ioi (0 : ℝ))
    have hz := (isClosed_squares (A := A)).mem_of_tendsto hl
      (eventually_nhdsWithin_of_forall (fun t ht => h t ht))
    change IsSquare (0 - x)
    simpa using hz
  · intro x
    change ‖x‖ = sInf {t : ℝ | IsSquare (x - -(t • 1)) ∧ IsSquare (t • 1 - x)}
    have hb (t : ℝ) : IsSquare (x - -(t • 1)) ∧ IsSquare (t • 1 - x) ↔
        ∀ s : jordanSpectrum x, |(s : ℝ)| ≤ t := by
      rw [sub_neg_eq_add, add_comm x, and_comm, square_bounds_iff]
    simp_rw [hb]
    cases isEmpty_or_nonempty (jordanSpectrum x) with
    | inl he =>
      have hz : spectralCoord x = 0 := ContinuousMap.ext fun s => isEmptyElim s
      rw [← norm_spectralCoord, hz, norm_zero]
      simp
    | inr he =>
      rw [← norm_spectralCoord]
      have hset : {t : ℝ | ∀ s : jordanSpectrum x, |(s : ℝ)| ≤ t} =
          Set.Ici ‖spectralCoord x‖ := Set.ext fun _ =>
        (ContinuousMap.norm_le_of_nonempty (spectralCoord x)).symm
      rw [hset, csInf_Ici]

/-- The unit of a nonzero JB algebra has norm one, HOS 3.1.4. -/
theorem norm_jb_one [Nontrivial A] : ‖(1 : A)‖ = 1 := by
  have h := IsJBNorm.norm_sq (1 : A)
  rw [one_mul] at h
  have hn : ‖(1 : A)‖ ≠ 0 := norm_ne_zero_iff.mpr (by
    intro hz
    obtain ⟨x, hx⟩ := exists_ne (0 : A)
    exact hx (by simpa [hz] using (one_mul x).symm))
  apply mul_left_cancel₀ hn
  simpa [pow_two] using h.symm

/-- Abstract JB algebras are formally real by salience and the square norm, HOS 3.3.7. -/
theorem jb_formallyReal : IsFormallyReal A := by
  apply IsFormallyReal.of_eq_zero_of_eq_zero_of_mul_self_add
  intro s a hs he
  have hsq : IsSquare s := by
    clear he
    induction hs with
    | zero => exact ⟨0, by simp⟩
    | sq_add x _ ih => exact isSquare_add ⟨x, rfl⟩ ih
  have ha := squares_salient (⟨a, rfl⟩ : IsSquare (a * a)) (by
    rwa [eq_neg_of_add_eq_zero_right he] at hsq)
  apply norm_eq_zero.mp
  have h := IsJBNorm.norm_sq a
  rw [ha, norm_zero] at h
  nlinarith

end AlmostIdempotent.RealJordanAlgebra
