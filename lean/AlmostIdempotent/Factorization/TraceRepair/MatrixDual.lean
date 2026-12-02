/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.TraceRepair.BlockDuality
public import AlmostIdempotent.Factorization.TraceRepair.SmallMatrix

/-!
# Trace duality for a small hermitian coordinate

## Implementation notes

Cyclicity is required only after taking the real part. This includes quaternionic matrices.
Diagonalizing a test matrix identifies its eigenvalues by testing the square pairing on
the eigenprojections.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization.SmallMatrix

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K] {n : ℕ}

local notation "M" => Matrix (Fin n) (Fin n) K
local notation "H" => HermMat K n

/-- The normalized real trace, extended to arbitrary square matrices. -/
private noncomputable def normalized (re : K →ₗ[ℝ] ℝ) : M →ₗ[ℝ] ℝ :=
  (n : ℝ)⁻¹ • re.comp (Matrix.traceLinearMap _ _ _)

omit [StarRing K] [StarModule ℝ K] in
/-- Cyclicity of the real trace follows by interchanging the two entry indices. -/
private theorem swap (re : K →ₗ[ℝ] ℝ) (hr : ∀ a b, re (a * b) = re (b * a)) (a b : M) :
    normalized re (a * b) = normalized re (b * a) := by
  change _ * re (a * b).trace = _ * re (b * a).trace
  congr 1
  simp only [Matrix.trace, Matrix.diag_apply, Matrix.mul_apply, map_sum]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ hr _ _

/-- Trace pairing as a real-linear map into the algebraic dual. -/
private noncomputable def pairing (re : K →ₗ[ℝ] ℝ) : H →ₗ[ℝ] Module.Dual ℝ H where
  toFun a := {
    toFun := fun b ↦ normalized re (a.val * b.val)
    map_add' := fun x y ↦ by simp [mul_add]
    map_smul' := fun t x ↦ by simp [Algebra.mul_smul_comm] }
  map_add' x y := by ext b; simp [add_mul]
  map_smul' t x := by ext b; simp [Algebra.smul_mul_assoc]

/-- Symmetrization leaves a normalized real trace unchanged. -/
private theorem trace_jordan (re : K →ₗ[ℝ] ℝ) (hr : ∀ a b, re (a * b) = re (b * a)) (a b : H) :
    normalized re (a * b).val = pairing re a b := by
  change _ = normalized re (a.val * b.val)
  rw [HermMat.mul_val, map_smul, map_add, swap re hr b.val a.val, smul_eq_mul]
  ring

/-- The normalized real trace is associative on Jordan products. -/
private theorem associative (re : K →ₗ[ℝ] ℝ) (hr : ∀ a b, re (a * b) = re (b * a))
    (a b c : H) : normalized re ((a * b) * c).val = normalized re (a * (b * c)).val := by
  simp only [trace_jordan re hr]
  change normalized re ((a * b).val * c.val) = normalized re (a.val * (b * c).val)
  simp only [HermMat.mul_val, Algebra.smul_mul_assoc, Algebra.mul_smul_comm, add_mul, mul_add,
    map_smul, map_add, mul_assoc]
  rw [swap re hr b.val (a.val * c.val), mul_assoc]

/-- Reconstruction of positivity in the trace dual, by testing eigenprojections. -/
private theorem square_of_pair (re : K →ₗ[ℝ] ℝ) (hu : re 1 = 1)
    (hr : ∀ a b, re (a * b) = re (b * a))
    (diag : ∀ x : H, ∃ (Q : M) (l : Fin n → ℝ), Q.conjTranspose * Q = 1 ∧
      x.val = Q * Matrix.diagonal (fun j ↦ algebraMap ℝ K (l j)) * Q.conjTranspose)
    (hn : 0 < n) (z : H) (h : ∀ b, 0 ≤ pairing re z (b * b)) : Square z := by
  obtain ⟨Q, l, huQ, hz⟩ := diag z
  let L (w : Fin n → ℝ) : H :=
    ⟨Q * Matrix.diagonal (fun j ↦ algebraMap ℝ K (w j)) * Q.conjTranspose,
      Matrix.isHermitian_mul_mul_conjTranspose _ (Matrix.isHermitian_diagonal_of_self_adjoint _
        (funext fun j ↦ by simp [Pi.star_apply, Algebra.algebraMap_eq_smul_one]))⟩
  have mulL (w v : Fin n → ℝ) : (L w).val * (L v).val = (L (w * v)).val := by
    change (Q * _ * Q.conjTranspose) * (Q * _ * Q.conjTranspose) = _
    simp only [L, mul_assoc, ← mul_assoc Q.conjTranspose Q, huQ, one_mul]
    rw [← mul_assoc (Matrix.diagonal _) (Matrix.diagonal _), Matrix.diagonal_mul_diagonal]
    simp [Pi.mul_apply]
  have sqL (w : Fin n → ℝ) : L w * L w = L (w * w) := by
    apply HermMat.ext
    rw [HermMat.mul_val, mulL, ← two_smul ℝ, smul_smul]
    norm_num
  have trL (w : Fin n → ℝ) : normalized re (L w).val = (n : ℝ)⁻¹ * ∑ j, w j := by
    change normalized re (Q * _ * Q.conjTranspose) = _
    rw [swap re hr, ← mul_assoc, huQ, one_mul]
    change _ * re (Matrix.diagonal (fun j : Fin n ↦ algebraMap ℝ K (w j))).trace = _
    simp [Matrix.trace_diagonal, Algebra.algebraMap_eq_smul_one, hu]
  have he (j : Fin n) : 0 ≤ l j := by
    let e : Fin n → ℝ := Pi.single j 1
    have hh := h (L e)
    rw [sqL] at hh
    change 0 ≤ normalized re (z.val * (L (e * e)).val) at hh
    rw [show z.val = (L l).val from hz, mulL, trL] at hh
    have hsum : ∑ k, (l * (e * e)) k = l j := by
      rw [Finset.sum_eq_single j]
      · simp [e, Pi.mul_apply]
      · intro k _ hkj
        simp [e, Pi.mul_apply, Pi.single_eq_of_ne hkj]
      · simp
    rw [hsum] at hh
    exact nonneg_of_mul_nonneg_right hh (inv_pos.mpr (Nat.cast_pos.mpr hn))
  refine ⟨L (fun j ↦ Real.sqrt (l j)), ?_⟩
  rw [sqL, show (fun j ↦ Real.sqrt (l j)) * (fun j ↦ Real.sqrt (l j)) = l from
    funext fun j ↦ Real.mul_self_sqrt (he j)]
  exact HermMat.ext hz

/-- Normalized trace supplies the dual and both cone tests for any positive-size matrix
coordinate equipped with a real spectral decomposition. -/
theorem blockDual [HermMat.StandardCase K n] [FiniteDimensional ℝ K] {s : ModelSpec}
    (ins : H → JBModel s) (get : JBModel s →ₗ[ℝ] H) (ig : ∀ b, get (ins b) = b)
    (hi : ∀ b, ‖ins b‖ ≤ ‖b‖) (hunit : get 1 = 1) (hm : ∀ x y, get (x * y) = get x * get y)
    (re : K →ₗ[ℝ] ℝ) (hu : re 1 = 1) (hr : ∀ a b, re (a * b) = re (b * a))
    (hreal : ∀ {a : K}, star a = a → algebraMap ℝ K (re a) = a)
    (hcomm : ∀ a : K, star a * a = a * star a) (hp : ∀ a, 0 ≤ re (a * star a))
    (diag : ∀ x : H, ∃ (Q : M) (l : Fin n → ℝ), Q.conjTranspose * Q = 1 ∧
      x.val = Q * Matrix.diagonal (fun j ↦ algebraMap ℝ K (l j)) * Q.conjTranspose)
    (hn : 0 < n) (hn' : n ≤ 2) : Nonempty (BlockTraceDual ins get) := by
  let val : H →ₗ[ℝ] M :=
    { toFun := HermMat.val, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  let : FiniteDimensional ℝ H := FiniteDimensional.of_injective val HermMat.val_injective
  let τ := (normalized re).comp (val.comp get)
  have he (x : H) : halfTrace re (x * x) ≤ pairing re x x := by
    rw [← trace_jordan re hr]
    change 2⁻¹ * _ ≤ (n : ℝ)⁻¹ * _
    have hpos := square_nonneg re hp x
    change 0 ≤ (2 : ℝ)⁻¹ * re (x * x).val.trace at hpos
    exact mul_le_mul_of_nonneg_right (by gcongr; exact_mod_cast hn') (by linarith)
  have hnorm (x : H) := (norm_sq_le re hreal hcomm hp hn' x).trans
    (mul_le_mul_of_nonneg_left (he x) zero_le_two)
  have hinj : Function.Injective (pairing (n := n) re) := by
    apply LinearMap.ker_eq_bot.mp
    rw [LinearMap.ker_eq_bot']
    intro x hx
    apply norm_eq_zero.mp
    have hzero := DFunLike.congr_fun hx x
    change pairing re x x = 0 at hzero
    have hh := hnorm x
    rw [hzero, mul_zero] at hh
    exact sq_eq_zero_iff.mp (le_antisymm hh (sq_nonneg _))
  let e := LinearEquiv.ofBijective (pairing re) ⟨hinj,
    (LinearMap.injective_iff_surjective_of_finrank_eq_finrank
      Subspace.dual_finrank_eq.symm).mp hinj⟩
  refine ⟨⟨τ, ⟨?_, ?_, ?_⟩, e, ?_, hi, square_of_pair re hu hr diag hn, ?_⟩⟩
  · intro x
    change 0 ≤ normalized re (get (x * x)).val
    rw [hm, trace_jordan re hr]
    exact (square_nonneg re hp _).trans (he _)
  · change normalized re (get 1).val = 1
    rw [hunit]
    change (n : ℝ)⁻¹ * re (1 : M).trace = 1
    have hnat : re (n : K) = n := by
      simpa only [nsmul_one, hu] using map_nsmul re n (1 : K)
    simp [Matrix.trace_one, hnat, hn.ne']
  · intro a b c
    change normalized re (get _).val = normalized re (get _).val
    simp only [hm, associative re hr]
  · intro y b
    change normalized re ((get y).val * b.val) = normalized re (get (ins b * y)).val
    rw [hm, ig, trace_jordan re hr]
    exact swap re hr _ _
  · intro z c hc h
    have hh := (le_abs_self _).trans (h z)
    change pairing re z z ≤ c * ‖z‖ at hh
    have bound (r u v : ℝ) (hv : 0 ≤ v) (h₁ : r ^ 2 ≤ 2 * u) (h₂ : u ≤ v * r) : r ≤ 2 * v := by
      by_contra! hr
      nlinarith [mul_pos (sub_pos.mpr hr) (by linarith : 0 < r)]
    exact bound _ _ _ hc (hnorm z) hh

end AlmostIdempotent.Factorization.SmallMatrix
