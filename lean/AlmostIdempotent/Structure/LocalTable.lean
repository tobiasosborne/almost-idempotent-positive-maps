/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Certificates
public import AlmostIdempotent.Structure.LocalTable.Coefficients
public import AlmostIdempotent.Structure.LocalTable.Commutators
public import AlmostIdempotent.Structure.LocalTable.DiagonalEntries

/-!
# Seed and restored basis estimates (t2-effective 7.1–5)

Representatives are specified by their actual doubled-product words at two prescribed anchors.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Realizing a table in a moving target, before restoring the first real column
(t2-effective 7.1–2). The map on the old basis is already included in V. -/
structure TableInput {n k : ℕ} (m : Product A) (V : Entry n k → A) (s : ℝ) : Prop where
  /-- Raw bounds by depth. -/
  norm_le : ∀ u, ‖V u‖ ≤ basisNorm
  /-- Raw bounds on the letters used in the relators. -/
  letter_le : ∀ u, (u.val.2.1.val < n ∨ u.val.1.val = n ∨
    (u.val.1.val = 0 ∧ u.val.2.2.val = 0)) → ‖V u‖ ≤ 2
  /-- Old entries, the last diagonal and the unit link obey (8), as pair residuals.
  Multiplication by a nonincident old entry is deduced separately. -/
  primitive : ∀ a b, Seed a b →
    ((a.val.2.1.val < n ∧ a.val.1.val ≠ 0 ∧ b.val.1.val = 0 ∧ b.val.2.1.val = n) ∨
     (b.val.2.1.val < n ∧ b.val.1.val ≠ 0 ∧ a.val.1.val = 0 ∧ a.val.2.1.val = n) → False) →
    ‖pairError m V a b‖ ≤ 2 * relatorBound * s
  /-- The nonreal first-column representatives are defined by their products with the anchor,
  so these pair residuals vanish exactly (t2-effective 7.2, item 2). -/
  exact_seed : ∀ a b, ExactSeed a b → pairError m V a b = 0

/-- Use the two primitive diagonal relations to localize an old letter and the unit link. -/
private theorem nonincident_seed {m : Product A} {e : A} {h s : ℝ} (ha : IsNormApproxJB h m e)
    (hh : h ≤ 1) (hs : h ≤ s) {n k : ℕ} (hn : 3 ≤ n) (hk : k ∈ [1, 2, 4])
    {V : Entry n k → A} (hv : TableInput m V s) (b t : Entry n k)
    (hb : b.val.2.1.val < n) (hb₀ : b.val.1.val ≠ 0)
    (ht₀ : t.val.1.val = 0) (htn : t.val.2.1.val = n) (htk : t.val.2.2.val = 0) :
    ‖pairError m V b t‖ ≤ seedBound * s := by
  have hk' : 0 < k ∧ k ≤ 4 := by simp at hk; omega
  let : NeZero k := ⟨hk'.1.ne'⟩
  let i : Fin (n + 1) := 0
  let j := Fin.last n
  let p := diagEntry (k := k) i
  let q := diagEntry (k := k) j
  let D := relatorBound * s
  have old : b.val.1 ≤ b.val.2.1 := b.property.elim le_of_lt (fun h ↦ le_of_eq h.1)
  have H (u : Entry n k) (hu : u.val.2.1.val < n ∨ u.val.1.val = n ∨
      (u.val.1.val = 0 ∧ u.val.2.1.val = n ∧ u.val.2.2.val = 0))
      (l : Fin (n + 1)) (hl : l = i ∨ l = j) :
      ‖(2 : ℝ) • m (V (diagEntry l)) (V u) - incidence l u • V u‖ ≤ 2 * D := by
    rw [← diagEntry_error hk'.2]
    change _ ≤ 2 * (relatorBound * s)
    rw [← mul_assoc]
    apply hv.primitive
    · rcases hl with rfl | rfl <;> simp [Seed, diagEntry, i, j] <;> grind
    · rcases hl with rfl | rfl <;> simp [diagEntry, i, j] <;> omega
  have hi : i.val = 0 := rfl
  have hj : j.val = n := rfl
  have ij : i ≠ j := by intro h; have := congrArg Fin.val h; omega
  have hp := H p (.inl (by change 0 < n; omega)) i (.inl rfl)
  have hq := H q (.inr (.inl rfl)) j (.inr rfl)
  have hpq := H q (.inr (.inl rfl)) i (.inl rfl)
  have hpb := H b (.inl hb) i (.inl rfl)
  have hqb := H b (.inl hb) j (.inr rfl)
  have hpt := H t (.inr (.inr ⟨ht₀, htn, htk⟩)) i (.inl rfl)
  have hqt := H t (.inr (.inr ⟨ht₀, htn, htk⟩)) j (.inr rfl)
  have b₁i : b.val.1 ≠ i := fun h ↦ hb₀ (congrArg Fin.val h)
  have b₂i : b.val.2.1 ≠ i := by
    intro h
    have := congrArg Fin.val h
    change b.val.1.val ≤ _ at old
    omega
  have b₁j : b.val.1 ≠ j := by
    intro h
    have := congrArg Fin.val h
    change b.val.1.val ≤ _ at old
    omega
  have b₂j : b.val.2.1 ≠ j := fun h ↦ hb.ne (congrArg Fin.val h)
  have ti : t.val.1 = i := Fin.ext ht₀
  have tj : t.val.2.1 = j := Fin.ext htn
  have ipp : incidence i p = 2 := by norm_num [incidence, p, diagEntry]
  have iqq : incidence j q = 2 := by norm_num [incidence, q, diagEntry]
  have ipq : incidence i q = 0 := by simp [incidence, q, diagEntry, ij.symm]
  rw [ipp] at hp
  rw [iqq] at hq
  rw [ipq, zero_smul, sub_zero] at hpq
  rw [show incidence i b = 0 by simp [incidence, b₁i, b₂i], zero_smul, sub_zero] at hpb
  rw [show incidence j b = 0 by simp [incidence, b₁j, b₂j], zero_smul, sub_zero] at hqb
  rw [show incidence i t = 1 by simp [incidence, ti, tj, ij.symm], one_smul] at hpt
  rw [show incidence j t = 1 by simp [incidence, ti, tj, ij], one_smul] at hqt
  have half (x : A) (hx : ‖(2 : ℝ) • x‖ ≤ 2 * D) : ‖x‖ ≤ D := by
    rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)] at hx
    linarith
  have hpp : ‖m (V p) (V p) - V p‖ ≤ D := half _ (by simpa only [smul_sub] using hp)
  have hqq : ‖m (V q) (V q) - V q‖ ≤ D := half _ (by simpa only [smul_sub] using hq)
  have hcross : ‖m (V p) (V q)‖ ≤ D := half _ hpq
  rw [pairError_disjoint m V b t (by rwa [ti]) (by rwa [tj]) (by rwa [ti]) (by rwa [tj])]
  apply nonincident_product ha hh hs (V p + V q) (V b) (V t)
  · linarith [norm_add_le (V p) (V q), hv.letter_le p (.inl (by change 0 < n; omega)),
      hv.letter_le q (.inr (.inl rfl))]
  · exact hv.letter_le _ (.inl hb)
  · exact hv.letter_le _ (.inr (.inr ⟨ht₀, htk⟩))
  · have eq : m (V p + V q) (V p + V q) - (V p + V q) =
        (m (V p) (V p) - V p) + (m (V q) (V q) - V q) + (2 : ℝ) • m (V p) (V q) := by
      simp only [map_add, LinearMap.add_apply, ha.comm (V q) (V p), two_smul]
      abel
    rw [eq]
    apply (norm_add_le ..).trans
    rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)]
    linarith [norm_add_le (m (V p) (V p) - V p) (m (V q) (V q) - V q)]
  · rw [map_add, LinearMap.add_apply]
    exact (norm_add_le ..).trans (by linarith [half _ hpb, half _ hqb])
  · have id : (2 : ℝ) • (m (V p + V q) (V t) - V t) =
        ((2 : ℝ) • m (V p) (V t) - V t) + ((2 : ℝ) • m (V q) (V t) - V t) := by
      simp only [map_add, LinearMap.add_apply, two_smul]; abel
    have H := norm_add_le ((2 : ℝ) • m (V p) (V t) - V t) ((2 : ℝ) • m (V q) (V t) - V t)
    rw [← id, norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)] at H
    change ‖m (V p + V q) (V t) - V t‖ ≤ 2 * D
    linarith only [H, hpt, hqt]

/-- The extra seed pairs follow by commuting the two multipliers at the first-plus-last
diagonal (t2-effective 7.2, item 3). -/
theorem tableSeeds {m : Product A} {e : A} {h s : ℝ} (ha : IsNormApproxJB h m e)
    (hh : h ≤ 1) (hs : h ≤ s) {n k : ℕ} (hn : 3 ≤ n) (hk : k ∈ [1, 2, 4])
    {V : Entry n k → A} (hv : TableInput m V s) :
    ∀ a b, Seed a b → ‖pairError m V a b‖ ≤ seedBound * s := by
  intro a b hab
  have hs₀ : 0 ≤ s := ((abs_nonneg _).trans ha.norm_unit).trans hs
  by_cases hexact : ExactSeed a b
  · rw [hv.exact_seed a b hexact, norm_zero]
    exact mul_nonneg (by norm_num [seedBound]) hs₀
  by_cases hex : (a.val.2.1.val < n ∧ a.val.1.val ≠ 0 ∧ b.val.1.val = 0 ∧ b.val.2.1.val = n) ∨
      (b.val.2.1.val < n ∧ b.val.1.val ≠ 0 ∧ a.val.1.val = 0 ∧ a.val.2.1.val = n)
  · rcases hex with ⟨ho, hi, h₀, hn'⟩ | ⟨ho, hi, h₀, hn'⟩
    · apply nonincident_seed ha hh hs hn hk hv a b ho hi h₀ hn'
      simp only [Seed] at hab
      grind
    · rw [pairError_comm ha]
      apply nonincident_seed ha hh hs hn hk hv b a ho hi h₀ hn'
      simp only [Seed] at hab
      grind
  · exact (hv.primitive a b hab hex).trans
      (mul_le_mul_of_nonneg_right (by norm_num [relatorBound, seedBound]) hs₀)

/-- Restore the actual column formula on the first real column unit (t2-effective 7.4).
The old residual is doubled and the new one is measured for ordinary Jordan products. -/
theorem restoredTable {m : Product A} {e : A} {h s : ℝ} (ha : IsNormApproxJB h m e)
    (hh : h ≤ 1) (hs : 0 ≤ s) {n k : ℕ} (hk : k ∈ [1, 2, 4]) (V G : Entry n k → A)
    (hv : ∀ a, ‖V a‖ ≤ basisNorm) (hg : ∀ a, ‖G a‖ ≤ basisNorm)
    (hm : ∀ a, ‖G a - V a‖ ≤ tableCost * s)
    (he : ∀ a b, ‖pairError m V a b‖ ≤ tableCost * s) :
    ∀ a b, ‖(2⁻¹ : ℝ) • pairError m G a b‖ ≤ certM * s := by
  classical
  intro a b
  let C := tableCost * s
  have hC : 0 ≤ C := mul_nonneg (by norm_num [tableCost]) hs
  have prod_bound (x y : A) (hx : ‖x‖ ≤ C) (hy : ‖y‖ ≤ basisNorm) :
      ‖m x y‖ ≤ 256 * C := calc
    _ ≤ (1 + h) * ‖x‖ * ‖y‖ := ha.norm_mul_le ..
    _ ≤ 2 * C * 128 := by unfold basisNorm at hy; gcongr; linarith
    _ = _ := by ring
  have hprod : ‖m (G a) (G b) - m (V a) (V b)‖ ≤ 512 * C := by
    have id : m (G a) (G b) - m (V a) (V b) =
        m (G a - V a) (G b) + m (G b - V b) (V a) := by
      rw [ha.comm (G b - V b), map_sub, LinearMap.sub_apply, map_sub]
      abel
    rw [id]
    exact (norm_add_le ..).trans (by
      linarith [prod_bound _ _ (hm a) (hg b), prod_bound _ _ (hm b) (hv a)])
  have hsum : ‖∑ z, tableCoeff a b z • (G z - V z)‖ ≤ 256 * C := calc
    _ ≤ ∑ z, |tableCoeff a b z| * C := norm_sum_le_of_le _ fun z _ ↦ by
      rw [norm_smul, Real.norm_eq_abs]
      exact mul_le_mul_of_nonneg_left (hm z) (abs_nonneg _)
    _ = _ := (Finset.sum_mul ..).symm
    _ ≤ _ := mul_le_mul_of_nonneg_right (sum_abs_tableCoeff hk a b) hC
  have decomp : pairError m G a b =
      (2 : ℝ) • (m (G a) (G b) - m (V a) (V b)) + pairError m V a b -
        ∑ z, tableCoeff a b z • (G z - V z) := by
    simp only [pairError, smul_sub, Finset.sum_sub_distrib]
    abel
  rw [norm_smul, decomp]
  have htotal := norm_sub_le ((2 : ℝ) • (m (G a) (G b) - m (V a) (V b)) + pairError m V a b)
    (∑ z, tableCoeff a b z • (G z - V z))
  have hadd := norm_add_le ((2 : ℝ) • (m (G a) (G b) - m (V a) (V b))) (pairError m V a b)
  rw [norm_smul] at hadd
  norm_num at hadd ⊢
  change _ ≤ 1000 * tableCost * s
  dsimp [C] at hprod hsum
  linarith [he a b]

end AlmostIdempotent.N2
