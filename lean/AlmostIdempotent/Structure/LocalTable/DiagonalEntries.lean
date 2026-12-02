/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Table
import Mathlib.Tactic.IntervalCases

/-!
# Multiplication by diagonal entries of the seed table

On an upper entry a diagonal acts by the number of incident endpoints in
the doubled product, counting both endpoints of a diagonal.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped Quaternion

variable {n k : ℕ} [NeZero k]
variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Diagonal entry at the given vertex. -/
def diagEntry (i : Fin (n + 1)) : Entry n k := ⟨(i, i, 0), Or.inr ⟨rfl, rfl⟩⟩

/-- Number of endpoints at the given vertex. -/
def incidence (i : Fin (n + 1)) (a : Entry n k) : ℝ :=
  (if a.val.1 = i then 1 else 0) + (if a.val.2.1 = i then 1 else 0)

/-- Real component used for the table expansion. -/
private def component (l : ℕ) (v : ℍ[ℝ]) : ℝ :=
  match l with
  | 0 => v.re
  | 1 => v.imI
  | 2 => v.imJ
  | _ => v.imK

omit [NeZero k] in
/-- The basis quaternions have Kronecker-delta components. -/
private theorem component_basis (l j : Fin k) (hk : k ≤ 4) :
    component l.val (basisScalar j.val) = if l = j then 1 else 0 := by
  have hl := l.isLt
  have hj := j.isLt
  simp only [Fin.ext_iff]
  generalize l.val = x at *
  generalize j.val = y at *
  have hx : x < 4 := by omega
  have hy : y < 4 := by omega
  interval_cases x <;> interval_cases y <;> norm_num [component, basisScalar]

/-- A diagonal matrix unit is the diagonal matrix supported on that vertex. -/
private theorem diagEntry_matrix (i : Fin (n + 1)) :
    entryMatrix (diagEntry (k := k) i) = Matrix.diagonal (fun j ↦ if j = i then 1 else 0) := by
  funext u v
  have oneBasis : basisScalar 0 = 1 := rfl
  by_cases hu : u = i <;> by_cases hv : v = i <;>
    simp_all [entryMatrix, diagEntry, Matrix.diagonal, eq_comm]

omit [NeZero k] in
/-- Reading an upper entry never reads its adjoint in the other triangle. -/
private theorem upper_entry (a z : Entry n k) : entryMatrix a z.val.1 z.val.2.1 =
    if z.val.1 = a.val.1 ∧ z.val.2.1 = a.val.2.1 then basisScalar a.val.2.2.val else 0 := by
  have ha : a.val.1 ≤ a.val.2.1 := a.property.elim le_of_lt (fun h ↦ le_of_eq h.1)
  have hz : z.val.1 ≤ z.val.2.1 := z.property.elim le_of_lt (fun h ↦ le_of_eq h.1)
  unfold entryMatrix
  split_ifs <;> grind

/-- The diagonal coefficient has exactly one possible output entry. -/
private theorem diagEntry_coeff (hk : k ≤ 4) (i : Fin (n + 1)) (a z : Entry n k) :
    tableCoeff (diagEntry i) a z = if z = a then incidence i a else 0 := by
  change component z.val.2.2.val _ = _
  rw [Matrix.add_apply, diagEntry_matrix, Matrix.diagonal_mul, Matrix.mul_diagonal, upper_entry]
  have hadd (x y : ℍ[ℝ]) : component z.val.2.2.val (x + y) =
      component z.val.2.2.val x + component z.val.2.2.val y := by unfold component; split <;> rfl
  have hzero : component z.val.2.2.val 0 = 0 := by unfold component; split <;> rfl
  have heq : z = a ↔ z.val.1 = a.val.1 ∧ z.val.2.1 = a.val.2.1 ∧ z.val.2.2 = a.val.2.2 := by
    simp [Subtype.ext_iff, Prod.ext_iff]
  simp only [hadd, heq, incidence]
  split_ifs <;> simp_all [component_basis _ _ hk]

/-- Residual for products with a diagonal in the target. -/
theorem diagEntry_error (hk : k ≤ 4) (m : Product A) (V : Entry n k → A)
    (i : Fin (n + 1)) (a : Entry n k) :
    pairError m V (diagEntry i) a =
      (2 : ℝ) • m (V (diagEntry i)) (V a) - incidence i a • V a := by
  classical
  simp [pairError, diagEntry_coeff hk, ite_smul]

omit [NeZero k] in
/-- Commutativity of the residual, including its exact table output. -/
theorem pairError_comm {m : Product A} {e : A} {h : ℝ} (ha : IsNormApproxJB h m e)
    (V : Entry n k → A) (a b : Entry n k) : pairError m V a b = pairError m V b a := by
  simp only [pairError, tableCoeff, ha.comm (V a) (V b),
    add_comm (entryMatrix a * entryMatrix b) (entryMatrix b * entryMatrix a)]

omit [NeZero k] in
/-- Matrix units at disjoint pairs of vertices have zero anticommutator. -/
theorem pairError_disjoint (m : Product A) (V : Entry n k → A) (a b : Entry n k)
    (h₁ : a.val.1 ≠ b.val.1) (h₂ : a.val.1 ≠ b.val.2.1)
    (h₃ : a.val.2.1 ≠ b.val.1) (h₄ : a.val.2.1 ≠ b.val.2.1) :
    pairError m V a b = (2 : ℝ) • m (V a) (V b) := by
  have zeroProd (u v : Entry n k) (h₁ : u.val.1 ≠ v.val.1) (h₂ : u.val.1 ≠ v.val.2.1)
      (h₃ : u.val.2.1 ≠ v.val.1) (h₄ : u.val.2.1 ≠ v.val.2.1) :
      entryMatrix u * entryMatrix v = 0 := by
    funext i j
    rw [Matrix.mul_apply, Matrix.zero_apply]
    apply Finset.sum_eq_zero
    intro l _
    unfold entryMatrix
    split_ifs <;> simp_all
  have hab := zeroProd a b h₁ h₂ h₃ h₄
  have hba := zeroProd b a h₁.symm h₃.symm h₂.symm h₄.symm
  have coeff (z : Entry n k) : tableCoeff a b z = 0 := by
    unfold tableCoeff
    simp only [hab, hba, add_zero, Matrix.zero_apply]
    split <;> rfl
  simp [pairError, coeff]

end AlmostIdempotent.N2
