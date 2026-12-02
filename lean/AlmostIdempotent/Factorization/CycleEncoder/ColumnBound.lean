/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.RectangularLift
public import Mathlib.LinearAlgebra.Matrix.ConjTranspose

/-!
# Column norms over the classical coefficient algebras

## Implementation notes

The identity relating the scalar norm square to conjugation allows matrix multiplication
to stay in the given coefficient algebra, including the quaternionic case.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

open Matrix

variable {F : Type*} [NormedDivisionRing F] [NormedAlgebra ℝ F] [StarRing F]

omit [NormedAlgebra ℝ F] [StarRing F] in
/-- The operator norm of a single column is its Euclidean length. This formulation
retains the right multiplication by the input scalar over the quaternions. -/
theorem columnBound_single {r : ℕ} (C : Matrix (Fin r) (Fin 1) F) :
    ColumnBound C (Real.sqrt (∑ j, ‖C j 0‖ ^ 2)) := by
  intro x
  simp [Matrix.mulVec, dotProduct, norm_mul, mul_pow, ← Finset.sum_mul,
    Real.sq_sqrt (Finset.sum_nonneg fun _ _ ↦ sq_nonneg _)]

/-- Multiplication by a column isometry preserves the sum of the squared real norms. -/
theorem sum_normSq_mulVec {r m : ℕ} (C : Matrix (Fin r) (Fin m) F)
    (hC : C.conjTranspose * C = 1) (hs : ∀ a : F, star a * a = algebraMap ℝ F (‖a‖ ^ 2))
    (x : Fin m → F) : ∑ i, ‖(C.mulVec x) i‖ ^ 2 = ∑ i, ‖x i‖ ^ 2 := by
  have he {n : ℕ} (u : Fin n → F) :
      algebraMap ℝ F (∑ i, ‖u i‖ ^ 2) = dotProduct (star u) u := by
    simp [dotProduct, ← hs]
  apply (algebraMap ℝ F).injective
  rw [he, he, Matrix.star_mulVec, ← Matrix.dotProduct_mulVec, Matrix.mulVec_mulVec, hC,
    Matrix.one_mulVec]

/-- The diagonalization used to compute the Jordan norm bounds the action on every column. -/
theorem columnBound_diagonalized {r : ℕ} (U : Matrix (Fin r) (Fin r) F) (l : Fin r → ℝ)
    (hU : U.conjTranspose * U = 1) (hV : U * U.conjTranspose = 1)
    (hs : ∀ a : F, star a * a = algebraMap ℝ F (‖a‖ ^ 2)) :
    ColumnBound (U * Matrix.diagonal (fun i ↦ l i • (1 : F)) * U.conjTranspose) ‖l‖ := by
  intro x
  simp only [← Matrix.mulVec_mulVec]
  rw [sum_normSq_mulVec U hU hs]
  have hx := sum_normSq_mulVec U.conjTranspose (by simpa using hV) hs x
  rw [← hx, Finset.mul_sum]
  apply Finset.sum_le_sum
  intro i _
  rw [Matrix.mulVec_diagonal, norm_mul, norm_smul, norm_one, mul_one, mul_pow]
  exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (norm_nonneg _) (norm_le_pi_norm l i) 2)
    (sq_nonneg _)

/-- A column bound remains valid after precomposition with any isometric column embedding. -/
theorem ColumnBound.comp_isometry {r m n : ℕ} {B : Matrix (Fin r) (Fin n) F} {t : ℝ}
    (h : ColumnBound B t) (C : Matrix (Fin n) (Fin m) F) (hC : C.conjTranspose * C = 1)
    (hs : ∀ a : F, star a * a = algebraMap ℝ F (‖a‖ ^ 2)) : ColumnBound (B * C) t := by
  intro x
  rw [← Matrix.mulVec_mulVec, ← sum_normSq_mulVec C hC hs x]
  exact h _

end AlmostIdempotent.Factorization
