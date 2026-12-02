/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Replay.Presentation
import Mathlib.Tactic.NormNum

/-!
# Checking a complete presentation

The integer files supply the rows, their costs, and an index for finding a previously proved
pair. The checker validates the index by comparing the retrieved pair with the requested key
and checking that its row precedes the current row. This permits independent kernel reductions
for consecutive batches without computing earlier batches again.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ReplayChecker

/-- A binary lookup tree over natural numbers. -/
inductive Lookup (T : Type) where
  | empty
  | leaf (key : ℕ) (value : T)
  | branch (pivot : ℕ) (low high : Lookup T)

/-- Retrieve a value only when the leaf key agrees. -/
def Lookup.get {T : Type} : Lookup T → ℕ → Option T
  | .empty, _ => none
  | .leaf i x, j => if i = j then some x else none
  | .branch pivot low high, j => if j < pivot then low.get j else high.get j

/-- A certificate row and the bound computed for its target. -/
abbrev Record := Row × ℕ

/-- Rows indexed by their position, with a second lookup to find the position of a pair. -/
structure Certificate where
  /-- Number of recorded rows. -/
  length : ℕ
  /-- Lookup from row number to the row and its cost. -/
  records : Lookup Record
  /-- Lookup from a pair code to its row number. -/
  positions : Lookup ℕ

/-- Encode a pair of indices, using the number of basis entries as stride. -/
def pairCode (size : ℕ) (key : Pair) : ℕ := key.1 * size + key.2

/-- Known costs before row `i`. The pair and chronology checks guard the untrusted index. -/
def Certificate.known (cert : Certificate) (size : ℕ) (seeds : Costs) (i : ℕ) : Costs := fun key ↦
  match cert.positions.get (pairCode size key) with
  | none => seeds key
  | some j =>
    if j < i then
      match cert.records.get j with
      | none => seeds key
      | some r => if r.1.target = key then some r.2 else seeds key
    else seeds key

/-- Verify a row with costs from the earlier rows and the seeds. -/
def rowOk (cert : Certificate) (size : ℕ) (table : Table) (seeds : Costs) (i : ℕ) : Bool :=
  match cert.records.get i with
  | none => false
  | some r => check table (cert.known size seeds i) r.1 == some r.2

/-- Check consecutive rows together in one kernel computation. -/
def batchOk (cert : Certificate) (n k : ℕ) [NeZero k] (start count : ℕ) : Bool :=
  (List.range' start count).all (rowOk cert (basisList n k).length (indexedTable n k)
    (initialCosts n k))

/-- A checked batch supplies every row in its interval. -/
theorem rowOk_of_batchOk {cert : Certificate} {n k : ℕ} [NeZero k] {start count i : ℕ}
    (hok : batchOk cert n k start count = true) (hle : start ≤ i) (hlt : i < start + count) :
    rowOk cert (basisList n k).length (indexedTable n k) (initialCosts n k) i = true := by
  unfold batchOk at hok
  exact List.all_eq_true.mp hok _ (List.mem_range'_1.mpr (by omega))

/-- The published table cost as a natural number for executable comparisons. -/
def tableCostNat : ℕ := 44499666465214834958528692850966528

/-- Natural-number comparisons imply the real bound in the interface. -/
theorem tableCostNat_cast : (tableCostNat : ℝ) = tableCost := by
  norm_num [tableCostNat, tableCost]

/-- Check a final bound for every unordered pair. -/
def boundsOk (cert : Certificate) (n k : ℕ) [NeZero k] : Bool :=
  let size := (basisList n k).length
  let costs := cert.known size (initialCosts n k) cert.length
  (List.range size).all fun i ↦ (List.range size).all fun j ↦
    match costs (pair i j) with
    | none => false
    | some d => decide (d ≤ tableCostNat)

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Every available bound is sound, by induction on the row number at which it was proved. -/
private theorem known_valid {m : Product A} {e : A} {h s : ℝ} (ha : IsNormApproxJB h m e)
    (hh : h ≤ 1) (hs : h ≤ s) {V : ℕ → A} (hV : ∀ i, ‖V i‖ ≤ 128)
    {cert : Certificate} {size : ℕ} {table : Table} {seeds : Costs}
    (hseed : Valid (doubled m) V table s seeds)
    (hrows : ∀ i < cert.length, rowOk cert size table seeds i = true) :
    Valid (doubled m) V table s (cert.known size seeds cert.length) := by
  have hvalid : ∀ i ≤ cert.length, Valid (doubled m) V table s (cert.known size seeds i) := by
    intro i
    induction i using Nat.strong_induction_on with
    | _ i ih =>
      intro hi key d hd
      unfold Certificate.known at hd
      split at hd
      · exact hseed _ _ hd
      · rename_i j _
        split at hd
        · rename_i hj
          split at hd
          · exact hseed _ _ hd
          · rename_i r hr
            split at hd
            · rename_i hkey
              have hrOK := hrows j (hj.trans_le hi)
              rw [rowOk, hr] at hrOK
              have hc : check table (cert.known size seeds j) r.1 = some r.2 :=
                beq_iff_eq.mp hrOK
              obtain rfl := Option.some.inj hd
              rw [← hkey]
              exact check_sound ha hh hs hV (ih j hj (hj.le.trans hi)) hc
            · exact hseed _ _ hd
        · exact hseed _ _ hd
  exact hvalid _ le_rfl

/-- Symmetry of the mathematical residual allows the checker to use unordered pairs. -/
private theorem pairError_comm {n k : ℕ} {m : Product A} (hcomm : ∀ a b, m a b = m b a)
    (V : Entry n k → A) (a b : Entry n k) :
    pairError m V a b = pairError m V b a := by
  unfold pairError
  rw [hcomm (V a) (V b)]
  congr 1
  apply Finset.sum_congr rfl
  intro z _
  rw [← integerCoeff_cast, ← integerCoeff_cast, integerCoeff_comm]

/-- All mathematical basis pairs satisfy the checked table cost. -/
theorem certificate_sound {m : Product A} {e : A} {h s : ℝ} (ha : IsNormApproxJB h m e)
    (hh : h ≤ 1) (hs : h ≤ s) {n k : ℕ} [NeZero k] (cert : Certificate)
    (hrows : ∀ i < cert.length, rowOk cert (basisList n k).length (indexedTable n k)
      (initialCosts n k) i = true)
    (hbounds : boundsOk cert n k = true) (V : Entry n k → A) (hV : ∀ a, ‖V a‖ ≤ basisNorm)
    (hseed : ∀ a b, Seed a b → ‖pairError m V a b‖ ≤ seedBound * s)
    (hzero : ∀ a b, ExactSeed a b → pairError m V a b = 0)
    (a b : Entry n k) : ‖pairError m V a b‖ ≤ tableCost * s := by
  have hs₀ : 0 ≤ s := ((abs_nonneg _).trans ha.norm_unit).trans hs
  have hvals : ∀ i, ‖(V ∘ basisEntry n k) i‖ ≤ 128 := fun i ↦ hV _
  have hv := known_valid ha hh hs hvals (initialCosts_valid n k V hseed hzero) hrows
  obtain ⟨i, hi⟩ := List.mem_iff_get.mp (mem_basisList a)
  obtain ⟨j, hj⟩ := List.mem_iff_get.mp (mem_basisList b)
  rw [← basisEntry_get] at hi hj
  let key := pair i.val j.val
  let costs := cert.known (basisList n k).length (initialCosts n k) cert.length
  unfold boundsOk at hbounds
  dsimp only at hbounds
  have hc := List.all_eq_true.mp (List.all_eq_true.mp hbounds i.val (List.mem_range.mpr i.isLt))
    j.val (List.mem_range.mpr j.isLt)
  change (match costs key with
    | none => false
    | some d => decide (d ≤ tableCostNat)) = true at hc
  split at hc
  · contradiction
  · rename_i d hd
    have hN : d ≤ tableCostNat := of_decide_eq_true hc
    have hbound : (d : ℝ) ≤ tableCost := by
      rw [← tableCostNat_cast]
      exact_mod_cast hN
    have hreal := (hv _ _ hd).trans (mul_le_mul_of_nonneg_right hbound hs₀)
    rw [defect_indexedTable] at hreal
    dsimp only [key, pair] at hreal
    split at hreal
    · simpa only [hi, hj] using hreal
    · simpa only [hi, hj, pairError_comm ha.comm V b a] using hreal

end AlmostIdempotent.N2.ReplayChecker
