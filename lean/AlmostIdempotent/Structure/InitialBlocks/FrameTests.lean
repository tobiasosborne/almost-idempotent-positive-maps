/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.InitialBlocks.ComponentPairs

/-!
# The six quantitative tests in a classified frame

## Implementation notes

For the lower test, select the largest source component. The componentwise lower bound
and the identity decomposition make its target norm at least one twelfth.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open ApproxHurwitz TriangleMatrix

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

/-- Componentwise bounds needed to reassemble the rank-three corner. -/
def TriangleTests (S : Finset (Fin r)) (J : Type*) [NormedAddCommGroup J] [NormedSpace ℝ J]
    [One J] [Mul J] : Prop :=
  ∃ (G : J →ₗ[ℝ] A) (C : Fin 6 → Module.End ℝ J),
    let w := (d.Q S).rangeRestrict.comp G
    w 1 = d.unit S ∧ (∀ x, ∑ u, C u x = x) ∧
    (∀ u x, ‖G (C u x)‖ ≤ 8 * ‖x‖) ∧
    (∀ u x, ‖(w (C u x) : A) - G (C u x)‖ ≤ 8 * grid h * ‖x‖) ∧
    (∀ u v x y, ‖m (G (C u x)) (G (C v y)) - G (C u x * C v y)‖ ≤
      160 * triangle h * ‖x‖ * ‖y‖) ∧ ∀ x, ‖x‖ = 1 → 1 / 5000 ≤ ‖w x‖

variable {d}

/-- All tests transfer along a unital isometric algebra equivalence. -/
theorem TriangleTests.transport {S : Finset (Fin r)} {J K : Type*}
    [NormedAddCommGroup J] [NormedSpace ℝ J] [One J] [Mul J]
    [NormedAddCommGroup K] [NormedSpace ℝ K] [One K] [Mul K]
    (H : TriangleTests d S J) (M : SameModel J K) : TriangleTests d S K := by
  obtain ⟨G, C, hu, sumC, normC, moveC, pairC, low⟩ := H
  obtain ⟨f, h₁, hm⟩ := M
  let G' := G.comp f.symm.toLinearEquiv.toLinearMap
  let C' (j) := (f.toLinearEquiv.toLinearMap.comp (C j)).comp f.symm.toLinearEquiv.toLinearMap
  have eq (j x) : G' (C' j x) = G (C j (f.symm x)) := by simp [G', C']
  refine ⟨G', C', ?_, fun x ↦ ?_, fun u x ↦ ?_, fun u x ↦ ?_, fun u v x y ↦ ?_, fun x hx ↦ ?_⟩
  · change (d.Q S).rangeRestrict (G (f.symm 1)) = _
    rwa [← h₁, f.symm_apply_apply]
  · change ∑ j, f (C j (f.symm x)) = x
    rw [← map_sum, sumC, f.apply_symm_apply]
  · simpa only [eq, f.symm.norm_map] using normC u (f.symm x)
  · change ‖d.Q S (G' (C' u x)) - G' (C' u x)‖ ≤ _
    rw [eq]
    rw [← f.symm.norm_map x]
    exact moveC u (f.symm x)
  · change ‖m (G' (C' u x)) (G' (C' v y)) - G (f.symm (f _ * f _))‖ ≤ _
    rw [eq, eq, ← hm, f.symm_apply_apply]
    rw [← f.symm.norm_map x, ← f.symm.norm_map y]
    exact pairC u v (f.symm x) (f.symm y)
  · exact low _ (f.symm.norm_map x |>.trans hx)

variable {I : Fin 3 ↪ Fin r} {n : ℕ} (T : TriangleFrame d I n)
variable {K : Type} [NonAssocRing K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
variable [HermMat.StandardCase K 3] [Nontrivial K] (F : TriangleCoefficients T.P K)

include F in
/-- The classified Hermitian triangle satisfies the six tests in its actual corner. -/
theorem TriangleFrame.tests (hm : d.Maximal) :
    TriangleTests d (Finset.univ.biUnion fun i ↦ {I i}) (JBModel (matrixSpec n 3)) := by
  apply TriangleTests.transport (J := HermMat K 3) _ F.model
  let b := fun i ↦ ({I i} : Finset (Fin r))
  let G := T.ambientMap F
  let S := Finset.univ.biUnion b
  have hb := TriangleFrame.blocks_disjoint I
  have hs := d.nonneg.trans (Links.gridBounds d).1
  refine ⟨G, pieces F, ?_, sum_pieces F, fun u x ↦ (T.ambient_piece F u x).2.1, ?_,
    fun u v x y ↦ T.component_pair F hm u v x y, ?_⟩
  · change (d.Q S).rangeRestrict (T.ambientMap F 1) = _
    rw [(T.ambient_values F).1]
    rfl
  · intro u x
    let y := G (pieces F u x)
    change ‖d.Q S y - y‖ ≤ 8 * grid h * ‖x‖
    have H := T.ambient_piece F u x
    exact (TriangleGrid.move d b hb u y H.1).trans
      ((mul_le_mul_of_nonneg_left H.2.1 hs).trans_eq (by ring))
  · intro x hx
    let y (u : Fin 6) := G (pieces F u x)
    obtain ⟨u, _, hu⟩ := Finset.exists_max_image Finset.univ (fun j ↦ ‖pieces F j x‖)
      Finset.univ_nonempty
    have H := norm_sum_le_of_le Finset.univ hu
    have hmax : 1 ≤ 6 * ‖pieces F u x‖ := by
      simpa [sum_pieces, hx] using H
    have hbig : 1 / 12 ≤ ‖y u‖ := by
      have hy : ‖pieces F u x‖ ≤ 2 * ‖y u‖ := (T.ambient_piece F u x).2.2
      linarith
    have hsum : G x = ∑ j, y j := by simp [y, ← map_sum, sum_pieces]
    change 1 / 5000 ≤ ‖d.Q S (G x)‖
    rw [hsum]
    exact TriangleGrid.sum_lower d b hb y (fun j ↦ (T.ambient_piece F j x).1)
      (fun j ↦ by
        have hx' : ‖x‖ = 1 := hx
        simpa [y, G, hx'] using (T.ambient_piece F j x).2.1) u hbig

end AlmostIdempotent.N2
