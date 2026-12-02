/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.Albert

/-!
# Automorphism invariance of the Albert trace

## Implementation notes

Associativity of a linear functional's trace form determines the functional up to scale.
The Peirce multiplication rules force it to vanish on edges and take equal values on all
diagonal units.
-/

@[expose] public section

namespace AlmostIdempotent.Albert

/-- The diagonal units and cyclic edge matrices reconstruct a Hermitian matrix. -/
theorem coordinate_expansion (x : Albert) :
    x = ∑ i, diagCoord x i • diagonal i + ∑ i, edge i (edgeCoord x i) := by
  obtain ⟨⟨d, e⟩, rfl⟩ := coordinates.symm.surjective x
  change ofCoordinates d e = _
  simp only [show coordinates.symm (d, e) = ofCoordinates d e from rfl, diagCoord_of, edgeCoord_of]
  apply HermMat.ext
  ext i j : 1
  fin_cases i <;> fin_cases j <;>
    simp [Fin.sum_univ_three, diagonal, edge, ofCoordinates, Matrix.single, Fin.reduceAdd]

private theorem trace_unique (f : Albert →ₗ[ℝ] ℝ)
    (hf : ∀ x y z, f ((x * y) * z) = f (x * (y * z))) (hu : f 1 = 3) (x : Albert) :
    f x = cubicTrace x := by
  have hedge (i : Fin 3) (a : Octonion) : f (edge i a) = 0 := by
    have h := hf (diagonal i) (diagonal i) (edge i a)
    simp only [diagonal_mul_diagonal, diagonal_mul_edge, true_or, ite_true,
      mul_smul_comm, map_smul, smul_eq_mul] at h
    linarith
  have hadj (i : Fin 3) : f (diagonal i) = f (diagonal (i + 1)) := by
    have h := hf (diagonal i) (edge i 1) (edge i 1)
    have hne : i ≠ i + 1 := by fin_cases i <;> decide
    simp [edge_square, diagonal_mul_edge, smul_mul_assoc, mul_add, diagonal_mul_diagonal,
      hne, Octonion.normSq, smul_eq_mul] at h
    linarith
  have h01 : f (diagonal 0) = f (diagonal 1) := hadj 0
  have h12 : f (diagonal 1) = f (diagonal 2) := hadj 1
  have hunit : diagonal 0 + diagonal 1 + diagonal 2 = 1 := by
    apply HermMat.ext
    ext i j : 1
    fin_cases i <;> fin_cases j <;> simp [diagonal, Matrix.single]
  rw [← hunit, map_add, map_add] at hu
  have h0 : f (diagonal 0) = 1 := by linarith
  have h1 : f (diagonal 1) = 1 := by linarith
  have h2 : f (diagonal 2) = 1 := by linarith
  have hd (i : Fin 3) : f (diagonal i) = 1 := by
    fin_cases i
    exacts [h0, h1, h2]
  conv_lhs => rw [coordinate_expansion x]
  simp only [map_add, map_sum, map_smul, hd, smul_eq_mul, mul_one, hedge, Finset.sum_const_zero,
    add_zero]
  rfl

/-- Every Jordan automorphism preserves the real diagonal trace. -/
theorem cubicTrace_map (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ a b, g (a * b) = g a * g b)
    (x : Albert) : cubicTrace (g x) = cubicTrace x := by
  apply trace_unique (cubicTrace.comp g.toLinearMap)
  · intro a b c
    simpa only [LinearMap.comp_apply, LinearEquiv.coe_coe, hg] using
      cubicTrace_assoc (g a) (g b) (g c)
  · have h := hg 1 (g.symm 1)
    rw [one_mul, g.apply_symm_apply, mul_one] at h
    exact (congrArg cubicTrace h.symm).trans cubicTrace_one

end AlmostIdempotent.Albert
