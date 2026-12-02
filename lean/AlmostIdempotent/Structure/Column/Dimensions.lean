/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Anchor.Estimates
public import AlmostIdempotent.Structure.Links
public import Mathlib.LinearAlgebra.Dimension.Constructions

/-!
# Dimension gain on adding a vertex

The ordered mixed dimension is additive in its first support by the grid identity. Triangle
closure identifies each of the singleton contributions with the dimension of the old edge.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

/-- Add the singleton mixed dimensions through a disjoint first support. -/
private theorem mixed_count (j : Fin r) (S : Finset (Fin r)) (hj : j ∉ S) (k : ℕ)
    (hk : ∀ i ∈ S, d.mixedDim {i} {j} = k) : d.mixedDim S {j} = S.card * k := by
  induction S using Finset.induction_on with
  | empty =>
    have hh := (gridDimensions d ∅ ∅ {j} (by simp) (by simp) (by simp)).2.1
    simp at hh ⊢
    omega
  | @insert i T hi ih =>
    have hjT : j ∉ T := fun h ↦ hj (Finset.mem_insert_of_mem h)
    have hij : i ≠ j := by rintro rfl; exact hj (Finset.mem_insert_self _ _)
    have hh := (gridDimensions d {i} T {j} (by simpa) (by simpa)
      (by simpa using hjT)).2.1
    rw [Finset.singleton_union, hk i (Finset.mem_insert_self _ _),
      ih hjT (fun a ha ↦ hk a (Finset.mem_insert_of_mem ha))] at hh
    simpa [Finset.card_insert_of_notMem hi, Nat.add_mul, Nat.add_comm] using hh

/-- Adding a vertex to a classical clique adds one diagonal and a full column. -/
theorem corner_finrank_insert (hm : d.Maximal) (S : Finset (Fin r)) {j : Fin r} (hj : j ∉ S)
    (hc : Clique d (insert j S)) {a b : Fin r} (ha : a ∈ S) (hb : b ∈ S) (hab : a ≠ b) :
    Module.finrank ℝ (d.B (insert j S)) =
      Module.finrank ℝ (d.B S) + 1 + S.card * d.mixedDim {a} {b} := by
  have hn : d.p {j} ≠ 0 := by
    intro hh
    have hg := atom_norm_ge d j
    rw [hh, norm_zero] at hg
    have H := anchorBounds d
    linarith [H.small, H.diagonal]
  have hr : Module.finrank ℝ (d.B {j}) = 1 := by
    rw [scalarSingleton d hm j, finrank_span_singleton hn]
  have hj' := Finset.mem_insert_self j S
  have ha' := Finset.mem_insert_of_mem (b := j) ha
  have hb' := Finset.mem_insert_of_mem (b := j) hb
  have haj : a ≠ j := fun hh ↦ hj (hh ▸ ha)
  have hbj : b ≠ j := fun hh ↦ hj (hh ▸ hb)
  have tr := triangleClosure d hm a b j hab hbj haj (hc _ ha' _ hb') (hc _ hb' _ hj')
  have allDims : ∀ i ∈ S, d.mixedDim {i} {j} = d.mixedDim {a} {b} := by
    intro i hi
    have hi' := Finset.mem_insert_of_mem (b := j) hi
    by_cases hia : i = a
    · subst i
      exact tr.2.2.symm.trans tr.2.1.symm
    · have h := triangleClosure d hm i a j hia haj (fun hh ↦ hj (hh ▸ hi))
          (hc _ hi' _ ha') (hc _ ha' _ hj')
      exact h.2.2.symm.trans (tr.2.2.symm.trans tr.2.1.symm)
  have hdim := (gridDimensions d S {j} ∅ (by simpa using hj) (by simp) (by simp)).1
  calc
    _ = Module.finrank ℝ (d.B (S ∪ {j})) :=
      congrArg (fun T ↦ Module.finrank ℝ (d.B T)) (Finset.union_singleton j S).symm
    _ = _ := by rwa [hr, mixed_count d j S hj _ allDims] at hdim

section Source

variable {K : Type} [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K] {n : ℕ}

/-- Reconstruct a Hermitian matrix from its principal block, final diagonal and column. -/
def hermitianBorder (X : HermMat K n) (t : ℝ) (v : Fin n → K) : HermMat K (n + 1) :=
  let Z : Matrix (Fin (n + 1)) (Fin (n + 1)) K := fun i j ↦
    Fin.lastCases (Fin.lastCases (t • 1) (fun j ↦ star (v j)) j)
      (fun i ↦ Fin.lastCases (v i) (fun j ↦ X.val i j) j) i
  ⟨Z, by
    apply Matrix.ext
    intro i j
    change star (Z j i) = Z i j
    induction i using Fin.lastCases <;> induction j using Fin.lastCases <;>
      simp [Z, X.isHermitian.apply]⟩

/-- Deleting the last row and column leaves a principal block and the independent coefficients. -/
noncomputable def borderEquiv (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (hs : ∀ z : K, star z = z → re z • (1 : K) = z) :
    HermMat K (n + 1) ≃ₗ[ℝ] HermMat K n × ℝ × (Fin n → K) where
  toFun X := (⟨X.val.submatrix Fin.castSucc Fin.castSucc, X.isHermitian.submatrix Fin.castSucc⟩,
    re (X.val (Fin.last n) (Fin.last n)), fun i ↦ X.val i.castSucc (Fin.last n))
  invFun Y := hermitianBorder Y.1 Y.2.1 Y.2.2
  left_inv X := by
    apply HermMat.ext
    ext i j
    induction i using Fin.lastCases <;> induction j using Fin.lastCases <;>
      simp [hermitianBorder, hs _ (X.isHermitian.apply _ _), X.isHermitian.apply]
  right_inv Y := by
    rcases Y with ⟨X, t, v⟩
    refine Prod.ext (HermMat.ext ?_) (Prod.ext ?_ ?_)
    · ext i j
      change (hermitianBorder X t v).val i.castSucc j.castSucc = X.val i j
      simp [hermitianBorder]
    · simp [hermitianBorder, hr]
    · funext i
      simp [hermitianBorder]
  map_add' X Y := Prod.ext rfl (Prod.ext (map_add ..) rfl)
  map_smul' t X := Prod.ext rfl (Prod.ext (map_smul ..) rfl)

/-- The independent entries of a new source line give its real dimension increment. -/
theorem source_finrank_succ [FiniteDimensional ℝ (HermMat K n)] [FiniteDimensional ℝ K]
    (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (hs : ∀ z : K, star z = z → re z • (1 : K) = z) :
    Module.finrank ℝ (HermMat K (n + 1)) = Module.finrank ℝ (HermMat K n) +
      1 + n * Module.finrank ℝ K := by
  rw [(borderEquiv re hr hs).finrank_eq]
  simp [Module.finrank_prod, Module.finrank_pi_fintype, Nat.add_assoc]

end Source

end AlmostIdempotent.N2
