/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Analysis.InnerProductSpace.SimplexFrame
public import AlmostIdempotent.SideResult.Corner
public import AlmostIdempotent.SideResult.Geometry.PauliMatrices

/-!
# Pauli generators and regular simplex frames

## Implementation notes
All Gram constraints use the Hilbert space inner product or the operator Jordan product.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

open Matrix

/-- Anticommuting Pauli strings and the vector deleted by hyperplane compression,
`s-spin` ⟨1⟩1 ⟨2⟩1–2. -/
theorem pauliSystem (k : ℕ) (hk : 4 ≤ k) :
    ∃ (G : Fin (2 * k) → Herm (2 ^ k)) (ξ : Hilb (2 ^ k)), ‖ξ‖ = 1 ∧
      (∀ i, inner ℂ ξ ((G i).val ξ) = 0) ∧
      (∀ i, LinearMap.trace ℂ _ (G i).val.toLinearMap = 0) ∧
      ∀ i j, jordanMul (G i) (G j) = if i = j then 1 else 0 := by
  let p := pauliMatrices k
  let T := Matrix.toEuclideanCLM (𝕜 := ℂ) (n := Fin (2 ^ k))
  let G (i : Fin (2 * k)) : Herm (2 ^ k) :=
    ⟨T (p.gen i), (show IsSelfAdjoint (p.gen i) from p.herm i).map _⟩
  let a : Fin (2 ^ k) :=
    ⟨0, (by decide : 0 < 2 ^ 4).trans_le (Nat.pow_le_pow_right (by decide) hk)⟩
  refine ⟨G, EuclideanSpace.single a 1, by simp, ?_, ?_, ?_⟩
  · intro i
    rw [EuclideanSpace.inner_single_left]
    change _ * ((p.gen i *ᵥ Pi.single a 1) a) = 0
    simp [p.diag]
  · intro i
    change LinearMap.trace ℂ _ (Matrix.toEuclideanLin (p.gen i)) = 0
    rw [Matrix.toEuclideanLin_eq_toLin_orthonormal, Matrix.trace_toLin_eq]
    simp [Matrix.trace, Matrix.diag, p.diag]
  · intro i j
    by_cases h : i = j
    · subst j
      rw [ite_eq_left rfl]
      apply Subtype.ext
      change (2⁻¹ : ℝ) • (T (p.gen i) * T (p.gen i) + T (p.gen i) * T (p.gen i)) = 1
      rw [← map_mul, p.square, map_one, ← two_smul ℝ, smul_smul]
      norm_num
    · rw [ite_eq_right h]
      apply Subtype.ext
      change (2⁻¹ : ℝ) • (T (p.gen i) * T (p.gen j) + T (p.gen j) * T (p.gen i)) = 0
      rw [← map_mul, ← map_mul, p.anti i j h, map_neg, neg_add_cancel, smul_zero]

/-- Gram matrix and tight frame identity of the regular simplex, `s-simplex` ⟨1⟩1. -/
theorem simplexFrame (n : ℕ) (hn : 256 ≤ n) :
    ∃ u : Fin n → Hilb (n - 1),
      (∀ i j, inner ℂ (u i) (u j) = if i = j then 1 else -1 / ((n : ℂ) - 1)) ∧
      ∀ x : Hilb (n - 1), ((n - 1 : ℕ) : ℂ) • (∑ i, inner ℂ (u i) x • u i) = (n : ℂ) • x := by
  exact EuclideanSpace.exists_regular_simplex_frame n (by omega)

end AlmostIdempotent.SideResult
