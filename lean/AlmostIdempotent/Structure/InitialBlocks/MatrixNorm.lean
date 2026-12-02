/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.InitialBlocks.MatrixPieces
import Mathlib.Tactic.Module

/-!
# Norms of Hermitian triangle components

## Implementation notes

Peirce polynomials in the three diagonal units extract the matrix components. The JB
square identity computes the length of a pure edge in the exceptional case as well.
-/

@[expose] public section

namespace AlmostIdempotent.N2.TriangleMatrix

variable {K : Type} [NonAssocRing K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
variable [HermMat.StandardCase K 3] {n : ℕ} {P : Product (ApproxHurwitz.V n)}
variable (F : TriangleCoefficients P K)

/-- Scalar homogeneity with the concrete matrix norm. -/
theorem matrix_norm_smul (t : ℝ) (x : HermMat K 3) : ‖t • x‖ = ‖t‖ * ‖x‖ := by
  let : Norm (HermMat K 3) := (inferInstance : NormedAddCommGroup (HermMat K 3)).toNorm
  exact norm_smul t x

/-- A nonzero idempotent has norm one by the JB square identity. -/
private theorem norm_idem {x : HermMat K 3} (hx : x * x = x) (h : x ≠ 0) : ‖x‖ = 1 := by
  have H : ‖x * x‖ = ‖x‖ ^ 2 := (HermMat.unitalJBLaws (𝕜 := K) (n := 3)).norm_sq x
  rw [hx] at H
  exact (mul_eq_zero.mp (show ‖x‖ * (‖x‖ - 1) = 0 by nlinarith)).resolve_left
    (norm_ne_zero_iff.mpr h) |> sub_eq_zero.mp

variable [Nontrivial K]

/-- Every diagonal unit has JB norm one. -/
theorem diag_norm (i : Fin 3) : ‖diag K i‖ = 1 := by
  apply norm_idem (by simp [diag_mul])
  intro h
  have H := congrArg (fun x : HermMat K 3 ↦ x.val i i) h
  simp [diag] at H

/-- Each upper-triangular edge is isometric for the coefficient length. -/
theorem edge_norm {i j : Fin 3} (hij : i ≠ j) (x : ApproxHurwitz.V n) :
    ‖edge K i j (F.coord x)‖ = ‖x‖ := by
  have H : ‖edge K i j (F.coord x) * edge K i j (F.coord x)‖ = ‖edge K i j (F.coord x)‖ ^ 2 :=
    (HermMat.unitalJBLaws (𝕜 := K) (n := 3)).norm_sq _
  have hd : ‖diag K i + diag K j‖ = 1 := by
    apply norm_idem (by simp [add_mul, mul_add, diag_mul, hij, Ne.symm hij])
    intro h
    have H' := congrArg (fun x : HermMat K 3 ↦ x.val i i) h
    simp [diag, Ne.symm hij] at H'
  rw [edge_square F hij, matrix_norm_smul, Real.norm_of_nonneg (sq_nonneg _), hd, mul_one] at H
  exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp H.symm

omit [Nontrivial K] [HermMat.StandardCase K 3] in
/-- Multiplication by a diagonal unit acts entrywise by a scalar in the three-point grid. -/
private theorem diag_action (i a b : Fin 3) (x : HermMat K 3) :
    (diag K i * x).val a b = ((if a = i then 1 / 2 else 0) +
      (if b = i then 1 / 2 else 0) : ℝ) • x.val a b := by
  by_cases ha : a = i <;> by_cases hb : b = i <;> subst_vars <;>
    simp [diag, *, ← add_smul]

omit [Nontrivial K] in
/-- The diagonal entry projection is the Peirce-one polynomial. -/
theorem extract_diag (i : Fin 3) (x : HermMat K 3) :
    F.re (x.val i i) • diag K i = (2 : ℝ) • (diag K i * (diag K i * x)) - diag K i * x := by
  apply HermMat.ext
  ext a b
  rw [HermMat.smul_val, HermMat.sub_val, HermMat.smul_val]
  simp only [Matrix.smul_apply, Matrix.sub_apply, diag_action, smul_smul]
  by_cases ha : a = i <;> by_cases hb : b = i <;> subst_vars <;>
    norm_num [diag, *, ne_comm, Matrix.single_apply, F.fixed _ (x.isHermitian.apply _ _)] <;>
    first | grind | module

omit [Nontrivial K] [HermMat.StandardCase K 3] in
/-- The mixed Peirce polynomial extracts an entire upper-triangular entry. -/
theorem extract_edge {i j : Fin 3} (hij : i ≠ j) (x : HermMat K 3) :
    edge K i j (x.val i j) = (4 : ℝ) • (diag K i * (diag K j * x)) := by
  apply HermMat.ext
  ext a b
  simp only [HermMat.smul_val, Matrix.smul_apply, diag_action, smul_smul]
  by_cases ha : a = i <;> by_cases hb : b = i <;> by_cases ha' : a = j <;> by_cases hb' : b = j <;>
    subst_vars <;> first | contradiction | norm_num [edge, Matrix.single_apply, *, ne_comm,
      x.isHermitian.apply]
  all_goals grind

/-- Norm bounds for the scalar and vector entries of a Hermitian triangle. -/
theorem entry_bounds (i j : Fin 3) (hij : i ≠ j) (x : HermMat K 3) :
    ‖F.re (x.val i i)‖ ≤ 4 * ‖x‖ ∧ ‖F.coord.symm (x.val i j)‖ ≤ 4 * ‖x‖ := by
  have op (a : Fin 3) (y : HermMat K 3) : ‖diag K a * y‖ ≤ ‖y‖ := by
    calc
      ‖diag K a * y‖ ≤ ‖diag K a‖ * ‖y‖ :=
        (HermMat.unitalJBLaws (𝕜 := K) (n := 3)).norm_mul_le ..
      _ = _ := by rw [diag_norm, one_mul]
  have H := norm_sub_le ((2 : ℝ) • (diag K i * (diag K i * x))) (diag K i * x)
  change ‖(2 : ℝ) • (diag K i * (diag K i * x)) - diag K i * x‖ ≤
    ‖(2 : ℝ) • (diag K i * (diag K i * x))‖ + ‖diag K i * x‖ at H
  rw [← extract_diag F, matrix_norm_smul, diag_norm, mul_one, matrix_norm_smul] at H
  constructor
  · rw [Real.norm_eq_abs]
    norm_num at H
    linarith [op i x, op i (diag K i * x), show 0 ≤ ‖x‖ from norm_nonneg x]
  · have H' := edge_norm F hij (F.coord.symm (x.val i j))
    rw [F.coord.apply_symm_apply, extract_edge hij, matrix_norm_smul] at H'
    norm_num at H'
    linarith [op j x, op i (diag K j * x)]

end AlmostIdempotent.N2.TriangleMatrix
