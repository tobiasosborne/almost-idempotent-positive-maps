/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.Matrix.Commutators
public import AlmostIdempotent.Resets.Averaging

/-!
# Lifting a bounded commutator logarithm through a cochain

## Implementation notes

For the normalized Jordan product, the commutator of two multiplication operators is
one quarter of the corresponding associative inner derivation. The first-order lift is
the sum of the four possible insertions in the two products of multipliers.
-/

@[expose] public section

open scoped Matrix

namespace AlmostIdempotent.N2

/-- Four times a Jordan multiplier commutator acts by the ordinary matrix commutator. -/
theorem four_smul_commutator_apply {K : Type} [Ring K] [StarRing K] [Algebra ℝ K]
    [StarModule ℝ K] {n : ℕ} (a b x : HermMat K n) :
    ((4 : ℝ) • (a * (b * x) - b * (a * x))).val =
      (a.val * b.val - b.val * a.val) * x.val - x.val * (a.val * b.val - b.val * a.val) := by
  simp only [HermMat.smul_val, HermMat.sub_val, HermMat.mul_val, smul_mul_assoc, mul_smul_comm,
    mul_add, add_mul, sub_mul, mul_sub, Matrix.mul_assoc]
  module

variable {J : Type*} [UnitalJBAlgebra J]

/-- First variation of one inner derivation. -/
private def liftPair (B : Product J) (a b : J) : Module.End ℝ J :=
  let m := LinearMap.mul ℝ J
  B a * m b + m a * B b - B b * m a - m b * B a

/-- Normalization and symmetry make the lift vanish on the unit. -/
private theorem liftPair_one (B : Product J) (hs : ∀ x y, B x y = B y x)
    (he : ∀ x, B 1 x = 0) (a b : J) : liftPair B a b 1 = 0 := by
  change B a (b * 1) + a * B b 1 - B b (a * 1) - b * B a 1 = 0
  simp [hs b 1, hs a 1, he, hs a b]

/-- Each commutator contributes four terms to the norm of the lift. -/
private theorem liftPair_norm (B : Product J) {k : ℝ} (hk : 0 ≤ k)
    (hB : ∀ x y, ‖B x y‖ ≤ k * ‖x‖ * ‖y‖) (a b x : J) :
    ‖liftPair B a b x‖ ≤ 4 * (‖a‖ * ‖b‖) * k * ‖x‖ := by
  have h₁ (u v : J) : ‖B u (v * x)‖ ≤ k * ‖u‖ * (‖v‖ * ‖x‖) :=
    (hB _ _).trans (mul_le_mul_of_nonneg_left (IsJBNorm.norm_mul_le _ _) (by positivity))
  have h₂ (u v : J) : ‖u * B v x‖ ≤ ‖u‖ * (k * ‖v‖ * ‖x‖) :=
    (IsJBNorm.norm_mul_le _ _).trans (mul_le_mul_of_nonneg_left (hB _ _) (norm_nonneg _))
  change ‖B a (b * x) + a * B b x - B b (a * x) - b * B a x‖ ≤ _
  have h₃ := norm_add_le (B a (b * x)) (a * B b x)
  have h₄ := norm_sub_le (B a (b * x) + a * B b x) (B b (a * x))
  have h₅ := norm_sub_le (B a (b * x) + a * B b x - B b (a * x)) (b * B a x)
  linarith [h₁ a b, h₁ b a, h₂ a b, h₂ b a]

/-- The sum of the unscaled Jordan commutators in a logarithm. -/
def jordanGenerator (S : List (J × J)) : Module.End ℝ J :=
  let m := LinearMap.mul ℝ J
  (S.map fun ab ↦ m ab.1 * m ab.2 - m ab.2 * m ab.1).sum

/-- The generator on Hermitian matrices is the derivative of conjugation by the
ordinary commutator logarithm. -/
theorem jordanGenerator_val {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
    {n : ℕ} [HermMat.StandardCase K n] (S : List (HermMat K n × HermMat K n)) (x : HermMat K n) :
    ((4 : ℝ) • (jordanGenerator S) x).val =
      commutatorLog S * x.val - x.val * commutatorLog S := by
  induction S with
  | nil => simp [jordanGenerator, commutatorLog]
  | cons ab S ih =>
    change ((4 : ℝ) • ((ab.1 * (ab.2 * x) - ab.2 * (ab.1 * x)) + jordanGenerator S x)).val =
      (_ + commutatorLog S) * x.val - x.val * (_ + commutatorLog S)
    rw [smul_add, HermMat.add_val, four_smul_commutator_apply, ih, add_mul, mul_add]
    abel

/-- The infinitesimal action of an endomorphism on a cochain. -/
def cochainDerivative (E : Module.End ℝ J) (B : Product J) (x y : J) : J :=
  E (B x y) - B (E x) y - B x (E y)

/-- The first variation along a sum of inner derivations has a normalized correction at
cost four per pair in norm and at the polarized Jordan cost in defect. -/
private theorem liftGenerator (ha : IsNormApproxJB 0 (LinearMap.mul ℝ J) (1 : J))
    (B : Product J) (hs : ∀ x y, B x y = B y x) (he : ∀ x, B 1 x = 0)
    {k D : ℝ} (hk : 0 ≤ k) (hB : ∀ x y, ‖B x y‖ ≤ k * ‖x‖ * ‖y‖)
    (hD : ∀ x y, ‖firstVariation B x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖) (S : List (J × J)) :
    let c := (S.map fun ab ↦ ‖ab.1‖ * ‖ab.2‖).sum
    let V := (S.map fun ab ↦ liftPair B ab.1 ab.2).sum
    V 1 = 0 ∧ (∀ x, ‖V x‖ ≤ 4 * c * k * ‖x‖) ∧ ∀ x y,
      ‖cochainDerivative (jordanGenerator S) B x y + coboundary V x y‖ ≤
        derivationFactor * c * D * ‖x‖ * ‖y‖ := by
  induction S with
  | nil => simp [jordanGenerator, cochainDerivative, coboundary]
  | cons ab S ih =>
    obtain ⟨a, b⟩ := ab
    obtain ⟨h1, hnorm, herr⟩ := ih
    simp only [List.map_cons, List.sum_cons]
    refine ⟨by simp [liftPair_one B hs he, h1], fun x ↦ ?_, fun x y ↦ ?_⟩
    · exact (norm_add_le _ _).trans ((add_le_add (liftPair_norm B hk hB a b x) (hnorm x)).trans_eq
        (by ring))
    · have hpair := linearizedDerivation ha B hs hD a b x y
      let m := LinearMap.mul ℝ J
      let e := m a * m b - m b * m a
      change ‖cochainDerivative e B x y + coboundary (liftPair B a b) x y‖ ≤ _ at hpair
      have hh := (norm_add_le _ _).trans (add_le_add hpair (herr x y))
      convert hh using 1
      · congr 1
        simp only [jordanGenerator, List.map_cons, List.sum_cons, cochainDerivative, coboundary,
          LinearMap.add_apply, map_add, add_mul, mul_add, e, m]
        abel
      · ring

/-- Exact JB axioms in the pointwise form used by the polarized derivation estimate. -/
private theorem exactProduct [FiniteDimensional ℝ J] (hne : (1 : J) ≠ 0) :
    IsNormApproxJB 0 (LinearMap.mul ℝ J) (1 : J) := by
  have hn := IsJBNorm.norm_sq (1 : J)
  rw [one_mul] at hn
  have h1 : ‖(1 : J)‖ = 1 := by
    rcases eq_zero_or_one_of_sq_eq_self hn.symm with h | h
    · exact False.elim (hne (norm_eq_zero.mp h))
    · exact h
  refine ⟨inferInstance, mul_comm, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro x y
    simpa using IsJBNorm.norm_mul_le x y
  · intro x
    simp [IsJBNorm.norm_sq]
  · intro x y
    simpa using IsJBNorm.norm_sq_le x y
  · intro x y
    change ‖(x * x * y) * x - (x * x) * (y * x)‖ ≤ _
    rw [mul_comm _ x, mul_comm y x, IsJordan.lmul_lmul_comm_lmul, sub_self]
    simp
  · intro x
    simp
  · simp [h1]

/-- A logarithm of ordinary commutator cost at most fifty has a first-order lift of the
actual conjugation generator. Its infinitesimal orbit error costs at most 5400 times D. -/
theorem logarithmLift [FiniteDimensional ℝ J] (hne : (1 : J) ≠ 0)
    (S : List (J × J)) (hS : (S.map fun ab ↦ ‖ab.1‖ * ‖ab.2‖).sum ≤ 50)
    (B : Product J) (b D : ℝ) (hb : 0 ≤ b) (hD : 0 ≤ D)
    (hs : ∀ x y, B x y = B y x) (he : ∀ x, B 1 x = 0)
    (hB : ∀ x y, ‖B x y‖ ≤ b * ‖x‖ * ‖y‖)
    (hF : ∀ x y, ‖firstVariation B x y‖ ≤ D * ‖x‖ ^ 3 * ‖y‖) :
    ∃ V : Module.End ℝ J, V 1 = 0 ∧ (∀ x, ‖V x‖ ≤ 4 * classicalRotationCost * b * ‖x‖) ∧
      ∀ x y, ‖(4 : ℝ) • cochainDerivative (jordanGenerator S) B x y + coboundary V x y‖ ≤
        derivationFactor * classicalRotationCost * D * ‖x‖ * ‖y‖ := by
  let V := (S.map fun ab ↦ liftPair B ab.1 ab.2).sum
  obtain ⟨h1, hn, hR⟩ := liftGenerator (exactProduct hne) B hs he hb hB hF S
  refine ⟨(4 : ℝ) • V, by simp [V, h1], fun x ↦ ?_, fun x y ↦ ?_⟩
  · change ‖(4 : ℝ) • V x‖ ≤ _
    rw [norm_smul]
    norm_num
    calc
      _ ≤ _ := mul_le_mul_of_nonneg_left (hn x) (by norm_num : (0 : ℝ) ≤ 4)
      _ ≤ 4 * (4 * 50 * b * ‖x‖) := by gcongr
      _ = _ := by unfold classicalRotationCost; ring
  · have hscale : coboundary ((4 : ℝ) • V) x y = (4 : ℝ) • coboundary V x y := by
      simp only [coboundary, LinearMap.smul_apply, smul_sub, smul_mul_assoc, mul_smul_comm]
    rw [hscale, ← smul_add, norm_smul]
    norm_num
    calc
      _ ≤ _ := mul_le_mul_of_nonneg_left (hR x y) (by norm_num : (0 : ℝ) ≤ 4)
      _ ≤ 4 * (derivationFactor * 50 * D * ‖x‖ * ‖y‖) := by
        unfold derivationFactor
        gcongr
      _ = _ := by unfold classicalRotationCost; ring

end AlmostIdempotent.N2
