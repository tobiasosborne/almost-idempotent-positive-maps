/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.CStarAlgebra.CompletelyPositiveMap
public import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Order
public import Mathlib.Analysis.CStarAlgebra.PositiveLinearMap
public import Mathlib.Analysis.SpecialFunctions.ContinuousFunctionalCalculus.Rpow.Basic
public import Mathlib.Data.Matrix.Block

/-!
# Complete contractivity of unital completely positive maps

## Implementation notes

Apply complete positivity at twice the original matrix size, then take the Schur complement
of the identity block. All norm estimates also apply to an empty matrix.
-/

@[expose] public section

open scoped CStarAlgebra

namespace CStarMatrix

variable {ι A : Type*} [CStarAlgebra A]

/-- Use the real structure provided by a C⋆-algebra for square-root factorization. -/
private theorem factor_nonneg {B : Type*} [NonUnitalCStarAlgebra B] [PartialOrder B]
    [StarOrderedRing B] {b : B} (h : 0 ≤ b) : ∃ z, b = star z * z :=
  CStarAlgebra.nonneg_iff_eq_star_mul_self.mp h

/-- A two-by-two matrix of blocks of equal size. -/
private def blocks (a b c d : CStarMatrix ι ι A) : CStarMatrix (ι ⊕ ι) (ι ⊕ ι) A :=
  ofMatrix (Matrix.fromBlocks (ofMatrix.symm a) (ofMatrix.symm b)
    (ofMatrix.symm c) (ofMatrix.symm d))

/-- Multiplication of block matrices. -/
private theorem blocks_mul [Fintype ι] (a b c d e f g h : CStarMatrix ι ι A) :
    blocks a b c d * blocks e f g h = blocks (a*e+b*g) (a*f+b*h) (c*e+d*g) (c*f+d*h) :=
  Matrix.fromBlocks_multiply ..

/-- Adjoint of a block matrix. -/
private theorem blocks_star (a b c d : CStarMatrix ι ι A) :
    star (blocks a b c d) = blocks (star a) (star c) (star b) (star d) :=
  Matrix.fromBlocks_conjTranspose ..

variable [Fintype ι] [PartialOrder A] [StarOrderedRing A]

/-- Positivity of the lower diagonal block follows by factoring the matrix as a square. -/
private theorem nonneg_last {a b c d : CStarMatrix ι ι A} (h : 0 ≤ blocks a b c d) : 0 ≤ d := by
  obtain ⟨z, hz⟩ := factor_nonneg h
  let Z := ofMatrix.symm z
  let u := ofMatrix Z.toBlocks₁₁
  let v := ofMatrix Z.toBlocks₁₂
  let w := ofMatrix Z.toBlocks₂₁
  let t := ofMatrix Z.toBlocks₂₂
  have he : z = blocks u v w t := (Matrix.fromBlocks_toBlocks Z).symm
  rw [he, blocks_star, blocks_mul] at hz
  have hh : d = star v*v + star t*t :=
    (Matrix.fromBlocks_inj.mp hz).2.2.2
  exact hh ▸ add_nonneg (star_mul_self_nonneg _) (star_mul_self_nonneg _)

/-- The Schur complement of an identity block of a positive matrix is nonnegative. -/
private theorem schwarz_block [DecidableEq ι] {x y : CStarMatrix ι ι A}
    (h : 0 ≤ blocks 1 x (star x) y) : star x*x ≤ y := by
  have hh := star_left_conjugate_nonneg h (blocks 0 (-x) 0 1)
  simp only [blocks_star, blocks_mul, star_zero, star_neg, star_one, zero_mul, mul_zero,
    add_zero, one_mul, mul_one, neg_mul, mul_neg, neg_add_cancel] at hh
  exact sub_nonneg.mp (by simpa [sub_eq_neg_add] using nonneg_last hh)

/-- The amplification of a unital completely positive map satisfies the Schwarz inequality. -/
theorem schwarz_map {B : Type*} [CStarAlgebra B] [PartialOrder B] [StarOrderedRing B]
    (T : A →CP B) (hT : T 1 = 1) (x : CStarMatrix ι ι A) :
    star (x.map T) * x.map T ≤ (star x*x).map T := by
  classical
  have H := T.map_cstarMatrix_nonneg _ (star_mul_self_nonneg (blocks 1 x 0 0))
  simp only [blocks_star, blocks_mul, star_one, star_zero, mul_one, one_mul, mul_zero,
    add_zero] at H
  apply schwarz_block
  convert H using 1
  apply CStarMatrix.ext
  rintro (i | i) (j | j)
  · change (1 : CStarMatrix ι ι B) i j = T ((1 : CStarMatrix ι ι A) i j)
    simp [one_apply, apply_ite T, hT]
  · rfl
  · exact (map_star T _).symm
  · rfl

/-- All matrix amplifications of a unital completely positive map are contractions. -/
theorem norm_map_le_of_unital {B : Type*} [CStarAlgebra B] [PartialOrder B] [StarOrderedRing B]
    (T : A →CP B) (hT : T 1 = 1) (x : CStarMatrix ι ι A) : ‖x.map T‖ ≤ ‖x‖ := by
  classical
  let L := mapₗ (m := ι) (n := ι) T.toLinearMap
  have mono {a b : CStarMatrix ι ι A} (hab : a ≤ b) : L a ≤ L b := by
    have hh := T.map_cstarMatrix_nonneg _ (sub_nonneg.mpr hab)
    change 0 ≤ L (b-a) at hh
    rwa [map_sub, sub_nonneg] at hh
  have hu : L 1 = 1 := by
    ext i j
    change T ((1 : CStarMatrix ι ι A) i j) = (1 : CStarMatrix ι ι B) i j
    simp [one_apply, apply_ite T, hT]
  have h := mono (CStarAlgebra.star_mul_le_algebraMap_norm_sq x)
  rw [Algebra.algebraMap_eq_smul_one, L.map_smul_of_tower, hu,
    ← Algebra.algebraMap_eq_smul_one] at h
  have hn := (CStarAlgebra.norm_le_iff_le_algebraMap _ (sq_nonneg ‖x‖)
    (star_mul_self_nonneg (x.map T))).mpr ((schwarz_map T hT x).trans h)
  rw [CStarRing.norm_star_mul_self] at hn
  nlinarith [norm_nonneg (x.map T), norm_nonneg x]

end CStarMatrix
