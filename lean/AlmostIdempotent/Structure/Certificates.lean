/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Table
public import AlmostIdempotent.Structure.Replay.Restriction
import AlmostIdempotent.Structure.Replay.Data.N3K1.Complete
import AlmostIdempotent.Structure.Replay.Data.N3K2.Complete
import AlmostIdempotent.Structure.Replay.Data.N3K4.Complete
import AlmostIdempotent.Structure.Replay.Data.N4K1.Complete
import AlmostIdempotent.Structure.Replay.Data.N4K2.Complete
import AlmostIdempotent.Structure.Replay.Data.N4K4.Complete
import AlmostIdempotent.Structure.Replay.Data.N5K1.Complete
import AlmostIdempotent.Structure.Replay.Data.N5K2.Complete
import AlmostIdempotent.Structure.Replay.Data.N5K4.Complete
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Tauto

/-!
# Finite table replay (t2-effective 7.3–4)

The small presentations and the rank-five restrictions have independent worker interfaces.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open ReplayChecker

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable {m : Product A} {e : A} {h s : ℝ}

/-- Projection-free table estimate at one old rank and coefficient dimension (t2-effective 7.3).
The defining products are supplied as exact equations so their residuals can be charged zero. -/
def Replay (m : Product A) (s : ℝ) (n k : ℕ) : Prop :=
  ∀ V : Entry n k → A, (∀ a, ‖V a‖ ≤ basisNorm) →
    (∀ a b, Seed a b → ‖pairError m V a b‖ ≤ seedBound * s) →
    (∀ a b, ExactSeed a b → pairError m V a b = 0) →
    ∀ a b, ‖pairError m V a b‖ ≤ tableCost * s

/-- Nine exact certificates, with the six-tree residual and integer cost recurrence
(t2-effective 7.3–4; scratch/effective-A2/cert). -/
theorem replaySmall (ha : IsNormApproxJB h m e) (hh : h ≤ 1) (hs : h ≤ s)
    {n k : ℕ} (hn : n ∈ [3, 4, 5]) (hk : k ∈ [1, 2, 4]) : Replay m s n k := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hn hk
  rcases hn with rfl | rfl | rfl <;> rcases hk with rfl | rfl | rfl
  · exact certificate_sound ha hh hs (n := 3) (k := 1) n3k1 n3k1_rows n3k1_bounds
  · exact certificate_sound ha hh hs (n := 3) (k := 2) n3k2 n3k2_rows n3k2_bounds
  · exact certificate_sound ha hh hs (n := 3) (k := 4) n3k4 n3k4_rows n3k4_bounds
  · exact certificate_sound ha hh hs (n := 4) (k := 1) n4k1 n4k1_rows n4k1_bounds
  · exact certificate_sound ha hh hs (n := 4) (k := 2) n4k2 n4k2_rows n4k2_bounds
  · exact certificate_sound ha hh hs (n := 4) (k := 4) n4k4 n4k4_rows n4k4_bounds
  · exact certificate_sound ha hh hs (n := 5) (k := 1) n5k1 n5k1_rows n5k1_bounds
  · exact certificate_sound ha hh hs (n := 5) (k := 2) n5k2 n5k2_rows n5k2_bounds
  · exact certificate_sound ha hh hs (n := 5) (k := 4) n5k4 n5k4_rows n5k4_bounds

/-- Restrict the two anchors and all active vertices to an old rank-five subframe
(t2-effective 7.4). -/
theorem replayRestriction {n k : ℕ} (hn : 5 ≤ n) (hk : k ∈ [1, 2, 4])
    (hs : 0 ≤ s) (hsmall : Replay m s 5 k) : Replay m s n k := by
  classical
  have _ := hk
  intro V hV hseed hexact a b
  let oldDiag (u : Entry n k) : Prop := u.val.2.1.val < n ∨ u.val.1.val = n
  by_cases hold : oldDiag a ∧ oldDiag b
  · have hbound : seedBound ≤ tableCost := by norm_num [seedBound, tableCost]
    exact (hseed a b (Or.inl hold)).trans (mul_le_mul_of_nonneg_right hbound hs)
  · let S : Finset (Fin (n + 1)) := {0, 1, Fin.last n, a.val.1, a.val.2.1, b.val.1, b.val.2.1}
    have card_six (x y z : Fin (n + 1)) :
        ({0, 1, Fin.last n, x, y, z} : Finset (Fin (n + 1))).card ≤ 6 := by
      simpa using (List.toFinset_card_le (l := [0, 1, Fin.last n, x, y, z]))
    have hcard : S.card ≤ 6 := by
      have hlast (u : Entry n k) (hu : ¬ oldDiag u) : u.val.2.1 = Fin.last n := by
        apply Fin.ext
        have hle := u.val.2.1.isLt
        simp only [oldDiag, not_or, not_lt] at hu
        simpa using Nat.le_antisymm (Nat.le_of_lt_succ hle) hu.1
      by_cases ha : oldDiag a
      · have hb := hlast b (fun h ↦ hold ⟨ha, h⟩)
        dsimp only [S]
        rw [hb]
        have hset : ({0, 1, Fin.last n, a.val.1, a.val.2.1, b.val.1, Fin.last n} :
            Finset (Fin (n + 1))) = {0, 1, Fin.last n, a.val.1, a.val.2.1, b.val.1} := by
          ext x
          simp only [Finset.mem_insert, Finset.mem_singleton]
          tauto
        rw [hset]
        exact card_six _ _ _
      · have ha' := hlast a ha
        dsimp only [S]
        rw [ha']
        have hset : ({0, 1, Fin.last n, a.val.1, Fin.last n, b.val.1, b.val.2.1} :
            Finset (Fin (n + 1))) = {0, 1, Fin.last n, a.val.1, b.val.1, b.val.2.1} := by
          ext x
          simp only [Finset.mem_insert, Finset.mem_singleton]
          tauto
        rw [hset]
        exact card_six _ _ _
    obtain ⟨f, h₀, h₁, hlast, hf⟩ := exists_subframe hn S hcard (by simp [S])
      (by simp [S]) (by simp [S])
    obtain ⟨a', rfl⟩ := mem_range_entryRelabel (k := k) f a (hf _ (by simp [S]))
      (hf _ (by simp [S]))
    obtain ⟨b', rfl⟩ := mem_range_entryRelabel (k := k) f b (hf _ (by simp [S]))
      (hf _ (by simp [S]))
    rw [← pairError_relabel]
    apply hsmall (V ∘ entryRelabel f) (fun u ↦ hV _)
    · intro u v huv
      rw [pairError_relabel]
      exact hseed _ _ ((seed_relabel f h₀ h₁ hlast u v).mpr huv)
    · intro u v huv
      rw [pairError_relabel]
      exact hexact _ _ ((exactSeed_relabel f h₀ h₁ hlast u v).mpr huv)

end AlmostIdempotent.N2
