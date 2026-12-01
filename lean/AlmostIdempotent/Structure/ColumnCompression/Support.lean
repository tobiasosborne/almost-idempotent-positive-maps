/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Grid

/-!
# Projection to the enlarged support

The old corner and the chosen unit link satisfy the one-cluster symbol at the enlarged
support. Apply the corresponding zero-symbol differences directly to fixed points of the
old corner and mixed projections.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

omit [FiniteDimensional ℝ A] in
/-- An idempotent endomorphism fixes each vector in its range. -/
theorem idempotentFixed (P : Module.End ℝ A) (hp : P ^ 2 = P) (x : P.range) : P x = (x : A) := by
  obtain ⟨y, hy⟩ := x.property
  rw [← hy]
  change (P ^ 2) y = P y
  rw [hp]

/-- The enlarged projection nearly fixes the old range. -/
theorem projectOld (S : Finset (Fin r)) {j : Fin r} (hj : j ∉ S) (x : d.B S) :
    ‖d.Q (insert j S) x - (x : A)‖ ≤ grid h * ‖x‖ := by
  let B : Fin 3 → Finset (Fin r) := ![S, {j}, ∅]
  have hb : Pairwise fun i k ↦ Disjoint (B i) (B k) := by
    intro i k hik
    fin_cases i <;> fin_cases k <;> simp_all [B]
  let terms : List (ℝ × List GridLetter) :=
    [(1, [.corner {0, 1}, .corner {0}]), (-1, [.corner {0}])]
  have hs : ∀ a : Fin 3 → Fin 3, (∑ i, (a i).val) ≤ 2 →
      (terms.map (fun q ↦ q.1 * (q.2.map (GridLetter.symbol a)).prod)).sum = 0 := by
    intro a ha
    rw [Fin.sum_univ_three] at ha
    generalize h₀ : a 0 = i at ha ⊢
    generalize h₁ : a 1 = k at ha ⊢
    fin_cases i <;> fin_cases k <;>
      norm_num [terms, GridLetter.symbol, h₀, h₁] at * <;> omega
  have hh := gridRule d B hb terms (by simp [terms]) (by norm_num [terms]) hs x
  have hf := idempotentFixed _ (cornerProjection d S).1 x
  simpa [terms, GridLetter.eval, B, Finset.biUnion_insert, hf, sub_eq_add_neg] using hh

/-- The enlarged projection nearly fixes the range of the ordered link operator. -/
theorem projectLink (S : Finset (Fin r)) {i j : Fin r} (hi : i ∈ S) (hj : j ∉ S)
    (x : d.E {i} {j}) : ‖d.Q (insert j S) x - (x : A)‖ ≤ grid h * ‖x‖ := by
  let B : Fin 3 → Finset (Fin r) := ![{i}, S.erase i, {j}]
  have hij : i ≠ j := fun hh ↦ hj (hh ▸ hi)
  have hc : j ∉ S.erase i := fun h ↦ hj (Finset.mem_of_mem_erase h)
  have hb : Pairwise fun i k ↦ Disjoint (B i) (B k) := by
    intro a b hab
    fin_cases a <;> fin_cases b <;> simp_all [B, Ne.symm hij]
  let M := GridLetter.mixed {0} {2} (by decide)
  let terms : List (ℝ × List GridLetter) :=
    [(1, [.corner {0, 1, 2}, M]), (-1, [M])]
  have hs : ∀ a : Fin 3 → Fin 3, (∑ i, (a i).val) ≤ 2 →
      (terms.map (fun q ↦ q.1 * (q.2.map (GridLetter.symbol a)).prod)).sum = 0 := by
    intro a ha
    rw [Fin.sum_univ_three] at ha
    generalize h₀ : a 0 = u at ha ⊢
    generalize h₁ : a 1 = v at ha ⊢
    generalize h₂ : a 2 = w at ha ⊢
    fin_cases u <;> fin_cases v <;> fin_cases w <;>
      norm_num [terms, M, GridLetter.symbol, h₀, h₁, h₂] at *
  have hh := gridRule d B hb terms (by simp [terms]) (by norm_num [terms]) hs x
  have hdis : Disjoint ({i} : Finset (Fin r)) {j} := by simpa
  have hf := idempotentFixed _ (mixedProjection d {i} {j} hdis).1 x
  simpa [terms, M, GridLetter.eval, B, Finset.biUnion_insert, hf,
    Finset.insert_eq_of_mem hi, sub_eq_add_neg] using hh

end AlmostIdempotent.N2
