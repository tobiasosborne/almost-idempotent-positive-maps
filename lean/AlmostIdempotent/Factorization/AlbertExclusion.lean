/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.AlbertTransfer
public import AlmostIdempotent.Factorization.AlbertExclusion.Restriction
public import AlmostIdempotent.Factorization.AlbertExclusion.Witness

/-!
# Effective exclusion of an exceptional coordinate

## Implementation notes
Restriction to one coordinate does not preserve the full model unit.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
/-- The scaled octonionic witness, `t3-albert-effective` ⟨2⟩3. -/
theorem albertWitness : ∃ x y z : Albert, ‖x‖ ≤ 1 ∧ ‖y‖ ≤ 1 ∧ ‖z‖ ≤ 1 ∧
    ‖Inputs.glennie (· * ·) x y z‖ = 1 / 27 := by
  exact AlbertWitness.exists_witness

/-- On the fixed range, projection closeness and Kadison control the ordinary norm. -/
private theorem range_weighted_lower {Φ : Op E →ₗ[ℂ] Op E} {η : ℝ} (h : N1.Hypotheses Φ η)
    (r : rangeAlgebra Φ) : (1 - 4 * η) * ‖r‖ ≤ weighted Φ r := by
  have hr := N1.range_sa r
  have hΦ := h.positive.isSelfAdjoint_map hr
  have hd := N1.projection_sub_le h (r : Op E) hr
  rw [N1.range_fixed h r, N1.spectralConst] at hd
  have hsq := CStarAlgebra.norm_le_norm_of_le_of_nonneg (h.positive.kadison h.unital hr)
    (by simpa only [sq] using hΦ.sq_nonneg)
  rw [hΦ.norm_mul_self] at hsq
  have hk : ‖Φ r‖ ≤ weighted Φ r := by
    unfold weighted
    rw [hr.star_eq]
    exact (Real.le_sqrt (norm_nonneg _) (norm_nonneg _)).mpr (by nlinarith only [hsq])
  change (1 - 4 * η) * ‖(r : Op E)‖ ≤ _
  linarith [norm_sub_norm_le (r : Op E) (Φ r)]

/-- Contradiction between (A5) and the Kadison lower bound, ⟨2⟩4. -/
theorem noAlbertTest {Φ : Op E →ₗ[ℂ] Op E} {η : ℝ} (h : Data Φ η) (hη : η ≤ albertEta)
    (u : Albert →ₗ[ℝ] rangeAlgebra Φ) : ¬ AlbertTest u := by
  intro hu
  obtain ⟨x, y, z, hx, hy, hz, hg⟩ := albertWitness
  let g := Inputs.glennie (· * ·) x y z
  have hl := hu.lower g
  change ‖Inputs.glennie (· * ·) x y z‖ / 2 ≤ ‖u g‖ at hl
  rw [hg] at hl
  rcases subsingleton_or_nontrivial E with hE | hE
  · have := Subsingleton.elim (u g) 0
    rw [this, norm_zero] at hl
    norm_num at hl
  have hn := albertHypotheses h hη
  have hw := range_weighted_lower hn (u g)
  have hc : 1 / 2 ≤ 1 - 4 * η := by
    have hs : η ≤ 1 / 16 := hn.small
    linarith
  have hbot := (mul_le_mul hc hl (by norm_num) (by linarith)).trans hw
  have hs : Real.sqrt η ≤ albertGamma := Real.sqrt_le_iff.mpr
    ⟨by norm_num [albertGamma], hη.trans_eq (by norm_num [albertEta, albertGamma])⟩
  have ht := glennieUpper h hη u hu x y z hx hy hz
  change weighted Φ (u g) ≤ _ at ht
  have hc' : 0 ≤ glennieMass * 2 ^ 8 * albertGrowth ^ 8 := by
    norm_num [glennieMass, albertGrowth]
  have hnum := (hbot.trans ht).trans (mul_le_mul_of_nonneg_left (add_le_add_left hs _) hc')
  norm_num [glennieMass, albertGrowth, albertGamma] at hnum

/-- The forward inclusion inequalities imply all three hypotheses for the exceptional test. -/
private theorem test_of_inclusion {Φ : Op E →ₗ[ℂ] Op E} {δ : ℝ} (hd : δ ≤ albertDelta)
    (u : Albert →ₗ[ℝ] rangeAlgebra Φ) (hl : ∀ x, (1 - δ) * ‖x‖ ≤ ‖u x‖)
    (hu : ∀ x, ‖u x‖ ≤ (1 + δ) * ‖x‖)
    (hm : ∀ x y, ‖rangeMul Φ (u x) (u y) - u (x * y)‖ ≤ δ * ‖x‖ * ‖y‖) : AlbertTest u := by
  have hhalf := hd.trans albertDelta_bounds.1
  refine ⟨fun x ↦ ?_, fun x ↦ ?_, fun x y ↦ ?_⟩
  · calc
      ‖x‖ / 2 = (1 / 2) * ‖x‖ := by ring
      _ ≤ (1 - δ) * ‖x‖ := mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg _)
      _ ≤ _ := hl x
  · exact (hu x).trans (mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg x))
  · exact (hm x y).trans (mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (hd.trans albertDelta_bounds.2) (norm_nonneg x)) (norm_nonneg y))

/-- Restrict the given isomorphism to a putative Albert coordinate, ⟨1⟩3. -/
theorem noAlbert {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ} (h : Data Φ η) (hη : η ≤ albertEta)
    {s : ModelSpec} (v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ) (hv : RangeIso δ v)
    (hδ : δ ≤ albertDelta) : s.albert = 0 := by
  by_contra hn
  let i : Fin s.albert := ⟨0, Nat.pos_of_ne_zero hn⟩
  apply noAlbertTest h hη (v.toLinearMap.comp (insertAlbert i))
  apply test_of_inclusion hδ
  · intro x
    have hx := hv.norm_ge (insertAlbert i x)
    rw [insertAlbert_norm] at hx
    exact hx
  · intro x
    have hx := hv.norm_le (insertAlbert i x)
    rw [insertAlbert_norm] at hx
    exact hx
  · intro x y
    have hxy := hv.map_mul (insertAlbert i x) (insertAlbert i y)
    simp only [← insertAlbert_mul, insertAlbert_norm] at hxy
    exact hxy

/-- The nonunital δ₁-inclusion is impossible, `t3-albert-effective` ⟨1⟩2.
The norm and product inequalities are all that the argument uses. -/
theorem noAlbertInclusion {Φ : Op E →ₗ[ℂ] Op E} {η : ℝ} (h : Data Φ η) (he : η ≤ albertEta)
    (u : Albert →ₗ[ℝ] rangeAlgebra Φ)
    (hl : ∀ x, (1 - albertDelta) * ‖x‖ ≤ ‖u x‖)
    (hu : ∀ x, ‖u x‖ ≤ (1 + albertDelta) * ‖x‖)
    (hm : ∀ x y, ‖rangeMul Φ (u x) (u y) - u (x * y)‖ ≤ albertDelta * ‖x‖ * ‖y‖) : False := by
  exact noAlbertTest h he u (test_of_inclusion le_rfl u hl hu hm)

/-- Invert a reverse-oriented isomorphism using δ/(1−δ)³,
`t3-no-albert` QED and `t3-albert-effective` ⟨1⟩3. -/
theorem noAlbertReverse {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ} (h : Data Φ η) (he : η ≤ albertEta)
    {s : ModelSpec} (w : rangeAlgebra Φ ≃ₗ[ℝ] JBModel s)
    (hw : IsApproxIncl δ (fun x y ↦ rangeMul Φ x y) (rangeOne Φ) (· * ·) 1 w.toLinearMap)
    (h₀ : 0 ≤ δ) (hd : δ ≤ albertDelta) : s.albert = 0 := by
  by_contra hn
  let i : Fin s.albert := ⟨0, Nat.pos_of_ne_zero hn⟩
  obtain ⟨hl, hu, hm⟩ := inverseAlbertBounds w hw h₀ hd
  apply noAlbertTest h he (w.symm.toLinearMap.comp (insertAlbert i))
  refine ⟨fun x ↦ ?_, fun x ↦ ?_, fun x y ↦ ?_⟩
  · have hx := hl (insertAlbert i x)
    rw [insertAlbert_norm] at hx
    exact hx
  · have hx := hu (insertAlbert i x)
    rw [insertAlbert_norm] at hx
    exact hx
  · have hxy := hm (insertAlbert i x) (insertAlbert i y)
    simp only [← insertAlbert_mul, insertAlbert_norm] at hxy
    exact hxy

end AlmostIdempotent.Factorization
