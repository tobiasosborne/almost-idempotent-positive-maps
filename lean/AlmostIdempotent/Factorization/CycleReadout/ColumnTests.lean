/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.CycleEncoder.ColumnBound
public import Mathlib.LinearAlgebra.Dual.Lemmas
public import AlmostIdempotent.Structure.JordanRequirements

/-!
# Real trace pairing and column tests on hermitian matrices

## Implementation notes

The spectral theorem represents each eigenvalue by a unit column test over both scalar
algebras. Thus the same tests characterize positivity and bound the Jordan norm.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {F : Type} [NormedDivisionRing F] [NormedAlgebra ℝ F] [StarRing F] [StarModule ℝ F]
variable {r : ℕ}

/-- The real trace of a product, as a pairing on hermitian matrices. -/
noncomputable def blockTracePair (re : F →ₗ[ℝ] ℝ) :
    HermMat F r →ₗ[ℝ] HermMat F r →ₗ[ℝ] ℝ :=
  LinearMap.mk₂ ℝ (fun x y ↦ ∑ i, ∑ j, re (x.val i j * y.val j i))
    (by intros; simp [add_mul, Finset.sum_add_distrib])
    (by intros; simp [Finset.mul_sum])
    (by intros; simp [mul_add, Finset.sum_add_distrib])
    (by intros; simp [Finset.mul_sum])

/-- The diagonal of the trace pairing is the sum of squared entry norms. -/
theorem blockTracePair_self (re : F →ₗ[ℝ] ℝ) (hr : ∀ a : F, re (a * star a) = ‖a‖ ^ 2)
    (x : HermMat F r) : blockTracePair re x x = ∑ i, ∑ j, ‖x.val i j‖ ^ 2 := by
  change ∑ i, ∑ j, re (x.val i j * x.val j i) = _
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  rw [← hr, x.isHermitian.apply j i]

/-- Every real linear functional on a block has a unique hermitian trace density. -/
noncomputable def blockTraceEquiv [FiniteDimensional ℝ F] (re : F →ₗ[ℝ] ℝ)
    (hr : ∀ a : F, re (a * star a) = ‖a‖ ^ 2) :
    HermMat F r ≃ₗ[ℝ] Module.Dual ℝ (HermMat F r) := by
  let V : HermMat F r →ₗ[ℝ] Matrix (Fin r) (Fin r) F :=
    { toFun := HermMat.val, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  haveI : FiniteDimensional ℝ (HermMat F r) :=
    FiniteDimensional.of_injective V HermMat.val_injective
  let T := blockTracePair (r := r) re
  have hinj : Function.Injective T := by
    intro x y he
    have hz : T (x - y) = 0 := by rw [map_sub, he, sub_self]
    have hsum := congrArg (fun f : Module.Dual ℝ (HermMat F r) ↦ f (x - y)) hz
    change blockTracePair re (x - y) (x - y) = 0 at hsum
    rw [blockTracePair_self re hr] at hsum
    apply sub_eq_zero.mp
    apply HermMat.ext
    ext i j
    have hrow := (Finset.sum_eq_zero_iff_of_nonneg (fun _ _ ↦ Finset.sum_nonneg
      fun _ _ ↦ sq_nonneg _)).mp hsum i (Finset.mem_univ _)
    have hentry := (Finset.sum_eq_zero_iff_of_nonneg (fun _ _ ↦ sq_nonneg _)).mp hrow j
      (Finset.mem_univ _)
    exact norm_eq_zero.mp (eq_zero_of_pow_eq_zero hentry)
  exact LinearEquiv.ofBijective T ⟨hinj, (LinearMap.injective_iff_surjective_of_finrank_eq_finrank
    (by simp)).mp hinj⟩

/-- The real scalar value of a column test on a hermitian matrix. -/
noncomputable def columnTest (re : F →ₗ[ℝ] ℝ) (u : Matrix (Fin r) (Fin 1) F) :
    HermMat F r →ₗ[ℝ] ℝ where
  toFun x := re ((u.conjTranspose * x.val * u) 0 0)
  map_add' x y := by simp [Matrix.mul_add, Matrix.add_mul]
  map_smul' t x := by simp [Matrix.mul_smul, Matrix.smul_mul]

/-- Pairing with a column Gram matrix evaluates the quadratic form on that column.
Only the real part of a product is commuted. -/
theorem blockTracePair_gram (re : F →ₗ[ℝ] ℝ) (hc : ∀ a b, re (a * b) = re (b * a))
    (u : Matrix (Fin r) (Fin 1) F) (x : HermMat F r) :
    blockTracePair re x ⟨u * u.conjTranspose, Matrix.isHermitian_mul_conjTranspose_self u⟩ =
      columnTest re u x := by
  simp only [blockTracePair, columnTest, LinearMap.mk₂_apply, LinearMap.coe_mk, AddHom.coe_mk,
    Matrix.mul_apply, Matrix.conjTranspose_apply, Fin.sum_univ_one, Finset.sum_mul, map_sum]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro j _
  apply Finset.sum_congr rfl
  intro i _
  rw [← mul_assoc, hc (x.val i j * u j 0), mul_assoc]

/-- Every eigenvalue appearing in a unitary diagonalization occurs as a unit column test. -/
theorem exists_columnTest_eq (re : F →ₗ[ℝ] ℝ) (h₁ : re 1 = 1) (x : HermMat F r)
    (U : Matrix (Fin r) (Fin r) F) (l : Fin r → ℝ) (hU : U.conjTranspose * U = 1)
    (hx : x.val = U * Matrix.diagonal (fun i ↦ l i • (1 : F)) * U.conjTranspose)
    (i : Fin r) : ∃ u : Matrix (Fin r) (Fin 1) F, u.conjTranspose * u = 1 ∧
      columnTest re u x = l i := by
  let e : Matrix (Fin r) (Fin 1) F := Matrix.single i 0 1
  let u := U * e
  have he : u.conjTranspose * U = e.conjTranspose := by
    simp [u, Matrix.conjTranspose_mul, Matrix.mul_assoc, hU]
  have he' : U.conjTranspose * u = e := by
    rw [show u = U * e from rfl, ← Matrix.mul_assoc, hU, Matrix.one_mul]
  refine ⟨u, ?_, ?_⟩
  · change u.conjTranspose * (U * e) = _
    rw [← Matrix.mul_assoc, he]
    ext a b
    fin_cases a
    fin_cases b
    simp [e, Matrix.conjTranspose_single]
  · change re ((u.conjTranspose * x.val * u) 0 0) = _
    let D := Matrix.diagonal (fun k ↦ l k • (1 : F))
    have hmat : u.conjTranspose * x.val * u =
        (u.conjTranspose * U) * D * (U.conjTranspose * u) := by
      rw [hx]
      simp only [D, Matrix.mul_assoc]
    rw [hmat, he, he']
    simp [e, D, Matrix.conjTranspose_single, h₁]

/-- The scalar test on an arbitrary column is bounded by the squared column length
times the Jordan norm. Conjugation of the diagonalizing matrix acts isometrically on
right-module columns. -/
theorem abs_columnTest_le [∀ n, HermMat.StandardCase F n] (hsp : N2.HermitianSpectralTheorem F)
    (re : F →ₗ[ℝ] ℝ) (hu : re 1 = 1) (hs : ∀ a : F, star a * a = algebraMap ℝ F (‖a‖ ^ 2))
    (u : Matrix (Fin r) (Fin 1) F) (x : HermMat F r) :
    |columnTest re u x| ≤ ‖x‖ * ∑ i, ‖u i 0‖ ^ 2 := by
  obtain ⟨U, l, hU, _, hx, hn⟩ := hsp r x
  let v := U.conjTranspose * u
  let D := Matrix.diagonal (fun i ↦ l i • (1 : F))
  have hv : v.conjTranspose = u.conjTranspose * U := by simp [v, Matrix.conjTranspose_mul]
  have he : u.conjTranspose * x.val * u = v.conjTranspose * (D * v) := by
    rw [hx, hv]
    simp only [v, D, Matrix.mul_assoc]
  have hscalar (t : ℝ) : re (algebraMap ℝ F t) = t := by
    rw [Algebra.algebraMap_eq_smul_one, map_smul, hu, smul_eq_mul, mul_one]
  have hre (z : F) : re (star z * z) = ‖z‖ ^ 2 := (congrArg re (hs z)).trans (hscalar _)
  have heval : columnTest re u x = ∑ i, l i * ‖v i 0‖ ^ 2 := by
    change re ((u.conjTranspose * x.val * u) 0 0) = _
    rw [he, Matrix.mul_apply, map_sum]
    apply Finset.sum_congr rfl
    intro i _
    simp [D, Matrix.diagonal_mul, Matrix.conjTranspose_apply, Algebra.smul_mul_assoc,
      Algebra.mul_smul_comm, hre]
  have hlen : ∑ i, ‖v i 0‖ ^ 2 = ∑ i, ‖u i 0‖ ^ 2 :=
    sum_normSq_mulVec U.conjTranspose (by simpa using hU) hs (u.col 0)
  rw [heval, hn, ← hlen, Finset.mul_sum]
  refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun i _ ↦ ?_)
  rw [abs_mul, abs_of_nonneg (sq_nonneg ‖v i 0‖)]
  exact mul_le_mul_of_nonneg_right (norm_le_pi_norm l i) (sq_nonneg _)

/-- A nonnegative diagonal in a unitary diagonalization gives a hermitian square root. -/
theorem square_of_diagonal_nonneg (x : HermMat F r) (U : Matrix (Fin r) (Fin r) F)
    (l : Fin r → ℝ) (hU : U.conjTranspose * U = 1)
    (hx : x.val = U * Matrix.diagonal (fun i ↦ l i • (1 : F)) * U.conjTranspose)
    (hl : ∀ i, 0 ≤ l i) : Square x := by
  let D := Matrix.diagonal (fun i ↦ Real.sqrt (l i) • (1 : F))
  have hd : D.IsHermitian := Matrix.isHermitian_diagonal_of_self_adjoint _ (by ext; simp)
  let y : HermMat F r := ⟨U * D * U.conjTranspose, Matrix.isHermitian_mul_mul_conjTranspose U hd⟩
  have hD : D * D = Matrix.diagonal (fun i ↦ l i • (1 : F)) := by
    dsimp only [D]
    rw [Matrix.diagonal_mul_diagonal]
    congr 1
    funext i
    simp [smul_smul, Real.mul_self_sqrt (hl i)]
  refine ⟨y, HermMat.ext ?_⟩
  have hy : y.val * y.val = x.val := calc
    _ = U * D * (U.conjTranspose * U) * D * U.conjTranspose := by simp only [y, Matrix.mul_assoc]
    _ = _ := by rw [hU, Matrix.mul_one, Matrix.mul_assoc U D D, hD, hx]
  rw [HermMat.mul_val, hy]
  module

/-- The order-unit norm is bounded by the supremum of the unit column tests. -/
theorem norm_le_of_columnTests [∀ n, HermMat.StandardCase F n] (hsp : N2.HermitianSpectralTheorem F)
    (re : F →ₗ[ℝ] ℝ) (hu : re 1 = 1) (x : HermMat F r) {c : ℝ} (hc : 0 ≤ c)
    (ht : ∀ u : Matrix (Fin r) (Fin 1) F, u.conjTranspose * u = 1 → |columnTest re u x| ≤ c) :
    ‖x‖ ≤ c := by
  obtain ⟨U, l, _, hU, hx, hn⟩ := hsp r x
  rw [hn, pi_norm_le_iff_of_nonneg hc]
  intro i
  obtain ⟨u, h, hi⟩ := exists_columnTest_eq re hu x U l hU hx i
  simpa only [hi, Real.norm_eq_abs] using ht u h

/-- Nonnegativity on every unit column implies membership in the Jordan square cone. -/
theorem square_of_columnTests [∀ n, HermMat.StandardCase F n] (hsp : N2.HermitianSpectralTheorem F)
    (re : F →ₗ[ℝ] ℝ) (hu : re 1 = 1) (x : HermMat F r)
    (ht : ∀ u : Matrix (Fin r) (Fin 1) F, u.conjTranspose * u = 1 → 0 ≤ columnTest re u x) :
    Square x := by
  obtain ⟨U, l, _, hU, hx, _⟩ := hsp r x
  apply square_of_diagonal_nonneg x U l hU hx
  intro i
  obtain ⟨u, h, hi⟩ := exists_columnTest_eq re hu x U l hU hx i
  simpa only [hi] using ht u h

end AlmostIdempotent.Factorization
