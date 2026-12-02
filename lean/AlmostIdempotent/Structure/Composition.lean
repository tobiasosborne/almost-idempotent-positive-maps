/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.JordanRequirements
public import AlmostIdempotent.Structure.ApproxHurwitz
public import AlmostIdempotent.Approx.EffectiveConstants
public import AlmostIdempotent.Structure.Composition.Tensor

/-!
# Correction of triangle tensors (t2-effective 2.2 and 3.1)

The three edge spaces have been identified by Euclidean isometries.
The tensor is represented on a single Euclidean space only for this calculation.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- Polar correction to an exact norm-composition tensor (t2-effective 3.1). -/
theorem correctTriangle {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [FiniteDimensional ℝ V] (hd : Module.finrank ℝ V ∈ [1, 2, 4, 8])
    (B : Product V) {u : ℝ} (hu : 0 ≤ u) (hs : polarSmall * u + u < 1 / 2)
    (hb : ∀ x y, ‖x‖ = 1 → ‖y‖ = 1 → |‖B x y‖ ^ 2 - 1| ≤ u) :
    ∃ M : Product V, (∀ x y, ‖M x y‖ = ‖x‖ * ‖y‖) ∧
      ∀ x y, ‖M x y - B x y‖ ≤ polarFactor * u * ‖x‖ * ‖y‖ := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hd
  have hp : 0 < Module.finrank ℝ V := by omega
  obtain ⟨n, he⟩ := Nat.exists_eq_succ_of_ne_zero hp.ne'
  let b := (stdOrthonormalBasis ℝ V).reindex (finCongr he)
  exact correct_tensor_in_basis (by omega) b B hu hs hb

end AlmostIdempotent.N2
