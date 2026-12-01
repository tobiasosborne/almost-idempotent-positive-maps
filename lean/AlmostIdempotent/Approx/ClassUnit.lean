/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
public import AlmostIdempotent.Approx.EffectiveConstants

/-!
# Unit normalization (t2-class-unit)

The primed norm is represented isometrically by scaling coordinates.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Forgetting the order on a nonzero ordered algebra (t2-class-unit 1). -/
theorem forgetOrder [PartialOrder A] [Nontrivial A] {m : Product A} {e : A} {ε : ℝ}
    (hε : 0 ≤ ε) (hA : IsOrderedApproxJB ε m e) : IsNormApproxJB ε m e := by
  sorry

/-- Invertibility and exact unit after scalar transport (t2-class-unit 2). -/
theorem normalizeUnit {m : Product A} {e : A} {ε : ℝ} (hA : IsNormApproxJB ε m e)
    (hε : ε ≤ unitRadius) :
    IsUnit (m e) ∧ UnitAction (workingMul m e) (workingUnit e) ∧ ‖workingUnit e‖ = 1 := by
  sorry

/-- Bilinear replacement in the two squares and the Jordan words (t2-class-unit 3–5). -/
theorem normalizeDefect {m : Product A} {e : A} {ε : ℝ} (hA : IsNormApproxJB ε m e)
    (hε : ε ≤ unitRadius) : IsNormApproxJB (workingDefect ε) (workingMul m e) (workingUnit e) := by
  sorry

/-- Dictionary comparison from the old coordinates to the normalized ones (t2-class-unit QED).
Division by the unit norm represents the identity into the primed norm. -/
theorem normalizeIncl {m : Product A} {e : A} {ε : ℝ} (ha : IsNormApproxJB ε m e)
    (hs : ε ≤ unitRadius) :
    IsApproxIncl (2 * ε) (fun x y ↦ m x y) e (fun x y ↦ workingMul m e x y) (workingUnit e)
      (‖e‖⁻¹ • (LinearMap.id : Module.End ℝ A)) := by
  sorry

end AlmostIdempotent.N2
