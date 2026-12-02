/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.BlockEntries
public import AlmostIdempotent.Structure.ColumnCompression.BasisWords

/-!
# Primitive residuals of the framed table

## Implementation notes

On old products the real first-column coordinate vanishes. The table expansion thus
agrees with evaluation by the old linear map, even before restoration.
-/

@[expose] public section

namespace AlmostIdempotent.N2.ColumnCompression

open Matrix
open scoped Matrix Quaternion

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable {n l k : ℕ}

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- At outputs with zero real first-column coefficient, the representative expansion
agrees with the raw map on the exact doubled source product. -/
theorem sum_table_eq (B : ScalarBasis K k) (L : HermMat K (l + 1) →ₗ[ℝ] A)
    (V : Entry l k → A) (link : A)
    (hv : ∀ u, V u = if u.val.1.val = 0 ∧ u.val.2.1.val = l ∧ u.val.2.2.val = 0
      then link else L (B.entry u))
    (a b : Entry l k)
    (hz : ∀ u : Entry l k, u.val.1.val = 0 → u.val.2.1.val = l → u.val.2.2.val = 0 →
      tableCoeff a b u = 0) :
    ∑ u, tableCoeff a b u • V u = (2 : ℝ) • L (B.entry a * B.entry b) := by
  have he (u : Entry l k) : tableCoeff a b u • V u = tableCoeff a b u • L (B.entry u) := by
    rw [hv]
    split
    · rename_i h
      rw [hz _ h.1 h.2.1 h.2.2, zero_smul, zero_smul]
    · rfl
  have H := congrArg L (B.sum_entry ((2 : ℝ) • (B.entry a * B.entry b)))
  simp_rw [he]
  simpa only [map_sum, map_smul, B.coord_double] using H

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ} {d : Diagonal m e h r}
variable [∀ n, HermMat.StandardCase K n] (D : AdaptedColumn d K)

attribute [local instance 2000] NormedAddCommGroup.toNorm

/-- Two old entries have their prescribed ambient product residual in every source frame. -/
theorem old_pair (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1) (F : Frame K D.n l) (B : ScalarBasis K k)
    (V : Entry l k → A)
    (hv : ∀ u, V u = if u.val.1.val = 0 ∧ u.val.2.1.val = l ∧ u.val.2.2.val = 0
      then (D.link : A) else D.raw re (sandwich F.withLast.matrix (B.entry u)))
    (a b : Entry l k) (ha : a.val.2.1.val < l) (hb : b.val.2.1.val < l) :
    ‖pairError m V a b‖ ≤ 2 * relatorBound * grid h := by
  let L := (D.raw re).comp (sandwich F.withLast.matrix)
  let old := (sandwich F.matrix).comp (principalBlockLinear (K := K) (n := l))
  obtain ⟨hlast, hp⟩ := old_block_mul _ _ (B.old_last a ha) (B.old_last b hb)
  have he (X : HermMat K (l + 1)) (hX : ∀ i, X.val i (Fin.last l) = 0) :
      L X = D.old (old X) := by
    change D.raw re (sandwich _ X) = _
    rw [raw_framed_block D re F _ (fun i ↦ hX i.castSucc), hX, map_zero, zero_smul, add_zero]
    rfl
  have ev (u : Entry l k) (hu : u.val.2.1.val < l) : V u = D.old (old (B.entry u)) := by
    rw [hv, ite_eq_right (by rintro ⟨_, h, _⟩; omega)]
    exact he _ (B.old_last u hu)
  have hn (u : Entry l k) : ‖old (B.entry u)‖ ≤ 1 := by
    have hc : ‖principalBlockLinear (B.entry u)‖ ≤ ‖B.entry u‖ :=
      norm_restrict_le re hr _ Fin.castSucc (Fin.castSucc_injective _)
    exact (F.norm_sandwich_le re hr _).trans (hc.trans (B.norm_entry_le u))
  have hs := sum_table_eq B L V (D.link : A) hv a b (by
    intro u _ hu _
    rw [← B.coord_double, ScalarBasis.coord, HermMat.smul_val, Matrix.smul_apply]
    rw [show u.val.2.1 = Fin.last l from Fin.ext hu, hlast, smul_zero, map_zero, map_zero])
  have hmul : old (B.entry a * B.entry b) = old (B.entry a) * old (B.entry b) := by
    change sandwich F.matrix (principalBlockLinear _) = _
    rw [hp, F.sandwich_mul]
    rfl
  rw [pairError, hs, ev a ha, ev b hb, he _ hlast, hmul, ← smul_sub, norm_smul]
  have hs₀ := (anchorBounds d).nonneg
  grw [D.old_product, hn, hn]
  norm_num [relatorBound]
  linarith [(anchorBounds d).nonneg]

omit [∀ n, HermMat.StandardCase K n] [StarModule ℝ K] in
/-- Each real coordinate selects its matching basis matrix. -/
theorem ScalarBasis.coord_entry (B : ScalarBasis K k) (u v : Entry l k) :
    B.coord (B.entry u) v = if v = u then 1 else 0 := by
  have axes (i j : ℕ) (hi : i < 4) (hj : j < 4) :
      axis i (basisScalar j) = if i = j then 1 else 0 := by
    interval_cases i <;> interval_cases j <;> rfl
  have hk : k ≤ 4 := by have H := B.size; simp at H; omega
  have hle (x : Entry l k) : x.val.1 ≤ x.val.2.1 :=
    x.property.elim le_of_lt (fun h ↦ le_of_eq h.1)
  simp only [ScalarBasis.coord, B.embed_entry, entryMatrix]
  split
  · rename_i h
    rw [axes _ _ (v.val.2.2.isLt.trans_le hk) (u.val.2.2.isLt.trans_le hk)]
    congr 1
    apply propext
    constructor
    · exact fun ht ↦ Subtype.ext (Prod.ext h.1 (Prod.ext h.2 (Fin.ext ht)))
    · rintro rfl
      rfl
  · rename_i h
    have hh : ¬ (v.val.2.1 = u.val.1 ∧ v.val.1 = u.val.2.1) := by
      have := hle u
      have := hle v
      grind
    have hne : v ≠ u := fun h' ↦ h (h' ▸ ⟨rfl, rfl⟩)
    simp [hh, hne]

/-- Coordinate projection at a real or imaginary upper entry as a real linear functional. -/
noncomputable def ScalarBasis.functional (B : ScalarBasis K k) (u : Entry l k) :
    HermMat K (l + 1) →ₗ[ℝ] ℝ where
  toFun X := B.coord X u
  map_add' X Y := by simp [ScalarBasis.coord]
  map_smul' t X := by simp [ScalarBasis.coord]

/-- Extend the representatives by the exact real coordinates of the source. -/
noncomputable def ScalarBasis.extend (B : ScalarBasis K k) (V : Entry l k → A) :
    HermMat K (l + 1) →ₗ[ℝ] A := ∑ u, (B.functional u).smulRight (V u)

omit [FiniteDimensional ℝ A] in
/-- The extension takes the prescribed value on each basis element. -/
theorem ScalarBasis.extend_entry (B : ScalarBasis K k) (V : Entry l k → A) (a : Entry l k) :
    B.extend V (B.entry a) = V a := by
  simp [ScalarBasis.extend, LinearMap.sum_apply, ScalarBasis.functional,
    LinearMap.smulRight_apply, B.coord_entry, ite_smul]

omit [FiniteDimensional ℝ A] in
/-- Each pair residual compares the target doubled product to the linear extension
evaluated on the exact doubled source product. -/
theorem ScalarBasis.pair_eq (B : ScalarBasis K k) (V : Entry l k → A) (a b : Entry l k) :
    pairError m V a b = (2 : ℝ) • m (V a) (V b) -
      B.extend V ((2 : ℝ) • (B.entry a * B.entry b)) := by
  unfold pairError
  congr 1
  simp only [ScalarBasis.extend, LinearMap.sum_apply, LinearMap.smulRight_apply]
  change _ = ∑ u, B.coord ((2 : ℝ) • (B.entry a * B.entry b)) u • V u
  simp only [B.coord_double]

omit [FiniteDimensional ℝ A] in
/-- Before restoration, the representative and the raw map agree whenever the
altered first-column coordinate vanishes. -/
theorem ScalarBasis.extend_agree (B : ScalarBasis K k) (V : Entry l k → A)
    (L : HermMat K (l + 1) →ₗ[ℝ] A) (q : A)
    (hv : ∀ u, V u = if u.val.1.val = 0 ∧ u.val.2.1.val = l ∧ u.val.2.2.val = 0
      then q else L (B.entry u))
    (X : HermMat K (l + 1)) (hX : X.val 0 (Fin.last l) = 0) : B.extend V X = L X := by
  have he (u : Entry l k) : B.coord X u • V u = B.coord X u • L (B.entry u) := by
    rw [hv]
    split
    · rename_i h
      have ha : u.val.1 = 0 := Fin.ext h.1
      have hb : u.val.2.1 = Fin.last l := Fin.ext h.2.1
      simp [ScalarBasis.coord, ha, hb, hX]
    · rfl
  change (∑ u, (B.functional u).smulRight (V u)) X = _
  simp only [LinearMap.sum_apply, LinearMap.smulRight_apply]
  change ∑ u, B.coord X u • V u = _
  simp_rw [he]
  simpa only [map_sum, map_smul] using congrArg L (B.sum_entry X)

end AlmostIdempotent.N2.ColumnCompression
