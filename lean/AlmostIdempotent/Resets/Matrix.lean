/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Averaging
public import AlmostIdempotent.Resets.Spin

/-!
# t2-reset-bijective 3–5

The output is the normalized cochain estimate used in the direct sum.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped Quaternion

/-- Conjugations by unitary matrices, including orthogonals in the real case
(t2-reset-bijective 3–4). -/
def matrixActions (K : Type) [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
    (n : ℕ) [HermMat.StandardCase K n] : Set (HermMat K n ≃ₗ[ℝ] HermMat K n) :=
  {g | ∃ U : Matrix (Fin n) (Fin n) K, U * U.conjTranspose = 1 ∧ U.conjTranspose * U = 1 ∧
    ∀ x, (g x).val = U * x.val * U.conjTranspose}

/-- Quaternionic and complex unitary conjugations have a uniformly bounded averaging cost
(t2-reset-bijective 3.2–3, 4). -/
theorem unitaryAverages (n : ℕ) :
    AverageEstimate (matrixActions ℂ n) classicalRotationCost ∧
      AverageEstimate (matrixActions ℍ[ℝ] n) classicalRotationCost := by
  sorry

/-- Conjugations by special orthogonal matrices on the real block (t2-reset-bijective 3.1, 4).
The even-dimensional real case requires the determinant condition. -/
theorem orthogonalAverage (n : ℕ) :
    AverageEstimate {g : HermMat ℝ n ≃ₗ[ℝ] HermMat ℝ n |
      ∃ U : Matrix (Fin n) (Fin n) ℝ, U.det = 1 ∧ U * U.transpose = 1 ∧
        ∀ x, (g x).val = U * x.val * U.transpose} classicalRotationCost := by
  sorry

/-- Classical block estimates from conjugation averaging and diagonal restriction
(t2-reset-bijective 3–5). -/
theorem classicalEstimate (n : ℕ) :
    LinearEstimate (HermMat ℝ n) matrixK ∧ LinearEstimate (HermMat ℂ n) matrixK ∧
      LinearEstimate (HermMat ℍ[ℝ] n) matrixK := by
  sorry

end AlmostIdempotent.N2
