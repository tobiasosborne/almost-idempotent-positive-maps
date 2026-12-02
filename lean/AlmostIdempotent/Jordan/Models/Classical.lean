/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Special
public import AlmostIdempotent.Jordan.Models.HermMat.Defs
public import Mathlib.Algebra.Ring.IsFormallyReal

/-!
# Classical Hermitian Jordan algebras

## Implementation notes

The underlying matrix inclusion preserves the symmetrized product in every size.
-/

@[expose] public section

universe u

open scoped Quaternion

namespace AlmostIdempotent.HermMat

variable {𝕜 : Type u} {n : ℕ}

/-- The fixed Hermitian product over an associative real star algebra is Jordan. -/
theorem classical_jordan [Ring 𝕜] [StarRing 𝕜] [Algebra ℝ 𝕜] [StarModule ℝ 𝕜]
    (x y : HermMat 𝕜 n) : (x * y) * (x * x) = x * (y * (x * x)) := by
  apply HermMat.ext
  exact symmProduct_jordan x.val y.val

section MatrixLaws

variable [NonAssocRing 𝕜] [StarRing 𝕜] [Module ℝ 𝕜] [StarModule ℝ 𝕜]

omit [StarRing 𝕜] [StarModule ℝ 𝕜] in
private theorem half_double (M : Matrix (Fin n) (Fin n) 𝕜) :
    (2⁻¹ : ℝ) • (M + M) = M := by
  rw [← two_smul ℝ, inv_smul_smul₀ (by norm_num : (2 : ℝ) ≠ 0)]

/-- Squaring agrees with ordinary matrix multiplication, including for nonassociative entries. -/
theorem square_val (x : HermMat 𝕜 n) : (x * x).val = x.val * x.val := half_double _

/-- The fixed Hermitian unit is a two-sided identity. -/
noncomputable instance : MulOneClass (HermMat 𝕜 n) where
  one_mul x := by
    apply HermMat.ext
    simp only [mul_val, one_val, Matrix.one_mul, Matrix.mul_one, half_double]
  mul_one x := by
    apply HermMat.ext
    simp only [mul_val, one_val, Matrix.one_mul, Matrix.mul_one, half_double]

/-- The fixed Hermitian product is commutative and distributive. -/
noncomputable instance : NonUnitalNonAssocCommRing (HermMat 𝕜 n) where
  mul := (· * ·)
  mul_comm x y := by apply HermMat.ext; simp [add_comm]
  left_distrib x y z := by
    apply HermMat.ext
    simp [Matrix.mul_add, Matrix.add_mul, smul_add, add_add_add_comm]
  right_distrib x y z := by
    apply HermMat.ext
    simp [Matrix.mul_add, Matrix.add_mul, smul_add, add_add_add_comm]
  zero_mul x := by apply HermMat.ext; simp
  mul_zero x := by apply HermMat.ext; simp

variable [IsScalarTower ℝ 𝕜 𝕜] [SMulCommClass ℝ 𝕜 𝕜]

/-- Real scalars can be moved outside the first factor of the Hermitian product. -/
instance : IsScalarTower ℝ (HermMat 𝕜 n) (HermMat 𝕜 n) where
  smul_assoc t x y := by
    change (t • x) * y = t • (x * y)
    apply HermMat.ext
    simp [Matrix.smul_mul, Matrix.mul_smul, smul_add, smul_comm t (2⁻¹ : ℝ)]

/-- Real scalars can be moved outside the second factor of the Hermitian product. -/
instance : SMulCommClass ℝ (HermMat 𝕜 n) (HermMat 𝕜 n) where
  smul_comm t x y := by
    change t • (x * y) = x * (t • y)
    apply HermMat.ext
    simp [Matrix.smul_mul, Matrix.mul_smul, smul_add, smul_comm t (2⁻¹ : ℝ)]

/-- The remaining identity for a fixed commutative bilinear Hermitian product. -/
class SatisfiesJordanIdentity (𝕜 : Type u) [NonAssocRing 𝕜] [StarRing 𝕜] [Module ℝ 𝕜]
    [StarModule ℝ 𝕜] (n : ℕ) : Prop where
  /-- The commutative Jordan identity on the fixed matrix operations. -/
  jordan (x y : HermMat 𝕜 n) : (x * y) * (x * x) = x * (y * (x * x))

/-- Equip the fixed matrix product with its algebraic laws given the Jordan identity. -/
noncomputable instance [h : SatisfiesJordanIdentity 𝕜 n] : RealJordanAlgebra (HermMat 𝕜 n) where
  lmul_comm_rmul_rmul := h.jordan

omit [IsScalarTower ℝ 𝕜 𝕜] [SMulCommClass ℝ 𝕜 𝕜] in
/-- Positive definiteness of the coefficient norm makes real trace strictly positive on
nonzero Hermitian squares. -/
theorem formallyReal_of_re (re : 𝕜 →+ ℝ)
    (hn : ∀ a : 𝕜, 0 ≤ re (a * star a)) (hz : ∀ a : 𝕜, re (a * star a) = 0 → a = 0) :
    IsFormallyReal (HermMat 𝕜 n) := by
  let tr (x : HermMat 𝕜 n) := ∑ i, re (x.val i i)
  have tr_sq (x : HermMat 𝕜 n) : tr (x * x) = ∑ i, ∑ j, re (x.val i j * star (x.val i j)) := by
    simp only [tr, square_val, Matrix.mul_apply, map_sum, x.isHermitian.apply]
  have pos (x : HermMat 𝕜 n) (hx : x ≠ 0) : 0 < tr (x * x) := by
    rw [tr_sq]
    have nonneg (i : Fin n) := Finset.sum_nonneg
      (s := Finset.univ) (fun j _ ↦ hn (x.val i j))
    apply lt_of_le_of_ne (Finset.sum_nonneg fun i _ ↦ nonneg i)
    intro he
    apply hx
    apply HermMat.ext
    ext i j
    have rows := (Finset.sum_eq_zero_iff_of_nonneg fun i _ ↦ nonneg i).mp he.symm i (by simp)
    exact hz _ ((Finset.sum_eq_zero_iff_of_nonneg fun j _ ↦ hn (x.val i j)).mp rows j (by simp))
  have positive {x : HermMat 𝕜 n} (hx : IsSumNonzeroSq x) : 0 < tr x := by
    induction hx with
    | sq h => exact pos _ h
    | @sq_add a s ha _ ih =>
      have hadd : tr (a * a + s) = tr (a * a) + tr s := by simp [tr, Finset.sum_add_distrib]
      rw [hadd]
      exact add_pos (pos _ ha) ih
  exact ⟨fun h ↦ (lt_irrefl (0 : ℝ)) (by simpa [tr] using positive h)⟩

end MatrixLaws

/-- The associative coefficient models satisfy the Hermitian Jordan identity. -/
instance [Ring 𝕜] [StarRing 𝕜] [Algebra ℝ 𝕜] [StarModule ℝ 𝕜] :
    SatisfiesJordanIdentity 𝕜 n := ⟨classical_jordan⟩

/-- The matrix inclusion realizes every associative Hermitian model as special. -/
theorem isSpecial [Ring 𝕜] [StarRing 𝕜] [Algebra ℝ 𝕜] [StarModule ℝ 𝕜] :
    IsSpecial.{u, u} (HermMat 𝕜 n) := by
  let f : HermMat 𝕜 n →ₗ[ℝ] Matrix (Fin n) (Fin n) 𝕜 :=
    { valAddHom 𝕜 n with map_smul' := fun _ _ ↦ rfl }
  exact ⟨_, inferInstance, inferInstance, f, val_injective, fun _ _ ↦ rfl⟩

/-- Real symmetric matrices are formally real. -/
instance realFormallyReal (n : ℕ) : IsFormallyReal (HermMat ℝ n) := by
  apply formallyReal_of_re (AddMonoidHom.id ℝ)
  · intro a; simpa using mul_self_nonneg a
  · intro a; simp

/-- Complex Hermitian matrices are formally real. -/
instance complexFormallyReal (n : ℕ) : IsFormallyReal (HermMat ℂ n) := by
  apply formallyReal_of_re Complex.reAddGroupHom
  · intro a; simpa [Complex.mul_conj] using Complex.normSq_nonneg a
  · intro a; simp [Complex.mul_conj]

/-- Quaternionic Hermitian matrices are formally real. -/
instance quaternionFormallyReal (n : ℕ) : IsFormallyReal (HermMat ℍ[ℝ] n) := by
  apply formallyReal_of_re (QuaternionAlgebra.reₗ (-1) 0 (-1)).toAddMonoidHom
  · intro a; change 0 ≤ (a * star a).re
    simp [Quaternion.self_mul_star]
  · intro a; change (a * star a).re = 0 → a = 0
    simp [Quaternion.self_mul_star]

end AlmostIdempotent.HermMat
