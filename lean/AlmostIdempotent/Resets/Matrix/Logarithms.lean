/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Matrix.QuaternionPairs
public import AlmostIdempotent.Resets.Matrix.Commutators
public import Mathlib.Analysis.Real.Pi.Bounds
public import Mathlib.Analysis.Quaternion
public import Mathlib.Analysis.SpecialFunctions.Exponential

/-!
# Quaternionic unitary commutator logarithms

## Implementation notes

The quaternionic unitary spectral theorem places every diagonal entry in the same
complex slice. Exponentiating the paired commutators there recovers the conjugation.
-/

@[expose] public section

noncomputable section

open scoped Quaternion Matrix
open Matrix NormedSpace

namespace AlmostIdempotent.N2

variable {n : ℕ}

/-- The exponential of the logarithm in the complex slice is the principal unit phase. -/
private theorem exp_phase (θ : ℝ) :
    exp (⟨0, θ, 0, 0⟩ : ℍ[ℝ]) = ⟨Real.cos θ, Real.sin θ, 0, 0⟩ := by
  let +nondep : NormedAlgebra ℚ ℍ[ℝ] := .restrictScalars ℚ ℝ _
  have h := map_exp Quaternion.ofComplex
    Quaternion.ofComplex.toLinearMap.continuous_of_finiteDimensional ((θ : ℂ) * Complex.I)
  rw [← Complex.exp_eq_exp_ℂ, Complex.exp_mul_I] at h
  have hi : Quaternion.ofComplex ((θ : ℂ) * Complex.I) = (⟨0, θ, 0, 0⟩ : ℍ[ℝ]) := by
    change Quaternion.coeComplex _ = _
    apply Quaternion.ext <;> simp [Quaternion.coeComplex, Complex.mul_re, Complex.mul_im]
  rw [← hi, ← h]
  change Quaternion.coeComplex _ = _
  apply Quaternion.ext <;> simp [Quaternion.coeComplex, Complex.mul_re, Complex.mul_im,
    Complex.cos_ofReal_re, Complex.sin_ofReal_re]

/-- Every quaternionic unitary in rank at least two has a commutator logarithm of cost
at most two pi, before conversion to Jordan multipliers. -/
theorem quaternionBoundedMatrixLogs (hn : 2 ≤ n) :
    BoundedMatrixLogs (matrixActionGroup ℍ[ℝ] n).carrier := by
  let +nondep : NormedAlgebra ℚ ℍ[ℝ] := .restrictScalars ℚ ℝ _
  intro g hg
  obtain ⟨U, hU, hU', hg⟩ := hg
  obtain ⟨Q, θ, ⟨hQ, hQ'⟩, hθ, he⟩ := Inputs.quat_unitary_diagonalize U ⟨hU, hU'⟩
  obtain ⟨S, hcost, hlog⟩ := quaternion_phase_commutators hn θ Real.pi_pos.le hθ
  let V : unitary (Matrix (Fin n) (Fin n) ℍ[ℝ]) := ⟨Q, hQ', hQ⟩
  obtain ⟨S', hc', hS'⟩ := conjugateCommutatorLog V S
  have hExp : exp (commutatorLog S') = U := by
    rw [hS', show commutatorLog S = _ from hlog, Matrix.exp_diagonal]
    change Q * diagonal _ * Qᴴ = U
    have hdi : exp (fun i ↦ (⟨0, θ i, 0, 0⟩ : ℍ[ℝ])) =
        (fun i ↦ (⟨Real.cos (θ i), Real.sin (θ i), 0, 0⟩ : ℍ[ℝ])) := by
      funext i
      rw [Pi.coe_exp, exp_phase]
    rw [hdi, ← he, ← Matrix.mul_assoc, ← Matrix.mul_assoc, hQ, one_mul, Matrix.mul_assoc, hQ,
      mul_one]
  exact ⟨S', hc'.trans_le (hcost.trans (by linarith [Real.pi_lt_four])), fun x ↦ by rw [hExp, hg]⟩

end AlmostIdempotent.N2
