/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Analysis.Matrix.OrthogonalRotations
public import AlmostIdempotent.Resets.Matrix.Commutators
public import AlmostIdempotent.Resets.Matrix.PairBlocks
public import Mathlib.Analysis.Real.Pi.Bounds

/-!
# A single commutator for simultaneous real plane rotations

## Implementation notes

On each rotation plane take a diagonal reflection as the first Hermitian factor and
half the rotation angle as an off-diagonal entry of the second factor.
-/

@[expose] public section

noncomputable section

open scoped Matrix
open Matrix

namespace AlmostIdempotent.N2

/-- The diagonal reflection and the symmetric weighted matching generate the skew
rotation blocks, with total cost at most half the largest absolute angle. -/
private theorem real_matching_log {n : ℕ} (p : Fin n → Fin n) (hp : Function.Involutive p)
    (t : Fin n → ℝ) (ht : ∀ i, t (p i) = -t i) (hb : ∀ i, |t i| ≤ Real.pi) :
    ∃ a b : HermMat ℝ n, ‖a‖ * ‖b‖ ≤ Real.pi / 2 ∧
      a.val * b.val - b.val * a.val = of (fun i j ↦ if p i = j then t i else 0) := by
  let d := fun i ↦ if i < p i then (1 : ℝ) else -1
  let u := fun i ↦ t i / 2
  let a := scalarDiagonal ℝ n d
  let b := pairedMatrix p hp u
  have ha : ‖a‖ ≤ 1 := scalarDiagonal_norm_le d zero_le_one fun i ↦ by
    dsimp only [d]; split <;> norm_num
  have hbn : ‖b‖ ≤ Real.pi / 2 := by
    apply pairedMatrix_norm_le (fun z : ℝ ↦ z ^ 2) (by simp [pow_two]) (by simp) (by simp)
      sq_nonneg hp u (by positivity)
    intro i
    dsimp only [u]
    apply sq_le_sq' <;> linarith [(abs_le.mp (hb i)).1, (abs_le.mp (hb i)).2]
  refine ⟨a, b, (mul_le_mul ha hbn (norm_nonneg _) zero_le_one).trans_eq (one_mul _), ?_⟩
  apply Matrix.ext
  intro i j
  change (diagonal d * b.val) i j - (b.val * diagonal d) i j = _
  rw [diagonal_mul, mul_diagonal]
  by_cases hij : p i = j
  · subst j
    rcases lt_trichotomy i (p i) with h | h | h
    · simp [b, pairedMatrix, matchingWeight, d, u, hp i, h, h.asymm]
    · have h0 : t i = 0 := by have := ht i; rw [← h] at this; linarith
      simp [b, pairedMatrix, matchingWeight, d, u, ← h, h0]
    · simp [b, pairedMatrix, matchingWeight, d, u, hp i, h, h.asymm, ht]; ring
  · simp [b, pairedMatrix, hij]

/-- Every real determinant-one conjugation admits a bounded commutator logarithm
from its rotation planes (t2-reset-bijective 3.1). -/
theorem realBoundedMatrixLogs {n : ℕ} : BoundedMatrixLogs (specialOrthogonalActions n) := by
  rintro g ⟨U, hd, hu, hg⟩
  obtain ⟨Q, p, t, hp, ht, hb, hU⟩ := Matrix.exists_rotation_plane_logarithm U hu hd
  obtain ⟨a, b, hc, he⟩ := real_matching_log p hp t ht hb
  obtain ⟨S, hcost, hlog⟩ := conjugateCommutatorLog Q [(a,b)]
  have he' : NormedSpace.exp (commutatorLog S) = U := by
    rw [hlog, hU]
    simp [commutatorLog, he]
  refine ⟨S, ?_, fun x ↦ ?_⟩
  · simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, add_zero] at hcost
    linarith [Real.pi_lt_four]
  · rw [he', hg]
    rfl

end AlmostIdempotent.N2
