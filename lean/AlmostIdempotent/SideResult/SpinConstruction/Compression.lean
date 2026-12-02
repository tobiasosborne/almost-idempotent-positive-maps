/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.Geometry.PauliMatrices
public import AlmostIdempotent.SideResult.Corner
public import AlmostIdempotent.ForMathlib.Analysis.Matrix.PrincipalCompression

/-!
# Deleting one coordinate of a Pauli pencil

## Implementation notes

The trace of the compressed anticommutator loses two diagonal contributions, one
from the removed row and one from the removed column. Their intersection vanishes.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

open Matrix

/-- A real Pauli pencil, written in the basis used to delete a coordinate. -/
private noncomputable def pencil {m n : ℕ} (p : PauliMatrices (Fin m) (Fin n))
    (v : EuclideanSpace ℝ (Fin m)) := ∑ i, (v i : ℂ) • p.gen i

/-- The anticommutator of two pencils is twice their Euclidean inner product. -/
private theorem pencil_anti {m n : ℕ} (p : PauliMatrices (Fin m) (Fin n))
    (v w : EuclideanSpace ℝ (Fin m)) :
    pencil p v * pencil p w + pencil p w * pencil p v =
      (2 * (inner ℝ v w : ℂ)) • 1 := by
  have hij (i j : Fin m) : p.gen i * p.gen j + p.gen j * p.gen i =
      if i = j then (2 : ℂ) • 1 else 0 := by
    split_ifs with h
    · subst j
      simp [p.square, two_smul]
    · simp [p.anti i j h]
  have prod (x y : EuclideanSpace ℝ (Fin m)) :
      pencil p x * pencil p y =
        ∑ i, ∑ j, ((x i : ℂ) * (y j : ℂ)) • (p.gen i * p.gen j) := by
    unfold pencil
    rw [Finset.sum_mul]
    apply Finset.sum_congr rfl
    intro i _
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro j _
    rw [smul_mul_assoc, mul_smul_comm, smul_smul]
  rw [prod, prod, Finset.sum_comm (f := fun j i ↦ ((w j : ℂ) * (v i : ℂ)) • (p.gen j * p.gen i)),
    ← Finset.sum_add_distrib]
  calc
    _ = ∑ i, ∑ j, ((v i : ℂ) * (w j : ℂ)) •
        (if i = j then (2 : ℂ) • (1 : Matrix (Fin n) (Fin n) ℂ) else 0) := by
      apply Finset.sum_congr rfl
      intro i _
      rw [← Finset.sum_add_distrib]
      apply Finset.sum_congr rfl
      intro j _
      rw [mul_comm (w j : ℂ) (v i : ℂ), ← smul_add, hij]
    _ = _ := by
      simp only [smul_ite, smul_zero, Finset.sum_ite_eq, Finset.mem_univ, ite_true, smul_smul]
      rw [← Finset.sum_smul]
      congr 1
      simp [PiLp.inner_apply, RCLike.inner_apply, Finset.mul_sum, mul_comm]

/-- A principal Pauli pencil has the compressed spin Gram coefficient. -/
theorem PauliMatrices.compressedFamily {m n : ℕ} (p : PauliMatrices (Fin m) (Fin (n + 1)))
    (hn : 0 < n) :
    ∃ B : EuclideanSpace ℝ (Fin m) →ₗ[ℝ] Herm n,
      (∀ v, ‖B v‖ ≤ ‖v‖) ∧
      (∀ v, (LinearMap.trace ℂ _ (B v).val.toLinearMap).re / n = 0) ∧
      ∀ v w, (LinearMap.trace ℂ _ (jordanMul (B v) (B w)).val.toLinearMap).re / n =
        (1 - 1 / (n : ℝ)) * inner ℝ v w := by
  let A := pencil p
  have herm (v) : (A v).IsHermitian := by
    change (∑ i, (v i : ℂ) • p.gen i).conjTranspose = _
    simp [Matrix.conjTranspose_sum, Matrix.conjTranspose_smul, (p.herm _).eq, A, pencil]
  have diag (v) (a) : A v a a = 0 := by simp [A, pencil, Matrix.sum_apply, p.diag]
  let W (v) := (A v).submatrix Fin.succ Fin.succ
  let T := Matrix.toEuclideanCLM (𝕜 := ℂ) (n := Fin n)
  let B : EuclideanSpace ℝ (Fin m) →ₗ[ℝ] Herm n := {
    toFun v := ⟨T (W v), (show IsSelfAdjoint (W v) from (herm v).submatrix _).map _⟩
    map_add' v w := by
      apply Subtype.ext
      change T _ = T _ + T _
      rw [← map_add]
      apply congrArg T
      ext i j
      simp [W, A, pencil, Matrix.sum_apply, add_mul, Finset.sum_add_distrib]
    map_smul' c v := by
      apply Subtype.ext
      change T _ = c • T _
      rw [← Complex.coe_smul, ← map_smul]
      apply congrArg T
      ext i j
      simp [W, A, pencil, Matrix.sum_apply, Complex.real_smul, Finset.mul_sum, mul_assoc] }
  have trM (M : Matrix (Fin n) (Fin n) ℂ) : LinearMap.trace ℂ _ (T M).toLinearMap = M.trace :=
    M.trace_toLin_eq (EuclideanSpace.basisFun _ ℂ).toBasis
  refine ⟨B, ?_, ?_, ?_⟩
  · intro v
    apply (norm_toEuclideanCLM_submatrix_succ_le (A v)).trans
    let S := Matrix.toEuclideanCLM (𝕜 := ℂ) (n := Fin (n + 1))
    have h := pencil_anti p v v
    rw [real_inner_self_eq_norm_sq, ← two_smul ℂ, mul_smul] at h
    have hs := (smul_right_injective _ (by norm_num : (2 : ℂ) ≠ 0)) h
    have ha := (show IsSelfAdjoint (A v) from herm v).map S |>.norm_mul_self
    rw [← map_mul, hs, map_smul, map_one, norm_smul] at ha
    have h1 : ‖(1 : Mat (n + 1))‖ = 1 := norm_one
    simp [h1] at ha
    nlinarith [norm_nonneg (S (A v)), norm_nonneg v]
  · intro v
    change (LinearMap.trace ℂ _ (T (W v)).toLinearMap).re / n = 0
    simp [trM, Matrix.trace, Matrix.diag, W, diag]
  · intro v w
    have hh := trace_anticommutator_submatrix_succ (A v) (A w) (diag v 0) (pencil_anti p v w)
    change (LinearMap.trace ℂ _ (((2⁻¹ : ℝ) •
      (T (W v) * T (W w) + T (W w) * T (W v))).toLinearMap)).re / n = _
    rw [← map_mul, ← map_mul, ← map_add, ContinuousLinearMap.toLinearMap_smul,
      LinearMap.map_smul_of_tower, trM, hh]
    simp [Complex.real_smul, Complex.mul_re]
    field_simp

end AlmostIdempotent.SideResult
