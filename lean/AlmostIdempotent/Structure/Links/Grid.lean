/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Maximal
public import AlmostIdempotent.Structure.ApproxHurwitz
import Mathlib.Data.Fin.VecNotation
import Mathlib.Tactic.FinCases

/-!
# Multipliers on mixed dictionary ranges

## Implementation notes

Apply the three-block word rule to a vector fixed by the ordered mixed projection.
The only contributing symbol has half eigenvalue at each endpoint.
-/

@[expose] public section

namespace AlmostIdempotent.N2.Links

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

omit [FiniteDimensional ℝ A] in
include d in
/-- Distortion and ambient defect are both dominated by the grid error. -/
theorem gridBounds : h ≤ grid h ∧ resetBound * h ≤ grid h ∧ grid h ≤ 1 / 10 ^ 8 := by
  have hr : 1 ≤ resetBound := le_max_left 1 _
  have hb : 1 ≤ cornerD := by unfold cornerD cornerFactor modFactor; linarith
  have hh : h ≤ resetBound * h := by simpa using mul_le_mul_of_nonneg_right hr d.nonneg
  have ht : resetBound * h ≤ t h := by
    calc
      _ ≤ (resetBound * h) * cornerD := le_mul_of_one_le_right d.distortion_nonneg hb
      _ = _ := mul_right_comm ..
  have hg : t h ≤ grid h := by
    unfold grid
    exact le_mul_of_one_le_left (d.distortion_nonneg.trans ht) (by norm_num [gridFactor])
  refine ⟨hh.trans (ht.trans hg), ht.trans hg, ?_⟩
  have hs := (ApproxHurwitz.tensorSmall d.nonneg d.small).2
  norm_num [tensorError, tensorFactor, edgeError, edgeFactor, ApproxHurwitz.radius] at hs
  linarith

omit [FiniteDimensional ℝ A] in
/-- The sum of two different atoms is the image of their joint indicator. -/
theorem pairSum {i j : Fin r} (hij : i ≠ j) : d.p {i, j} = d.p {i} + d.p {j} := by
  unfold Diagonal.p
  rw [← map_add]
  congr 1
  funext k
  by_cases hi : k = i <;> by_cases hj : k = j <;> simp_all

omit [FiniteDimensional ℝ A] in
/-- A nonempty partial sum has norm at least one minus the diagonal distortion. -/
theorem partialNormLower (S : Finset (Fin r)) (hs : S.Nonempty) :
    1 - resetBound * h ≤ ‖d.p S‖ := by
  obtain ⟨i, hi⟩ := hs
  let v : Diag r := fun j ↦ if j ∈ S then 1 else 0
  have hn : 1 ≤ ‖v‖ := by simpa [v, hi] using norm_le_pi_norm v i
  exact (le_mul_of_one_le_right (by linarith [d.distortion_le]) hn).trans (d.incl.norm_ge v)

omit [FiniteDimensional ℝ A] in
/-- The diagonal product of indicators on disjoint supports vanishes. -/
theorem disjointAtoms (S T : Finset (Fin r)) (hd : Disjoint S T) :
    ‖m (d.p S) (d.p T)‖ ≤ resetBound * h := by
  let v (U : Finset (Fin r)) : Diag r := fun j ↦ if j ∈ U then 1 else 0
  have hn (U) : ‖v U‖ ≤ 1 := by
    refine (pi_norm_le_iff_of_nonneg zero_le_one).2 (fun j ↦ ?_)
    by_cases hj : j ∈ U <;> simp [v, hj]
  have hz : v S * v T = 0 := by
    ext j
    by_cases hj : j ∈ S
    · simp [v, hj, Finset.disjoint_left.mp hd hj]
    · simp [v, hj]
  have H := d.incl.map_mul (v S) (v T)
  rw [hz, map_zero, sub_zero] at H
  refine H.trans ?_
  calc
    _ ≤ resetBound * h * 1 * 1 := by gcongr <;> first | apply hn | simpa using d.distortion_nonneg
    _ = _ := by ring

/-- On an ordered edge, the third disjoint multiplier is zero to grid accuracy and the
two endpoint multipliers act by one half. -/
theorem mixedAction (S T U : Finset (Fin r)) (hst : Disjoint S T) (hsu : Disjoint S U)
    (htu : Disjoint T U) (x : d.E S T) :
    ‖m (d.p S) x - (1 / 2 : ℝ) • (x : A)‖ ≤ grid h * ‖x‖ ∧
    ‖m (d.p T) x - (1 / 2 : ℝ) • (x : A)‖ ≤ grid h * ‖x‖ ∧
    ‖m (d.p U) x‖ ≤ grid h * ‖x‖ := by
  let blocks : Fin 3 → Finset (Fin r) := ![S, T, U]
  have hdis : Pairwise (fun i j ↦ Disjoint (blocks i) (blocks j)) := by
    intro i j hij
    fin_cases i <;> fin_cases j <;>
      first | exact (hij rfl).elim | exact hst | exact hst.symm | exact hsu | exact hsu.symm |
        exact htu | exact htu.symm
  let H := GridLetter.mixed {0} {1} (by decide)
  have hfix : d.H S T x = x := by
    obtain ⟨z, hz⟩ := x.property
    rw [← hz]
    exact LinearMap.congr_fun (by simpa [sq] using (mixedProjection d S T hst).1 :
      d.H S T * d.H S T = d.H S T) z
  have one (k : Fin 3) (a : ℝ) (ha : a = if k = 2 then 0 else 1 / 2) :
      ‖m (d.p (blocks k)) x - a • (x : A)‖ ≤ grid h * ‖x‖ := by
    subst a
    let terms : List (ℝ × List GridLetter) :=
      [(1, [.multiplier {k}, H]), (-(if k = 2 then 0 else 1 / 2), [H])]
    have hc : (terms.map (fun q ↦ |q.1|)).sum ≤ 20 := by
      fin_cases k <;> norm_num [terms]
    have hz (v : Fin 3 → Fin 3) (hv : (∑ i, (v i).val) ≤ 2) :
        (terms.map (fun q ↦ q.1 * (q.2.map (GridLetter.symbol v)).prod)).sum = 0 := by
      simp only [Fin.sum_univ_three] at hv
      by_cases h₀ : (v 0).val = 0
      · simp [terms, H, GridLetter.symbol, h₀]
      by_cases h₁ : (v 1).val = 0
      · simp [terms, H, GridLetter.symbol, h₁]
      have h₀' : (v 0).val = 1 := by omega
      have h₁' : (v 1).val = 1 := by omega
      have h₂' : (v 2).val = 0 := by omega
      fin_cases k <;> norm_num [terms, H, GridLetter.symbol, h₀', h₁', h₂']
    have hh := gridRule d blocks hdis terms (by simp [terms]) hc hz (x : A)
    by_cases hk : k = 2 <;>
      simpa [terms, H, GridLetter.eval, blocks, hfix, sub_eq_add_neg, hk] using hh
  refine ⟨one 0 _ (by norm_num), one 1 _ (by norm_num), ?_⟩
  simpa [blocks] using one 2 0 (by simp)

end AlmostIdempotent.N2.Links
