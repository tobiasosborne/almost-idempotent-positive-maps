/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Replay.IntegerTable
public import Mathlib.Data.Finset.Sort
import Mathlib.Tactic.NormNum

/-!
# Restriction to five old vertices and the new vertex

The order embedding preserves the two anchors and the new vertex. The product coefficient
formula reads only the endpoints of its input entries, so no support is lost on restriction.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Relabel the two vertices of an entry by an increasing embedding. -/
def entryRelabel {r n k : ℕ} (f : Fin (r + 1) ↪o Fin (n + 1)) : Entry r k ↪ Entry n k where
  toFun a := ⟨(f a.val.1, f a.val.2.1, a.val.2.2), by
    rcases a.property with h | ⟨h, hf⟩
    · exact Or.inl (f.strictMono h)
    · exact Or.inr ⟨congrArg f h, hf⟩⟩
  inj' := by
    intro a b h
    apply Subtype.ext
    have h' := congrArg Subtype.val h
    exact Prod.ext (f.injective (congrArg Prod.fst h'))
      (Prod.ext (f.injective (congrArg (fun x ↦ x.2.1) h'))
        (congrArg (fun x ↦ x.2.2) h'))

/-- Entries whose endpoints lie in the range of the embedding are relabelled entries. -/
theorem mem_range_entryRelabel {r n k : ℕ} (f : Fin (r + 1) ↪o Fin (n + 1)) (a : Entry n k)
    (hi : a.val.1 ∈ Set.range f) (hj : a.val.2.1 ∈ Set.range f) :
    a ∈ Set.range (entryRelabel f : Entry r k → Entry n k) := by
  obtain ⟨i, hi⟩ := hi
  obtain ⟨j, hj⟩ := hj
  refine ⟨⟨(i, j, a.val.2.2), ?_⟩, ?_⟩
  · rcases a.property with h | ⟨h, h₀⟩
    · exact Or.inl (f.lt_iff_lt.mp (hi.trans_lt (h.trans_le hj.symm.le)))
    · exact Or.inr ⟨f.injective (hi.trans (h.trans hj.symm)), h₀⟩
  · apply Subtype.ext
    exact Prod.ext hi (Prod.ext hj rfl)

/-- Relabelling preserves the exact table constants. -/
theorem tableCoeff_relabel {r n k : ℕ} (f : Fin (r + 1) ↪o Fin (n + 1)) (a b z : Entry r k) :
    tableCoeff (entryRelabel f a) (entryRelabel f b) (entryRelabel f z) = tableCoeff a b z := by
  rw [← integerCoeff_cast, ← integerCoeff_cast]
  simp [integerCoeff, integerMul, integerEntry, entryRelabel, Fin.val_inj,
    f.injective.eq_iff]

/-- A coefficient with a row or column outside the chosen subframe vanishes. -/
theorem tableCoeff_zero_off_frame {r n k : ℕ} (f : Fin (r + 1) ↪o Fin (n + 1))
    (a b : Entry r k) (z : Entry n k)
    (hz : z ∉ Set.range (entryRelabel f : Entry r k → Entry n k)) :
    tableCoeff (entryRelabel f a) (entryRelabel f b) z = 0 := by
  rw [← integerCoeff_cast]
  have h (x : Fin (n + 1)) (hx : x ∉ Set.range f) (y : Fin (r + 1)) : x.val ≠ (f y).val :=
    fun h ↦ hx ⟨y, Fin.ext h.symm⟩
  by_cases hi : z.val.1 ∈ Set.range f
  · have hj : z.val.2.1 ∉ Set.range f := fun hj ↦ hz (mem_range_entryRelabel f z hi hj)
    unfold integerCoeff
    dsimp only [integerMul, integerEntry, Entry.label, entryRelabel, Function.Embedding.coeFn_mk]
    simp only [h _ hj, and_false, false_and, ite_false, mul_zero,
      ite_self, add_zero]
    split <;> simp
  · unfold integerCoeff
    dsimp only [integerMul, Entry.label, entryRelabel, Function.Embedding.coeFn_mk]
    simp only [h _ hi, ite_false, add_zero]
    split <;> simp

/-- The full residual agrees with the residual computed in the subframe. -/
theorem pairError_relabel {r n k : ℕ} (f : Fin (r + 1) ↪o Fin (n + 1))
    (m : Product A) (V : Entry n k → A) (a b : Entry r k) :
    pairError m (V ∘ entryRelabel f) a b = pairError m V (entryRelabel f a) (entryRelabel f b) := by
  classical
  unfold pairError
  congr 1
  let F : Entry r k ↪ Entry n k := entryRelabel f
  rw [← Finset.sum_subset (Finset.subset_univ (Finset.univ.map F))]
  · rw [Finset.sum_map]
    simp only [F, Function.comp_apply, tableCoeff_relabel]
  · intro z _ hnot
    have hz : z ∉ Set.range (F : Entry r k → Entry n k) := by
      simpa only [Finset.mem_map, Finset.mem_univ, true_and, Set.mem_range] using hnot
    rw [tableCoeff_zero_off_frame f a b z hz, zero_smul]

/-- An inequality to the old rank is preserved when the new vertex maps to the new vertex. -/
private theorem old_iff {n : ℕ} (f : Fin 6 ↪o Fin (n + 1)) (hf : f 5 = Fin.last n)
    (i : Fin 6) : (f i).val < n ↔ i.val < 5 := by
  change f i < Fin.last n ↔ i < (5 : Fin 6)
  rw [← hf, f.lt_iff_lt]

/-- Equalities to the old anchors and the new vertex are preserved. -/
private theorem anchor_iff {n : ℕ} (f : Fin 6 ↪o Fin (n + 1)) (i j : Fin 6) :
    (f i).val = (f j).val ↔ i.val = j.val := by
  simp only [Fin.val_inj, f.injective.eq_iff]

/-- Relabelling also preserves exactly the products used at zero cost. -/
theorem exactSeed_relabel {n k : ℕ} (f : Fin 6 ↪o Fin (n + 1))
    (h₀ : (f 0).val = 0) (h₁ : (f 1).val = 1) (hf : f 5 = Fin.last n) (a b : Entry 5 k) :
    ExactSeed (entryRelabel f a) (entryRelabel f b) ↔ ExactSeed a b := by
  have hn' : (f 5).val = n := by simp [hf]
  have e₀ (i : Fin 6) : (f i).val = 0 ↔ i.val = 0 := by
    simpa only [h₀, Fin.val_zero] using anchor_iff f i 0
  have e₁ (i : Fin 6) : (f i).val = 1 ↔ i.val = 1 := by
    simpa only [h₁, Fin.val_one] using anchor_iff f i 1
  have e₅ (i : Fin 6) : (f i).val = n ↔ i.val = 5 := by
    simpa only [hn', show (5 : Fin 6).val = 5 from rfl] using anchor_iff f i 5
  simp only [ExactSeed, entryRelabel, Function.Embedding.coeFn_mk, e₀, e₁, e₅]

/-- Relabelling preserves all initial seeds when it respects the distinguished vertices. -/
theorem seed_relabel {n k : ℕ} (f : Fin 6 ↪o Fin (n + 1))
    (h₀ : (f 0).val = 0) (h₁ : (f 1).val = 1) (hf : f 5 = Fin.last n) (a b : Entry 5 k) :
    Seed (entryRelabel f a) (entryRelabel f b) ↔ Seed a b := by
  have hn' : (f 5).val = n := by simp [hf]
  have e₀ (i : Fin 6) : (f i).val = 0 ↔ i.val = 0 := by
    simpa only [h₀, Fin.val_zero] using anchor_iff f i 0
  have e₅ (i : Fin 6) : (f i).val = n ↔ i.val = 5 := by
    simpa only [hn', show (5 : Fin 6).val = 5 from rfl] using anchor_iff f i 5
  unfold Seed
  rw [exactSeed_relabel f h₀ h₁ hf]
  simp only [entryRelabel, Function.Embedding.coeFn_mk, e₀, e₅, old_iff f hf]

/-- Pad a set of at most six vertices containing the anchors and new vertex to a six-vertex
subframe, and order its vertices increasingly. -/
theorem exists_subframe {n : ℕ} (hn : 5 ≤ n) (S : Finset (Fin (n + 1)))
    (hs : S.card ≤ 6) (h₀ : (0 : Fin (n + 1)) ∈ S) (h₁ : (1 : Fin (n + 1)) ∈ S)
    (hlast : Fin.last n ∈ S) :
    ∃ f : Fin 6 ↪o Fin (n + 1), (f 0).val = 0 ∧ (f 1).val = 1 ∧ f 5 = Fin.last n ∧
      ∀ i ∈ S, i ∈ Set.range f := by
  classical
  obtain ⟨T, hST, _, hT⟩ := Finset.exists_subsuperset_card_eq
    (Finset.subset_univ S) hs (by simpa using Nat.succ_le_succ hn)
  let f := T.orderEmbOfFin hT
  have hr (i : Fin (n + 1)) (hi : i ∈ S) : i ∈ Set.range f := by
    rw [show Set.range f = (T : Set (Fin (n + 1))) from Finset.range_orderEmbOfFin T hT]
    exact hST hi
  obtain ⟨i₀, hi₀⟩ := hr 0 h₀
  obtain ⟨i₁, hi₁⟩ := hr 1 h₁
  obtain ⟨ilast, hilast⟩ := hr _ hlast
  have hf₀ : f 0 = 0 := le_antisymm ((f.monotone (Fin.zero_le i₀)).trans_eq hi₀) (Fin.zero_le _)
  have h1pos : 1 < n + 1 := by omega
  have hv1 : (1 : Fin (n + 1)).val = 1 := by simp [Nat.mod_eq_of_lt h1pos]
  have hi₁' : (1 : Fin 6) ≤ i₁ := by
    have hne : i₁ ≠ 0 := by
      intro he
      have hh := congrArg Fin.val (hi₁.symm.trans ((congrArg f he).trans hf₀))
      rw [hv1, Fin.val_zero] at hh
      omega
    exact Nat.one_le_iff_ne_zero.mpr (fun he ↦ hne (Fin.ext he))
  have hf₁ : (f 1).val = 1 := by
    have hu := f.monotone hi₁'
    have hh := f.strictMono (show (0 : Fin 6) < 1 by decide)
    rw [hf₀] at hh
    rw [hi₁] at hu
    change 0 < (f 1).val at hh
    change (f 1).val ≤ (1 : Fin (n + 1)).val at hu
    omega
  have hfl : f 5 = Fin.last n := by
    refine le_antisymm (Fin.le_last _) ?_
    have hh : ilast ≤ (5 : Fin 6) := Fin.le_last _
    exact hilast.ge.trans (f.monotone hh)
  exact ⟨f, congrArg Fin.val hf₀, hf₁, hfl, hr⟩

end AlmostIdempotent.N2
