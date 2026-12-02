/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.JBAlgebra
public import Mathlib.Analysis.Normed.Group.Constructions
public import Mathlib.Analysis.Real.Sqrt

/-!
# Products of unital JB algebras

## Implementation notes

The binary and finite dependent product instances use the existing sup norm, including on an
empty index type (HOS 3.1.4).
-/

@[expose] public section

noncomputable section

namespace AlmostIdempotent.UnitalJBAlgebra

/-- Binary sup product of JB-algebras (HOS 3.1.4). -/
instance prod (A B : Type*) [UnitalJBAlgebra A] [UnitalJBAlgebra B] : UnitalJBAlgebra (A × B) :=
  .ofLaws {
    toCompleteSpace := inferInstance
    mul_comm := mul_comm
    mul_add := mul_add
    mul_smul := mul_smul_comm
    one_mul := one_mul
    jordan_identity := fun x y => Prod.ext (IsJordan.lmul_comm_rmul_rmul x.1 y.1)
      (IsJordan.lmul_comm_rmul_rmul x.2 y.2)
    norm_mul_le := fun x y => by
      apply max_le
      · exact (IsJBNorm.norm_mul_le _ _).trans (mul_le_mul (le_max_left ..) (le_max_left ..)
          (norm_nonneg _) (norm_nonneg _))
      · exact (IsJBNorm.norm_mul_le _ _).trans (mul_le_mul (le_max_right ..) (le_max_right ..)
          (norm_nonneg _) (norm_nonneg _))
    norm_sq := fun x => by
      change max ‖x.1 * x.1‖ ‖x.2 * x.2‖ = max ‖x.1‖ ‖x.2‖ ^ 2
      rw [IsJBNorm.norm_sq, IsJBNorm.norm_sq]
      rcases le_total ‖x.1‖ ‖x.2‖ with h | h
      · rw [max_eq_right h, max_eq_right (pow_le_pow_left₀ (norm_nonneg _) h _)]
      · rw [max_eq_left h, max_eq_left (pow_le_pow_left₀ (norm_nonneg _) h _)]
    norm_sq_le := fun x y => max_le_max (IsJBNorm.norm_sq_le x.1 y.1)
      (IsJBNorm.norm_sq_le x.2 y.2) }

/-- Supremum of the coordinate square norms (HOS 3.1.4), including the empty supremum. -/
theorem pi_norm_sq {ι : Type*} [Fintype ι] {A : ι → Type*} [∀ i, UnitalJBAlgebra (A i)]
    (x : ∀ i, A i) : ‖x * x‖ = ‖x‖ ^ 2 := by
  apply le_antisymm
  · apply (pi_norm_le_iff_of_nonneg (sq_nonneg _)).2
    intro i
    exact (IsJBNorm.norm_sq (x i)).le.trans
      (pow_le_pow_left₀ (norm_nonneg _) (norm_le_pi_norm x i) 2)
  · rw [← Real.sq_sqrt (norm_nonneg (x * x))]
    apply pow_le_pow_left₀ (norm_nonneg _)
    apply (pi_norm_le_iff_of_nonneg (Real.sqrt_nonneg _)).2
    intro i
    apply (Real.le_sqrt (norm_nonneg _) (norm_nonneg _)).2
    exact (IsJBNorm.norm_sq (x i)).symm.le.trans (norm_le_pi_norm (x * x) i)

/-- Finite dependent sup product of JB-algebras (HOS 3.1.4). -/
instance pi {ι : Type*} [Fintype ι] (A : ι → Type*) [∀ i, UnitalJBAlgebra (A i)] :
    UnitalJBAlgebra (∀ i, A i) := .ofLaws {
  toCompleteSpace := inferInstance
  mul_comm := mul_comm
  mul_add := mul_add
  mul_smul := mul_smul_comm
  one_mul := one_mul
  jordan_identity := fun x y => funext fun i => IsJordan.lmul_comm_rmul_rmul (x i) (y i)
  norm_mul_le := fun x y =>
    (pi_norm_le_iff_of_nonneg (mul_nonneg (norm_nonneg _) (norm_nonneg _))).2
    fun i => (IsJBNorm.norm_mul_le (x i) (y i)).trans <|
      mul_le_mul (norm_le_pi_norm x i) (norm_le_pi_norm y i) (norm_nonneg _) (norm_nonneg _)
  norm_sq := pi_norm_sq
  norm_sq_le := fun x y => (pi_norm_le_iff_of_nonneg (norm_nonneg _)).2 fun i =>
    (IsJBNorm.norm_sq_le (x i) (y i)).trans (norm_le_pi_norm (x * x + y * y) i) }

/-- The square cone of a binary JB product is coordinatewise, HOS 3.3.3. -/
theorem prod_isSquare_iff {A B : Type*} [UnitalJBAlgebra A] [UnitalJBAlgebra B] (x : A × B) :
    IsSquare x ↔ IsSquare x.1 ∧ IsSquare x.2 := by
  constructor
  · rintro ⟨y, rfl⟩
    exact ⟨⟨y.1, rfl⟩, ⟨y.2, rfl⟩⟩
  · rintro ⟨⟨a, ha⟩, ⟨b, hb⟩⟩
    exact ⟨(a, b), Prod.ext ha hb⟩

/-- Coordinatewise square test for a dependent product, HOS 3.3.3. -/
theorem pi_isSquare_iff {ι : Type*} {A : ι → Type*} [∀ i, UnitalJBAlgebra (A i)]
    (x : ∀ i, A i) : IsSquare x ↔ ∀ i, IsSquare (x i) := by
  constructor
  · rintro ⟨y, rfl⟩ i
    exact ⟨y i, rfl⟩
  · intro hx
    exact ⟨fun i => (hx i).choose, funext fun i => (hx i).choose_spec⟩

example (A : Fin 0 → Type*) [∀ i, UnitalJBAlgebra (A i)] : UnitalJBAlgebra (∀ i, A i) :=
  inferInstance
example (A : Fin 0 → Type*) [∀ i, UnitalJBAlgebra (A i)] : (1 : ∀ i, A i) = 0 :=
  Subsingleton.elim _ _

end AlmostIdempotent.UnitalJBAlgebra
