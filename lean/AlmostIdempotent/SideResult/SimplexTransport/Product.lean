/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.Corner

/-!
# Products in concrete Jordan subspaces

## Implementation notes

The product is inherited from the ambient hermitian operators. Equal factors give the
ordinary operator square.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult.DiagonalPair

variable {d : ℕ} {C : Submodule ℝ (Herm d)}
variable (hm : ∀ x ∈ C, ∀ y ∈ C, jordanMul x y ∈ C)

/-- The concrete Jordan product restricted to a closed subspace. -/
noncomputable def prod (x y : C) : C := ⟨jordanMul x.val y.val, hm _ x.2 _ y.2⟩

/-- On equal arguments the Jordan product is the ordinary square. -/
theorem coe_prod_self (x : C) : ((prod hm x x).val : Mat d) = x.val.val * x.val.val := by
  change (2⁻¹ : ℝ) • (_ + _) = _
  module

end AlmostIdempotent.SideResult.DiagonalPair
