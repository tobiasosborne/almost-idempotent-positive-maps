/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.Instances
public import AlmostIdempotent.Resets.Linearization

/-!
# Exact product estimates on the supremum direct sum

## Implementation notes

The square identity on a finite family follows by bounding each coordinate by the
square root of the supremum of the squares. This includes the empty family.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- Products are contractive in the supremum norm on a finite family. -/
private theorem piMulBound {ι : Type*} [Fintype ι] {X : ι → Type*}
    [∀ i, NormedAddCommGroup (X i)] [∀ i, Mul (X i)] [∀ i, IsJBNorm (X i)]
    (x y : ∀ i, X i) : ‖x * y‖ ≤ ‖x‖ * ‖y‖ := by
  apply (pi_norm_le_iff_of_nonneg (by positivity)).2
  intro i
  exact (IsJBNorm.norm_mul_le (x i) (y i)).trans
    (mul_le_mul (norm_le_pi_norm x i) (norm_le_pi_norm y i) (norm_nonneg _) (norm_nonneg _))

/-- Coordinatewise squares and products give the finite family its JB norm laws. -/
private local instance {ι : Type*} [Fintype ι] {X : ι → Type*}
    [∀ i, NormedAddCommGroup (X i)] [∀ i, Mul (X i)] [∀ i, IsJBNorm (X i)] :
    IsJBNorm (∀ i, X i) where
  norm_mul_le := piMulBound
  norm_sq x := by
    refine le_antisymm (by simpa only [sq] using piMulBound x x) ?_
    have h : ‖x‖ ≤ Real.sqrt ‖x * x‖ := by
      apply (pi_norm_le_iff_of_nonneg (Real.sqrt_nonneg _)).2
      intro i
      apply Real.le_sqrt_of_sq_le
      rw [← IsJBNorm.norm_sq]
      exact norm_le_pi_norm (x * x) i
    exact (pow_le_pow_left₀ (norm_nonneg _) h 2).trans_eq (Real.sq_sqrt (norm_nonneg _))
  norm_sq_le x y := by
    apply (pi_norm_le_iff_of_nonneg (norm_nonneg _)).2
    exact fun i ↦ (IsJBNorm.norm_sq_le (x i) (y i)).trans (norm_le_pi_norm (x*x+y*y) i)

/-- The maximum of two JB norms satisfies the JB norm axioms. -/
private local instance {X Y : Type*} [NormedAddCommGroup X] [Mul X] [IsJBNorm X]
    [NormedAddCommGroup Y] [Mul Y] [IsJBNorm Y] : IsJBNorm (X × Y) where
  norm_mul_le x y := by
    apply norm_prod_le_iff.mpr
    exact ⟨(IsJBNorm.norm_mul_le x.1 y.1).trans
      (mul_le_mul (norm_fst_le x) (norm_fst_le y) (norm_nonneg _) (norm_nonneg _)),
      (IsJBNorm.norm_mul_le x.2 y.2).trans
      (mul_le_mul (norm_snd_le x) (norm_snd_le y) (norm_nonneg _) (norm_nonneg _))⟩
  norm_sq x := by
    change max ‖x.1 * x.1‖ ‖x.2 * x.2‖ = (max ‖x.1‖ ‖x.2‖) ^ 2
    rw [IsJBNorm.norm_sq, IsJBNorm.norm_sq]
    rcases le_total ‖x.1‖ ‖x.2‖ with h | h
    · rw [max_eq_right h, max_eq_right (pow_le_pow_left₀ (norm_nonneg _) h 2)]
    · rw [max_eq_left h, max_eq_left (pow_le_pow_left₀ (norm_nonneg _) h 2)]
  norm_sq_le x y := max_le_max (IsJBNorm.norm_sq_le x.1 y.1) (IsJBNorm.norm_sq_le x.2 y.2)

/-- The supremum norm of the canonical model is a JB norm. -/
theorem modelJBNorm (s : ModelSpec) : IsJBNorm (JBModel s) := inferInstance

/-- The canonical model product as bilinear data. -/
noncomputable def modelMul (s : ModelSpec) : Product (JBModel s) :=
  LinearMap.mk₂ ℝ (· * ·) add_mul (by
    intro t x y
    refine Prod.ext ?_ (Prod.ext ?_ (Prod.ext ?_ (Prod.ext ?_ ?_)))
    · funext i
      exact smul_mul_assoc t (x.1 i) (y.1 i)
    · funext i
      exact smul_mul_assoc t (x.2.1 i) (y.2.1 i)
    · funext i
      exact smul_mul_assoc t (x.2.2.1 i) (y.2.2.1 i)
    · funext i
      exact smul_mul_assoc t (x.2.2.2.1 i) (y.2.2.2.1 i)
    · funext i
      exact smul_mul_assoc t (x.2.2.2.2 i) (y.2.2.2.2 i)) mul_add (by
    intro t x y
    refine Prod.ext ?_ (Prod.ext ?_ (Prod.ext ?_ (Prod.ext ?_ ?_)))
    · funext i
      exact mul_smul_comm t (x.1 i) (y.1 i)
    · funext i
      exact mul_smul_comm t (x.2.1 i) (y.2.1 i)
    · funext i
      exact mul_smul_comm t (x.2.2.1 i) (y.2.2.1 i)
    · funext i
      exact mul_smul_comm t (x.2.2.2.1 i) (y.2.2.2.1 i)
    · funext i
      exact mul_smul_comm t (x.2.2.2.2 i) (y.2.2.2.2 i))

/-- Evaluation of the bundled model product uses the given multiplication. -/
@[simp] theorem modelMul_apply (s : ModelSpec) (x y : JBModel s) : modelMul s x y = x * y := rfl

-- heartbeats: comparing the five concrete product instances with their JB parents at once.
set_option maxHeartbeats 600000 in
-- Each of the five coordinates has its own concrete multiplication instance.
/-- The exact model satisfies the Jordan identity coordinatewise. -/
theorem modelJordan (s : ModelSpec) (x y : JBModel s) :
    x * ((x * x) * y) = (x * x) * (x * y) := by
  simp only [Prod.ext_iff, funext_iff, Prod.fst_mul, Prod.snd_mul, Pi.mul_apply]
  exact ⟨fun i ↦ (IsJordan.lmul_lmul_comm_lmul (x.1 i) (y.1 i)).symm,
    fun i ↦ (IsJordan.lmul_lmul_comm_lmul (x.2.1 i) (y.2.1 i)).symm,
    fun i ↦ (IsJordan.lmul_lmul_comm_lmul (x.2.2.1 i) (y.2.2.1 i)).symm,
    fun i ↦ (IsJordan.lmul_lmul_comm_lmul (x.2.2.2.1 i) (y.2.2.2.1 i)).symm,
    fun i ↦ (IsJordan.lmul_lmul_comm_lmul (x.2.2.2.2 i) (y.2.2.2.2 i)).symm⟩

/-- The unit of any nontrivial model has norm one. -/
theorem modelNormOne (s : ModelSpec) [Nontrivial (JBModel s)] : ‖(1 : JBModel s)‖ = 1 := by
  have hn := (modelJBNorm s).norm_sq (1 : JBModel s)
  rw [one_mul] at hn
  have hpos : 0 < ‖(1 : JBModel s)‖ := norm_pos_iff.mpr (by
    intro he
    obtain ⟨x, hx⟩ := exists_ne (0 : JBModel s)
    exact hx (by simpa [he] using (one_mul x).symm))
  nlinarith

/-- Exact source axioms in a finite-dimensional nonzero model. -/
theorem modelExact (s : ModelSpec) [Nontrivial (JBModel s)] [FiniteDimensional ℝ (JBModel s)] :
    IsNormApproxJB 0 (modelMul s) 1 where
  finiteDimensional := inferInstance
  comm x y := by simp only [modelMul_apply, mul_comm x y]
  norm_mul_le x y := by simpa using (modelJBNorm s).norm_mul_le x y
  norm_sq_ge x := by simpa using ((modelJBNorm s).norm_sq x).ge
  norm_sq_le_norm_add x y := by simpa using (modelJBNorm s).norm_sq_le x y
  jordan x y := by
    simp only [modelMul_apply]
    rw [mul_comm _ x, mul_comm y x, modelJordan]
    simp
  unit x := by simp
  norm_unit := by simp [modelNormOne]

end AlmostIdempotent.N2
