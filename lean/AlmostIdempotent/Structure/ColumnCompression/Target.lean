/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression.Adapted
public import AlmostIdempotent.Structure.Anchor.Estimates

/-!
# Ambient product estimates at the two anchors

## Implementation notes

All old matrices enter through the particular old bijection in the column data. First
compare its product in the old corner with the ambient product. The grid bounds apply to its
full range and to the chosen mixed vector.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} {d : Diagonal m e h r}
variable {K : Type} [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
variable [∀ n, HermMat.StandardCase K n] (D : AdaptedColumn d K)

attribute [local instance 2000] NormedAddCommGroup.toNorm

/-- The prescribed old map with the corner regarded as an ambient subspace. -/
noncomputable abbrev AdaptedColumn.old := (d.B D.S).subtype.comp D.α.toLinearMap

/-- The old inclusion has norm at most two. -/
theorem AdaptedColumn.old_le (x : HermMat K D.n) : ‖D.old x‖ ≤ 2 * ‖x‖ := by
  have H := anchorBounds d
  exact (D.incl.norm_le x).trans (mul_le_mul_of_nonneg_right
    (by linarith [H.small, H.inclusion]) (norm_nonneg x))

/-- The old reset is multiplicative in the ambient product to grid accuracy. -/
theorem AdaptedColumn.old_product (x y : HermMat K D.n) :
    ‖m (D.old x) (D.old y) - D.old (x * y)‖ ≤ grid h * ‖x‖ * ‖y‖ := by
  have H := anchorBounds d
  have hs := H.nonneg
  let z := d.diamond D.S (D.α x) (D.α y)
  have hc := (cornerAlgebra d D.S ⟨_, D.oldVertex⟩).2.2 (D.α x) (D.α y)
  rw [norm_sub_rev] at hc
  change ‖m (D.old x) (D.old y) - (z : A)‖ ≤ _ at hc
  have hA : ‖D.α x‖ ≤ 2 * ‖x‖ := D.old_le x
  have hB : ‖D.α y‖ ≤ 2 * ‖y‖ := D.old_le y
  have hxy : ‖(z : A) - D.old (x * y)‖ ≤ t h * ‖x‖ * ‖y‖ := D.incl.map_mul x y
  grw [norm_sub_le_norm_sub_add_norm_sub _ (z : A) _, hc, hxy, H.corner, hA, hB, H.inclusion]
  nlinarith [mul_nonneg (mul_nonneg H.nonneg (norm_nonneg x)) (norm_nonneg y)]

/-- The new diagonal nearly annihilates the image of the whole old block. -/
theorem AdaptedColumn.old_new (x : HermMat K D.n) :
    ‖m (D.old x) (d.p {D.j})‖ ≤ 440 * grid h * ‖x‖ := by
  have H := anchorBounds d
  have hs := H.nonneg
  have hdis : Disjoint D.S {D.j} := by simpa using D.newVertex
  let q := d.unit {D.j}
  have hq : (q : A) = d.p {D.j} := (cornerProjection d _).2.1
  have hz : ‖q‖ ≤ 2 := by change ‖(q : A)‖ ≤ 2; rw [hq]; exact partialSum_norm d _
  have hx : ‖D.α x‖ ≤ 2 * ‖x‖ := D.old_le x
  have hh := crossProduct d D.S {D.j} hdis (D.α x) q
  rw [hq, crossBound] at hh
  refine hh.trans ?_
  calc
    _ ≤ 110 * grid h * (2 * ‖x‖) * 2 := by gcongr
    _ = _ := by ring

/-- The chosen unit mixed vector squares to the two target diagonal representatives within
the primitive relator bound. -/
theorem AdaptedColumn.link_square (hm : d.Maximal) :
    ‖m D.link D.link - (D.old (diagonalEntry D.a) + d.p {D.j})‖ ≤ relatorBound * grid h := by
  have hij : D.i ≠ D.j := fun h ↦ D.newVertex (h ▸ D.oldVertex)
  obtain ⟨_, _, hs⟩ := edgeForm d hm D.i D.j hij
  have hh := (hs D.link).2.2
  rw [D.norm_link, one_pow, one_smul, mul_one, edgeError, edgeFactor] at hh
  have he : ‖d.p {D.i} + d.p {D.j} - (D.old (diagonalEntry D.a) + d.p {D.j})‖ ≤
      anchorMove * grid h := by simpa [norm_sub_rev (d.p {D.i})] using D.anchor
  grw [norm_sub_le_norm_sub_add_norm_sub _ (d.p {D.i} + d.p {D.j}) _, hh, he]
  unfold anchorMove relatorBound
  linarith [(anchorBounds d).nonneg]

/-- At the two incident diagonal representatives the link has multiplier eigenvalue one half. -/
theorem AdaptedColumn.link_half :
    ‖m (D.old (diagonalEntry D.a)) D.link - (1 / 2 : ℝ) • (D.link : A)‖ ≤ relatorBound * grid h ∧
    ‖m (d.p {D.j}) D.link - (1 / 2 : ℝ) • (D.link : A)‖ ≤ grid h := by
  have hij : D.i ≠ D.j := fun h ↦ D.newVertex (h ▸ D.oldVertex)
  obtain ⟨hp, hq, _⟩ := Links.mixedAction d {D.i} {D.j} ∅ (by simpa) (by simp) (by simp) D.link
  rw [D.norm_link, mul_one] at hp hq
  refine ⟨?_, hq⟩
  have hd : m (D.old (diagonalEntry D.a)) D.link - m (d.p {D.i}) D.link =
      m (D.old (diagonalEntry D.a) - d.p {D.i}) D.link := by simp
  have H := anchorBounds d
  have hs := H.nonneg
  have hh := d.nonneg
  have hmove : 0 ≤ anchorMove := by norm_num [anchorMove]
  have hn : ‖(D.link : A)‖ = 1 := D.norm_link
  have ha : ‖D.old (diagonalEntry D.a) - d.p {D.i}‖ ≤ anchorMove * grid h := D.anchor
  grw [norm_sub_le_norm_sub_add_norm_sub _ (m (d.p {D.i}) D.link) _, hd, d.algebra.norm_mul_le,
    ha, hn, H.ambient, hp]
  unfold relatorBound anchorMove
  linarith [H.nonneg]

end AlmostIdempotent.N2
