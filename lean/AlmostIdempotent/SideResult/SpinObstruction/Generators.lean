/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.Corner
public import AlmostIdempotent.Jordan.Models.SpinFactor

/-!
# Symmetries from a concrete spin representation

## Implementation notes

Apply the representation to each unit coordinate vector and clear the factor
of one half in the operator Jordan product.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

/-- A unital Jordan representation carries the spin coordinate vectors to
pairwise anticommuting involutions on the representation space. -/
theorem spinGenerators {m d : ℕ} (j : SpinFactor m →ₗ[ℝ] Herm d)
    (hu : j 1 = 1) (hm : ∀ x y, j (x * y) = jordanMul (j x) (j y)) :
    ∃ C : Fin m → Module.End ℂ (Hilb d), (∀ i x, C i (C i x) = x) ∧
      ∀ i l, i ≠ l → ∀ x, C i (C l x) = -C l (C i x) := by
  let v (i : Fin m) : SpinFactor m := ⟨0, EuclideanSpace.single i 1⟩
  have hv (i j : Fin m) : v i * v j = if i = j then 1 else 0 := by
    by_cases h : i = j
    · subst j
      apply SpinFactor.ext <;> simp [v]
    · rw [ite_eq_right h]
      apply SpinFactor.ext <;> simp [v, EuclideanSpace.inner_single_left, h]
  let C (i : Fin m) := (j (v i)).val.toLinearMap
  have hrel (i l : Fin m) :
      (j (v i) : Mat d) * j (v l) + (j (v l) : Mat d) * j (v i) =
        if i = l then (2 : ℝ) • 1 else 0 := by
    have h := congrArg (fun x : Herm d ↦ (2 : ℝ) • (x : Mat d)) (hm (v i) (v l)).symm
    rw [coe_jordanMul, smul_smul, hv] at h
    split_ifs at h ⊢ <;> simpa [hu] using h
  have hs (i) (x : Hilb d) : C i (C i x) = x := by
    have h := congrArg (fun A : Mat d ↦ A x) (hrel i i)
    simp only [smul_apply, mul_apply_eq_comp, ← two_smul ℝ] at h
    exact (smul_right_injective _ (by norm_num : (2 : ℝ) ≠ 0)) h
  have ha (i l) (hil : i ≠ l) (x : Hilb d) : C i (C l x) = -C l (C i x) := by
    have h := congrArg (fun A : Mat d ↦ A x) (hrel i l)
    rw [ite_eq_right hil] at h
    exact eq_neg_of_add_eq_zero_left h
  exact ⟨C, hs, ha⟩

end AlmostIdempotent.SideResult
