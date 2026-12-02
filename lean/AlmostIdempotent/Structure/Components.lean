/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Column
public import AlmostIdempotent.Resets.Bijective

/-!
# Block induction with a reset at each enlargement (t2-effective QED)

The old map need not preserve its old frame after a reset.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- B-reset on a nonempty support restores the common induction tolerance. -/
theorem resetCorner {S : Finset (Fin r)} (hs : S.Nonempty) {s : ModelSpec} {δ : ℝ}
    (hv : Recognized d S s δ) (hδ : 0 ≤ δ) (hτ : δ ≤ tau) : Recognized d S s (t h) := by
  obtain ⟨v, hvi⟩ := hv
  obtain ⟨w, hw, _⟩ := bijectiveReset (cornerAlgebra d S hs).1 s v hvi
    (hτ.trans diagonalTolerance.2.2.1) hδ
  have hD : 0 ≤ cornerD := by
    unfold cornerD cornerFactor modFactor resetBound
    positivity
  have hle : resetConstB * (cornerD * h) ≤ t h := by
    rw [t, mul_assoc]
    exact mul_le_mul_of_nonneg_right ((le_max_right _ _).trans (le_max_right _ _))
      (mul_nonneg hD d.nonneg)
  exact ⟨w, hw.map_unit, fun x ↦ (mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg x)).trans
    (hw.norm_ge x), fun x ↦ (hw.norm_le x).trans (by gcongr),
    fun x y ↦ (hw.map_mul x y).trans (by gcongr)⟩

/-- Keeping two distinguished vertices fixes the coefficient field throughout the induction. -/
private theorem matrixClique (hm : d.Maximal) (S : Finset (Fin r)) (hc : Clique d S)
    (hs : 3 ≤ S.card) {a b : Fin r} (ha : a ∈ S) (hb : b ∈ S) (hab : a ≠ b) :
    Recognized d S (matrixSpec (d.mixedDim {a} {b}) S.card) (t h) := by
  classical
  by_cases h3 : S.card = 3
  · have H := tripleModel d hm S hc h3 ha hb hab
    rw [h3]
    exact resetCorner d ⟨a, ha⟩ H
      (mul_nonneg (by norm_num [triangleTest]) (cornerScalesNonneg d).2.2)
      (cornerInputBounds d).2.1
  obtain ⟨j, hj, hj'⟩ : ∃ j ∈ S, j ∉ ({a, b} : Finset _) := by
    by_contra! h
    have H := Finset.card_le_card h
    simp [hab] at H
    omega
  have hja : a ≠ j := by rintro rfl; simp at hj'
  have hjb : b ≠ j := by rintro rfl; simp at hj'
  have hc' : Clique d (S.erase j) := fun i hi k hk ↦ hc i (Finset.mem_of_mem_erase hi)
    k (Finset.mem_of_mem_erase hk)
  have he := Finset.card_erase_of_mem hj
  have hsz : 3 ≤ (S.erase j).card := by omega
  have ha' := Finset.mem_erase.mpr ⟨hja, ha⟩
  have hb' := Finset.mem_erase.mpr ⟨hjb, hb⟩
  have old := matrixClique hm (S.erase j) hc' hsz ha' hb' hab
  have hI := Finset.insert_erase hj
  have H := extendBlock d hm (S.erase j) (Finset.notMem_erase j S) (by rwa [hI]) hsz ha' hb' hab old
  rw [hI, show (S.erase j).card + 1 = S.card by omega] at H
  obtain ⟨ht, hg, _⟩ := cornerScalesNonneg d
  exact resetCorner d ⟨a, ha⟩ H (by unfold columnTest columnFactor certM tableCost; positivity)
    (cornerInputBounds d).2.2.1
termination_by S.card
decreasing_by omega

/-- Recognize any nonempty clique by induction on its cardinality (t2-blocks QED;
t2-effective 5–8). -/
theorem componentModel (hm : d.Maximal) (S : Finset (Fin r)) (hs : S.Nonempty)
    (hc : Clique d S) : ∃ s : ModelSpec, Recognized d S s (t h) := by
  classical
  by_cases h1 : S.card = 1
  · obtain ⟨i, rfl⟩ := Finset.card_eq_one.mp h1
    have hD : 0 ≤ cornerD := by
      have hR : 0 ≤ resetBound := (by norm_num : (0 : ℝ) ≤ 1).trans (le_max_left _ _)
      unfold cornerD cornerFactor modFactor
      positivity
    have ht : cornerD * h ≤ t h := by
      rw [t, mul_assoc]
      exact le_mul_of_one_le_left (mul_nonneg hD d.nonneg) (le_max_left _ _)
    exact ⟨_, resetCorner d hs (singletonModel d hm i) (mul_nonneg hD d.nonneg)
      (ht.trans (cornerInputBounds d).2.2.2.2)⟩
  by_cases h2 : S.card = 2
  · obtain ⟨i, j, hij, rfl⟩ := Finset.card_eq_two.mp h2
    exact ⟨_, resetCorner d hs (pairModel d hm hij (hc i (by simp) j (by simp)))
      (mul_nonneg (by norm_num [spinTest]) (cornerScalesNonneg d).2.1) (cornerInputBounds d).1⟩
  have hpos := hs.card_pos
  obtain ⟨a, b, ha, hb, hab⟩ := Finset.one_lt_card_iff.mp (show 1 < S.card by omega)
  exact ⟨_, matrixClique d hm S hc (by omega) ha hb hab⟩

end AlmostIdempotent.N2
