/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.HermMat
public import Mathlib.Analysis.CStarAlgebra.Basic
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.Module
public import Mathlib.Tactic.Positivity

/-!
# Norm estimates for hermitian lifts

## Implementation notes
Construct square roots of the two order-unit endpoints by diagonalization.
The norm of the symmetrized matrix is then estimated on its eigenvectors.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.RectangularLift

open Matrix

variable {F : Type*} [NormedDivisionRing F] [StarRing F] [CStarRing F]
  [NormedAlgebra ℝ F] [StarModule ℝ F] {r : ℕ}

omit [CStarRing F] in
/-- A unitary diagonalization with bounded real spectrum bounds the order-unit norm. -/
theorem norm_le_of_diagonalization (B : HermMat F r) (Q : Matrix (Fin r) (Fin r) F)
    (hQ : Q * Qᴴ = 1) (hQ' : Qᴴ * Q = 1) (l : Fin r → ℝ)
    (hdiag : Qᴴ * B.val * Q = diagonal (fun i ↦ algebraMap ℝ F (l i)))
    {t : ℝ} (ht : 0 ≤ t) (hl : ∀ i, |l i| ≤ t) : ‖B‖ ≤ t := by
  change jordanNorm B ≤ t
  have root (x : HermMat F r) (e : Fin r → ℝ) (he : ∀ i, 0 ≤ e i)
      (hx : Qᴴ * x.val * Q = diagonal (fun i ↦ algebraMap ℝ F (e i))) :
      ∃ b : HermMat F r, x = b * b := by
    let M := diagonal (fun i ↦ algebraMap ℝ F (Real.sqrt (e i)))
    have hM : M.IsHermitian := Matrix.isHermitian_diagonal_iff.mpr fun i ↦
      IsSelfAdjoint.algebraMap F (.all (Real.sqrt (e i)))
    let b : HermMat F r := ⟨Q * M * Qᴴ, by
      simp only [Matrix.IsHermitian, conjTranspose_mul, conjTranspose_conjTranspose, hM.eq,
        Matrix.mul_assoc]⟩
    refine ⟨b, HermMat.ext ?_⟩
    have hdiag' : M * M = diagonal (fun i ↦ algebraMap ℝ F (e i)) := by
      rw [diagonal_mul_diagonal]
      congr 1
      funext i
      rw [← map_mul, Real.mul_self_sqrt (he i)]
    have hsq : b.val * b.val = Q * (M * M) * Qᴴ := by
      change (Q * M * Qᴴ) * (Q * M * Qᴴ) = _
      calc
        _ = Q * (M * (Qᴴ * Q) * M) * Qᴴ := by simp only [Matrix.mul_assoc]
        _ = _ := by rw [hQ', mul_one]
    have hxx : x.val = Q * (Qᴴ * x.val * Q) * Qᴴ := by
      calc
        _ = (Q * Qᴴ) * x.val * (Q * Qᴴ) := by rw [hQ, one_mul, mul_one]
        _ = _ := by simp only [Matrix.mul_assoc]
    have hhalf (X : Matrix (Fin r) (Fin r) F) : (2⁻¹ : ℝ) • (X + X) = X := by module
    rw [HermMat.mul_val, hhalf, hsq, hdiag', ← hx, ← hxx]
  have hscalar : Qᴴ * (t • (1 : Matrix (Fin r) (Fin r) F)) * Q =
      diagonal (fun _ ↦ algebraMap ℝ F t) := by
    simp only [mul_smul_comm, smul_mul_assoc, mul_one, hQ', Algebra.algebraMap_eq_smul_one]
    change t • (1 : Matrix (Fin r) (Fin r) F) = diagonal (t • (1 : Fin r → F))
    rw [diagonal_smul, diagonal_one']
  unfold jordanNorm
  refine csInf_le ?_ ⟨ht, ?_, ?_⟩
  · exact ⟨0, fun _ hs ↦ hs.1⟩
  · apply root _ (fun i ↦ t - l i) (fun i ↦ sub_nonneg.mpr (abs_le.mp (hl i)).2)
    simp only [HermMat.sub_val, HermMat.smul_val, HermMat.one_val, mul_sub, sub_mul, hscalar,
      hdiag, ← diagonal_sub, map_sub]
  · apply root _ (fun i ↦ t + l i) (fun i ↦ by linarith [(abs_le.mp (hl i)).1])
    simp only [HermMat.add_val, HermMat.smul_val, HermMat.one_val, mul_add, add_mul, hscalar,
      hdiag, ← diagonal_add, map_add]

/-- The quadratic form of a matrix plus its adjoint is bounded by twice its column bound. -/
theorem symmetrized_norm_le
    (hs : ∀ a : F, star a * a = algebraMap ℝ F (‖a‖ ^ 2))
    (hdiag : ∀ x : HermMat F r, ∃ (Q : Matrix (Fin r) (Fin r) F) (l : Fin r → ℝ),
      Q * Qᴴ = 1 ∧ Qᴴ * Q = 1 ∧ Qᴴ * x.val * Q = diagonal (fun i ↦ algebraMap ℝ F (l i)))
    (L : Matrix (Fin r) (Fin r) F) {t : ℝ} (ht : 0 ≤ t) (hL : ∀ x : Fin r → F,
      (∑ i, ‖(L.mulVec x) i‖ ^ 2) ≤ t ^ 2 * ∑ j, ‖x j‖ ^ 2) :
    ‖(⟨L + Lᴴ, by simp [Matrix.IsHermitian, add_comm]⟩ : HermMat F r)‖ ≤ 2 * t := by
  let B : HermMat F r := ⟨L + Lᴴ, by simp [Matrix.IsHermitian, add_comm]⟩
  obtain ⟨Q, l, hQ, hQ', hB⟩ := hdiag B
  apply norm_le_of_diagonalization B Q hQ hQ' l hB (by positivity)
  intro i
  let x := Q.col i
  have hx : ∑ j : Fin r, ‖x j‖ ^ 2 = 1 := by
    apply (FaithfulSMul.algebraMap_injective ℝ F)
    have he := congrArg (fun M : Matrix (Fin r) (Fin r) F ↦ M i i) hQ'
    simpa [Matrix.mul_apply, x, Matrix.col_apply, hs, map_sum] using he
  have hp : ‖star x ⬝ᵥ L.mulVec x‖ ≤ t := by
    have htriangle : ‖star x ⬝ᵥ L.mulVec x‖ ≤ ∑ j : Fin r, ‖x j‖ * ‖L.mulVec x j‖ := by
      simpa only [dotProduct, Pi.star_apply, norm_mul, norm_star] using
        norm_sum_le Finset.univ (fun j : Fin r ↦ star (x j) * L.mulVec x j)
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
      (fun j : Fin r ↦ ‖x j‖) (fun j ↦ ‖L.mulVec x j‖)
    rw [hx, one_mul] at hcs
    have hbx := hL x
    rw [hx, mul_one] at hbx
    refine le_of_pow_le_pow_left₀ (by decide : (2 : ℕ) ≠ 0) ht ?_
    exact (pow_le_pow_left₀ (norm_nonneg _) htriangle 2).trans (hcs.trans hbx)
  have hstar : star (star x ⬝ᵥ L.mulVec x) = star x ⬝ᵥ Lᴴ.mulVec x := by
    rw [← star_dotProduct, star_mulVec, dotProduct_mulVec]
  have hl : algebraMap ℝ F (l i) = star x ⬝ᵥ B.val.mulVec x := by
    have he := congrArg (fun M : Matrix (Fin r) (Fin r) F ↦ M i i) hB
    rw [Matrix.mul_assoc] at he
    simpa only [Matrix.mul_apply, diagonal_apply_eq, dotProduct, Matrix.mulVec,
      conjTranspose_apply, Pi.star_apply, x, Matrix.col_apply] using he.symm
  have he : |l i| = ‖(star x ⬝ᵥ L.mulVec x) + star (star x ⬝ᵥ L.mulVec x)‖ := by
    rw [← Real.norm_eq_abs, ← norm_algebraMap' F, hl]
    congr 1
    change star x ⬝ᵥ (L + Lᴴ).mulVec x = _
    rw [add_mulVec, dotProduct_add, hstar]
  rw [he]
  refine (norm_add_le _ _).trans ?_
  rw [norm_star, two_mul]
  exact add_le_add hp hp

end AlmostIdempotent.Factorization.RectangularLift
