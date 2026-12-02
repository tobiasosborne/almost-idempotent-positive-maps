/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.Coordinates
import AlmostIdempotent.Structure.Replay.Presentation
public import Mathlib.Analysis.Quaternion

/-!
# Real coordinates in the finite multiplication table

## Implementation notes

The three coefficient fields use initial segments of the real quaternion basis. Embedding the
entries in the quaternions identifies the coefficients of a doubled product with the table
used by the certificates.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

/-- Coordinate projection in the convention of the multiplication table. -/
noncomputable def axis (a : ℕ) : ℍ[ℝ] →ₗ[ℝ] ℝ :=
  match a with
  | 0 => QuaternionAlgebra.reₗ _ _ _
  | 1 => QuaternionAlgebra.imIₗ _ _ _
  | 2 => QuaternionAlgebra.imJₗ _ _ _
  | _ => QuaternionAlgebra.imKₗ _ _ _

/-- Coefficient embeddings into the common quaternion multiplication table. -/
structure ScalarBasis (K : Type) [NonAssocRing K] [StarRing K] [Module ℝ K] (k : ℕ) where
  /-- Allowed sizes of the coefficient basis. -/
  size : k ∈ [1, 2, 4]
  /-- The scalar embedding into the quaternion basis. -/
  embed : K →ₗ[ℝ] ℍ[ℝ]
  /-- The embedding distinguishes all source coefficients. -/
  injective : Function.Injective embed
  /-- The embedding maps the real unit to the real unit. -/
  unit : embed 1 = 1
  /-- Compatibility with the multiplication table. -/
  mul : ∀ a b, embed (a * b) = embed a * embed b
  /-- Compatibility with reversal of oriented entries. -/
  conj : ∀ a, embed (star a) = star (embed a)
  /-- Source coefficient vectors. -/
  element : Fin k → K
  /-- Each basis vector has the designated quaternion image. -/
  image : ∀ a, embed (element a) = basisScalar a.val
  /-- The real coordinates reconstruct a source coefficient. -/
  expand : ∀ x : K, ∑ a, axis a.val (embed x) • element a = x

/-- Each classical coefficient type admits one of the three table presentations. -/
theorem existsScalarBasis {K : Type} [NonAssocRing K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
    (hc : HermMat.StandardCase K 0) : ∃ k, Nonempty (ScalarBasis K k) := by
  cases hc
  · let f := Algebra.linearMap ℝ ℍ[ℝ]
    refine ⟨1, ⟨⟨by decide, f, (algebraMap ℝ ℍ[ℝ]).injective, rfl,
      (algebraMap ℝ ℍ[ℝ]).map_mul, fun x ↦ by simp [f], fun _ ↦ 1,
      fun a ↦ ?_, fun x ↦ ?_⟩⟩⟩
    · fin_cases a
      rfl
    · simp [f, axis, QuaternionAlgebra.reₗ]
  · let f := Quaternion.ofComplex.toLinearMap
    refine ⟨2, ⟨⟨by decide, f, Quaternion.ofComplex.injective, rfl, Quaternion.ofComplex.map_mul,
      fun x ↦ ?_, ![1, Complex.I], fun a ↦ ?_, fun x ↦ ?_⟩⟩⟩
    · change Quaternion.coeComplex (star x) = star (Quaternion.coeComplex x)
      ext <;> simp [Quaternion.coeComplex]
    · fin_cases a <;> rfl
    · have hf (z : ℂ) : f z = Quaternion.coeComplex z := rfl
      apply Complex.ext <;>
        simp [Fin.sum_univ_two, hf, axis, Quaternion.coeComplex,
          QuaternionAlgebra.reₗ, QuaternionAlgebra.imIₗ]
  · refine ⟨4, ⟨⟨by decide, LinearMap.id, Function.injective_id, rfl, fun _ _ ↦ rfl,
      fun _ ↦ rfl, fun a ↦ basisScalar a.val, fun _ ↦ rfl, fun x ↦ ?_⟩⟩⟩
    ext <;> simp [Fin.sum_univ_four, axis, basisScalar, QuaternionAlgebra.reₗ,
      QuaternionAlgebra.imIₗ, QuaternionAlgebra.imJₗ, QuaternionAlgebra.imKₗ]

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {k n : ℕ} (B : ScalarBasis K k)

/-- Hermitian basis matrix of the diagonal or oriented off-diagonal entry. -/
noncomputable def ScalarBasis.entry (a : Entry n k) : HermMat K (n + 1) :=
  if a.val.1 = a.val.2.1 then diagonalEntry a.val.1
  else edgeEntry a.val.1 a.val.2.1 (B.element a.val.2.2)

/-- The real coordinate indexed by an upper entry and its coefficient axis. -/
noncomputable def ScalarBasis.coord (X : HermMat K (n + 1)) (a : Entry n k) : ℝ :=
  axis a.val.2.2.val (B.embed (X.val a.val.1 a.val.2.1))

omit [StarModule ℝ K] in
/-- The basis matrices become the matrices used to define the integer table. -/
theorem ScalarBasis.embed_entry (a : Entry n k) (i j : Fin (n + 1)) :
    B.embed ((B.entry a).val i j) = entryMatrix a i j := by
  rcases a with ⟨⟨u, v, t⟩, ht⟩
  rcases ht with huv | ⟨huv, ht⟩
  · change u < v at huv
    have hu : u ≠ v := huv.ne
    have hforward : (i = u ∧ j = v) ↔ (u = i ∧ v = j) := by
      exact ⟨fun h ↦ ⟨h.1.symm, h.2.symm⟩, fun h ↦ ⟨h.1.symm, h.2.symm⟩⟩
    have hreverse : (j = u ∧ i = v) ↔ (u = j ∧ v = i) := by
      exact ⟨fun h ↦ ⟨h.1.symm, h.2.symm⟩, fun h ↦ ⟨h.1.symm, h.2.symm⟩⟩
    simp only [ScalarBasis.entry, entryMatrix, ite_eq_right hu, edgeEntry,
      Matrix.add_apply, Matrix.conjTranspose_apply, Matrix.single_apply, hforward, hreverse]
    by_cases ha : u = i ∧ v = j
    · have hij : i ≠ j := fun h ↦ hu (ha.1.trans (h.trans ha.2.symm))
      simp [ha, hij, B.image]
    · by_cases hb : u = j ∧ v = i
      · have hij : j ≠ i := fun h ↦ hu (hb.1.trans (h.trans hb.2.symm))
        simp [hb, hij, B.conj, B.image]
      · simp [ha, hb]
  · change u = v at huv
    subst v
    change t.val = 0 at ht
    have hb : basisScalar t.val = 1 := by rw [ht]; rfl
    by_cases hij : i = j
    · subst j
      simp [ScalarBasis.entry, diagonalEntry, entryMatrix, hb, apply_ite B.embed, B.unit]
    · have hp : ¬ (i = u ∧ j = u) := fun h ↦ hij (h.1.trans h.2.symm)
      have hq : ¬ (j = u ∧ i = u) := fun h ↦ hp ⟨h.2, h.1⟩
      simp [ScalarBasis.entry, diagonalEntry, entryMatrix, hij, hp, hq]

omit [StarModule ℝ K] in
/-- On or above the diagonal only the matching pair of vertices can contribute. -/
private theorem ScalarBasis.upper (a : Entry n k) {i j : Fin (n + 1)} (hij : i ≤ j) :
    (B.entry a).val i j =
      if a.val.1 = i ∧ a.val.2.1 = j then B.element a.val.2.2 else 0 := by
  apply B.injective
  rw [B.embed_entry]
  have h := a.property
  by_cases ha : a.val.1 = i ∧ a.val.2.1 = j
  · simp [entryMatrix, ha, B.image]
  · have hb : ¬ (j = a.val.1 ∧ i = a.val.2.1) := by grind
    have hc : ¬ (i = a.val.1 ∧ j = a.val.2.1) := by grind
    simp [entryMatrix, ha, hb, hc]

omit [StarModule ℝ K] in
/-- Every diagonal entry is recovered from the real coordinate of its quaternion image. -/
private theorem ScalarBasis.diag (z : K) (hz : star z = z) : (B.embed z).re • 1 = z := by
  apply B.injective
  have hh : star (B.embed z) = B.embed z := (B.conj z).symm.trans (congrArg B.embed hz)
  rw [map_smul, B.unit]
  simpa [Algebra.smul_def] using (Quaternion.star_eq_self.mp hh).symm

/-- Expansion of a Hermitian matrix on the finite real basis used by the certificates. -/
theorem ScalarBasis.sum_entry (X : HermMat K (n + 1)) :
    ∑ a, B.coord X a • B.entry a = X := by
  classical
  let Y := ∑ a, B.coord X a • B.entry a
  have hsum (i j : Fin (n + 1)) :
      Y.val i j = ∑ a, B.coord X a • (B.entry a).val i j := by
    have he := map_sum (HermMat.valAddHom K (n + 1)) (fun a ↦ B.coord X a • B.entry a) Finset.univ
    change (∑ a, B.coord X a • B.entry a).val i j = _
    rw [show (∑ a, B.coord X a • B.entry a).val = _ from he, Matrix.sum_apply]
    rfl
  have upper (i j : Fin (n + 1)) (hij : i ≤ j) : Y.val i j = X.val i j := by
    rw [hsum]
    simp_rw [B.upper _ hij]
    by_cases h : i = j
    · subst j
      have hk := B.size
      have hpos : 0 < k := by simp only [List.mem_cons, List.not_mem_nil, or_false] at hk; omega
      let z : Fin k := ⟨0, hpos⟩
      let a : Entry n k := ⟨(i, i, z), Or.inr ⟨rfl, rfl⟩⟩
      rw [Finset.sum_eq_single a]
      · have hu : B.element z = 1 := B.injective ((B.image z).trans (show basisScalar z.val =
            B.embed 1 by rw [B.unit]; rfl))
        simpa [a, ScalarBasis.coord, z, axis, QuaternionAlgebra.reₗ, hu] using
          B.diag (X.val i i) (X.isHermitian.apply i i)
      · intro b _ hba
        have hne : ¬ (b.val.1 = i ∧ b.val.2.1 = i) := by
          intro hh
          have ht : b.val.2.2.val = 0 := by
            rcases b.property with hb | hb
            · exact (hb.ne (hh.1.trans hh.2.symm)).elim
            · exact hb.2
          exact hba (Subtype.ext (Prod.ext hh.1 (Prod.ext hh.2 (Fin.ext ht))))
        simp [hne]
      · simp
    · have hlt : i < j := lt_of_le_of_ne hij h
      let e : Fin k ↪ Entry n k := ⟨fun t ↦ ⟨(i, j, t), Or.inl hlt⟩,
        fun a b hh ↦ congrArg (fun z : Entry n k ↦ z.val.2.2) hh⟩
      have he (b : Entry n k) (hb : b ∉ Finset.univ.map e) :
          ¬ (b.val.1 = i ∧ b.val.2.1 = j) := by
        intro hh
        exact hb (Finset.mem_map.mpr ⟨b.val.2.2, Finset.mem_univ _, Subtype.ext
          (Prod.ext hh.1.symm (Prod.ext hh.2.symm rfl))⟩)
      rw [← Finset.sum_subset (Finset.subset_univ (Finset.univ.map e)) (by
        intro b _ hb
        simp [he b hb]), Finset.sum_map]
      calc
        _ = ∑ t : Fin k, axis t.val (B.embed (X.val i j)) • B.element t := by
          apply Finset.sum_congr rfl
          intro t _
          change axis t.val (B.embed (X.val i j)) •
            (if i = i ∧ j = j then B.element t else 0) = _
          simp
        _ = _ := B.expand (X.val i j)
  apply HermMat.ext
  ext i j
  change Y.val i j = X.val i j
  rcases le_total i j with hij | hji
  · exact upper _ _ hij
  · rw [← Y.isHermitian.apply i j, ← X.isHermitian.apply i j, upper _ _ hji]

/-- The coefficients of the doubled source product are exactly the certificate coefficients. -/
theorem ScalarBasis.coord_double (a b z : Entry n k) :
    B.coord ((2 : ℝ) • (B.entry a * B.entry b)) z = tableCoeff a b z := by
  have he (a b : Entry n k) (i j : Fin (n + 1)) :
      B.embed (((B.entry a).val * (B.entry b).val) i j) = (entryMatrix a * entryMatrix b) i j := by
    simp [Matrix.mul_apply, B.mul, B.embed_entry]
  simp only [ScalarBasis.coord, HermMat.smul_val, HermMat.mul_val, smul_smul,
    mul_inv_cancel₀ (by norm_num : (2 : ℝ) ≠ 0), one_smul, Matrix.add_apply, map_add, he]
  rw [← map_add]
  change axis z.val.2.2.val ((entryMatrix a * entryMatrix b + entryMatrix b * entryMatrix a)
    z.val.1 z.val.2.1) = _
  unfold tableCoeff
  generalize z.val.2.2.val = t
  rcases t with _ | _ | _ | _ <;> rfl

/-- Each real scalar component is bounded in square by the quaternion squared length. -/
private theorem axis_sq_le (t : ℕ) (x : ℍ[ℝ]) : (axis t x) ^ 2 ≤ Quaternion.normSq x := by
  rw [Quaternion.normSq_def']
  unfold axis
  split <;>
    dsimp [QuaternionAlgebra.reₗ, QuaternionAlgebra.imIₗ, QuaternionAlgebra.imJₗ,
      QuaternionAlgebra.imKₗ] <;> nlinarith [sq_nonneg x.re, sq_nonneg x.imI,
      sq_nonneg x.imJ, sq_nonneg x.imK]

variable [∀ m, HermMat.StandardCase K m]

/-- Every coefficient of a contraction is bounded by one. Test the positive source square
on the coordinate column, and keep the term from the desired row. -/
theorem ScalarBasis.abs_coord_le (X : HermMat K (n + 1)) (a : Entry n k) :
    |B.coord X a| ≤ ‖X‖ := by
  let r := (QuaternionAlgebra.reₗ (-1 : ℝ) 0 (-1)).comp B.embed
  have hr : r 1 = 1 := by simp [r, B.unit, QuaternionAlgebra.reₗ]
  let i := a.val.1
  let j := a.val.2.1
  let v : Fin (n + 1) → K := Pi.single j 1
  have he (z : K) : r (star z * z) = Quaternion.normSq (B.embed z) := by
    change (B.embed (star z * z)).re = _
    rw [B.mul, B.conj, Quaternion.star_mul_self]
    rfl
  have hmass : mass r v = 1 := by simp [mass, dotProduct, v, Pi.single_apply, hr]
  have hq : quadratic r (X * X).val v = ∑ t, Quaternion.normSq (B.embed (X.val t j)) := by
    have hs : (X * X).val = X.val * X.val := by
      simp [← two_smul ℝ, smul_smul]
    have hv : star v = v := by
      ext t
      by_cases ht : t = j <;> simp [v, ht]
    rw [quadratic, hs, hv]
    change r (Pi.single j 1 ⬝ᵥ ((X.val * X.val) *ᵥ Pi.single j 1)) = _
    rw [Matrix.mulVec_single_one, single_dotProduct, one_mul, col_apply, Matrix.mul_apply, map_sum]
    apply Finset.sum_congr rfl
    intro t _
    rw [← X.isHermitian.apply j t, he]
  have H := (norm_le_iff_quadratic r hr (X * X) (norm_nonneg _)).1 le_rfl v
  rw [hq, hmass, mul_one, (HermMat.unitalJBLaws (𝕜 := K) (n := n + 1)).norm_sq] at H
  have h := (Finset.single_le_sum (f := fun t ↦ Quaternion.normSq (B.embed (X.val t j)))
    (fun _ _ ↦ Quaternion.normSq_nonneg) (Finset.mem_univ i)).trans ((le_abs_self _).trans H)
  exact (sq_le_sq₀ (abs_nonneg _) (norm_nonneg _)).mp
    (by simpa [sq_abs, ScalarBasis.coord, i, j] using (axis_sq_le a.val.2.2.val _).trans h)

/-- The number of independent upper entries is bounded by the largest local table. -/
theorem entry_card_le {l k : ℕ} (hl : l ≤ 10) (hk : k ∈ [1, 2, 4]) :
    Fintype.card (Entry l k) ≤ 231 := by
  let encode : Entry l k ↪ Entry 10 4 := {
    toFun := fun ⟨⟨a, b, t⟩, h⟩ ↦
      ⟨⟨a.castLE (by omega), b.castLE (by omega),
        t.castLE (by simp only [List.mem_cons, List.not_mem_nil, or_false] at hk; omega)⟩, by
        rcases h with h | ⟨h, ht⟩
        · exact Or.inl h
        · exact Or.inr ⟨Fin.ext (congrArg (fun z : Fin (l + 1) ↦ z.val) h), ht⟩⟩
    inj' := by
      rintro ⟨⟨a, b, t⟩, h⟩ ⟨⟨a', b', t'⟩, h'⟩ e
      apply Subtype.ext
      exact Prod.ext (Fin.ext (congrArg (fun z : Entry 10 4 ↦ z.val.1.val) e))
        (Prod.ext (Fin.ext (congrArg (fun z : Entry 10 4 ↦ z.val.2.1.val) e))
          (Fin.ext (congrArg (fun z : Entry 10 4 ↦ z.val.2.2.val) e))) }
  let entries := ReplayChecker.basisList 10 4
  have hall : entries.toFinset = Finset.univ :=
    Finset.eq_univ_of_forall fun a ↦ List.mem_toFinset.mpr (ReplayChecker.mem_basisList a)
  have hcard : Fintype.card (Entry 10 4) = entries.length := by
    rw [← Finset.card_univ, ← hall]
    exact List.toFinset_card_of_nodup (ReplayChecker.basisList_nodup 10 4)
  have hlength : (ReplayChecker.basisList 10 4).length ≤ 231 := by decide +kernel
  exact (Fintype.card_le_of_embedding encode).trans (by simpa only [hcard] using hlength)

/-- The coefficient one-norm in an enlarged local source costs at most 231 input norms. -/
theorem ScalarBasis.sum_abs_coord_le (hn : n ≤ 10) (X : HermMat K (n + 1)) :
    ∑ a, |B.coord X a| ≤ 231 * ‖X‖ := by
  calc
    _ ≤ ∑ _ : Entry n k, ‖X‖ := Finset.sum_le_sum fun a _ ↦ B.abs_coord_le X a
    _ = (Fintype.card (Entry n k) : ℝ) * ‖X‖ := by simp
    _ ≤ 231 * ‖X‖ := by gcongr; exact_mod_cast entry_card_le hn B.size

end AlmostIdempotent.N2.ColumnCompression
