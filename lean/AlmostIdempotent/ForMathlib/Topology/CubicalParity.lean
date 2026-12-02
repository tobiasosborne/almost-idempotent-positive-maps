/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Data.ZMod.Basic
public import Mathlib.Algebra.BigOperators.Group.Finset.Basic
public import Mathlib.Tactic.Abel
public import Mathlib.Tactic.Convert

/-!
# Mod-two cochains on the cubical lattice

## Implementation notes

An integer vector denotes a cubical cell by its center. Even coordinates are vertices,
and an odd coordinate denotes the edge joining its two neighbors. This encoding treats
all dimensions at once and commutes with reflection through the origin.
-/

@[expose] public section

namespace CubicalParity

variable {ι : Type*} [DecidableEq ι]

/-- Move a lattice point along one axis. -/
def shift (x : ι → ℤ) (i : ι) (a : ℤ) : ι → ℤ := x + Pi.single i a

/-- Shifting along two axes commutes. -/
private theorem shift_comm (x : ι → ℤ) (i j : ι) (a b : ℤ) :
    shift (shift x i a) j b = shift (shift x j b) i a := by
  simp [shift, add_right_comm]

/-- The codimension-one contributions in the specified direction. -/
def diff (i : ι) (f : (ι → ℤ) → ZMod 2) (x : ι → ℤ) : ZMod 2 :=
  if x i % 2 = 1 then f (shift x i 1) + f (shift x i (-1)) else 0

/-- An endpoint has no further faces along the same axis. -/
private theorem diff_self (i : ι) (f : (ι → ℤ) → ZMod 2) (x : ι → ℤ) :
    diff i (diff i f) x = 0 := by
  by_cases h : x i % 2 = 1
  · have hp : (x i + 1) % 2 ≠ 1 := by omega
    have hm : (x i + -1) % 2 ≠ 1 := by omega
    simp [diff, shift, h, hp, hm]
  · simp [diff, h]

/-- Taking faces in two distinct coordinate directions commutes. -/
private theorem diff_comm (i j : ι) (f : (ι → ℤ) → ZMod 2) (x : ι → ℤ) :
    diff i (diff j f) x = diff j (diff i f) x := by
  by_cases hij : i = j
  · subst j
    rfl
  have ho {u v : ι} (h : u ≠ v) (a : ℤ) : shift x u a v = x v := by
    simp [shift, Pi.single_eq_of_ne h.symm]
  by_cases hi : x i % 2 = 1 <;> by_cases hj : x j % 2 = 1 <;>
    simp [diff, ho hij, ho (Ne.symm hij), hi, hj]
  simp only [shift_comm x i j]
  abel

variable [Fintype ι]

/-- The mod-two cubical coboundary. -/
def coboundary (f : (ι → ℤ) → ZMod 2) (x : ι → ℤ) : ZMod 2 := ∑ i, diff i f x

/-- A constant cochain has zero coboundary. -/
theorem coboundary_const (a : ZMod 2) (x : ι → ℤ) : coboundary (fun _ ↦ a) x = 0 := by
  simp [coboundary, diff, ZModModule.add_self]

omit [Fintype ι] [DecidableEq ι] in
/-- The sum of a symmetric array with zero diagonal vanishes modulo two. -/
private theorem sum_square (s : Finset ι) (g : ι → ι → ZMod 2)
    (hs : ∀ i j, g i j = g j i) (hd : ∀ i, g i i = 0) : ∑ i ∈ s, ∑ j ∈ s, g i j = 0 := by
  classical
  induction s using Finset.induction_on with
  | empty => simp
  | @insert a s ha ih =>
    simp only [Finset.sum_insert ha, hd, zero_add, Finset.sum_add_distrib, ih, add_zero]
    rw [show (∑ j ∈ s, g a j) = ∑ j ∈ s, g j a from Finset.sum_congr rfl fun j _ ↦ hs a j,
      ZModModule.add_self]

/-- Every codimension-two face occurs twice in the iterated coboundary. -/
theorem coboundary_coboundary (f : (ι → ℤ) → ZMod 2) (x : ι → ℤ) :
    coboundary (coboundary f) x = 0 := by
  unfold coboundary
  convert sum_square Finset.univ (fun i j ↦ diff i (diff j f) x)
    (fun i j ↦ diff_comm i j f x) (fun i ↦ diff_self i f x) using 1
  apply Finset.sum_congr rfl
  intro i _
  by_cases hi : x i % 2 = 1 <;> simp [diff, hi, Finset.sum_add_distrib]

/-- A face may independently replace each edge coordinate by either endpoint. -/
def IsFace (y x : ι → ℤ) : Prop :=
  ∀ i, y i = x i ∨ x i % 2 = 1 ∧ (y i = x i + 1 ∨ y i = x i - 1)

omit [Fintype ι] [DecidableEq ι] in
/-- A cell is a face of itself. -/
theorem isFace_refl (x : ι → ℤ) : IsFace x x := fun _ ↦ Or.inl rfl

omit [Fintype ι] [DecidableEq ι] in
/-- The face relation is transitive. -/
theorem IsFace.trans {x y z : ι → ℤ} (hzy : IsFace z y) (hyx : IsFace y x) : IsFace z x := by
  intro i
  specialize hzy i
  specialize hyx i
  omega

omit [Fintype ι] in
/-- Moving from the center of an edge to either endpoint selects a face. -/
private theorem isFace_shift {x : ι → ℤ} {i : ι} (hi : x i % 2 = 1) {a : ℤ}
    (ha : a = 1 ∨ a = -1) : IsFace (shift x i a) x := by
  intro j
  by_cases hj : j = i
  · subst j
    simp [shift, hi]
    omega
  · simp [shift, Pi.single_eq_of_ne hj]

/-- The coboundary at a cell uses only values on its faces. -/
theorem coboundary_congr {f g : (ι → ℤ) → ZMod 2} {x : ι → ℤ}
    (h : ∀ y, IsFace y x → f y = g y) : coboundary f x = coboundary g x := by
  apply Finset.sum_congr rfl
  intro i _
  by_cases hi : x i % 2 = 1
  · simp [diff, hi, h _ (isFace_shift hi (.inl rfl)), h _ (isFace_shift hi (.inr rfl))]
  · simp [diff, hi]

/-- Successively cut cubical cochains by the specified sign tests and take coboundaries. -/
def index (s : ι → (ι → ℤ) → Bool) : List ι → (ι → ℤ) → ZMod 2
  | [], _ => 1
  | i :: l, x => coboundary (fun y ↦ if s i y then index s l y else 0) x

/-- The index of a cell depends only on the tests on its faces. -/
theorem index_congr {s t : ι → (ι → ℤ) → Bool} (l : List ι) {x : ι → ℤ}
    (h : ∀ i y, IsFace y x → s i y = t i y) : index s l x = index t l x := by
  induction l generalizing x with
  | nil => rfl
  | cons i l ih =>
    apply coboundary_congr
    intro y hy
    simp [h i y hy, ih (fun j z hz ↦ h j z (hz.trans hy))]

/-- Each local index is a cocycle, including the constant index in degree zero. -/
private theorem coboundary_index (s : ι → (ι → ℤ) → Bool) (l : List ι) (x : ι → ℤ) :
    coboundary (index s l) x = 0 := by
  cases l with
  | nil => exact coboundary_const 1 x
  | cons i l => exact coboundary_coboundary _ x

/-- If one test is constant on the faces, the local index vanishes. -/
theorem index_eq_zero_of_constant {s : ι → (ι → ℤ) → Bool} {i : ι} {b : Bool}
    {l : List ι} (hi : i ∈ l) {x : ι → ℤ} (h : ∀ y, IsFace y x → s i y = b) :
    index s l x = 0 := by
  induction l generalizing x with
  | nil => simp at hi
  | cons j l ih =>
    rcases List.mem_cons.mp hi with rfl | hj
    · cases b
      · exact (coboundary_congr (g := fun _ ↦ 0) fun y hy ↦ by simp [h y hy]).trans
          (coboundary_const 0 x)
      · exact (coboundary_congr (g := index s l) fun y hy ↦ by simp [h y hy]).trans
          (coboundary_index s l x)
    · apply Eq.trans (coboundary_congr (g := fun _ ↦ 0) _)
      · exact coboundary_const 0 x
      · intro y hy
        simp [ih hj (fun z hz ↦ h z (hz.trans hy))]

end CubicalParity
