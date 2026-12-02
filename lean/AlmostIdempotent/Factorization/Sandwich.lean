/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.MonomialTransfer
public import AlmostIdempotent.Factorization.Reversal
public import AlmostIdempotent.Factorization.JordanRequirements
public import AlmostIdempotent.Factorization.Sandwich.ReversibleWord

/-!
# Three-cycle sandwich transfer

## Implementation notes
Both orientations are needed because the same polynomial repairs maps in opposite directions.
Each sandwich is expanded as a sum of symmetrized words and evaluated through the same
Jordan monomials in the model and in the ambient algebra.
There are twelve terms for each strip. A uniform estimate on the 144 resulting word pairs
suffices for the stated constant.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

open Sandwich

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- The cyclic extraction polynomial Z(b,A) from `t3-linear-general` ⟨1⟩5. -/
noncomputable def cycleZ {A : Type*} [Ring A] [Algebra ℝ A] (b x : A) :=
  let p := (2⁻¹ : ℝ) • (b * (b - 1))
  let q := 1 - b * b
  let r := (2⁻¹ : ℝ) • (b * (b + 1))
  p * x * q + q * x * r + r * x * p

section Words

variable {A : Type*} [Ring A] [Algebra ℝ A]

/-- The two coefficients in each of the three selector polynomials. -/
private noncomputable def selectorCoeff (i : Fin 3) (j : Fin 2) : ℝ :=
  ![![2⁻¹, -(2⁻¹)], ![1, -1], ![2⁻¹, 2⁻¹]] i j

/-- The selector words in the same order as their coefficients. -/
private def selectorWord (i : Fin 3) (j : Fin 2) : List (Fin 3) :=
  ![![[0, 0], [0]], ![[], [0, 0]], ![[0, 0], [0]]] i j

/-- An index for a summand of `cycleZ` in the associative word expansion. -/
private abbrev CycleIndex := Fin 3 × Fin 2 × Fin 2

/-- The coefficient of the word selected from the two adjacent selectors. -/
private noncomputable def cycleCoeff (i : CycleIndex) : ℝ :=
  selectorCoeff i.1 i.2.1 * selectorCoeff (i.1 + 1) i.2.2

/-- The two selector words with the middle letter inserted. -/
private def cycleWord (i : CycleIndex) : List (Fin 3) :=
  selectorWord i.1 i.2.1 ++ [1] ++ selectorWord (i.1 + 1) i.2.2

/-- Expand the two-term selectors on the two sides of the middle letter. -/
private theorem cycleZ_eq_words (x : Fin 3 → A) :
    cycleZ (x 0) (x 1) = ∑ i : CycleIndex, cycleCoeff i • evalWord x (cycleWord i) := by
  let P (i : Fin 3) := ∑ k : Fin 2, selectorCoeff i k • evalWord x (selectorWord i k)
  have hp : P 0 = (2⁻¹ : ℝ) • (x 0 * (x 0 - 1)) := by
    simp only [P, Fin.sum_univ_succ, Fin.sum_univ_zero, add_zero]
    change (2⁻¹ : ℝ) • (x 0 * (x 0 * 1)) + (-(2⁻¹) : ℝ) • (x 0 * 1) = _
    simp only [sub_eq_add_neg, mul_add, mul_neg, smul_add, smul_neg, mul_one, neg_smul]
  have hq : P 1 = 1 - x 0 * x 0 := by
    simp only [P, Fin.sum_univ_succ, Fin.sum_univ_zero, add_zero]
    change (1 : ℝ) • (1 : A) + (-1 : ℝ) • (x 0 * (x 0 * 1)) = _
    simp only [mul_one, neg_smul, one_smul, sub_eq_add_neg]
  have hr : P 2 = (2⁻¹ : ℝ) • (x 0 * (x 0 + 1)) := by
    simp only [P, Fin.sum_univ_succ, Fin.sum_univ_zero, add_zero]
    change (2⁻¹ : ℝ) • (x 0 * (x 0 * 1)) + (2⁻¹ : ℝ) • (x 0 * 1) = _
    simp only [mul_one, mul_add, smul_add]
  have hP (i : Fin 3) : P i * x 1 * P (i + 1) =
      ∑ u : Fin 2, ∑ v : Fin 2, cycleCoeff (i, u, v) • evalWord x (cycleWord (i, u, v)) := by
    simp only [P, Finset.sum_mul, Finset.mul_sum, smul_mul_assoc, mul_smul_comm,
      Finset.smul_sum, smul_smul, cycleCoeff, cycleWord, evalWord,
      List.map_append, List.prod_append, List.map_cons, List.map_nil, List.prod_cons,
      List.prod_nil, mul_one, mul_assoc]
    rw [Finset.sum_comm]
    simp only [mul_comm (selectorCoeff (i + 1) _) (selectorCoeff i _)]
  rw [Fintype.sum_prod_type]
  simp only [Fintype.sum_prod_type, ← hP]
  rw [Fin.sum_univ_succ, Fin.sum_univ_succ, Fin.sum_univ_succ, Fin.sum_univ_zero, add_zero]
  change _ = P 0 * x 1 * P 1 + (P 1 * x 1 * P 2 + P 2 * x 1 * P 0)
  rw [hp, hq, hr]
  unfold cycleZ
  rw [add_assoc]

variable [StarRing A] [StarModule ℝ A]

omit [Algebra ℝ A] [StarModule ℝ A] in
/-- Reversing the word evaluates to the adjoint on self-adjoint letters. -/
private theorem evalWord_reverse (x : Fin 3 → A) (hx : ∀ i, star (x i) = x i)
    (w : List (Fin 3)) : evalWord x w.reverse = star (evalWord x w) := by
  induction w with
  | nil => simp [evalWord]
  | cons i w ih =>
    simp only [evalWord, List.reverse_cons, List.map_append, List.prod_append,
      List.map_cons, List.map_nil, List.prod_cons, List.prod_nil, mul_one, star_mul, hx] at ih ⊢
    rw [ih]

/-- Word of the chosen orientation of the sandwich indexed by the two strip terms. -/
private def sandwichWord (reverse : Bool) (i j : CycleIndex) : List (Fin 3) :=
  if reverse then cycleWord i ++ [2] ++ (cycleWord j).reverse
  else (cycleWord i).reverse ++ [2] ++ cycleWord j

/-- Evaluation of a word together with its reversal. -/
private def evalSymm (x : Fin 3 → A) (word : List (Fin 3)) : A :=
  evalWord x word + evalWord x word.reverse

/-- Sandwich by the directed strip in the chosen orientation. -/
private noncomputable def cycleSandwich (reverse : Bool) (b a y : A) : A :=
  let Z := cycleZ b a
  let z := if reverse then star Z else Z
  star z * y * z

/-- Each sandwich word has the middle letter and at most ten other letters. -/
private theorem sandwichWord_length (reverse : Bool) (i j : CycleIndex) :
    sandwichWord reverse i j ≠ [] ∧ (sandwichWord reverse i j).length ≤ 11 := by
  have hw (k : CycleIndex) : (cycleWord k).length ≤ 5 := by
    have hs (l : Fin 3) (m : Fin 2) : (selectorWord l m).length ≤ 2 := by
      fin_cases l <;> fin_cases m <;> decide
    have h₁ := hs k.1 k.2.1
    have h₂ := hs (k.1 + 1) k.2.2
    simp only [cycleWord, List.length_append, List.length_cons, List.length_nil]
    omega
  have hi := hw i
  have hj := hw j
  have h : 0 < (sandwichWord reverse i j).length ∧ (sandwichWord reverse i j).length ≤ 11 := by
    cases reverse <;> simp only [sandwichWord, Bool.false_eq_true, ite_false, ite_true,
      List.length_append, List.length_reverse, List.length_cons, List.length_nil] <;> omega
  exact ⟨List.length_pos_iff.mp h.1, h.2⟩

/-- All strip coefficients have absolute value at most one. -/
private theorem cycleCoeff_abs_le (i : CycleIndex) : |cycleCoeff i| ≤ 1 := by
  have hs (j : Fin 3) (k : Fin 2) : |selectorCoeff j k| ≤ 1 := by
    fin_cases j <;> fin_cases k <;> norm_num [selectorCoeff]
  rw [cycleCoeff, abs_mul]
  simpa only [one_mul] using mul_le_mul (hs i.1 i.2.1) (hs (i.1 + 1) i.2.2)
    (abs_nonneg _) zero_le_one

/-- A sandwich equals the evaluation of its word expansion averaged with its reversal. -/
private theorem cycleSandwich_eq_words (x : Fin 3 → A) (hx : ∀ i, star (x i) = x i)
    (reverse : Bool) :
    cycleSandwich reverse (x 0) (x 1) (x 2) = ∑ i : CycleIndex, ∑ j : CycleIndex,
      (cycleCoeff i * cycleCoeff j / 2) • evalSymm x (sandwichWord reverse i j) := by
  unfold cycleSandwich evalSymm
  let Z := cycleZ (x 0) (x 1)
  let z := if reverse then star Z else Z
  have hZ : Z = ∑ i : CycleIndex, cycleCoeff i • evalWord x (cycleWord i) := cycleZ_eq_words x
  have hZ' : star Z = ∑ i : CycleIndex, cycleCoeff i • evalWord x (cycleWord i).reverse := by
    rw [hZ, star_sum]
    simp only [evalWord_reverse x hx, star_smul, star_trivial]
  have hwords : star z * x 2 * z = ∑ i : CycleIndex, ∑ j : CycleIndex,
      (cycleCoeff i * cycleCoeff j) • evalWord x (sandwichWord reverse i j) := by
    have hmul (u v : CycleIndex → List (Fin 3)) :
        (∑ i, cycleCoeff i • evalWord x (u i)) * x 2 *
            (∑ j, cycleCoeff j • evalWord x (v j)) =
          ∑ i, ∑ j, (cycleCoeff i * cycleCoeff j) • evalWord x (u i ++ [2] ++ v j) := by
      simp only [Finset.sum_mul, Finset.mul_sum, smul_mul_assoc, mul_smul_comm,
        Finset.smul_sum, smul_smul,
        evalWord, List.map_append, List.prod_append, List.map_cons, List.map_nil,
        List.prod_cons, List.prod_nil, mul_one, mul_assoc]
      rw [Finset.sum_comm]
      simp only [mul_comm (cycleCoeff _) (cycleCoeff _)]
    cases reverse
    · change star Z * x 2 * Z = _
      rw [hZ', hZ]
      exact hmul (fun i ↦ (cycleWord i).reverse) cycleWord
    · change star (star Z) * x 2 * star Z = _
      rw [star_star, hZ', hZ]
      exact hmul cycleWord (fun i ↦ (cycleWord i).reverse)
  have hstar : star (star z * x 2 * z) = star z * x 2 * z := by
    rw [star_mul, star_mul, star_star, hx, mul_assoc]
  have hrev := congrArg star hwords
  simp only [hstar, star_sum, star_smul, star_trivial, ← evalWord_reverse x hx] at hrev
  change star z * x 2 * z = _
  calc
    _ = (2⁻¹ : ℝ) • (star z * x 2 * z + star z * x 2 * z) := by module
    _ = (2⁻¹ : ℝ) • ((∑ i : CycleIndex, ∑ j : CycleIndex,
              (cycleCoeff i * cycleCoeff j) • evalWord x (sandwichWord reverse i j)) +
            ∑ i : CycleIndex, ∑ j : CycleIndex,
              (cycleCoeff i * cycleCoeff j) • evalWord x (sandwichWord reverse i j).reverse) :=
      congrArg₂ (fun X Y : A ↦ (2⁻¹ : ℝ) • (X + Y)) hwords hrev
    _ = _ := by
      simp only [← Finset.sum_add_distrib, Finset.smul_sum, smul_add, smul_smul,
        div_eq_mul_inv, mul_comm (2⁻¹ : ℝ)]

end Words

/-- Sum the reversible-word estimates for a sandwich on three contractions. -/
private theorem transfer_contractions (h : Small v η δ) (ht : 0 < budget η δ) (p : Signed v)
    {n : ℕ} (j : JBModel s →ₗ[ℝ] SA (EuclideanSpace ℂ (Fin n)))
    (hm : ∀ x y, j (x * y) = jordanMul (j x) (j y)) (b a y : JBModel s)
    (hb : ‖b‖ ≤ 1) (ha : ‖a‖ ≤ 1) (hy : ‖y‖ ≤ 1) (reverse : Bool) :
    ∃ q : JBModel s, (j q).val = cycleSandwich reverse (j b).val (j a).val (j y).val ∧
      ‖Φ (cycleSandwich reverse (p.D b : Op E) (p.D a : Op E) (p.D y : Op E)) - (p.D q : Op E)‖ ≤
        sandwichConst * budget η δ := by
  classical
  let a' : Fin 3 → JBModel s := ![b, a, y]
  have ha' (i : Fin 3) : ‖a' i‖ ≤ 1 := by
    fin_cases i <;> assumption
  let J := (saVal _).comp j
  let D := (saVal _).comp p.D
  let F := Φ.restrictScalars ℝ
  let u := J ∘ a'
  let v' := D ∘ a'
  have hu (i : Fin 3) : star (u i) = u i := (j (a' i)).prop.star_eq
  have hv (i : Fin 3) : star (v' i) = v' i := (p.D (a' i)).prop.star_eq
  let d (i k : CycleIndex) := cycleCoeff i * cycleCoeff k / 2
  let word := sandwichWord reverse
  choose Q hQ he using fun (i k : CycleIndex) ↦
    transfer_word h ht p j hm a' ha' (word i k) (sandwichWord_length reverse i k).1
      (sandwichWord_length reverse i k).2
  let q := ∑ i : CycleIndex, ∑ k : CycleIndex, d i k • Q i k
  refine ⟨q, ?_, ?_⟩
  · change J q = cycleSandwich reverse (u 0) (u 1) (u 2)
    rw [cycleSandwich_eq_words u hu reverse]
    have hQ' (i k : CycleIndex) : J (Q i k) = evalSymm u (word i k) := hQ i k
    simp only [q, map_sum, map_smul, hQ']
    rfl
  · change ‖F (cycleSandwich reverse (v' 0) (v' 1) (v' 2)) - D q‖ ≤ _
    rw [cycleSandwich_eq_words v' hv reverse]
    simp only [q, d, map_sum, map_smul, ← Finset.sum_sub_distrib, ← smul_sub]
    let K := (3 * monomialGrowth ^ 10 * reversalGrowth ^ 11) * budget η δ
    have hterm (i k : CycleIndex) : ‖d i k • (F (evalSymm v' (word i k)) - D (Q i k))‖ ≤ K := by
      rw [norm_smul, Real.norm_eq_abs]
      have hd : |d i k| ≤ 1 := by
        dsimp only [d]
        rw [abs_div, abs_mul, abs_of_nonneg (by norm_num : 0 ≤ (2 : ℝ)), div_le_iff₀ (by norm_num)]
        calc
          _ ≤ 1 * 1 := mul_le_mul (cycleCoeff_abs_le i) (cycleCoeff_abs_le k)
            (abs_nonneg _) zero_le_one
          _ ≤ 1 * 2 := by norm_num
      exact (mul_le_mul hd (he i k) (norm_nonneg _) zero_le_one).trans_eq (one_mul K)
    calc
      _ ≤ ∑ _i : CycleIndex, ∑ _k : CycleIndex, K := by
        refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun i _ ↦ ?_)
        exact (norm_sum_le _ _).trans (Finset.sum_le_sum fun k _ ↦ hterm i k)
      _ ≤ sandwichConst * budget η δ := by
        simp only [Finset.sum_const, nsmul_eq_mul, Finset.card_univ, Fintype.card_prod,
          Fintype.card_fin]
        dsimp only [K]
        rw [← mul_assoc, ← mul_assoc]
        exact mul_le_mul_of_nonneg_right (by
          norm_num [monomialGrowth, reversalGrowth, sandwichConst]) ht.le

/-- Changing the middle factor of the directed strip by a real scalar scales the strip. -/
private theorem cycleZ_smul {A : Type*} [Ring A] [Algebra ℝ A] (b x : A) (t : ℝ) :
    cycleZ b (t • x) = t • cycleZ b x := by
  simp only [cycleZ, mul_smul_comm, smul_mul_assoc, smul_add, smul_comm (2⁻¹ : ℝ) t]

/-- A scaling of the strip input enters the sandwich twice. -/
private theorem cycleSandwich_smul {A : Type*} [Ring A] [Algebra ℝ A] [StarRing A] [StarModule ℝ A]
    (reverse : Bool) (b x y : A) (t u : ℝ) :
    cycleSandwich reverse b (t • x) (u • y) = (t ^ 2 * u) • cycleSandwich reverse b x y := by
  cases reverse <;> simp only [cycleSandwich, cycleZ_smul, Bool.false_eq_true, ite_false, ite_true,
    star_smul, star_trivial, mul_smul_comm, smul_mul_assoc, smul_smul, star_star] <;>
    congr 1 <;> ring

set_option linter.unusedVariables.analyzeTactics true in
/-- The two inequalities (2) in one statement, with the model sandwich identified by j. -/
theorem sandwichTransfer (h : Small v η δ) (ht : 0 < budget η δ) (p : Signed v)
    {n : ℕ} (j : JBModel s →ₗ[ℝ] SA (EuclideanSpace ℂ (Fin n))) (h₁ : j 1 = 1)
    (hj : ∀ x, ‖j x‖ = ‖x‖) (hm : ∀ x y, j (x * y) = jordanMul (j x) (j y))
    (b a y : JBModel s) (hb : ‖b‖ ≤ 1) (reverse : Bool) :
    let Z := cycleZ (j b).val (j a).val
    let W := cycleZ (p.D b : Op E) (p.D a : Op E)
    let z := if reverse then star Z else Z
    let w := if reverse then star W else W
    ∃ q : JBModel s, (j q).val = star z * (j y).val * z ∧
      ‖Φ (star w * (p.D y : Op E) * w) - (p.D q : Op E)‖ ≤
        sandwichConst * budget η δ * ‖a‖ ^ 2 * ‖y‖ := by
  clear h₁ hj
  dsimp only
  let a' := ‖a‖⁻¹ • a
  let y' := ‖y‖⁻¹ • y
  have normalize (x : JBModel s) :
      ‖‖x‖⁻¹ • x‖ ≤ 1 ∧ ‖x‖ • (‖x‖⁻¹ • x) = x := by
    by_cases hx : x = 0
    · simp [hx]
    have hn := norm_pos_iff.mpr hx
    simp [norm_smul, inv_mul_cancel₀ hn.ne', smul_smul, mul_inv_cancel₀ hn.ne']
  obtain ⟨q, hq, he⟩ := transfer_contractions h ht p j hm b a' y' hb
    (normalize a).1 (normalize y).1 reverse
  let c := ‖a‖ ^ 2 * ‖y‖
  have hja : (j a).val = ‖a‖ • (j a').val := by
    change ((saVal _).comp j) a = ‖a‖ • ((saVal _).comp j) a'
    rw [← map_smul, (normalize a).2]
  have hjy : (j y).val = ‖y‖ • (j y').val := by
    change ((saVal _).comp j) y = ‖y‖ • ((saVal _).comp j) y'
    rw [← map_smul, (normalize y).2]
  have hDa : (p.D a : Op E) = ‖a‖ • (p.D a' : Op E) := by
    change ((saVal _).comp p.D) a = ‖a‖ • ((saVal _).comp p.D) a'
    rw [← map_smul, (normalize a).2]
  have hDy : (p.D y : Op E) = ‖y‖ • (p.D y' : Op E) := by
    change ((saVal _).comp p.D) y = ‖y‖ • ((saVal _).comp p.D) y'
    rw [← map_smul, (normalize y).2]
  refine ⟨c • q, ?_, ?_⟩
  · change ((saVal _).comp j) (c • q) = cycleSandwich reverse (j b).val (j a).val (j y).val
    rw [hja, hjy, cycleSandwich_smul, map_smul]
    exact congrArg (c • ·) hq
  · let F := Φ.restrictScalars ℝ
    let D := (saVal _).comp p.D
    let X := cycleSandwich reverse (p.D b : Op E) (p.D a' : Op E) (p.D y' : Op E)
    have hX : cycleSandwich reverse (p.D b : Op E) (p.D a : Op E) (p.D y : Op E) = c • X := by
      rw [hDa, hDy, cycleSandwich_smul]
    change ‖F (cycleSandwich reverse (p.D b : Op E) (p.D a : Op E) (p.D y : Op E)) -
      D (c • q)‖ ≤ _
    rw [hX, F.map_smul c X, D.map_smul c q, ← smul_sub, norm_smul, Real.norm_eq_abs,
      abs_of_nonneg (show 0 ≤ c by positivity)]
    calc
      _ ≤ c * (sandwichConst * budget η δ) := mul_le_mul_of_nonneg_left he (by positivity)
      _ = _ := by dsimp [c]; ring

end AlmostIdempotent.Factorization
