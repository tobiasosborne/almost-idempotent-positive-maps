/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.Model

/-!
# Model specifications in the effective block and merge inductions

Only classified values of the link dimension occur in a proof.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- Classical or exceptional rank-three model selected by the link dimension
(t2-effective 3, 5). Used only after the dimension tests. -/
def matrixSpec (k n : ℕ) : ModelSpec :=
  match k with
  | 1 => ⟨[], [n], [], [], 0⟩
  | 2 => ⟨[], [], [n], [], 0⟩
  | 4 => ⟨[], [], [], [n], 0⟩
  | _ => ⟨[], [], [], [], 1⟩

/-- Scalar model for a singleton (t2-effective 5.1). -/
def scalarSpec := matrixSpec 1 1

/-- Spin model including its distinguished diagonal direction (t2-effective 5.1). -/
def spinSpec (k : ℕ) : ModelSpec := ⟨[1 + k], [], [], [], 0⟩

/-- Join two lists of factors for a binary merge (t2-assembly 2). -/
def joinSpec (a b : ModelSpec) : ModelSpec :=
  ⟨a.spin ++ b.spin, a.real ++ b.real, a.complex ++ b.complex, a.quaternion ++ b.quaternion,
    a.albert + b.albert⟩

end AlmostIdempotent.N2
