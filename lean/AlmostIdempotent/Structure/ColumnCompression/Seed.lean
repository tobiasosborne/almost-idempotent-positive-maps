/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Replay.IntegerTable

/-!
# Defining representatives for the exact seeds

## Implementation notes

The integer table identifies the output of the real anchor times a second-column entry.
The representatives use that same doubled product for each nonreal first-column entry.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open scoped Quaternion

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
variable {n k : ℕ}

/-- The real edge between the two old anchors. -/
def anchorEntry (hn : 3 ≤ n) (hk : 0 < k) : Entry n k :=
  ⟨(⟨0, by omega⟩, ⟨1, by omega⟩, ⟨0, hk⟩), Or.inl (show (0 : ℕ) < 1 by decide)⟩

/-- An upper entry between an old line and the last line. -/
def columnEntry (i : ℕ) (hi : i < n) (t : Fin k) : Entry n k :=
  ⟨(⟨i, by omega⟩, Fin.last n, t), Or.inl hi⟩

/-- The basis labels distinguish entries. -/
private theorem entry_eq_of_label {a b : Entry n k} (h : a.label = b.label) : a = b :=
  Subtype.ext (Prod.ext (Fin.ext (congrArg Prod.fst h))
    (Prod.ext (Fin.ext (congrArg (fun z : EntryLabel ↦ z.2.1) h))
      (Fin.ext (congrArg (fun z : EntryLabel ↦ z.2.2) h))))

/-- The selected coordinate in the integer quaternion table. -/
private def integerCoordinate (i : ℕ) (v : ℍ[ℤ]) : ℤ :=
  match i with
  | 0 => v.re
  | 1 => v.imI
  | 2 => v.imJ
  | _ => v.imK

/-- The four coordinate projections recover the coefficients of the integer basis. -/
private theorem integerBasis_coordinate (i j : ℕ) (hi : i < 4) (hj : j < 4) :
    (integerCoordinate i (integerBasis j) : ℝ) = if i = j then 1 else 0 := by
  interval_cases i <;> interval_cases j <;> norm_num [integerCoordinate, integerBasis]

/-- The exact doubled product of the real anchor and a second-column entry has one coefficient. -/
private theorem anchor_coeff (hn : 3 ≤ n) (hk : k ≤ 4) (ht : 0 < k)
    (t : Fin k) (z : Entry n k) :
    tableCoeff (anchorEntry hn ht) (columnEntry 1 (by omega) t) z =
      if z = columnEntry 0 (by omega) t then 1 else 0 := by
  rw [← integerCoeff_cast]
  have h01 : (0 : ℕ) ≠ 1 := by decide
  have hn0 : n ≠ 0 := by omega
  have hn1 : n ≠ 1 := by omega
  have hz : z.val.1.val ≤ z.val.2.1.val :=
    z.property.elim (fun h ↦ le_of_lt h) (fun h ↦ (congrArg Fin.val h.1).le)
  have hc : ¬ (z.val.1.val = n ∧ z.val.2.1.val = 0) := by omega
  have hb : integerBasis 0 = (1 : ℍ[ℤ]) := by ext <;> simp [integerBasis]
  have hprod :
      integerMul (0, 1, 0) (1, n, t.val) z.val.1.val z.val.2.1.val +
        integerMul (1, n, t.val) (0, 1, 0) z.val.1.val z.val.2.1.val =
      if z.val.1.val = 0 ∧ z.val.2.1.val = n then integerBasis t.val else 0 := by
    simp [integerMul, integerEntry, hb, h01, Ne.symm h01, hn0, Ne.symm hn0, hn1,
      Ne.symm hn1]
    split_ifs <;> simp_all
  change (integerCoeff (0, 1, 0) (1, n, t.val) z.label : ℝ) = _
  unfold integerCoeff
  rw [hprod]
  by_cases hh : z.val.1.val = 0 ∧ z.val.2.1.val = n
  · rw [ite_eq_left hh]
    have he : z = columnEntry 0 (by omega) t ↔ z.val.2.2.val = t.val := by
      constructor
      · exact fun h ↦ congrArg (fun a : Entry n k ↦ a.val.2.2.val) h
      · intro h
        exact entry_eq_of_label (Prod.ext hh.1 (Prod.ext hh.2 h))
    rw [ite_cond_congr (propext he)]
    exact integerBasis_coordinate _ _ (z.val.2.2.isLt.trans_le hk) (t.isLt.trans_le hk)
  · have hne : z ≠ columnEntry 0 (by omega) t := fun h ↦ hh (h ▸ ⟨rfl, rfl⟩)
    rw [ite_eq_right hh, ite_eq_right hne]
    split <;> simp

/-- Restore the real link only after replay. Nonreal first-column entries are defined by the
doubled product with the real old anchor. -/
noncomputable def frameRepresentative (m : Product A) (hn : 3 ≤ n) (hk : 0 < k)
    (link : A) (G : Entry n k → A) (z : Entry n k) : A :=
  if z.val.1.val = 0 ∧ z.val.2.1.val = n then
    if z.val.2.2.val = 0 then link
    else (2 : ℝ) • m (G (anchorEntry hn hk)) (G (columnEntry 1 (by omega) z.val.2.2))
  else G z

/-- Each nonreal first-column seed has exactly zero residual in either order. -/
theorem frameRepresentative_exact_seed (m : Product A) (hcomm : ∀ a b, m a b = m b a)
    (hn : 3 ≤ n) (hk : 0 < k) (hk' : k ≤ 4) (link : A) (G : Entry n k → A)
    (a b : Entry n k) (hab : ExactSeed a b) :
    pairError m (frameRepresentative m hn hk link G) a b = 0 := by
  let V := frameRepresentative m hn hk link G
  have ordered (a b : Entry n k)
      (ha : a.val.1.val = 0 ∧ a.val.2.1.val = 1 ∧ a.val.2.2.val = 0)
      (hb : b.val.1.val = 1 ∧ b.val.2.1.val = n ∧ b.val.2.2.val ≠ 0) :
      pairError m V a b = 0 := by
    have ea : a = anchorEntry hn hk :=
      entry_eq_of_label (Prod.ext ha.1 (Prod.ext ha.2.1 ha.2.2))
    have eb : b = columnEntry 1 (by omega) b.val.2.2 :=
      entry_eq_of_label (Prod.ext hb.1 (Prod.ext hb.2.1 rfl))
    have hc (z : Entry n k) :
        tableCoeff a b z = if z = columnEntry 0 (by omega) b.val.2.2 then 1 else 0 := by
      calc
        tableCoeff a b z =
            tableCoeff (anchorEntry hn hk) (columnEntry 1 (by omega) b.val.2.2) z :=
          congrArg₂ (fun x y ↦ tableCoeff x y z) ea eb
        _ = _ := anchor_coeff hn hk' hk _ _
    have hsum : (∑ z, tableCoeff a b z • V z) = V (columnEntry 0 (by omega) b.val.2.2) := by
      simp [hc, ite_smul]
    have hn1 : 1 ≠ n := by omega
    have hVa : V a = G a := by
      simp [V, frameRepresentative, ha.2.1, hn1]
    have hVb : V b = G b := by
      simp [V, frameRepresentative, hb.1]
    have hVc : V (columnEntry 0 (by omega) b.val.2.2) = (2 : ℝ) • m (G a) (G b) := by
      simpa only [← ea, ← eb] using (show V (columnEntry 0 (by omega) b.val.2.2) =
          (2 : ℝ) • m (G (anchorEntry hn hk)) (G (columnEntry 1 (by omega) b.val.2.2)) by
        simp [V, frameRepresentative, columnEntry, hb.2.2])
    rw [pairError, hsum, hVa, hVb, hVc, sub_self]
  rcases hab with hab | hba
  · exact ordered a b hab.1 hab.2
  · change pairError m V a b = 0
    have hswap : pairError m V a b = pairError m V b a := by
      unfold pairError
      rw [hcomm (V a) (V b)]
      congr 1
      apply Finset.sum_congr rfl
      intro z _
      rw [← integerCoeff_cast, ← integerCoeff_cast, integerCoeff_comm]
    exact hswap.trans (ordered b a hba.1 hba.2)

/-- The raw first-column word is the product of the real anchor and the matching
second-column representative. Its only restoration cost is the replayed real pair. -/
theorem frameRepresentative_restore (m : Product A) (hn : 3 ≤ n) (hk : 0 < k)
    (hk' : k ≤ 4) (link : A) (G : Entry n k → A)
    (hword : ∀ t, G (columnEntry 0 (by omega) t) =
      (2 : ℝ) • m (G (anchorEntry hn hk)) (G (columnEntry 1 (by omega) t)))
    {C : ℝ} (hC : 0 ≤ C)
    (hpair : ∀ a b, ‖pairError m (frameRepresentative m hn hk link G) a b‖ ≤ C)
    (b : Entry n k) : ‖G b - frameRepresentative m hn hk link G b‖ ≤ C := by
  by_cases hb : b.val.1.val = 0 ∧ b.val.2.1.val = n
  · have eb : b = columnEntry 0 (by omega) b.val.2.2 :=
      entry_eq_of_label (Prod.ext hb.1 (Prod.ext hb.2 rfl))
    have hw := (hword b.val.2.2).symm.trans (congrArg G eb.symm)
    by_cases ht : b.val.2.2.val = 0
    · let V := frameRepresentative m hn hk link G
      have h := hpair (anchorEntry hn hk) (columnEntry 1 (by omega) b.val.2.2)
      change ‖(2 : ℝ) • m (V _) (V _) - ∑ z, _ • V z‖ ≤ C at h
      simp only [anchor_coeff hn hk' hk, ite_smul, one_smul, zero_smul,
        Finset.sum_ite_eq', Finset.mem_univ, ite_true] at h
      have ha : V (anchorEntry hn hk) = G (anchorEntry hn hk) := by
        simp [V, frameRepresentative, anchorEntry, show 1 ≠ n by omega]
      have hc : V (columnEntry 1 (by omega) b.val.2.2) =
          G (columnEntry 1 (by omega) b.val.2.2) := by
        simp [V, frameRepresentative, columnEntry]
      simpa only [ha, hc, hw, ← eb] using h
    · simp [frameRepresentative, hb, ht, hw, hC]
  · simpa only [frameRepresentative, ite_eq_right hb, sub_self, norm_zero] using hC

/-- With the first-column word identity, only the real link changes its raw image. -/
theorem frameRepresentative_eq (m : Product A) (hn : 3 ≤ n) (hk : 0 < k)
    (link : A) (G : Entry n k → A)
    (hword : ∀ t, G (columnEntry 0 (by omega) t) =
      (2 : ℝ) • m (G (anchorEntry hn hk)) (G (columnEntry 1 (by omega) t)))
    (b : Entry n k) : frameRepresentative m hn hk link G b =
      if b.val.1.val = 0 ∧ b.val.2.1.val = n ∧ b.val.2.2.val = 0 then link else G b := by
  by_cases hb : b.val.1.val = 0 ∧ b.val.2.1.val = n
  · have eb : b = columnEntry 0 (by omega) b.val.2.2 :=
      entry_eq_of_label (Prod.ext hb.1 (Prod.ext hb.2 rfl))
    have hw := (hword b.val.2.2).symm.trans (congrArg G eb.symm)
    simp [frameRepresentative, hb.1, hb.2, hw]
  · have hnot : ¬ (b.val.1.val = 0 ∧ b.val.2.1.val = n ∧ b.val.2.2.val = 0) :=
      fun h ↦ hb ⟨h.1, h.2.1⟩
    simp only [frameRepresentative, ite_eq_right hb, ite_eq_right hnot]

end AlmostIdempotent.N2.ColumnCompression
