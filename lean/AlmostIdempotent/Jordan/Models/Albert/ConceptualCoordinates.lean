/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.LinearAlgebra.Matrix.Notation
public import Mathlib.LinearAlgebra.Dimension.Constructions
public import AlmostIdempotent.Jordan.Models.Classical
public import AlmostIdempotent.Jordan.Models.OctonionNorm

/-!
# The exceptional Jordan algebra

## Implementation notes

Hermitian coordinates use the three cyclically oriented edges.
-/

@[expose] public section

namespace AlmostIdempotent.Albert

/-- Reconstruct a Hermitian matrix from its diagonal and oriented edges 01, 12, 20. -/
noncomputable def ofCoordinates (d : Fin 3 → ℝ) (e : Fin 3 → Octonion) : Albert :=
  ⟨!![d 0 • 1, e 0, star (e 2);
      star (e 0), d 1 • 1, e 1;
      e 2, star (e 1), d 2 • 1], by
    apply Matrix.IsHermitian.ext
    intro i j
    fin_cases i <;> fin_cases j <;> simp⟩

/-- The diagonal of an octonion Hermitian matrix is real. -/
private theorem diag_real (x : Albert) (i : Fin 3) :
    (x.val i i).fst.re • (1 : Octonion) = x.val i i := by
  have h := x.isHermitian.apply i i
  have h₁ := congrArg Octonion.fst h
  have h₂ := congrArg Octonion.snd h
  change star (x.val i i).fst = (x.val i i).fst at h₁
  change -(x.val i i).snd = (x.val i i).snd at h₂
  apply Octonion.ext
  · rw [Octonion.smul_fst, Octonion.one_fst, ← Quaternion.coe_mul_eq_smul, mul_one]
    exact (Quaternion.star_eq_self.mp h₁).symm
  · simp only [Octonion.smul_snd, Octonion.one_snd, smul_zero]
    ext <;> simp_all [Quaternion.ext_iff] <;> linarith

/-- Diagonal and oriented edge coordinates as a real linear equivalence. -/
noncomputable def coordinates : Albert ≃ₗ[ℝ] (Fin 3 → ℝ) × (Fin 3 → Octonion) where
  toFun x := (fun i ↦ (x.val i i).fst.re, ![x.val 0 1, x.val 1 2, x.val 2 0])
  invFun v := ofCoordinates v.1 v.2
  left_inv x := by
    apply HermMat.ext
    apply Matrix.ext
    intro i j
    fin_cases i <;> fin_cases j <;>
      first | rfl | exact diag_real x _ | exact x.isHermitian.apply _ _
  right_inv v := by
    apply Prod.ext
    · funext i
      fin_cases i <;> simp [ofCoordinates]
    · funext i
      fin_cases i <;> rfl
  map_add' x y := by
    apply Prod.ext
    · rfl
    · funext i
      fin_cases i <;> rfl
  map_smul' t x := by
    apply Prod.ext
    · rfl
    · funext i
      fin_cases i <;> rfl

end AlmostIdempotent.Albert
