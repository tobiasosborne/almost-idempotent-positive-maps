/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.RectangularLift.Coordinates
public import AlmostIdempotent.Factorization.Sandwich
public import AlmostIdempotent.Inputs.QuaternionSpectrum
public import Mathlib.Analysis.Matrix.Spectrum
public import Mathlib.Analysis.Quaternion

/-!
# Directed three-cycle lift of rectangular matrices

## Implementation notes
Reindex the coordinates as three copies of the input and a surplus assigned to the third part.
The strip reads from the next copy in the cycle. Its column estimate uses the disjointness of
the copies, and the lift estimate uses the order-unit norm of the hermitian symmetrization.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

open scoped Quaternion

/-- Operator norm upper bound on a rectangular map over ℂ or ℍ, `t3-linear-general` ⟨1⟩6. -/
def ColumnBound {F : Type*} [Ring F] [Norm F] {m r : ℕ}
    (C : Matrix (Fin r) (Fin m) F) (t : ℝ) :=
  ∀ x : Fin m → F, (∑ i, ‖(C.mulVec x) i‖ ^ 2) ≤ t ^ 2 * ∑ j, ‖x j‖ ^ 2

/-- A common anchor V, directed selector b, and linear hermitian lift A(C), ⟨1⟩6.
The identity ZV=C includes the imaginary diagonal components. -/
structure RectLift (F : Type*) [Ring F] [StarRing F] [Norm F] [Algebra ℝ F] [StarModule ℝ F]
    (m r : ℕ) where
  /-- Isometric column anchor in the selected coordinates. -/
  V : Matrix (Fin r) (Fin m) F
  /-- Orthogonality of the anchor columns. -/
  isometry : V.conjTranspose * V = 1
  /-- Selector with three spectral values. -/
  b : HermMat F r
  /-- The selector is a contraction. -/
  b_bound : ‖b‖ ≤ 1
  /-- Real-linear hermitian lift of each rectangular input. -/
  lift : Matrix (Fin r) (Fin m) F →ₗ[ℝ] HermMat F r
  /-- The directed cycle agrees with the input on the anchor. -/
  recovers : ∀ C, cycleZ b.val (lift C).val * V = C
  /-- Operator norm control of the hermitian lift. -/
  bound : ∀ C t, 0 ≤ t → ColumnBound C t → ‖lift C‖ ≤ 2 * Real.sqrt 3 * t
  /-- Sharper bound on the selected directed part. -/
  selected_bound : ∀ C t, 0 ≤ t → ColumnBound C t →
    ColumnBound (cycleZ b.val (lift C).val) (Real.sqrt 3 * t)

open Matrix RectangularLift

section Coordinates

variable {F : Type*} [NormedDivisionRing F] [StarRing F] [CStarRing F]
  [NormedAlgebra ℝ F] [StarModule ℝ F] {m r : ℕ}

omit [CStarRing F] in
/-- Symmetrization of the directed strip as a real-linear map. -/
private noncomputable def linearLift (e : Chart m r) :
    Matrix (Fin r) (Fin m) F →ₗ[ℝ] HermMat F r where
  toFun C := ⟨strip e C + (strip e C)ᴴ, by
    rw [Matrix.IsHermitian, conjTranspose_add, conjTranspose_conjTranspose, add_comm]⟩
  map_add' C C' := by
    have hadd : strip e (C + C') = strip e C + strip e C' := by
      ext i j
      cases he : e j with
      | inl p =>
        by_cases h : p.1 = part e i + 1 <;> simp [strip, he, h, smul_add]
      | inr _ => simp [strip, he]
    apply HermMat.ext
    change strip e (C + C') + (strip e (C + C'))ᴴ =
      (strip e C + (strip e C)ᴴ) + (strip e C' + (strip e C')ᴴ)
    rw [hadd, conjTranspose_add, add_add_add_comm]
  map_smul' t C := by
    have hsmul : strip e (t • C) = t • strip e C := by
      ext i j
      cases he : e j with
      | inl p =>
        by_cases h : p.1 = part e i + 1 <;> simp [strip, he, h, smul_comm (Real.sqrt 3) t]
      | inr _ => simp [strip, he]
    apply HermMat.ext
    change strip e (t • C) + (strip e (t • C))ᴴ = t • (strip e C + (strip e C)ᴴ)
    rw [hsmul, conjTranspose_smul, star_trivial, smul_add]

/-! The selector is pulled back from a real diagonal. Its three interpolating polynomials
act entrywise as the masks of the directed cycle. -/

/-- Construct the lift over any coefficient algebra with the requisite unitary diagonalization. -/
private theorem rectLift (hr : 3 * m ≤ r)
    (hs : ∀ a : F, star a * a = algebraMap ℝ F (‖a‖ ^ 2))
    (hdiag : ∀ x : HermMat F r, ∃ (Q : Matrix (Fin r) (Fin r) F) (l : Fin r → ℝ),
      Q * Qᴴ = 1 ∧ Qᴴ * Q = 1 ∧ Qᴴ * x.val * Q = diagonal (fun i ↦ algebraMap ℝ F (l i))) :
    Nonempty (RectLift F m r) := by
  classical
  let e : Chart m r := Fintype.equivOfCardEq (by simp; omega)
  let d : Fin 3 → ℝ := ![-1, 0, 1]
  let μ : Fin r → ℝ := fun i ↦ d (part e i)
  let D : (Fin r → ℝ) →ₐ[ℝ] Matrix (Fin r) (Fin r) F :=
    (Matrix.diagonalAlgHom ℝ).comp (AlgHom.pi fun i ↦
      (Algebra.ofId ℝ F).comp (Pi.evalAlgHom ℝ (fun _ : Fin r ↦ ℝ) i))
  let b : HermMat F r := ⟨D μ, by
    change (diagonal (fun i ↦ algebraMap ℝ F (μ i))).IsHermitian
    exact Matrix.isHermitian_diagonal_iff.mpr fun i ↦ IsSelfAdjoint.algebraMap F (.all (μ i))⟩
  have hb : ‖b‖ ≤ 1 := by
    refine norm_le_of_diagonalization b 1 (by simp) (by simp) μ (by simp [b]; rfl)
      zero_le_one fun i ↦ ?_
    change |d (part e i)| ≤ 1
    generalize part e i = j
    fin_cases j <;> norm_num [d]
  let P (j : Fin 3) : Fin r → ℝ := fun i ↦ if part e i = j then 1 else 0
  have hp : (2⁻¹ : ℝ) • (b.val * (b.val - 1)) = D (P 0) := by
    change (2⁻¹ : ℝ) • (D μ * (D μ - 1)) = D (P 0)
    rw [← map_one D, ← map_sub, ← map_mul, ← map_smul]
    congr 1
    funext i
    simp only [Pi.smul_apply, Pi.mul_apply, Pi.sub_apply, Pi.one_apply, μ, P, smul_eq_mul]
    generalize part e i = j
    fin_cases j <;> norm_num [d]
  have hq : 1 - b.val * b.val = D (P 1) := by
    change 1 - D μ * D μ = D (P 1)
    rw [← map_one D, ← map_mul, ← map_sub]
    congr 1
    funext i
    simp only [Pi.mul_apply, Pi.sub_apply, Pi.one_apply, μ, P]
    generalize part e i = j
    fin_cases j <;> norm_num [d]
  have hrr : (2⁻¹ : ℝ) • (b.val * (b.val + 1)) = D (P 2) := by
    change (2⁻¹ : ℝ) • (D μ * (D μ + 1)) = D (P 2)
    rw [← map_one D, ← map_add, ← map_mul, ← map_smul]
    congr 1
    funext i
    simp only [Pi.smul_apply, Pi.mul_apply, Pi.add_apply, Pi.one_apply, μ, P, smul_eq_mul]
    generalize part e i = j
    fin_cases j <;> norm_num [d]
  have hmask (X : Matrix (Fin r) (Fin r) F) (i j : Fin r) :
      cycleZ b.val X i j = if part e j = part e i + 1 then X i j else 0 := by
    have hsum : cycleZ b.val X =
        D (P 0) * X * D (P 1) + D (P 1) * X * D (P 2) + D (P 2) * X * D (P 0) := by
      simp only [cycleZ, hp, hq, hrr]
    rw [hsum]
    have hD (k : Fin 3) : D (P k) = diagonal (fun i ↦ algebraMap ℝ F (P k i)) := rfl
    simp only [hD, Matrix.add_apply, Matrix.mul_diagonal, Matrix.diagonal_mul, P,
      apply_ite (algebraMap ℝ F), map_one, map_zero]
    generalize part e i = v
    generalize part e j = w
    fin_cases v <;> fin_cases w <;> norm_num
  let lift : Matrix (Fin r) (Fin m) F →ₗ[ℝ] HermMat F r := linearLift e
  have hzero (C : Matrix (Fin r) (Fin m) F) (i j : Fin r)
      (hij : part e j ≠ part e i + 1) : strip e C i j = 0 := by
    cases he : e j with
    | inl p =>
      have h : p.1 ≠ part e i + 1 := by simpa [part, he] using hij
      simp [strip, he, h]
    | inr _ => simp [strip, he]
  have hselect (C : Matrix (Fin r) (Fin m) F) : cycleZ b.val (lift C).val = strip e C := by
    ext i j
    rw [hmask]
    split_ifs with hij
    · have hji : part e i ≠ part e j + 1 := by
        rw [hij]
        generalize part e i = j
        fin_cases j <;> decide
      change strip e C i j + star (strip e C j i) = strip e C i j
      rw [hzero C j i hji, star_zero, add_zero]
    · exact (hzero C i j hij).symm
  refine ⟨⟨anchor e, anchor_isometry e, b, hb, lift, ?_, ?_, ?_⟩⟩
  · intro C
    rw [hselect, strip_anchor]
  · intro C t ht hC
    rw [mul_assoc]
    exact symmetrized_norm_le hs hdiag (strip e C) (by positivity) (strip_bound e C hC)
  · intro C t _ hC
    rw [hselect]
    exact strip_bound e C hC

end Coordinates

set_option linter.unusedVariables.analyzeTactics true in
/-- Complex coordinate isometries on three disjoint pieces, ⟨1⟩6. -/
theorem complexRectLift {m r : ℕ} (hm : 1 ≤ m) (hr : 3 * m ≤ r) : Nonempty (RectLift ℂ m r) := by
  clear hm
  apply rectLift hr
  · intro a
    exact (Complex.conj_mul' a).trans (map_pow (algebraMap ℝ ℂ) ‖a‖ 2).symm
  · intro x
    let Q := x.isHermitian.eigenvectorUnitary
    refine ⟨Q, x.isHermitian.eigenvalues, Unitary.coe_mul_star_self Q,
      Unitary.coe_star_mul_self Q, ?_⟩
    simpa only [Q, Unitary.conjStarAlgAut_star_apply, Matrix.star_eq_conjTranspose,
      Function.comp_def] using
      x.isHermitian.conjStarAlgAut_star_eigenvectorUnitary

set_option linter.unusedVariables.analyzeTactics true in
/-- Quaternionic right-module coordinate isometries on three pieces, ⟨1⟩6. -/
theorem quaternionRectLift {m r : ℕ} (hm : 1 ≤ m) (hr : 3 * m ≤ r) :
    Nonempty (RectLift ℍ[ℝ] m r) := by
  clear hm
  apply rectLift hr
  · intro a
    rw [Quaternion.star_mul_self, Quaternion.normSq_eq_norm_mul_self, pow_two]; rfl
  · intro x
    obtain ⟨Q, l, ⟨hQ, hQ'⟩, h⟩ := Inputs.quat_hermitian_diagonalize x.val x.isHermitian
    exact ⟨Q, l, hQ, hQ', h⟩

end AlmostIdempotent.Factorization
