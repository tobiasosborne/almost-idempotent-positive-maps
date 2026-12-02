/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Replay.IntegerTable
public import AlmostIdempotent.Structure.Replay.Soundness
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.List.FinRange
import Mathlib.Data.List.Nodup
import Mathlib.Tactic.NormNum

/-!
# Numbering the basis and setting up the initial costs

The diagonal units come first, followed by upper entries in lexicographic order, as in the
saved files. The exact product is evaluated using integer quaternion arithmetic.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ReplayChecker

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Enumerate the basis in the order used in the certificates. -/
def basisList (n k : ℕ) [NeZero k] : List (Entry n k) :=
  (List.finRange (n + 1)).map (fun i ↦ ⟨(i, i, 0), Or.inr ⟨rfl, Fin.val_zero _⟩⟩) ++
  (List.finRange (n + 1)).flatMap fun i ↦ (List.finRange (n + 1)).flatMap fun j ↦
    if h : i < j then (List.finRange k).map (fun f ↦ ⟨(i, j, f), Or.inl h⟩) else []

/-- A total indexing operation, used by the integer checker. -/
def basisEntry (n k : ℕ) [NeZero k] (i : ℕ) : Entry n k :=
  (basisList n k).getD i ⟨(0, 0, 0), Or.inr ⟨rfl, Fin.val_zero _⟩⟩

/-- At every valid index the total operation simply returns the indexed basis entry. -/
theorem basisEntry_get (n k : ℕ) [NeZero k] (i : Fin (basisList n k).length) :
    basisEntry n k i.val = (basisList n k).get i := by
  simp [basisEntry, List.getD_eq_getElem?_getD]

/-- Every entry occurs in the enumeration. -/
theorem mem_basisList {n k : ℕ} [NeZero k] (a : Entry n k) : a ∈ basisList n k := by
  rcases a with ⟨⟨i, j, f⟩, h⟩
  rcases h with hij | ⟨hij, hf⟩
  · apply List.mem_append_right
    apply List.mem_flatMap.mpr
    refine ⟨i, List.mem_finRange _, List.mem_flatMap.mpr ⟨j, List.mem_finRange _, ?_⟩⟩
    rw [dite_eq_left hij]
    exact List.mem_map.mpr ⟨f, List.mem_finRange _, rfl⟩
  · have h₀ : f = 0 := Fin.ext (hf.trans (Fin.val_zero _).symm)
    change i = j at hij
    subst j f
    apply List.mem_append_left
    exact List.mem_map.mpr ⟨i, List.mem_finRange _, rfl⟩

/-- The diagonal block and each upper-entry block contain distinct entries. -/
theorem basisList_nodup (n k : ℕ) [NeZero k] : (basisList n k).Nodup := by
  unfold basisList
  apply List.nodup_append'.mpr
  refine ⟨?_, ?_, ?_⟩
  · apply List.Nodup.map (fun _ _ h ↦ congrArg (fun a : Entry n k ↦ a.val.1) h)
    exact List.nodup_finRange n.succ
  · apply List.nodup_flatMap.mpr
    refine ⟨?_, ?_⟩
    · intro i hi
      apply List.nodup_flatMap.mpr
      refine ⟨?_, ?_⟩
      · intro j hj
        split
        · exact (List.nodup_finRange k).map (fun _ _ h ↦ congrArg (fun a : Entry n k ↦ a.val.2.2) h)
        · exact List.nodup_nil
      · refine (List.nodup_finRange n.succ).imp ?_
        intro j l h a hj hl
        dsimp only at hj hl
        split at hj <;> split at hl
        · obtain ⟨f, _, hf⟩ := List.mem_map.mp hj
          obtain ⟨g, _, hg⟩ := List.mem_map.mp hl
          exact h (congrArg (fun z : Entry n k ↦ z.val.2.1) (hf.trans hg.symm))
        · simp at hl
        · simp at hj
        · simp at hj
    · refine (List.nodup_finRange n.succ).imp ?_
      intro i l h a hi hl
      simp only [List.mem_flatMap] at hi hl
      obtain ⟨j, _, hj⟩ := hi
      obtain ⟨t, _, ht⟩ := hl
      split at hj <;> split at ht
      · obtain ⟨f, _, hf⟩ := List.mem_map.mp hj
        obtain ⟨g, _, hg⟩ := List.mem_map.mp ht
        exact h (congrArg (fun z : Entry n k ↦ z.val.1) (hf.trans hg.symm))
      · simp at ht
      · simp at hj
      · simp at hj
  · intro a ha hb
    simp only [List.mem_map, List.mem_flatMap] at ha hb
    obtain ⟨i, _, rfl⟩ := ha
    obtain ⟨j, _, t, _, ht⟩ := hb
    split at ht
    · rename_i h
      obtain ⟨f, _, hf⟩ := List.mem_map.mp ht
      have h₁ := congrArg (fun z : Entry n k ↦ z.val.1) hf
      have h₂ := congrArg (fun z : Entry n k ↦ z.val.2.1) hf
      exact h.ne (h₁.trans h₂.symm)
    · simp at ht

/-- Expand one table entry by computing its nonzero integer coefficients. -/
def indexedTable (n k : ℕ) [NeZero k] : Table := fun key ↦
  let a := (basisEntry n k key.1).label
  let b := (basisEntry n k key.2).label
  if a.1 ≠ b.1 ∧ a.1 ≠ b.2.1 ∧ a.2.1 ≠ b.1 ∧ a.2.1 ≠ b.2.1 then [] else
    (basisList n k).zipIdx.filterMap fun (z, j) ↦
      let c := integerCoeff a b z.label
      if c = 0 then none else some (j, c)

/-- Evaluate the indexed table by summing once over the mathematical basis. -/
theorem eval_indexedTable (n k : ℕ) [NeZero k] (V : Entry n k → A) (key : Pair) :
    Sparse.eval (V ∘ basisEntry n k) (indexedTable n k key) =
      ∑ z, tableCoeff (basisEntry n k key.1) (basisEntry n k key.2) z • V z := by
  classical
  let L := basisList n k
  let E := basisEntry n k
  let f (z : Entry n k) := tableCoeff (E key.1) (E key.2) z • V z
  let c (z : Entry n k) := integerCoeff (E key.1).label (E key.2).label z.label
  have he (xs : List (Entry n k × ℕ)) (hx : ∀ x ∈ xs, E x.2 = x.1) :
      Sparse.eval (V ∘ E) (xs.filterMap fun (z, j) ↦ if c z = 0 then none else some (j, c z)) =
        (xs.map (f ∘ Prod.fst)).sum := by
    induction xs with
    | nil => rfl
    | cons x xs ih =>
      rcases x with ⟨z, j⟩
      have h := integerCoeff_cast (E key.1) (E key.2) z
      change (c z : ℝ) = _ at h
      have hxj := hx (z, j) (by simp)
      have ht := ih (fun x hx' ↦ hx x (List.mem_cons_of_mem _ hx'))
      by_cases hj : c z = 0 <;> simp [hj, ht, f, ← h, hxj]
  have hentry (x : Entry n k × ℕ) (hx : x ∈ L.zipIdx) : E x.2 = x.1 := by
    rw [List.mem_zipIdx_iff_getElem?] at hx
    change L.getD x.2 _ = x.1
    rw [List.getD_eq_getElem?_getD, hx]
    rfl
  have hu : L.toFinset = Finset.univ := by
    ext z
    simp [L, mem_basisList]
  change Sparse.eval (V ∘ E) (indexedTable n k key) = ∑ z, f z
  unfold indexedTable
  dsimp only
  split
  · rename_i h
    simp only [Sparse.eval_nil]
    refine (Finset.sum_eq_zero fun z _ ↦ ?_).symm
    unfold f
    rw [← integerCoeff_cast, integerCoeff_zero_of_disjoint _ _ _ h.1 h.2.1 h.2.2.1 h.2.2.2,
      Int.cast_zero, zero_smul]
  · change Sparse.eval (V ∘ E) (L.zipIdx.filterMap _) = _
    rw [he L.zipIdx hentry, ← List.map_map, List.zipIdx_map_fst,
      ← List.sum_toFinset _ (basisList_nodup n k), hu]

/-- Translate a checker residual to the residual from the table interface. -/
theorem defect_indexedTable (n k : ℕ) [NeZero k] (m : Product A)
    (V : Entry n k → A) (key : Pair) :
    defect (doubled m) (V ∘ basisEntry n k) (indexedTable n k) key =
      pairError m V (basisEntry n k key.1) (basisEntry n k key.2) := by
  simp only [defect, pairError, doubled, eval_indexedTable,
    Function.comp_apply, LinearMap.smul_apply]

/-- The seed selection is executable. -/
instance {n k : ℕ} (a b : Entry n k) : Decidable (ExactSeed a b) := by
  unfold ExactSeed
  infer_instance

/-- Initial pairs are determined by their entry labels. -/
instance {n k : ℕ} (a b : Entry n k) : Decidable (Seed a b) := by
  unfold Seed
  infer_instance

/-- Exact defining products have zero cost. Other initial pairs retain their common bound. -/
def initialCosts (n k : ℕ) [NeZero k] : Costs := fun key ↦
  let a := basisEntry n k key.1
  let b := basisEntry n k key.2
  if ExactSeed a b then some 0 else if Seed a b then some (10 ^ 14) else none

/-- The two premises on seed residuals give a valid initial lookup. -/
theorem initialCosts_valid (n k : ℕ) [NeZero k] {m : Product A} {s : ℝ}
    (V : Entry n k → A) (hV : ∀ a b, Seed a b → ‖pairError m V a b‖ ≤ seedBound * s)
    (hzero : ∀ a b, ExactSeed a b → pairError m V a b = 0) :
    Valid (doubled m) (V ∘ basisEntry n k) (indexedTable n k) s (initialCosts n k) := by
  intro key w hw
  rw [defect_indexedTable]
  simp only [initialCosts] at hw
  split at hw
  · rename_i h
    obtain rfl := Option.some.inj hw
    simp [hzero _ _ h]
  · split at hw
    · rename_i h
      obtain rfl := Option.some.inj hw
      have hbound := hV _ _ h
      norm_num [seedBound] at hbound ⊢
      exact hbound
    · contradiction

end AlmostIdempotent.N2.ReplayChecker
