/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.Classical
public import AlmostIdempotent.Jordan.Models.OctonionNorm

/-!
# Real trace on the Albert algebra

## Implementation notes

Associativity and cyclic symmetry hold after taking the real part, even for
ordinary products of octonion matrices. Summing the entrywise identities
before symmetrizing gives associativity of the Jordan trace form.
-/

@[expose] public section

namespace AlmostIdempotent.Albert

/-- Real part of an octonion. -/
def realPart : Octonion →ₗ[ℝ] ℝ where
  toFun x := x.fst.re
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

/-- The real part is cyclic on octonion products. -/
theorem realPart_cycle (a b : Octonion) : realPart (a * b) = realPart (b * a) := by
  change (a.fst * b.fst - star b.snd * a.snd).re = (b.fst * a.fst - star a.snd * b.snd).re
  simp only [Quaternion.re_sub, Quaternion.re_mul, Quaternion.re_star, Quaternion.imI_star,
    Quaternion.imJ_star, Quaternion.imK_star]
  ring

/-- Taking the real part kills octonion associators. -/
theorem realPart_assoc (a b c : Octonion) :
    realPart ((a * b) * c) = realPart (a * (b * c)) := by
  change ((a * b) * c).fst.re = (a * (b * c)).fst.re
  simp only [Octonion.mul_fst, Octonion.mul_snd, Quaternion.re_mul, Quaternion.imI_mul,
    Quaternion.imJ_mul, Quaternion.imK_mul, Quaternion.re_add, Quaternion.imI_add,
    Quaternion.imJ_add, Quaternion.imK_add, Quaternion.re_sub, Quaternion.imI_sub,
    Quaternion.imJ_sub, Quaternion.imK_sub, Quaternion.re_star, Quaternion.imI_star,
    Quaternion.imJ_star, Quaternion.imK_star]
  ring

/-- Real trace of an octonion matrix. -/
noncomputable def matrixRealTrace (m : Matrix (Fin 3) (Fin 3) Octonion) : ℝ :=
  ∑ i, realPart (m i i)

/-- Sum of the three (real) diagonal entries. -/
noncomputable def cubicTrace : Albert →ₗ[ℝ] ℝ where
  toFun x := matrixRealTrace x.val
  map_add' x y := by simp [matrixRealTrace, Finset.sum_add_distrib]
  map_smul' t x := by simp [matrixRealTrace, Finset.mul_sum, smul_eq_mul]

/-- The real trace is cyclic on ordinary matrix products. -/
private theorem matrix_cycle (a b : Matrix (Fin 3) (Fin 3) Octonion) :
    matrixRealTrace (a * b) = matrixRealTrace (b * a) := by
  simp only [matrixRealTrace, Matrix.mul_apply, map_sum]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  exact realPart_cycle _ _

/-- Real trace kills the associator of ordinary octonion matrix multiplication. -/
private theorem matrix_assoc (a b c : Matrix (Fin 3) (Fin 3) Octonion) :
    matrixRealTrace ((a * b) * c) = matrixRealTrace (a * (b * c)) := by
  simp only [matrixRealTrace, Matrix.mul_apply, Finset.sum_mul, Finset.mul_sum, map_sum,
    realPart_assoc]
  apply Finset.sum_congr rfl
  intro i _
  rw [Finset.sum_comm]

/-- Symmetrization preserves the real trace of a two-factor product. -/
private theorem trace_prod (x y : Albert) :
    cubicTrace (x * y) = matrixRealTrace (x.val * y.val) := by
  change matrixRealTrace _ = _
  rw [HermMat.mul_val]
  have h := matrix_cycle y.val x.val
  simp only [matrixRealTrace, Matrix.smul_apply, Matrix.add_apply, map_smul, map_add,
    smul_eq_mul, ← Finset.mul_sum, Finset.sum_add_distrib] at *
  linarith [h]

/-- Associativity of the real trace form on Hermitian matrices. -/
theorem cubicTrace_assoc (x y z : Albert) :
    cubicTrace ((x * y) * z) = cubicTrace (x * (y * z)) := by
  rw [trace_prod, trace_prod, HermMat.mul_val, HermMat.mul_val, Matrix.smul_mul, Matrix.mul_smul,
    Matrix.add_mul, Matrix.mul_add]
  have h : matrixRealTrace ((y.val * x.val) * z.val) =
      matrixRealTrace (x.val * (z.val * y.val)) := by
    rw [matrix_assoc, matrix_cycle, matrix_assoc]
  have k := matrix_assoc x.val y.val z.val
  simp only [matrixRealTrace, Matrix.smul_apply, Matrix.add_apply, map_smul, map_add,
    smul_eq_mul, ← Finset.mul_sum, Finset.sum_add_distrib] at *
  linarith

/-- Trace of the identity matrix. -/
theorem cubicTrace_one : cubicTrace 1 = 3 := by
  norm_num [cubicTrace, matrixRealTrace, realPart, Fin.sum_univ_three]

end AlmostIdempotent.Albert
