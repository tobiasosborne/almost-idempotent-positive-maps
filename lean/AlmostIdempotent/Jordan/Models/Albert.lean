/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.LinearAlgebra.Matrix.Notation
public import Mathlib.LinearAlgebra.Dimension.Constructions
public import AlmostIdempotent.Jordan.Models.Classical
public import AlmostIdempotent.Jordan.Models.Albert.ConceptualCubic

/-!
# The exceptional Jordan algebra

## Implementation notes

All operations are the fixed three-by-three Hermitian matrix operations.
-/

@[expose] public section

namespace AlmostIdempotent.Albert

/-- The Albert algebra is formally real. -/
instance formallyReal : IsFormallyReal Albert := by
  let re : Octonion →+ ℝ := {
    toFun := fun x ↦ x.fst.re
    map_zero' := rfl
    map_add' := fun _ _ ↦ rfl }
  have hn (a : Octonion) : re (a * star a) = a.normSq := by
    rw [Octonion.self_mul_star]
    change (a.normSq • (1 : Quaternion ℝ)).re = _
    simp
  exact HermMat.formallyReal_of_re re (fun a ↦ hn a ▸ a.normSq_nonneg)
    (fun a ↦ by rw [hn, Octonion.normSq_eq_zero]; exact id)

/-- The diagonal matrix unit at vertex `i`. -/
noncomputable def diagonal (i : Fin 3) : Albert :=
  ⟨Matrix.single i i 1, by simp [Matrix.IsHermitian]⟩

/-- An octonion in the oriented edge from row `i` to row `i + 1` (cyclically). -/
noncomputable def edge (i : Fin 3) (a : Octonion) : Albert :=
  ⟨Matrix.single i (i + 1) a + Matrix.single (i + 1) i (star a), by
    simp [Matrix.IsHermitian, add_comm]⟩

private theorem single_mul (i j k l : Fin 3) (a b : Octonion) :
    Matrix.single i j a * Matrix.single k l b =
      if j = k then Matrix.single i l (a * b) else 0 := by
  by_cases h : j = k
  · subst k
    simp
  · simp [Matrix.single_mul_single_of_ne, h]

/-- Diagonal matrix units are orthogonal idempotents. -/
theorem diagonal_mul_diagonal (i j : Fin 3) :
    diagonal i * diagonal j = if i = j then diagonal i else 0 := by
  split_ifs with h
  · subst j
    apply HermMat.ext
    rw [HermMat.square_val]
    simp [diagonal]
  · apply HermMat.ext
    simp [diagonal, h, Ne.symm h]

/-- Edges meeting at one vertex multiply along the opposite oriented edge. -/
theorem edge_mul_next (i : Fin 3) (a b : Octonion) :
    edge i a * edge (i + 1) b = (2⁻¹ : ℝ) • edge (i + 2) (star (a * b)) := by
  apply HermMat.ext
  fin_cases i <;>
    norm_num [edge, Matrix.mul_add, Matrix.add_mul, single_mul, add_comm, Fin.reduceAdd]

/-- A diagonal unit acts by one half on each incident edge and annihilates the other edge. -/
theorem diagonal_mul_edge (i j : Fin 3) (a : Octonion) :
    diagonal i * edge j a = if i = j ∨ i = j + 1 then (2⁻¹ : ℝ) • edge j a else 0 := by
  fin_cases i <;> fin_cases j <;> apply HermMat.ext <;>
    norm_num [diagonal, edge, Matrix.mul_add, Matrix.add_mul, single_mul, add_comm, Fin.reduceAdd]

/-- Squaring an edge gives its squared length on the two incident diagonal entries. -/
theorem edge_square (i : Fin 3) (a : Octonion) :
    edge i a * edge i a = a.normSq • (diagonal i + diagonal (i + 1)) := by
  apply HermMat.ext
  rw [HermMat.square_val]
  fin_cases i <;> norm_num [edge, diagonal, Matrix.mul_add, Matrix.add_mul, single_mul,
    Fin.reduceAdd, Octonion.star_mul_self, Octonion.self_mul_star, smul_add, add_comm]

/-- Real linear coordinates in the two quaternion halves of an octonion. -/
def quaternionPair : Octonion ≃ₗ[ℝ] Quaternion ℝ × Quaternion ℝ :=
  { Octonion.equivProd with map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }

/-- Basis indices for three diagonal units and three groups of eight oriented edge units. -/
abbrev BasisIndex := Fin 3 ⊕ (Σ _ : Fin 3, Fin 4 ⊕ Fin 4)

/-- The real coordinate basis, using the ordered quaternion units in each Cayley–Dickson half. -/
noncomputable def standardBasis : Module.Basis BasisIndex ℝ Albert :=
  let q := QuaternionAlgebra.basisOneIJK (R := ℝ) (-1) 0 (-1)
  let o := (q.prod q).map quaternionPair.symm
  ((Pi.basisFun ℝ (Fin 3)).prod (Pi.basis fun _ : Fin 3 ↦ o)).map coordinates.symm

private theorem basis_zero (f : Albert → Albert)
    (ha : ∀ a b, f (a + b) = f a + f b) (hs : ∀ (r : ℝ) a, f (r • a) = r • f a)
    (hb : ∀ i, f (standardBasis i) = 0) (x : Albert) : f x = 0 := by
  let L : Albert →ₗ[ℝ] Albert := { toFun := f, map_add' := ha, map_smul' := hs }
  have h : L = 0 := standardBasis.ext hb
  exact LinearMap.congr_fun h x

/-- Full polarization of the Jordan associator in the three repeated slots. -/
noncomputable def polarized (a b c d : Albert) : Albert :=
  (a * d) * (b * c) - a * (d * (b * c)) +
  ((b * d) * (c * a) - b * (d * (c * a))) +
  ((c * d) * (a * b) - c * (d * (a * b)))

/-- It suffices to check the polarized identity on the standard coordinate basis. -/
theorem jordan_of_basis (h : ∀ i j k l, polarized (standardBasis i) (standardBasis j)
    (standardBasis k) (standardBasis l) = 0) (x y : Albert) :
    (x * y) * (x * x) = x * (y * (x * x)) := by
  have vanish (a b c d : Albert) : polarized a b c d = 0 := by
    refine basis_zero (fun z ↦ polarized z b c d) ?_ ?_ ?_ a
    · intro u v
      simp only [polarized, add_mul, mul_add]
      abel
    · intro r u
      simp only [polarized, smul_mul_assoc, mul_smul_comm, smul_add, smul_sub]
    intro i
    refine basis_zero (fun z ↦ polarized (standardBasis i) z c d) ?_ ?_ ?_ b
    · intro u v
      simp only [polarized, add_mul, mul_add]
      abel
    · intro r u
      simp only [polarized, smul_mul_assoc, mul_smul_comm, smul_add, smul_sub]
    intro j
    refine basis_zero (fun z ↦ polarized (standardBasis i) (standardBasis j) z d) ?_ ?_ ?_ c
    · intro u v
      simp only [polarized, add_mul, mul_add]
      abel
    · intro r u
      simp only [polarized, smul_mul_assoc, mul_smul_comm, smul_add, smul_sub]
    intro k
    refine basis_zero (fun z ↦ polarized (standardBasis i) (standardBasis j) (standardBasis k) z)
      ?_ ?_ ?_ d
    · intro u v
      simp only [polarized, add_mul, mul_add]
      abel
    · intro r u
      simp only [polarized, smul_mul_assoc, mul_smul_comm, smul_add, smul_sub]
    intro l
    exact h i j k l
  have he := vanish x x x y
  let z := (x * y) * (x * x) - x * (y * (x * x))
  have hz : (3 : ℝ) • z = 0 := by
    change z + z + z = 0 at he
    linear_combination (norm := module) he
  exact sub_eq_zero.mp (by simpa using congrArg ((3 : ℝ)⁻¹ • ·) hz : z = 0)

/-- The Jordan identity for the exceptional product. -/
theorem jordan_identity (x y : Albert) : (x * y) * (x * x) = x * (y * (x * x)) := by
  exact jordan_of_cubic cubic_identity x y

/-- The diagonal and oriented edge units span the exceptional algebra. -/
instance : FiniteDimensional ℝ (HermMat Octonion 3) := Module.Finite.of_basis standardBasis

/-- Three real diagonal entries and three octonion edges give dimension 27. -/
theorem finrank_eq : Module.finrank ℝ Albert = 27 := by
  rw [Module.finrank_eq_card_basis standardBasis]
  decide

-- heartbeats: specializing the generic Hermitian product compares the eight real coordinate paths.
set_option maxHeartbeats 1600000 in
-- Comparing underlying matrices avoids normalizing the Hermitian closure proofs.
/-- The exceptional coefficient case supplies the real Jordan instance on the fixed product. -/
instance : HermMat.SatisfiesJordanIdentity Octonion 3 where
  jordan x y := by
    apply HermMat.ext
    have h := congrArg HermMat.val (jordan_identity x y)
    simp only [HermMat.mul_val] at h ⊢
    exact h

example (x y : Albert) :
    ((inferInstance : RealJordanAlgebra Albert).mul x y).val =
      (2⁻¹ : ℝ) • (x.val * y.val + y.val * x.val) := rfl

end AlmostIdempotent.Albert
