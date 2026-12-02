/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Links.EdgeSquare
public import AlmostIdempotent.Structure.Links.Quartet

/-!
# Triangle closure and link dimensions (t2-effective 2–3)

## Implementation notes

The reverse tensor on a fixed edge gives a left inverse up to a strict contraction.
Dimension symmetry from the grid then lets us cycle these inequalities through a triangle.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- Euclidean square form on an actual mixed range (t2-effective 2, equation 4). -/
theorem edgeForm (hm : d.Maximal) (i j : Fin r) (hij : i ≠ j) :
    ∃ g : d.E {i} {j} →ₗ[ℝ] d.E {i} {j} →ₗ[ℝ] ℝ, (∀ x y, g x y = g y x) ∧
      ∀ x, (x ≠ 0 → 0 < g x x) ∧ |g x x - ‖x‖ ^ 2| ≤ edgeError h * ‖x‖ ^ 2 ∧
        ‖m x x - ‖x‖ ^ 2 • (d.p {i} + d.p {j})‖ ≤ edgeError h * ‖x‖ ^ 2 := by
  exact Links.hasEdgeForm d hm hij

/-- Actual ordered triangle tensor on the selected ranges (t2-effective 2.1). -/
noncomputable def edgeTensor (i j k : Fin r) :
    d.E {i} {j} →ₗ[ℝ] d.E {j} {k} →ₗ[ℝ] d.E {i} {k} :=
  (2 : ℝ) • ((m.compl₁₂ (d.E {i} {j}).subtype (d.E {j} {k}).subtype).compr₂
    (d.H {i} {k}).rangeRestrict)

/-- Doubled incident product agrees with its mixed component, with quantitative inverse
in the reverse direction on the same ordered ranges (t2-effective 2.1, equations 4–5). -/
theorem edgeCancellation (hm : d.Maximal) (i j k : Fin r) (hij : i ≠ j) (hjk : j ≠ k)
    (hik : i ≠ k) (x : d.E {i} {j}) (y : d.E {j} {k}) (hx : ‖x‖ = 1) :
    let z := edgeTensor d i j k x y
    ‖(z : A) - (2 : ℝ) • m x y‖ ≤ mixedProductBound * grid h * ‖y‖ ∧
      ‖(2 : ℝ) • d.H {j} {k} (m x z) - (y : A)‖ ≤ inverseEdgeBound * edgeError h * ‖y‖ := by
  have hc := ApproxHurwitz.orderedCancellation d hij hjk hik
    (p := (i, j)) (q := (j, k)) (s := (i, k)) (Or.inl rfl) (Or.inl rfl) (Or.inl rfl)
    (edgeForm d hm i j hij) x y
  have hz : ((edgeTensor d i j k x y : d.E {i} {k}) : A) = (2 : ℝ) • d.H {i} {k} (m x y) :=
    rfl
  dsimp only
  rw [hz]
  simpa only [hx, mul_one, one_pow, one_smul] using hc

/-- Grid symmetry for the dimensions of distinct singleton edges. -/
private theorem edgeDimSymm {i j : Fin r} (hij : i ≠ j) :
    d.mixedDim {i} {j} = d.mixedDim {j} {i} :=
  (gridDimensions d {i} {j} ∅ (by simpa using hij) (by simp) (by simp)).2.2

/-- A nonzero edge gives an injection from the second incident edge to the opposite one. -/
private theorem incidentDimLe (hm : d.Maximal) {i j k : Fin r} (hij : i ≠ j) (hjk : j ≠ k)
    (hik : i ≠ k) (a : d.Linked i j) : d.mixedDim {j} {k} ≤ d.mixedDim {i} {k} := by
  let _ : Nontrivial (d.E {i} {j}) := Submodule.nontrivial_iff_ne_bot.mpr (a.resolve_left hij)
  obtain ⟨x, hx⟩ := exists_norm_eq (d.E {i} {j}) (zero_le_one : (0 : ℝ) ≤ 1)
  apply LinearMap.finrank_le_finrank_of_injective (f := edgeTensor d i j k x)
  apply (injective_iff_map_eq_zero _).2
  intro y hy
  have hc := (edgeCancellation d hm i j k hij hjk hik x y hx).2
  simp only [hy, ZeroMemClass.coe_zero, map_zero, smul_zero, zero_sub, norm_neg,
    Submodule.norm_coe] at hc
  obtain ⟨h₀, h₁⟩ := ApproxHurwitz.tensorSmall d.nonneg d.small
  norm_num [tensorError, tensorFactor, ApproxHurwitz.radius] at h₀ h₁
  have hs : inverseEdgeBound * edgeError h < 1 := by unfold inverseEdgeBound; linarith
  by_contra hne
  linarith [mul_lt_mul_of_pos_right hs (norm_pos_iff.mpr hne)]

/-- Multiplication by a unit edge vector identifies the other two spaces (t2-effective 2.1). -/
theorem triangleClosure (hm : d.Maximal) (i j k : Fin r) (hij : i ≠ j) (hjk : j ≠ k)
    (hik : i ≠ k) (a : d.Linked i j) (b : d.Linked j k) :
    d.Linked i k ∧ d.mixedDim {i} {j} = d.mixedDim {j} {k} ∧
      d.mixedDim {j} {k} = d.mixedDim {i} {k} := by
  have h₁ := incidentDimLe d hm hij hjk hik a
  have hb : 1 ≤ d.mixedDim {j} {k} := Submodule.one_le_finrank_iff.mpr (b.resolve_left hjk)
  have c : d.Linked i k := Or.inr (Submodule.one_le_finrank_iff.mp (hb.trans h₁))
  have h₂ := incidentDimLe d hm hjk hik.symm hij.symm b
  rw [edgeDimSymm d hik.symm, edgeDimSymm d hij.symm] at h₂
  have c' : d.Linked k i := Or.inr (Submodule.one_le_finrank_iff.mp
    (show 1 ≤ d.mixedDim {k} {i} by rw [edgeDimSymm d hik.symm]; exact hb.trans h₁))
  have h₃ := incidentDimLe d hm hik.symm hij hjk.symm c'
  rw [edgeDimSymm d hjk.symm] at h₃
  exact ⟨c, le_antisymm h₃ (h₁.trans h₂), le_antisymm h₁ (h₂.trans h₃)⟩

/-- Equivalence relation needed by the finite assembly (t2-effective 1.2, 2.1). -/
theorem linkEquivalence (hm : d.Maximal) : Equivalence d.Linked := by
  refine ⟨fun _ ↦ Or.inl rfl, ?_, ?_⟩
  · intro i j h
    rcases h with rfl | h
    · exact Or.inl rfl
    by_cases hij : i = j
    · exact Or.inl hij.symm
    have hd : 1 ≤ d.mixedDim {i} {j} := Submodule.one_le_finrank_iff.mpr h
    rw [edgeDimSymm d hij] at hd
    exact Or.inr (Submodule.one_le_finrank_iff.mp hd)
  · intro i j k a b
    by_cases hij : i = j
    · subst j; exact b
    by_cases hjk : j = k
    · subst k; exact a
    by_cases hik : i = k
    · exact Or.inl hik
    exact (triangleClosure d hm i j k hij hjk hik a b).1

/-- All distinct pairs in a clique are linked (t2-links (b)). -/
def Clique (S : Finset (Fin r)) : Prop := ∀ i ∈ S, ∀ j ∈ S, d.Linked i j

/-- Dimension test on a triangle (t2-effective 2.2, by the elementary argument of
t2-approx-hurwitz). -/
theorem triangleDimensions (hm : d.Maximal) (S : Finset (Fin r)) (hc : Clique d S)
    (hs : 3 ≤ S.card) {i j : Fin r} (hi : i ∈ S) (hj : j ∈ S) (hne : i ≠ j) :
    d.mixedDim {i} {j} ∈ [1, 2, 4, 8] := by
  exact ApproxHurwitz.cliqueDimensions d (edgeForm d hm) (triangleClosure d hm) S hc hs hi hj hne

/-- Four vertices force a small associator; the octonion witness excludes eight
(t2-effective 3.2). -/
theorem quartetExcludesEight (hm : d.Maximal) (S : Finset (Fin r)) (hc : Clique d S)
    (hs : 4 ≤ S.card) {i j : Fin r} (hi : i ∈ S) (hj : j ∈ S) (hne : i ≠ j) :
    d.mixedDim {i} {j} ≠ 8 := by
  intro hd
  have he : ¬ S ⊆ {i, j} := fun hsub ↦ by
    have := (Finset.card_le_card hsub).trans Finset.card_le_two
    omega
  obtain ⟨k, hk, hk'⟩ := Finset.not_subset.mp he
  simp only [Finset.mem_insert, Finset.mem_singleton, not_or] at hk'
  have he' : ¬ S ⊆ {i, j, k} := fun hsub ↦ by
    have := (Finset.card_le_card hsub).trans Finset.card_le_three
    omega
  obtain ⟨l, hl, hl'⟩ := Finset.not_subset.mp he'
  simp only [Finset.mem_insert, Finset.mem_singleton, not_or] at hl'
  obtain ⟨_, h₂, h₃⟩ := triangleClosure d hm i j k hne (Ne.symm hk'.2) (Ne.symm hk'.1)
    (hc i hi j hj) (hc j hj k hk)
  obtain ⟨_, h₄, h₅⟩ := triangleClosure d hm j k l (Ne.symm hk'.2) (Ne.symm hl'.2.2)
    (Ne.symm hl'.2.1) (hc j hj k hk) (hc k hk l hl)
  obtain ⟨_, _, h₆⟩ := triangleClosure d hm i k l (Ne.symm hk'.1) (Ne.symm hl'.2.2) (Ne.symm hl'.1)
    (hc i hi k hk) (hc k hk l hl)
  obtain ⟨P, u, hu, hlu, hru, hn, ⟨T⟩⟩ := Links.quartetCoordinates d hne
    (Ne.symm hk'.1) (Ne.symm hl'.1) (Ne.symm hk'.2) (Ne.symm hl'.2.1) (Ne.symm hl'.2.2)
    (edgeForm d hm) hd (by omega) (by omega) (by omega) (by omega) (by omega)
  obtain ⟨a, b, v, ha, hb, hv, hw⟩ := Links.largeAssociator P u hu hlu hru hn
  obtain ⟨h₀, h₁⟩ := ApproxHurwitz.tensorSmall d.nonneg d.small
  have ht : 0 ≤ triangle h := mul_nonneg (by norm_num [polarFactor]) h₀
  have hsmall : assocTest * triangle h < 1 := by
    norm_num [ApproxHurwitz.radius] at h₁
    unfold assocTest triangle polarFactor
    linarith
  linarith [T.associator ht hu hlu hru hn a b v ha hb hv]

end AlmostIdempotent.N2
