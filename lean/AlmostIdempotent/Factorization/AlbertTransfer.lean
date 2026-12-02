/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.AlbertTransfer.Expansion
public import AlmostIdempotent.Factorization.AlbertTransfer.Sandwich
public import AlmostIdempotent.Factorization.Requirements
public import AlmostIdempotent.Inputs.Cohn
public import AlmostIdempotent.Inputs.McCrimmon
public import AlmostIdempotent.Jordan.Models.Instances

/-!
# Weighted transfer of a special identity

## Implementation notes
The test map is allowed to be nonunital on its summand.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {Φ : Op E →ₗ[ℂ] Op E} {η : ℝ}

/-- Absolute coefficient sum bound for G₈, ⟨2⟩3. -/
def glennieMass : ℝ := 324

/-- Growth per leaf in (A4). -/
def albertGrowth : ℝ := 100

/-- The A1 hypotheses in `t3-albert-effective`. -/
structure AlbertTest (u : Albert →ₗ[ℝ] rangeAlgebra Φ) : Prop where
  /-- A lower norm bound independent of the ambient dimension. -/
  lower : ∀ x, ‖x‖ / 2 ≤ ‖u x‖
  /-- Inputs of norm at most one map to the radius-two ball. -/
  upper : ∀ x, ‖u x‖ ≤ 2 * ‖x‖
  /-- Defect in the projected product. -/
  product : ∀ x y, ‖rangeMul Φ (u x) (u y) - u (x * y)‖ ≤ albertGamma * ‖x‖ * ‖y‖

/-- Range multiplication in the weighted seminorm, (A2), ⟨2⟩1. -/
theorem weightedRangeMul (h : Data Φ η) (hη : η ≤ albertEta) (b z : SA E)
    (hb : (b : Op E) ∈ rangeAlgebra Φ) (h₁ : ‖b‖ ≤ 1) :
    weighted Φ (jordanMul b z) ≤ 2 * weighted Φ z + 10 * Real.sqrt η * ‖z‖ := by
  rcases subsingleton_or_nontrivial E with hE | hE
  · rw [Subsingleton.elim z 0, norm_zero, mul_zero, add_zero]
    simp [weighted]
  exact weighted_jordan_range (albertHypotheses h hη) b z hb h₁

/-- Hermitian symmetrization with two errors costs half the sum of their left product bounds. -/
private theorem weighted_circ (h : N1.Hypotheses Φ η) (a b : Op E) :
    weighted Φ (N1.circ a b) ≤ (‖a‖ * weighted Φ b + ‖b‖ * weighted Φ a) / 2 := by
  rw [N1.circ, weighted_smul, abs_of_nonneg (by norm_num : 0 ≤ (2⁻¹ : ℝ))]
  linarith [weighted_add h (a*b) (b*a), weighted_mul_le h a b, weighted_mul_le h b a]

/-- At one bracket, split off the projected product and use (A2) on each mixed term. -/
private theorem fork_error (h : Data Φ η) (he : η ≤ albertEta) (hn : N1.Hypotheses Φ η)
    (u : Albert →ₗ[ℝ] rangeAlgebra Φ) (hu : AlbertTest u)
    (a b : Albert) (ha : ‖a‖ ≤ 1 / 2) (hb : ‖b‖ ≤ 1 / 2)
    (A B : SA E) (hA : ‖A‖ ≤ 1) (hB : ‖B‖ ≤ 1) :
    weighted Φ (N1.circ (A : Op E) B - (u (a * b) : Op E)) ≤
      3 * (weighted Φ ((A : Op E) - u a) + weighted Φ ((B : Op E) - u b)) +
        52 * Real.sqrt η + albertGamma := by
  let c : SA E := ⟨u a, N1.range_sa _⟩
  let d : SA E := ⟨u b, N1.range_sa _⟩
  let X := A - c
  let Y := B - d
  have hc : ‖c‖ ≤ 1 := (hu.upper a).trans (by linarith)
  have hd : ‖d‖ ≤ 1 := (hu.upper b).trans (by linarith)
  have hX : ‖X‖ ≤ 2 := (norm_sub_le A c).trans (by linarith)
  have hY : ‖Y‖ ≤ 2 := (norm_sub_le B d).trans (by linarith)
  let p := rangeMul Φ (u a) (u b)
  have h₁ := weightedRangeMul h he c Y (u a).property hc
  have h₂ := weightedRangeMul h he d X (u b).property hd
  have h₃ := weighted_circ hn (X : Op E) Y
  have h₄ : weighted Φ (N1.circ (c : Op E) d - (p : Op E)) ≤ 12 * Real.sqrt η :=
    weightedHole hn c d (u a).property (u b).property hc hd
  have h₅ : weighted Φ ((p : Op E) - u (a * b)) ≤ albertGamma := calc
    _ ≤ ‖p - u (a * b)‖ := weighted_le_norm hn _
    _ ≤ albertGamma * ‖a‖ * ‖b‖ := hu.product a b
    _ ≤ albertGamma * 1 * 1 := by gcongr <;> first | linarith | norm_num [albertGamma]
    _ = _ := by ring
  have split : N1.circ (A : Op E) B - u (a*b) =
      N1.circ (c : Op E) Y + N1.circ (d : Op E) X + N1.circ (X : Op E) Y +
        (N1.circ (c : Op E) d - (p : Op E)) + ((p : Op E) - u (a*b)) := by
    simp only [N1.circ, X, Y, (selfAdjoint (Op E)).coe_sub, mul_sub, sub_mul, smul_add, smul_sub]
    abel
  rw [split]
  apply (weighted_add hn _ _).trans
  apply (add_le_add_left (weighted_add hn _ _) _).trans
  apply (add_le_add_left (add_le_add_left (weighted_add hn _ _) _) _).trans
  apply (add_le_add_left (add_le_add_left (add_le_add_left (weighted_add hn _ _) _) _) _).trans
  change weighted Φ (jordanMul c Y) + weighted Φ (jordanMul d X) +
    weighted Φ (N1.circ (X : Op E) Y) + weighted Φ (N1.circ (c : Op E) d - (p : Op E)) +
    weighted Φ ((p : Op E) - u (a*b)) ≤
    3 * (weighted Φ X + weighted Φ Y) + 52 * Real.sqrt η + albertGamma
  have h₃' : weighted Φ (N1.circ (X : Op E) Y) ≤ weighted Φ X + weighted Φ Y := by
    apply h₃.trans
    have := mul_le_mul_of_nonneg_right (show ‖(X : Op E)‖ ≤ 2 from hX)
      (Real.sqrt_nonneg ‖Φ (star (Y : Op E) * Y)‖)
    have := mul_le_mul_of_nonneg_right (show ‖(Y : Op E)‖ ≤ 2 from hY)
      (Real.sqrt_nonneg ‖Φ (star (X : Op E) * X)‖)
    unfold weighted at *
    linarith
  linarith [mul_le_mul_of_nonneg_left hX (show 0 ≤ 10 * Real.sqrt η by positivity),
    mul_le_mul_of_nonneg_left hY (show 0 ≤ 10 * Real.sqrt η by positivity)]

/-- Scaling all leaves scales the Jordan tree by its degree. -/
private theorem model_eval_smul (t : ℝ) (a : Fin 3 → Albert) (w : Inputs.Monomial (Fin 3)) :
    w.eval (· * ·) (fun i ↦ t • a i) = t ^ w.degree • w.eval (· * ·) a := by
  induction w with
  | var i => simp [Inputs.Monomial.eval, Inputs.Monomial.degree]
  | fork v w hv hw =>
    simp [Inputs.Monomial.eval, Inputs.Monomial.degree, hv, hw, pow_add, smul_mul_assoc,
      mul_smul_comm, smul_smul, mul_comm (t ^ w.degree) (t ^ v.degree)]

/-- Every subtree has at least one leaf. -/
private theorem degree_pos (w : Inputs.Monomial (Fin 3)) : 0 < w.degree := by
  induction w with
  | var i => exact Nat.zero_lt_one
  | fork v w hv hw => change 0 < v.degree + w.degree; omega

/-- The normalized trees stay in the model half-ball and the ambient unit ball. -/
private theorem tree_bounds (u : Albert →ₗ[ℝ] rangeAlgebra Φ) (hu : AlbertTest u)
    (a : Fin 3 → Albert) (ha : ∀ i, ‖a i‖ ≤ 1) (w : Inputs.Monomial (Fin 3)) :
    ‖w.eval (· * ·) (fun i ↦ (2⁻¹ : ℝ) • a i)‖ ≤ 1/2 ∧
    ‖w.eval N1.circ (fun i ↦ (2⁻¹ : ℝ) • (u (a i) : Op E))‖ ≤ 1 ∧
    IsSelfAdjoint (w.eval N1.circ (fun i ↦ (2⁻¹ : ℝ) • (u (a i) : Op E))) := by
  let _ : NormSMulClass ℝ Albert := @NormedSpace.toNormSMulClass ℝ Albert _ _ _
  induction w with
  | var i =>
    simp only [Inputs.Monomial.eval, norm_smul, Real.norm_eq_abs,
      abs_inv, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
    refine ⟨by linarith [ha i], ?_, IsSelfAdjoint.smul (by simp [IsSelfAdjoint]) (N1.range_sa _)⟩
    change 2⁻¹ * ‖u (a i)‖ ≤ 1
    linarith [hu.upper (a i), ha i]
  | fork v w hv hw =>
    obtain ⟨hv, hv', hvs⟩ := hv
    obtain ⟨hw, hw', hws⟩ := hw
    refine ⟨(HermMat.unitalJBLaws.norm_mul_le _ _).trans ?_, (N1.circ_norm_le _ _).trans ?_, ?_⟩
    · exact (mul_le_mul hv hw (norm_nonneg _) (by norm_num)).trans (by norm_num)
    · simpa only [one_mul] using mul_le_mul hv' hw' (norm_nonneg _) zero_le_one
    · exact (jordanMul (⟨_, hvs⟩ : SA E) ⟨_, hws⟩).property

/-- Normalized monomial transfer, (A4), ⟨2⟩2. -/
theorem albertMonomial (h : Data Φ η) (hη : η ≤ albertEta)
    (u : Albert →ₗ[ℝ] rangeAlgebra Φ) (hu : AlbertTest u)
    (a : Fin 3 → Albert) (ha : ∀ i, ‖a i‖ ≤ 1) (w : Inputs.Monomial (Fin 3)) :
    weighted Φ (w.eval (fun x y : Op E ↦ (2⁻¹ : ℝ) • (x * y + y * x))
      (fun i ↦ (2⁻¹ : ℝ) • (u (a i) : Op E)) -
      ((2⁻¹ : ℝ) ^ w.degree) • (u (w.eval (· * ·) a) : Op E)) ≤
      albertGrowth ^ w.degree * (Real.sqrt η + albertGamma) := by
  rcases subsingleton_or_nontrivial E with hE | hE
  · rw [Subsingleton.elim (_ - _ : Op E) 0]
    simp only [weighted, star_zero, zero_mul, map_zero, norm_zero, Real.sqrt_zero]
    exact mul_nonneg (pow_nonneg (by norm_num [albertGrowth]) _)
      (add_nonneg (Real.sqrt_nonneg _) (by norm_num [albertGamma]))
  let hn := albertHypotheses h hη
  let a' := fun i ↦ (2⁻¹ : ℝ) • a i
  let A := fun i ↦ (2⁻¹ : ℝ) • (u (a i) : Op E)
  change weighted Φ (w.eval N1.circ A - _) ≤ _
  rw [← Submodule.coe_smul, ← map_smul, ← model_eval_smul]
  change weighted Φ (w.eval N1.circ A - u (w.eval (· * ·) a')) ≤ _
  let ε := Real.sqrt η + albertGamma
  have hε : 0 ≤ ε := add_nonneg (Real.sqrt_nonneg _) (by norm_num [albertGamma])
  induction w with
  | var i =>
    suffices 0 ≤ albertGrowth ^ (Inputs.Monomial.var i).degree * ε by
      simpa [Inputs.Monomial.eval, a', A, weighted, ε] using this
    exact mul_nonneg (pow_nonneg (by norm_num [albertGrowth]) _) hε
  | fork v w hv hw =>
    obtain ⟨hv₁,hv₂,hv₃⟩ := tree_bounds u hu a ha v
    obtain ⟨hw₁,hw₂,hw₃⟩ := tree_bounds u hu a ha w
    apply (fork_error h hη hn u hu _ _ hv₁ hw₁ ⟨_,hv₃⟩ ⟨_,hw₃⟩ hv₂ hw₂).trans
    have ht : 52 * Real.sqrt η + albertGamma ≤ 52 * ε := by
      dsimp [ε]; linarith [show 0 ≤ albertGamma by norm_num [albertGamma]]
    change _ ≤ albertGrowth ^ (v.degree + w.degree) * ε
    let k := v.degree + w.degree - 1
    have hg : 1 ≤ albertGrowth := by norm_num [albertGrowth]
    have hvk : v.degree ≤ k := by dsimp [k]; have := degree_pos w; omega
    have hwk : w.degree ≤ k := by dsimp [k]; have := degree_pos v; omega
    have hk : v.degree + w.degree = k + 1 := by dsimp [k]; have := degree_pos v; omega
    have H₁ := hv.trans (mul_le_mul_of_nonneg_right (pow_le_pow_right₀ hg hvk) hε)
    have H₂ := hw.trans (mul_le_mul_of_nonneg_right (pow_le_pow_right₀ hg hwk) hε)
    have H₃ := mul_le_mul_of_nonneg_right (one_le_pow₀ hg (n := k)) hε
    rw [hk, pow_succ]
    change 3 * (weighted Φ (v.eval N1.circ A - u (v.eval (· * ·) a')) +
      weighted Φ (w.eval N1.circ A - u (w.eval (· * ·) a'))) + 52 * Real.sqrt η + albertGamma ≤
        albertGrowth ^ k * 100 * ε
    linarith

/-- Sum the errors of signed terms using the triangle inequality. -/
private theorem polynomial_error (h : N1.Hypotheses Φ η) (T : Albert →ₗ[ℝ] Op E)
    (F : Inputs.Monomial (Fin 3) → Op E) (G : Inputs.Monomial (Fin 3) → Albert)
    (l : List GlennieExpansion.Term) (K : ℝ)
    (hK : ∀ t ∈ l, weighted Φ (F t.2 - T (G t.2)) ≤ K) :
    weighted Φ (GlennieExpansion.eval F l - T (GlennieExpansion.eval G l)) ≤ l.length * K := by
  induction l with
  | nil => simp [GlennieExpansion.eval, weighted]
  | cons t l ih =>
    obtain ⟨b,w⟩ := t
    have hh := hK (b,w) (List.mem_cons_self ..)
    have ht := ih (fun i hi ↦ hK _ (List.mem_cons_of_mem _ hi))
    have head : weighted Φ (GlennieExpansion.signed b (F w) -
        T (GlennieExpansion.signed b (G w))) ≤ K := by
      cases b
      · exact hh
      · change weighted Φ (-F w - T (-G w)) ≤ K
        rw [map_neg, show -F w - -T (G w) = -(F w - T (G w)) by abel, weighted_neg]
        exact hh
    change weighted Φ ((_ + GlennieExpansion.eval F l) -
      T (_ + GlennieExpansion.eval G l)) ≤ _
    rw [map_add, add_sub_add_comm]
    apply (weighted_add h _ _).trans
    simpa [add_mul, add_comm] using add_le_add head ht

/-- Apply the transfer to the 324 absolute coefficients of G₈, (A5). -/
theorem glennieUpper (h : Data Φ η) (hη : η ≤ albertEta)
    (u : Albert →ₗ[ℝ] rangeAlgebra Φ) (hu : AlbertTest u) (x y z : Albert)
    (hx : ‖x‖ ≤ 1) (hy : ‖y‖ ≤ 1) (hz : ‖z‖ ≤ 1) :
    weighted Φ (u (Inputs.glennie (· * ·) x y z) : Op E) ≤
      glennieMass * 2 ^ 8 * albertGrowth ^ 8 * (Real.sqrt η + albertGamma) := by
  let a : Fin 3 → Albert := ![x,y,z]
  let A := fun i ↦ (2⁻¹ : ℝ) • (u (a i) : Op E)
  let ε := Real.sqrt η + albertGamma
  have hε : 0 ≤ ε := add_nonneg (Real.sqrt_nonneg _) (by norm_num [albertGamma])
  rcases subsingleton_or_nontrivial E with hE | hE
  · rw [Subsingleton.elim (u _ : Op E) 0]
    simp only [weighted, star_zero, zero_mul, map_zero, norm_zero, Real.sqrt_zero]
    exact mul_nonneg (by norm_num [glennieMass, albertGrowth]) hε
  let T := (2⁻¹ : ℝ) ^ 8 • ((rangeAlgebra Φ).subtype.comp u)
  let m := LinearMap.mul ℝ (Op E)
  let j := (2⁻¹ : ℝ) • (m + m.flip)
  let f := Inputs.Monomial.eval (fun b c ↦ j b c) A
  let g := Inputs.Monomial.eval (· * ·) a
  have ha (i : Fin 3) : ‖a i‖ ≤ 1 := by fin_cases i <;> assumption
  have hl := polynomial_error (albertHypotheses h hη) T f g GlennieExpansion.terms
    (albertGrowth ^ 8 * ε) (by
      intro t ht
      have hw := albertMonomial h hη u hu a ha t.2
      rw [GlennieExpansion.degree_eq t ht] at hw
      exact hw)
  have hz' : GlennieExpansion.eval f GlennieExpansion.terms = 0 :=
    (GlennieExpansion.eval_terms j A).trans (Inputs.glennie_special _ _ _)
  have hg : GlennieExpansion.eval g GlennieExpansion.terms = Inputs.glennie (· * ·) x y z :=
    GlennieExpansion.eval_terms (LinearMap.mul ℝ Albert) a
  rw [hz', zero_sub, weighted_neg, hg, GlennieExpansion.length_eq] at hl
  change weighted Φ ((2⁻¹ : ℝ) ^ 8 • (u _ : Op E)) ≤ 324 * (albertGrowth ^ 8 * ε) at hl
  rw [weighted_smul] at hl
  norm_num only [abs_of_pos (by positivity : 0 < (2⁻¹ : ℝ)^8), inv_pow] at hl
  change _ ≤ 324 * 2 ^ 8 * albertGrowth ^ 8 * ε
  linear_combination 256 * hl

end AlmostIdempotent.Factorization
