/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.BlockTypes
public import AlmostIdempotent.Structure.InitialBlocks.FrameTests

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
    TriangleTests d S (JBModel (matrixSpec (d.mixedDim {i} {j}) 3)) := by
  classical
  have hex : ¬ S ⊆ {i, j} := fun H ↦ by
    have := (Finset.card_le_card H).trans Finset.card_le_two
    omega
  obtain ⟨k, hk, hk'⟩ := Finset.not_subset.mp hex
  simp only [Finset.mem_insert, Finset.mem_singleton, not_or] at hk'
  let I : Fin 3 ↪ Fin r :=
    ⟨![i, j, k], by
      intro a b hab
      fin_cases a <;> fin_cases b <;> simp_all⟩
  have eqS : Finset.univ.biUnion (fun a ↦ ({I a} : Finset (Fin r))) = S := by
    have heq : Finset.univ.biUnion (fun a ↦ ({I a} : Finset (Fin r))) = {i, j, k} := by
      ext l
      simp [Fin.exists_fin_succ]
      rfl
    rw [heq]
    apply Finset.eq_of_subset_of_card_le _ (by simp [hs, hne, Ne.symm hk'.1, Ne.symm hk'.2])
    intro a ha
    simp only [Finset.mem_insert, Finset.mem_singleton] at ha
    rcases ha with rfl | rfl | rfl <;> assumption
  let n := d.mixedDim {i} {j}
  have hn := triangleDimensions d hm S hc hs.ge hi hj hne
  obtain ⟨_, h₁, h₂⟩ := triangleClosure d hm i j k hne (Ne.symm hk'.2) (Ne.symm hk'.1)
    (hc i hi j hj) (hc j hj k hk)
  obtain ⟨f, g, v, P, u, af, ag, av, hu, hl, hr, hP, near⟩ :=
    existsUnitalTriangle d hm hne (Ne.symm hk'.2) (Ne.symm hk'.1) hn rfl h₁.symm (h₁.trans h₂).symm
  let T : TriangleFrame d I n := ⟨f, g, v, af, ag, av, P, hP, near⟩
  rw [← eqS]
  let : Nontrivial Octonion := ⟨⟨0, 1, fun h ↦
    zero_ne_one (α := ℝ) (congrArg (fun z : Octonion ↦ z.fst.re) h)⟩⟩
  rcases classifiedTriangle P u hu hl hr hP with F | F | F | F
  all_goals exact T.tests F.some hm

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
