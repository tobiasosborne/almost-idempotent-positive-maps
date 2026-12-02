/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.RealRepair.Lift
public import AlmostIdempotent.Factorization.StateRepair
public import AlmostIdempotent.Factorization.RealRepair.Compression

/-!
# Positive readout at a single real matrix anchor

## Implementation notes

We polarize the two outside factors of the compression in the real operator space.
The resulting quadratic form depends linearly on the middle factor.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.RealRepair

open HermMat RepairSums

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ} {n : ℕ}

/-- A unital positive functional is contractive on self-adjoint operators. -/
private theorem state_bound (σ : SA E →ₗ[ℝ] ℝ) (hu : σ 1 = 1)
    (hp : ∀ X, 0 ≤ X → 0 ≤ σ X) (X : SA E) : |σ X| ≤ ‖X‖ := by
  have h₁ : 0 ≤ ‖X‖ • (1 : SA E) - X := by
    apply sub_nonneg.mpr
    change (X : Op E) ≤ ‖(X : Op E)‖ • (1 : Op E)
    simpa only [Algebra.algebraMap_eq_smul_one] using X.property.le_algebraMap_norm_self
  have h₂ : 0 ≤ X + ‖X‖ • (1 : SA E) := by
    apply neg_le_iff_add_nonneg.mp
    change -(‖(X : Op E)‖ • (1 : Op E)) ≤ X
    simpa only [Algebra.algebraMap_eq_smul_one] using X.property.neg_algebraMap_norm_le_self
  have hl := hp _ h₁
  have hr := hp _ h₂
  simp only [map_sub, map_smul, map_add, hu, smul_eq_mul, mul_one] at hl hr
  exact abs_le.mpr ⟨by linarith, by linarith⟩

/-- The diagonal of the polarized compressed vector evaluation. -/
private noncomputable def compressedForm (h : Data Φ η) (σ : SA E →ₗ[ℝ] ℝ)
    (L : (Fin n → ℝ) →ₗ[ℝ] SA E) (X : SA E) : QuadraticForm ℝ (Fin n → ℝ) :=
  σ.compQuadraticMap (LinearMap.BilinMap.toQuadraticMap (sandwichBilin h L X))

/-- On the diagonal the compressed form evaluates the positive sandwich. -/
private theorem compressedForm_apply (h : Data Φ η) (σ : SA E →ₗ[ℝ] ℝ)
    (L : (Fin n → ℝ) →ₗ[ℝ] SA E) (X : SA E) (u : Fin n → ℝ) :
    compressedForm h σ L X u = σ (compress h (L u) X) :=
  congrArg σ (sandwichBilin_self ..)

/-- The matrix representing the compressed form is linear in its input operator. -/
private noncomputable def readout (h : Data Φ η) (σ : SA E →ₗ[ℝ] ℝ)
    (L : (Fin n → ℝ) →ₗ[ℝ] SA E) : SA E →ₗ[ℝ] HermMat ℝ n where
  toFun X := ofRealQuadraticForm (compressedForm h σ L X)
  map_add' X Y := ext_realEval fun u ↦ by simp [realEval_ofRealQuadraticForm, compressedForm_apply]
  map_smul' t X := ext_realEval fun u ↦ by simp [realEval_ofRealQuadraticForm, compressedForm_apply]

/-- Vector evaluation of the readout. -/
private theorem readout_eval (h : Data Φ η) (σ : SA E →ₗ[ℝ] ℝ)
    (L : (Fin n → ℝ) →ₗ[ℝ] SA E) (X : SA E) (u : Fin n → ℝ) :
    realEval u (readout h σ L X) = σ (compress h (L u) X) :=
  (realEval_ofRealQuadraticForm _ _).trans (compressedForm_apply ..)

/-- Replacing the repaired state by the anchor evaluation on a transferred sandwich. -/
private theorem readout_error (h : Small v η δ) (p : Signed v) (f : JBModel s →ₗ[ℝ] ℝ)
    (σ : SA E →ₗ[ℝ] ℝ) (hσ : ∀ X, |σ X| ≤ ‖X‖)
    (hc : Close (2 * budget η δ) σ (fun X ↦ f (p.T X))) (a y : JBModel s) :
    |σ (compress h.data (p.D a) (p.D y)) - f (quadratic a y)| ≤
      344 * budget η δ * (‖a‖ ^ 2 * ‖y‖) := by
  let Z := compress h.data (p.D a) (p.D y)
  let Y := p.D (quadratic a y)
  let m := ‖a‖ ^ 2 * ‖y‖
  have hm : 0 ≤ m := by dsimp [m]; positivity
  have ht := h.delta_nonneg.trans h.budget_bounds.2.1
  have hb : budget η δ ≤ 1 / 1000 := h.small.trans (by norm_num [normalizeThreshold, sandwichConst])
  have he : ‖Z - Y‖ ≤ 340 * budget η δ * m := by
    have hq := quadraticTransfer h p a y
    unfold quadraticConst at hq
    calc
      _ ≤ 340 * budget η δ * ‖a‖ ^ 2 * ‖y‖ := hq
      _ = _ := by simp only [m]; ring
  have hZ : ‖Z‖ ≤ (101 / 100) ^ 3 * m := by
    apply (norm_compress_le ..).trans
    calc
      _ ≤ ((101 / 100) * ‖a‖) ^ 2 * ((101 / 100) * ‖y‖) := by
        gcongr <;> apply h.forward_bound
      _ = _ := by dsimp [m]; ring
  have hY : ‖Y‖ ≤ 2 * m := by
    have h1 : ‖Y‖ ≤ ‖Z‖ + ‖Z - Y‖ := by
      calc
        ‖Y‖ = ‖Z - (Z - Y)‖ := by rw [sub_sub_cancel]
        _ ≤ ‖Z‖ + ‖Z - Y‖ := norm_sub_le _ _
    nlinarith [mul_le_mul_of_nonneg_right hb hm]
  have hrep := hc Y
  change |σ Y - f (p.T (p.D (quadratic a y)))| ≤ _ at hrep
  rw [(signedBounds h p).2.2.1] at hrep
  have herr := hσ (Z - Y)
  rw [map_sub] at herr
  calc
    _ ≤ |σ Z - σ Y| + |σ Y - f (quadratic a y)| := abs_sub_le ..
    _ ≤ 340 * budget η δ * m + 2 * budget η δ * (2 * m) :=
      add_le_add (herr.trans he) (hrep.trans (by gcongr))
    _ = _ := by ring

/-- The positive matrix readout anchored at coordinate `j`. -/
theorem anchored (h : Small v η δ) (p : Signed v) (i : Fin s.real.length)
    (j : Fin (s.real.get i)) :
    ∃ W : SA E →ₗ[ℝ] HermMat ℝ (s.real.get i), DecPos W ∧
      (∀ X, ‖W X‖ ≤ 36 * ‖X‖) ∧ Close (3096 * budget η δ) (fun y ↦ W (p.D y)) (realGet i) := by
  let e : Fin (s.real.get i) → ℝ := Pi.single j 1
  let f := (realEval e).comp (get i)
  have he : ‖WithLp.toLp 2 e‖ ^ 2 = 1 := by
    rw [← realEval_one]
    simp [realEval, e]
  have hfu : f 1 = 1 := (realEval_one e).trans he
  have hf (y : JBModel s) : |f y| ≤ ‖y‖ := by
    have hb := (norm_le_iff_realEval (get i y) (norm_nonneg _)).mp le_rfl e
    rw [he, mul_one] at hb
    exact hb.trans (norm_get_le ..)
  obtain ⟨_, hTu, _, _, hD, hT⟩ := signedBounds h p
  have ht := h.delta_nonneg.trans h.budget_bounds.2.1
  obtain ⟨σ, hu, hp, hc⟩ := stateRepair (f.comp p.T) (by simpa [hTu] using hfu)
    (a := 2 * budget η δ) (by positivity) (fun X ↦ (hf _).trans (hT X))
  let A := (insert i).comp (lift j)
  let L := p.D.comp A
  have hA (u) : ‖A u‖ ≤ 3 * ‖WithLp.toLp 2 u‖ := by
    change ‖insert i (lift j u)‖ ≤ _
    rw [norm_insert]
    exact norm_lift_le j u
  have hL (u) : ‖L u‖ ≤ 6 * ‖WithLp.toLp 2 u‖ := by
    calc
      _ ≤ (1 + δ) * ‖A u‖ := hD _
      _ ≤ (1 + δ) * (3 * ‖WithLp.toLp 2 u‖) :=
        mul_le_mul_of_nonneg_left (hA u) (by linarith [h.delta_nonneg])
      _ ≤ 2 * (3 * ‖WithLp.toLp 2 u‖) :=
        mul_le_mul_of_nonneg_right (by linarith [h.delta_lt]) (by positivity)
      _ = _ := by ring
  refine ⟨readout h.data σ L, fun X hX ↦ (isSquare_iff_realEval _).2 fun u ↦ ?_, ?_, ?_⟩
  · rw [readout_eval]
    exact hp _ (compress_pos _ _ _ hX)
  · intro X
    apply (norm_le_iff_realEval _ (by positivity)).2
    intro u
    rw [readout_eval]
    calc
      _ ≤ ‖compress h.data (L u) X‖ := state_bound σ hu hp _
      _ ≤ ‖L u‖ ^ 2 * ‖X‖ := norm_compress_le ..
      _ ≤ (6 * ‖WithLp.toLp 2 u‖) ^ 2 * ‖X‖ := by gcongr; exact hL u
      _ = _ := by ring
  · intro y
    apply (norm_le_iff_realEval _ (by positivity)).2
    intro u
    rw [map_sub, readout_eval, show realGet i y = get i y from rfl,
      ← eval_anchor_quadratic i j u y]
    calc
      _ ≤ 344 * budget η δ * (‖A u‖ ^ 2 * ‖y‖) :=
        readout_error h p f σ (state_bound σ hu hp) hc _ _
      _ ≤ 344 * budget η δ * ((3 * ‖WithLp.toLp 2 u‖) ^ 2 * ‖y‖) := by gcongr; exact hA u
      _ = _ := by ring

end AlmostIdempotent.Factorization.RealRepair
