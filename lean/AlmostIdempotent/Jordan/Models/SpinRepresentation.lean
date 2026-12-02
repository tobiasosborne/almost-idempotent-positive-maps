/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.MatrixRepresentation
public import AlmostIdempotent.Jordan.Models.SpinFactor

/-!
# A finite Hermitian representation of each spin factor

## Implementation notes

At each step the old generators occupy diagonal blocks with opposite signs. The new
generator exchanges the two blocks. Their symmetrized products give the Euclidean Gram matrix.
-/

@[expose] public section

noncomputable section

open Matrix

namespace AlmostIdempotent.MatrixRepresentation

/-- A complex Hermitian Clifford system with zero diagonal. -/
structure Generators (m : ℕ) where
  /-- Row and column indices of the generator matrices. -/
  Index : Type
  /-- The matrices have finite size. -/
  [finiteIndex : Fintype Index]
  /-- Index equality is decidable, for identity matrices. -/
  [decIndex : DecidableEq Index]
  /-- A chosen index, used to read off diagonal coordinates. -/
  origin : Index
  /-- The generator matrices. -/
  gen : Fin m → Matrix Index Index ℂ
  /-- Every generator is Hermitian. -/
  herm : ∀ i, (gen i).IsHermitian
  /-- Every generator has zero diagonal. -/
  diag : ∀ i a, gen i a a = 0
  /-- Every generator squares to the identity. -/
  square : ∀ i, gen i * gen i = 1
  /-- Distinct generators anticommute. -/
  anti : ∀ i j, i ≠ j → gen i * gen j = -(gen j * gen i)

attribute [instance] Generators.finiteIndex Generators.decIndex

/-- The recursive block construction of a Clifford system with `m` generators. -/
def generators : (m : ℕ) → Generators m
  | 0 => { Index := Unit, origin := (), gen := Fin.elim0, herm := fun i => i.elim0,
           diag := fun i => i.elim0, square := fun i => i.elim0, anti := fun i => i.elim0 }
  | m + 1 => by
    let p := generators m
    let g : Fin (m + 1) → Matrix (p.Index ⊕ p.Index) (p.Index ⊕ p.Index) ℂ :=
      Fin.cons (fromBlocks 0 1 1 0) fun i => fromBlocks (p.gen i) 0 0 (-(p.gen i))
    refine { Index := p.Index ⊕ p.Index, origin := Sum.inl p.origin, gen := g,
             herm := ?_, diag := ?_, square := ?_, anti := ?_ }
    · intro i
      cases i using Fin.cases <;> simp [g, IsHermitian, fromBlocks_conjTranspose, (p.herm _).eq]
    · intro i a
      cases i using Fin.cases <;> cases a <;> simp [g, fromBlocks, p.diag]
    · intro i
      cases i using Fin.cases <;> simp [g, fromBlocks_multiply, p.square]
    · intro i j h
      cases i using Fin.cases <;> cases j using Fin.cases <;>
        simp_all [g, fromBlocks_multiply, fromBlocks_neg, p.anti]

/-- The complex matrices on which a Clifford system acts. -/
abbrev Mat {m : ℕ} (p : Generators m) := Matrix p.Index p.Index ℂ

/-- The Clifford image of a Euclidean vector. -/
def Generators.vector {m : ℕ} (p : Generators m) :
    EuclideanSpace ℝ (Fin m) →ₗ[ℝ] Mat p where
  toFun v := ∑ i, v i • p.gen i
  map_add' v w := by simp [add_smul, Finset.sum_add_distrib]
  map_smul' t v := by simp [Finset.smul_sum, smul_smul]

/-- Symmetrized matrix product as a real bilinear map. -/
def symmBilin {m : ℕ} (p : Generators m) : Mat p →ₗ[ℝ] Mat p →ₗ[ℝ] Mat p :=
  (2⁻¹ : ℝ) • (LinearMap.mul ℝ (Mat p) + (LinearMap.mul ℝ (Mat p)).flip)

private theorem symmBilin_gen {m : ℕ} (p : Generators m) (i j : Fin m) :
    symmBilin p (p.gen i) (p.gen j) = if i = j then 1 else 0 := by
  change (2⁻¹ : ℝ) • (p.gen i * p.gen j + p.gen j * p.gen i) = _
  split_ifs with h
  · subst j
    rw [p.square, ← two_smul ℝ, smul_smul, inv_mul_cancel₀ (by norm_num), one_smul]
  · simp [p.anti i j h]

/-- Symmetrized products of Clifford vectors give the Euclidean inner product. -/
theorem symmBilin_vector {m : ℕ} (p : Generators m) (v w : EuclideanSpace ℝ (Fin m)) :
    symmBilin p (p.vector v) (p.vector w) = inner ℝ v w • 1 := by
  simp only [Generators.vector, LinearMap.coe_mk, AddHom.coe_mk, map_sum, LinearMap.sum_apply,
    map_smul, LinearMap.smul_apply, Finset.smul_sum, symmBilin_gen]
  simp [PiLp.inner_apply, smul_ite, Finset.sum_smul, smul_smul, mul_comm]

/-- The identity is a unit for the symmetrized product. -/
theorem symmBilin_one {m : ℕ} (p : Generators m) (x : Mat p) :
    symmBilin p 1 x = x ∧ symmBilin p x 1 = x := by
  change (2⁻¹ : ℝ) • (1 * x + x * 1) = x ∧ (2⁻¹ : ℝ) • (x * 1 + 1 * x) = x
  simp [← two_smul ℝ, smul_smul]

/-- Every real spin factor has a faithful unital finite complex matrix representation. -/
def spinFactor (m : ℕ) : MatrixRepresentation (SpinFactor m) := by
  let p := generators m
  let f : SpinFactor m →ₗ[ℝ] Mat p := {
    toFun := fun x => x.scalar • 1 + p.vector x.vec
    map_add' := fun x y => by simp [add_smul, add_add_add_comm]
    map_smul' := fun t x => by simp [smul_smul, smul_add] }
  have entry (v : EuclideanSpace ℝ (Fin m)) :
      p.vector v p.origin p.origin = 0 := by
    simp [Generators.vector, Matrix.sum_apply, p.diag]
  refine { Index := p.Index, toLinearMap := f, injective := ?_, hermitian := ?_,
           map_one := by simp [f], map_mul := ?_ }
  · apply (injective_iff_map_eq_zero f).2
    intro x h
    have ha := congrArg (fun M : Mat p => M p.origin p.origin) h
    have hscalar : x.scalar = 0 := by simpa [f, entry] using ha
    have hv : p.vector x.vec = 0 := by simpa [f, hscalar] using h
    have hi := symmBilin_vector p x.vec x.vec
    simp only [hv, map_zero] at hi
    have hinner := congrArg (fun M : Mat p => M p.origin p.origin) hi.symm
    apply SpinFactor.ext hscalar
    exact inner_self_eq_zero (𝕜 := ℝ).mp (by simpa using hinner)
  · intro x
    change IsSelfAdjoint (x.scalar • (1 : Mat p) + ∑ i, x.vec i • p.gen i)
    simp only [IsSelfAdjoint, star_add, star_sum, star_smul, star_trivial, star_one]
    simp only [show ∀ i, star (p.gen i) = p.gen i from fun i => (p.herm i).eq]
  · intro x y
    change _ = symmBilin p (x.scalar • 1 + p.vector x.vec) (y.scalar • 1 + p.vector y.vec)
    simp only [f, LinearMap.coe_mk, AddHom.coe_mk, SpinFactor.mul_scalar, SpinFactor.mul_vec,
      map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply, (symmBilin_one p _).1,
      (symmBilin_one p _).2, symmBilin_vector, add_smul, smul_smul, smul_add]
    rw [mul_comm y.scalar x.scalar]
    abel

end AlmostIdempotent.MatrixRepresentation
