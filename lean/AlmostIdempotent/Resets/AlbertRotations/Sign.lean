/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.AlbertRotations.Plane
import Mathlib.Tactic.Module

/-!
# The full turn in the first principal pair

## Implementation notes

On each of the two remaining edges the generator has half of the speed of the
principal rotation. A full turn in the principal plane negates those two edges.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open NormedSpace

/-- The full turn of the first principal pair fixes the frame and the first edge, and negates
the other two edges (t2-albert-reset-structural 3.4). The generator `E` is the commutator of
the multipliers of `albertAtom 0 - albertAtom 1` and `albertEdge 0 1 1`. -/
theorem albertFullTurn (E : Albert →L[ℝ] Albert)
    (hE : ∀ x, E x = (albertAtom 0 - albertAtom 1) * (albertEdge 0 1 1 * x) -
      albertEdge 0 1 1 * ((albertAtom 0 - albertAtom 1) * x)) :
    (∀ i, exp ((2 * Real.pi) • E) (albertAtom i) = albertAtom i) ∧
      (∀ c, exp ((2 * Real.pi) • E) (albertEdge 0 1 c) = albertEdge 0 1 c) ∧
      (∀ c, exp ((2 * Real.pi) • E) (albertEdge 1 2 c) = -albertEdge 1 2 c) ∧
      ∀ c, exp ((2 * Real.pi) • E) (albertEdge 0 2 c) = -albertEdge 0 2 c := by
  have pm (k i j : Fin 3) (c : Octonion) : albertAtom k * albertEdge i j c =
      (((Pi.single k 1 : Diag 3) i + (Pi.single k 1 : Diag 3) j) / 2) • albertEdge i j c :=
    albertDiag_mul_edge _ _ _ _
  have h₀₁ (c : Octonion) : (albertAtom 0 - albertAtom 1) * albertEdge 0 1 c = 0 := by
    rw [sub_mul, pm, pm, ← sub_smul]
    norm_num
  have h₀₂ (c : Octonion) : (albertAtom 0 - albertAtom 1) * albertEdge 0 2 c =
      (2⁻¹ : ℝ) • albertEdge 0 2 c := by
    rw [sub_mul, pm, pm, ← sub_smul]
    norm_num
  have h₁₂ (c : Octonion) : (albertAtom 0 - albertAtom 1) * albertEdge 1 2 c =
      (-2⁻¹ : ℝ) • albertEdge 1 2 c := by
    rw [sub_mul, pm, pm, ← sub_smul]
    norm_num
  have s₀₁ (c : Octonion) : (albertAtom 0 + albertAtom 1) * albertEdge 0 1 c =
      albertEdge 0 1 c := by
    rw [add_mul, pm, pm, ← add_smul]
    norm_num
  have hs : (albertAtom 0 - albertAtom 1) * (albertAtom 0 + albertAtom 1) =
      albertAtom 0 - albertAtom 1 := by
    simp only [sub_mul, mul_add, albertAtom_mul]
    simp [sub_eq_add_neg]
  have hh : (albertAtom 0 - albertAtom 1) * (albertAtom 0 - albertAtom 1) =
      albertAtom 0 + albertAtom 1 := by
    simp only [sub_mul, mul_sub, albertAtom_mul]
    simp
  have h₂ : (albertAtom 0 - albertAtom 1) * albertAtom 2 = 0 := by
    simp only [sub_mul, albertAtom_mul]
    simp
  have w₂ : albertEdge 0 1 1 * albertAtom 2 = 0 := by
    rw [mul_comm, pm]
    norm_num
  have w₀₁ (c : Octonion) : albertEdge 0 1 1 * albertEdge 0 1 c =
      octPair 1 c • (albertAtom 0 + albertAtom 1) :=
    albertEdge_mul_same 0 1 (by decide) 1 c
  have w₁₂ (c : Octonion) : albertEdge 0 1 1 * albertEdge 1 2 c =
      (2⁻¹ : ℝ) • albertEdge 0 2 c := by
    simpa using albertEdge_pair 0 1 2 (by decide) (by decide) (by decide) 1 c
  have w₀₂ (c : Octonion) : albertEdge 0 1 1 * albertEdge 0 2 c =
      (2⁻¹ : ℝ) • albertEdge 1 2 c := by
    have swap : albertEdge 0 1 1 = albertEdge 1 0 1 := by
      apply HermMat.ext; simp [albertEdge, add_comm]
    rw [swap, albertEdge_pair 1 0 2 (by decide) (by decide) (by decide), one_mul]
  have E₀₁ (c : Octonion) :
      E (albertEdge 0 1 c) = octPair 1 c • (albertAtom 0 - albertAtom 1) := by
    rw [hE, w₀₁, h₀₁, mul_zero, sub_zero, mul_smul_comm, hs]
  have Ew : E (albertEdge 0 1 1) = albertAtom 0 - albertAtom 1 := by
    rw [E₀₁]
    simp [octPair]
  have Eh : E (albertAtom 0 - albertAtom 1) = -albertEdge 0 1 1 := by
    rw [hE, mul_comm (albertEdge 0 1 1) (albertAtom 0 - albertAtom 1), h₀₁, mul_zero, hh,
      mul_comm (albertEdge 0 1 1), s₀₁, zero_sub]
  have Es : E (albertAtom 0 + albertAtom 1) = 0 := by
    rw [hE, mul_comm (albertEdge 0 1 1) (albertAtom 0 + albertAtom 1), s₀₁, hs,
      mul_comm (albertEdge 0 1 1) (albertAtom 0 - albertAtom 1), sub_self]
  have E₂ : E (albertAtom 2) = 0 := by rw [hE, w₂, h₂, mul_zero, mul_zero, sub_zero]
  have E₁₂ (c : Octonion) : E (albertEdge 1 2 c) = (2⁻¹ : ℝ) • albertEdge 0 2 c := by
    rw [hE, w₁₂, mul_smul_comm, h₀₂, h₁₂, mul_smul_comm, w₁₂]
    module
  have E₀₂ (c : Octonion) : E (albertEdge 0 2 c) = (-2⁻¹ : ℝ) • albertEdge 1 2 c := by
    rw [hE, w₀₂, mul_smul_comm, h₁₂, h₀₂, mul_smul_comm, w₀₂]
    module
  have fw : exp ((2 * Real.pi) • E) (albertEdge 0 1 1) = albertEdge 0 1 1 := by
    simpa using albertFlow_plane E _ _ Ew Eh (2 * Real.pi)
  have fh : exp ((2 * Real.pi) • E) (albertAtom 0 - albertAtom 1) =
      albertAtom 0 - albertAtom 1 := by
    have Ew' : E (-albertEdge 0 1 1) = -(albertAtom 0 - albertAtom 1) := by rw [map_neg, Ew]
    simpa using albertFlow_plane E _ _ Eh Ew' (2 * Real.pi)
  have fs := albertFlow_fixed E Es (2 * Real.pi)
  have half (c : Octonion) : exp ((2 * Real.pi) • E) (albertEdge 1 2 c) = -albertEdge 1 2 c ∧
      exp ((2 * Real.pi) • E) (albertEdge 0 2 c) = -albertEdge 0 2 c := by
    have hu : ((2 : ℝ) • E) (albertEdge 1 2 c) = albertEdge 0 2 c := by
      rw [smul_apply, E₁₂, smul_smul]
      norm_num
    have hv : ((2 : ℝ) • E) (albertEdge 0 2 c) = -albertEdge 1 2 c := by
      rw [smul_apply, E₀₂, smul_smul]
      norm_num
    have hnu : ((2 : ℝ) • E) (-albertEdge 1 2 c) = -albertEdge 0 2 c := by rw [map_neg, hu]
    have turn : (2 * Real.pi) • E = Real.pi • ((2 : ℝ) • E) := by
      rw [smul_smul, mul_comm]
    rw [turn]
    constructor
    · simpa using albertFlow_plane _ _ _ hu hv Real.pi
    · simpa using albertFlow_plane _ _ _ hv hnu Real.pi
  refine ⟨fun i ↦ ?_, fun c ↦ ?_, fun c ↦ (half c).1, fun c ↦ (half c).2⟩
  · fin_cases i
    · have d : albertAtom 0 = (2⁻¹ : ℝ) • ((albertAtom 0 + albertAtom 1) +
          (albertAtom 0 - albertAtom 1)) := by module
      change exp ((2 * Real.pi) • E) (albertAtom 0) = albertAtom 0
      conv_lhs => rw [d]
      rw [map_smul, map_add, fs, fh, ← d]
    · have d : albertAtom 1 = (2⁻¹ : ℝ) • ((albertAtom 0 + albertAtom 1) -
          (albertAtom 0 - albertAtom 1)) := by module
      change exp ((2 * Real.pi) • E) (albertAtom 1) = albertAtom 1
      conv_lhs => rw [d]
      rw [map_smul, map_sub, fs, fh, ← d]
    · exact albertFlow_fixed E E₂ _
  · have hz : E (albertEdge 0 1 c - octPair 1 c • albertEdge 0 1 1) = 0 := by
      rw [map_sub, map_smul, Ew, E₀₁, sub_self]
    have zz := albertFlow_fixed E hz (2 * Real.pi)
    rw [map_sub, map_smul, fw] at zz
    exact sub_left_inj.mp zz

end AlmostIdempotent.N2
