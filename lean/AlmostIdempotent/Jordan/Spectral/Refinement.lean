/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Frame
public import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# Refinement of idempotents

## Implementation notes

Splitting a proper subprojection decreases the dimension of each resulting one-space.
-/

@[expose] public section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [RealJordanAlgebra A]

/-- The eigenvector equation at eigenvalue one. -/
theorem mem_peirceOneSpace {p x : A} : x ∈ peirceSpace p 1 ↔ p * x = x := by
  simp

/-- The eigenvector equation at eigenvalue zero. -/
theorem mem_peirceZeroSpace {p x : A} : x ∈ peirceSpace p 0 ↔ p * x = 0 := by
  simp

/-- The one-space of a subprojection lies in the larger one-space. -/
theorem peirceSpace_mono {p q : A} (hq : IsIdempotentElem q) (hpq : p * q = q) :
    peirceSpace q 1 ≤ peirceSpace p 1 := by
  intro x hx
  have hz : p - q ∈ peirceSpace q 0 := mem_peirceZeroSpace.mpr (by
    rw [mul_sub, mul_comm q p, hpq, hq.eq, sub_self])
  have h := mul_eq_zero_of_mem_peirceSpace hq hz hx
  rw [sub_mul, sub_eq_zero, mem_peirceOneSpace.mp hx] at h
  exact mem_peirceOneSpace.mpr h

/-- Descending to a proper subprojection strictly decreases its one-space. -/
private theorem peirceSpace_strict {p q : A} (hp : IsIdempotentElem p) (hq : IsIdempotentElem q)
    (hpq : p * q = q) (hne : q ≠ p) : peirceSpace q 1 < peirceSpace p 1 := by
  refine lt_of_le_not_ge (peirceSpace_mono hq hpq) fun h ↦ hne ?_
  exact hpq.symm.trans ((mul_comm p q).trans
    (mem_peirceOneSpace.mp (h (mem_peirceOneSpace.mpr hp.eq))))

/-- Elements supported on orthogonal idempotents annihilate each other. -/
theorem mul_eq_zero_of_orthogonal_support {p q x y : A} (hp : IsIdempotentElem p)
    (hq : IsIdempotentElem q) (hpq : p * q = 0)
    (hx : x ∈ peirceSpace p 1) (hy : y ∈ peirceSpace q 1) : x * y = 0 := by
  have hpy := mul_eq_zero_of_mem_peirceSpace hq (mem_peirceZeroSpace.mpr
    ((mul_comm q p).trans hpq)) hy
  rw [mul_comm]
  exact mul_eq_zero_of_mem_peirceSpace hp (mem_peirceZeroSpace.mpr hpy) hx

/-- Every idempotent is a finite orthogonal sum of minimal idempotents in its one-space. -/
theorem exists_minimal_pieces [FiniteDimensional ℝ A] (p : A) (hp : IsIdempotentElem p) :
    ∃ s : Finset A, ∑ x ∈ s, x = p ∧ (∀ x ∈ s, IsMinimalIdempotent x ∧ x ∈ peirceSpace p 1) ∧
      (s : Set A).Pairwise (fun x y ↦ x * y = 0) := by
  classical
  by_cases hz : p = 0
  · exact ⟨∅, by simp [hz], by simp, by simp⟩
  by_cases hm : IsMinimalIdempotent p
  · exact ⟨{p}, by simp, by simpa using And.intro hm (mem_peirceOneSpace.mpr hp.eq), by simp⟩
  obtain ⟨q, hq, hpq, hq₀, hqp⟩ : ∃ q, IsIdempotentElem q ∧ p * q = q ∧ q ≠ 0 ∧ q ≠ p := by
    simpa [IsMinimalIdempotent, hp, hz, not_or] using hm
  let r := p - q
  have hr : IsIdempotentElem r := by
    change (p - q) * (p - q) = p - q
    rw [sub_mul, mul_sub, mul_sub, hp.eq, hpq, mul_comm q p, hpq, hq.eq, sub_self, sub_zero]
  have hpr : p * r = r := by simp [r, mul_sub, hp.eq, hpq]
  have hqr : q * r = 0 := by simp [r, mul_sub, mul_comm q p, hpq, hq.eq]
  have hrp : r ≠ p := by simpa [r] using hq₀
  obtain ⟨s, hs, hsm, hso⟩ := exists_minimal_pieces q hq
  obtain ⟨t, ht, htm, hto⟩ := exists_minimal_pieces r hr
  have hcross : ∀ x ∈ s, ∀ y ∈ t, x * y = 0 := fun x hx y hy ↦
    mul_eq_zero_of_orthogonal_support hq hr hqr (hsm x hx).2 (htm y hy).2
  have hd : Disjoint s t := Finset.disjoint_left.mpr fun _ hx hy ↦
    (hsm _ hx).1.2.1 ((hsm _ hx).1.1.eq.symm.trans (hcross _ hx _ hy))
  refine ⟨s ∪ t, by rw [Finset.sum_union hd, hs, ht]; dsimp [r]; abel, ?_, ?_⟩
  · intro x hx
    rcases Finset.mem_union.mp hx with hx | hx
    · exact ⟨(hsm _ hx).1, peirceSpace_mono hq hpq (hsm _ hx).2⟩
    · exact ⟨(htm _ hx).1, peirceSpace_mono hr hpr (htm _ hx).2⟩
  · intro x hx y hy hne
    rcases Finset.mem_union.mp hx with hx | hx <;> rcases Finset.mem_union.mp hy with hy | hy
    · exact hso hx hy hne
    · exact hcross _ hx _ hy
    · exact (mul_comm _ _).trans (hcross _ hy _ hx)
    · exact hto hx hy hne
termination_by Module.finrank ℝ (peirceSpace p 1)
decreasing_by
  · exact Submodule.finrank_lt_finrank_of_lt (peirceSpace_strict hp hq hpq hqp)
  · exact Submodule.finrank_lt_finrank_of_lt (peirceSpace_strict hp hr hpr hrp)

end AlmostIdempotent.RealJordanAlgebra
