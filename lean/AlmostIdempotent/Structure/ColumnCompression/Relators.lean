/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.Primitive

/-!
# Primitive relators at the moving anchors

## Implementation notes

The only changed image is the real link. Square and half-product estimates use the
two prescribed target anchors, and products with incident old edges are exact words.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {n l k : ℕ}

variable [∀ n, HermMat.StandardCase K n]
variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} {d : Diagonal m e h r}

attribute [local instance 2000] NormedAddCommGroup.toNorm

omit [∀ n, HermMat.StandardCase K n] [StarModule ℝ K] in
/-- The basis matrix for an entry at label (0,l,0) is the real link. -/
theorem ScalarBasis.link_entry (B : ScalarBasis K k) (p : Fin l) (hp : p.val = 0)
    (u : Entry l k) (hu : u.val.1.val = 0 ∧ u.val.2.1.val = l ∧ u.val.2.2.val = 0) :
    B.entry u = edgeEntry p.castSucc (Fin.last l) 1 := by
  have ha : u.val.1 = p.castSucc := Fin.ext (hu.1.trans hp.symm)
  have hb : u.val.2.1 = Fin.last l := Fin.ext hu.2.1
  have hc : B.element u.val.2.2 = 1 := by
    apply B.injective
    rw [B.image, B.unit, hu.2.2]
    rfl
  simp [ScalarBasis.entry, ha, hb, hc, Fin.castSucc_ne_last]

end AlmostIdempotent.N2.ColumnCompression
