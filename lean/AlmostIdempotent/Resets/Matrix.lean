/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Matrix.OrbitEstimates
public import AlmostIdempotent.Resets.Spin

/-!
# t2-reset-bijective 3–5

## Implementation notes

In ranks zero and one the unit spans the block. In larger ranks the group average
and the trace extension of the diagonal correction are combined with their separate costs.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped Quaternion

/-- Quaternionic and complex unitary conjugations have a uniformly bounded averaging cost
(t2-reset-bijective 3.2–3, 4). -/
theorem unitaryAverages (n : ℕ) :
    AverageEstimate (matrixActions ℂ n) classicalRotationCost ∧
      AverageEstimate (matrixActions ℍ[ℝ] n) classicalRotationCost := by
  by_cases hn : n ≤ 1
  · obtain ⟨_, hc, hq⟩ := classical_small_span_one hn
    exact ⟨scalarAverageEstimate hc _, scalarAverageEstimate hq _⟩
  have hn' : 2 ≤ n := by omega
  exact ⟨averageOfBoundedMatrixLogs hn' (matrixActionGroup ℂ n) (fun _ h ↦ h)
      (complexBoundedMatrixLogs hn'),
    averageOfBoundedMatrixLogs hn' (matrixActionGroup ℍ[ℝ] n) (fun _ h ↦ h)
      (quaternionBoundedMatrixLogs hn')⟩

/-- Conjugations by special orthogonal matrices on the real block (t2-reset-bijective 3.1, 4).
The even-dimensional real case requires the determinant condition. -/
theorem orthogonalAverage (n : ℕ) :
    AverageEstimate {g : HermMat ℝ n ≃ₗ[ℝ] HermMat ℝ n |
      ∃ U : Matrix (Fin n) (Fin n) ℝ, U.det = 1 ∧ U * U.transpose = 1 ∧
        ∀ x, (g x).val = U * x.val * U.transpose} classicalRotationCost := by
  by_cases hn : n ≤ 1
  · exact scalarAverageEstimate (classical_small_span_one hn).1 _
  exact averageOfBoundedMatrixLogs (by omega) (specialOrthogonalActionGroup n)
    (specialOrthogonalActions_subset n) realBoundedMatrixLogs

/-- Classical block estimates from conjugation averaging and diagonal restriction
(t2-reset-bijective 3–5). -/
theorem classicalEstimate (n : ℕ) :
    LinearEstimate (HermMat ℝ n) matrixK ∧ LinearEstimate (HermMat ℂ n) matrixK ∧
      LinearEstimate (HermMat ℍ[ℝ] n) matrixK := by
  by_cases hn : n ≤ 1
  · obtain ⟨hr, hc, hq⟩ := classical_small_span_one hn
    exact ⟨scalarLinearEstimate hr, scalarLinearEstimate hc, scalarLinearEstimate hq⟩
  have hn' : 2 ≤ n := by omega
  obtain ⟨hc, hq⟩ := unitaryAverages n
  exact ⟨classicalEstimate_of_average (G := specialOrthogonalActions n) (orthogonalAverage n)
      ((realSpectralDiagonal (K := ℝ) hn').invariantCorrection hn'),
    classicalEstimate_of_average hc ((complexSpectralDiagonal n).invariantCorrection hn'),
    classicalEstimate_of_average hq ((quaternionSpectralDiagonal n).invariantCorrection hn')⟩

end AlmostIdempotent.N2
