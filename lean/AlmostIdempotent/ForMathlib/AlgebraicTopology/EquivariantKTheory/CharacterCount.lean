/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.AlgebraicTopology.EquivariantKTheory.PolynomialLoop
public import AlmostIdempotent.ForMathlib.Analysis.Complex.Polynomial.UnitDiskRootsSq
public import AlmostIdempotent.ForMathlib.Analysis.Complex.Polynomial.UnitDiskContinuity
import Mathlib.Analysis.Normed.Module.Convex

/-!
# The central determinant character

## Implementation notes

The only comparison involving a variable base point is the total count at the
center. The invariant-sector determinant identity takes place over ℂ[X].
-/

@[expose] public section

namespace EquivariantKTheory.PolynomialLoop

open Polynomial

variable {d k : ℕ} {s t : Fin k → Bool}

/-- Extracting and then restoring the even coefficients recovers an even polynomial. -/
private theorem expand_contract_two_of_even_coeffs (q : ℂ[X])
    (hq : ∀ j, q.coeff (2 * j + 1) = 0) : expand ℂ 2 (contract 2 q) = q := by
  ext n
  obtain ⟨j, rfl | rfl⟩ := Nat.even_or_odd' n
  · rw [coeff_expand_mul' (by decide), coeff_contract (by decide), Nat.mul_comm]
  · simp [coeff_expand (by decide : 0 < 2), show ¬2 ∣ 2 * j + 1 by omega, hq]

/-- The equivariance identity on entries lifts to polynomial vectors after replacing
the independent variable by its square. -/
theorem expand_invariantMatrix_apply (P : PolynomialLoop d k s t) (i j : Fin k) :
    X ^ (t i).toNat * expand ℂ 2 (P.invariantMatrix i j) =
      X ^ (s j).toNat * P.entry 0 i j := by
  let p := P.entry 0 i j
  let q := p * X ^ (s j).toNat
  have hq : q.comp (C (-1) * X) = if t i then -q else q := by
    apply Polynomial.funext
    intro z
    have h := P.equivariant 0 (by simp) i j z
    cases hs : s j <;> cases ht : t i <;>
      simp_all [p, q, eval_comp, eval_mul]
  have hc (n : ℕ) := congrArg (fun f : ℂ[X] => f.coeff n) hq
  simp only [comp_C_mul_X_coeff] at hc
  change X ^ (t i).toNat * expand ℂ 2 (contract 2 (if t i then q.divX else q)) = _
  rw [mul_comm (X ^ (s j).toNat)]
  change _ = q
  cases ht : t i
  · simp only [Bool.toNat_false, pow_zero, Bool.false_eq_true, ite_false, one_mul]
    apply expand_contract_two_of_even_coeffs
    intro r
    have h := hc (2 * r + 1)
    simpa [ht, pow_succ, pow_mul, CharZero.neg_eq_self_iff] using h
  · simp only [Bool.toNat_true, pow_one, ite_true]
    have he (r : ℕ) : q.coeff (2 * r) = 0 := by
      have h := hc (2 * r)
      simpa [ht, pow_mul, CharZero.eq_neg_self_iff] using h
    rw [expand_contract_two_of_even_coeffs q.divX (fun r => by
      rw [coeff_divX, show 2 * r + 1 + 1 = 2 * (r + 1) by omega, he])]
    simpa [show q.coeff 0 = 0 by simpa using he 0] using q.X_mul_divX_add

/-- The order of a monomial is its full interior zero count. -/
private theorem card_unitDiskRoots_X_pow (n : ℕ) :
    ((X : ℂ[X]) ^ n).unitDiskRoots.card = n := by
  classical
  unfold unitDiskRoots
  rw [roots_X_pow, Multiset.nsmul_singleton, Multiset.filter_eq_self.mpr]
  · simp
  · intro a ha
    obtain rfl := (Multiset.mem_replicate.mp ha).2
    simp

/-- The number of interior roots of the full determinant can be read on a boundary
fiber, where the symbol is a monomial. -/
theorem card_unitDiskRoots_det_center (P : PolynomialLoop (d + 1) k s t) :
    (P.entry 0).det.unitDiskRoots.card = 2 * k * P.shift := by
  let D := Metric.closedBall (0 : Fin (d + 1) → ℂ) 1
  have hc : ContinuousOn (fun x => (P.entry x).det.unitDiskRoots.card) D :=
    (continuousOn_unitDiskFactor_det P.entry
      (fun x hx => P.degree_le x (by simpa [D] using hx)) P.continuous_coeff
      (fun x hx => P.det_ne_zero x (by simpa [D] using hx))).1
  have hb : (1 : Fin (d + 1) → ℂ) ∈ D := by simp [D]
  have h := (convex_closedBall (0 : Fin (d + 1) → ℂ) 1).isPreconnected.constant hc
    (by simp [D] : (0 : Fin (d + 1) → ℂ) ∈ D) hb
  obtain ⟨A, hA, hentry⟩ := P.boundary 1 (by simp)
  have he : P.entry 1 = (X ^ (2 * P.shift) : ℂ[X]) • C.mapMatrix A := by
    apply Matrix.ext
    intro i j
    exact (hentry i j).trans (mul_comm _ _)
  change (P.entry 0).det.unitDiskRoots.card = (P.entry 1).det.unitDiskRoots.card at h
  rw [h, he, Matrix.det_smul, ← C.map_det, Fintype.card_fin, ← pow_mul, mul_comm,
    unitDiskRoots_mul (C_ne_zero.mpr hA) (pow_ne_zero _ X_ne_zero), Multiset.card_add,
    card_unitDiskRoots_X_pow]
  simp [unitDiskRoots]
  ring

/-- The determinant of the diagonal grading change is a power counting the odd indices. -/
private theorem prod_X_pow_bool (g : Fin k → Bool) :
    (∏ i, (X : ℂ[X]) ^ (g i).toNat) = X ^ (Finset.univ.filter (fun i => g i = true)).card := by
  rw [Finset.prod_pow_eq_pow_sum]
  congr 1
  simp [Bool.toNat]

/-- Determinant of the invariant-sector change of variables, with denominators cleared. -/
theorem expand_det_invariantMatrix (P : PolynomialLoop d k s t) :
    X ^ (Finset.univ.filter (fun i => t i = true)).card * expand ℂ 2 P.invariantMatrix.det =
    X ^ (Finset.univ.filter (fun i => s i = true)).card * (P.entry 0).det := by
  let E := (expand ℂ 2).toRingHom
  have he : Matrix.of (fun i j => X ^ (t i).toNat * (E.mapMatrix P.invariantMatrix) i j) =
      Matrix.of (fun i j => X ^ (s j).toNat * P.entry 0 i j) :=
    Matrix.ext (P.expand_invariantMatrix_apply)
  have := congrArg Matrix.det he
  rwa [Matrix.det_mul_column, Matrix.det_mul_row, ← E.map_det, prod_X_pow_bool,
    prod_X_pow_bool] at this

/-- The change of variable on invariant polynomial vectors computes the central character. -/
theorem twice_invariantZeros_sub (P : PolynomialLoop (d + 1) k s t) :
    2 * ((P.invariantZeros : ℤ) - k * P.shift) = signWeight s t := by
  have hp : (P.entry 0).det ≠ 0 := by
    intro hz
    have := P.det_ne_zero 0 (by simp) 1 (by simp)
    simp [hz] at this
  have hi : expand ℂ 2 P.invariantMatrix.det ≠ 0 := by
    intro hz
    have he := P.expand_det_invariantMatrix
    rw [hz, mul_zero] at he
    exact (mul_ne_zero (pow_ne_zero _ X_ne_zero) hp) he.symm
  have he := congrArg (fun p : ℂ[X] => p.unitDiskRoots.card) P.expand_det_invariantMatrix
  rw [unitDiskRoots_mul (pow_ne_zero _ X_ne_zero) hi,
    unitDiskRoots_mul (pow_ne_zero _ X_ne_zero) hp, Multiset.card_add, Multiset.card_add,
    card_unitDiskRoots_X_pow, card_unitDiskRoots_X_pow, card_unitDiskRoots_expand_two,
    P.card_unitDiskRoots_det_center] at he
  unfold invariantZeros signWeight
  zify at he
  linear_combination he

end EquivariantKTheory.PolynomialLoop
