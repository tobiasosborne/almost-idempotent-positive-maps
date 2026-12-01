/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
public import Mathlib.LinearAlgebra.Matrix.ConjTranspose

/-!
# Sign actions on matrices between graded coordinate spaces

## Implementation notes

Rows and columns can have different index types. Conjugation by the two diagonal sign
matrices applies equally to endomorphisms, frames and their adjoints.
-/

@[expose] public section

namespace Matrix

variable {R : Type*} [Ring R] {ι κ μ : Type*} [Fintype ι] [Fintype κ] [Fintype μ]
  [DecidableEq ι] [DecidableEq κ] [DecidableEq μ]

/-- Diagonal matrix acting by minus one on the odd coordinates. -/
def gradeInvolution (R : Type*) [Ring R] (a : ι → Bool) : Matrix ι ι R :=
  diagonal fun i => if a i then -1 else 1

/-- The sign action is an involution. -/
@[simp] theorem gradeInvolution_mul_self (a : ι → Bool) :
    gradeInvolution R a * gradeInvolution R a = 1 := by
  rw [gradeInvolution, diagonal_mul_diagonal, ← diagonal_one]
  congr 1
  funext i
  cases a i <;> simp

omit [Fintype ι] in
/-- The sign action is self-adjoint. -/
@[simp] theorem gradeInvolution_conjTranspose [StarRing R] (a : ι → Bool) :
    (gradeInvolution R a).conjTranspose = gradeInvolution R a := by
  rw [gradeInvolution, diagonal_conjTranspose]
  congr 1
  funext i
  cases h : a i <;> simp [h]

/-- Apply the sign involution in the row and column spaces. -/
def gradeTwist (a : ι → Bool) (b : κ → Bool) (M : Matrix ι κ R) : Matrix ι κ R :=
  gradeInvolution R a * M * gradeInvolution R b

/-- An entry changes sign exactly when the two characters differ. -/
theorem gradeTwist_apply (a : ι → Bool) (b : κ → Bool) (M : Matrix ι κ R) (i : ι) (j : κ) :
    gradeTwist a b M i j = if a i = b j then M i j else -M i j := by
  simp only [gradeTwist, gradeInvolution, mul_diagonal, diagonal_mul]
  cases a i <;> cases b j <;> simp

/-- The intermediate sign action cancels in a matrix product. -/
theorem gradeTwist_mul (a : ι → Bool) (b : κ → Bool) (c : μ → Bool)
    (M : Matrix ι κ R) (N : Matrix κ μ R) :
    gradeTwist a c (M * N) = gradeTwist a b M * gradeTwist b c N := by
  simp only [gradeTwist, Matrix.mul_assoc]
  rw [← Matrix.mul_assoc (gradeInvolution R b), gradeInvolution_mul_self, Matrix.one_mul]

/-- The identity intertwines a grading with itself. -/
@[simp] theorem gradeTwist_one (a : ι → Bool) : gradeTwist a a (1 : Matrix ι ι R) = 1 := by
  simp [gradeTwist]

/-- Taking the adjoint exchanges the row and column gradings. -/
theorem gradeTwist_conjTranspose [StarRing R] (a : ι → Bool) (b : κ → Bool) (M : Matrix ι κ R) :
    gradeTwist b a M.conjTranspose = (gradeTwist a b M).conjTranspose := by
  simp [gradeTwist, Matrix.mul_assoc]

/-- Twisting both sides by the same grading preserves the determinant. -/
theorem det_gradeTwist {A : Type*} [CommRing A] (a : ι → Bool) (M : Matrix ι ι A) :
    (gradeTwist a a M).det = M.det := by
  have h := congrArg det (gradeInvolution_mul_self (R := A) a)
  rw [det_mul, det_one] at h
  simp only [gradeTwist, det_mul]
  rw [mul_right_comm, h, one_mul]

end Matrix
