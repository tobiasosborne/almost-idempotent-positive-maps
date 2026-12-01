/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Peirce
public import AlmostIdempotent.Jordan.Quadratic
public import Mathlib.Data.Fintype.Prod

/-!
# Finite Peirce systems and frames

## Implementation notes

The indices are finite even when the algebra has infinite dimension (HOS 2.6.1–5). Upper-
triangular pairs index the direct sum.
-/

@[expose] public section

noncomputable section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [RealJordanAlgebra A]

/-- Minimality among nonzero idempotents under the subprojection relation, HOS 2.9.4. -/
def IsMinimalIdempotent (p : A) : Prop :=
  IsIdempotentElem p ∧ p ≠ 0 ∧ ∀ q : A, IsIdempotentElem q → p * q = q → q = 0 ∨ q = p

/-- An orthogonal resolution of the chosen unit, HOS 2.6.1. Zero entries are allowed. -/
structure OrthogonalSystem (A : Type*) [RealJordanAlgebra A] [One A] (n : ℕ) where
  /-- The idempotents. -/
  point : Fin n → A
  /-- Each entry is idempotent. -/
  idem : ∀ i, IsIdempotentElem (point i)
  /-- Distinct entries annihilate each other. -/
  orthogonal : Pairwise fun i j => point i * point j = 0
  /-- The entries sum to the specified identity. -/
  sum_eq_one : ∑ i, point i = 1

/-- A frame is a resolution by minimal idempotents, HOS 2.9.4(iii). -/
structure Frame (A : Type*) [RealJordanAlgebra A] [One A] (n : ℕ) extends OrthogonalSystem A n where
  /-- Every entry is minimal in the ambient algebra. -/
  minimal : ∀ i, IsMinimalIdempotent (point i)

variable [One A] {n : ℕ} (P : OrthogonalSystem A n)

/-- An unordered pair of indices, recorded in increasing order (HOS 2.6.5). -/
abbrev PeirceIndex (n : ℕ) := {ij : Fin n × Fin n // ij.1 ≤ ij.2}

/-- The diagonal one-space or common half-space (HOS 2.6.5). -/
def jointSpace (i j : Fin n) : Submodule ℝ A :=
  if i = j then peirceSpace (P.point i) 1
  else peirceSpace (P.point i) (1 / 2) ⊓ peirceSpace (P.point j) (1 / 2)

/-- Joint Peirce projection, including the factor four on edges (HOS (2.70)). -/
def jointProj (i j : Fin n) : Module.End ℝ A :=
  if i = j then quadraticRep (P.point i) else 4 • (leftMul (P.point i) * leftMul (P.point j))

/-- Each joint projection takes values in the indicated space, HOS 2.6.5. -/
theorem jointProj_mem (i j : Fin n) (x : A) : jointProj P i j x ∈ jointSpace P i j := by
  sorry

/-- The projections resolve the identity, HOS 2.6.5. -/
theorem sum_jointProj [Std.LawfulIdentity (α := A) (· * ·) 1] (x : A) :
    ∑ k : PeirceIndex n, jointProj P k.1.1 k.1.2 x = x := by
  sorry

/-- A projection extracts its own component from the joint spaces, HOS 2.6.5. -/
theorem jointProj_component (k l : PeirceIndex n) (x : jointSpace P l.1.1 l.1.2) :
    jointProj P k.1.1 k.1.2 x = if k = l then (x : A) else 0 := by
  sorry

/-- Joint decomposition with the projection formulas and inverse addition, HOS 2.6.5. -/
def frameDecomposition [Std.LawfulIdentity (α := A) (· * ·) 1] :
    A ≃ₗ[ℝ] ((k : PeirceIndex n) → jointSpace P k.1.1 k.1.2) where
  toFun x k := ⟨_, jointProj_mem P _ _ x⟩
  invFun v := ∑ k, (v k : A)
  left_inv := sum_jointProj P
  right_inv v := by
    funext k
    apply Subtype.ext
    simp [map_sum, jointProj_component P k _ (v _)]
  map_add' x y := by ext k; apply map_add
  map_smul' t x := by ext k; apply map_smul

/-- Disjoint pairs annihilate one another, including diagonal pairs (HOS 2.6.5). -/
theorem joint_mul_disjoint {i j k l : Fin n} (hik : i ≠ k) (hil : i ≠ l) (hjk : j ≠ k)
    (hjl : j ≠ l) {x y : A} (hx : x ∈ jointSpace P i j) (hy : y ∈ jointSpace P k l) :
    x * y = 0 := by
  sorry

/-- Incident pairs multiply into the pair of outside indices, HOS 2.6.5. -/
theorem joint_mul_incident {i j k : Fin n} (hik : i ≠ k) {x y : A}
    (hx : x ∈ jointSpace P i j) (hy : y ∈ jointSpace P j k) : x * y ∈ jointSpace P i k := by
  sorry

/-- An edge times itself has only its two diagonal components, HOS 2.6.5. -/
theorem joint_mul_same {i j : Fin n} {x y : A} (hx : x ∈ jointSpace P i j)
    (hy : y ∈ jointSpace P i j) : x * y ∈ jointSpace P i i ⊔ jointSpace P j j := by
  sorry

end AlmostIdempotent.RealJordanAlgebra
