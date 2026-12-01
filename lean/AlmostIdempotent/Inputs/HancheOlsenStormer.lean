/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Ambient.Defs
public import AlmostIdempotent.Jordan.Models.Model

/-!
# Exceptional and rank-two Jordan algebras

## Implementation notes
The classification input below is its finite concrete rank-at-most-two consequence.
-/

@[expose] public section

namespace AlmostIdempotent.Inputs

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
/-- HOS Corollary 2.8.5, `refs/hos/hos-book.pdf`, exceptional Albert algebra:
even a nonunital embedding into an associative symmetrization is impossible. -/
theorem albertExceptional {A : Type*} [Ring A] [Algebra ℝ A] (u : Albert →ₗ[ℝ] A)
    (hu : ∀ x y, u (x * y) = (2⁻¹ : ℝ) • (u x * u y + u y * u x)) :
    ¬ Function.Injective u := by
  sorry

/-- Three nonzero orthogonal projections in a concrete Jordan subspace, `s-spin` ⟨1⟩5. -/
def HasThree (C : Submodule ℝ (selfAdjoint (E →L[ℂ] E))) :=
  ∃ q : Fin 3 → selfAdjoint (E →L[ℂ] E), (∀ i, q i ∈ C ∧ q i ≠ 0 ∧ jordanMul (q i) (q i) = q i) ∧
    ∀ i j, i ≠ j → (q i : E →L[ℂ] E) * q j = 0

/-- A minimal nonzero projection of C, HOS §2.9. -/
def MinimalIn (C : Submodule ℝ (selfAdjoint (E →L[ℂ] E))) (p : selfAdjoint (E →L[ℂ] E)) :=
  p ∈ C ∧ p ≠ 0 ∧ jordanMul p p = p ∧
  ∀ q ∈ C, jordanMul q q = q → q ≤ p → q = 0 ∨ q = p

/-- Simplicity expressed in terms of Jordan ideals of a concrete subspace. -/
def SimpleIn (C : Submodule ℝ (selfAdjoint (E →L[ℂ] E))) :=
  ∀ I : Submodule ℝ (selfAdjoint (E →L[ℂ] E)), I ≤ C →
    (∀ x ∈ C, ∀ y ∈ I, jordanMul x y ∈ I) → I = ⊥ ∨ I = C

/-- HOS Theorem 2.9.6, `refs/hos/hos-book.pdf`, rank-at-most-two consequence of the
simple decomposition and frames. Rank-one simple factors are scalar. -/
theorem twoMinimalOfNoThree (C : Submodule ℝ (selfAdjoint (E →L[ℂ] E))) (h₁ : 1 ∈ C)
    (hm : ∀ x ∈ C, ∀ y ∈ C, jordanMul x y ∈ C) (h₂ : ¬ HasThree C)
    (hd : 2 < Module.finrank ℝ C) :
    SimpleIn C ∧ ∃ p q, MinimalIn C p ∧ MinimalIn C q ∧ p + q = 1 := by
  sorry

/-- HOS Theorem 2.9.8, `refs/hos/hos-book.pdf`, specialized to a concrete simple algebra
with two minimal projections summing to its unit. -/
theorem spinOfTwoMinimal (C : Submodule ℝ (selfAdjoint (E →L[ℂ] E))) (h₁ : 1 ∈ C)
    (hm : ∀ x ∈ C, ∀ y ∈ C, jordanMul x y ∈ C) (hs : SimpleIn C)
    (hp : ∃ p q, MinimalIn C p ∧ MinimalIn C q ∧ p + q = 1)
    {m : ℕ} (hd : Module.finrank ℝ C = m + 1) :
    ∃ j : SpinFactor m ≃ₗ[ℝ] C, ((j 1 : C) : selfAdjoint (E →L[ℂ] E)) = 1 ∧
      ∀ a b, ((j (a * b) : C) : selfAdjoint (E →L[ℂ] E)) = jordanMul (j a) (j b) := by
  sorry

/-- HOS Thms 2.9.6 and 2.9.8, `refs/hos/hos-book.pdf`, combined concrete consequence:
a unital formally real algebra of dimension m+1 > 2 and rank at most two is spin. -/
theorem concreteRankTwo (C : Submodule ℝ (selfAdjoint (E →L[ℂ] E))) (h₁ : 1 ∈ C)
    (hm : ∀ x ∈ C, ∀ y ∈ C, jordanMul x y ∈ C) (h₂ : ¬ HasThree C)
    {m : ℕ} (h : 2 ≤ m) (hd : Module.finrank ℝ C = m + 1) :
    ∃ j : SpinFactor m ≃ₗ[ℝ] C, ((j 1 : C) : selfAdjoint (E →L[ℂ] E)) = 1 ∧
      ∀ a b, ((j (a * b) : C) : selfAdjoint (E →L[ℂ] E)) = jordanMul (j a) (j b) := by
  obtain ⟨hs, hp⟩ := twoMinimalOfNoThree C h₁ hm h₂ (by omega)
  exact spinOfTwoMinimal C h₁ hm hs hp hd

end AlmostIdempotent.Inputs
