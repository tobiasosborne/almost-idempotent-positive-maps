/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.Frame
public import AlmostIdempotent.Structure.ColumnCompression.Map

/-!
# Matrix coordinates in a local support

## Implementation notes

An old frame is enlarged by the last coordinate. Matrix conjugation along the resulting
rectangular isometry preserves Jordan products and identifies the fixed compression with
its local source.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K] {n l : ℕ}

/-- Unnormalized conjugation between Hermitian carriers by a rectangular matrix. -/
def sandwich (U : Matrix (Fin n) (Fin l) K) : HermMat K l →ₗ[ℝ] HermMat K n where
  toFun X := ⟨U * X.val * Uᴴ, isHermitian_mul_mul_conjTranspose _ X.isHermitian⟩
  map_add' X Y := HermMat.ext (by simp [Matrix.mul_add, Matrix.add_mul])
  map_smul' t X := HermMat.ext (by simp)

/-- Conjugation along orthonormal columns preserves the Jordan product. -/
theorem Frame.sandwich_mul (F : Frame K n l) (X Y : HermMat K l) :
    sandwich F.matrix (X * Y) = sandwich F.matrix X * sandwich F.matrix Y := by
  apply HermMat.ext
  change _ * ((2⁻¹ : ℝ) • (X.val * Y.val + Y.val * X.val)) * _ =
    (2⁻¹ : ℝ) • ((_ * X.val * _) * (_ * Y.val * _) + (_ * Y.val * _) * (_ * X.val * _))
  simp [Matrix.mul_add, Matrix.add_mul, Matrix.mul_assoc,
    ← Matrix.mul_assoc F.matrixᴴ F.matrix, F.orth]

/-- Pulling a supported matrix back and then including it recovers that matrix. -/
theorem Frame.sandwich_pull (F : Frame K n l) (X : HermMat K n)
    (hx : F.proj * X.val * F.proj = X.val) :
    sandwich F.matrix (sandwich F.matrixᴴ X) = X := by
  apply HermMat.ext
  change _ * (_ * X.val * _) * _ = X.val
  simpa [Frame.proj, Matrix.mul_assoc] using hx

/-- Adjoin the final coordinate to both sides of a rectangular frame. -/
def Frame.withLast (F : Frame K n l) : Frame K (n + 1) (l + 1) where
  matrix := Matrix.of fun i j ↦ Fin.lastCases (Fin.lastCases 1 (fun _ ↦ 0) j)
    (fun a ↦ Fin.lastCases 0 (F.matrix a) j) i
  orth := by
    ext a b
    induction a using Fin.lastCases <;> induction b using Fin.lastCases
    · simp [Matrix.mul_apply, Fin.sum_univ_castSucc]
    · rename_i b
      simp [Matrix.mul_apply, Fin.sum_univ_castSucc, (Fin.castSucc_ne_last b).symm]
    · simp [Matrix.mul_apply, Fin.sum_univ_castSucc, Fin.castSucc_ne_last]
    · rename_i a b
      simpa [Matrix.mul_apply, Fin.sum_univ_castSucc, Matrix.one_apply] using
        congrFun (congrFun F.orth a) b

omit [Algebra ℝ K] [StarModule ℝ K] in
/-- The enlarged projection is the direct sum of the old projection and the last identity. -/
theorem Frame.withLast_proj (F : Frame K n l) (i j : Fin (n + 1)) :
    F.withLast.proj i j = Fin.lastCases (Fin.lastCases 1 (fun _ ↦ 0) j)
      (fun a ↦ Fin.lastCases 0 (F.proj a) j) i := by
  induction i using Fin.lastCases <;> induction j using Fin.lastCases <;>
    simp [Frame.proj, Frame.withLast, Matrix.mul_apply, Fin.sum_univ_castSucc]

/-- A common frame for a local pair, with the original anchor vectors in the first two
positions. The last line has the same coordinate in both presentations. -/
theorem localPresentation [∀ m, HermMat.StandardCase K m] [Nontrivial K] (a b : Fin n) (hab : a ≠ b)
    (X Y : HermMat K (n + 1)) (h : LocalPair a b X Y) :
    ∃ (l : ℕ) (F : Frame K n l), 3 ≤ l ∧ l ≤ 10 ∧
      (∀ (j : Fin 2) (i : Fin l), i.val = j.val → ∀ u, F.matrix u i =
        if u = ![a, b] j then 1 else 0) ∧
      sandwich F.withLast.matrix (sandwich F.withLast.matrixᴴ X) = X ∧
      sandwich F.withLast.matrix (sandwich F.withLast.matrixᴴ Y) = Y := by
  obtain ⟨l, U, hl, hl', hu, ha, hb, hx, hy⟩ := h
  let B : Frame K n l := ⟨U, hu⟩
  obtain ⟨F, he, ha'⟩ := B.withAnchors a b hab ha hb
  have hp : F.withLast.proj = fun i j ↦ Fin.lastCases (Fin.lastCases 1 (fun _ ↦ 0) j)
      (fun a ↦ Fin.lastCases 0 (fun b ↦ (U * Uᴴ) a b) j) i := by
    ext i j
    rw [F.withLast_proj, he]
    rfl
  exact ⟨l, F, hl, hl', ha', F.withLast.sandwich_pull X (hp ▸ hx),
    F.withLast.sandwich_pull Y (hp ▸ hy)⟩

variable [∀ m, HermMat.StandardCase K m]

/-- Including the frame is contractive, including for a rectangular quaternionic frame. -/
theorem Frame.norm_sandwich_le (F : Frame K n l) (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (X : HermMat K l) : ‖sandwich F.matrix X‖ ≤ ‖X‖ := by
  apply (norm_le_iff_quadratic re hr _ (norm_nonneg X)).2
  intro v
  change |quadratic re (_ * X.val * _) v| ≤ _
  rw [quadratic_conjugate]
  exact ((norm_le_iff_quadratic re hr X (norm_nonneg X)).1 le_rfl _).trans
    (mul_le_mul_of_nonneg_left (mass_adjoint_le re hr _ F.orth v) (norm_nonneg _))

/-- Reading coordinates in any local frame is contractive. -/
theorem Frame.norm_pull_le (F : Frame K n l) (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (X : HermMat K n) : ‖sandwich F.matrixᴴ X‖ ≤ ‖X‖ :=
  norm_compression_le re hr _ F.orth X _ (by dsimp [sandwich]; rw [conjTranspose_conjTranspose])

end AlmostIdempotent.N2.ColumnCompression
