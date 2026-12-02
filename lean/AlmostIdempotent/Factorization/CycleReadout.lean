/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.RectangularLift
public import AlmostIdempotent.Factorization.CycleMoments
public import AlmostIdempotent.Factorization.CycleReadout.Anchor
public import AlmostIdempotent.Factorization.Coordinates
public import AlmostIdempotent.Factorization.CycleReadout.Coordinates
public import AlmostIdempotent.Factorization.CycleReadout.Trace
public import AlmostIdempotent.Factorization.CycleReadout.Transfer

/-!
# Testing the directed-cycle decoder on the model

## Implementation notes
Phase averaging recovers a genuine hermitian output before the last precomposition with Φ.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Uniform readout operator bound in ⟨1⟩7. -/
def readoutNorm : ℝ := 150 ^ 2 * 12

/-- Readout on model inputs prior to composing with Φ, ⟨1⟩7 ⟨2⟩1–2. -/
def Readout {B : Type*} [NormedAddCommGroup B] [NormedSpace ℝ B] [Mul B]
    (p : Signed v) (get : JBModel s → B) (t : ℝ) :=
  ∃ W : SA E →ₗ[ℝ] B, DecPos W ∧ (∀ X, ‖W X‖ ≤ readoutNorm * ‖X‖) ∧
    Close ((12 * sandwichConst + 12) * t) (fun y ↦ W (p.D y)) get

/-- The state evaluated on a sandwich, polarized in its two rectangular inputs.
Taking the real part before the state gives a real trilinear kernel. -/
noncomputable def readoutKernel {V : Type*} [AddCommGroup V] [Module ℝ V]
    (Φ : Op E →ₗ[ℂ] Op E) (σ : SA E →ₗ[ℝ] ℝ) (Z : V →ₗ[ℝ] Op E) :
    V →ₗ[ℝ] V →ₗ[ℝ] Module.Dual ℝ (SA E) := by
  let f := σ.comp (realPart.comp (Φ.restrictScalars ℝ))
  let M (a b : V) : Module.Dual ℝ (SA E) :=
    { toFun := fun X ↦ f (star (Z a) * (X : Op E) * Z b)
      map_add' := fun X Y ↦ by change f (_ * (X.val + Y.val) * _) = _; simp [mul_add, add_mul]
      map_smul' := fun t X ↦ by
        change f (_ * (t • X.val) * _) = _
        simp [Algebra.mul_smul_comm, Algebra.smul_mul_assoc] }
  exact LinearMap.mk₂ ℝ M
    (by intros; ext X; simp [M, add_mul, star_add])
    (by intros; ext X; simp [M, Algebra.smul_mul_assoc])
    (by intros; ext X; simp [M, mul_add])
    (by intros; ext X; simp [M, Algebra.mul_smul_comm])

/-- The readout from a one-column lift agrees with the selected block on every
model input. All estimates before averaging carry one squared column length. -/
theorem RectLift.readout {F : Type} [NormedDivisionRing F] [NormedAlgebra ℝ F] [StarRing F]
    [StarModule ℝ F] [FiniteDimensional ℝ F] [∀ n, HermMat.StandardCase F n]
    {r : ℕ} (a : RectLift F 1 r) (o : ColumnDistribution F 1 r) (hpos : 0 < r)
    (hsp : N2.HermitianSpectralTheorem F) (re : F →ₗ[ℝ] ℝ) (hu : re 1 = 1)
    (hr : ∀ x : F, star x * x = algebraMap ℝ F (‖x‖ ^ 2))
    (hc : ∀ x y, re (x * y) = re (y * x))
    (h : Small v η δ) (hs : s.albert = 0) (p : Signed v) (ι : HermMat F r →ₗ[ℝ] JBModel s)
    (g : JBModel s →ₗ[ℝ] HermMat F r) (hi : ∀ x, ‖ι x‖ = ‖x‖) (him : ∀ x y, ι (x * y) = ι x * ι y)
    (hgi : ∀ x, g (ι x) = x) (hgm : ∀ x y, g (x * y) = g x * g y)
    (hg₁ : g 1 = 1) (hg : ∀ y, ‖g y‖ ≤ ‖y‖) : Readout p g (budget η δ) := by
  let f := (columnTest re a.V).comp g
  have hr' (x : F) : re (star x * x) = ‖x‖ ^ 2 := by
    rw [hr, Algebra.algebraMap_eq_smul_one, map_smul, hu, smul_eq_mul, mul_one]
  have hlen : ∑ i, ‖a.V i 0‖ ^ 2 = 1 := by
    rw [← column_length re hr', a.isometry, Matrix.one_apply_eq, hu]
  have hf₁ : f 1 = 1 := by
    change columnTest re a.V (g 1) = 1
    rw [hg₁]
    change re ((a.V.conjTranspose * (1 : Matrix (Fin r) (Fin r) F) * a.V) 0 0) = 1
    rw [Matrix.mul_one, a.isometry, Matrix.one_apply_eq, hu]
  have hf (y) : |f y| ≤ ‖y‖ := by
    have hh := abs_columnTest_le hsp re hu hr a.V (g y)
    rw [hlen, mul_one] at hh
    exact hh.trans (hg y)
  obtain ⟨σ, hp, hn, hσ⟩ := readoutAnchor h p f hf₁ hf
  let Z := (cycleZLinear (p.D (ι a.b) : Op E)).comp
    ((selfAdjoint.submodule ℝ (Op E)).subtype.comp (p.D.comp (ι.comp a.lift)))
  let Q := readoutKernel Φ σ Z
  have hQ (C X) : Q C C X = σ (realPart (Φ (star (Z C) * (X : Op E) * Z C))) := rfl
  apply o.readout_of_pointTests (n := readoutNorm) (c := (12 * sandwichConst + 12) * budget η δ)
    hpos hsp re hu (fun x ↦ (hc x _).trans (hr' x)) hc p g
    (by norm_num [readoutNorm]) (mul_nonneg (by norm_num [sandwichConst]) h.budget_nonneg) Q
  intro C
  let d := ∑ i, ‖C i 0‖ ^ 2
  have hd : 0 ≤ d := Finset.sum_nonneg fun _ _ ↦ sq_nonneg _
  have hA : ‖ι (a.lift C)‖ ^ 2 ≤ 12 * d := by
    rw [hi]
    have ht := a.bound C _ (Real.sqrt_nonneg _) (columnBound_single C)
    have hsq := pow_le_pow_left₀ (norm_nonneg _) ht 2
    change ‖a.lift C‖ ^ 2 ≤ (2 * Real.sqrt 3 * Real.sqrt d) ^ 2 at hsq
    simpa only [mul_pow, Real.sq_sqrt hd, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 3),
      show (2 : ℝ) ^ 2 * 3 = 12 by norm_num] using hsq
  have hb : ‖ι a.b‖ ≤ 1 := (hi _).le.trans a.b_bound
  have hZ : ‖Z C‖ ^ 2 ≤ readoutNorm * d := by
    have ht := pow_le_pow_left₀ (norm_nonneg _) (signedCycle_norm h p _ (ι (a.lift C)) hb) 2
    rw [mul_pow] at ht
    exact ht.trans ((mul_le_mul_of_nonneg_left hA (sq_nonneg _)).trans_eq (mul_assoc _ _ _).symm)
  refine ⟨fun X hX ↦ ?_, fun X ↦ ?_, fun y ↦ ?_⟩
  · rw [hQ]
    have hY := h.data.positive _
      (star_left_conjugate_nonneg (show (0 : Op E) ≤ X.val from hX) (Z C))
    apply hp
    change (0 : Op E) ≤ (realPart (Φ (star (Z C) * X.val * Z C))).val
    rwa [(IsSelfAdjoint.of_nonneg hY).coe_realPart]
  · rw [hQ]
    have hY := X.property.conjugate' (Z C)
    calc
      _ ≤ ‖Φ (star (Z C) * (X : Op E) * Z C)‖ := (hn _).trans (realPart.norm_le _)
      _ ≤ _ := h.data.positive.norm_map_le_of_isSelfAdjoint h.data.unital hY
      _ ≤ (‖Z C‖ * ‖X‖) * ‖Z C‖ := (norm_mul_le _ _).trans (mul_le_mul_of_nonneg_right
        (by
          change ‖star (Z C) * X.val‖ ≤ ‖Z C‖ * ‖X.val‖
          simpa only [norm_star] using norm_mul_le (star (Z C)) X.val) (norm_nonneg _))
      _ = ‖Z C‖ ^ 2 * ‖X‖ := by ring
      _ ≤ (readoutNorm * d) * ‖X‖ := mul_le_mul_of_nonneg_right hZ (norm_nonneg _)
      _ = d * (readoutNorm * ‖X‖) := by ring
  · obtain ⟨q, hq, hbq, ht⟩ := a.forwardModel (η := η) C hsp re hu hr' ι g hi him hgi hgm hs p y
    let x := realPart (Φ (star (Z C) * (p.D y : Op E) * Z C))
    have hx : ‖x - p.D q‖ ≤ (12 * sandwichConst * (d * ‖y‖)) * budget η δ := by
      apply h.le_mul_budget
        (mul_nonneg (by norm_num [sandwichConst]) (mul_nonneg hd (norm_nonneg _)))
      intro δ' h' hp'
      have hY := h'.data.positive.isSelfAdjoint_map ((p.D y).property.conjugate' (Z C))
      change ‖(x : Op E) - (p.D q : Op E)‖ ≤ _
      dsimp only [x]
      rw [hY.coe_realPart]
      calc
        _ ≤ _ := ht δ' h' hp'
        _ ≤ sandwichConst * budget η δ' * (12 * d) * ‖y‖ := by
          exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hA
            (mul_nonneg (by norm_num [sandwichConst]) hp'.le)) (norm_nonneg _)
        _ = _ := by ring
    have hDq : ‖p.D q‖ ≤ 2 * ((3 * d) * ‖y‖) := calc
      _ ≤ (1 + δ) * ‖q‖ := (signedBounds h p).2.2.2.2.1 _
      _ ≤ _ := mul_le_mul (by linarith [h.delta_lt]) hbq (norm_nonneg _) (by norm_num)
    have h₁ := (hn (x - p.D q)).trans hx
    rw [map_sub] at h₁
    have h₂ := (hσ q).trans (mul_le_mul_of_nonneg_left hDq
      (mul_nonneg (by norm_num) h.budget_nonneg))
    rw [hQ, ← hq]
    change |σ x - f q| ≤ d * (((12 * sandwichConst + 12) * budget η δ) * ‖y‖)
    exact (abs_sub_le (σ x) (σ (p.D q)) (f q)).trans ((add_le_add h₁ h₂).trans_eq (by ring))

open scoped Quaternion

/-- Complex phase average in formula (3), `t3-linear-general` ⟨1⟩7. -/
theorem complexReadout (h : Small v η δ) (hs : s.albert = 0)
    (p : Signed v)
    (i : Fin s.complex.length) (hr : 3 ≤ s.complex.get i) :
    Readout p (complexGet i) (budget η δ) := by
  let r := s.complex.get i
  have hr' : 0 < r := by change 3 ≤ r at hr; omega
  obtain ⟨a⟩ := complexRectLift (m := 1) (by decide) hr
  obtain ⟨o⟩ := complexColumnDistribution (m := 1) (by decide) hr'
  let g : JBModel s →ₗ[ℝ] HermMat ℂ r :=
    { toFun := complexGet i, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  apply a.readout o hr' N2.classicalSpectral.2.1 Complex.reLm (by rfl) complexStarSquare
    (fun x y ↦ by rw [mul_comm]) h hs p
    (complexInsertLinear i) g (complexInsertLinear_norm i) (complexInsertLinear_mul i)
  · intro x
    exact Pi.single_eq_same (M := fun j : Fin s.complex.length ↦ HermMat ℂ (s.complex.get j)) i x
  · exact fun _ _ ↦ rfl
  · rfl
  · intro y
    change ‖y.2.2.1 i‖ ≤ ‖y‖
    exact (norm_le_pi_norm _ i).trans <| (norm_fst_le _).trans <|
      (norm_snd_le _).trans (norm_snd_le _)

/-- Quaternionic phase average in formula (3), `t3-linear-general` ⟨1⟩7. -/
theorem quaternionReadout (h : Small v η δ) (hs : s.albert = 0)
    (p : Signed v)
    (i : Fin s.quaternion.length) (hr : 3 ≤ s.quaternion.get i) :
    Readout p (quaternionGet i) (budget η δ) := by
  let r := s.quaternion.get i
  have hr' : 0 < r := by change 3 ≤ r at hr; omega
  obtain ⟨a⟩ := quaternionRectLift (m := 1) (by decide) hr
  obtain ⟨o⟩ := quaternionColumnDistribution (m := 1) (by decide) hr'
  let g : JBModel s →ₗ[ℝ] HermMat ℍ[ℝ] r :=
    { toFun := quaternionGet i, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  apply a.readout o hr' N2.classicalSpectral.2.2 (QuaternionAlgebra.reₗ _ _ _) (by rfl)
    quaternionStarSquare
    (fun x y ↦ by change (x * y).re = (y * x).re; simp only [Quaternion.re_mul]; ring) h hs p
    (quaternionInsertLinear i) g (quaternionInsertLinear_norm i) (quaternionInsertLinear_mul i)
  · intro x
    exact Pi.single_eq_same
      (M := fun j : Fin s.quaternion.length ↦ HermMat ℍ[ℝ] (s.quaternion.get j)) i x
  · exact fun _ _ ↦ rfl
  · rfl
  · intro y
    change ‖y.2.2.2.1 i‖ ≤ ‖y‖
    exact (norm_le_pi_norm _ i).trans <| (norm_fst_le _).trans <|
      (norm_snd_le _).trans <| (norm_snd_le _).trans (norm_snd_le _)

end AlmostIdempotent.Factorization
