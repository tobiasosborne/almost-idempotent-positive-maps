/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Albert.DiagonalNorm
public import AlmostIdempotent.Resets.Averaging

/-!
# Restriction of invariant Albert cochains to the diagonal

## Implementation notes

Simultaneous row and column signs force the restriction to be diagonal.
Simultaneous row and column permutations realize the full permutation group.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- Apply the same permutation to the rows and columns. -/
private def permute (π : Equiv.Perm (Fin 3)) : Albert ≃ₗ[ℝ] Albert where
  toFun x := ⟨x.val.submatrix π π, x.isHermitian.submatrix π⟩
  invFun x := ⟨x.val.submatrix π.symm π.symm, x.isHermitian.submatrix π.symm⟩
  left_inv x := by apply HermMat.ext; apply Matrix.ext; intro i j; simp [Matrix.submatrix_apply]
  right_inv x := by apply HermMat.ext; apply Matrix.ext; intro i j; simp [Matrix.submatrix_apply]
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

/-- Permutations preserve the Jordan product. -/
private theorem permute_mul (π : Equiv.Perm (Fin 3)) (x y : Albert) :
    permute π (x * y) = permute π x * permute π y := by
  apply HermMat.ext
  have val (a : Albert) : (permute π a).val = a.val.submatrix π π := rfl
  change (x * y).val.submatrix π π = _
  simp only [HermMat.mul_val, val, Matrix.submatrix_smul, Matrix.submatrix_add,
    Matrix.submatrix_mul_equiv]
  rfl

/-- Permuting a diagonal matrix permutes its coordinates. -/
private theorem permute_diag (π : Equiv.Perm (Fin 3)) (v : Diag 3) :
    permute π (albertDiag v) = albertDiag (v ∘ π) := by
  apply HermMat.ext
  apply Matrix.ext
  intro i j
  change Matrix.diagonal (fun l ↦ v l • (1 : Octonion)) (π i) (π j) =
    Matrix.diagonal (fun l ↦ v (π l) • (1 : Octonion)) i j
  by_cases h : i = j <;> simp [Matrix.diagonal, h]

/-- Entry multiplier for conjugation by a diagonal matrix with just one minus sign. -/
private def signAt (k i : Fin 3) : ℝ := if i = k then -1 else 1

/-- Row and column signs acting on a Hermitian matrix. -/
private noncomputable def changeSign (k : Fin 3) (x : Albert) : Albert :=
  ⟨Matrix.of fun i j ↦ (signAt k i * signAt k j) • x.val i j, Matrix.IsHermitian.ext fun i j ↦ by
    simp [mul_comm, x.isHermitian.apply]⟩

/-- Conjugation by the signs is a linear involution. -/
private noncomputable def signs (k : Fin 3) : Albert ≃ₗ[ℝ] Albert where
  toFun := changeSign k
  invFun := changeSign k
  left_inv x := by
    apply HermMat.ext
    apply Matrix.ext
    intro i j
    simp [changeSign, signAt]; split_ifs <;> simp
  right_inv x := by
    apply HermMat.ext
    apply Matrix.ext
    intro i j
    simp [changeSign, signAt]; split_ifs <;> simp
  map_add' x y := by apply HermMat.ext; apply Matrix.ext; intro i j; simp [changeSign, smul_add]
  map_smul' t x := by apply HermMat.ext; apply Matrix.ext; intro i j; simp [changeSign, smul_comm t]

/-- The middle index occurs twice in every term of a matrix product, cancelling its sign. -/
private theorem signs_mul (k : Fin 3) (x y : Albert) :
    signs k (x * y) = signs k x * signs k y := by
  have term (a b : Albert) (i j l : Fin 3) :
      ((signAt k i * signAt k l) • a.val i l) * ((signAt k l * signAt k j) • b.val l j) =
      (signAt k i * signAt k j) • (a.val i l * b.val l j) := by
    simp only [smul_mul_assoc, mul_smul_comm, smul_smul]
    congr 1
    unfold signAt
    split_ifs <;> ring
  apply HermMat.ext
  apply Matrix.ext
  intro i j
  change (signAt k i * signAt k j) • (x * y).val i j = _
  simp only [HermMat.mul_val, Matrix.smul_apply, Matrix.add_apply, Matrix.mul_apply]
  rw [smul_comm, smul_add, Finset.smul_sum, Finset.smul_sum]
  have val (a : Albert) (l m : Fin 3) : (signs k a).val l m =
      (signAt k l * signAt k m) • a.val l m := rfl
  simp only [val, term]

/-- Every diagonal matrix is fixed by the sign changes. -/
private theorem signs_diag (k : Fin 3) (v : Diag 3) : signs k (albertDiag v) = albertDiag v := by
  apply HermMat.ext
  apply Matrix.ext
  intro i j
  change (signAt k i * signAt k j) • Matrix.diagonal (fun l ↦ v l • (1 : Octonion)) i j =
    Matrix.diagonal (fun l ↦ v l • (1 : Octonion)) i j
  by_cases h : i = j
  · subst j
    simp [signAt]; split_ifs <;> simp
  · simp [Matrix.diagonal, h]

/-- Restricting an equivariant cochain gives a permutation-equivariant diagonal cochain,
and its values agree with the original cochain under the diagonal embedding. -/
theorem albertRestrict (C : Product Albert)
    (hc : ∀ (g : Albert ≃ₗ[ℝ] Albert), (∀ x y, g (x * y) = g x * g y) →
      ∀ x y, C (g x) (g y) = g (C x y)) :
    ∃ B : Product (Diag 3), (∀ x y, albertDiag (B x y) = C (albertDiag x) (albertDiag y)) ∧
      ∀ (π : Equiv.Perm (Fin 3)) x y, B (x ∘ π) (y ∘ π) = B x y ∘ π := by
  let B := ((C.compl₁₂ albertDiag albertDiag).compr₂ albertEntries)
  have he (x y : Diag 3) : albertDiag (B x y) = C (albertDiag x) (albertDiag y) := by
    apply albertDiag_entries
    intro i j hij
    let z := C (albertDiag x) (albertDiag y)
    have h := hc (signs i) (signs_mul i) (albertDiag x) (albertDiag y)
    rw [signs_diag, signs_diag] at h
    have hh := congrArg (fun w : Albert ↦ w.val i j) h
    change z.val i j = (signAt i i * signAt i j) • z.val i j at hh
    have hneg : z.val i j = -z.val i j := by simpa [signAt, hij.symm] using hh
    have hzero : (2 : ℝ) • z.val i j = 0 := by
      rw [two_smul]; conv_lhs => rhs; rw [hneg]
      exact add_neg_cancel _
    exact (smul_eq_zero.mp hzero).resolve_left (by norm_num)
  refine ⟨B, he, fun π x y ↦ ?_⟩
  apply (show Function.LeftInverse albertEntries albertDiag from albertEntries_diag).injective
  rw [he, ← permute_diag, ← permute_diag, hc _ (permute_mul π), ← he, permute_diag]

end AlmostIdempotent.N2
