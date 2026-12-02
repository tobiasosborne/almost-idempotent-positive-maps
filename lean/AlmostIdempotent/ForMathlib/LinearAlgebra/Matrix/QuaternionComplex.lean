/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Algebra.Quaternion
public import Mathlib.Analysis.Complex.Polynomial.Basic
public import Mathlib.LinearAlgebra.Eigenspace.Triangularizable
public import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
public import Mathlib.LinearAlgebra.Matrix.ToLin
public import Mathlib.LinearAlgebra.Matrix.Notation
public import Mathlib.Tactic.FinCases
public import Mathlib.Tactic.Ring

/-!
# Complex coordinates for quaternionic matrices

## Implementation notes

Write a quaternion as `z + j w`. Right multiplication by a complex scalar acts on both
coordinates by that scalar. A rectangular quaternionic matrix therefore acts complex-linearly,
also on the kernel of any system of quaternionic linear constraints that it preserves.
-/

@[expose] public section

noncomputable section

open scoped Quaternion Matrix
open Matrix

namespace Quaternion

-- TODO: agrees with Mathlib's `Quaternion.ofComplex` (Mathlib.Analysis.Quaternion); switch to it.
/-- Inclusion of the distinguished complex slice into Hamilton's quaternions. -/
def complexSlice (z : ℂ) : ℍ[ℝ] := ⟨z.re, z.im, 0, 0⟩

/-- Coordinates of a quaternionic column in the right complex basis `1, j`. -/
def complexCoords {n : Type*} : (n → ℍ[ℝ]) ≃+ (n × Fin 2 → ℂ) where
  toFun v p := ![(⟨(v p.1).re, (v p.1).imI⟩ : ℂ), ⟨(v p.1).imJ, -(v p.1).imK⟩] p.2
  invFun v i := ⟨(v (i, 0)).re, (v (i, 0)).im, (v (i, 1)).re, -(v (i, 1)).im⟩
  left_inv v := by funext i; simp
  right_inv v := by
    funext ⟨i, a⟩
    fin_cases a <;> apply Complex.ext <;> simp
  map_add' v w := by
    funext ⟨i, a⟩
    fin_cases a <;> apply Complex.ext <;> simp [add_comm]

/-- Right complex multiplication in complex coordinates. -/
theorem complexCoords_mul_complexSlice {n : Type*} (v : n → ℍ[ℝ]) (z : ℂ) :
    complexCoords (fun i ↦ v i * complexSlice z) = z • complexCoords v := by
  funext ⟨i, a⟩
  fin_cases a <;> apply Complex.ext <;>
    simp [complexCoords, complexSlice, Complex.mul_re, Complex.mul_im] <;> ring

end Quaternion

namespace Matrix

variable {m n : Type*} [Fintype n]

/-- Matrix multiplication commutes with right multiplication of columns by a scalar. -/
theorem mulVec_mul_right {R : Type*} [Semiring R] (A : Matrix m n R) (v : n → R) (c : R) :
    A *ᵥ (fun i ↦ v i * c) = fun i ↦ (A *ᵥ v) i * c := by
  funext i
  simp [mulVec, dotProduct, Finset.sum_mul, mul_assoc]

/-- The complex linear realization of a rectangular quaternionic matrix. -/
def quaternionComplexMap (A : Matrix m n ℍ[ℝ]) : (n × Fin 2 → ℂ) →ₗ[ℂ] (m × Fin 2 → ℂ) where
  toFun v := Quaternion.complexCoords (A *ᵥ Quaternion.complexCoords.symm v)
  map_add' v w := by simp [mulVec_add]
  map_smul' z v := by
    obtain ⟨v, rfl⟩ := Quaternion.complexCoords.surjective v
    simp [← Quaternion.complexCoords_mul_complexSlice, mulVec_mul_right]

/-- A quaternionic operator admits a right eigenvector in every invariant kernel cut out
by fewer quaternionic equations than unknowns. The eigenvalue is in the complex slice. -/
theorem exists_quaternion_eigenvector_in_ker [Fintype m] (A : Matrix n n ℍ[ℝ])
    (B : Matrix m n ℍ[ℝ]) (hdim : Fintype.card m < Fintype.card n)
    (hinv : ∀ v, B *ᵥ v = 0 → B *ᵥ (A *ᵥ v) = 0) :
    ∃ (z : ℂ) (v : n → ℍ[ℝ]), v ≠ 0 ∧ B *ᵥ v = 0 ∧
      A *ᵥ v = fun i ↦ v i * Quaternion.complexSlice z := by
  classical
  let K := B.quaternionComplexMap.ker
  have hK : K ≠ ⊥ := LinearMap.ker_ne_bot_of_finrank_lt (by
    simpa [Module.finrank_pi] using Nat.mul_lt_mul_of_pos_right hdim (by decide : 0 < 2))
  let : Nontrivial K := K.nontrivial_iff_ne_bot.mpr hK
  have hmem (v : n × Fin 2 → ℂ) : v ∈ K ↔ B *ᵥ Quaternion.complexCoords.symm v = 0 := by
    change Quaternion.complexCoords _ = 0 ↔ _
    exact map_eq_zero_iff _ Quaternion.complexCoords.injective
  let T := A.quaternionComplexMap.restrict (p := K) (q := K) (fun v hv ↦
    (hmem _).mpr (by simpa [quaternionComplexMap] using hinv _ ((hmem v).mp hv)))
  obtain ⟨z, hz⟩ := Module.End.exists_eigenvalue T
  obtain ⟨v, hv, hne⟩ := hz.exists_hasEigenvector
  refine ⟨z, Quaternion.complexCoords.symm v.val, ?_, (hmem _).mp v.property, ?_⟩
  · intro h
    apply hne
    apply Subtype.ext
    simpa using congrArg Quaternion.complexCoords h
  · apply Quaternion.complexCoords.injective
    rw [Quaternion.complexCoords_mul_complexSlice, AddEquiv.apply_symm_apply]
    exact congrArg Subtype.val (Module.End.mem_eigenspace_iff.mp hv)

end Matrix
