/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.Complex.Basic
public import Mathlib.Algebra.Polynomial.Roots

/-!
# The polynomial factor supported in the open unit disk

## Implementation notes

Algebraic multiplicities are retained throughout. The factor of the zero polynomial
is defined by the empty product, in line with Mathlib's convention for its roots.
-/

@[expose] public section

namespace Polynomial

/-- All roots strictly inside the unit disk, with multiplicity. -/
noncomputable def unitDiskRoots (p : ℂ[X]) : Multiset ℂ := by
  classical
  exact p.roots.filter (fun z => ‖z‖ < 1)

/-- The monic polynomial formed from the roots strictly inside the unit disk. -/
noncomputable def unitDiskFactor (p : ℂ[X]) : ℂ[X] :=
  (p.unitDiskRoots.map fun z => X - C z).prod

/-- The selected factor is monic, also when the disk contains no roots. -/
theorem monic_unitDiskFactor (p : ℂ[X]) : p.unitDiskFactor.Monic :=
  monic_multisetProd_X_sub_C _

/-- The selected factor divides the polynomial. -/
theorem unitDiskFactor_dvd (p : ℂ[X]) : p.unitDiskFactor ∣ p :=
  (Multiset.prod_dvd_prod_of_le (Multiset.map_le_map (Multiset.filter_le _ _))).trans
    p.prod_multiset_X_sub_C_dvd

/-- The selected factor has exactly the interior roots with their original multiplicities. -/
@[simp] theorem roots_unitDiskFactor (p : ℂ[X]) : p.unitDiskFactor.roots = p.unitDiskRoots :=
  roots_multiset_prod_X_sub_C _

/-- Its degree counts the interior roots. -/
@[simp] theorem natDegree_unitDiskFactor (p : ℂ[X]) :
    p.unitDiskFactor.natDegree = p.unitDiskRoots.card :=
  natDegree_multiset_prod_X_sub_C_eq_card _

/-- Interior root multisets add under multiplication of nonzero polynomials. -/
theorem unitDiskRoots_mul {p q : ℂ[X]} (hp : p ≠ 0) (hq : q ≠ 0) :
    (p * q).unitDiskRoots = p.unitDiskRoots + q.unitDiskRoots := by
  classical
  simp [unitDiskRoots, roots_mul (mul_ne_zero hp hq)]

end Polynomial
