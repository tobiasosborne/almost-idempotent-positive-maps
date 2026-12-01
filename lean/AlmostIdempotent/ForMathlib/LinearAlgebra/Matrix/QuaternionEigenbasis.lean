/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.LinearAlgebra.Matrix.QuaternionComplex
public import AlmostIdempotent.ForMathlib.Quaternion
public import Mathlib.LinearAlgebra.Matrix.ConjTranspose

/-!
# Orthonormal quaternionic eigenbases

## Implementation notes

The rows of the conjugate transpose of a partial eigenbasis impose one quaternionic equation
per column. When each column is also an eigenvector of the adjoint, the common kernel is
invariant. Selecting and normalizing an eigenvector there extends the partial basis by one.
-/

@[expose] public section

open scoped Quaternion Matrix
open Quaternion

namespace Matrix

variable {n : Type*} [Fintype n]

/-- Every nonzero quaternionic column can be rescaled to a unit column by a real scalar. -/
theorem exists_smul_quaternion_dotProduct_eq_one (v : n → ℍ[ℝ]) (hv : v ≠ 0) :
    ∃ r : ℝ, star (r • v) ⬝ᵥ (r • v) = 1 := by
  classical
  let s := ∑ i, Quaternion.normSq (v i)
  have hs : 0 < s := by
    obtain ⟨i, hi⟩ := Function.ne_iff.mp hv
    exact Finset.sum_pos' (fun _ _ ↦ Quaternion.normSq_nonneg) ⟨i, Finset.mem_univ _,
      lt_of_le_of_ne Quaternion.normSq_nonneg (Ne.symm (Quaternion.normSq_ne_zero.mpr hi))⟩
  have hd : star v ⬝ᵥ v = (s : ℍ[ℝ]) := by
    simp only [dotProduct, Pi.star_apply, Quaternion.star_mul_self]
    exact (map_sum (algebraMap ℝ ℍ[ℝ]) _ _).symm
  refine ⟨(Real.sqrt s)⁻¹, ?_⟩
  rw [StarModule.star_smul, star_trivial, smul_dotProduct, dotProduct_smul, hd,
    Quaternion.smul_coe, Quaternion.smul_coe]
  have h : (Real.sqrt s)⁻¹ * ((Real.sqrt s)⁻¹ * s) = 1 := by
    field_simp [ne_of_gt (Real.sqrt_pos.mpr hs)]
    nlinarith [Real.sq_sqrt hs.le]
  rw [h, Quaternion.coe_one]

/-- Adjoint eigenvectors give invariant quaternionic orthogonality constraints. -/
private theorem dotProduct_mulVec_eq_zero_of_adjoint_eigenvector
    (A : Matrix n n ℍ[ℝ]) (u v : n → ℍ[ℝ]) (c : ℍ[ℝ])
    (hu : Aᴴ *ᵥ u = fun j ↦ u j * c) (hv : star u ⬝ᵥ v = 0) :
    star u ⬝ᵥ (A *ᵥ v) = 0 := by
  have hs : star u ᵥ* A = star (fun j ↦ u j * c) := by
    simpa only [star_mulVec, conjTranspose_conjTranspose] using congrArg star hu
  rw [dotProduct_mulVec, hs]
  change ∑ j, star (u j * c) * v j = 0
  simp only [star_mul, mul_assoc, ← Finset.mul_sum]
  change star c * (star u ⬝ᵥ v) = 0
  rw [hv, mul_zero]

variable (A : Matrix n n ℍ[ℝ])

/-- Construct an orthonormal family of any requested size, with eigenvalues in the complex
slice, when each right eigenvector in that slice is also a right eigenvector of the adjoint. -/
private theorem exists_quaternion_eigenfamily
    (hadj : ∀ (z : ℂ) (v : n → ℍ[ℝ]), v ≠ 0 →
      A *ᵥ v = (fun j ↦ v j * complexSlice z) → ∃ c : ℍ[ℝ], Aᴴ *ᵥ v = fun j ↦ v j * c)
    (k : ℕ) (hk : k ≤ Fintype.card n) :
    ∃ (u : Fin k → n → ℍ[ℝ]) (l : Fin k → ℂ),
      (∀ i j, star (u i) ⬝ᵥ u j = if i = j then 1 else 0) ∧
      ∀ i, A *ᵥ u i = fun j ↦ u i j * complexSlice (l i) := by
  classical
  induction k with
  | zero => exact ⟨Fin.elim0, Fin.elim0, fun i ↦ i.elim0, fun i ↦ i.elim0⟩
  | succ k ih =>
    obtain ⟨u, l, hu, hl⟩ := ih (by omega)
    let B : Matrix (Fin k) n ℍ[ℝ] := of fun i ↦ star (u i)
    have hB (v : n → ℍ[ℝ]) (hv : B *ᵥ v = 0) : B *ᵥ (A *ᵥ v) = 0 := by
      funext i
      have hne : u i ≠ 0 := by
        intro h
        simpa [h] using hu i i
      obtain ⟨c, hc⟩ := hadj (l i) (u i) hne (hl i)
      exact dotProduct_mulVec_eq_zero_of_adjoint_eigenvector A _ _ c hc (congrFun hv i)
    obtain ⟨z, v, hv, horth, heig⟩ := exists_quaternion_eigenvector_in_ker A B
      (by rw [Fintype.card_fin]; omega) hB
    obtain ⟨r, hr⟩ := exists_smul_quaternion_dotProduct_eq_one v hv
    have hcross (i : Fin k) : star (u i) ⬝ᵥ (r • v) = 0 := by
      have h : star (u i) ⬝ᵥ v = 0 := congrFun horth i
      rw [dotProduct_smul, h, smul_zero]
    refine ⟨Fin.cons (r • v) u, Fin.cons z l, ?_, ?_⟩
    · intro i j
      refine Fin.cases ?_ (fun a ↦ ?_) i <;> refine Fin.cases ?_ (fun b ↦ ?_) j
      · simpa using hr
      · simp only [Fin.cons_zero, Fin.cons_succ, ite_eq_right (Fin.succ_ne_zero b).symm]
        rw [star_dotProduct, hcross, star_zero]
      · simpa using hcross a
      · simpa using hu a b
    · intro i
      refine Fin.cases ?_ (fun j ↦ ?_) i
      · simp only [Fin.cons_zero, mulVec_smul, heig, Pi.smul_apply, smul_mul_assoc]
        rfl
      · simpa using hl j

/-- Unitary diagonalization over the complex slice from preservation of right eigenlines
by the adjoint. -/
theorem exists_quaternion_unitary_diagonalization {d : ℕ} (T : Matrix (Fin d) (Fin d) ℍ[ℝ])
    (hadj : ∀ (z : ℂ) (v : Fin d → ℍ[ℝ]), v ≠ 0 →
      T *ᵥ v = (fun j ↦ v j * complexSlice z) → ∃ c : ℍ[ℝ], Tᴴ *ᵥ v = fun j ↦ v j * c) :
    ∃ (Q : Matrix (Fin d) (Fin d) ℍ[ℝ]) (l : Fin d → ℂ),
      Q * Qᴴ = 1 ∧ Qᴴ * Q = 1 ∧ Qᴴ * T * Q = diagonal (complexSlice ∘ l) := by
  obtain ⟨u, l, hu, hl⟩ := exists_quaternion_eigenfamily T hadj d (by simp)
  let Q : Matrix (Fin d) (Fin d) ℍ[ℝ] := of fun i j ↦ u j i
  have hQ : Qᴴ * Q = 1 := by
    ext i j : 1
    exact (hu i j).trans Matrix.one_apply.symm
  have hT : T * Q = Q * diagonal (complexSlice ∘ l) := by
    ext i j : 1
    rw [mul_diagonal]
    exact congrFun (hl j) i
  exact ⟨Q, l, mul_eq_one_comm.mp hQ, hQ, by rw [Matrix.mul_assoc, hT, ← Matrix.mul_assoc,
    hQ, one_mul]⟩

end Matrix
