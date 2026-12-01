/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Grid
public import AlmostIdempotent.Approx.FirstIdempotent
public import AlmostIdempotent.Structure.NormTest

/-!
# Maximal diagonal and refinement (t2-uniformity 5, t2-effective 4.2)

The first step uses dimension as a bound on eligible sizes.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- Choose and reset a largest eligible diagonal (t2-uniformity 5). -/
theorem maximalDiagonal (ha : IsNormApproxJB h m e) (hu : UnitAction m e) (hn : ‖e‖ = 1)
    (hh : 0 ≤ h) (hs : h ≤ workingDefect n2Threshold) :
    ∃ (r : ℕ) (d : Diagonal m e h r), 0 < r ∧ d.Maximal := by
  sorry

/-- Splitting a nonscalar singleton contradicts maximality (t2-effective 4.2). -/
theorem scalarSingleton (hmax : d.Maximal) (i : Fin r) :
    d.B {i} = Submodule.span ℝ {d.p {i}} := by
  sorry

end AlmostIdempotent.N2
