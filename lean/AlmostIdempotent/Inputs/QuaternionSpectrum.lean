/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.LinearAlgebra.Matrix.QuaternionEigenbasis
public import Mathlib.Algebra.Star.Unitary
public import Mathlib.Analysis.SpecialFunctions.Complex.Arg
public import Mathlib.LinearAlgebra.Matrix.Hermitian
public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic

/-!
# Spectral theorems for quaternionic matrices

Hermitian quaternionic matrices are unitarily diagonalizable with real eigenvalues, and
quaternionic unitary matrices are unitarily diagonalizable with eigenvalues `cos θ + i sin θ`
in the fixed complex slice `ℂ = ℝ + ℝ i ⊂ ℍ` (Loring, arXiv:1107.0500, Cor. 2.6 via Thm 2.4;
local copy refs/loring-1107.0500/; Wiegmann 1955, refs/wiegmann-1955/). Mathlib's matrix
spectral theorem assumes an `RCLike` field and does not cover `ℍ[ℝ]`.

## Implementation notes

The eigenbasis construction uses complex coordinates on each invariant orthogonal complement.
Hermitian symmetry forces each diagonal entry to be real. Unitarity gives modulus one,
so the principal argument supplies the phase.
-/

@[expose] public section

open scoped Quaternion Matrix
open Matrix

namespace AlmostIdempotent.Inputs

/-- A quaternionic matrix is unitary. -/
def IsQuatUnitary {n : ℕ} (U : Matrix (Fin n) (Fin n) ℍ[ℝ]) : Prop :=
  U * U.conjTranspose = 1 ∧ U.conjTranspose * U = 1

/-- **Hermitian quaternionic matrices are unitarily diagonalizable with real eigenvalues.** -/
theorem quat_hermitian_diagonalize {n : ℕ} (x : Matrix (Fin n) (Fin n) ℍ[ℝ])
    (hx : x.IsHermitian) :
    ∃ (Q : Matrix (Fin n) (Fin n) ℍ[ℝ]) (l : Fin n → ℝ), IsQuatUnitary Q ∧
      Q.conjTranspose * x * Q = Matrix.diagonal (fun j ↦ (l j : ℍ[ℝ])) := by
  obtain ⟨Q, l, hQ, hQ', h⟩ := exists_quaternion_unitary_diagonalization x
    (fun z v _ hv ↦ ⟨Quaternion.complexSlice z, by rw [hx.eq, hv]⟩)
  refine ⟨Q, fun j ↦ (l j).re, ⟨hQ, hQ'⟩, h.trans ?_⟩
  have hd : (diagonal (Quaternion.complexSlice ∘ l)).IsHermitian := by
    rw [← h]
    exact isHermitian_conjTranspose_mul_mul Q hx
  congr 1
  funext j
  exact Quaternion.star_eq_self.mp (isHermitian_diagonal_iff.mp hd j)

/-- **Quaternionic unitary matrices are unitarily diagonalizable** with eigenvalues
`cos θⱼ + i sin θⱼ`, `θⱼ ∈ [-π, π]`. -/
theorem quat_unitary_diagonalize {n : ℕ} (U : Matrix (Fin n) (Fin n) ℍ[ℝ])
    (hU : IsQuatUnitary U) :
    ∃ (Q : Matrix (Fin n) (Fin n) ℍ[ℝ]) (θ : Fin n → ℝ), IsQuatUnitary Q ∧
      (∀ j, |θ j| ≤ Real.pi) ∧
      Q.conjTranspose * U * Q =
        Matrix.diagonal (fun j ↦ (⟨Real.cos (θ j), Real.sin (θ j), 0, 0⟩ : ℍ[ℝ])) := by
  obtain ⟨Q, l, hQ, hQ', hd⟩ := exists_quaternion_unitary_diagonalization U (by
    intro z v hv he
    let c := Quaternion.complexSlice z
    have hc : v = fun j ↦ (Uᴴ *ᵥ v) j * c := by
      calc
        v = Uᴴ *ᵥ (U *ᵥ v) := by rw [mulVec_mulVec, hU.2, one_mulVec]
        _ = _ := by rw [he, mulVec_mul_right]
    have hn : c ≠ 0 := by
      intro h
      exact hv (funext fun j ↦ by simpa [h] using congrFun hc j)
    refine ⟨c⁻¹, funext fun j ↦ ?_⟩
    exact (eq_mul_inv_iff_mul_eq₀ hn).mpr (congrFun hc j).symm)
  refine ⟨Q, fun j ↦ (l j).arg, ⟨hQ, hQ'⟩, fun j ↦ Complex.abs_arg_le_pi _, hd.trans ?_⟩
  have hQu : Q ∈ unitary _ := ⟨hQ', hQ⟩
  have hUu : U ∈ unitary _ := ⟨hU.2, hU.1⟩
  have hDu : diagonal (Quaternion.complexSlice ∘ l) ∈ unitary _ := hd ▸
    (unitary _).mul_mem ((unitary _).mul_mem (Unitary.star_mem hQu) hUu) hQu
  have hD := Unitary.star_mul_self_of_mem hDu
  congr 1
  funext j
  have h1 : star (Quaternion.complexSlice (l j)) * Quaternion.complexSlice (l j) = 1 := by
    simpa [star_eq_conjTranspose, diagonal_mul_diagonal] using congrFun (congrFun hD j) j
  rw [Quaternion.star_mul_self] at h1
  have hs : Complex.normSq (l j) = 1 := by
    simpa [Quaternion.normSq_def', Quaternion.complexSlice, Complex.normSq_apply, sq] using
      congrArg QuaternionAlgebra.re h1
  have hn : ‖l j‖ = 1 := by
    rw [Complex.normSq_eq_norm_sq] at hs
    nlinarith [norm_nonneg (l j)]
  refine Quaternion.ext _ _ ?_ ?_ rfl rfl
  · simpa [hn, Quaternion.complexSlice] using (Complex.norm_mul_cos_arg (l j)).symm
  · simpa [hn, Quaternion.complexSlice] using (Complex.norm_mul_sin_arg (l j)).symm

end AlmostIdempotent.Inputs
