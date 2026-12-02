/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnFormula
public import AlmostIdempotent.Structure.ColumnCompression.Adapted
public import AlmostIdempotent.Structure.ColumnCompression.Approximation
public import AlmostIdempotent.Structure.ColumnCompression.Presentation
public import AlmostIdempotent.Structure.ColumnCompression.EntryBasis
public import AlmostIdempotent.Structure.ColumnCompression.Relators
public import AlmostIdempotent.Structure.ColumnCompression.DiscardProjection
public import AlmostIdempotent.Structure.ColumnCompression.BasisWords
public import AlmostIdempotent.Structure.ColumnCompression.Source
public import AlmostIdempotent.Structure.ColumnCompression.Target
import Mathlib.Analysis.Normed.Module.Normalize

/-!
# Moving compressions and the whole-column bound (t2-effective 6.2, 7.5)

The local and global tests use the same old map and the same ambient link.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

open scoped Matrix Quaternion

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

section Parts

variable {K : Type} [Ring K] [StarRing K]

/-- Index the principal block, final diagonal and off-diagonal column. -/
private def partIndex {n : ℕ} (i j : Fin (n + 1)) : Fin 3 :=
  if i = Fin.last n ∧ j = Fin.last n then 1
  else if i ≠ Fin.last n ∧ j ≠ Fin.last n then 0 else 2

/-- An input restricted to one of the three parts of the column extension. -/
private def part {n : ℕ} (X : HermMat K (n + 1)) (k : Fin 3) : HermMat K (n + 1) :=
  ⟨fun i j ↦ if partIndex i j = k then X.val i j else 0, by
    apply Matrix.ext
    intro i j
    change star (if partIndex j i = k then X.val j i else 0) = _
    have hh : partIndex j i = partIndex i j := by
      by_cases hi : i = Fin.last n <;> by_cases hj : j = Fin.last n <;> simp [partIndex, hi, hj]
    by_cases hk : partIndex i j = k <;> simp [hh, hk, X.isHermitian.apply]⟩

/-- The underlying matrix of a sum is the sum of the underlying matrices. -/
private theorem sum_val {ι : Type*} [Fintype ι] {n : ℕ} (f : ι → HermMat K n) :
    (∑ i, f i).val = ∑ i, (f i).val := map_sum (HermMat.valAddHom K n) _ _

/-- The three disjoint parts sum to the original input. -/
private theorem sum_part {n : ℕ} (X : HermMat K (n + 1)) : ∑ k, part X k = X := by
  apply HermMat.ext
  ext i j
  rw [sum_val, Matrix.sum_apply]
  simp [part]

variable [Algebra ℝ K] [StarModule ℝ K]

/-- The sum of the nine products of parts is the full Jordan product. -/
private theorem sum_part_mul {n : ℕ} (X Y : HermMat K (n + 1)) :
    ∑ i, ∑ j, part X i * part Y j = X * Y := by
  apply HermMat.ext
  have hh (Z : HermMat K (n + 1)) : (∑ i, (part Z i).val) = Z.val := by rw [← sum_val, sum_part]
  simp only [sum_val, HermMat.mul_val, ← Finset.smul_sum, Finset.sum_add_distrib,
    ← Finset.mul_sum, ← Finset.sum_mul, hh]

end Parts

section Classical

-- Use the inherited norm, as in the signatures of the linear isometries and inclusion bounds.
attribute [local instance 2000] NormedAddCommGroup.toNorm

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable [∀ n, HermMat.StandardCase K n] [Nontrivial K]

omit [FiniteDimensional ℝ A] [Nontrivial K] in
open ColumnCompression in
/-- Expand an ambient product defect in the coordinates of the doubled source table. -/
private theorem basisDefect {l k : ℕ} (B : ScalarBasis K k)
    (L : HermMat K (l + 1) →ₗ[ℝ] A) (X Y : HermMat K (l + 1)) :
    m (L X) (L Y) - L (X * Y) =
      ∑ a, ∑ b, (B.coord X a * B.coord Y b) •
        ((2⁻¹ : ℝ) • pairError m (L ∘ B.entry) a b) := by
  classical
  have hp (a b : Entry l k) : ((2⁻¹ : ℝ) • pairError m (L ∘ B.entry) a b) =
      m (L (B.entry a)) (L (B.entry b)) - L (B.entry a * B.entry b) := by
    have H := congrArg L (B.sum_entry ((2 : ℝ) • (B.entry a * B.entry b)))
    simp only [map_sum, map_smul, B.coord_double] at H
    rw [pairError, Function.comp_apply, Function.comp_apply]
    change (2⁻¹ : ℝ) • ((2 : ℝ) • m (L (B.entry a)) (L (B.entry b)) -
      ∑ z, tableCoeff a b z • L (B.entry z)) = _
    rw [H, smul_sub, smul_smul, smul_smul]
    norm_num
  have hx : L X = ∑ a, B.coord X a • L (B.entry a) := by
    simpa only [map_sum, map_smul] using (congrArg L (B.sum_entry X)).symm
  have hy : L Y = ∑ b, B.coord Y b • L (B.entry b) := by
    simpa only [map_sum, map_smul] using (congrArg L (B.sum_entry Y)).symm
  have hmul : X * Y = ∑ a, ∑ b, (B.coord X a * B.coord Y b) • (B.entry a * B.entry b) := by
    conv_lhs => rw [← B.sum_entry X, ← B.sum_entry Y]
    simp only [Finset.sum_mul, Finset.mul_sum, smul_mul_assoc, mul_smul_comm, Finset.smul_sum,
      smul_smul]
    rw [Finset.sum_comm]
    simp only [mul_comm]
  have hLmul := congrArg L hmul
  simp only [map_sum, map_smul] at hLmul
  simp_rw [hp, smul_sub, Finset.sum_sub_distrib]
  rw [hx, hy, hLmul]
  simp only [map_sum, map_smul, LinearMap.coe_sum, LinearMap.coe_smul, Finset.sum_apply,
    Pi.smul_apply, Finset.smul_sum, smul_smul, sub_left_inj]
  rw [Finset.sum_comm]
  simp only [mul_comm]

open ColumnCompression in
/-- Unprojected representatives in the common source frame (effective 7.1, 7.2 and 7.4).
The parameterized restoration bound allows the real first column entry to be changed only
after its doubled product has been certified. -/
private theorem localFrame (hm : d.Maximal) (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (D : AdaptedColumn d K) (X Y : HermMat K (D.n + 1)) (hxy : LocalPair D.a D.b X Y) :
    ∃ (l k : ℕ) (V G : Entry l k → A) (u v : Entry l k → ℝ),
      3 ≤ l ∧ k ∈ [1, 2, 4] ∧ TableInput m V (grid h) ∧ (∀ b, ‖G b‖ ≤ basisNorm) ∧
      ((∀ a b, ‖pairError m V a b‖ ≤ tableCost * grid h) →
        ∀ b, ‖G b - V b‖ ≤ tableCost * grid h) ∧
      (∑ a, |u a|) ≤ 231 * ‖X‖ ∧ (∑ b, |v b|) ≤ 231 * ‖Y‖ ∧
      m (D.raw re X) (D.raw re Y) - D.raw re (X * Y) =
        ∑ a, ∑ b, (u a * v b) • ((2⁻¹ : ℝ) • pairError m G a b) := by
  classical
  obtain ⟨l, F, hl, hl', hanchors, hX, hY⟩ := localPresentation D.a D.b D.distinct X Y hxy
  obtain ⟨k, ⟨B⟩⟩ := existsScalarBasis (inferInstance : HermMat.StandardCase K 0)
  have hk : 0 < k ∧ k ≤ 4 := by
    have H := B.size
    simp only [List.mem_cons, List.not_mem_nil, or_false] at H
    omega
  let L := (D.raw re).comp (sandwich F.withLast.matrix)
  let G : Entry l k → A := L ∘ B.entry
  let V := frameRepresentative m hl hk.1 D.link G
  let X' := sandwich F.withLast.matrixᴴ X
  let Y' := sandwich F.withLast.matrixᴴ Y
  have hu : (∑ a, |B.coord X' a|) ≤ 231 * ‖X‖ :=
    (B.sum_abs_coord_le hl' X').trans
      (mul_le_mul_of_nonneg_left (F.withLast.norm_pull_le re hr X) (by norm_num))
  have hv : (∑ b, |B.coord Y' b|) ≤ 231 * ‖Y‖ :=
    (B.sum_abs_coord_le hl' Y').trans
      (mul_le_mul_of_nonneg_left (F.withLast.norm_pull_le re hr Y) (by norm_num))
  have hsum : m (D.raw re X) (D.raw re Y) - D.raw re (X * Y) =
      ∑ a, ∑ b, (B.coord X' a * B.coord Y' b) • ((2⁻¹ : ℝ) • pairError m G a b) := by
    simpa only [L, X', Y', LinearMap.comp_apply, F.withLast.sandwich_mul, hX, hY] using
      basisDefect (m := m) B L X' Y'
  have hexact : ∀ a b, ExactSeed a b → pairError m V a b = 0 :=
    frameRepresentative_exact_seed m d.algebra.comm hl hk.1 hk.2 D.link G
  have hg (b : Entry l k) : ‖G b‖ ≤ basisNorm :=
    raw_contraction_le re hr D _ ((F.withLast.norm_sandwich_le re hr _).trans (B.norm_entry_le b))
  have hword := firstColumnWord D re F hl hanchors B hk.1
  have hV := frameRepresentative_eq m hl hk.1 (D.link : A) G hword
  have hvnorm (b : Entry l k) : ‖V b‖ ≤ basisNorm := by
    change ‖frameRepresentative m hl hk.1 (D.link : A) G b‖ ≤ _
    rw [hV]
    split
    · rw [show ‖(D.link : A)‖ = 1 from D.norm_link]
      norm_num [basisNorm]
    · exact hg b
  have hletter (u : Entry l k) (hu : u.val.2.1.val < l ∨ u.val.1.val = l ∨
      (u.val.1.val = 0 ∧ u.val.2.2.val = 0)) : ‖V u‖ ≤ 2 := by
    change ‖frameRepresentative m hl hk.1 (D.link : A) G u‖ ≤ _
    rw [hV]
    split
    · rw [show ‖(D.link : A)‖ = 1 from D.norm_link]
      norm_num
    · rename_i hnot
      change ‖D.raw re (sandwich F.withLast.matrix (B.entry u))‖ ≤ 2
      by_cases ho : u.val.2.1.val < l
      · rw [raw_framed_block D re F _ (fun i ↦ B.old_last u ho i.castSucc), B.old_last u ho,
          map_zero, zero_smul, add_zero]
        have hp : ‖principalBlockLinear (B.entry u)‖ ≤ ‖B.entry u‖ :=
          norm_restrict_le re hr _ Fin.castSucc (Fin.castSucc_injective _)
        have hn := (F.norm_sandwich_le re hr _).trans (hp.trans (B.norm_entry_le u))
        calc
          _ ≤ 2 * ‖sandwich F.matrix (principalBlockLinear (B.entry u))‖ := D.old_le _
          _ ≤ 2 * 1 := mul_le_mul_of_nonneg_left hn zero_le_two
          _ = 2 := mul_one _
      · have hlast : u.val.2.1.val = l := by have := u.val.2.1.isLt; omega
        have hdiag : u.val.1.val = l := by tauto
        rw [B.last_entry u hdiag, raw_framed_last D re hr F]
        exact partialSum_norm d _
  let p : Fin l := ⟨0, by omega⟩
  have hp (t : Fin D.n) : F.matrix t p = if t = D.a then 1 else 0 := by
    by_cases ht : t = D.a <;> simpa [ht] using hanchors 0 p rfl t
  have hprimitive := primitive_relators D hm re hr F B p rfl hp V hV hexact
  have hrestore := frameRepresentative_restore (C := tableCost * grid h) m hl hk.1 hk.2
    (D.link : A) G
    (firstColumnWord D re F hl hanchors B hk.1)
    (mul_nonneg (by norm_num [tableCost]) (anchorBounds d).nonneg)
  exact ⟨l, k, V, G, B.coord X', B.coord Y', hl, B.size,
    ⟨hvnorm, hletter, hprimitive, hexact⟩, hg, hrestore, hu, hv, hsum⟩

/-- Local matrix-basis estimate before projection (effective 7.1–7.5). In a frame for the
common support, the entries obey the relators of TableInput. After replay and restoration,
expansion of each contraction has at most 231 coefficients of size one. -/
private theorem localRawTable (hm : d.Maximal) (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (D : AdaptedColumn d K) (X Y : HermMat K (D.n + 1)) (hxy : LocalPair D.a D.b X Y) :
    ‖m (D.raw re X) (D.raw re Y) - D.raw re (X * Y)‖ ≤
      231 ^ 2 * certM * grid h * ‖X‖ * ‖Y‖ := by
  obtain ⟨l, k, V, G, u, v, hl, hk, hv, hg, hmove, hux, hvy, hsum⟩ :=
    localFrame d hm re hr D X Y hxy
  have H := anchorBounds d
  have hh : h ≤ 1 := by linarith [H.ambient]
  have hscale : h ≤ grid h := by
    have hc := H.diagonal
    rw [resetParameters.1] at hc
    set_option exponentiation.threshold 312 in
      norm_num [coordinateBound] at hc
    linarith [d.nonneg]
  have replay : Replay m (grid h) l k := by
    by_cases h5 : 5 ≤ l
    · exact replayRestriction h5 hk H.nonneg (replaySmall d.algebra hh hscale (by decide) hk)
    · apply replaySmall d.algebra hh hscale _ hk
      simp
      omega
  have hpair := replay V hv.norm_le (tableSeeds d.algebra hh hscale hl hk hv) hv.exact_seed
  have hrest := restoredTable d.algebra hh H.nonneg hk V G hv.norm_le hg (hmove hpair) hpair
  rw [hsum]
  have hC : 0 ≤ certM * grid h := mul_nonneg (by norm_num [certM, tableCost]) H.nonneg
  calc
    _ ≤ ∑ a, ∑ b, (|u a| * |v b|) * (certM * grid h) := by
      refine (norm_sum_le ..).trans (Finset.sum_le_sum fun a _ ↦ ?_)
      refine (norm_sum_le ..).trans (Finset.sum_le_sum fun b _ ↦ ?_)
      rw [norm_smul, Real.norm_eq_abs, abs_mul]
      gcongr
      exact hrest a b
    _ = (∑ a, |u a|) * (∑ b, |v b|) * (certM * grid h) := by
      simpa only [Finset.sum_mul, Finset.mul_sum] using Finset.sum_comm
    _ ≤ (231 * ‖X‖) * (231 * ‖Y‖) * (certM * grid h) := by
      apply mul_le_mul_of_nonneg_right _ hC
      exact mul_le_mul hux hvy (Finset.sum_nonneg fun _ _ ↦ abs_nonneg _) (by positivity)
    _ = _ := by ring

/-- The four old-image coefficients of a contraction have bounded norm. The principal block
is a compression, and the two old coefficient matrices are obtained by extracting the last
column and multiplying by real matrix units. -/
private theorem sourceColumnCoefficients (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (D : AdaptedColumn d K) (X : HermMat K (D.n + 1)) :
    ∃ (x z a b : d.B D.S) (μ : ℝ), ‖x‖ ≤ 8 * ‖X‖ ∧ ‖z‖ ≤ 20 * ‖X‖ ∧
      ‖a‖ ≤ 20 * ‖X‖ ∧ ‖b‖ ≤ 2 ∧ |μ| ≤ 3 * ‖X‖ ∧
      D.raw re X = columnValue (d.B D.S).subtype x z a b μ (d.p {D.j}) D.link m := by
  let last := Fin.last D.n
  let z := ∑ b ∈ Finset.univ.erase D.a, edgeEntry b D.a (X.val b.castSucc last)
  let a := edgeEntry D.b D.a (X.val D.a.castSucc last)
  let b := edgeEntry (K := K) D.a D.b 1
  obtain ⟨hx, hz, ha, hb, hμ⟩ := columnCoefficientNorms re hr D.a D.b D.distinct X
  have H := anchorBounds d
  have ht : 1 + t h ≤ 2 := by linarith [H.small, H.inclusion]
  have bound (y : HermMat K D.n) : ‖D.α y‖ ≤ 2 * ‖y‖ :=
    (D.incl.norm_le y).trans (mul_le_mul_of_nonneg_right ht (norm_nonneg y))
  refine ⟨D.α (principalBlockLinear X), D.α z, D.α a, D.α b, re (X.val last last),
    ?_, ?_, ?_, ?_, hμ, rawColumnLinear_apply ..⟩
  · exact (bound _).trans (by linarith)
  · exact (bound _).trans (by change 2 * ‖z‖ ≤ _; change ‖z‖ ≤ _ at hz; linarith)
  · exact (bound _).trans (by change 2 * ‖a‖ ≤ _; change ‖a‖ ≤ _ at ha; linarith)
  · exact (bound _).trans (by change 2 * ‖b‖ ≤ _; change ‖b‖ ≤ _ at hb; linarith)

/-- Bounds for projection of the two arguments and their product, before restoring the corner
product (effective 6.2 and 7.5). The same support contains all three source matrices. -/
private theorem localProjectionErrors (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (D : AdaptedColumn d K) (X Y : HermMat K (D.n + 1))
    (hmul : ‖X * Y‖ ≤ ‖X‖ * ‖Y‖) :
    let w := D.map re
    let G := D.raw re
    ‖(w X : A) - G X‖ ≤ 2 * 10 ^ 15 * grid h * ‖X‖ ∧
    ‖(w Y : A) - G Y‖ ≤ 2 * 10 ^ 15 * grid h * ‖Y‖ ∧
    ‖(w (X * Y) : A) - G (X * Y)‖ ≤ 2 * 10 ^ 15 * grid h * ‖X‖ * ‖Y‖ ∧
    ‖w X‖ ≤ 10 ^ 4 * ‖X‖ ∧ ‖w Y‖ ≤ 10 ^ 4 * ‖Y‖ ∧ ‖G X‖ ≤ 10 ^ 4 * ‖X‖ := by
  have H := anchorBounds d
  have hs₀ := H.nonneg
  have bounds (Z : HermMat K (D.n + 1)) :
      ‖D.raw re Z‖ ≤ 8000 * ‖Z‖ ∧ ‖(D.map re Z : A) - D.raw re Z‖ ≤
        2 * 10 ^ 15 * grid h * ‖Z‖ := by
    obtain ⟨x, z, a, b, μ, hx, hz, ha, hb, hμ, he⟩ := sourceColumnCoefficients d re hr D Z
    change ‖D.raw re Z‖ ≤ _ ∧ ‖d.Q _ (D.raw re Z) - D.raw re Z‖ ≤ _
    rw [he]
    exact columnPolynomialProjection d _ _ _ D.oldVertex D.newVertex _ D.norm_link _ _ _ _ _ _
      hx hz ha hb hμ
  have hs : 2 * 10 ^ 15 * grid h ≤ 1 := by
    have hh := d.small
    have hr := resetParameters.1
    -- Exact evaluation of the endpoint uses the headline exponent 1105.
    set_option exponentiation.threshold 1106 in
      norm_num [grid, gridFactor, t, cornerD, modFactor, cornerFactor, hr, coordinateBound,
        workingDefect, workFactor, n2Threshold] at hh ⊢
      linarith
  have normw (Z : HermMat K (D.n + 1)) : ‖D.map re Z‖ ≤ 10 ^ 4 * ‖Z‖ := by
    change ‖(D.map re Z : A)‖ ≤ _
    refine (norm_le_norm_sub_add _ (D.raw re Z)).trans ?_
    grw [(bounds Z).2, (bounds Z).1, hs]
    have hn : 0 ≤ ‖Z‖ := norm_nonneg Z
    linarith only [hn]
  refine ⟨(bounds X).2, (bounds Y).2, ?_, normw X, normw Y, ?_⟩
  · calc
      _ ≤ 2 * 10 ^ 15 * grid h * ‖X * Y‖ := (bounds _).2
      _ ≤ 2 * 10 ^ 15 * grid h * (‖X‖ * ‖Y‖) := by gcongr
      _ = _ := by ring
  · exact (bounds X).1.trans (by gcongr; norm_num)

/-- Restoring both factors, the output and the corner product costs the additive term in
the local constant. -/
private theorem localEstimate (hm : d.Maximal) (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (models : ∀ n, ∃ s, SameModel (HermMat K n) (JBModel s)) :
    ColumnEstimate d K re true localCost := by
  apply columnEstimate_of_bound re hr
  intro D X Y hxy
  have H := anchorBounds d
  have hs₀ := H.nonneg
  obtain ⟨_, coords⟩ := models (D.n + 1)
  obtain ⟨hx, hy, hp, nx, ny, ngx⟩ := localProjectionErrors d re hr D X Y
    ((classicalModelTests coords).1 X Y)
  let w := D.map re
  let G := D.raw re
  have hcor := (cornerAlgebra d (insert D.j D.S) (Finset.insert_nonempty ..)).2.2 (w X) (w Y)
  have he := localRawTable d hm re hr D X Y (hxy rfl)
  have heq : m (w X) (w Y) - m (G X) (G Y) =
      m ((w X : A) - G X) (w Y) + m (G X) ((w Y : A) - G Y) := by
    simp [map_sub]
  have herr : ‖m (w X) (w Y) - m (G X) (G Y)‖ ≤
      (2 * 10 ^ 20) * grid h * ‖X‖ * ‖Y‖ := by
    rw [heq]
    have nyA : ‖(w Y : A)‖ ≤ 10 ^ 4 * ‖Y‖ := ny
    grw [norm_add_le, d.algebra.norm_mul_le, d.algebra.norm_mul_le, H.ambient, hx, hy, nyA, ngx]
    calc
      _ = ((1 + (1 : ℝ) / 100) * (4 * 10 ^ 19)) * grid h * ‖X‖ * ‖Y‖ := by ring
      _ ≤ _ := by
        apply mul_le_mul_of_nonneg_right _ (norm_nonneg Y)
        apply mul_le_mul_of_nonneg_right _ (norm_nonneg X)
        apply mul_le_mul_of_nonneg_right _ hs₀
        norm_num
  change ‖(d.diamond _ (w X) (w Y) : A) - (w (X * Y) : A)‖ ≤ _
  rw [norm_sub_rev] at hp
  grw [norm_sub_le_norm_sub_add_norm_sub _ (m (w X) (w Y)), hcor, H.corner, nx, ny,
    norm_sub_le_norm_sub_add_norm_sub (m (w X) (w Y)) (m (G X) (G Y)), herr,
    norm_sub_le_norm_sub_add_norm_sub (m (G X) (G Y)) (G (X * Y)), he, hp]
  calc
    _ = (231 ^ 2 * certM + (10 ^ 4 : ℝ) ^ 2 / 100 + 2 * 10 ^ 20 + 2 * 10 ^ 15) *
        grid h * ‖X‖ * ‖Y‖ := by ring
    _ ≤ _ := by
      apply mul_le_mul_of_nonneg_right _ (norm_nonneg Y)
      apply mul_le_mul_of_nonneg_right _ (norm_nonneg X)
      apply mul_le_mul_of_nonneg_right _ hs₀
      unfold localCost
      linarith

open ColumnCompression in
omit [∀ n, HermMat.StandardCase K n] [Nontrivial K] in
/-- The old part is the padded principal submatrix. -/
private theorem oldPart {n : ℕ} (X : HermMat K (n + 1)) :
    part X 0 = sandwich (oldFrame K n).matrix (principalBlockLinear X) := by
  apply HermMat.ext
  ext i j
  rw [oldFrame_sandwich]
  induction i using Fin.lastCases <;> induction j using Fin.lastCases <;>
    simp [part, partIndex, Fin.castSucc_ne_last, principalBlockLinear]
  rfl

open ColumnCompression in
omit [Nontrivial K] in
/-- The old block, the last diagonal and the pure column are all contractions of the input. -/
private theorem part_norm {n : ℕ} (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (X : HermMat K (n + 1)) (i : Fin 3) : ‖part X i‖ ≤ ‖X‖ := by
  fin_cases i
  · change ‖part X 0‖ ≤ _
    rw [oldPart]
    exact ((oldFrame K n).norm_sandwich_le re hr _).trans
      (norm_restrict_le re hr _ Fin.castSucc (Fin.castSucc_injective n))
  · let F : Frame K (n + 1) 1 := Frame.coordinates (fun _ ↦ Fin.last n)
        (fun a b _ ↦ Subsingleton.elim a b)
    have he : part X 1 = F.compress X := by
      apply HermMat.ext
      ext i j
      rw [show (F.compress X).val i j = _ from last_compress X i j]
      by_cases hi : i = Fin.last n <;> by_cases hj : j = Fin.last n <;>
        simp [part, partIndex, hi, hj]
    exact he ▸ F.compress_norm_le re hr X
  · have he : part X 2 = across (Fin.last n) X := by
      apply HermMat.ext
      ext i j
      by_cases hi : i = Fin.last n <;> by_cases hj : j = Fin.last n <;>
        simp [part, partIndex, across, hi, hj]
    exact he ▸ norm_across_le re hr _ X

omit [Nontrivial K] [∀ n, HermMat.StandardCase K n] in
/-- Removing the old part leaves a zero principal block. -/
private theorem principal_nonold {n : ℕ} (X : HermMat K (n + 1)) (i : Fin 3) (hi : i ≠ 0) :
    principalBlockLinear (part X i) = 0 := by
  apply HermMat.ext
  ext a b
  change (part X i).val a.castSucc b.castSucc = 0
  simp [part, partIndex, Fin.castSucc_ne_last, Ne.symm hi]

open ColumnCompression in
omit [Nontrivial K] in
/-- Any two matrices with zero old blocks already form one bounded-rank test. -/
private theorem local_nonold (D : AdaptedColumn d K) (X Y : HermMat K (D.n + 1))
    (hX : principalBlockLinear X = 0) (hY : principalBlockLinear Y = 0) :
    LocalPair D.a D.b X Y := by
  obtain ⟨l, F, hl, hu, ha, hb, hv, hw⟩ :=
    movingFrame D.rank_ge D.a D.b D.distinct (columnVector X) (columnVector Y)
  exact F.localPair hl (by omega) _ _ ha hb X Y
    (F.fix_blocks X (by simp [hX]) hv) (F.fix_blocks Y (by simp [hY]) hw)

open ColumnCompression in
/-- The enlarged corner product of the discarded old input with the non-old part
costs at most the step 6.2 allowance on the source unit balls. -/
private theorem discarded_product (D : AdaptedColumn d K) (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    {l : ℕ} (F : Frame K D.n l) (y : HermMat K D.n) (Z : HermMat K (D.n + 1))
    (hy : ‖y‖ ≤ 2) (hZ : ‖Z‖ ≤ 1) (h₀ : principalBlockLinear Z = 0)
    (hyF : y.val * F.matrix = 0) (ha : F.Contains (Pi.single D.a 1))
    (hb : F.Contains (Pi.single D.b 1)) (hv : F.Contains (columnVector Z)) :
    ‖d.diamond _ (D.map re (sandwich (oldFrame K D.n).matrix y)) (D.map re Z)‖ ≤
      6 * 10 ^ 18 * grid h := by
  let U := D.map re (sandwich (oldFrame K D.n).matrix y)
  let W := D.map re Z
  let Y := D.old y
  let G := D.raw re Z
  obtain ⟨px, nx⟩ := project_padded D re y
  change ‖(U : A) - Y‖ ≤ _ at px
  change ‖U‖ ≤ _ at nx
  obtain ⟨pz, _, _, nz, _, _⟩ := localProjectionErrors d re hr D Z 0 (by simp)
  change ‖(W : A) - G‖ ≤ _ at pz
  change ‖W‖ ≤ _ at nz
  have H := anchorBounds d
  have hs := H.nonneg
  have hY := D.old_le y
  change ‖Y‖ ≤ _ at hY
  have hraw := discard_raw D re hr F y Z hy hZ h₀ hyF ha hb hv
  change ‖m Y G‖ ≤ _ at hraw
  change ‖(d.diamond _ U W : A)‖ ≤ _
  grw [norm_le_norm_sub_add _ (m Y G), corner_change D U W Y G, H.corner, px, nx, pz, nz,
    hY, hraw, hy, hZ]
  linarith

open ColumnCompression in
/-- A padded old contraction against a non-old contraction splits into one original
local test and the product with the orthogonal discarded difference. -/
private theorem moving_mixed (D : AdaptedColumn d K) (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (hl : ∀ X Y, LocalPair D.a D.b X Y → D.Bound re localCost X Y)
    (x : HermMat K D.n) (Z : HermMat K (D.n + 1)) (hx : ‖x‖ ≤ 1) (hZ : ‖Z‖ ≤ 1)
    (h₀ : principalBlockLinear Z = 0) :
    let pad := sandwich (oldFrame K D.n).matrix
    ‖d.diamond _ (D.map re (pad x)) (D.map re Z) - D.map re (pad x * Z)‖ ≤
      (localCost + 10 ^ 19) * grid h := by
  let pad := sandwich (oldFrame K D.n).matrix
  obtain ⟨l, F, h₁, h₂, ha, hb, hv, _⟩ :=
    movingFrame D.rank_ge D.a D.b D.distinct (columnVector Z) (columnVector Z)
  obtain ⟨k, G, hk, hk', hinc, hkill⟩ := F.enlargeByImage x
  let x' := G.compress x
  let y := x - x'
  have nx : ‖x'‖ ≤ 1 := (G.compress_norm_le re hr x).trans hx
  have ny : ‖y‖ ≤ 2 := (norm_sub_le x x').trans (by linarith)
  have he : pad x = pad x' + pad y := by simp [y, map_sub]
  have hz : pad y * Z = 0 := F.discard_product y hkill Z h₀ hv
  have hs := (anchorBounds d).nonneg
  have hn : ‖pad x'‖ ≤ 1 := ((oldFrame K D.n).norm_sandwich_le re hr _).trans nx
  have hC : 0 ≤ localCost := by norm_num [localCost, certM, tableCost]
  have hloc := hl (pad x') Z (G.localPair (by omega) (by omega) _ _ (hinc _ ha) (hinc _ hb)
    _ Z (G.fix_padded_compression x) (G.fix_blocks Z (by simp [h₀]) (hinc _ hv)))
  change ‖d.diamond _ (D.map re (pad x')) (D.map re Z) - D.map re (pad x' * Z)‖ ≤ _ at hloc
  have hlimit : localCost * grid h * ‖pad x'‖ * ‖Z‖ ≤ localCost * grid h := by
    grw [hn, hZ]
    simp
  have hdiscard := discarded_product d D re hr F y Z ny hZ h₀ hkill ha hb hv
  change ‖d.diamond _ (D.map re (pad y)) (D.map re Z)‖ ≤ _ at hdiscard
  change ‖d.diamond _ (D.map re (pad x)) (D.map re Z) - D.map re (pad x * Z)‖ ≤ _
  rw [he, map_add, map_add, LinearMap.add_apply, add_mul, hz, add_zero, add_sub_right_comm]
  exact (norm_add_le ..).trans ((add_le_add (hloc.trans hlimit) hdiscard).trans (by nlinarith))

open ColumnCompression in
/-- Each pair of parts of unit-ball inputs is either old-old, moving old-column, or
contained in the rank-five frame for two non-old inputs. -/
private theorem moving_unit (D : AdaptedColumn d K) (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (hl : ∀ X Y, LocalPair D.a D.b X Y → D.Bound re localCost X Y)
    (X Y : HermMat K (D.n + 1)) (hX : ‖X‖ ≤ 1) (hY : ‖Y‖ ≤ 1) (i j : Fin 3) :
    ‖d.diamond _ (D.map re (part X i)) (D.map re (part Y j)) -
      D.map re (part X i * part Y j)‖ ≤ (localCost + 10 ^ 19) * grid h := by
  have H := anchorBounds d
  have hs := H.nonneg
  have hC : 0 ≤ localCost := by norm_num [localCost, certM, tableCost]
  have nx := (part_norm re hr X i).trans hX
  have ny := (part_norm re hr Y j).trans hY
  have pr (Z : HermMat K (D.n + 1)) (hz : ‖Z‖ ≤ 1) : ‖principalBlockLinear Z‖ ≤ 1 :=
    (norm_restrict_le re hr Z Fin.castSucc (Fin.castSucc_injective D.n)).trans hz
  by_cases hi : i = 0 <;> by_cases hj : j = 0
  · subst i j
    rw [oldPart X, oldPart Y]
    exact (padded_product_bound D re _ _ (pr X hX) (pr Y hY)).trans
      (mul_le_mul_of_nonneg_right (by linarith) hs)
  · subst i
    rw [oldPart]
    exact moving_mixed d D re hr hl _ _ (pr X hX) ny (principal_nonold _ _ hj)
  · subst j
    rw [(cornerAlgebra d _ (Finset.insert_nonempty D.j D.S)).1.comm, mul_comm, oldPart Y]
    exact moving_mixed d D re hr hl _ _ (pr Y hY) nx (principal_nonold _ _ hi)
  · have H := hl (part X i) (part Y j) (local_nonold d D _ _ (principal_nonold _ _ hi)
        (principal_nonold _ _ hj))
    apply H.trans
    change localCost * grid h * ‖part X i‖ * ‖part Y j‖ ≤ _
    grw [nx, ny]
    simp
    nlinarith

/-- Estimate for one pair of parts in the moving-compression argument. For an old part against
a column, compress to the two anchors and the column vector, enlarge by the image of this span
under the old part, and charge the product with the discarded orthogonal compression.
Two columns are already contained in a single local test. -/
private theorem movingPair (hm : d.Maximal) (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (D : AdaptedColumn d K) (hn : 10 < D.n)
    (hl : ∀ X Y, LocalPair D.a D.b X Y → D.Bound re localCost X Y)
    (X Y : HermMat K (D.n + 1)) (i j : Fin 3) :
    ‖d.diamond _ (D.map re (part X i)) (D.map re (part Y j)) -
      D.map re (part X i * part Y j)‖ ≤ (localCost + 10 ^ 19) * grid h * ‖X‖ * ‖Y‖ := by
  -- Maximality enters through the supplied local tests. The reduction also applies at small rank.
  have _ := hm
  have _ := hn
  let unit (Z : HermMat K (D.n + 1)) := NormedSpace.normalize Z
  have nunit (Z : HermMat K (D.n + 1)) : ‖unit Z‖ ≤ 1 := by
    by_cases hz : Z = 0
    · simp [unit, hz]
    · exact (NormedSpace.norm_normalize hz).le
  have splitPart (Z : HermMat K (D.n + 1)) (k : Fin 3) :
      part Z k = ‖Z‖ • part (unit Z) k := by
    conv_lhs => rw [← NormedSpace.norm_smul_normalize Z]
    apply HermMat.ext
    ext a b
    change (if partIndex a b = k then ‖Z‖ • (unit Z).val a b else 0) =
      ‖Z‖ • (if partIndex a b = k then (unit Z).val a b else 0)
    split <;> simp
  have H := moving_unit d D re hr hl (unit X) (unit Y) (nunit X) (nunit Y) i j
  rw [splitPart X i, splitPart Y j, smul_mul_assoc, mul_smul_comm]
  simp only [map_smul, LinearMap.smul_apply]
  rw [smul_comm ‖Y‖ ‖X‖]
  simp only [← smul_sub, norm_smul,
    Real.norm_of_nonneg (norm_nonneg _)]
  grw [H]
  exact le_of_eq (by ring)

/-- Large-rank moving compression estimate (effective 6.2). Compress to the span of the two
anchors and the column vectors, then enlarge by its image under the old test matrix.
The product with the discarded old part has zero source value. -/
private theorem discardedColumn (hm : d.Maximal) (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (D : AdaptedColumn d K) (hn : 10 < D.n)
    (hl : ∀ X Y, LocalPair D.a D.b X Y → D.Bound re localCost X Y)
    (X Y : HermMat K (D.n + 1)) :
    D.Bound re (9 * localCost + 10 ^ 20) X Y := by
  let w := D.map re
  let C := d.diamond (insert D.j D.S)
  have heq : C (w X) (w Y) - w (X * Y) =
      ∑ i, ∑ j, (C (w (part X i)) (w (part Y j)) - w (part X i * part Y j)) := by
    simp [Finset.sum_sub_distrib, ← map_sum, ← LinearMap.sum_apply, sum_part, sum_part_mul]
  change ‖C (w X) (w Y) - w (X * Y)‖ ≤ _
  rw [heq]
  calc
    _ ≤ ∑ _i : Fin 3, ∑ _j : Fin 3, (localCost + 10 ^ 19) * grid h * ‖X‖ * ‖Y‖ := by
      exact (norm_sum_le ..).trans (Finset.sum_le_sum fun i _ ↦
        (norm_sum_le ..).trans (Finset.sum_le_sum fun j _ ↦ movingPair d hm re hr D hn hl X Y i j))
    _ ≤ _ := by
      simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, Nat.cast_ofNat]
      calc
        _ = (9 * localCost + 9 * 10 ^ 19) * grid h * ‖X‖ * ‖Y‖ := by ring
        _ ≤ _ := by
          apply mul_le_mul_of_nonneg_right _ (norm_nonneg Y)
          apply mul_le_mul_of_nonneg_right _ (norm_nonneg X)
          apply mul_le_mul_of_nonneg_right _ (anchorBounds d).nonneg
          linarith

/-- Convert the local test and the large-rank discard estimate to the whole-column coefficient. -/
private theorem globalEstimate (hm : d.Maximal) (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (hl : ColumnEstimate d K re true localCost) : ColumnEstimate d K re false columnFactor := by
  apply columnEstimate_of_bound re hr
  intro D X Y _
  have small (X Y : HermMat K (D.n + 1)) (hxy : LocalPair D.a D.b X Y) :=
    bound_of_columnEstimate hl D X Y (fun _ ↦ hxy)
  have hs := (anchorBounds d).nonneg
  by_cases hn : D.n ≤ 10
  · apply (small X Y (D.localPair_of_rank_le hn ..)).trans
    gcongr
    norm_num [localCost, columnFactor, certM, tableCost]
  · apply (discardedColumn d hm re hr D (lt_of_not_ge hn) small X Y).trans
    gcongr
    norm_num [localCost, columnFactor, certM, tableCost]

end Classical

/-- Projection of the certified table and expansion in at most 231 entries
(t2-effective 7.1 and 7.5). -/
theorem localColumnProduct (hm : d.Maximal) :
    ColumnEstimate d ℝ LinearMap.id true localCost ∧
    ColumnEstimate d ℂ Complex.reCLM.toLinearMap true localCost ∧
    ColumnEstimate d ℍ[ℝ] (QuaternionAlgebra.reₗ (-1) 0 (-1)) true localCost := by
  exact ⟨localEstimate d hm _ rfl (fun n ↦ ⟨_, (matrixModelCoords n).1⟩),
    localEstimate d hm _ rfl (fun n ↦ ⟨_, (matrixModelCoords n).2.1⟩),
    localEstimate d hm _ rfl (fun n ↦ ⟨_, (matrixModelCoords n).2.2.1⟩)⟩

/-- Remove the discarded old compression and sum the nine terms for old part, diagonal and
column (t2-effective 6.2). Applies to the same formula before and after the restriction. -/
theorem columnProduct (hm : d.Maximal) :
    ColumnEstimate d ℝ LinearMap.id false columnFactor ∧
    ColumnEstimate d ℂ Complex.reCLM.toLinearMap false columnFactor ∧
    ColumnEstimate d ℍ[ℝ] (QuaternionAlgebra.reₗ (-1) 0 (-1)) false columnFactor := by
  obtain ⟨hr, hc, hq⟩ := localColumnProduct d hm
  exact ⟨globalEstimate d hm _ rfl hr, globalEstimate d hm _ rfl hc, globalEstimate d hm _ rfl hq⟩

end AlmostIdempotent.N2
