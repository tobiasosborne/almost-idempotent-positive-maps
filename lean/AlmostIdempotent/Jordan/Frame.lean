/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Peirce
public import AlmostIdempotent.Jordan.Frame.Orthogonal
public import AlmostIdempotent.Jordan.Quadratic
public import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Module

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

/-- The diagonal projection as a polynomial in multiplication by the point. -/
private theorem jointProj_diag (i : Fin n) (x : A) :
    jointProj P i i x = (2 : ℝ) • (P.point i * (P.point i * x)) - P.point i * x := by
  simp only [jointProj, ite_true, ← peirceOne_eq_quadraticRep (P.idem i), peirceOne_apply]

/-- The edge projection as the product of the two commuting multipliers. -/
private theorem jointProj_edge {i j : Fin n} (h : i ≠ j) (x : A) :
    jointProj P i j x = (4 : ℝ) • (P.point i * (P.point j * x)) := by
  rw [jointProj, ite_eq_right h]
  change (4 : ℕ) • (P.point i * (P.point j * x)) = _
  module

/-- Each joint projection takes values in the indicated space, HOS 2.6.5. -/
theorem jointProj_mem (i j : Fin n) (x : A) : jointProj P i j x ∈ jointSpace P i j := by
  rcases eq_or_ne i j with rfl | hij
  · simpa only [jointProj, jointSpace, ite_true, ← peirceOne_eq_quadraticRep (P.idem i)]
      using (peirceProjections_mem (P.idem i) x).2.2
  · rw [jointSpace, ite_eq_right hij, jointProj_edge P hij]
    apply Submodule.smul_mem
    refine ⟨mul_mul_mem_half_of_orthogonal (P.idem i) (P.orthogonal hij) x, ?_⟩
    rw [mul_mul_of_orthogonal (P.idem i) (P.orthogonal hij)]
    exact mul_mul_mem_half_of_orthogonal (P.idem j) (P.orthogonal hij.symm) x

/-- Adding the two triangular entries gives an ordered-pair formula, corrected on the diagonal. -/
private theorem jointProj_triangle (i j : Fin n) (x : A) :
    (if i ≤ j then jointProj P i j x else 0) + (if j ≤ i then jointProj P j i x else 0) =
      (4 : ℝ) • (P.point i * (P.point j * x)) -
        (if i = j then (2 : ℝ) • (P.point i * x) else 0) := by
  rcases lt_trichotomy i j with hij | rfl | hji
  · simp [hij.le, hij.not_ge, hij.ne, jointProj_edge P hij.ne]
  · simp only [le_refl, ite_true, jointProj_diag]
    module
  · simp [hji.le, hji.not_ge, hji.ne.symm, jointProj_edge P hji.ne,
      mul_mul_of_orthogonal (P.idem i) (P.orthogonal hji.ne.symm)]

/-- The projections resolve the identity, HOS 2.6.5. -/
theorem sum_jointProj [Std.LawfulIdentity (α := A) (· * ·) 1] (x : A) :
    ∑ k : PeirceIndex n, jointProj P k.1.1 k.1.2 x = x := by
  let f (i j : Fin n) := if i ≤ j then jointProj P i j x else 0
  have ht : ∑ i, ∑ j, f i j = ∑ k : PeirceIndex n, jointProj P k.1.1 k.1.2 x := by
    rw [← Fintype.sum_prod_type']
    apply Finset.sum_congr_set {k : Fin n × Fin n | k.1 ≤ k.2}
    · intro k hk
      exact ite_eq_left hk
    · intro k hk
      exact ite_eq_right hk
  have h := Finset.sum_congr rfl fun (i : Fin n) (_ : i ∈ Finset.univ) =>
    Finset.sum_congr rfl fun (j : Fin n) (_ : j ∈ Finset.univ) => jointProj_triangle P i j x
  change ∑ i, ∑ j, (f i j + f j i) = _ at h
  simp only [Finset.sum_add_distrib, Finset.sum_sub_distrib, Finset.sum_ite_eq,
    Finset.mem_univ, ite_true, ← Finset.smul_sum, ← Finset.mul_sum, ← Finset.sum_mul,
    P.sum_eq_one, show ∀ y : A, (1 : A) * y = y from Std.LawfulLeftIdentity.left_id] at h
  rw [Finset.sum_comm (f := fun i j => f j i), ht] at h
  linear_combination (norm := module) (1 / 2 : ℝ) • h

/-- An edge lies in the one-space of the sum of its endpoints. -/
private theorem jointSpace_le_sum_one {i j : Fin n} (hij : i ≠ j) :
    jointSpace P i j ≤ peirceSpace (P.point i + P.point j) 1 := by
  intro x hx
  rw [jointSpace, ite_eq_right hij] at hx
  apply mem_peirceSpace_iff.mpr
  rw [add_mul, mem_peirceSpace_iff.mp hx.1, mem_peirceSpace_iff.mp hx.2]
  module

/-- A point outside a pair annihilates its joint space. -/
private theorem point_mul_of_outside {i j k : Fin n} (hki : k ≠ i) (hkj : k ≠ j)
    {x : A} (hx : x ∈ jointSpace P i j) : P.point k * x = 0 := by
  rcases eq_or_ne i j with rfl | hij
  · exact mul_eq_zero_of_orthogonal_one (P.idem i) (P.orthogonal hki.symm)
      (by simpa [jointSpace] using hx)
  · apply mul_eq_zero_of_orthogonal_one
      (idem_add_of_orthogonal (P.idem i) (P.idem j) (P.orthogonal hij)) _
      (jointSpace_le_sum_one P hij hx)
    simp [add_mul, P.orthogonal hki.symm, P.orthogonal hkj.symm]

/-- Each point acts by a scalar on a joint space, including the zero scalar outside the pair. -/
private theorem point_mul_joint {i j : Fin n} (k : Fin n) {x : A} (hx : x ∈ jointSpace P i j) :
    P.point k * x =
      (if i = j then (if k = i then 1 else 0)
       else if k = i ∨ k = j then 1 / 2 else 0 : ℝ) • x := by
  rcases eq_or_ne i j with rfl | hij
  · by_cases hk : k = i
    · subst k
      simpa only [ite_true] using mem_peirceSpace_iff.mp (by simpa [jointSpace] using hx :
        x ∈ peirceSpace (P.point i) 1)
    · simp [hk, point_mul_of_outside P hk hk hx]
  · rw [ite_eq_right hij]
    by_cases hk : k = i ∨ k = j
    · rw [ite_eq_left hk]
      rw [jointSpace, ite_eq_right hij] at hx
      rcases hk with rfl | rfl
      · exact mem_peirceSpace_iff.mp hx.1
      · exact mem_peirceSpace_iff.mp hx.2
    · simp [hk, point_mul_of_outside P (fun h => hk (Or.inl h)) (fun h => hk (Or.inr h)) hx]

/-- A projection extracts its own component from the joint spaces, HOS 2.6.5. -/
theorem jointProj_component (k l : PeirceIndex n) (x : jointSpace P l.1.1 l.1.2) :
    jointProj P k.1.1 k.1.2 x = if k = l then (x : A) else 0 := by
  obtain ⟨⟨i, j⟩, hij⟩ := k
  obtain ⟨⟨u, v⟩, huv⟩ := l
  change jointProj P i j x.val = if _ then x.val else 0
  simp only [Subtype.mk.injEq, Prod.mk.injEq]
  change i ≤ j at hij
  change u ≤ v at huv
  have hx : x.val ∈ jointSpace P u v := x.property
  by_cases h : i = j
  · subst j
    rw [jointProj_diag, point_mul_joint P i hx, mul_smul_comm,
      point_mul_joint P i hx]
    split_ifs <;> first | (exfalso; grind only [le_antisymm]) | module
  · rw [jointProj_edge P h, point_mul_joint P j hx, mul_smul_comm,
      point_mul_joint P i hx]
    split_ifs <;> first | (exfalso; grind only [le_antisymm]) | module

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
  have ek := point_mul_of_outside P hik hil hy
  rcases eq_or_ne i j with rfl | hij
  · rw [mul_comm]
    apply mul_eq_zero_of_mem_peirceSpace (P.idem i)
    · exact mem_peirceSpace_iff.mpr (by simpa using ek)
    · simpa only [jointSpace, ite_true] using hx
  · rw [mul_comm]
    apply mul_eq_zero_of_mem_peirceSpace
      (idem_add_of_orthogonal (P.idem i) (P.idem j) (P.orthogonal hij))
    · exact mem_peirceSpace_iff.mpr (by simp [add_mul, ek, point_mul_of_outside P hjk hjl hy])
    · exact jointSpace_le_sum_one P hij hx

/-- The order of the endpoints does not change the joint space. -/
private theorem jointSpace_comm (i j : Fin n) : jointSpace P i j = jointSpace P j i := by
  rcases eq_or_ne i j with rfl | h
  · rfl
  · simp [jointSpace, h, h.symm, inf_comm]

/-- At the first outside endpoint of an incident product, one factor is extreme and the
other is in the half-space. -/
private theorem incident_mem_half {i j k : Fin n} (hik : i ≠ k) {x y : A}
    (hx : x ∈ jointSpace P i j) (hy : y ∈ jointSpace P j k) :
    x * y ∈ peirceSpace (P.point i) (1 / 2) := by
  rcases eq_or_ne i j with rfl | hij
  · rw [jointSpace, ite_eq_left rfl] at hx
    rw [jointSpace, ite_eq_right hik] at hy
    exact mul_mem_peirceHalf (P.idem i) (Submodule.mem_sup_right hx) hy.1
  · have hz := point_mul_of_outside P hij hik hy
    rw [jointSpace, ite_eq_right hij] at hx
    rw [mul_comm]
    exact mul_mem_peirceHalf (P.idem i)
      (Submodule.mem_sup_left (mem_peirceSpace_iff.mpr (by simpa using hz))) hx.1

/-- Incident pairs multiply into the pair of outside indices, HOS 2.6.5. -/
theorem joint_mul_incident {i j k : Fin n} (hik : i ≠ k) {x y : A}
    (hx : x ∈ jointSpace P i j) (hy : y ∈ jointSpace P j k) : x * y ∈ jointSpace P i k := by
  rw [jointSpace, ite_eq_right hik]
  refine ⟨incident_mem_half P hik hx hy, ?_⟩
  rw [mul_comm]
  exact incident_mem_half P hik.symm ((jointSpace_comm P j k) ▸ hy) ((jointSpace_comm P i j) ▸ hx)

/-- An edge times itself has only its two diagonal components, HOS 2.6.5. -/
theorem joint_mul_same {i j : Fin n} {x y : A} (hx : x ∈ jointSpace P i j)
    (hy : y ∈ jointSpace P i j) : x * y ∈ jointSpace P i i ⊔ jointSpace P j j := by
  rcases eq_or_ne i j with rfl | hij
  · simp only [jointSpace, ite_true, sup_idem] at *
    exact mul_mem_peirceSpace (P.idem i) (Or.inr rfl) hx hy
  · have hs := mul_mem_peirceSpace
      (idem_add_of_orthogonal (P.idem i) (P.idem j) (P.orthogonal hij)) (Or.inr rfl)
      (jointSpace_le_sum_one P hij hx) (jointSpace_le_sum_one P hij hy)
    rw [jointSpace, ite_eq_right hij] at hx hy
    obtain ⟨b, hb, c, hc, he⟩ := Submodule.mem_sup.mp
      (mul_mem_sup_peirceSpace (P.idem i) hx.1 hy.1)
    have hqc := mul_eq_zero_of_orthogonal_one (P.idem i) (P.orthogonal hij) hc
    have h := mem_peirceSpace_iff.mp hs
    rw [← he, one_smul, add_mul, mul_add, mul_add, hqc, mem_peirceSpace_iff.mp hc,
      mem_peirceSpace_iff.mp hb, zero_smul, one_smul, zero_add, add_zero, add_comm c] at h
    simp only [jointSpace, ite_true]
    exact Submodule.mem_sup.mpr ⟨c, hc, b, mem_peirceSpace_iff.mpr
      (by simpa using add_right_cancel h), (add_comm c b).trans he⟩

end AlmostIdempotent.RealJordanAlgebra
