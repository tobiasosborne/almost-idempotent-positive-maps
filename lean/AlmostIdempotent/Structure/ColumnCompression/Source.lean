/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.Map

/-!
# Transfer of classical model tests

The presentation equivalence identifies the norm in the exact model laws with the norm in
the square-cone definition on Hermitian matrices.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable [∀ n, HermMat.StandardCase K n] [Nontrivial K]

-- Use the inherited norm, as in the signatures of the linear isometries and inclusion bounds.
attribute [local instance 2000] NormedAddCommGroup.toNorm

/-- Use a specified presentation of the classical matrix model to transfer the exact
contraction and sign tests. -/
theorem classicalModelTests {s : ModelSpec} {n : ℕ} [Nonempty (Fin n)]
    (coords : SameModel (HermMat K n) (JBModel s)) :
    (∀ x y : HermMat K n, ‖x * y‖ ≤ ‖x‖ * ‖y‖) ∧ ∀ x : HermMat K n, ‖x‖ ≤ 1 →
      x ∈ convexHull ℝ {z : HermMat K n | z * z = 1 ∧ ‖z‖ ≤ 1} := by
  obtain ⟨g, hg, hm⟩ := coords
  have hone : (1 : HermMat K n) ≠ 0 := by
    intro he
    have hh := congrArg HermMat.val he
    exact one_ne_zero (show (1 : Matrix (Fin n) (Fin n) K) = 0 from hh)
  let : Nontrivial (JBModel s) := ⟨⟨g 1, g 0, fun hh ↦ hone (g.injective hh)⟩⟩
  obtain ⟨μ, hμ, h⟩ := modelProduct s
  constructor
  · intro x y
    simpa [hμ, ← hm] using h.norm_mul_le (g x) (g y)
  intro x hx
  have hh := spectralSigns s (g x) (by simpa using hx)
  let T := {z : HermMat K n | z * z = 1 ∧ ‖z‖ ≤ 1}
  have hsub : {z : JBModel s | z * z = 1 ∧ ‖z‖ ≤ 1} ⊆ g '' T := by
    intro z hz
    obtain ⟨hz, hzn⟩ := hz
    refine ⟨g.symm z, ⟨g.injective ?_, by simpa using hzn⟩, by simp⟩
    simp [hm, hg, hz]
  have h' := convexHull_mono hsub hh
  change g x ∈ convexHull ℝ (g.toLinearEquiv.toLinearMap '' T) at h'
  rw [← g.toLinearEquiv.toLinearMap.image_convexHull] at h'
  obtain ⟨y, hy, he⟩ := h'
  exact g.injective he ▸ hy

/-- Source norm bounds for the coefficient matrices of the two-anchor formula. A maximizing
eigenprojection, padded with a zero final row and column, tests the norm of the principal
block. The half-difference with conjugation by a diagonal sign extracts the last column.
A second diagonal sign splits its first row off. Multiplying the two parts by the real
anchor matrix units gives the two old coefficient matrices. -/
theorem columnCoefficientNorms (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1) {n : ℕ}
    (i j : Fin n) (hij : i ≠ j) (X : HermMat K (n + 1)) :
    let last := Fin.last n
    ‖principalBlockLinear X‖ ≤ 4 * ‖X‖ ∧
    ‖∑ b ∈ Finset.univ.erase i, edgeEntry b i (X.val b.castSucc last)‖ ≤ 10 * ‖X‖ ∧
    ‖edgeEntry j i (X.val i.castSucc last)‖ ≤ 10 * ‖X‖ ∧
    ‖edgeEntry (K := K) i j 1‖ ≤ 1 ∧ |re (X.val last last)| ≤ 3 * ‖X‖ := by
  sorry

end AlmostIdempotent.N2
