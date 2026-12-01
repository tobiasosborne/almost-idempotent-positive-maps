/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.MonomialTransfer
public import AlmostIdempotent.Factorization.Reversal
public import Mathlib.Algebra.FreeAlgebra

/-!
# Transfer of a single reversible word

## Implementation notes
Use the small free algebra in the fixed reversal interface and then map its identity to
each operator algebra. This permits evaluation in an arbitrary universe.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.Sandwich

/-- Evaluation of an associative word in the three letters `b`, `a`, `y`. -/
def evalWord {A : Type*} [Ring A] (x : Fin 3 → A) (w : List (Fin 3)) : A := (w.map x).prod

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

open Inputs

/-- The associative-algebra interpretation of a Jordan multiplication. -/
private noncomputable def assocJordan {A : Type*} [Ring A] [Algebra ℝ A] (x y : A) : A :=
  (2⁻¹ : ℝ) • (x * y + y * x)

/-- Coercion from the additive subgroup of self-adjoint elements, bundled as a real-linear map. -/
def saVal (A : Type*) [Ring A] [Algebra ℝ A] [StarRing A] [StarModule ℝ A] :
    selfAdjoint A →ₗ[ℝ] A where
  toFun := Subtype.val
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

/-- A word identity in the small free algebra evaluates in any universe. -/
private theorem eval_represents {A : Type*} [Ring A] [Algebra ℝ A]
    {w : List (Fin 3)} {ts : List (ℝ × Monomial (Fin 3))} (h : Represents w ts) (a : Fin 3 → A) :
    evalWord a w + evalWord a w.reverse =
      (ts.map fun t ↦ t.1 • t.2.eval assocJordan a).sum := by
  let L : FreeAlgebra ℝ (Fin 3) →ₐ[ℝ] A := FreeAlgebra.lift ℝ a
  have hw (u : List (Fin 3)) : L ((u.map (FreeAlgebra.ι ℝ)).prod) = evalWord a u := by
    rw [map_list_prod, List.map_map]
    simp [evalWord, Function.comp_def, L]
  have ht (t : Monomial (Fin 3)) :
      L (t.eval assocJordan (FreeAlgebra.ι ℝ)) = t.eval assocJordan a := by
    induction t with
    | var i => exact FreeAlgebra.lift_ι_apply a i
    | fork u v hu hv => simp only [Monomial.eval, assocJordan, map_smul, map_add, map_mul, hu, hv]
  have he := congrArg L (h (FreeAlgebra ℝ (Fin 3)) (FreeAlgebra.ι ℝ))
  change L (_ + _) = L ((ts.map fun t ↦ t.1 • t.2.eval assocJordan (FreeAlgebra.ι ℝ)).sum) at he
  simpa only [map_add, hw, map_list_sum, List.map_map, Function.comp_def, map_smul, ht] using he

/-- Evaluation commutes with any realization that preserves the Jordan product. -/
private theorem eval_realization {A B : Type*} [Ring A] [Algebra ℝ A] [StarRing A]
    [StarModule ℝ A] (j : B → selfAdjoint A) (m : B → B → B)
    (hj : ∀ x y, j (m x y) = jordanMul (j x) (j y)) (a : Fin 3 → B) (t : Monomial (Fin 3)) :
    (j (t.eval m a)).val = t.eval assocJordan (fun i ↦ (j (a i)).val) := by
  induction t with
  | var i => rfl
  | fork l r hl hr => simp only [Monomial.eval, hj, coe_jordanMul, assocJordan, hl, hr]

/-- Transfer a single reversible word through the two evaluations. -/
theorem transfer_word (h : Small v η δ) (ht : 0 < budget η δ) (p : Signed v)
    {n : ℕ} (j : JBModel s →ₗ[ℝ] SA (EuclideanSpace ℂ (Fin n)))
    (hm : ∀ x y, j (x * y) = jordanMul (j x) (j y)) (a : Fin 3 → JBModel s)
    (ha : ∀ i, ‖a i‖ ≤ 1) (w : List (Fin 3)) (hw : w ≠ []) (hk : w.length ≤ 11) :
    let b := fun i ↦ (j (a i)).val
    let c := fun i ↦ (p.D (a i) : Op E)
    ∃ q : JBModel s, (j q).val = evalWord b w + evalWord b w.reverse ∧
      ‖Φ (evalWord c w + evalWord c w.reverse) - (p.D q : Op E)‖ ≤
        (3 * monomialGrowth ^ 10 * reversalGrowth ^ 11) * budget η δ := by
  dsimp only
  obtain ⟨ts, hrep, hdeg, hmass⟩ := boundedReversal w hw hk
  let m := fun (t : ℝ × Monomial (Fin 3)) ↦ t.2.eval (· * ·) a
  let X := fun (t : ℝ × Monomial (Fin 3)) ↦ t.2.eval jordanMul (fun i ↦ p.D (a i))
  let q := (ts.map fun t ↦ t.1 • m t).sum
  let J := (saVal _).comp j
  let D := (saVal _).comp p.D
  let coeE := saVal (Op E)
  let F := (Φ.restrictScalars ℝ).comp coeE
  have hJ (t : ℝ × Monomial (Fin 3)) : J (m t) =
      t.2.eval assocJordan (fun i ↦ (j (a i)).val) := eval_realization j (· * ·) hm a t.2
  have hX (t : ℝ × Monomial (Fin 3)) : (X t : Op E) =
      t.2.eval assocJordan (fun i ↦ (p.D (a i) : Op E)) :=
    eval_realization id jordanMul (fun _ _ ↦ rfl) (fun i ↦ p.D (a i)) t.2
  refine ⟨q, ?_, ?_⟩
  · change J q = _
    simpa only [q, map_list_sum, List.map_map, Function.comp_def, map_smul, hJ] using
      (eval_represents hrep (fun i ↦ (j (a i)).val)).symm
  · rw [eval_represents hrep]
    have hsum : ‖F ((ts.map fun t ↦ t.1 • X t).sum) - D q‖ ≤
        (ts.map fun t ↦ |t.1|).sum * (3 * monomialGrowth ^ 10 * budget η δ) := by
      have hterm (t : ℝ × Monomial (Fin 3)) (ht' : t ∈ ts) :
          ‖F (X t) - D (m t)‖ ≤ 3 * monomialGrowth ^ 10 * budget η δ := by
        refine (monomialTransfer h ht p a ha t.2).trans ?_
        have hpot := pow_le_pow_right₀ (show 1 ≤ monomialGrowth by norm_num [monomialGrowth])
          (show t.2.degree - 1 ≤ 10 by rw [hdeg t ht']; omega)
        exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hpot (by norm_num)) ht.le
      have hbound (us : List (ℝ × Monomial (Fin 3))) (hs : ∀ t ∈ us, t ∈ ts) :
          ‖F ((us.map fun t ↦ t.1 • X t).sum) - D ((us.map fun t ↦ t.1 • m t).sum)‖ ≤
            (us.map fun t ↦ |t.1|).sum * (3 * monomialGrowth ^ 10 * budget η δ) := by
        induction us with
        | nil => simp
        | cons t us ih =>
          simp only [List.map_cons, List.sum_cons, map_add, map_smul, add_mul]
          rw [add_sub_add_comm, ← smul_sub]
          refine (norm_add_le _ _).trans
            (add_le_add ?_ (ih fun u hu ↦ hs u (List.mem_cons_of_mem _ hu)))
          rw [norm_smul, Real.norm_eq_abs]
          exact mul_le_mul_of_nonneg_left (hterm t (hs t (List.mem_cons_self ..))) (abs_nonneg _)
      exact hbound ts fun _ ht' ↦ ht'
    have hsum' : (↑((ts.map fun t ↦ t.1 • X t).sum) : Op E) =
        (ts.map fun t ↦ t.1 • t.2.eval assocJordan (fun i ↦ (p.D (a i) : Op E))).sum := by
      have hX' (t : ℝ × Monomial (Fin 3)) : coeE (X t) =
          t.2.eval assocJordan (fun i ↦ (p.D (a i) : Op E)) := hX t
      change coeE _ = _
      simp only [map_list_sum, List.map_map, Function.comp_def, map_smul, hX']
    change ‖Φ _ - D q‖ ≤ _
    rw [← hsum']
    refine hsum.trans ?_
    rw [show 3 * monomialGrowth ^ 10 * reversalGrowth ^ 11 * budget η δ =
      reversalGrowth ^ 11 * (3 * monomialGrowth ^ 10 * budget η δ) by ring]
    refine mul_le_mul_of_nonneg_right
      (hmass.trans (pow_le_pow_right₀ (by norm_num [reversalGrowth]) hk)) ?_
    exact mul_nonneg (by norm_num [monomialGrowth]) ht.le

end AlmostIdempotent.Factorization.Sandwich
