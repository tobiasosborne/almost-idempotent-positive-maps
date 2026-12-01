/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Links


/-!
# Concrete model specifications used in block induction (t2-blocks 1)

Matrix types are selected only after the finite link dimension test.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- Dictionary isomorphism onto a particular corner (t2-blocks 1). -/
abbrev Recognized (S : Finset (Fin r)) (s : ModelSpec) (δ : ℝ) :=
  Models (JBModel s) δ (d.diamond S) (d.unit S)

end AlmostIdempotent.N2
