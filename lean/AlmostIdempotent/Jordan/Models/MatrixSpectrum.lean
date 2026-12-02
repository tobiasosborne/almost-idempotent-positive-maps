/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.JBOrder
public import AlmostIdempotent.Jordan.Models.Classical
public import AlmostIdempotent.Jordan.Models.Instances
public import AlmostIdempotent.Inputs.QuaternionSpectrum
import Mathlib.Analysis.Matrix.Spectrum

/-!
# Unitary diagonalization and the Hermitian matrix norm

## Implementation notes

The square roots of the two scalar order bounds give the upper norm estimate.
Multiplication by each nonzero column projection gives the reverse estimate.
-/

@[expose] public section

noncomputable section

open Matrix
open scoped Matrix Quaternion

namespace AlmostIdempotent.HermMat

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {n : ℕ}

/-- A real diagonal written in the basis with columns given by U. -/
def conjugateDiagonal (U : Matrix (Fin n) (Fin n) K) (l : Fin n → ℝ) : HermMat K n :=
  ⟨U * diagonal (fun i ↦ algebraMap ℝ K (l i)) * Uᴴ,
    isHermitian_mul_mul_conjTranspose _ ((isHermitian_diagonal_iff).mpr fun i ↦ by
      simp [IsSelfAdjoint, Algebra.algebraMap_eq_smul_one])⟩

/-- The diagonal embedding followed by unitary conjugation as an associative algebra map. -/
private def diagonalHom (u : unitary (Matrix (Fin n) (Fin n) K)) :
    (Fin n → ℝ) →ₐ[ℝ] Matrix (Fin n) (Fin n) K :=
  ((Unitary.conjStarAlgAut ℝ _ u).toAlgEquiv.toAlgHom).comp
    ((diagonalAlgHom ℝ).comp
      (AlgHom.pi fun i ↦ (Algebra.ofId ℝ K).comp (Pi.evalAlgHom ℝ (fun _ : Fin n ↦ ℝ) i)))

/-- Products of diagonals in the same unitary basis multiply their real coefficients. -/
theorem conjugateDiagonal_mul {U : Matrix (Fin n) (Fin n) K} (hu : U * Uᴴ = 1)
    (hv : Uᴴ * U = 1) (a b : Fin n → ℝ) :
    conjugateDiagonal U a * conjugateDiagonal U b = conjugateDiagonal U (a * b) := by
  let f := diagonalHom (⟨U, hv, hu⟩ : unitary _)
  apply val_injective
  change (2⁻¹ : ℝ) • (f a * f b + f b * f a) = f (a * b)
  rw [← map_mul, ← map_mul, mul_comm b a, ← two_smul ℝ, smul_smul]
  norm_num

/-- Unitary conjugation of real diagonals is faithful, including in dimension zero. -/
theorem conjugateDiagonal_injective [Nontrivial K] {U : Matrix (Fin n) (Fin n) K}
    (hu : Uᴴ * U = 1) : Function.Injective (conjugateDiagonal U) := by
  intro a b he
  have cancel (d : Fin n → ℝ) : Uᴴ * (conjugateDiagonal U d).val * U =
      diagonal (fun i ↦ algebraMap ℝ K (d i)) := by
    change Uᴴ * (U * _ * Uᴴ) * U = _
    rw [← mul_assoc, ← mul_assoc, hu, one_mul, mul_assoc, hu, mul_one]
  have h := congrArg (fun x : HermMat K n ↦ Uᴴ * x.val * U) he
  rw [cancel, cancel] at h
  funext i
  exact (algebraMap ℝ K).injective (congrFun (diagonal_injective h) i)

/-- The order bounds of a unitarily conjugated diagonal are witnessed by diagonal roots. -/
private theorem conjugateDiagonal_bounds [StandardCase K n] {U : Matrix (Fin n) (Fin n) K}
    (hu : U * Uᴴ = 1) (hv : Uᴴ * U = 1) (l : Fin n → ℝ) :
    ‖conjugateDiagonal U l‖ ≤ ‖l‖ := by
  let t := ‖l‖
  let f := diagonalHom (⟨U, hv, hu⟩ : unitary _)
  have hadd (a b : Fin n → ℝ) : conjugateDiagonal U (a + b) =
      conjugateDiagonal U a + conjugateDiagonal U b := val_injective (f.map_add a b)
  have hsub (a b : Fin n → ℝ) : conjugateDiagonal U (a - b) =
      conjugateDiagonal U a - conjugateDiagonal U b := val_injective (map_sub f a b)
  have hconst : conjugateDiagonal U (fun _ ↦ t) = t • 1 := by
    apply val_injective
    change f (algebraMap ℝ (Fin n → ℝ) t) = t • 1
    rw [f.commutes, Algebra.algebraMap_eq_smul_one]
  have hs (a : Fin n → ℝ) (ha : ∀ i, 0 ≤ a i) : IsSquare (conjugateDiagonal U a) := by
    refine ⟨conjugateDiagonal U (fun i ↦ Real.sqrt (a i)), ?_⟩
    rw [conjugateDiagonal_mul hu hv]
    congr 1
    funext i
    exact (Real.mul_self_sqrt (ha i)).symm
  apply (RealJordanAlgebra.norm_le_iff_square_bounds _ (norm_nonneg l)).2
  rw [← hconst, ← hsub, ← hadd]
  constructor
  · exact hs _ (fun i ↦ sub_nonneg.mpr ((le_abs_self _).trans (norm_le_pi_norm l i)))
  · exact hs _ (fun i ↦ by
      have h := (abs_le.mp (show |l i| ≤ t from norm_le_pi_norm l i)).1
      change 0 ≤ t + l i
      linarith)


/-- The order-unit norm of a unitarily diagonalized matrix is its largest absolute eigenvalue. -/
theorem norm_conjugateDiagonal [Nontrivial K] [StandardCase K n]
    {U : Matrix (Fin n) (Fin n) K} (hu : U * Uᴴ = 1) (hv : Uᴴ * U = 1) (l : Fin n → ℝ) :
    ‖conjugateDiagonal U l‖ = ‖l‖ := by
  refine le_antisymm (conjugateDiagonal_bounds hu hv l) ?_
  apply (pi_norm_le_iff_of_nonneg (norm_nonneg _)).2
  intro i
  let d : Fin n → ℝ := Pi.single i 1
  let p := conjugateDiagonal U d
  have hp : p ≠ 0 := by
    intro he
    have hz : conjugateDiagonal U (0 : Fin n → ℝ) = 0 := by
      apply val_injective
      simp [conjugateDiagonal]
    have H := congrFun (conjugateDiagonal_injective hv (he.trans hz.symm)) i
    simp [d] at H
  have he : conjugateDiagonal U l * p = l i • p := by
    rw [conjugateDiagonal_mul hu hv]
    have he' : l * d = l i • d := by
      funext j
      by_cases hj : j = i <;> simp [d, hj]
    rw [he']
    exact val_injective ((diagonalHom (⟨U, hv, hu⟩ : unitary _)).toLinearMap.map_smul (l i) d)
  have h := (unitalJBLaws (𝕜 := K) (n := n)).norm_mul_le (conjugateDiagonal U l) p
  rw [he, norm_smul] at h
  exact le_of_mul_le_mul_right h (norm_pos_iff.mpr hp)

/-- Real or complex diagonalization in the fixed real scalar coordinates. -/
theorem rclike_spectral {𝕜 : Type} [RCLike 𝕜] [StandardCase 𝕜 n] (x : HermMat 𝕜 n) :
    ∃ (U : Matrix (Fin n) (Fin n) 𝕜) (l : Fin n → ℝ),
      U * Uᴴ = 1 ∧ Uᴴ * U = 1 ∧
      x.val = U * diagonal (fun i ↦ l i • (1 : 𝕜)) * Uᴴ ∧ ‖x‖ = ‖l‖ := by
  let U := x.isHermitian.eigenvectorUnitary
  have hu : (U : Matrix _ _ 𝕜) * U.valᴴ = 1 := Unitary.coe_mul_star_self U
  have hv : U.valᴴ * U.val = 1 := Unitary.coe_star_mul_self U
  have he : x = conjugateDiagonal U.val x.isHermitian.eigenvalues :=
    val_injective x.isHermitian.spectral_theorem
  refine ⟨U, _, hu, hv, ?_, (congrArg norm he).trans (norm_conjugateDiagonal hu hv _)⟩
  simpa only [conjugateDiagonal, Algebra.algebraMap_eq_smul_one] using congrArg val he

/-- Quaternionic diagonalization in the same norm and scalar coordinates. -/
theorem quaternion_spectral (x : HermMat ℍ[ℝ] n) :
    ∃ (U : Matrix (Fin n) (Fin n) ℍ[ℝ]) (l : Fin n → ℝ),
      U * Uᴴ = 1 ∧ Uᴴ * U = 1 ∧
      x.val = U * diagonal (fun i ↦ l i • (1 : ℍ[ℝ])) * Uᴴ ∧ ‖x‖ = ‖l‖ := by
  obtain ⟨U, l, ⟨hu, hv⟩, h⟩ := Inputs.quat_hermitian_diagonalize x.val x.isHermitian
  have he : x = conjugateDiagonal U l := by
    apply val_injective
    change x.val = U * diagonal _ * Uᴴ
    rw [show (fun i ↦ algebraMap ℝ ℍ[ℝ] (l i)) = (fun i ↦ (l i : ℍ[ℝ])) from rfl, ← h]
    rw [← mul_assoc, ← mul_assoc, hu, one_mul, mul_assoc, hu, mul_one]
  refine ⟨U, l, hu, hv, ?_, (congrArg norm he).trans (norm_conjugateDiagonal hu hv _)⟩
  simpa only [conjugateDiagonal, Algebra.algebraMap_eq_smul_one] using congrArg val he

end AlmostIdempotent.HermMat
