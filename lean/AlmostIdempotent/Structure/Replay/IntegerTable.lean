/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Table

/-!
# Integer evaluation of the Hermitian table

A row of one basis matrix has at most one nonzero entry. Multiplication can therefore
look up the middle vertex directly. The formula over integer quaternions agrees with
the real matrix anticommutator in the interface.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped Quaternion

/-- Natural-number labels for an upper-entry basis. -/
abbrev EntryLabel := ℕ × ℕ × ℕ

/-- Forget the bounds on the three indices. -/
abbrev Entry.label {n k : ℕ} (a : Entry n k) : EntryLabel :=
  (a.val.1.val, a.val.2.1.val, a.val.2.2.val)

/-- Ordered integer coordinate units for the quaternion algebra. -/
def integerBasis (f : ℕ) : ℍ[ℤ] :=
  ⟨if f = 0 then 1 else 0, if f = 1 then 1 else 0, if f = 2 then 1 else 0,
    if f = 3 then 1 else 0⟩

/-- One entry of the integer basis matrix. -/
def integerEntry (a : EntryLabel) (i j : ℕ) : ℍ[ℤ] :=
  if i = a.1 ∧ j = a.2.1 then integerBasis a.2.2
  else if j = a.1 ∧ i = a.2.1 then star (integerBasis a.2.2) else 0

/-- Matrix product at one position by lookup in the unique supported column of the first row. -/
def integerMul (a b : EntryLabel) (i j : ℕ) : ℍ[ℤ] :=
  if i = a.1 then integerBasis a.2.2 * integerEntry b a.2.1 j
  else if i = a.2.1 then star (integerBasis a.2.2) * integerEntry b a.1 j else 0

/-- Extract the coefficient of an entry in the integer anticommutator. -/
def integerCoeff (a b z : EntryLabel) : ℤ :=
  let v := integerMul a b z.1 z.2.1 + integerMul b a z.1 z.2.1
  match z.2.2 with
  | 0 => v.re
  | 1 => v.imI
  | 2 => v.imJ
  | _ => v.imK

/-- The anticommutator is symmetric in its two factors. -/
theorem integerCoeff_comm (a b z : EntryLabel) : integerCoeff a b z = integerCoeff b a z := by
  unfold integerCoeff
  rw [add_comm (integerMul a b _ _) _]

/-- The anticommutator vanishes when the two entries have disjoint support. -/
theorem integerCoeff_zero_of_disjoint (a b z : EntryLabel)
    (h₁ : a.1 ≠ b.1) (h₂ : a.1 ≠ b.2.1) (h₃ : a.2.1 ≠ b.1)
    (h₄ : a.2.1 ≠ b.2.1) : integerCoeff a b z = 0 := by
  unfold integerCoeff
  simp only [integerMul, integerEntry, h₁, h₂, h₃, h₄, Ne.symm h₁, Ne.symm h₂, Ne.symm h₃,
    Ne.symm h₄, false_and, and_false, ite_false, mul_zero, ite_self, add_zero]
  split <;> simp

/-- View the four integer coordinates as real coordinates. -/
private def realQuaternion (x : ℍ[ℤ]) : ℍ[ℝ] := ⟨x.re, x.imI, x.imJ, x.imK⟩

/-- Zero is preserved by the coordinate casts. -/
private theorem realQuaternion_zero : realQuaternion 0 = 0 := by
  ext <;> simp [realQuaternion]

/-- Addition is coordinatewise. -/
private theorem realQuaternion_add (x y : ℍ[ℤ]) :
    realQuaternion (x + y) = realQuaternion x + realQuaternion y := by
  ext <;> simp [realQuaternion]

/-- Integer casts commute with the real polynomial for quaternion multiplication. -/
private theorem realQuaternion_mul (x y : ℍ[ℤ]) :
    realQuaternion (x * y) = realQuaternion x * realQuaternion y := by
  ext <;> simp [realQuaternion, sub_eq_add_neg]

/-- Conjugation negates the three imaginary coordinates. -/
private theorem realQuaternion_star (x : ℍ[ℤ]) :
    realQuaternion (star x) = star (realQuaternion x) := by
  ext <;> simp [realQuaternion]

/-- The integer and real basis units agree after casting. -/
private theorem realQuaternion_basis (f : ℕ) :
    realQuaternion (integerBasis f) = basisScalar f := by
  ext <;> simp [realQuaternion, integerBasis, basisScalar]

/-- Matrix lookup is independent of the ambient rank and respects casting. -/
private theorem realQuaternion_entry {n k : ℕ} (a : Entry n k) (i j : Fin (n + 1)) :
    realQuaternion (integerEntry a.label i.val j.val) = entryMatrix a i j := by
  simp only [integerEntry, entryMatrix, Fin.val_inj]
  split_ifs <;> simp [realQuaternion_zero, realQuaternion_star, realQuaternion_basis]

/-- The real product has the same one-supported-entry computation. -/
private theorem realQuaternion_mulEntry {n k : ℕ} (a b : Entry n k) (i j : Fin (n + 1)) :
    realQuaternion (integerMul a.label b.label i.val j.val) =
      (entryMatrix a * entryMatrix b) i j := by
  classical
  by_cases hi : i = a.val.1
  · subst i
    have hr (u : Fin (n + 1)) :
        entryMatrix a a.val.1 u = if u = a.val.2.1 then basisScalar a.val.2.2.val else 0 := by
      by_cases hu : u = a.val.2.1
      · simp [entryMatrix, hu]
      · simp only [entryMatrix, true_and, hu, ite_false]
        split
        · rename_i h
          exact (hu (h.1.trans h.2)).elim
        · rfl
    rw [integerMul, ite_eq_left (show a.val.1.val = a.label.1 from rfl),
      realQuaternion_mul, realQuaternion_basis, realQuaternion_entry b a.val.2.1 j]
    simp [Matrix.mul_apply, hr, ite_mul]
  · have hi₀ : i.val ≠ a.label.1 := fun h ↦ hi (Fin.ext h)
    by_cases hj : i = a.val.2.1
    · have hr (u : Fin (n + 1)) :
          entryMatrix a i u =
            if u = a.val.1 then star (basisScalar a.val.2.2.val) else 0 := by
        have hne : a.val.2.1 ≠ a.val.1 := hj ▸ hi
        simp [entryMatrix, hj, hne]
      have hj₀ : i.val = a.label.2.1 := congrArg Fin.val hj
      rw [integerMul, ite_eq_right hi₀, ite_eq_left hj₀, realQuaternion_mul, realQuaternion_star,
        realQuaternion_basis, realQuaternion_entry b a.val.1 j]
      simp [Matrix.mul_apply, hr, ite_mul]
    · have hj₀ : i.val ≠ a.label.2.1 := fun h ↦ hj (Fin.ext h)
      rw [integerMul, ite_eq_right hi₀, ite_eq_right hj₀, realQuaternion_zero]
      simp [Matrix.mul_apply, entryMatrix, hi, hj]

/-- The kernel-computable coefficient realizes the exact matrix table. -/
theorem integerCoeff_cast {n k : ℕ} (a b z : Entry n k) :
    (integerCoeff a.label b.label z.label : ℝ) = tableCoeff a b z := by
  have hh := realQuaternion_add (integerMul a.label b.label z.val.1.val z.val.2.1.val)
    (integerMul b.label a.label z.val.1.val z.val.2.1.val)
  rw [realQuaternion_mulEntry, realQuaternion_mulEntry] at hh
  unfold tableCoeff integerCoeff
  dsimp only [Entry.label]
  change _ = (match z.val.2.2.val with
    | 0 => ((entryMatrix a * entryMatrix b) z.val.1 z.val.2.1 +
        (entryMatrix b * entryMatrix a) z.val.1 z.val.2.1).re
    | 1 => ((entryMatrix a * entryMatrix b) z.val.1 z.val.2.1 +
        (entryMatrix b * entryMatrix a) z.val.1 z.val.2.1).imI
    | 2 => ((entryMatrix a * entryMatrix b) z.val.1 z.val.2.1 +
        (entryMatrix b * entryMatrix a) z.val.1 z.val.2.1).imJ
    | _ => ((entryMatrix a * entryMatrix b) z.val.1 z.val.2.1 +
        (entryMatrix b * entryMatrix a) z.val.1 z.val.2.1).imK)
  rw [← hh]
  split <;> rfl

end AlmostIdempotent.N2
