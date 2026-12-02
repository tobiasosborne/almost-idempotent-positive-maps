/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.JBOrder
public import AlmostIdempotent.Jordan.FiniteOrderNorm
public import Mathlib.Analysis.Convex.Combination

/-!
# Sign and atom tests for finite-dimensional unital JB-algebras

## Implementation notes

The sign expansion allows an empty spectral frame. A unit-norm element forces some
coefficient to attain absolute value one, including when several coefficients tie.
-/

@[expose] public section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [UnitalJBAlgebra A] [FiniteDimensional ℝ A]

/-- Every contraction belongs to the convex hull of contractive symmetries. -/
theorem mem_convexHull_symmetries (x : A) (hx : ‖x‖ ≤ 1) :
    x ∈ convexHull ℝ {z : A | z * z = 1 ∧ ‖z‖ ≤ 1} := by
  let := jb_formallyReal (A := A)
  obtain ⟨n, F, c, rfl⟩ := exists_spectral_frame x
  rw [norm_eq_jordanNorm] at hx
  obtain ⟨w, hw, hsum, hsq, hmoment⟩ := diagonal_sign_convex F c hx
  refine mem_convexHull_of_exists_fintype w _ hw hsum (fun s ↦ ⟨hsq s, ?_⟩) hmoment
  rw [norm_eq_jordanNorm, jordanNorm_diagonal]
  apply (pi_norm_le_iff_of_nonneg zero_le_one).2
  intro i
  cases s i <;> norm_num

/-- Some primitive idempotent is an eigenvector with eigenvalue one or minus one. -/
theorem exists_norming_idempotent (x : A) (hx : ‖x‖ = 1) :
    ∃ p : A, ‖p‖ = 1 ∧ p * p = p ∧ (x * p = p ∨ x * p = -p) := by
  let := jb_formallyReal (A := A)
  obtain ⟨n, F, c, rfl⟩ := exists_spectral_frame x
  rw [norm_eq_jordanNorm, jordanNorm_diagonal] at hx
  change ‖c‖ = 1 at hx
  have hex : ∃ i, ‖c i‖ = 1 := by
    by_contra! h
    have H := (pi_norm_lt_iff zero_lt_one).2 (fun i ↦
      lt_of_le_of_ne ((norm_le_pi_norm c i).trans hx.le) (h i))
    exact H.ne hx
  obtain ⟨i, hi⟩ := hex
  have hnorm := IsJBNorm.norm_sq (F.point i)
  rw [(F.idem i).eq] at hnorm
  have hpos := norm_pos_iff.mpr (F.minimal i).2.1
  refine ⟨F.point i, by nlinarith, (F.idem i).eq, ?_⟩
  rw [mul_comm, point_mul_diagonal]
  rcases (abs_choice (c i)) with h | h
  · left
    rw [← h, ← Real.norm_eq_abs, hi, one_smul]
  · right
    have he : c i = -1 := by
      rw [Real.norm_eq_abs, h] at hi
      linarith
    simp [he]

end AlmostIdempotent.RealJordanAlgebra
