/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Grid
public import AlmostIdempotent.Structure.NormTest
public import AlmostIdempotent.Structure.Maximal.Budgets

/-!
# Projection and dimension estimates for a binary merge

The summands and the merged corner are all subspaces of the original working algebra.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- The diagonal projections fix their ranges. -/
theorem cornerFixed (S : Finset (Fin r)) (x : d.B S) : d.Q S x = x := by
  obtain ⟨y, hy⟩ := x.property
  have H := DFunLike.congr_fun (cornerProjection d S).1 y
  simpa only [pow_two, mul_apply_eq_comp, hy] using H

/-- On one summand the union projection is close to the identity and the disjoint
projection is small. Both estimates use words of length two. -/
theorem mergeProjectionBounds (S T : Finset (Fin r)) (hd : Disjoint S T) (x : d.B S) :
    ‖d.Q (S ∪ T) x - (x : A)‖ ≤ grid h * ‖x‖ ∧ ‖d.Q T x‖ ≤ grid h * ‖x‖ := by
  let blocks : Fin 3 → Finset (Fin r) := ![S, T, ∅]
  have hb : Pairwise (fun i j ↦ Disjoint (blocks i) (blocks j)) := by
    intro i j hij
    fin_cases i <;> fin_cases j <;> simp_all [blocks, Matrix.cons_val, hd.symm]
  let P := GridLetter.corner {0, 1}
  let Q := GridLetter.corner {0}
  let R := GridLetter.corner {1}
  have evalP : P.eval d blocks = d.Q (S ∪ T) := by simp [P, GridLetter.eval, blocks]
  have evalQ : Q.eval d blocks = d.Q S := by simp [Q, GridLetter.eval, blocks]
  have evalR : R.eval d blocks = d.Q T := by simp [R, GridLetter.eval, blocks]
  have symb (a : Fin 3 → Fin 3) (ha : (∑ i, (a i).val) ≤ 2) :
      P.symbol a * Q.symbol a - Q.symbol a = 0 ∧ R.symbol a * Q.symbol a = 0 := by
    simp only [Fin.sum_univ_three] at ha
    have H (i : Fin 3) : (a i).val < 3 := (a i).isLt
    have hor : (a 0).val = 0 ∨ (a 0).val = 1 ∨ ((a 0).val = 2 ∧ (a 1).val = 0) := by
      have := H 0
      omega
    rcases hor with hz | ho | ⟨ht, ht'⟩ <;>
      norm_num [P, Q, R, GridLetter.symbol, *]
  constructor
  · have H := gridRule d blocks hb [(1, [P, Q]), (-1, [Q])] (by simp) (by norm_num)
      (fun a ha ↦ by simpa [sub_eq_add_neg] using (symb a ha).1) x
    simpa [evalP, evalQ, sub_eq_add_neg, cornerFixed d S x, mul_apply_eq_comp] using H
  · have H := gridRule d blocks hb [(1, [R, Q])] (by simp) (by norm_num)
      (fun a ha ↦ by simpa using (symb a ha).2) x
    simpa [evalR, evalQ, cornerFixed d S x, mul_apply_eq_comp] using H

/-- Additivity of the mixed dimension over disjoint supports. -/
private theorem mixedDimSum (S T : Finset (Fin r)) (hd : Disjoint S T) :
    d.mixedDim S T = ∑ i ∈ S, d.mixedDim {i} T := by
  classical
  induction S using Finset.induction_on with
  | empty =>
    have H := (gridDimensions d ∅ ∅ T (by simp) (by simp) (by simp)).2.1
    simp at H
    simpa using H
  | @insert i S hi ih =>
    have ⟨hiT, hST⟩ := Finset.disjoint_insert_left.mp hd
    have H := (gridDimensions d {i} S T (by simpa) (by simpa) hST).2.1
    simpa [hi, ih hST] using H

/-- Unlinked supports have zero mixed dimension, independently of their cardinalities. -/
theorem mixedDimZero (S T : Finset (Fin r)) (hd : Disjoint S T)
    (hz : ∀ i ∈ S, ∀ j ∈ T, ¬ d.Linked i j) : d.mixedDim S T = 0 := by
  rw [mixedDimSum d S T hd]
  refine Finset.sum_eq_zero fun i hi ↦ ?_
  have hiT : Disjoint ({i} : Finset _) T := Finset.disjoint_singleton_left.mpr
    (Finset.disjoint_left.mp hd hi)
  have symmDim (U V : Finset (Fin r)) (hUV : Disjoint U V) :=
    (gridDimensions d U V ∅ hUV (by simp) (by simp)).2.2
  rw [symmDim _ _ hiT, mixedDimSum d T {i} hiT.symm]
  refine Finset.sum_eq_zero fun j hj ↦ ?_
  have hji : Disjoint ({j} : Finset _) {i} := Finset.disjoint_singleton_left.mpr
    (Finset.disjoint_left.mp hiT.symm hj)
  rw [symmDim _ _ hji]
  have hbot : d.E {i} {j} = ⊥ := by
    by_contra hn
    exact hz i hi j hj (Or.inr hn)
  simp [Diagonal.mixedDim, hbot]

/-- Compose the two component maps with the explicit projection onto their union. -/
noncomputable def projectedSum {J K : Type*} [AddCommGroup J] [Module ℝ J]
    [AddCommGroup K] [Module ℝ K] {S T : Finset (Fin r)}
    (u : J →ₗ[ℝ] d.B S) (v : K →ₗ[ℝ] d.B T) : J × K →ₗ[ℝ] d.B (S ∪ T) :=
  (d.Q (S ∪ T)).rangeRestrict.comp
    (((d.B S).subtype.comp u).coprod ((d.B T).subtype.comp v))

/-- The binary projected sum preserves the designated unit. -/
theorem projectedSumUnit {a b : ModelSpec} {S T : Finset (Fin r)} (hd : Disjoint S T)
    (u : JBModel a →ₗ[ℝ] d.B S) (v : JBModel b →ₗ[ℝ] d.B T)
    (hu : u 1 = d.unit S) (hv : v 1 = d.unit T) :
    projectedSum d u v 1 = d.unit (S ∪ T) := by
  apply Subtype.ext
  change d.Q _ ((u 1 : A) + (v 1 : A)) = d.Q _ (d.p _)
  rw [hu, hv]
  change d.Q _ (d.Q S (d.p S) + d.Q T (d.p T)) = _
  rw [(cornerProjection d S).2.1, (cornerProjection d T).2.1]
  congr 1
  unfold Diagonal.p
  rw [← map_add]
  congr 1
  ext i
  have : i ∈ S → i ∉ T := fun hi ↦ Finset.disjoint_left.mp hd hi
  by_cases hi : i ∈ S <;> by_cases hj : i ∈ T <;> simp_all

end AlmostIdempotent.N2
