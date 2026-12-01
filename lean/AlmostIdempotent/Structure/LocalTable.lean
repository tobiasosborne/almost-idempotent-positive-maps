/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Certificates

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

/-- The extra seed pairs follow by commuting the two multipliers at the first-plus-last
diagonal (t2-effective 7.2, item 3). -/
theorem tableSeeds {m : Product A} {e : A} {h s : ℝ} (ha : IsNormApproxJB h m e)
    (hh : h ≤ 1) (hs : h ≤ s) {n k : ℕ} (hn : 3 ≤ n) (hk : k ∈ [1, 2, 4])
    {V : Entry n k → A} (hv : TableInput m V s) :
    ∀ a b, Seed a b → ‖pairError m V a b‖ ≤ seedBound * s := by
  sorry

/-- Restore the actual column formula on the first real column unit (t2-effective 7.4).
The old residual is doubled and the new one is measured for ordinary Jordan products. -/
theorem restoredTable {m : Product A} {e : A} {h s : ℝ} (ha : IsNormApproxJB h m e)
    (hh : h ≤ 1) (hs : 0 ≤ s) {n k : ℕ} (hk : k ∈ [1, 2, 4]) (V G : Entry n k → A)
    (hv : ∀ a, ‖V a‖ ≤ basisNorm) (hg : ∀ a, ‖G a‖ ≤ basisNorm)
    (hm : ∀ a, ‖G a - V a‖ ≤ tableCost * s)
    (he : ∀ a b, ‖pairError m V a b‖ ≤ tableCost * s) :
    ∀ a b, ‖(2⁻¹ : ℝ) • pairError m G a b‖ ≤ certM * s := by
  sorry

end AlmostIdempotent.N2
