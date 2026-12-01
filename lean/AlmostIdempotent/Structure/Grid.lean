/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.GridRule
public import AlmostIdempotent.Structure.Grid.Nodes
public import AlmostIdempotent.Structure.Grid.Rank

/-!
# Three-block spectral comparisons (t2-effective 1)

Ranges are submodules of the same ambient space throughout.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

open GridRank

/-- Test the comparison maps by applying the word calculus to the two scalar identities. -/
private theorem letter_row {k : ℕ} (hk : k ≤ 3) (b : Fin 3 → Finset (Fin r))
    (hb : Pairwise fun i j ↦ Disjoint (b i) (b j)) (P : GridLetter) (Q : Fin k → GridLetter)
    (hp : (P.eval d b) ^ 2 = P.eval d b) (hq : ∀ i, ((Q i).eval d b) ^ 2 = (Q i).eval d b)
    (hs : ∀ a : Fin 3 → Fin 3, (∑ i, (a i).val) ≤ 2 →
      P.symbol a = ∑ i, (Q i).symbol a)
    (hm : ∀ (i j : Fin k) (a : Fin 3 → Fin 3), (∑ l, (a l).val) ≤ 2 →
      (Q i).symbol a * (P.symbol a * (Q j).symbol a) =
        if i = j then (Q j).symbol a else 0) :
    Module.finrank ℝ (P.eval d b).range = ∑ i, Module.finrank ℝ ((Q i).eval d b).range := by
  obtain ⟨hs₀, hsmall⟩ := grid_small d
  have hk' : (k : ℝ) ≤ 3 := by exact_mod_cast hk
  apply finrank_range_row _ _ hs₀ ((mul_le_mul_of_nonneg_right hk' hs₀).trans_lt hsmall)
    (by linarith) hp hq
  · intro i j
    let c : ℝ := if i = j then -1 else 0
    let ts : List (ℝ × List GridLetter) := [(1, [Q i, P, Q j]), (c, [Q j])]
    have hc : |c| ≤ 1 := by by_cases h : i = j <;> simp [c, h]
    have hw := gridRule d b hb ts (by simp [ts]) (by simp [ts]; linarith)
      (by
        intro a ha
        have := hm i j a ha
        by_cases h : i = j <;> simp_all [ts, c])
    intro x
    by_cases h : i = j <;> simpa [ts, c, h, sub_eq_add_neg, mul_apply_eq_comp] using hw x
  · let ts : List (ℝ × List GridLetter) :=
      (1, [P]) :: List.ofFn (fun i ↦ ((-1 : ℝ), [Q i]))
    have hw := gridRule d b hb ts (by simp [ts, List.mem_ofFn])
      (by simp [ts, List.map_ofFn, Function.comp_def]; linarith)
      (by intro a ha; simp [ts, List.map_ofFn, List.sum_ofFn, Function.comp_def, hs a ha])
    intro x
    simpa [ts, List.map_ofFn, List.sum_ofFn, Function.comp_def, LinearMap.sum_apply,
      sub_eq_add_neg] using hw x

/-- All grid letters occurring in the dimension comparison are projections. -/
private theorem letter_idempotent (b : Fin 3 → Finset (Fin r))
    (hb : Pairwise fun i j ↦ Disjoint (b i) (b j)) (P : GridLetter)
    (hp : ∀ s, P ≠ .multiplier s) : (P.eval d b) ^ 2 = P.eval d b := by
  cases P with
  | multiplier s => exact (hp s rfl).elim
  | corner s => exact (cornerProjection d _).1
  | mixed s t h =>
    exact (mixedProjection d _ _ (disjoint_supports b hb h)).1

-- Enumerate the retained symbol triples after evaluating the finitely many supports.
local macro "grid_values" : tactic => `(tactic|
  (intro a ha
   apply retained_cases a ha
   simp only [retainedNodes, List.forall_mem_cons, List.forall_mem_nil, and_true]
   repeat' apply And.intro
   all_goals norm_num [GridLetter.symbol, Finset.sum_insert, Fin.sum_univ_succ]))

/-- Finite rank of the range, viewed as a function of its ambient projection. -/
private noncomputable def rangeRank (P : Module.End ℝ A) := Module.finrank ℝ P.range

/-- The union corner splits into the two corners and their mixed space. -/
private theorem corner_row (b : Fin 3 → Finset (Fin r))
    (hb : Pairwise fun i j ↦ Disjoint (b i) (b j)) :
    rangeRank (d.Q (({0, 1} : Finset (Fin 3)).biUnion b)) =
      rangeRank (d.Q (({0} : Finset (Fin 3)).biUnion b)) +
        rangeRank (d.Q (({1} : Finset (Fin 3)).biUnion b)) +
        rangeRank (d.H (({0} : Finset (Fin 3)).biUnion b) (({1} : Finset (Fin 3)).biUnion b)) := by
  let q₀ := GridLetter.corner {0}
  let q₁ := GridLetter.corner {1}
  let p := GridLetter.corner {0, 1}
  let h₀₁ := GridLetter.mixed {0} {1} (by decide)
  have row := letter_row d (k := 3) (by decide) b hb p ![q₀, q₁, h₀₁]
    (letter_idempotent d b hb _ (by simp [p]))
    (by intro i; fin_cases i <;> apply letter_idempotent d b hb <;> simp [q₀, q₁, h₀₁])
    (by dsimp [p, q₀, q₁, h₀₁]; grid_values)
    (by intro i j; fin_cases i <;> fin_cases j <;> dsimp [p, q₀, q₁, h₀₁] <;> grid_values)
  rw [Fin.sum_univ_three] at row
  exact row

/-- Mixed dimension is additive in the support of the first factor. -/
private theorem mixed_row (b : Fin 3 → Finset (Fin r))
    (hb : Pairwise fun i j ↦ Disjoint (b i) (b j)) :
    rangeRank (d.H (({0, 1} : Finset (Fin 3)).biUnion b) (({2} : Finset (Fin 3)).biUnion b)) =
      rangeRank (d.H (({0} : Finset (Fin 3)).biUnion b) (({2} : Finset (Fin 3)).biUnion b)) +
      rangeRank (d.H (({1} : Finset (Fin 3)).biUnion b) (({2} : Finset (Fin 3)).biUnion b)) := by
  let h₀₂ := GridLetter.mixed {0} {2} (by decide)
  let h₁₂ := GridLetter.mixed {1} {2} (by decide)
  let h₂ := GridLetter.mixed {0, 1} {2} (by decide)
  have row := letter_row d (k := 2) (by decide) b hb h₂ ![h₀₂, h₁₂]
    (letter_idempotent d b hb _ (by simp [h₂]))
    (by intro i; fin_cases i <;> apply letter_idempotent d b hb <;> simp [h₀₂, h₁₂])
    (by dsimp [h₂, h₀₂, h₁₂]; grid_values)
    (by intro i j; fin_cases i <;> fin_cases j <;> dsimp [h₂, h₀₂, h₁₂] <;> grid_values)
  rw [Fin.sum_univ_two] at row
  exact row

/-- Transposing the mixed letter preserves the rank of its range. -/
private theorem transpose_row (b : Fin 3 → Finset (Fin r))
    (hb : Pairwise fun i j ↦ Disjoint (b i) (b j)) :
    rangeRank (d.H (({0} : Finset (Fin 3)).biUnion b) (({1} : Finset (Fin 3)).biUnion b)) =
      rangeRank (d.H (({1} : Finset (Fin 3)).biUnion b) (({0} : Finset (Fin 3)).biUnion b)) := by
  let h₀₁ := GridLetter.mixed {0} {1} (by decide)
  let h₁₀ := GridLetter.mixed {1} {0} (by decide)
  have row := letter_row d (k := 1) (by decide) b hb h₀₁ (fun _ ↦ h₁₀)
    (letter_idempotent d b hb _ (by simp [h₀₁]))
    (by intro i; apply letter_idempotent d b hb; simp [h₁₀])
    (by dsimp [h₀₁, h₁₀]; grid_values)
    (by intro i j; have := Subsingleton.elim i j; subst j; dsimp [h₀₁, h₁₀]; grid_values)
  rw [Fin.sum_univ_one] at row
  exact row

/-- Dimension comparisons for ordered dictionary ranges (t2-effective 1.2). -/
theorem gridDimensions (S T W : Finset (Fin r)) (hst : Disjoint S T) (hsw : Disjoint S W)
    (htw : Disjoint T W) :
    Module.finrank ℝ (d.B (S ∪ T)) = Module.finrank ℝ (d.B S) + Module.finrank ℝ (d.B T) +
      d.mixedDim S T ∧ d.mixedDim (S ∪ T) W = d.mixedDim S W + d.mixedDim T W ∧
      d.mixedDim S T = d.mixedDim T S := by
  classical
  let b : Fin 3 → Finset (Fin r) := ![S, T, W]
  have hb : Pairwise fun i j ↦ Disjoint (b i) (b j) := by
    intro i j hij
    fin_cases i <;> fin_cases j <;> simp_all [b, disjoint_comm]
  have b₀ : ({0} : Finset (Fin 3)).biUnion b = S := by rw [Finset.singleton_biUnion]; rfl
  have b₁ : ({1} : Finset (Fin 3)).biUnion b = T := by rw [Finset.singleton_biUnion]; rfl
  have b₂ : ({2} : Finset (Fin 3)).biUnion b = W := by rw [Finset.singleton_biUnion]; rfl
  have b₀₁ : ({0, 1} : Finset (Fin 3)).biUnion b = S ∪ T := by
    rw [Finset.biUnion_insert, b₁]; rfl
  have hc := corner_row d b hb
  have hm := mixed_row d b hb
  have ht := transpose_row d b hb
  rw [b₀₁, b₀, b₁] at hc
  rw [b₀₁, b₀, b₁, b₂] at hm
  rw [b₀, b₁] at ht
  exact ⟨hc, hm, ht⟩

/-- The ambient multiplier at the first corner acts near one on its own range and
near zero on a disjoint range, by the two grid words of length two. -/
private theorem range_residuals (S T : Finset (Fin r)) (hst : Disjoint S T)
    (x : d.B S) (y : d.B T) :
    ‖m (d.p S) x - x‖ ≤ grid h * ‖(x : A)‖ ∧ ‖m (d.p S) y‖ ≤ grid h * ‖(y : A)‖ := by
  let b : Fin 3 → Finset (Fin r) := ![S, T, ∅]
  have hb : Pairwise fun i j ↦ Disjoint (b i) (b j) := by
    intro i j hij
    fin_cases i <;> fin_cases j <;> simp_all [b, disjoint_comm]
  let L := GridLetter.multiplier {0}
  let P := GridLetter.corner {0}
  let Q := GridLetter.corner {1}
  have b₀ : ({0} : Finset (Fin 3)).biUnion b = S := by rw [Finset.singleton_biUnion]; rfl
  have b₁ : ({1} : Finset (Fin 3)).biUnion b = T := by rw [Finset.singleton_biUnion]; rfl
  constructor
  · have hh := gridRule d b hb [(1, [L, P]), (-1, [P])] (by simp) (by norm_num)
      (by dsimp [L, P]; grid_values) x
    simpa [L, P, GridLetter.eval, b₀, mul_apply_eq_comp, sub_eq_add_neg,
      fixes_range _ (cornerProjection d S).1 x] using hh
  · have hh := gridRule d b hb [(1, [L, Q])] (by simp) (by norm_num)
      (by dsimp [L, Q]; grid_values) y
    simpa [L, Q, GridLetter.eval, b₀, b₁, mul_apply_eq_comp,
      fixes_range _ (cornerProjection d T).1 y] using hh

/-- Two evaluations of the multiplier on the product of corner contractions. -/
private theorem cross_contractions (S T : Finset (Fin r)) (hst : Disjoint S T)
    (x : d.B S) (y : d.B T) (hx : ‖(x : A)‖ ≤ 1) (hy : ‖(y : A)‖ ≤ 1) :
    ‖m x y‖ ≤ crossBound * grid h := by
  let p := d.p S
  obtain ⟨hp, hd⟩ := d.partial_bounds S
  obtain ⟨hd₀, -, ht, -⟩ := d.defect_bounds
  obtain ⟨hs₀, -⟩ := grid_small d
  obtain ⟨hxx, hyy⟩ := range_residuals d S T hst x y
  have hx' : ‖m p x - x‖ ≤ grid h := hxx.trans (mul_le_of_le_one_right hs₀ hx)
  have hy' : ‖m p y‖ ≤ grid h := hyy.trans (mul_le_of_le_one_right hs₀ hy)
  have hscale : 100 * t h ≤ grid h := by
    have ht₀ : 0 ≤ t h := (add_nonneg d.nonneg hd₀).trans ht
    unfold grid gridFactor
    gcongr; norm_num
  have hcomm (z w : A) (hz : ‖z‖ ≤ 1) (hw : ‖w‖ ≤ 1) (a : ℝ) (ha : a = 0 ∨ a = 1)
      (hr : ‖m p z - a • z‖ ≤ grid h) : ‖mulCommutator m p z w‖ ≤ 33 * grid h := by
    have hc := d.endpoint_commutator hp hz a ha w
    have hpos : 0 ≤ 28 * h + 8 * ‖m p p - p‖ + 32 * ‖m p z - a • z‖ := by
      have := d.nonneg
      positivity
    apply (hc.trans (mul_le_of_le_one_right hpos hw)).trans
    dsimp only [p] at *
    linarith [d.nonneg]
  have hc₁ := hcomm x y hx hy 1 (Or.inr rfl) (by simpa using hx')
  have hc₂ := hcomm y x hy hx 0 (Or.inl rfl) (by simpa using hy')
  have hm₁ : ‖m x (m p y)‖ ≤ 2 * grid h := by
    apply (d.mul_bound ..).trans
    calc
      _ ≤ 2 * 1 * grid h := by gcongr
      _ = _ := by ring
  have hm₂ : ‖m y (m p x - x)‖ ≤ 2 * grid h := by
    apply (d.mul_bound ..).trans
    calc
      _ ≤ 2 * 1 * grid h := by gcongr
      _ = _ := by ring
  have hid : m x y = mulCommutator m p x y + m x (m p y) -
      mulCommutator m p y x - m y (m p x - x) := by
    simp only [mulCommutator, map_sub, d.algebra.comm (y : A) x]
    abel
  have hh := (norm_sub_le (mulCommutator m p x y + m x (m p y) - mulCommutator m p y x)
    (m y (m p x - x))).trans (add_le_add ((norm_sub_le ..).trans
      (add_le_add (norm_add_le ..) le_rfl)) le_rfl)
  rw [← hid] at hh
  unfold crossBound
  linarith

/-- Disjoint one-spaces have small cross products even when linked (t2-effective 4.3). -/
theorem crossProduct (S T : Finset (Fin r)) (hst : Disjoint S T) (x : d.B S) (y : d.B T) :
    ‖m x y‖ ≤ crossBound * grid h * ‖x‖ * ‖y‖ := by
  by_cases hx : x = 0
  · simp [hx]
  by_cases hy : y = 0
  · simp [hy]
  have hx₀ := norm_pos_iff.mpr hx
  have hy₀ := norm_pos_iff.mpr hy
  have hh := cross_contractions d S T hst (‖x‖⁻¹ • x) (‖y‖⁻¹ • y)
    (by
      change ‖‖x‖⁻¹ • x‖ ≤ 1
      rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ hx₀.ne'])
    (by
      change ‖‖y‖⁻¹ • y‖ ≤ 1
      rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ hy₀.ne'])
  simp only [Submodule.coe_smul, map_smul, LinearMap.smul_apply,
    norm_smul, norm_inv, norm_norm] at hh
  field_simp [hx₀.ne', hy₀.ne'] at hh
  linarith

end AlmostIdempotent.N2
