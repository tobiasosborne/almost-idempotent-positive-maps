/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Matrix.Actions

/-!
# The unitary and special orthogonal conjugation groups

## Implementation notes

Products compose the implementing matrices. Taking the transpose gives the inverse
for a special orthogonal conjugation.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- Unitary conjugations form a subgroup of the real-linear automorphisms. -/
def matrixActionGroup (K : Type) [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
    (n : ℕ) [HermMat.StandardCase K n] : Subgroup (HermMat K n ≃ₗ[ℝ] HermMat K n) where
  carrier := matrixActions K n
  one_mem' := ⟨1, by simp, by simp, by simp⟩
  mul_mem' := by
    rintro g h ⟨U, hU, hU', hg⟩ ⟨V, hV, hV', hh⟩
    refine ⟨U * V, ?_, ?_, fun x ↦ ?_⟩
    · rw [Matrix.conjTranspose_mul, Matrix.mul_assoc, ← Matrix.mul_assoc V, hV, one_mul, hU]
    · rw [Matrix.conjTranspose_mul, Matrix.mul_assoc, ← Matrix.mul_assoc U.conjTranspose, hU',
        one_mul, hV']
    · change (g (h x)).val = _
      rw [hg, hh, Matrix.conjTranspose_mul]
      simp only [Matrix.mul_assoc]
  inv_mem' := by
    rintro g ⟨U, hU, hU', hg⟩
    refine ⟨U.conjTranspose, by simpa using hU', by simpa using hU, fun x ↦ ?_⟩
    obtain ⟨z, rfl⟩ := g.surjective x
    change (g.symm (g z)).val = _
    rw [g.symm_apply_apply, hg, Matrix.conjTranspose_conjTranspose, ← Matrix.mul_assoc,
      ← Matrix.mul_assoc, hU', one_mul, Matrix.mul_assoc, hU', mul_one]

/-- Special orthogonal conjugations form a subgroup, also in even rank. -/
def specialOrthogonalActionGroup (n : ℕ) : Subgroup (HermMat ℝ n ≃ₗ[ℝ] HermMat ℝ n) where
  carrier := specialOrthogonalActions n
  one_mem' := ⟨1, by simp, by simp, by simp⟩
  mul_mem' := by
    rintro g h ⟨U, dU, hU, hg⟩ ⟨V, dV, hV, hh⟩
    refine ⟨U * V, by simp [dU, dV], ?_, fun x ↦ ?_⟩
    · rw [Matrix.transpose_mul, Matrix.mul_assoc, ← Matrix.mul_assoc V, hV, one_mul, hU]
    · change (g (h x)).val = _
      rw [hg, hh, Matrix.transpose_mul]
      simp only [Matrix.mul_assoc]
  inv_mem' := by
    rintro g ⟨U, dU, hU, hg⟩
    have hU' := mul_eq_one_comm.mp hU
    refine ⟨U.transpose, by simpa using dU, by simpa using hU', fun x ↦ ?_⟩
    obtain ⟨z, rfl⟩ := g.surjective x
    change (g.symm (g z)).val = _
    rw [g.symm_apply_apply, hg, Matrix.transpose_transpose, ← Matrix.mul_assoc,
      ← Matrix.mul_assoc, hU', one_mul, Matrix.mul_assoc, hU', mul_one]

/-- A special orthogonal conjugation belongs to the full real unitary action. -/
theorem specialOrthogonalActions_subset (n : ℕ) :
    specialOrthogonalActions n ⊆ matrixActions ℝ n := by
  rintro g ⟨U, _, hU, hg⟩
  exact ⟨U, by simpa using hU, by simpa using mul_eq_one_comm.mp hU, by simpa using hg⟩

end AlmostIdempotent.N2
