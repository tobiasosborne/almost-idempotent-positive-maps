/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.GridRule.JointBounds
public import AlmostIdempotent.Structure.GridRule.Words

/-!
# Word calculus on three disjoint blocks (t2-effective 1.1)

A support is a subset of the three positions, so the estimate stays independent of diagonal size.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Letters tested in a grid word (t2-effective 1.1). -/
inductive GridLetter where
  /-- Ambient multiplication at a partial sum. -/
  | multiplier (support : Finset (Fin 3))
  /-- Dictionary one-projection. -/
  | corner (support : Finset (Fin 3))
  /-- Ordered mixed projection on disjoint positions. -/
  | mixed (left right : Finset (Fin 3)) (disjoint : Disjoint left right)

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}

/-- Operator evaluation of a grid letter (t2-effective 1.1). -/
noncomputable def GridLetter.eval (d : Diagonal m e h r) (blocks : Fin 3 → Finset (Fin r)) :
    GridLetter → Module.End ℝ A
  | .multiplier S => m (d.p (S.biUnion blocks))
  | .corner S => d.Q (S.biUnion blocks)
  | .mixed S T _ => d.H (S.biUnion blocks) (T.biUnion blocks)

/-- Scalar evaluation at a retained joint spectral value (t2-effective 1.1). -/
noncomputable def GridLetter.symbol (a : Fin 3 → Fin 3) : GridLetter → ℝ :=
  let v := fun S : Finset (Fin 3) ↦ ∑ i ∈ S, (a i).val / (2 : ℝ)
  fun L ↦ match L with
    | .multiplier S => v S
    | .corner S => 2 * v S ^ 2 - v S
    | .mixed S T _ => 4 * v S * v T

open GridInterpolation

/-- On a retained triple every letter has symbol of absolute value at most one. -/
private theorem symbol_bound (a : Fin 3 → Fin 3) (ha : (∑ i, (a i).val) ≤ 2) (L : GridLetter) :
    |L.symbol a| ≤ 1 := by
  have h (S) : 0 ≤ value a S ∧ value a S ≤ 1 := by
    obtain ⟨hl, hh⟩ := value_bounds a S
    refine ⟨hl, hh.trans ?_⟩
    rw [div_le_one (by norm_num : (0 : ℝ) < 2)]
    exact_mod_cast ha
  cases L with
  | multiplier S => exact (abs_of_nonneg (h S).1).trans_le (h S).2
  | corner S =>
    change |2 * value a S ^ 2 - value a S| ≤ 1
    obtain ⟨h₀, h₁⟩ := h S
    apply abs_le.mpr
    constructor
    · nlinarith [sq_nonneg (value a S)]
    · nlinarith [mul_nonneg h₀ (sub_nonneg.mpr h₁)]
  | mixed S T hd =>
    change |4 * value a S * value a T| ≤ 1
    have hu := (h (S ∪ T)).2
    rw [value, Finset.sum_union hd] at hu
    change value a S + value a T ≤ 1 at hu
    rw [abs_of_nonneg (mul_nonneg (mul_nonneg (by norm_num : (0 : ℝ) ≤ 4) (h S).1) (h T).1)]
    nlinarith [sq_nonneg (value a S - value a T),
      mul_nonneg (sub_nonneg.mpr hu) (by linarith [(h S).1, (h T).1] :
        0 ≤ 1 + (value a S + value a T))]

/-- Disjoint sets of grid positions have disjoint support unions. -/
theorem disjoint_supports (b : Fin 3 → Finset (Fin r))
    (hb : Pairwise fun i j ↦ Disjoint (b i) (b j)) {S T : Finset (Fin 3)} (hs : Disjoint S T) :
    Disjoint (S.biUnion b) (T.biUnion b) := by
  simp only [Finset.disjoint_biUnion_left, Finset.disjoint_biUnion_right]
  intro i hi j hj
  apply hb
  rintro rfl
  exact Finset.disjoint_left.mp hs hj hi

/-- Operator norm bound independent of the kind of letter. -/
private theorem letter_bound (d : Diagonal m e h r) (b : Fin 3 → Finset (Fin r))
    (hb : Pairwise fun i j ↦ Disjoint (b i) (b j)) (L : GridLetter) :
    ‖Module.End.toContinuousLinearMap (𝕜 := ℝ) A (L.eval d b)‖ ≤ 320 := by
  cases L with
  | multiplier S => exact (norm_multiplier d _).trans (by norm_num)
  | corner S =>
    apply ContinuousLinearMap.opNorm_le_bound _ (by norm_num)
    exact (cornerProjection d _).2.2.1
  | mixed S T hd =>
    apply ContinuousLinearMap.opNorm_le_bound _ (by norm_num)
    intro x
    apply ((mixedProjection d _ _ (disjoint_supports b hb hd)).2.1 x).trans
    gcongr; norm_num [mixNorm]

/-- Scalar action of each letter on a retained joint factor. -/
private theorem letter_residual [Nontrivial A] (d : Diagonal m e h r)
    (b : Fin 3 → Finset (Fin r)) (hb : Pairwise fun i j ↦ Disjoint (b i) (b j))
    (a : Fin 3 → Fin 3) (ha : (∑ i, (a i).val) ≤ 2) (L : GridLetter) :
    let V := joint (fun j ↦ multiplier d (b j)) a
    ‖Module.End.toContinuousLinearMap (𝕜 := ℝ) A (L.eval d b) * V - L.symbol a • V‖ ≤
      10 ^ 33 * t h := by
  let V := joint (fun j ↦ multiplier d (b j)) a
  let U (S : Finset (Fin 3)) := multiplier d (S.biUnion b)
  let v := value a
  let C := Module.End.toContinuousLinearMap (𝕜 := ℝ) A
  have ht : 0 ≤ t h := (add_nonneg d.nonneg d.defect_bounds.1).trans d.defect_bounds.2.2.1
  have hn : ‖V‖ ≤ 10 ^ 6 := norm_joint _ (fun j ↦ norm_multiplier d (b j)) _
  have hm (S) : ‖U S‖ ≤ 4 := norm_multiplier d _
  have he (S) : ‖U S * V - v S • V‖ ≤ 3 * 10 ^ 10 * t h := union_residual d b hb a S
  have hv (S) : |v S| ≤ 1 := symbol_bound a ha (.multiplier S)
  have he₂ (S T) : ‖(U S * U T) * V - (v S * v T) • V‖ ≤ 15 * 10 ^ 10 * t h := by
    apply (residual_mul (U S) (U T) V (v S) (v T)).trans
    calc
      _ ≤ 4 * (3 * 10 ^ 10 * t h) + 1 * (3 * 10 ^ 10 * t h) := by
        exact add_le_add (mul_le_mul (hm S) (he T) (norm_nonneg _) (by norm_num))
          (mul_le_mul (hv T) (he S) (norm_nonneg _) zero_le_one)
      _ = _ := by ring
  cases L with
  | multiplier S => exact (he S).trans (by linarith)
  | corner S =>
    let Q := C (d.Q (S.biUnion b))
    let G := 2 • U S ^ 2 - U S
    have hQ : ‖Q - G‖ ≤ projectionComparison * t h :=
      ContinuousLinearMap.opNorm_le_bound _ (by unfold projectionComparison; positivity)
        (cornerProjection d _).2.2.2
    change ‖Q * V - (2 * v S ^ 2 - v S) • V‖ ≤ _
    have hid : Q * V - (2 * v S ^ 2 - v S) • V = (Q - G) * V +
        ((2 : ℝ) • ((U S * U S) * V - (v S * v S) • V) - (U S * V - v S • V)) := by
      simp only [G, sub_mul, sq, smul_mul_assoc, ← Nat.cast_smul_eq_nsmul ℝ]
      module
    rw [hid]
    apply (norm_add_le ..).trans
    apply (add_le_add (norm_mul_le ..) (norm_sub_le ..)).trans
    rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 2)]
    calc
      _ ≤ projectionComparison * t h * 10 ^ 6 +
          (2 * (15 * 10 ^ 10 * t h) + 3 * 10 ^ 10 * t h) := by
        exact add_le_add
          (mul_le_mul hQ hn (norm_nonneg _) (by unfold projectionComparison; positivity))
          (add_le_add (mul_le_mul_of_nonneg_left (he₂ S S) (by norm_num)) (he S))
      _ ≤ _ := by unfold projectionComparison; linarith
  | mixed S T hd =>
    let H := C (d.H (S.biUnion b) (T.biUnion b))
    let F := 4 • (U S * U T)
    have hH : ‖H - F‖ ≤ mixMove * t h :=
      ContinuousLinearMap.opNorm_le_bound _ (by unfold mixMove; positivity)
        (mixedProjection d _ _ (disjoint_supports b hb hd)).2.2
    change ‖H * V - (4 * v S * v T) • V‖ ≤ _
    have hid : H * V - (4 * v S * v T) • V =
        (H - F) * V + (4 : ℝ) • ((U S * U T) * V - (v S * v T) • V) := by
      simp only [F, sub_mul, smul_mul_assoc, ← Nat.cast_smul_eq_nsmul ℝ]
      module
    rw [hid]
    apply (norm_add_le ..).trans
    apply (add_le_add (norm_mul_le ..) le_rfl).trans
    rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 4)]
    calc
      _ ≤ mixMove * t h * 10 ^ 6 + 4 * (15 * 10 ^ 10 * t h) := by
        exact add_le_add (mul_le_mul hH hn (norm_nonneg _) (by unfold mixMove; positivity))
          (mul_le_mul_of_nonneg_left (he₂ S T) (by norm_num))
      _ ≤ _ := by unfold mixMove; linarith

/-- Zero-symbol word comparisons for arbitrary dictionary choices (t2-effective 1.1).
Replace the rightmost letter first on the retained products of spectral projections. -/
theorem gridRule (d : Diagonal m e h r) (blocks : Fin 3 → Finset (Fin r))
    (hb : Pairwise (fun i j ↦ Disjoint (blocks i) (blocks j)))
    (terms : List (ℝ × List GridLetter)) (hw : ∀ t ∈ terms, t.2.length ≤ 3)
    (hc : (terms.map (fun q ↦ |q.1|)).sum ≤ 20)
    (hz : ∀ a : Fin 3 → Fin 3, (∑ i, (a i).val) ≤ 2 →
      (terms.map (fun q ↦ q.1 * (q.2.map (GridLetter.symbol a)).prod)).sum = 0) :
    ∀ x : A, ‖(terms.map (fun q ↦ q.1 • (q.2.map (GridLetter.eval d blocks)).prod)).sum x‖ ≤
      grid h * ‖x‖ := by
  classical
  nontriviality A
  let C := Module.End.toContinuousLinearMap (𝕜 := ℝ) A
  let F (L : GridLetter) := C (L.eval d blocks)
  let T (i : Fin 3) := multiplier d (blocks i)
  let P := (terms.map (fun q ↦ q.1 • (q.2.map F).prod)).sum
  have ht : 0 ≤ t h := (add_nonneg d.nonneg d.defect_bounds.1).trans d.defect_bounds.2.2.1
  have hf := letter_bound d blocks hb
  have hbound (a : Fin 3 → Fin 3) : ‖P * joint T a‖ ≤ 20 * (10 ^ 42 * t h) := by
    let V := joint T a
    let f (w : List GridLetter) : ℝ :=
      if (∑ i, (a i).val) ≤ 2 then (w.map (GridLetter.symbol a)).prod else 0
    have hc₀ : (terms.map (fun q ↦ q.1 * f q.2)).sum = 0 := by
      by_cases ha : (∑ i, (a i).val) ≤ 2
      · simpa [f, ha] using hz a ha
      · simp [f, ha]
    have hl := combination_residual F f V terms (s := 10 ^ 42 * t h) (by
      intro q hq
      have hlen := hw q hq
      by_cases ha : (∑ i, (a i).val) ≤ 2
      · simp only [f, ha, ite_true]
        apply (word_residual F (GridLetter.symbol a) V (s := 10 ^ 33 * t h) (by positivity)
          hf (symbol_bound a ha) (letter_residual d blocks hb a ha) q.2).trans
        calc
          _ ≤ 321 ^ 3 * (10 ^ 33 * t h) := by gcongr; norm_num
          _ ≤ _ := by linarith
      · simp only [f, ha, ite_false, zero_smul, sub_zero]
        apply (norm_mul_le ..).trans
        calc
          _ ≤ 320 ^ q.2.length * (10 ^ 13 * t h) := by
            gcongr
            · exact word_norm F hf _
            · exact discarded d blocks hb a (lt_of_not_ge ha)
          _ ≤ 320 ^ 3 * (10 ^ 13 * t h) := by gcongr; norm_num
          _ ≤ _ := by linarith)
    rw [hc₀, zero_smul, sub_zero] at hl
    exact hl.trans (mul_le_mul_of_nonneg_right hc (by positivity))
  have hone : (∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, joint T ![i, j, k]) = 1 := by
    simp [joint, ← Finset.mul_sum, sum_weight]
  have hP : ‖P‖ ≤ grid h := by
    calc
      ‖P‖ = ‖∑ i : Fin 3, ∑ j : Fin 3, ∑ k : Fin 3, P * joint T ![i, j, k]‖ := by
        simp only [← Finset.mul_sum, hone, mul_one]
      _ ≤ ∑ _i : Fin 3, ∑ _j : Fin 3, ∑ _k : Fin 3, 20 * (10 ^ 42 * t h) := by
        apply (norm_sum_le ..).trans
        apply Finset.sum_le_sum
        intro i _
        apply (norm_sum_le ..).trans
        apply Finset.sum_le_sum
        intro j _
        exact (norm_sum_le ..).trans (Finset.sum_le_sum fun k _ ↦ hbound ![i, j, k])
      _ ≤ _ := by simp [grid, gridFactor, nsmul_eq_mul]; linarith
  let Q := (terms.map (fun q ↦ q.1 • (q.2.map (GridLetter.eval d blocks)).prod)).sum
  have he : C Q = P := by
    simp [Q, P, F, map_list_sum, map_list_prod, List.map_map, Function.comp_def]
  intro x
  change ‖C Q x‖ ≤ _
  rw [he]
  exact (P.le_opNorm x).trans (mul_le_mul_of_nonneg_right hP (norm_nonneg x))

end AlmostIdempotent.N2
