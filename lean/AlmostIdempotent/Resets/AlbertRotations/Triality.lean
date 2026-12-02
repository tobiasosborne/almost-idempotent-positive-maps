/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.JordanRequirements

/-!
# Rigidity of the edge actions fixing an Albert frame

## Implementation notes

The orientation obstruction can be tested on four Cayley–Dickson basis pairs.
This avoids introducing a Clifford representation for the seven imaginary units.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped Quaternion

/-- After the action on the first edge has been removed, the two remaining actions
are given by a common scalar sign. -/
theorem albertTriality_kernel (S T : Octonion →ₗ[ℝ] Octonion)
    (h : ∀ x y, T (x * y) = x * S y) (hn : (S 1).normSq = 1) :
    ∃ r : ℝ, (r = 1 ∨ r = -1) ∧ (∀ x, S x = r • x) ∧ ∀ x, T x = r • x := by
  have he (x : Octonion) : T x = S x := by simpa using h 1 x
  have hs (x : Octonion) : S x = x * S 1 := by simpa [he] using h x 1
  obtain ⟨r, hr⟩ := octonionRightNucleus (S 1) fun x y ↦ by
    rw [← hs, ← hs, ← h, he]
  rw [hr] at hn
  have hsign : r = 1 ∨ r = -1 := by simpa [Octonion.normSq, Quaternion.normSq_smul] using hn
  refine ⟨r, hsign, ?_, ?_⟩
  · intro x
    rw [hs, hr, mul_smul_comm, mul_one]
  · intro x
    rw [he, hs, hr, mul_smul_comm, mul_one]

/-- An octonion that intertwines reversed left products vanishes. -/
private theorem reversed_nucleus {c : Octonion}
    (h : ∀ x y : Octonion, x * (y * c) = (y * x) * c) : c = 0 := by
  let i : Octonion := ⟨⟨0, 1, 0, 0⟩, 0⟩
  let j : Octonion := ⟨⟨0, 0, 1, 0⟩, 0⟩
  let k : Octonion := ⟨⟨0, 0, 0, 1⟩, 0⟩
  let l : Octonion := ⟨0, 1⟩
  have hf := congrArg Octonion.fst (h i j)
  have hi := congrArg Octonion.fst (h l i)
  have hj := congrArg Octonion.fst (h l j)
  have hk := congrArg Octonion.fst (h l k)
  simp [i, j, k, l, QuaternionAlgebra.ext_iff] at hf hi hj hk
  apply Octonion.ext <;> apply Quaternion.ext <;> simp <;> grind

/-- Octonion conjugation cannot be the first member of an invertible triality triple. -/
theorem albertTriality_not_conj (S T : Octonion ≃ₗ[ℝ] Octonion)
    (h : ∀ x y, T (x * y) = star x * S y) : False := by
  have he (x : Octonion) : T x = S x := by simpa using h 1 x
  have hs (x : Octonion) : S x = star x * S 1 := by simpa [he] using h x 1
  have hc : S 1 = 0 := reversed_nucleus fun x y ↦ by
    have hh := h (star x) (star y)
    rw [he, hs (star x * star y), hs (star y)] at hh
    simpa only [star_mul, star_star] using hh.symm
  have hz : (1 : Octonion) = 0 := S.injective (hc.trans S.map_zero.symm)
  exact one_ne_zero (show (1 : ℝ) = 0 from congrArg (fun q : Octonion ↦ q.fst.re) hz)

end AlmostIdempotent.N2
