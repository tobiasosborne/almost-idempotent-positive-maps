/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.QuadraticForm
public import Mathlib.LinearAlgebra.Complex.FiniteDimensional

/-!
# Orthonormal frames for classical columns

## Implementation notes

The coefficients act on the right of a column. Subtracting the orthogonal projection before
adjoining a vector therefore works over the quaternions with the same entry order as over
the real and complex fields.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

section Scalars

variable {K : Type} [NonAssocRing K] [StarRing K] [Module ℝ K] [StarModule ℝ K]

/-- Scalar finite dimensionality, extracted from the three standard cases. -/
private theorem finiteCoefficient (hc : HermMat.StandardCase K 0) : FiniteDimensional ℝ K := by
  cases hc <;> infer_instance

end Scalars

variable {K : Type} [Ring K] [StarRing K] {n l p : ℕ}

/-- An ordered family of orthonormal columns. -/
structure Frame (K : Type) [Ring K] [StarRing K] (n l : ℕ) where
  /-- Inclusion of the coordinate space in the old space. -/
  matrix : Matrix (Fin n) (Fin l) K
  /-- Orthogonality in the indicated order, including for quaternionic coefficients. -/
  orth : matrixᴴ * matrix = 1

/-- The orthogonal projection onto the column span of a frame. -/
def Frame.proj (F : Frame K n l) := F.matrix * F.matrixᴴ

/-- Membership of a vector in the column span expressed without a left-module convention. -/
def Frame.Contains (F : Frame K n l) (v : Fin n → K) : Prop := F.proj *ᵥ v = v

/-- Every column of an orthonormal frame lies in the range of its orthogonal projection. -/
theorem Frame.contains_mulVec (F : Frame K n l) (v : Fin l → K) :
    F.Contains (F.matrix *ᵥ v) := by
  change (F.matrix * F.matrixᴴ) *ᵥ (F.matrix *ᵥ v) = _
  rw [← mulVec_mulVec, mulVec_mulVec _ F.matrixᴴ, F.orth, one_mulVec]

/-- The projection onto a frame is self-adjoint. -/
theorem Frame.hermitian (F : Frame K n l) : F.proj.IsHermitian := by
  simp [IsHermitian, Frame.proj, conjTranspose_mul]

/-- The residual after orthogonal projection is orthogonal to every old column. -/
private theorem Frame.residual (F : Frame K n l) (v : Fin n → K) :
    F.matrixᴴ *ᵥ (v - F.proj *ᵥ v) = 0 := by
  rw [mulVec_sub, mulVec_mulVec, Frame.proj, ← Matrix.mul_assoc, F.orth, Matrix.one_mul, sub_self]

variable [Algebra ℝ K] [StarModule ℝ K]

/-- A nonzero column admits a positive real normalization. -/
private theorem normalize [∀ m, HermMat.StandardCase K m] (v : Fin n → K) (hv : v ≠ 0) :
    ∃ t : ℝ, t ≠ 0 ∧ star (t • v) ⬝ᵥ (t • v) = 1 := by
  choose s hs hpos he using fun i ↦ positiveSquare (inferInstance : HermMat.StandardCase K 0) (v i)
  let a := ∑ i, s i
  have ha : 0 < a := by
    obtain ⟨i, hi⟩ := Function.ne_iff.mp hv
    exact Finset.sum_pos' (fun i _ ↦ hs i) ⟨i, Finset.mem_univ _, hpos i hi⟩
  have hsum : star v ⬝ᵥ v = a • (1 : K) := by simp [dotProduct, he, a, Finset.sum_smul]
  let t := (Real.sqrt a)⁻¹
  have ht := Real.sqrt_pos.mpr ha
  have hh : t * (t * a) = 1 := by
    dsimp [t]
    field_simp
    nlinarith [Real.sq_sqrt ha.le]
  refine ⟨t, inv_ne_zero ht.ne', ?_⟩
  rw [StarModule.star_smul, star_trivial, smul_dotProduct, dotProduct_smul,
    hsum, smul_smul t a, smul_smul, hh, one_smul]

/-- Adjoining a unit vector orthogonal to the given frame. -/
private def Frame.snoc (F : Frame K n l) (v : Fin n → K)
    (hv : star v ⬝ᵥ v = 1) (ho : F.matrixᴴ *ᵥ v = 0) : Frame K n (l + 1) where
  matrix := Matrix.of fun i j ↦ Fin.lastCases (v i) (F.matrix i) j
  orth := by
    ext a b
    induction a using Fin.lastCases <;> induction b using Fin.lastCases
    · simpa [Matrix.mul_apply, dotProduct] using hv
    · rename_i b
      have hh := congrArg star (congrFun ho b)
      simpa [Matrix.mul_apply, Matrix.one_apply, mulVec, dotProduct, star_sum, star_mul,
        fun i ↦ (Fin.castSucc_ne_last i).symm] using hh
    · rename_i a
      simpa [Matrix.mul_apply, Matrix.one_apply, mulVec, dotProduct, Fin.castSucc_ne_last]
        using congrFun ho a
    · rename_i a b
      simpa [Matrix.mul_apply, Matrix.one_apply] using congrFun (congrFun F.orth a) b

omit [Algebra ℝ K] [StarModule ℝ K] in
/-- The projection of an enlarged frame is its old projection plus the rank-one term. -/
private theorem Frame.snoc_mulVec (F : Frame K n l) (v : Fin n → K) (hv ho) (x : Fin n → K) :
    (F.snoc v hv ho).proj *ᵥ x = F.proj *ᵥ x + fun i ↦ v i * (star v ⬝ᵥ x) := by
  unfold Frame.proj
  rw [← Matrix.mulVec_mulVec x (F.snoc v hv ho).matrix (F.snoc v hv ho).matrixᴴ,
    ← Matrix.mulVec_mulVec x F.matrix F.matrixᴴ]
  funext i
  simp only [Matrix.mulVec, dotProduct, Frame.snoc, Fin.sum_univ_castSucc,
    Matrix.conjTranspose_apply, Fin.lastCases_last, Fin.lastCases_castSucc, Matrix.of_apply,
    Pi.star_apply, Pi.add_apply]

/-- A frame that contains a prescribed column, extending the previous frame by at most one
line. Every linear span containing the initial columns and the new vector contains the result. -/
theorem Frame.adjoin [∀ m, HermMat.StandardCase K m] (F : Frame K n l) (x : Fin n → K) :
    ∃ (k : ℕ) (G : Frame K n k), l ≤ k ∧ k ≤ l + 1 ∧
      (∀ i : Fin l, ∃ j : Fin k, j.val = i.val ∧ ∀ a, G.matrix a j = F.matrix a i) ∧
      (∀ v, F.Contains v → G.Contains v) ∧ G.Contains x ∧
      ∀ (T : Matrix (Fin n) (Fin n) K), T * F.matrix = F.matrix → T *ᵥ x = x →
        T * G.matrix = G.matrix := by
  by_cases hx : F.Contains x
  · exact ⟨l, F, le_rfl, Nat.le_succ _, fun i ↦ ⟨i, rfl, fun _ ↦ rfl⟩, fun _ h ↦ h, hx,
      fun _ h _ ↦ h⟩
  let y := x - F.proj *ᵥ x
  have hy : y ≠ 0 := fun he ↦ hx (sub_eq_zero.mp he).symm
  obtain ⟨t, ht, hu⟩ := normalize y hy
  let w := t • y
  have ho : F.matrixᴴ *ᵥ w = 0 := by
    rw [show w = t • y from rfl, mulVec_smul, F.residual, smul_zero]
  let G := F.snoc w hu ho
  have contains_old (v : Fin n → K) (h : F.Contains v) : G.Contains v := by
    change F.proj *ᵥ v = v at h
    have hh : star w ⬝ᵥ v = 0 := by
      conv_lhs => rw [← h]
      rw [Frame.proj, ← mulVec_mulVec, dotProduct_mulVec]
      have hstar := congrArg star ho
      simp only [star_mulVec, conjTranspose_conjTranspose, star_zero] at hstar
      rw [hstar, zero_dotProduct]
    change G.proj *ᵥ v = v
    rw [Frame.snoc_mulVec, h, hh]
    simp
    rfl
  have hw : G.Contains w := by
    have he : G.matrix *ᵥ Pi.single (Fin.last l) 1 = w := by
      rw [Matrix.mulVec_single_one]
      funext i
      simp [G, Frame.snoc, Matrix.col_apply]
    rw [← he]
    apply Frame.contains_mulVec
  change G.proj *ᵥ w = w at hw
  refine ⟨l + 1, G, Nat.le_succ _, le_rfl, fun i ↦ ⟨i.castSucc, rfl, by simp [G, Frame.snoc]⟩,
    contains_old, ?_, ?_⟩
  · have hy' : G.Contains y := by
      have he : y = t⁻¹ • w := by rw [show w = t • y from rfl, inv_smul_smul₀ ht]
      change _ *ᵥ y = y
      rw [he, mulVec_smul, hw]
    have hp : G.Contains (F.proj *ᵥ x) := contains_old _ (by
      change F.Contains ((F.matrix * F.matrixᴴ) *ᵥ x)
      rw [← mulVec_mulVec]
      apply Frame.contains_mulVec)
    have he : x = F.proj *ᵥ x + y := by dsimp [y]; abel
    change _ *ᵥ x = x
    change G.proj *ᵥ (F.proj *ᵥ x) = F.proj *ᵥ x at hp
    change G.proj *ᵥ y = y at hy'
    conv_lhs => rw [he, mulVec_add, hp, hy']
    exact he.symm
  · intro T hT hTx
    have hTy : T *ᵥ y = y := by
      dsimp [y]
      rw [mulVec_sub, hTx, mulVec_mulVec, Frame.proj, ← Matrix.mul_assoc, hT]
    have hTw : T *ᵥ w = w := by simp [w, mulVec_smul, hTy]
    ext a b
    induction b using Fin.lastCases
    · simpa [G, Frame.snoc, Matrix.mul_apply, mulVec, dotProduct] using congrFun hTw a
    · rename_i b
      simpa [G, Frame.snoc, Matrix.mul_apply] using congrFun (congrFun hT a) b

/-- An orthonormal family cannot have more columns than rows. -/
theorem Frame.card_le [∀ m, HermMat.StandardCase K m] [Nontrivial K] (F : Frame K n l) : l ≤ n := by
  let : FiniteDimensional ℝ K := finiteCoefficient (inferInstance : HermMat.StandardCase K 0)
  let L : (Fin l → K) →ₗ[ℝ] (Fin n → K) := {
    toFun := (F.matrix *ᵥ ·)
    map_add' := mulVec_add _
    map_smul' := fun t x ↦ mulVec_smul _ t x }
  have hi : Function.Injective L := by
    intro x y he
    simpa [L, mulVec_mulVec, F.orth] using congrArg (F.matrixᴴ *ᵥ ·) he
  have hd := LinearMap.finrank_le_finrank_of_injective hi
  simp only [Module.finrank_pi_fintype, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    nsmul_eq_mul] at hd
  exact Nat.le_of_mul_le_mul_right hd Module.finrank_pos

/-- The selected standard columns, in the order specified by an injection. -/
def Frame.coordinates (f : Fin l → Fin n) (hf : Function.Injective f) : Frame K n l where
  matrix := (1 : Matrix (Fin n) (Fin n) K).submatrix (Equiv.refl _) f
  orth := by
    rw [conjTranspose_submatrix, conjTranspose_one, one_submatrix_mul f (Equiv.refl _),
      submatrix_submatrix]
    exact submatrix_one f hf

/-- Adjoin a finite list of columns, retaining the positions of all the initial columns. -/
theorem Frame.extend [∀ m, HermMat.StandardCase K m] (F : Frame K n l) (xs : List (Fin n → K)) :
    ∃ (k : ℕ) (G : Frame K n k), l ≤ k ∧ k ≤ l + xs.length ∧
      (∀ i : Fin l, ∃ j : Fin k, j.val = i.val ∧ ∀ a, G.matrix a j = F.matrix a i) ∧
      (∀ v, F.Contains v → G.Contains v) ∧ (∀ x ∈ xs, G.Contains x) ∧
      ∀ (T : Matrix (Fin n) (Fin n) K), T * F.matrix = F.matrix →
        (∀ x ∈ xs, T *ᵥ x = x) → T * G.matrix = G.matrix := by
  induction xs generalizing l with
  | nil => exact ⟨l, F, le_rfl, le_rfl, fun i ↦ ⟨i, rfl, fun _ ↦ rfl⟩,
      fun _ hh ↦ hh, by simp, fun _ hh _ ↦ hh⟩
  | cons x xs ih =>
    obtain ⟨b, H, hb, hb', hhead, hold, hx, hT⟩ := F.adjoin x
    obtain ⟨k, G, hk, hk', hhead', hold', hxs, hT'⟩ := ih H
    refine ⟨k, G, hb.trans hk, by simp; omega, ?_, fun _ hv ↦ hold' _ (hold _ hv), ?_, ?_⟩
    · intro i
      obtain ⟨a, ha, e⟩ := hhead i
      obtain ⟨b, hb, e'⟩ := hhead' a
      exact ⟨b, hb.trans ha, fun j ↦ (e' j).trans (e j)⟩
    · intro y hy
      rcases List.mem_cons.mp hy with rfl | hy
      · exact hold' _ hx
      · exact hxs _ hy
    · intro T he hv
      apply hT' T (hT T he (hv _ List.mem_cons_self))
      exact fun _ hy ↦ hv _ (List.mem_cons_of_mem _ hy)

/-- If one frame projection fixes another frame, the latter cannot have larger dimension. -/
theorem Frame.card_le_of_fixed [∀ m, HermMat.StandardCase K m] [Nontrivial K]
    (F : Frame K n l) (G : Frame K n p) (h : F.proj * G.matrix = G.matrix) : p ≤ l := by
  let V := F.matrixᴴ * G.matrix
  have hv : Vᴴ * V = 1 := by
    calc
      _ = G.matrixᴴ * (F.proj * G.matrix) := by
        simp [V, Frame.proj, conjTranspose_mul, Matrix.mul_assoc]
      _ = 1 := by rw [h, G.orth]
  exact Frame.card_le (Frame.mk V hv)

/-- Reorder a local orthonormal frame so its first two vectors are the prescribed coordinates.
Both the number of columns and the projection are preserved. -/
theorem Frame.withAnchors [∀ m, HermMat.StandardCase K m] [Nontrivial K] (F : Frame K n l)
    (a b : Fin n) (hab : a ≠ b) (ha : ∀ i, F.proj i a = if i = a then 1 else 0)
    (hb : ∀ i, F.proj i b = if i = b then 1 else 0) :
    ∃ (G : Frame K n l), G.proj = F.proj ∧
      ∀ (j : Fin 2) (i : Fin l), i.val = j.val → ∀ u, G.matrix u i =
        if u = ![a, b] j then 1 else 0 := by
  let f : Fin 2 → Fin n := ![a, b]
  have hi : Function.Injective f := by
    intro i j h
    fin_cases i <;> fin_cases j <;> simp_all [f, Ne.symm hab]
  let B : Frame K n 2 := Frame.coordinates f hi
  let xs := List.ofFn F.matrix.col
  obtain ⟨k, G, _, _, hfirst, _, hcontains, hfix⟩ := B.extend xs
  have hGF : G.proj * F.matrix = F.matrix := by
    ext i j
    exact congrFun (hcontains _ (List.mem_ofFn.mpr ⟨j, rfl⟩)) i
  have hFG : F.proj * G.matrix = G.matrix := by
    apply hfix
    · change _ * (1 : Matrix _ _ K).submatrix (Equiv.refl _) f = _
      rw [mul_submatrix_one]
      ext i j
      fin_cases j <;>
        simp [B, Frame.coordinates, f, Matrix.submatrix_apply, Matrix.one_apply, ha, hb]; rfl
    · intro v hv
      obtain ⟨i, rfl⟩ := List.mem_ofFn.mp hv
      exact funext fun a ↦ congrFun (congrFun
        (show F.proj * F.matrix = F.matrix by simp [Frame.proj, Matrix.mul_assoc, F.orth]) a) i
  obtain rfl : k = l := le_antisymm (F.card_le_of_fixed G hFG) (G.card_le_of_fixed F hGF)
  refine ⟨G, ?_, ?_⟩
  · have H : G.proj * F.proj = F.proj := by
      change G.proj * (F.matrix * F.matrixᴴ) = _
      rw [← Matrix.mul_assoc, hGF]
      rfl
    have H' : F.proj * G.proj = G.proj := by
      change F.proj * (G.matrix * G.matrixᴴ) = _
      rw [← Matrix.mul_assoc, hFG]
      rfl
    have HA := congrArg conjTranspose H
    rw [conjTranspose_mul, G.hermitian.eq, F.hermitian.eq, H'] at HA
    exact HA
  · intro j i hi u
    obtain ⟨v, hv, he⟩ := hfirst j
    have hvi : v = i := Fin.ext (hv.trans hi.symm)
    subst v
    simpa [B, Frame.coordinates, f, Matrix.submatrix_apply, Matrix.one_apply] using he u

end AlmostIdempotent.N2.ColumnCompression
