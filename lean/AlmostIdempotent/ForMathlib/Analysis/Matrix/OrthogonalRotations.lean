/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.Normed.Algebra.MatrixExponential
public import Mathlib.Analysis.SpecialFunctions.Exponential
public import Mathlib.Topology.Algebra.Module.FiniteDimension
public import Mathlib.LinearAlgebra.Complex.FiniteDimensional
public import Mathlib.Analysis.SpecialFunctions.Complex.Arg
public import Mathlib.LinearAlgebra.Matrix.Adjugate
public import Mathlib.RingTheory.Complex
public import Mathlib.LinearAlgebra.UnitaryGroup

/-!
# Rotation-plane logarithms for the real special orthogonal group

## Implementation notes

The indexing involution describes the real invariant planes and the fixed axes.
-/

@[expose] public section

noncomputable section

open scoped Matrix

namespace Matrix

/-- The real matrix of complex multiplication intertwines the exponential series. -/
private theorem exp_leftMulMatrix_complex (w : ℂ) :
    NormedSpace.exp (Algebra.leftMulMatrix Complex.basisOneI w) =
      Algebra.leftMulMatrix Complex.basisOneI (Complex.exp w) := by
  let f := Algebra.leftMulMatrix Complex.basisOneI
  have h := (NormedSpace.exp_series_hasSum_exp' (𝕂 := ℝ) w).map f
    f.toLinearMap.continuous_of_finiteDimensional
  rw [← Complex.exp_eq_exp_ℂ] at h
  simp only [Function.comp_def, map_smul, map_pow] at h
  exact (congrFun (NormedSpace.exp_eq_tsum (𝔸 := Matrix (Fin 2) (Fin 2) ℝ) ℝ) (f w)).trans
    h.tsum_eq

/-- A special orthogonal two-by-two matrix is the exponential of its principal
rotation angle times the standard complex structure. -/
private theorem exists_rotation_angle (U : Matrix (Fin 2) (Fin 2) ℝ)
    (hu : U * U.transpose = 1) (hd : U.det = 1) :
    ∃ a : ℝ, |a| ≤ Real.pi ∧ U = NormedSpace.exp !![0, -a; a, 0] := by
  have ht := mul_eq_one_comm.mp hu
  have ha : U.transpose = U.adjugate := by
    calc U.transpose = U.transpose * (U * U.adjugate) := by rw [mul_adjugate, hd, one_smul, mul_one]
         _ = U.adjugate := by rw [← Matrix.mul_assoc, ht, one_mul]
  rw [adjugate_fin_two] at ha
  have hdiag : U 0 0 = U 1 1 := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℝ ↦ M 0 0) ha
  have hoff : U 0 1 = -U 1 0 := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℝ ↦ M 1 0) ha
  let z : ℂ := ⟨U 0 0, U 1 0⟩
  have he : U = Algebra.leftMulMatrix Complex.basisOneI z := by
    rw [Algebra.leftMulMatrix_complex]
    ext i j
    fin_cases i <;> fin_cases j <;> simp [z, hoff, hdiag]
  have hnorm : ‖z‖ = 1 := by
    have hh := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℝ ↦ M 0 0) ht
    simp only [Matrix.mul_apply, Fin.sum_univ_two, Matrix.transpose_apply,
      Matrix.one_apply_eq] at hh
    have : ‖z‖ ^ 2 = 1 := by simpa only [Complex.sq_norm, Complex.normSq_apply, z] using hh
    nlinarith [norm_nonneg z]
  have hex : Complex.exp ((z.arg : ℂ) * Complex.I) = z := by
    simpa [hnorm] using Complex.norm_mul_exp_arg_mul_I z
  refine ⟨z.arg, Complex.abs_arg_le_pi _, ?_⟩
  calc U = Algebra.leftMulMatrix Complex.basisOneI z := he
       _ = NormedSpace.exp (Algebra.leftMulMatrix Complex.basisOneI ((z.arg : ℂ) * Complex.I)) := by
         rw [exp_leftMulMatrix_complex, hex]
       _ = _ := by simp [Algebra.leftMulMatrix_complex]

/-- The diagonal cosine term and the sine term on the paired coordinate describe
simultaneous plane rotations; a fixed coordinate has angle zero. -/
def rotationPlanes {n : ℕ} (p : Fin n → Fin n) (t : Fin n → ℝ) : Matrix (Fin n) (Fin n) ℝ :=
  of fun i j ↦ Real.cos (t i) * (1 : Matrix (Fin n) (Fin n) ℝ) i j +
    Real.sin (t i) * (1 : Matrix (Fin n) (Fin n) ℝ) (p i) j

/-- Exponentiate a weighted matching by identifying each pair of rows with one
complex row. The same calculation includes the fixed axes. -/
theorem exp_rotationPlanes {n : ℕ} (p : Fin n → Fin n) (t : Fin n → ℝ)
    (hp : Function.Involutive p) (ht : ∀ i, t (p i) = -t i) :
    NormedSpace.exp (of fun i j ↦ if p i = j then t i else 0) = rotationPlanes p t := by
  let M := of fun i j ↦ if p i = j then t i else 0
  let c (i j : Fin n) : ℂ := ⟨(1 : Matrix (Fin n) (Fin n) ℝ) i j, (1 : Matrix _ _ ℝ) (p i) j⟩
  let w (i : Fin n) : ℂ := ⟨0, -t i⟩
  have act (Y : Matrix (Fin n) (Fin n) ℝ) (i j : Fin n) :
      (M * Y) i j = t i * Y (p i) j := by simp [M, Matrix.mul_apply, ite_mul]
  have powers (k : ℕ) (i j : Fin n) :
      (⟨(M ^ k) i j, (M ^ k) (p i) j⟩ : ℂ) = w i ^ k * c i j := by
    induction k with
    | zero => simp [c]
    | succ k ih =>
      rw [pow_succ' M, pow_succ' (w i), _root_.mul_assoc, ← ih, act, act, hp, ht]
      apply Complex.ext <;> simp [w, Complex.mul_re, Complex.mul_im]
  have phase (i : Fin n) : NormedSpace.exp (w i) = (⟨Real.cos (t i), -Real.sin (t i)⟩ : ℂ) := by
    have hw : w i = ((-(t i) : ℝ) : ℂ) * Complex.I := by
      apply Complex.ext <;> simp [w]
    rw [hw, ← Complex.exp_eq_exp_ℂ, Complex.exp_mul_I]
    apply Complex.ext <;> simp [Complex.cos_ofReal_re, Complex.sin_ofReal_re]
  have hs : HasSum (fun k : ℕ ↦ ((k.factorial : ℝ)⁻¹) • M ^ k) (rotationPlanes p t) := by
    refine Pi.hasSum.mpr fun i ↦ Pi.hasSum.mpr fun j ↦ ?_
    let L := Complex.reLm.comp ((LinearMap.mul ℝ ℂ).flip (c i j))
    have hh := (NormedSpace.exp_series_hasSum_exp' (𝕂 := ℝ) (w i)).map L
      L.continuous_of_finiteDimensional
    have hL (z : ℂ) : L z = (z * c i j).re := rfl
    simp only [Function.comp_def, map_smul] at hh
    simp only [hL, ← powers, phase] at hh
    simpa only [Matrix.smul_apply, rotationPlanes, of_apply, Complex.mul_re, c, neg_mul,
      sub_neg_eq_add] using hh
  exact (congrFun (NormedSpace.exp_eq_tsum (𝔸 := Matrix (Fin n) (Fin n) ℝ) ℝ) M).trans hs.tsum_eq

/-- In dimension at least three, split off invariant two-planes and pair axes in
the even-dimensional minus-one eigenspace. This spectral decomposition is the
remaining input to the real matrix logarithm. -/
theorem exists_rotation_planes_of_two_lt {n : ℕ} (hn : 2 < n)
    (U : Matrix (Fin n) (Fin n) ℝ) (hu : U * U.transpose = 1) (hd : U.det = 1) :
    ∃ (Q : unitary (Matrix (Fin n) (Fin n) ℝ)) (p : Fin n → Fin n) (t : Fin n → ℝ),
      Function.Involutive p ∧ (∀ i, t (p i) = -t i) ∧ (∀ i, |t i| ≤ Real.pi) ∧
        U = Q.val * rotationPlanes p t * Q.val.conjTranspose := by
  sorry

/-- Rotation-plane form for a real special orthogonal matrix. The skew block on each
plane uses the principal angle. -/
theorem exists_rotation_plane_logarithm {n : ℕ} (U : Matrix (Fin n) (Fin n) ℝ)
    (hu : U * U.transpose = 1) (hd : U.det = 1) :
    ∃ (Q : unitary (Matrix (Fin n) (Fin n) ℝ)) (p : Fin n → Fin n) (t : Fin n → ℝ),
      Function.Involutive p ∧ (∀ i, t (p i) = -t i) ∧ (∀ i, |t i| ≤ Real.pi) ∧
        U = Q.val * NormedSpace.exp (of fun i j ↦ if p i = j then t i else 0) *
          Q.val.conjTranspose := by
  by_cases hn : 2 < n
  · obtain ⟨Q, p, t, hp, ht, hb, h⟩ := exists_rotation_planes_of_two_lt hn U hu hd
    exact ⟨Q, p, t, hp, ht, hb, by rwa [exp_rotationPlanes p t hp ht]⟩
  have hsmall : n ≤ 2 := by omega
  interval_cases n
  · refine ⟨1, id, 0, fun _ ↦ rfl, fun i ↦ i.elim0, fun i ↦ i.elim0, Subsingleton.elim _ _⟩
  · refine ⟨1, id, 0, fun _ ↦ rfl, by simp, by simp [Real.pi_pos.le], ?_⟩
    have hU : U = 1 := by
      ext i j
      rw [Subsingleton.elim i 0, Subsingleton.elim j 0, Matrix.one_apply_eq]
      simpa only [det_fin_one] using hd
    simp only [hU, OneMemClass.coe_one, id_eq, Pi.zero_apply, ite_self, one_mul,
      conjTranspose_eq_transpose_of_trivial, transpose_one, mul_one]
    exact (NormedSpace.exp_zero (𝔸 := Matrix (Fin 1) (Fin 1) ℝ)).symm
  · obtain ⟨a, hb, he⟩ := exists_rotation_angle U hu hd
    let p : Fin 2 → Fin 2 := fun i ↦ 1 - i
    let t : Fin 2 → ℝ := ![-a, a]
    refine ⟨1, p, t, fun i ↦ by fin_cases i <;> rfl,
      fun i ↦ by fin_cases i <;> simp [p, t], fun i ↦ by fin_cases i <;> simpa [t] using hb, ?_⟩
    have hm : of (fun i j ↦ if p i = j then t i else 0) = !![0, -a; a, 0] := by
      ext i j
      fin_cases i <;> fin_cases j <;> rfl
    simpa [hm] using he

end Matrix
