/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.JBOrder
public import AlmostIdempotent.Jordan.Models.Instances
public import AlmostIdempotent.Jordan.Models.Classical
public import Mathlib.Algebra.Order.Star.Real
public import Mathlib.Analysis.Matrix.PosDef

/-!
# Vector evaluations on real symmetric matrices

## Implementation notes

The square root is formed by conjugating a real diagonal matrix. The norm test
then follows from the square-order interval formula and also covers rank zero.
-/

@[expose] public section

namespace AlmostIdempotent.HermMat

open Matrix
open scoped Matrix

variable {n : ℕ}

/-- The real linear functional represented by the vector state at a column. -/
noncomputable def realEval (u : Fin n → ℝ) : HermMat ℝ n →ₗ[ℝ] ℝ where
  toFun x := u ⬝ᵥ (x.val *ᵥ u)
  map_add' x y := by simp [add_mulVec, dotProduct_add]
  map_smul' t x := by simp [smul_mulVec, dotProduct_smul]

/-- Evaluation on the identity gives the squared Euclidean length. -/
theorem realEval_one (u : Fin n → ℝ) :
    realEval u 1 = ‖WithLp.toLp 2 u‖ ^ 2 := by
  rw [EuclideanSpace.real_norm_sq_eq (WithLp.toLp 2 u)]
  simp [realEval, dotProduct, pow_two]

/-- Real matrix positivity is equivalent to being a Jordan square. -/
theorem isSquare_iff_posSemidef (x : HermMat ℝ n) : IsSquare x ↔ x.val.PosSemidef := by
  constructor
  · rintro ⟨y, rfl⟩
    simpa only [square_val, y.isHermitian.eq] using posSemidef_conjTranspose_mul_self y.val
  · intro hx
    let d := diagonal (fun i ↦ Real.sqrt (x.isHermitian.eigenvalues i))
    let g := Unitary.conjStarAlgAut ℝ _ x.isHermitian.eigenvectorUnitary
    have hd : IsSelfAdjoint d :=
      (isHermitian_diagonal_iff.mpr fun _ ↦ IsSelfAdjoint.all _).isSelfAdjoint
    refine ⟨⟨g d, hd.map g⟩, HermMat.ext ?_⟩
    rw [square_val]
    change x.val = g d * g d
    rw [← map_mul, diagonal_mul_diagonal]
    apply x.isHermitian.spectral_theorem.trans
    congr 1
    congr 1
    funext j
    exact (Real.mul_self_sqrt (hx.eigenvalues_nonneg j)).symm

/-- Vector evaluations detect the square cone, including on the zero space. -/
theorem isSquare_iff_realEval (x : HermMat ℝ n) :
    IsSquare x ↔ ∀ u, 0 ≤ realEval u x := by
  rw [isSquare_iff_posSemidef, posSemidef_iff_dotProduct_mulVec]
  simp only [x.isHermitian, true_and, star_trivial, realEval, LinearMap.coe_mk, AddHom.coe_mk]

/-- Testing on arbitrary real columns characterizes the order-unit norm bound. -/
theorem norm_le_iff_realEval (x : HermMat ℝ n) {t : ℝ} (ht : 0 ≤ t) :
    ‖x‖ ≤ t ↔ ∀ u, |realEval u x| ≤ t * ‖WithLp.toLp 2 u‖ ^ 2 := by
  refine (RealJordanAlgebra.norm_le_iff_square_bounds x ht).trans ?_
  rw [isSquare_iff_realEval, isSquare_iff_realEval]
  simp only [map_sub, map_smul, map_add, realEval_one, smul_eq_mul, abs_le]
  constructor
  · rintro ⟨hl, hr⟩ u
    constructor <;> linarith [hl u, hr u]
  · intro h
    constructor <;> intro u <;> linarith [(h u).1, (h u).2]

/-- The symmetric matrix representing a quadratic form in the standard coordinates. -/
noncomputable def ofRealQuadraticForm (Q : QuadraticForm ℝ (Fin n → ℝ)) : HermMat ℝ n :=
  ⟨Q.toMatrix', isHermitian_iff_isSymm.mpr Q.isSymm_toMatrix'⟩

/-- Evaluating the representing matrix recovers the original form. -/
theorem realEval_ofRealQuadraticForm (Q : QuadraticForm ℝ (Fin n → ℝ)) (u : Fin n → ℝ) :
    realEval u (ofRealQuadraticForm Q) = Q u := by
  change u ⬝ᵥ (Q.toMatrix' *ᵥ u) = _
  rw [← Matrix.toLinearMap₂'_apply']
  simpa [QuadraticForm.toMatrix'] using Q.associated_eq_self_apply ℝ u

/-- Two symmetric matrices with the same vector evaluations agree. -/
theorem ext_realEval {x y : HermMat ℝ n} (h : ∀ u, realEval u x = realEval u y) : x = y := by
  apply sub_eq_zero.mp
  apply norm_le_zero_iff.mp
  exact (norm_le_iff_realEval _ le_rfl).2 fun u ↦ by simp [h u]

end AlmostIdempotent.HermMat
