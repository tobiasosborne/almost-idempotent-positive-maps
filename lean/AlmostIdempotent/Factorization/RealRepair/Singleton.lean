/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.RealRepair.Mask
public import AlmostIdempotent.Factorization.RealRepair.Lift
public import AlmostIdempotent.Factorization.RealRepair.Compression
public import AlmostIdempotent.ForMathlib.Analysis.Normed.Module.FiniteMean
public import AlmostIdempotent.Jordan.Models.ModelLaws

/-!
# Covariance of the positive singleton encoders

## Implementation notes

For the singleton maps a column sign occurs twice and cancels. Cyclic
permutations already send a specified column uniformly to every column.
The higher-degree error polynomial only requires a bound for each permutation.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.RealRepair

open Matrix HermMat RepairSums
open scoped Matrix

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ} {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}
variable {n : ℕ}

/-- The supported block inclusion places the input in its coordinate. -/
theorem insert_apply (i : Fin s.real.length) (x : HermMat ℝ (s.real.get i)) :
    insert i x = ((0, Pi.single i x, 0) : JBModel s) := rfl

/-- The supported block inclusion respects the Jordan product. -/
theorem insert_mul (i : Fin s.real.length) (x y : HermMat ℝ (s.real.get i)) :
    insert i (x * y) = insert i x * insert i y := by
  classical
  let := UnitalJBAlgebra.ofLaws (JBModel.unitalJBLaws s)
  have h0 := congrArg (fun z : JBModel s ↦ z.2.2) (mul_zero (0 : JBModel s))
  rw [insert_apply, insert_apply, insert_apply, Prod.mk_mul_mk, Prod.mk_mul_mk, mul_zero,
    Pi.single_mul]
  exact congrArg (Prod.mk 0) (congrArg (Prod.mk _) h0.symm)

/-- A supported quadratic representation on two supported inputs. -/
theorem insert_quadratic (i : Fin s.real.length) (a b : HermMat ℝ (s.real.get i)) :
    insert i (quadratic a b) = quadratic (insert i a) (insert i b) := by
  unfold quadratic
  rw [map_sub, map_nsmul, insert_mul, insert_mul, insert_mul, insert_mul]

/-- A coordinate projection is idempotent. -/
theorem proj_idem (q : Finset (Fin n)) : proj q * proj q = proj q := by
  apply HermMat.ext
  rw [square_val]
  change diagonal _ * diagonal _ = diagonal _
  rw [diagonal_mul_diagonal]
  congr 1
  funext k
  by_cases hk : k ∈ q <;> simp [hk]

/-- Nonnegative real multiples of positive self-adjoint operators are positive. -/
theorem smul_nonneg_SA {c : ℝ} (hc : 0 ≤ c) {X : SA E} (hX : 0 ≤ X) : 0 ≤ c • X := by
  change (0 : Op E) ≤ c • (X : Op E)
  exact smul_nonneg hc hX

/-- Translating the signed image of an idempotent by half the norm defect makes it positive. -/
private theorem shifted_pos (h : Small v η δ) (p : Signed v) (a : JBModel s) (ha : a * a = a) :
    0 ≤ p.D a + (δ / 2) • (1 : SA E) := by
  let := UnitalJBAlgebra.ofLaws (JBModel.unitalJBLaws s)
  let b := a + a - 1
  have hb : b * b = 1 := by
    simp only [b, sub_mul, mul_sub, mul_add, add_mul, ha, one_mul, mul_one]
    abel
  have hunit := IsJBNorm.norm_sq (1 : JBModel s)
  rw [one_mul] at hunit
  have hs := IsJBNorm.norm_sq b
  rw [hb] at hs
  have hu : ‖(1 : JBModel s)‖ ≤ 1 := by nlinarith [hunit]
  have hn : ‖b‖ ≤ 1 := by
    have hb2 : ‖b‖ ^ 2 ≤ 1 := hs ▸ hu
    exact (abs_le.mp ((sq_le_one_iff_abs_le_one _).mp hb2)).2
  have hD := ((signedBounds h p).2.2.2.2.1 b).trans
    (mul_le_of_le_one_right (by linarith [h.delta_nonneg]) hn)
  have he : -((1 + δ) • (1 : Op E)) ≤ p.D b := by
    refine le_trans (neg_le_neg (smul_le_smul_of_nonneg_right hD zero_le_one)) ?_
    simpa [Algebra.algebraMap_eq_smul_one] using (p.D b).property.neg_algebraMap_norm_le_self
  have hpos := smul_nonneg (show (0 : ℝ) ≤ 2⁻¹ by norm_num) (sub_nonneg.mpr he)
  change 0 ≤ (p.D a : Op E) + (δ / 2) • (1 : Op E)
  convert hpos using 1
  simp only [b, map_sub, map_add, (signedBounds h p).1, AddSubgroup.coe_sub,
    AddSubgroup.coe_add, selfAdjoint.val_one, sub_neg_eq_add, add_smul, one_smul,
    smul_sub, smul_add, smul_smul]
  module

/-- Contract a bilinear form with a symmetric covariance matrix. -/
noncomputable def covariance {V : Type*} [AddCommGroup V] [Module ℝ V]
    (B : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ) →ₗ[ℝ] V) : HermMat ℝ n →ₗ[ℝ] V :=
  ∑ k, ∑ l, (LinearMap.proj l ∘ₗ LinearMap.proj k ∘ₗ valMap).smulRight
    (B (Pi.single k 1) (Pi.single l 1))

/-- The covariance of the columns of a symmetric square root is its square. -/
theorem covariance_square {V : Type*} [AddCommGroup V] [Module ℝ V]
    (B : (Fin n → ℝ) →ₗ[ℝ] (Fin n → ℝ) →ₗ[ℝ] V) (y : HermMat ℝ n) :
    covariance B (y * y) = ∑ j, B (fun k ↦ y.val k j) (fun k ↦ y.val k j) := by
  have he (j : Fin n) : (fun k ↦ y.val k j) = ∑ k, y.val k j • Pi.single k (1 : ℝ) := by
    ext k
    simp [Pi.single_apply, Finset.sum_apply]
  have hsq (k l : Fin n) : (y * y).val k l = ∑ j, y.val k j * y.val l j := by
    rw [square_val, Matrix.mul_apply]
    exact Finset.sum_congr rfl fun j _ ↦ by rw [y.isHermitian.isSymm.apply l j]
  have hc : covariance B (y * y) =
      ∑ k, ∑ l, (y * y).val k l • B (Pi.single k 1) (Pi.single l 1) := by
    simp only [covariance, LinearMap.sum_apply, LinearMap.smulRight_apply, LinearMap.comp_apply,
      LinearMap.proj_apply]
    rfl
  rw [hc]
  simp_rw [he, map_sum, map_smul, LinearMap.sum_apply, LinearMap.smul_apply, Finset.smul_sum,
    smul_smul, hsq, Finset.sum_smul]
  conv_rhs => enter [2, j]; rw [Finset.sum_comm]
  conv_rhs => rw [Finset.sum_comm]
  conv_rhs => enter [2, b]; rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun k _ ↦ Finset.sum_congr rfl fun l _ ↦
    Finset.sum_congr rfl fun j _ ↦ ?_
  rw [mul_comm]

/-- Signed block coordinate inclusion. -/
noncomputable def signedBlock (p : Signed v) (i : Fin s.real.length) := p.D.comp (insert i)

/-- The positive singleton map at one distinguished column. -/
noncomputable def singleton (h : Small v η δ) (p : Signed v) (i : Fin s.real.length)
    (j : Fin (s.real.get i)) : HermMat ℝ (s.real.get i) →ₗ[ℝ] SA E :=
  (s.real.get i : ℝ)⁻¹ • covariance (sandwichBilin h.data ((signedBlock p i).comp (lift j))
    (signedBlock p i (proj {j}) + (δ / 2) • (1 : SA E)))

/-- The positive matrix encoder is the sum over the distinguished columns. -/
noncomputable def singletonSum (h : Small v η δ) (p : Signed v) (i : Fin s.real.length) :
    HermMat ℝ (s.real.get i) →ₗ[ℝ] SA E := ∑ j, singleton h p i j

/-- The positive shift in the middle makes every singleton map positive. -/
theorem singletonSum_pos (h : Small v η δ) (p : Signed v) (i : Fin s.real.length) :
    EncPos (singletonSum h p i) := by
  intro y
  simp only [singletonSum, singleton, LinearMap.sum_apply, LinearMap.smul_apply,
    covariance_square, sandwichBilin_self]
  refine Finset.sum_nonneg fun j _ ↦ smul_nonneg_SA (by positivity) ?_
  refine Finset.sum_nonneg fun k _ ↦ compress_pos _ _ _ ?_
  exact shifted_pos h p _ (by rw [← insert_mul, proj_idem])

/-- At a singleton the cyclic permutation mean is precisely the covariance contraction. -/
theorem singleton_mean (h : Small v η δ) (p : Signed v) (i : Fin s.real.length)
    [NeZero (s.real.get i)] (y : HermMat ℝ (s.real.get i)) (j : Fin (s.real.get i)) :
    Fintype.realMean (fun k : Fin (s.real.get i) ↦ compress h.data
      (signedBlock p i (mask (y.val.submatrix id (Equiv.addRight k)) {j}))
      (signedBlock p i (proj {j}) + (δ / 2) • 1)) = singleton h p i j (y * y) := by
  simp only [singleton, LinearMap.smul_apply, covariance_square, sandwichBilin_self,
    LinearMap.comp_apply, mask_singleton, Fintype.realMean, Fintype.card_fin]
  congr 1
  exact Equiv.sum_comp (Equiv.addLeft j)
    (fun k ↦ compress h.data (signedBlock p i (lift j fun l ↦ y.val l k))
      (signedBlock p i (proj {j}) + (δ / 2) • (1 : SA E)))

end AlmostIdempotent.Factorization.RealRepair
