/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.Map

/-!
# Data of a column test

The same old bijection, two source coordinates and unit link must enter both the finite table
estimate and the moving compression argument.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)
variable (K : Type) [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
variable [∀ n, HermMat.StandardCase K n]

/-- Fixed data of the column extension in an adapted orthonormal basis. -/
structure AdaptedColumn where
  /-- Old support and the old and new vertices. -/
  S : Finset (Fin r)
  /-- Old distinguished vertex. -/
  i : Fin r
  /-- Newly inserted vertex. -/
  j : Fin r
  /-- The distinguished vertex belongs to the old support. -/
  oldVertex : i ∈ S
  /-- The new vertex is outside the old support. -/
  newVertex : j ∉ S
  /-- All vertices belong to the same component. -/
  clique : Clique d (insert j S)
  /-- Number of coordinates in the old matrix. -/
  n : ℕ
  /-- The old rank counts its vertices. -/
  card : n = S.card
  /-- The old block contains at least three lines. -/
  rank_ge : 3 ≤ n
  /-- First coordinate line. -/
  a : Fin n
  /-- Second coordinate line. -/
  b : Fin n
  /-- Distinctness of the anchor lines. -/
  distinct : a ≠ b
  /-- Particular old reset map. -/
  α : HermMat K n ≃ₗ[ℝ] d.B S
  /-- Dictionary estimates of the old reset map. -/
  incl : IsApproxIncl (t h) (· * ·) 1 (fun x y ↦ d.diamond S x y) (d.unit S) α.toLinearMap
  /-- The first coordinate line approximates the old vertex. -/
  anchor : ‖(α (diagonalEntry a) : A) - d.p {i}‖ ≤ anchorMove * grid h
  /-- Chosen mixed direction. -/
  link : d.E {i} {j}
  /-- Normalization of the link. -/
  norm_link : ‖link‖ = 1

variable {K d}

/-- Projected formula for one fixed column test. -/
noncomputable abbrev AdaptedColumn.map (D : AdaptedColumn d K) (re : K →ₗ[ℝ] ℝ) :=
  projectedColumn d D.S D.j re D.a D.b D.α D.link

/-- Raw formula for one fixed column test. -/
noncomputable abbrev AdaptedColumn.raw (D : AdaptedColumn d K) (re : K →ₗ[ℝ] ℝ) :=
  rawColumnLinear re D.a D.b ((d.B D.S).subtype.comp D.α.toLinearMap) m (d.p {D.j}) D.link

/-- Pointwise projected product estimate measured for the specified source inputs. -/
def AdaptedColumn.Bound (D : AdaptedColumn d K) (re : K →ₗ[ℝ] ℝ) (C : ℝ)
    (X Y : HermMat K (D.n + 1)) : Prop :=
  ‖d.diamond (insert D.j D.S) (D.map re X) (D.map re Y) - D.map re (X * Y)‖ ≤
    C * grid h * ‖X‖ * ‖Y‖

/-- It suffices to check multiplicativity of the explicit projected map. -/
theorem columnEstimate_of_bound (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1) (localOnly : Bool) (C : ℝ)
    (hf : ∀ (D : AdaptedColumn d K) X Y,
      (localOnly = true → LocalPair D.a D.b X Y) → D.Bound re C X Y) :
    ColumnEstimate d K re localOnly C := by
  intro S i j hi hj hc n hn hs a b hab α ha had link hl
  let D : AdaptedColumn d K := ⟨S, i, j, hi, hj, hc, n, hn, hs, a, b, hab, α, ha, had, link, hl⟩
  exact ⟨D.map re, projectedColumn_spec d S j re a b α link,
    projectedColumn_unit d _ _ hj re hr _ _ α ha.map_unit _, hf D⟩

/-- A column test for an existential witness is also a test for the canonical projected map. -/
theorem bound_of_columnEstimate {re : K →ₗ[ℝ] ℝ} {localOnly : Bool} {C : ℝ}
    (hf : ColumnEstimate d K re localOnly C) (D : AdaptedColumn d K)
    (X Y : HermMat K (D.n + 1)) (hxy : localOnly = true → LocalPair D.a D.b X Y) :
    D.Bound re C X Y := by
  obtain ⟨w, hw, _, hh⟩ := hf _ _ _ D.oldVertex D.newVertex D.clique _ D.card D.rank_ge _ _
    D.distinct _ D.incl D.anchor D.link D.norm_link
  have he : w = D.map re := by
    ext1 x
    exact Subtype.ext ((hw x).trans ((projectedColumn_spec d _ _ re _ _ D.α D.link x).symm))
  rw [he] at hh
  exact hh X Y hxy

/-- For old rank three through ten the identity frame contains both inputs. -/
theorem AdaptedColumn.localPair_of_rank_le (D : AdaptedColumn d K) (hn : D.n ≤ 10)
    (X Y : HermMat K (D.n + 1)) : LocalPair D.a D.b X Y := by
  refine ⟨D.n, 1, D.rank_ge, hn, by simp, ?_⟩
  simp only [Matrix.conjTranspose_one, mul_one]
  let Q : Matrix (Fin (D.n + 1)) (Fin (D.n + 1)) K := fun i j ↦
    Fin.lastCases (Fin.lastCases 1 (fun _ ↦ 0) j)
      (fun i' ↦ Fin.lastCases 0 (fun j' ↦ (1 : Matrix _ _ K) i' j') j) i
  have hQ : Q = 1 := by
    ext i j
    induction i using Fin.lastCases <;> induction j using Fin.lastCases <;>
      simp [Q, Matrix.one_apply, Fin.castSucc_ne_last, fun k ↦ (Fin.castSucc_ne_last k).symm]
  change _ ∧ _ ∧ Q * X.val * Q = X.val ∧ Q * Y.val * Q = Y.val
  simp [hQ, Matrix.one_apply]

end AlmostIdempotent.N2
