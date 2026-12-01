/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Anchor
public import AlmostIdempotent.Structure.LocalTable

/-!
# Whole-column formula in an adapted orthonormal basis (t2-blocks 4, t2-effective 6)

The cut line and its orthogonal anchor are coordinate lines after the source basis change.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
/-- The unprojected column expression evaluated on the old compression, the last diagonal,
and the two old coefficient matrices (t2-blocks 4; t2-effective 6). -/
def columnValue {J : Type*} (α : J → A) (x z a anchor : J) (μ : ℝ) (q link : A)
    (m : Product A) : A :=
  α x + μ • q + (2 : ℝ) • m (α z) link + (4 : ℝ) • m (α anchor) (m (α a) link)


/-- Self-adjoint off-diagonal entry with its conjugate (t2-blocks 4). -/
noncomputable def edgeEntry {K : Type*} [Ring K] [StarRing K] {n : ℕ} (i j : Fin n) (v : K) :
    HermMat K n :=
  let Z := Matrix.single i j v
  ⟨Z + Z.conjTranspose, Matrix.isHermitian_add_transpose_self Z⟩

/-- Raw column formula before projection, in the chosen source basis (t2-effective 6).
The old coefficient matrices use ordered entries, so quaternionic phases are preserved. -/
noncomputable def rawColumn {K : Type*} [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
    {n : ℕ} (re : K →ₗ[ℝ] ℝ) (i j : Fin n) (α : HermMat K n →ₗ[ℝ] A)
    (m : Product A) (q link : A) (X : HermMat K (n + 1)) : A :=
  let last := Fin.last n
  let old : HermMat K n := ⟨X.val.submatrix Fin.castSucc Fin.castSucc,
    X.isHermitian.submatrix Fin.castSucc⟩
  let z := ∑ b ∈ Finset.univ.erase i, edgeEntry b i (X.val b.castSucc last)
  let a := edgeEntry j i (X.val i.castSucc last)
  columnValue α old z a (edgeEntry i j 1) (re (X.val last last)) q link m

/-- A rank-one diagonal *matrix* unit (t2-effective 5.3). -/
noncomputable def diagonalEntry {K : Type*} [Ring K] [StarRing K] {n : ℕ} (i : Fin n) :
    HermMat K n :=
  let v : Fin n → K := fun j ↦ if j = i then 1 else 0
  ⟨Matrix.diagonal v, Matrix.isHermitian_diagonal_of_self_adjoint v (by
    ext j
    by_cases h : j = i <;> simp [v, h])⟩

open scoped Quaternion

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)


/-- Both inputs are supported on an old subspace of rank between 3 and 10 containing the
two anchor lines, plus the new line (t2-effective 6.2). The columns of U are orthonormal. -/
def LocalPair {K : Type*} [Ring K] [StarRing K] {n : ℕ} (a b : Fin n)
    (X Y : HermMat K (n + 1)) : Prop :=
  ∃ (l : ℕ) (U : Matrix (Fin n) (Fin l) K), 3 ≤ l ∧ l ≤ 10 ∧ U.conjTranspose * U = 1 ∧
    let P := U * U.conjTranspose
    let Q : Matrix (Fin (n + 1)) (Fin (n + 1)) K := fun i j ↦
      Fin.lastCases (Fin.lastCases 1 (fun _ ↦ 0) j)
        (fun i' ↦ Fin.lastCases 0 (fun j' ↦ P i' j') j) i
    (∀ i, P i a = if i = a then 1 else 0) ∧ (∀ i, P i b = if i = b then 1 else 0) ∧
      Q * X.val * Q = X.val ∧ Q * Y.val * Q = Y.val

/-- Identify the actual projected formula in a range (t2-effective 6). -/
def IsColumnMap {K : Type*} [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
    {n : ℕ} (S : Finset (Fin r)) (j : Fin r) (re : K →ₗ[ℝ] ℝ) (a b : Fin n)
    (α : HermMat K n ≃ₗ[ℝ] d.B S) (link : A)
    (w : HermMat K (n + 1) →ₗ[ℝ] d.B (insert j S)) : Prop :=
  ∀ X, (w X : A) = d.Q (insert j S) (rawColumn re a b
    ((d.B S).subtype.comp α.toLinearMap) m (d.p {j}) link X)

/-- Local or unrestricted error test for the *given* projected formula using a prescribed old map
and link
(t2-effective 6–7). Recentring the old basis puts the spectral cut at the first anchor. -/
def ColumnEstimate (K : Type*) [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
    [∀ n, HermMat.IsJBCase K n] (re : K →ₗ[ℝ] ℝ)
    (localOnly : Bool) (C : ℝ) : Prop :=
  ∀ (S : Finset (Fin r)) (i j : Fin r), i ∈ S → j ∉ S → Clique d (insert j S) →
    ∀ (n : ℕ), n = S.card → 3 ≤ n → ∀ (a b : Fin n), a ≠ b →
    ∀ (α : HermMat K n ≃ₗ[ℝ] d.B S), IsApproxIncl (t h) (· * ·) 1
      (fun x y ↦ d.diamond S x y) (d.unit S) α.toLinearMap →
    ‖(α (diagonalEntry a) : A) - d.p {i}‖ ≤ anchorMove * grid h →
    ∀ link : d.E {i} {j}, ‖link‖ = 1 →
    ∃ w : HermMat K (n + 1) →ₗ[ℝ] d.B (insert j S),
      IsColumnMap d S j re a b α link w ∧
      w 1 = d.unit (insert j S) ∧ ∀ X Y,
        (localOnly = true → LocalPair a b X Y) →
        ‖d.diamond (insert j S) (w X) (w Y) - w (X * Y)‖ ≤ C * grid h * ‖X‖ * ‖Y‖


end AlmostIdempotent.N2
