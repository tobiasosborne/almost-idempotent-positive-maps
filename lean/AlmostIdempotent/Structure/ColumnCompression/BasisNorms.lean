/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.Source
public import AlmostIdempotent.Structure.ColumnCompression.EntryBasis
public import AlmostIdempotent.Structure.ColumnCompression.Target

/-!
# Norms of the framed table entries

## Implementation notes

The square of each source basis matrix is a projection. The JB square norm then
bounds the individual basis matrices before applying the old inclusion.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {n l k : ℕ}

variable [∀ n, HermMat.StandardCase K n]

-- Use the inherited JB norm in all the quantitative estimates.
attribute [local instance 2000] NormedAddCommGroup.toNorm

/-- Every diagonal or edge basis matrix is a contraction. -/
theorem ScalarBasis.norm_entry_le (B : ScalarBasis K k) (a : Entry n k) :
    ‖B.entry a‖ ≤ 1 := by
  let X := B.entry a
  have sq (Y : HermMat K (n + 1)) : (Y * Y).val = Y.val * Y.val := by
    simp [← two_smul ℝ, smul_smul]
  have hid : (X * X) * (X * X) = X * X := by
    apply HermMat.ext
    rw [sq, sq]
    rcases a with ⟨⟨i, j, t⟩, hij | ⟨hij, _⟩⟩
    · change i < j at hij
      let z := B.element t
      have hk : t.val < 4 := by
        have h := B.size
        simp at h
        omega
      have hz : z * star z = 1 ∧ star z * z = 1 := by
        have h (x : ℕ) (hx : x < 4) :
            basisScalar x * star (basisScalar x) = 1 ∧
            star (basisScalar x) * basisScalar x = 1 := by
          interval_cases x <;> constructor <;> ext <;> norm_num [basisScalar]
        constructor <;> apply B.injective <;> rw [B.mul] <;> simp only [B.conj, z, B.image, B.unit]
        · exact (h _ hk).1
        · exact (h _ hk).2
      have ev : X.val = single i j z + single j i (star z) := by
        simp [X, ScalarBasis.entry, hij.ne, z, edgeEntry]
      have he : X.val * X.val = single i i 1 + single j j 1 := by
        rw [ev, Matrix.add_mul, Matrix.mul_add, Matrix.mul_add]
        simp [single_mul_single_of_ne _ _ _ _ hij.ne, single_mul_single_of_ne _ _ _ _ hij.ne',
          single_mul_single_same, hz.1, hz.2]
      simp [he, Matrix.add_mul, Matrix.mul_add, single_mul_single_of_ne _ _ _ _ hij.ne,
        single_mul_single_of_ne _ _ _ _ hij.ne', single_mul_single_same]
    · change i = j at hij
      subst j
      have ev : X.val = single i i 1 := by
        ext u v
        by_cases huv : u = v
        · subst v
          simp [X, ScalarBasis.entry, diagonalEntry, single_apply, eq_comm]
        · simp [X, ScalarBasis.entry, diagonalEntry, huv,
            show ¬ (i = u ∧ i = v) by grind]
      simp [ev, single_mul_single_same]
  have jb := HermMat.unitalJBLaws (𝕜 := K) (n := n + 1)
  have he := jb.norm_sq (X * X)
  rw [hid] at he
  change ‖X‖ ≤ 1
  nlinarith [jb.norm_sq X, sq_nonneg (‖X * X‖ - 1), norm_nonneg X]

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} {d : Diagonal m e h r}

/-- The four summands of the raw column formula on a source contraction fit in the
replay basis norm budget. -/
theorem raw_contraction_le [Nontrivial K] (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (D : AdaptedColumn d K) (X : HermMat K (D.n + 1)) (hX : ‖X‖ ≤ 1) :
    ‖D.raw re X‖ ≤ basisNorm := by
  let z := ∑ b ∈ Finset.univ.erase D.a, edgeEntry b D.a (X.val b.castSucc (Fin.last D.n))
  let a := edgeEntry D.b D.a (X.val D.a.castSucc (Fin.last D.n))
  let b := edgeEntry (K := K) D.a D.b 1
  let μ := re (X.val (Fin.last D.n) (Fin.last D.n))
  obtain ⟨hx, hz, ha, hb, hμ⟩ := columnCoefficientNorms re hr D.a D.b D.distinct X
  change ‖z‖ ≤ _ at hz
  change ‖a‖ ≤ _ at ha
  change ‖b‖ ≤ _ at hb
  change |μ| ≤ _ at hμ
  have H := anchorBounds d
  have old (Y : HermMat K D.n) : ‖D.old Y‖ ≤ (11/10 : ℝ) * ‖Y‖ :=
    (D.incl.norm_le Y).trans (mul_le_mul_of_nonneg_right
      (by linarith [H.small, H.inclusion]) (norm_nonneg Y))
  have hm (x y : A) : ‖m x y‖ ≤ (11/10 : ℝ) * ‖x‖ * ‖y‖ := by
    apply (d.algebra.norm_mul_le x y).trans
    gcongr
    linarith [H.ambient]
  have hlink : ‖(D.link : A)‖ = 1 := D.norm_link
  rw [AdaptedColumn.raw, rawColumnLinear_apply]
  change ‖D.old (principalBlockLinear X) + μ • d.p {D.j} + (2 : ℝ) • m (D.old z) D.link +
    (4 : ℝ) • m (D.old b) (m (D.old a) D.link)‖ ≤ _
  grw [norm_add_le, norm_add_le, norm_add_le, norm_smul, norm_smul, norm_smul,
    Real.norm_eq_abs μ, hμ, partialSum_norm d, hm, hm, hm, old, old, old, old,
    hlink, hx, hz, ha, hb, hX]
  norm_num [basisNorm]

end AlmostIdempotent.N2.ColumnCompression
