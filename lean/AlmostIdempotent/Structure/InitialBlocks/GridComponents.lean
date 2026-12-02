/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Links

/-!
# The six grid projections of a triangle

## Implementation notes

On the retained grid each letter is supported on one joint spectral value. Using a word of
length three recovers each individual component directly from the projected sum.
-/

@[expose] public section

namespace AlmostIdempotent.N2.TriangleGrid

/-- The diagonal letters followed by the ordered edges 01, 12, 02. -/
def letter : Fin 6 → GridLetter :=
  ![.corner {0}, .corner {1}, .corner {2}, .mixed {0} {1} (by decide),
    .mixed {1} {2} (by decide), .mixed {0} {2} (by decide)]

/-- Base-three code for the unique retained node of each letter. -/
private def code : Fin 6 → ℕ := ![2, 6, 18, 4, 12, 10]

/-- At each retained node the coordinate symbol is its characteristic function. -/
private theorem symbol_eq (u : Fin 6) (a : Fin 3 → Fin 3) (ha : (∑ i, (a i).val) ≤ 2) :
    (letter u).symbol a = if (a 0).val + 3 * (a 1).val + 9 * (a 2).val = code u then 1 else 0 := by
  apply GridRank.retained_cases a ha
  simp only [GridRank.retainedNodes, List.forall_mem_cons]
  fin_cases u <;> norm_num [code, letter, GridLetter.symbol]

/-- The total corner fixes each coordinate symbol. -/
private theorem total_eq (u : Fin 6) (a : Fin 3 → Fin 3) (ha : (∑ i, (a i).val) ≤ 2) :
    (GridLetter.corner Finset.univ).symbol a * (letter u).symbol a = (letter u).symbol a := by
  rw [symbol_eq u a ha]
  split_ifs with hc
  · have H : (∑ i, (a i).val) = 2 := by
      by_contra h
      rw [Fin.sum_univ_three] at ha h
      fin_cases u <;> simp [code] at hc <;> omega
    have H' : (∑ i, (a i).val / (2 : ℝ)) = 1 := by
      rw [← Finset.sum_div, ← Nat.cast_sum, H]
      norm_num
    norm_num [GridLetter.symbol, H']
  · simp

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)
variable (b : Fin 3 → Finset (Fin r)) (hb : Pairwise fun i j ↦ Disjoint (b i) (b j))

include hb

/-- The corner almost fixes a vector fixed by one of the six coordinate projections. -/
theorem move (u : Fin 6) (x : A) (hx : (letter u).eval d b x = x) :
    ‖d.Q (Finset.univ.biUnion b) x - x‖ ≤ grid h * ‖x‖ := by
  let ts : List (ℝ × List GridLetter) := [(1, [.corner Finset.univ, letter u]), (-1, [letter u])]
  have H := gridRule d b hb ts (by simp [ts]) (by norm_num [ts])
    (by intro a ha; simp [ts, total_eq u a ha]) x
  change ‖(.corner Finset.univ : GridLetter).eval d b x - x‖ ≤ _
  simpa [ts, mul_apply_eq_comp, hx, sub_eq_add_neg] using H

/-- Projecting one coordinate through the corner and reading a second gives the Kronecker
delta up to one grid tolerance. -/
theorem recover (u v : Fin 6) (x : A) (hx : (letter v).eval d b x = x) :
    ‖(letter u).eval d b (d.Q (Finset.univ.biUnion b) x) - (if u = v then x else 0)‖ ≤
      grid h * ‖x‖ := by
  let c : ℝ := if u = v then -1 else 0
  let ts : List (ℝ × List GridLetter) :=
    [(1, [letter u, .corner Finset.univ, letter v]), (c, [letter v])]
  have hc : |c| ≤ 1 := by by_cases huv : u = v <;> simp [c, huv]
  have H := gridRule d b hb ts (by simp [ts]) (by simp [ts]; linarith) (by
    intro a ha
    simp only [ts, List.map_cons, List.map_nil, List.prod_cons, List.prod_nil, List.sum_cons,
      List.sum_nil, mul_one, one_mul, add_zero]
    rw [total_eq v a ha]
    simp only [symbol_eq u a ha, symbol_eq v a ha]
    have inj : Function.Injective code := by decide
    by_cases huv : u = v
    · subst v; simp [c]; split <;> norm_num
    · have hcode : code u ≠ code v := fun h ↦ huv (inj h)
      by_cases h : (a 0).val + 3 * (a 1).val + 9 * (a 2).val = code u
      · simp [c, huv, h, hcode]
      · simp [c, huv, h]) x
  change ‖(letter u).eval d b ((.corner Finset.univ : GridLetter).eval d b x) - _‖ ≤ _
  by_cases huv : u = v <;>
    simpa [ts, c, huv, mul_apply_eq_comp, hx, sub_eq_add_neg] using H

end AlmostIdempotent.N2.TriangleGrid
