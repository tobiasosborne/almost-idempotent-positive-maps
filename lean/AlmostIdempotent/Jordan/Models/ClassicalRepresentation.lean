/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.MatrixRepresentation
public import AlmostIdempotent.Jordan.Models.Classical
public import Mathlib.Data.Matrix.Composition
public import Mathlib.LinearAlgebra.Matrix.Notation

/-!
# Complex representations of classical Hermitian matrix factors

## Implementation notes

The quaternion representation sends the first imaginary unit to diag(i,−i) and the second
to the real skew matrix with upper right entry one. Flattening the resulting two-by-two
blocks is an algebra equivalence.
-/

@[expose] public section

noncomputable section

open scoped Quaternion
open Matrix

namespace AlmostIdempotent.MatrixRepresentation

/-- Restrict an injective associative matrix representation to Hermitian inputs. -/
def ofMatrixMap {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
    {n : ℕ} {ι : Type} [Fintype ι] [DecidableEq ι]
    (f : Matrix (Fin n) (Fin n) K →ₐ[ℝ] Matrix ι ι ℂ) (hf : Function.Injective f)
    (hh : ∀ x : HermMat K n, (f x.val).IsHermitian) : MatrixRepresentation (HermMat K n) where
  Index := ι
  toLinearMap := { toFun := fun x => f x.val
                   map_add' := fun x y => f.map_add x.val y.val
                   map_smul' := fun t x => map_smul f t x.val }
  injective := fun _ _ h => HermMat.ext (hf h)
  hermitian := hh
  map_one := f.map_one
  map_mul := fun x y => by
    change f (x * y).val = _
    simp [symmProduct, HermMat.mul_val]

/-- Entrywise complexification of real symmetric matrices. -/
def realFactor (n : ℕ) : MatrixRepresentation (HermMat ℝ n) :=
  ofMatrixMap (Algebra.ofId ℝ ℂ).mapMatrix
    (fun _ _ h => Matrix.ext fun i j => Complex.ofReal_injective (congrFun (congrFun h i) j))
    (fun x => by
      apply Matrix.IsHermitian.ext
      intro i j
      change star ((x.val j i : ℝ) : ℂ) = _
      simpa using congrArg Complex.ofReal (x.isHermitian.apply i j))

/-- The defining representation of complex Hermitian matrices. -/
def complexFactor (n : ℕ) : MatrixRepresentation (HermMat ℂ n) :=
  ofMatrixMap (AlgHom.id ℝ _) Function.injective_id (fun x => x.isHermitian)

/-- Quaternion scalars in complex two-by-two matrices. -/
def quaternionMatrix : ℍ[ℝ] →ₐ[ℝ] Matrix (Fin 2) (Fin 2) ℂ where
  toFun q := !![⟨q.re, q.imI⟩, ⟨q.imJ, q.imK⟩; ⟨-q.imJ, q.imK⟩, ⟨q.re, -q.imI⟩]
  map_one' := by
    ext i j : 2
    fin_cases i <;> fin_cases j <;> apply Complex.ext <;> simp
  map_zero' := by ext i j : 2; fin_cases i <;> fin_cases j <;> apply Complex.ext <;> simp
  map_mul' := by
    intro x y
    ext i j : 2
    fin_cases i <;> fin_cases j <;> apply Complex.ext <;>
      simp [Matrix.mul_apply, Fin.sum_univ_two, Complex.mul_re, Complex.mul_im] <;> ring
  map_add' := by
    intro x y
    ext i j : 2
    fin_cases i <;> fin_cases j <;> apply Complex.ext <;> simp <;> ring
  commutes' := by
    intro r
    ext i j : 2
    fin_cases i <;> fin_cases j <;> apply Complex.ext <;>
      simp [Matrix.algebraMap_matrix_apply]

private theorem quaternionMatrix_star (q : ℍ[ℝ]) :
    quaternionMatrix (star q) = (quaternionMatrix q).conjTranspose := by
  ext i j : 2
  fin_cases i <;> fin_cases j <;> apply Complex.ext <;> simp [quaternionMatrix]

/-- Flattened complex representation of quaternionic Hermitian matrices. -/
def quaternionFactor (n : ℕ) : MatrixRepresentation (HermMat ℍ[ℝ] n) :=
  ofMatrixMap ((compAlgEquiv (Fin n) (Fin 2) ℂ ℝ).toAlgHom.comp quaternionMatrix.mapMatrix)
    (fun a b h => by
      have h' : quaternionMatrix.mapMatrix a = quaternionMatrix.mapMatrix b :=
        (compAlgEquiv (Fin n) (Fin 2) ℂ ℝ).injective h
      exact Matrix.ext fun i j => quaternionMatrix.injective (congrFun (congrFun h' i) j))
    (fun x => by
      apply Matrix.IsHermitian.ext
      intro ⟨i, a⟩ ⟨j, b⟩
      change star (quaternionMatrix (x.val j i) b a) = quaternionMatrix (x.val i j) a b
      rw [← x.isHermitian.apply i j, quaternionMatrix_star]
      rfl)

end AlmostIdempotent.MatrixRepresentation
