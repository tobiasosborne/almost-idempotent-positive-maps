/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.InnerProductSpace.JointEigenspace
public import Mathlib.Analysis.Matrix.Spectrum
public import Mathlib.LinearAlgebra.Complex.Module

/-!
# Unitary diagonalization of a complex normal matrix

## Implementation notes

The self-adjoint real and imaginary parts commute. Mathlib's internal direct sum of
their joint eigenspaces supplies an orthonormal basis for the original normal matrix.
-/

@[expose] public section

open scoped ComplexStarModule Matrix
open Module

namespace Matrix

/-- A complex normal matrix is unitarily diagonalizable in an orthonormal eigenbasis. -/
theorem exists_unitary_diagonalization_of_isStarNormal {n : ℕ}
    (A : Matrix (Fin n) (Fin n) ℂ) [IsStarNormal A] :
    ∃ (Q : unitary (Matrix (Fin n) (Fin n) ℂ)) (d : Fin n → ℂ),
      Q.val.conjTranspose * A * Q.val = diagonal d := by
  classical
  let R : Matrix (Fin n) (Fin n) ℂ := ℜ A
  let S : Matrix (Fin n) (Fin n) ℂ := ℑ A
  have hr : R.toEuclideanLin.IsSymmetric := isSymmetric_toEuclideanLin_iff.mpr (ℜ A).2.isHermitian
  have hs : S.toEuclideanLin.IsSymmetric := isSymmetric_toEuclideanLin_iff.mpr (ℑ A).2.isHermitian
  have hc : Commute R.toEuclideanLin S.toEuclideanLin :=
    (Commute.realPart_imaginaryPart A).map (Matrix.toLpLinAlgEquiv 2)
  let idx := (End.Eigenvalues S.toEuclideanLin) × (End.Eigenvalues R.toEuclideanLin)
  let v := fun j : idx ↦
    End.eigenspace R.toEuclideanLin j.2.val ⊓ End.eigenspace S.toEuclideanLin j.1.val
  have ho : OrthogonalFamily ℂ (fun j : idx ↦ v j) (fun j ↦ (v j).subtypeₗᵢ) :=
    (hr.orthogonalFamily_eigenspace_inf_eigenspace hs).comp
      (f := fun j : idx ↦ (j.1.val, j.2.val)) (fun _ _ h ↦
        Prod.ext (Subtype.ext (congrArg Prod.fst h)) (Subtype.ext (congrArg Prod.snd h)))
  have h : DirectSum.IsInternal v := by
    apply ho.isInternal_iff.mpr
    rw [Submodule.orthogonal_eq_bot_iff]
    apply top_unique
    rw [← hr.iSup_iSup_eigenspace_inf_eigenspace_eq_top_of_commute hs hc]
    refine iSup_le fun α ↦ iSup_le fun β ↦ ?_
    by_cases hα : End.eigenspace R.toEuclideanLin α = ⊥
    · simp [hα]
    by_cases hβ : End.eigenspace S.toEuclideanLin β = ⊥
    · simp [hβ]
    exact le_iSup v (⟨β, hβ⟩, ⟨α, hα⟩)
  have hd : finrank ℂ (EuclideanSpace ℂ (Fin n)) = n := by simp
  let b := h.subordinateOrthonormalBasis hd ho
  let k := fun i ↦ h.subordinateOrthonormalBasisIndex hd i ho
  let d := fun i ↦ (k i).2.val + Complex.I * (k i).1.val
  let Q : unitary (Matrix (Fin n) (Fin n) ℂ) :=
    ⟨(EuclideanSpace.basisFun (Fin n) ℂ).toBasis.toMatrix b.toBasis,
      (EuclideanSpace.basisFun (Fin n) ℂ).toMatrix_orthonormalBasis_mem_unitary b⟩
  have hev (i : Fin n) : A.toEuclideanLin (b i) = d i • b i := by
    have hh := h.subordinateOrthonormalBasis_subordinate hd i ho
    have hr' : R.toEuclideanLin (b i) = (k i).2.val • b i := End.mem_eigenspace_iff.mp hh.1
    have hs' : S.toEuclideanLin (b i) = (k i).1.val • b i := End.mem_eigenspace_iff.mp hh.2
    rw [← realPart_add_I_smul_imaginaryPart A]
    change (toLpLin 2 2 (R + Complex.I • S)) (b i) = _
    rw [map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply, hr', hs', smul_smul,
      ← add_smul]
  have hAQ : A * Q.val = Q.val * diagonal d := by
    apply Matrix.ext
    intro i j
    rw [mul_diagonal]
    change (A *ᵥ ⇑(b j)) i = b j i * d j
    rw [mul_comm (b j i)]
    exact congrArg (fun z : EuclideanSpace ℂ (Fin n) ↦ z i) (hev j)
  exact ⟨Q, d, by rw [Matrix.mul_assoc, hAQ, ← Matrix.mul_assoc,
    show Q.val.conjTranspose * Q.val = 1 from Unitary.coe_star_mul_self Q, one_mul]⟩

end Matrix
