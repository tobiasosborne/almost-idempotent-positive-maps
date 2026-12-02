/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.InitialBlocks.EdgePairs

/-!
# Multiplicative defect of a pair of components

## Implementation notes

Diagonal entries use only indicator multiplication and the grid multiplier identities. Taking
the two source coordinate bounds after the pure table tests gives the factor 160.
-/

@[expose] public section

namespace AlmostIdempotent.N2.TriangleFrame

open ApproxHurwitz TriangleMatrix

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} {d : Diagonal m e h r}
variable {I : Fin 3 ↪ Fin r} {n : ℕ} (T : TriangleFrame d I n)
variable {K : Type} [NonAssocRing K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
variable [HermMat.StandardCase K 3] (F : TriangleCoefficients T.P K)

/-- Unit diagonal inputs contribute at most the diagonal inclusion defect. -/
private theorem two_atoms (i j : Fin 3) : ‖T.defect F (diag K i) (diag K j)‖ ≤ 10 * triangle h := by
  obtain ⟨_, hd, _⟩ := T.ambient_values F
  have H := (Links.gridBounds d).2.1
  have h₀ := d.distortion_nonneg
  have hs : resetBound * h ≤ 10 * triangle h := by
    unfold triangle polarFactor tensorError tensorFactor edgeError edgeFactor
    linarith
  change ‖m (T.ambientMap F _) (T.ambientMap F _) - T.ambientMap F (_ * _)‖ ≤ _
  rw [hd, hd, diag_mul]
  by_cases hij : i = j
  · subst j
    simpa [hd] using (d.residual_le {I i}).trans hs
  · simpa [hij] using (Links.disjointAtoms d _ _ (blocks_disjoint I hij)).trans hs

/-- A diagonal multiplier selects half an incident edge and annihilates the opposite edge. -/
private theorem atom_edge (i s : Fin 3) (a : V n) :
    ‖T.defect F (diag K i) (T.pureEdge F s a)‖ ≤ 10 * triangle h * ‖a‖ := by
  obtain ⟨_, hd, he⟩ := T.ambient_values F
  let x := T.chart s a
  have hdis := blocks_disjoint I (row_ne_col s)
  have h₀ := d.nonneg.trans (Links.gridBounds d).1
  have bound : grid h * ‖x‖ ≤ 10 * triangle h * ‖a‖ := by
    have H := mul_le_mul_of_nonneg_left (T.chart_norm s a).2 h₀
    change grid h * ‖x‖ ≤ _ at H
    have H' := mul_nonneg h₀ (norm_nonneg a)
    unfold triangle polarFactor tensorError tensorFactor edgeError edgeFactor
    linarith
  change ‖m (T.ambientMap F _) (T.ambientMap F (edge K _ _ (F.coord a))) -
    T.ambientMap F (diag K i * edge K _ _ (F.coord a))‖ ≤ _
  rw [hd, he, diag_edge _ _ _ (row_ne_col s)]
  obtain ⟨hl, hr, _⟩ := Links.mixedAction d _ _ ∅ hdis (by simp) (by simp) x
  by_cases hij : i = row s ∨ i = col s
  · rw [ite_eq_left hij, map_smul, he]
    change ‖m (d.p {I i}) (x : A) - (2⁻¹ : ℝ) • (x : A)‖ ≤ _
    rw [← one_div]
    rcases hij with rfl | rfl
    · exact hl.trans bound
    · exact hr.trans bound
  · rw [ite_eq_right hij, map_zero, sub_zero]
    exact ((Links.mixedAction d _ _ {I i} hdis
      (blocks_disjoint I (fun h ↦ hij (Or.inl h.symm)))
      (blocks_disjoint I (fun h ↦ hij (Or.inr h.symm))) x).2.2).trans bound

/-- The uniform pairwise estimate for all thirty-six component pairs. -/
theorem component_pair [Nontrivial K] (hm : d.Maximal) (u v : Fin 6) (x y : HermMat K 3) :
    ‖T.defect F (pieces F u x) (pieces F v y)‖ ≤ 160 * triangle h * ‖x‖ * ‖y‖ := by
  have ht : 0 ≤ triangle h :=
    mul_nonneg (by norm_num [polarFactor]) (tensorSmall d.nonneg d.small).1
  have scale {a b : ℝ} (ha : a ≤ 4 * ‖x‖) (hb : b ≤ 4 * ‖y‖) (hb₀ : 0 ≤ b) :
      10 * triangle h * a * b ≤ 160 * triangle h * ‖x‖ * ‖y‖ := by
    calc
      _ ≤ 10 * triangle h * (4 * ‖x‖) * (4 * ‖y‖) := by gcongr
      _ = _ := by ring
  rcases T.piece_cases F u x with ⟨i, a, hx, _, ha⟩ | ⟨s, a, hx, _, ha⟩ <;>
    rcases T.piece_cases F v y with ⟨j, b, hy, _, hb⟩ | ⟨t, b, hy, _, hb⟩ <;> rw [hx, hy]
  · simp only [map_smul, LinearMap.smul_apply, norm_smul]
    apply le_trans _ (scale ha hb (norm_nonneg b))
    calc
      _ ≤ ‖b‖ * (‖a‖ * (10 * triangle h)) := by gcongr; exact T.two_atoms F i j
      _ = _ := by ring
  · change ‖T.defect F (a • diag K i) (T.pureEdge F t b)‖ ≤ _
    rw [map_smul, LinearMap.smul_apply, norm_smul]
    exact ((mul_le_mul_of_nonneg_left (T.atom_edge F i t b) (norm_nonneg a)).trans_eq
      (by ring)).trans (scale ha hb (norm_nonneg b))
  · change ‖T.defect F (T.pureEdge F s a) (b • diag K j)‖ ≤ _
    rw [T.defect_comm, map_smul, LinearMap.smul_apply, norm_smul]
    exact ((mul_le_mul_of_nonneg_left (T.atom_edge F j s a) (norm_nonneg b)).trans_eq
      (by ring)).trans (scale ha hb (norm_nonneg b))
  · exact (T.edge_pair F hm s t a b).trans (scale ha hb (norm_nonneg b))

end AlmostIdempotent.N2.TriangleFrame
