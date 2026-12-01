/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.AlgebraicTopology.EquivariantKTheory.PolynomialLoop
public import AlmostIdempotent.Topology.MatrixGrading
import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.LinearAlgebra.Matrix.ToLinearEquiv

/-!
# Restriction of scalars from the loop variable to its square

## Implementation notes

Order the rows and columns by character and then by coordinate. At the fixed
point the first diagonal block is the invariant-sector matrix. Away from the
branch point, evaluation splits into the evaluations at the two square roots.
-/

@[expose] public section

namespace EquivariantKTheory

open Polynomial Matrix

variable {k d : ℕ} {s t : Fin k → Bool}

/-- The two summands list positive and negative character coordinates. -/
def sectorGrade {ι : Type*} : ι ⊕ ι → Bool := Sum.elim (fun _ => false) (fun _ => true)

/-- Underlying coordinate in either character sector. -/
def sectorCoord {ι : Type*} : ι ⊕ ι → ι := Sum.elim id id

/-- Exponent of the monomial representing a coordinate over the squared variable. -/
def sectorParity {ι : Type*} (g : ι → Bool) : ι ⊕ ι → Bool := Sum.elim g (fun j => !(g j))

/-- The matrix of a polynomial morphism on all polynomial vectors over the squared variable. -/
noncomputable def parityMatrix (s t : Fin k → Bool) (M : Matrix (Fin k) (Fin k) ℂ[X]) :
    Matrix (Fin k ⊕ Fin k) (Fin k ⊕ Fin k) ℂ[X] := fun i j =>
  invariantEntry (M (sectorCoord i) (sectorCoord j)) (sectorParity s j) (sectorParity t i)

/-- The compressed coefficients are the even or odd coefficients of the shifted column entry. -/
theorem coeff_invariantEntry (p : ℂ[X]) (a b : Bool) (n : ℕ) :
    (invariantEntry p a b).coeff n = (p * X ^ a.toNat).coeff (n * 2 + b.toNat) := by
  cases b <;> simp [invariantEntry, coeff_contract (by decide : 2 ≠ 0), coeff_divX]

/-- Evaluation at a square root reconstructs the sum of the two polynomial parity sectors. -/
private theorem split_eval (p : ℂ[X]) (a b : Bool) (z : ℂ) :
    z ^ b.toNat * (invariantEntry p a b).eval (z ^ 2) +
      z ^ (!b).toNat * (invariantEntry p a (!b)).eval (z ^ 2) = p.eval z * z ^ a.toNat := by
  let q := p * X ^ a.toNat
  have he : expand ℂ 2 (contract 2 q) + X * expand ℂ 2 (contract 2 q.divX) = q := by
    ext n
    obtain ⟨j, rfl | rfl⟩ := Nat.even_or_odd' n
    · cases j with
      | zero => simp [coeff_expand (by decide : 0 < 2), coeff_contract (by decide : 2 ≠ 0)]
      | succ j =>
        rw [show 2 * (j + 1) = (2 * j + 1) + 1 by omega, coeff_add, coeff_X_mul]
        simp [coeff_expand (by decide : 0 < 2), coeff_contract (by decide : 2 ≠ 0),
          show ¬2 ∣ 2 * j + 1 by omega, show 2 ∣ 2 * j + 1 + 1 by omega,
          show (2 * j + 1 + 1) / 2 * 2 = 2 * j + 1 + 1 by omega]
    · simp [coeff_expand (by decide : 0 < 2), coeff_contract (by decide : 2 ≠ 0),
        coeff_X_mul, coeff_divX, Nat.mul_comm]
  have hev := congrArg (eval z) he
  cases b <;> simpa [invariantEntry, q, expand_eval, add_comm] using hev

/-- Evaluation of a pair of parity coordinates at one of the two square roots. -/
private def combine (g : Fin k → Bool) (z : ℂ) (v : Fin k ⊕ Fin k → ℂ) (i : Fin k) : ℂ :=
  z ^ (g i).toNat * v (.inl i) + z ^ (!(g i)).toNat * v (.inr i)

/-- Evaluating a parity vector intertwines restricted and original matrix multiplication. -/
private theorem combine_mulVec (M : Matrix (Fin k) (Fin k) ℂ[X]) (z : ℂ)
    (v : Fin k ⊕ Fin k → ℂ) :
    combine t z ((evalRingHom (z ^ 2)).mapMatrix (parityMatrix s t M) *ᵥ v) =
      (evalRingHom z).mapMatrix M *ᵥ combine s z v := by
  funext i
  simp only [combine, mulVec, dotProduct, Fintype.sum_sum_type, parityMatrix, sectorCoord,
    sectorParity, Sum.elim_inl, Sum.elim_inr, id_eq, RingHom.mapMatrix_apply, Matrix.map_apply,
    coe_evalRingHom, mul_add, Finset.mul_sum, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro j _
  linear_combination v (.inl j) * split_eval (M i j) (s j) (t i) z +
    v (.inr j) * split_eval (M i j) (!(s j)) (t i) z

/-- Nonsingularity on the circle persists under restriction of scalars. -/
theorem eval_det_parityMatrix_ne_zero (M : Matrix (Fin k) (Fin k) ℂ[X])
    (hu : ∀ z : ℂ, ‖z‖ = 1 → M.det.eval z ≠ 0) (u : ℂ) (hu' : ‖u‖ = 1) :
    (parityMatrix s t M).det.eval u ≠ 0 := by
  obtain ⟨z, hz⟩ := IsAlgClosed.exists_pow_nat_eq u (by decide : 0 < 2)
  have hn : ‖z‖ = 1 := by
    have hh := congrArg norm hz
    rw [norm_pow, hu'] at hh
    nlinarith [norm_nonneg z]
  have hz' : z ≠ 0 := by rintro rfl; simp at hn
  change (evalRingHom u) _ ≠ 0
  rw [RingHom.map_det]
  intro hzero
  obtain ⟨v, hv, he⟩ := Matrix.exists_mulVec_eq_zero_iff.mpr hzero
  have h (y : ℂ) (hy : y ^ 2 = u) (hyn : ‖y‖ = 1) : combine s y v = 0 := by
    have hdet := hu y hyn
    change (evalRingHom y) M.det ≠ 0 at hdet
    rw [RingHom.map_det] at hdet
    apply (Matrix.mulVec_injective_of_det_ne_zero hdet)
    rw [← combine_mulVec (t := t), hy, he, Matrix.mulVec_zero]
    simp [combine]
  have hp := h z hz hn
  have hm := h (-z) (by simpa using hz) (by simpa using hn)
  apply hv
  funext ij
  have hpair (j : Fin k) : v (.inl j) = 0 ∧ v (.inr j) = 0 := by
    have h₁ := congrFun hp j
    have h₂ := congrFun hm j
    cases hj : s j <;> simp [combine, hj] at h₁ h₂ <;>
      constructor <;> first | linear_combination (h₁ + h₂) / 2 |
        apply (mul_eq_zero.mp (show z * _ = 0 by linear_combination (h₁ - h₂) / 2)).resolve_left hz'
  cases ij with
  | inl i => exact (hpair i).1
  | inr i => exact (hpair i).2

namespace PolynomialLoop

variable (P : PolynomialLoop d k s t)

/-- Coefficients of the restricted matrix depend continuously on the parameter. -/
theorem continuous_coeff_parityMatrix (i j : Fin k ⊕ Fin k) (n : ℕ) :
    ContinuousOn (fun x => (parityMatrix s t (P.entry x) i j).coeff n)
      (Metric.closedBall 0 1) := by
  simp only [parityMatrix, coeff_invariantEntry, coeff_mul_X_pow']
  split <;> first | apply P.continuous_coeff | exact continuousOn_const

/-- A common degree bound after restriction of scalars. -/
theorem natDegree_parityMatrix_le (x : Fin d → ℂ) (hx : ‖x‖ ≤ 1) (i j : Fin k ⊕ Fin k) :
    (parityMatrix s t (P.entry x) i j).natDegree ≤ P.bound + 1 := by
  apply natDegree_le_iff_coeff_eq_zero.mpr
  intro n hn
  rw [parityMatrix, coeff_invariantEntry, coeff_mul_X_pow']
  split
  · apply coeff_eq_zero_of_natDegree_lt
    apply (P.degree_le x hx _ _).trans_lt
    cases sectorParity s j <;> cases sectorParity t i <;> simp <;> omega
  · rfl

/-- Simultaneous negation acts only on the two character sectors after restriction. -/
theorem parityMatrix_neg (x : Fin d → ℂ) (hx : ‖x‖ ≤ 1) (i j : Fin k ⊕ Fin k) :
    parityMatrix s t (P.entry (-x)) i j = if sectorGrade i = sectorGrade j then
      parityMatrix s t (P.entry x) i j else -parityMatrix s t (P.entry x) i j := by
  let r := sectorCoord i
  let c := sectorCoord j
  let q (y : Fin d → ℂ) := P.entry y r c * X ^ (sectorParity s j).toNat
  have hp : (q (-x)).comp (C (-1) * X) =
      if t r = sectorGrade j then q x else -q x := by
    apply Polynomial.funext
    intro z
    have hu := P.equivariant x hx r c z
    cases j with | _ j =>
      dsimp [c, sectorCoord] at hu ⊢
      cases ht : t r <;> cases hs : s j <;>
        simp_all [q, c, sectorGrade, sectorCoord, sectorParity, eval_comp]
  ext n
  have h := congrArg (fun f : ℂ[X] => f.coeff (2 * n + (sectorParity t i).toNat)) hp
  simp only [comp_C_mul_X_coeff, apply_ite, coeff_neg] at h
  simp only [parityMatrix, coeff_invariantEntry, apply_ite, coeff_neg]
  change (q (-x)).coeff _ = _
  cases i with | _ i =>
    cases j with | _ j =>
      cases ht : t i <;>
        simpa [r, sectorCoord, sectorGrade, sectorParity, ht, Nat.mul_comm n 2, pow_add, pow_mul,
          q, c] using h


/-- The determinant over the squared variable is invariant under negating the parameter. -/
theorem det_parityMatrix_neg (x : Fin d → ℂ) (hx : ‖x‖ ≤ 1) :
    (parityMatrix s t (P.entry (-x))).det = (parityMatrix s t (P.entry x)).det := by
  have he : parityMatrix s t (P.entry (-x)) =
      gradeTwist sectorGrade sectorGrade (parityMatrix s t (P.entry x)) :=
    Matrix.ext fun i j => (P.parityMatrix_neg x hx i j).trans (gradeTwist_apply ..).symm
  rw [he, det_gradeTwist]

/-- At the center the positive and negative character sectors decouple. -/
theorem parityMatrix_center :
    parityMatrix s t (P.entry 0) = fromBlocks P.invariantMatrix 0 0
      ((parityMatrix s t (P.entry 0)).submatrix Sum.inr Sum.inr) := by
  apply Matrix.ext
  intro i j
  have h := P.parityMatrix_neg 0 (by simp) i j
  cases i <;> cases j <;> first | rfl | simpa [sectorGrade, CharZero.eq_neg_self_iff] using h

/-- An even monomial preserves the exponent parity and becomes a monomial of half the degree. -/
private theorem invariantEntry_monomial (c : ℂ) (h : ℕ) (a b : Bool) :
    invariantEntry (C c * X ^ (2 * h)) a b = if a = b then C c * X ^ h else 0 := by
  ext n
  rw [coeff_invariantEntry, mul_assoc, ← pow_add, coeff_C_mul_X_pow]
  cases a <;> cases b <;> simp only [Bool.toNat_false, Bool.toNat_true, if_true, if_false,
    reduceCtorEq, coeff_zero, coeff_C_mul_X_pow] <;> split_ifs <;> first | rfl | omega

/-- On the boundary restriction of scalars halves the monomial exponent. -/
theorem parityMatrix_boundary (x : Fin d → ℂ) (hx : ‖x‖ = 1) :
    ∃ B : Matrix (Fin k ⊕ Fin k) (Fin k ⊕ Fin k) ℂ, B.det ≠ 0 ∧
      parityMatrix s t (P.entry x) = (X ^ P.shift : ℂ[X]) • C.mapMatrix B := by
  obtain ⟨A, _, hA⟩ := P.boundary x hx
  let B : Matrix (Fin k ⊕ Fin k) (Fin k ⊕ Fin k) ℂ := fun i j =>
    if sectorParity s j = sectorParity t i then A (sectorCoord i) (sectorCoord j) else 0
  have he : parityMatrix s t (P.entry x) = (X ^ P.shift : ℂ[X]) • C.mapMatrix B := by
    apply Matrix.ext
    intro i j
    simp only [parityMatrix, hA, invariantEntry_monomial, smul_apply, smul_eq_mul,
      RingHom.mapMatrix_apply, Matrix.map_apply, B]
    split <;> simp [mul_comm]
  refine ⟨B, ?_, he⟩
  have h := eval_det_parityMatrix_ne_zero (s := s) (t := t) (P.entry x)
    (P.det_ne_zero x hx.le) 1 (by simp)
  simpa [he, det_smul, ← C.map_det] using h

end PolynomialLoop

end EquivariantKTheory
