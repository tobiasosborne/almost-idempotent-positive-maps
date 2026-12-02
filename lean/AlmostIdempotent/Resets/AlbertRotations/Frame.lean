/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Albert.DiagonalNorm
import Mathlib.Tactic.FinCases

/-!
# Coordinates of trace-one idempotents in the Albert frame

## Implementation notes

The three row identities of an idempotent and its trace determine the
squared lengths of all edge entries.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- Each real diagonal entry has the expected octonion squared length. -/
private theorem diag_normSq (x : Albert) (i : Fin 3) :
    (x.val i i).normSq = albertEntries x i ^ 2 := by
  have he := oct_eq_real_of_selfAdjoint (x.isHermitian.apply i i)
  change (x.val i i).normSq = (x.val i i).fst.re ^ 2
  conv_lhs => rw [he]
  simp [Octonion.normSq, Quaternion.normSq_smul]

/-- The diagonal of a trace-one idempotent is nonnegative. -/
theorem albertIdempotent_diag_nonneg {p : Albert} (hp : p * p = p) (i : Fin 3) :
    0 ≤ albertEntries p i := by
  rw [← hp, albertSquare_entry]
  exact Finset.sum_nonneg fun _ _ ↦ add_nonneg Quaternion.normSq_nonneg Quaternion.normSq_nonneg

/-- For distinct indices the squared length of a trace-one idempotent entry
is the product of its two diagonal entries. -/
theorem albertIdempotent_entry {p : Albert} (hp : p * p = p)
    (ht : ∑ i, albertEntries p i = 1) (i j : Fin 3) (hij : i ≠ j) :
    (p.val i j).normSq = albertEntries p i * albertEntries p j := by
  let d := albertEntries p
  let q (k l : Fin 3) := (p.val k l).normSq
  have row (k : Fin 3) : d k = ∑ l, q k l := by
    simpa only [hp] using albertSquare_entry p k
  have r₀ := row 0
  have r₁ := row 1
  have r₂ := row 2
  rw [Fin.sum_univ_three] at ht
  change d 0 + d 1 + d 2 = 1 at ht
  have sqd (k : Fin 3) : q k k = d k ^ 2 := diag_normSq p k
  have symm (k l : Fin 3) : q k l = q l k := albertEntry_normSq_symm p k l
  simp only [Fin.sum_univ_three, sqd, symm 1 0, symm 2 0, symm 2 1] at r₀ r₁ r₂
  have lin (k : Fin 3) := congrArg (· * d k) ht
  have h₀₁ : q 0 1 = d 0 * d 1 := by nlinarith only [r₀, r₁, r₂, lin 0, lin 1, lin 2, ht]
  have h₀₂ : q 0 2 = d 0 * d 2 := by nlinarith only [r₀, r₁, r₂, lin 0, lin 1, lin 2, ht]
  have h₁₂ : q 1 2 = d 1 * d 2 := by nlinarith only [r₀, r₁, r₂, lin 0, lin 1, lin 2, ht]
  change q i j = d i * d j
  fin_cases i <;> fin_cases j
  all_goals first
    | exact (hij rfl).elim
    | exact h₀₁
    | exact h₀₂
    | exact h₁₂
    | exact (symm _ _).trans (h₀₁.trans (mul_comm _ _))
    | exact (symm _ _).trans (h₀₂.trans (mul_comm _ _))
    | exact (symm _ _).trans (h₁₂.trans (mul_comm _ _))

end AlmostIdempotent.N2
