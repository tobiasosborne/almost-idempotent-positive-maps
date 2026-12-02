/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.InitialBlocks.MatrixCoordinates
public import AlmostIdempotent.Structure.InitialBlocks.GridLower

/-!
# An ordered frame of three linked vertices

## Implementation notes

The six grid letters are evaluated on singleton blocks. The forward tensor is always taken
in the order 01, 12, 02, so the same charts apply when one factor is conjugated.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open ApproxHurwitz TriangleMatrix

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)
variable (I : Fin 3 ↪ Fin r) (n : ℕ)

/-- Three fixed edge charts and the compatible exact forward product. -/
structure TriangleFrame where
  /-- Chart of the first edge. -/
  f : Chart d (I 0, I 1) n
  /-- Chart of the second edge. -/
  g : Chart d (I 1, I 2) n
  /-- Chart of the output edge. -/
  v : Chart d (I 0, I 2) n
  /-- Norm comparison on the first edge. -/
  af : Adapted d f
  /-- Norm comparison on the second edge. -/
  ag : Adapted d g
  /-- Norm comparison on the output edge. -/
  av : Adapted d v
  /-- Corrected unital product. -/
  P : Product (V n)
  /-- The corrected product composes lengths. -/
  normP : ∀ a b, ‖P a b‖ = ‖a‖ * ‖b‖
  /-- Comparison to the actual edge tensor. -/
  near : ∀ a b, ‖tensor d f g v a b - P a b‖ ≤ triangle h * ‖a‖ * ‖b‖

namespace TriangleFrame

variable {d I n} (T : TriangleFrame d I n)

/-- Chart in the upper-triangular orientation of a component. -/
def chart : (s : Fin 3) → Chart d (I (row s), I (col s)) n
  | 0 => T.f
  | 1 => T.g
  | 2 => T.v

/-- Inclusion of the edge in ambient Euclidean coordinates. -/
noncomputable def image (s : Fin 3) : V n →ₗ[ℝ] A :=
  (Edge d (I (row s), I (col s))).subtype.comp (T.chart s).toLinearMap

/-- Both comparisons between ambient and Euclidean norms hold with factor 1.1. -/
theorem chart_norm (s : Fin 3) (a : V n) :
    ‖a‖ ≤ 1.1 * ‖T.image s a‖ ∧ ‖T.image s a‖ ≤ 1.1 * ‖a‖ := by
  have H : Adapted d (T.chart s) := by fin_cases s <;> first | exact T.af | exact T.ag | exact T.av
  exact normComparison (norm_nonneg a) (norm_nonneg _) (edgeScales d.nonneg d.small).2.1 (H a)

/-- The three singletons are pairwise disjoint. -/
theorem blocks_disjoint (I : Fin 3 ↪ Fin r) :
    Pairwise fun i j ↦ Disjoint ({I i} : Finset (Fin r)) {I j} := by
  simp [Pairwise]

/-- The selected coordinate projection fixes its edge image. -/
theorem fix_image (s : Fin 3) (a : V n) :
    d.H {I (row s)} {I (col s)} (T.image s a) = T.image s a :=
  GridRank.fixes_range _ (mixedProjection d _ _ (blocks_disjoint I (row_ne_col s))).1 (T.chart s a)

omit [FiniteDimensional ℝ A] in
/-- The three diagonal units sum to the partial diagonal unit. -/
theorem sum_atoms (d : Diagonal m e h r) (I : Fin 3 ↪ Fin r) :
    ∑ i, d.p {I i} = d.p (Finset.univ.biUnion fun i ↦ {I i}) := by
  exact (d.p_biUnion (fun i ↦ {I i}) (blocks_disjoint I) Finset.univ).symm

end TriangleFrame

end AlmostIdempotent.N2
