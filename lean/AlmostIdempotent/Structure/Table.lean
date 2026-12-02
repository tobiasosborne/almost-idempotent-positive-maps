/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.ClassUnit
public import AlmostIdempotent.Jordan.Models.Octonion
public import Mathlib.Data.Matrix.Basic

/-!
# Integer multiplication tables for the anchored tests (t2-effective 7.1–3)

All three tables embed in the quaternions on the ordered basis 1, i, j, k.
The allowed indices retain just the first k basis elements. The nonreal first-column
representatives are defined by the product with the real anchor.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

open scoped Quaternion

/-- A diagonal unit or an oriented upper entry (t2-effective 7.1). -/
abbrev Entry (n k : ℕ) := {u : Fin (n + 1) × Fin (n + 1) × Fin k //
  u.1 < u.2.1 ∨ (u.1 = u.2.1 ∧ u.2.2.val = 0)}

/-- Coordinate basis of the real, complex or quaternion coefficients (t2-effective 7.1). -/
def basisScalar (j : ℕ) : ℍ[ℝ] :=
  ⟨if j = 0 then 1 else 0, if j = 1 then 1 else 0, if j = 2 then 1 else 0,
    if j = 3 then 1 else 0⟩

/-- Hermitian matrix of one basis entry (t2-effective 7.1). -/
noncomputable def entryMatrix {n k : ℕ} (a : Entry n k) :
    Matrix (Fin (n + 1)) (Fin (n + 1)) ℍ[ℝ] :=
  fun i j ↦ if i = a.val.1 ∧ j = a.val.2.1 then basisScalar a.val.2.2.val
    else if j = a.val.1 ∧ i = a.val.2.1 then star (basisScalar a.val.2.2.val) else 0

/-- Coefficient of the exact anticommutator (t2-effective 7.2). -/
noncomputable def tableCoeff {n k : ℕ} (a b z : Entry n k) : ℝ :=
  let v := (entryMatrix a * entryMatrix b + entryMatrix b * entryMatrix a) z.val.1 z.val.2.1
  match z.val.2.2.val with
  | 0 => v.re
  | 1 => v.imI
  | 2 => v.imJ
  | _ => v.imK

/-- Target residual of a doubled product entry (t2-effective 7.2). -/
noncomputable def pairError {n k : ℕ} (m : Product A) (V : Entry n k → A) (a b : Entry n k) :=
  (2 : ℝ) • m (V a) (V b) - ∑ z, tableCoeff a b z • V z

/-- Products defining the nonreal first-column representatives (t2-effective 7.2, item 2). -/
def ExactSeed {n k : ℕ} (a b : Entry n k) : Prop :=
  let anchor := fun u : Entry n k ↦ u.val.1.val = 0 ∧ u.val.2.1.val = 1 ∧ u.val.2.2.val = 0
  let imag := fun u : Entry n k ↦ u.val.1.val = 1 ∧ u.val.2.1.val = n ∧ u.val.2.2.val ≠ 0
  (anchor a ∧ imag b) ∨ (anchor b ∧ imag a)

/-- Pairs certified before the polarized-Jordan replay (t2-effective 7.2).
Vertex n is the new line and the two old anchors have labels 0 and 1. -/
def Seed {n k : ℕ} (a b : Entry n k) : Prop :=
  let oldDiag := fun u : Entry n k ↦ u.val.2.1.val < n ∨ u.val.1.val = n
  let link := fun u : Entry n k ↦ u.val.1.val = 0 ∧ u.val.2.1.val = n ∧ u.val.2.2.val = 0
  (oldDiag a ∧ oldDiag b) ∨ (link a ∧ (oldDiag b ∨ link b)) ∨
    (link b ∧ oldDiag a) ∨ ExactSeed a b

end AlmostIdempotent.N2
