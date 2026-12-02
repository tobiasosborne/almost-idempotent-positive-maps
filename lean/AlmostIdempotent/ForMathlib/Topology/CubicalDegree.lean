/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Topology.CubicalParity
public import Mathlib.Algebra.BigOperators.Fin
public import Mathlib.Data.Fintype.BigOperators
public import Mathlib.Tactic.ByContra
public import Mathlib.Tactic.Ring

/-!
# Mod-two index of the identity and of an even boundary map

## Implementation notes

The boundary calculation sums one coordinate direction at a time. Consecutive faces
cancel in pairs in the interior, and reflection identifies the two sums on opposite sides.
-/

@[expose] public section

namespace CubicalParity

variable {ι : Type*} [DecidableEq ι] [Fintype ι]

omit [Fintype ι] in
/-- A shift along a different axis fixes this coordinate. -/
private theorem shift_other (x : ι → ℤ) {i j : ι} (h : j ≠ i) (a : ℤ) :
    shift x i a j = x j := by simp [shift, Pi.single_eq_of_ne h]

omit [Fintype ι] in
/-- A shift adds its displacement to the indicated coordinate. -/
private theorem shift_same (x : ι → ℤ) (i : ι) (a : ℤ) :
    shift x i a i = x i + a := by simp [shift]

/-- Coordinate half-spaces give local index one precisely along their common crossing. -/
theorem index_identity (l : List ι) (hl : l.Nodup) (x : ι → ℤ) :
    index (fun i y ↦ decide (0 < y i)) l x = if ∀ i ∈ l, x i = 1 then 1 else 0 := by
  induction l generalizing x with
  | nil => simp [index]
  | cons i l ih =>
    obtain ⟨hi, hl⟩ := List.nodup_cons.mp hl
    simp only [index, coboundary]
    rw [Finset.sum_eq_single i]
    · have hrest (a : ℤ) : (∀ j ∈ l, shift x i a j = 1) ↔ ∀ j ∈ l, x j = 1 := by
        apply forall_congr' fun j ↦ forall_congr' fun hj ↦ ?_
        rw [shift_other x (by rintro rfl; exact hi hj)]
      simp only [diff, decide_eq_true_eq, ih hl, hrest, shift_same, List.forall_mem_cons]
      by_cases hr : ∀ j ∈ l, x j = 1
      · by_cases hi₁ : x i = 1
        · simp [hi₁]
        · rw [ite_eq_right (show ¬ (x i = 1 ∧ ∀ j ∈ l, x j = 1) from fun h ↦ hi₁ h.1)]
          simp only [ite_eq_left hr]
          split_ifs <;> first | omega | decide
      · simp [hr]
    · intro j _ hji
      by_cases hj : j ∈ l
      · by_cases hp : x j % 2 = 1
        · have hz (a : ℤ) (ha : a = 1 ∨ a = -1) : ¬ ∀ k ∈ l, shift x j a k = 1 := by
            intro h
            have := h j hj
            rw [shift_same] at this
            omega
          simp [diff, hp, ih hl, hz 1 (.inl rfl), hz (-1) (.inr rfl)]
        · simp [diff, hp]
      · have hrest (a : ℤ) : (∀ k ∈ l, shift x j a k = 1) ↔ ∀ k ∈ l, x k = 1 := by
          apply forall_congr' fun k ↦ forall_congr' fun hk ↦ ?_
          rw [shift_other x (by rintro rfl; exact hj hk)]
        simp [diff, ih hl, hrest, shift_other x hji.symm, ZModModule.add_self]
    · simp

omit [Fintype ι] in
/-- Reflection reverses the direction of a shift. -/
private theorem shift_neg (x : ι → ℤ) (i : ι) (a : ℤ) :
    shift (-x) i a = -shift x i (-a) := by
  ext j
  by_cases h : j = i
  · subst j
    simp [shift_same, add_comm]
  · simp [shift_other _ h]

/-- The cubical coboundary commutes with reflection. -/
private theorem coboundary_neg (f : (ι → ℤ) → ZMod 2) (x : ι → ℤ) :
    coboundary f (-x) = coboundary (fun y ↦ f (-y)) x := by
  apply Finset.sum_congr rfl
  intro i _
  simp [diff, shift_neg, add_comm]

/-- Reflection of a cubical sign test reflects its local index. -/
theorem index_neg (s : ι → (ι → ℤ) → Bool) (l : List ι) (x : ι → ℤ) :
    index s l (-x) = index (fun i y ↦ s i (-y)) l x := by
  induction l generalizing x with
  | nil => rfl
  | cons i l ih => simp only [index, coboundary_neg, ih]

/-- Centers of the top cells of the cube with side length `2 * N`. -/
def center {N : ℕ} (a : ι → Fin N) (i : ι) : ℤ := 2 * (a i : ℕ) + 1 - (N : ℤ)

/-- The face at the specified grid level, with the other cell coordinates fixed. -/
private def side {N : ℕ} (i : ι) (a : {j // j ≠ i} → Fin N) (k : ℕ) (j : ι) : ℤ :=
  if h : j = i then 2 * (k : ℤ) - N else 2 * (a ⟨j, h⟩ : ℕ) + 1 - (N : ℤ)

omit [Fintype ι] in
/-- Reflection exchanges the upper and lower sides of the cube. -/
private theorem side_neg {N : ℕ} (i : ι) (a : {j // j ≠ i} → Fin N) :
    side i a N = -side i (fun j ↦ (a j).rev) 0 := by
  ext j
  by_cases h : j = i
  · simp [side, h, two_mul]
  · simp only [side, h, dite_false, Pi.neg_apply, Fin.val_rev]
    have := (a ⟨j, h⟩).isLt
    omega

/-- Summing face pairs along a row leaves just its two endpoints. -/
private theorem telescope (N : ℕ) (g : ℕ → ZMod 2) :
    ∑ a : Fin N, (g (a.val + 1) + g a.val) = g N + g 0 := by
  induction N with
  | zero => simp [ZModModule.add_self]
  | succ N ih =>
    rw [Fin.sum_univ_castSucc]
    simp only [Fin.val_castSucc, Fin.val_last, ih]
    rw [show g N + g 0 + (g (N + 1) + g N) = g (N + 1) + g 0 + (g N + g N) by abel,
      ZModModule.add_self, add_zero]

omit [Fintype ι] in
/-- Shifting a top cell by a unit step picks the face at the corresponding grid level. -/
private theorem shift_center {N : ℕ} (i : ι) (a : ι → Fin N) (k : ℕ) (z : ℤ)
    (hz : 2 * (k : ℤ) = 2 * ((a i : ℕ) : ℤ) + 1 + z) :
    shift (center a) i z = side i (fun j ↦ a j) k := by
  ext j
  by_cases h : j = i
  · subst j
    simp [shift_same, center, side]
    omega
  · simp [shift_other _ h, side, center, h]

/-- A cochain that agrees on antipodal boundary cells has total coboundary zero. -/
theorem sum_coboundary_of_even_boundary (N : ℕ) (hN : Even N) (f : (ι → ℤ) → ZMod 2)
    (hf : ∀ x : ι → ℤ, (∀ j, |x j| ≤ N) → (∃ i, x i = N) → f x = f (-x)) :
    ∑ a : ι → Fin N, coboundary f (center a) = 0 := by
  unfold coboundary
  rw [Finset.sum_comm]
  apply Finset.sum_eq_zero
  intro i _
  have hd (a : ι → Fin N) : diff i f (center a) =
      f (side i (fun j ↦ a j) ((a i).val + 1)) + f (side i (fun j ↦ a j) (a i).val) := by
    have hc : center a i % 2 = 1 := by
      obtain ⟨c, hc⟩ := hN
      simp only [center, hc, Nat.cast_add]
      omega
    simp only [diff, hc, ite_true]
    rw [shift_center i a ((a i).val + 1) 1 (by push_cast; ring),
      shift_center i a (a i).val (-1) (by ring)]
  simp_rw [hd]
  let e := Equiv.funSplitAt i (Fin N)
  let g (p : Fin N × ({j // j ≠ i} → Fin N)) :=
    f (side i p.2 (p.1.val + 1)) + f (side i p.2 p.1.val)
  change ∑ a, g (e a) = 0
  rw [e.sum_comp, Fintype.sum_prod_type_right]
  have htel (a : {j // j ≠ i} → Fin N) : ∑ k, g (k, a) =
      f (side i a N) + f (side i a 0) := telescope N (fun k ↦ f (side i a k))
  simp only [htel, Finset.sum_add_distrib]
  let r : ({j // j ≠ i} → Fin N) ≃ ({j // j ≠ i} → Fin N) :=
    Equiv.piCongrRight fun _ ↦ Fin.revPerm
  have he (a : {j // j ≠ i} → Fin N) : f (side i a N) = f (side i (r a) 0) := by
    have hh : ∀ j, |side i a N j| ≤ N := by
      intro j
      by_cases hj : j = i
      · simp [side, hj, two_mul]
      · simp only [side, hj, dite_false, abs_le]
        have := (a ⟨j, hj⟩).isLt
        omega
    rw [hf _ hh ⟨i, by simp [side, two_mul]⟩, side_neg, neg_neg]
    rfl
  simp_rw [he]
  exact (congrArg (· + ∑ a, f (side i a 0)) (r.sum_comp (fun a ↦ f (side i a 0)))).trans
    (ZModModule.add_self _)

/-- A labeling which is even on the boundary of a box cannot have the same local
indices as the coordinate half-spaces on every top cell. -/
theorem exists_index_ne_of_even_boundary [Nonempty ι] (m : ℕ) (hm : 0 < m)
    (s : ι → (ι → ℤ) → Bool)
    (hs : ∀ i x, (∀ j, |x j| ≤ 2 * (m : ℤ)) → (∃ j, x j = 2 * (m : ℤ)) →
      s i x = s i (-x)) :
    ∃ a : ι → Fin (2 * m), index s Finset.univ.toList (center a) ≠
      index (fun i y ↦ decide (0 < y i)) Finset.univ.toList (center a) := by
  classical
  by_contra! h
  let l := (Finset.univ : Finset ι).toList
  have hall (j : ι) : j ∈ l := by simp [l]
  have hzero : ∑ a : ι → Fin (2 * m), index s l (center a) = 0 := by
    cases he : l with
    | nil =>
      have := hall (Classical.arbitrary ι)
      simp [he] at this
    | cons i t =>
      apply sum_coboundary_of_even_boundary _ (even_two_mul _)
      intro x hx hxe
      obtain ⟨k, hk⟩ := hxe
      push_cast at hx hk
      have hb (y : ι → ℤ) (hy : IsFace y x) : ∀ j, |y j| ≤ 2 * (m : ℤ) := by
        intro j
        have := hy j
        have hj := abs_le.mp (hx j)
        rw [abs_le]
        omega
      have heq (y : ι → ℤ) (hy : IsFace y x) : y k = 2 * (m : ℤ) := by
        specialize hy k
        omega
      have heven (j : ι) (y : ι → ℤ) (hy : IsFace y x) : s j y = s j (-y) :=
        hs j y (hb y hy) ⟨k, heq y hy⟩
      simp only [← heven i x (isFace_refl x), index_neg]
      rw [index_congr t heven]
  let a₀ : ι → Fin (2 * m) := fun _ ↦ ⟨m, by omega⟩
  have heq (a : ι → Fin (2 * m)) : (∀ i ∈ l, center a i = 1) ↔ a = a₀ := by
    constructor
    · intro ha
      funext i
      apply Fin.ext
      have := ha i (hall i)
      simp only [center, Nat.cast_mul, Nat.cast_ofNat] at this
      change (a i).val = m
      omega
    · rintro rfl i _
      simp [a₀, center]
  change ∀ a, index s l (center a) = _ at h
  have hval (a : ι → Fin (2 * m)) : index s l (center a) = if a = a₀ then 1 else 0 := by
    rw [h a, index_identity l (Finset.nodup_toList _)]
    simp only [heq]
  simp [hval] at hzero

end CubicalParity
