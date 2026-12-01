/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.HermMat
public import Mathlib.LinearAlgebra.Matrix.Bilinear
public import Mathlib.Data.Matrix.Basis
public import Mathlib.Data.Fin.Tuple.Reflection

/-!
# Signed coordinate columns

## Implementation notes

A cyclic row shift makes the row of each column uniform. The columns share a scalar basis
direction. Independent signs already kill every mixed-column term, so a separate basis choice
for each column is unnecessary.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.CycleMoments

open Matrix

/-- A real coordinate basis in which left multiplication by the conjugate is the transpose
of left multiplication. All basis elements act isometrically by multiplication. -/
structure PhaseBasis (F : Type*) [Ring F] [StarRing F] [Algebra ℝ F] (d : ℕ) where
  /-- Real basis made up of scalar units. -/
  basis : Module.Basis (Fin d) ℝ F
  /-- Left inverse of each phase. -/
  left_unit : ∀ i, star (basis i) * basis i = 1
  /-- Right inverse of each phase. -/
  right_unit : ∀ i, basis i * star (basis i) = 1
  /-- Adjoint identity in scalar coordinates. -/
  transpose : ∀ (a : F) i j, basis.repr (a * basis i) j = basis.repr (star a * basis j) i

variable {F : Type*} [Ring F] [StarRing F] [Algebra ℝ F] {m r d : ℕ}

/-- The two real signs as scalar coefficients. -/
def sign (b : Bool) : ℝ := if b then -1 else 1

/-- Orthogonality of two sign coordinates on the discrete cube. -/
theorem sum_sign_mul (j l : Fin m) :
    ∑ ε : Fin m → Bool, sign (ε j) * sign (ε l) =
      if j = l then (Fintype.card (Fin m → Bool) : ℝ) else 0 := by
  classical
  by_cases h : j = l
  · subst l
    have hsq (b) : sign b * sign b = 1 := by cases b <;> norm_num [sign]
    simp [hsq]
  rw [ite_eq_right h]
  let e := Equiv.funSplitAt j Bool
  rw [← e.symm.sum_comp (fun ε ↦ sign (ε j) * sign (ε l)), Fintype.sum_prod_type,
    Fintype.sum_bool]
  have hl : l ≠ j := Ne.symm h
  simp [e, Equiv.funSplitAt_symm_apply, hl, show sign true = -1 by rfl,
    show sign false = 1 by rfl, Finset.sum_neg_distrib]

/-- Summing a bilinear form over sign choices retains the same-column terms. -/
theorem sum_sign_bilinear {V A : Type*} [AddCommGroup V] [Module ℝ V]
    [AddCommGroup A] [Module ℝ A] (Q : V →ₗ[ℝ] V →ₗ[ℝ] A) (x y : Fin m → V) :
    ∑ ε : Fin m → Bool, Q (∑ j, sign (ε j) • x j) (∑ l, sign (ε l) • y l) =
      (Fintype.card (Fin m → Bool) : ℝ) • ∑ j, Q (x j) (y j) := by
  classical
  have hexp (ε : Fin m → Bool) :
      Q (∑ j, sign (ε j) • x j) (∑ l, sign (ε l) • y l) =
        ∑ j, ∑ l, (sign (ε j) * sign (ε l)) • Q (x j) (y l) := by
    simp only [map_sum, map_smul, LinearMap.coe_sum, LinearMap.coe_smul, Finset.sum_apply,
      Pi.smul_apply, Finset.smul_sum, smul_smul]
    rw [Finset.sum_comm]
    simp only [mul_comm]
  simp_rw [hexp]
  rw [Finset.sum_comm, Finset.smul_sum]
  apply Finset.sum_congr rfl
  intro j _
  rw [Finset.sum_comm]
  simp_rw [← Finset.sum_smul, sum_sign_mul]
  simp [ite_smul]

/-- Sample with row shift t, one scalar basis vector, and independent column signs. -/
noncomputable def sample (u : PhaseBasis F d) (hr : m ≤ r) (t : Fin r) (k : Fin d)
    (ε : Fin m → Bool) : Matrix (Fin r) (Fin m) F :=
  ∑ j, sign (ε j) • single (t + Fin.castLE hr j) j (u.basis k)

/-- Each column has a single nonzero entry. -/
theorem sample_apply (u : PhaseBasis F d) (hr : m ≤ r) (t : Fin r) (k : Fin d)
    (ε : Fin m → Bool) (a : Fin r) (j : Fin m) :
    sample u hr t k ε a j =
      if t + Fin.castLE hr j = a then sign (ε j) • u.basis k else 0 := by
  classical
  rw [sample, Matrix.sum_apply, Finset.sum_eq_single j]
  · simp [Matrix.smul_apply, single_apply, smul_ite]
  · intro l _ hl
    simp [Matrix.smul_apply, hl]
  · simp

/-- The selected columns are orthonormal. -/
theorem sample_isometry [NeZero r] (u : PhaseBasis F d) (hr : m ≤ r) (t : Fin r) (k : Fin d)
    (ε : Fin m → Bool) : (sample u hr t k ε).conjTranspose * sample u hr t k ε = 1 := by
  classical
  ext j l
  simp only [Matrix.mul_apply, Matrix.conjTranspose_apply, sample_apply, apply_ite star, star_zero,
    ite_mul, zero_mul, mul_ite, mul_zero, Finset.sum_ite_eq, Matrix.one_apply]
  by_cases h : j = l
  · subst l; cases ε j <;> simp [sign, u.left_unit]
  · simp [h]

/-- The sum of the range projections over row shifts counts each row exactly m times. -/
theorem sum_projection [NeZero r] (u : PhaseBasis F d) (hr : m ≤ r) (k : Fin d)
    (ε : Fin m → Bool) :
    ∑ t : Fin r, sample u hr t k ε * (sample u hr t k ε).conjTranspose =
      (m : ℝ) • (1 : Matrix (Fin r) (Fin r) F) := by
  classical
  ext a b
  simp only [Matrix.sum_apply, Matrix.mul_apply, Matrix.conjTranspose_apply, sample_apply,
    Matrix.smul_apply, Matrix.one_apply]
  rw [Finset.sum_comm]
  have hterm (j : Fin m) :
      ∑ t : Fin r, (if t + Fin.castLE hr j = a then sign (ε j) • u.basis k else 0) *
        star (if t + Fin.castLE hr j = b then sign (ε j) • u.basis k else 0) =
        if a = b then (1 : F) else 0 := by
    have hshift := Equiv.sum_comp (Equiv.addRight (Fin.castLE hr j))
      (fun z ↦ (if z = a then sign (ε j) • u.basis k else 0) *
        star (if z = b then sign (ε j) • u.basis k else 0))
    simp only [Equiv.coe_addRight] at hshift
    refine hshift.trans ?_
    cases ε j <;> by_cases hab : a = b <;> simp [ite_mul, sign, apply_ite star,
      u.right_unit, hab, eq_comm (a := b) (b := a)]
  simp only [hterm, Finset.sum_const, Finset.card_univ, Fintype.card_fin, Nat.cast_smul_eq_nsmul]

end AlmostIdempotent.Factorization.CycleMoments
