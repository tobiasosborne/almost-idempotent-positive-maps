/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.BlockTypes

/-!
# Reassembling the six entries of a triangle

The six individual coordinates have source norm at most four on the unit ball,
and their target images have norm at most eight. Each pair of coordinates
contributes one summand to the ambient multiplication error.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]
variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- Six coordinate maps in the classified triangle model and the individual table tests
(t2-effective 3.1 and 5.2). -/
private theorem triangleComponentTests (hm : d.Maximal) (S : Finset (Fin r)) (hc : Clique d S)
    (hs : S.card = 3) {i j : Fin r} (hi : i ∈ S) (hj : j ∈ S) (hne : i ≠ j) :
    let J := JBModel (matrixSpec (d.mixedDim {i} {j}) 3)
    ∃ (G : J →ₗ[ℝ] A) (C : Fin 6 → Module.End ℝ J),
      let w := (d.Q S).rangeRestrict.comp G
      w 1 = d.unit S ∧ (∀ x, ∑ u, C u x = x) ∧
      (∀ u x, ‖G (C u x)‖ ≤ 8 * ‖x‖) ∧
      (∀ u x, ‖(w (C u x) : A) - G (C u x)‖ ≤ 8 * grid h * ‖x‖) ∧
      (∀ u v x y, ‖m (G (C u x)) (G (C v y)) - G (C u x * C v y)‖ ≤
        160 * triangle h * ‖x‖ * ‖y‖) ∧ ∀ x, ‖x‖ = 1 → 1 / 5000 ≤ ‖w x‖ := by
  sorry

/-- The diagonal and three Euclidean edge coordinates of the triangle, before the
ambient product is replaced with the corner product (t2-effective 5.2).
Here `G` is the sum of the six coordinate maps and `w` its projection to the corner. -/
theorem tripleAmbientCoordinates (hm : d.Maximal) (S : Finset (Fin r)) (hc : Clique d S)
    (hs : S.card = 3) {i j : Fin r} (hi : i ∈ S) (hj : j ∈ S) (hne : i ≠ j) :
    let J := JBModel (matrixSpec (d.mixedDim {i} {j}) 3)
    ∃ G : J →ₗ[ℝ] A,
      let w := (d.Q S).rangeRestrict.comp G
      w 1 = d.unit S ∧
      (∀ x, ‖G x‖ ≤ 48 * ‖x‖) ∧ (∀ x, ‖(w x : A) - G x‖ ≤ 48 * grid h * ‖x‖) ∧
      (∀ x y, ‖m (G x) (G y) - G (x * y)‖ ≤ 5760 * triangle h * ‖x‖ * ‖y‖) ∧
      ∀ x, ‖x‖ = 1 → 1 / 5000 ≤ ‖w x‖ := by
  classical
  let J := JBModel (matrixSpec (d.mixedDim {i} {j}) 3)
  obtain ⟨G, C, hu, sumC, normC, moveC, pairC, lower⟩ :=
    triangleComponentTests d hm S hc hs hi hj hne
  let w := (d.Q S).comp G
  have sumMap (F : J →ₗ[ℝ] A) (x : J) : ∑ u, F (C u x) = F x := by rw [← map_sum, sumC]
  have six (f : Fin 6 → A) (c : ℝ) (H : ∀ j, ‖f j‖ ≤ c) : ‖∑ j, f j‖ ≤ 6 * c := by
    simpa using norm_sum_le_of_le Finset.univ (fun j _ ↦ H j)
  refine ⟨G, hu, fun x ↦ ?_, fun x ↦ ?_, fun x y ↦ ?_, lower⟩
  · rw [← sumMap G x]
    exact (six _ _ (fun j ↦ normC j x)).trans_eq (by ring)
  · change ‖(w - G) x‖ ≤ _
    rw [← sumMap (w - G) x]
    exact (six _ _ (fun j ↦ moveC j x)).trans_eq (by ring)
  · cases subsingleton_or_nontrivial J with
    | inl h => simp [Subsingleton.elim x 0, Subsingleton.elim (0 * y) 0]
    | inr hn =>
      obtain ⟨μ, hμ, _⟩ := modelProduct (matrixSpec (d.mixedDim {i} {j}) 3)
      let E := (m.compl₁₂ G G) - μ.compr₂ G
      have expand : ∑ u, ∑ v, E (C u x) (C v y) = E x y := by
        simp_rw [← map_sum, sumC]
        rw [← LinearMap.sum_apply, ← map_sum, sumC]
      change ‖m (G x) (G y) - G (x * y)‖ ≤ _
      rw [← hμ]
      change ‖E x y‖ ≤ _
      rw [← expand]
      have entry (u v) : ‖E (C u x) (C v y)‖ ≤ 160 * triangle h * ‖x‖ * ‖y‖ := by
        change ‖m (G (C u x)) (G (C v y)) - G (μ (C u x) (C v y))‖ ≤ _
        rw [hμ]
        exact pairC u v x y
      exact (six _ _ (fun u ↦ six _ _ (entry u))).trans_eq (by ring)

end AlmostIdempotent.N2
