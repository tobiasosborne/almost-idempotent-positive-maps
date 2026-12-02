/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
import AlmostIdempotent.Jordan.FiniteSpectralTests
import AlmostIdempotent.Jordan.Models.Albert
import AlmostIdempotent.Jordan.Models.MatrixReflections
import AlmostIdempotent.Jordan.Products
import AlmostIdempotent.Resets.DirectSum.ModelLaws
import Mathlib.Analysis.Quaternion
import AlmostIdempotent.Structure.JordanRequirements.Recognition
import Mathlib.LinearAlgebra.Complex.FiniteDimensional
public import Mathlib.Analysis.Convex.Hull
public import AlmostIdempotent.Structure.ModelSpecs
import AlmostIdempotent.Structure.ModelCoordinates

/-!
# Exact source results used by the effective chain

Statements use only canonical model operations. Zero model specifications are allowed.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- The scalar and vector coordinates exhibit a spin factor as finite-dimensional. -/
private local instance (n : ℕ) : FiniteDimensional ℝ (SpinFactor n) :=
  let e : SpinFactor n ≃ₗ[ℝ] ℝ × EuclideanSpace ℝ (Fin n) :=
    { SpinFactor.equivProd n with map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  e.symm.finiteDimensional

/-- The nonzero model satisfies the exact JB axioms (HOS 2.9, 3.1.4).
Bilinearity is exposed as data for transfer across a bijection. -/
theorem modelProduct (s : ModelSpec) [Nontrivial (JBModel s)] :
    ∃ m : Product (JBModel s), (∀ x y, m x y = x * y) ∧ IsNormApproxJB 0 m 1 := by
  exact ⟨modelMul s, modelMul_apply s, modelExact s⟩

/-- Finite-dimensional spectral sign test (HOS 3.2.4; t2-effective 4.1). -/
theorem spectralSigns (s : ModelSpec) (x : JBModel s) (hx : ‖x‖ ≤ 1) :
    x ∈ convexHull ℝ {z : JBModel s | z * z = 1 ∧ ‖z‖ ≤ 1} := by
  exact RealJordanAlgebra.mem_convexHull_symmetries x hx

/-- Maximizing eigenprojection for the lower norm test (HOS 3.2.4; t2-effective 4.1). -/
theorem spectralAtom (s : ModelSpec) (x : JBModel s) (hx : ‖x‖ = 1) :
    ∃ f : JBModel s, ‖f‖ = 1 ∧ f * f = f ∧ (x * f = f ∨ x * f = -f) := by
  exact RealJordanAlgebra.exists_norming_idempotent x hx

/-- Exact defect zero is precisely finite-dimensional JB classification
(HOS Def. 3.1.4 and §2.9; t2-effective preamble). -/
theorem exactClassification (m : Product A) (e : A) (ha : IsNormApproxJB 0 m e) :
    ∃ s : ModelSpec, Models (JBModel s) 0 m e := by
  sorry

open scoped Quaternion

/-- Classification of a unital real Euclidean composition product (HOS 2.2.6;
t2-effective 3.1). For octonions the squared length is the sum of the two quaternion norms. -/
theorem hurwitz {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    [FiniteDimensional ℝ V] (m : Product V) (e : V) (he : ‖e‖ = 1)
    (hl : UnitAction m e) (hr : ∀ x, m x e = x) (hn : ∀ x y, ‖m x y‖ = ‖x‖ * ‖y‖) :
    (∃ f : V ≃ₗ[ℝ] ℝ, (∀ x, |f x| = ‖x‖) ∧ ∀ x y, f (m x y) = f x * f y) ∨
    (∃ f : V ≃ₗ[ℝ] ℂ, (∀ x, ‖f x‖ = ‖x‖) ∧ ∀ x y, f (m x y) = f x * f y) ∨
    (∃ f : V ≃ₗ[ℝ] ℍ[ℝ], (∀ x, Quaternion.normSq (f x) = ‖x‖ ^ 2) ∧
      ∀ x y, f (m x y) = f x * f y) ∨
    (∃ f : V ≃ₗ[ℝ] Octonion, (∀ x, Quaternion.normSq (f x).fst + Quaternion.normSq (f x).snd =
      ‖x‖ ^ 2) ∧ ∀ x y, f (m x y) = f x * f y) := by
  let C : Hurwitz.Composition V := ⟨m, e, he, hl, hr, hn⟩
  let R := Hurwitz.realCopy C
  by_cases hR : Function.Surjective R.f
  · obtain ⟨f, hf, hm⟩ := R.coordinates (fun a h ↦ by simpa using h) hR
    refine Or.inl ⟨f, fun x ↦ ?_, hm⟩
    exact (sq_eq_sq₀ (abs_nonneg _) (norm_nonneg _)).mp ((sq_abs _).trans (hf x))
  obtain ⟨i, hi, pi⟩ := R.exists_perp hR
  let Z := R.double hi pi Hurwitz.complexCoords
  by_cases hZ : Function.Surjective Z.f
  · obtain ⟨f, hf, hm⟩ := Z.coordinates (fun _ ↦ Complex.normSq_eq_zero.mp) hZ
    refine Or.inr (Or.inl ⟨f, fun x ↦ ?_, hm⟩)
    exact (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp ((Complex.sq_norm _).trans (hf x))
  obtain ⟨j, hj, pj⟩ := Z.exists_perp hZ
  let H := Z.double hj pj Hurwitz.quaternionCoords
  by_cases hH : Function.Surjective H.f
  · exact Or.inr (Or.inr (Or.inl (H.coordinates (fun _ ↦ Quaternion.normSq_eq_zero.mp) hH)))
  obtain ⟨l, hl', pl⟩ := H.exists_perp hH
  let O := H.double hl' pl Hurwitz.octonionCoords
  exact Or.inr (Or.inr (Or.inr (O.coordinates (fun _ ↦ Octonion.normSq_eq_zero.mp)
    O.octonion_surjective)))

/-- Simultaneous unitary diagonalization and JB norm of a single classical Hermitian matrix
(t2-effective 5.3; HOS 3.3.10, Loring Cor. 2.6 for quaternions). -/
def HermitianSpectralTheorem (K : Type) [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
    [∀ n, HermMat.StandardCase K n] : Prop :=
  ∀ (n : ℕ) (x : HermMat K n), ∃ (U : Matrix (Fin n) (Fin n) K) (l : Fin n → ℝ),
    U * U.conjTranspose = 1 ∧ U.conjTranspose * U = 1 ∧
      x.val = U * Matrix.diagonal (fun i ↦ l i • (1 : K)) * U.conjTranspose ∧ ‖x‖ = ‖l‖

/-- Norm-compatible spectral theorem in the three canonical coefficient algebras
(HOS 3.3.10; Loring Cor. 2.6; t2-effective 5.3 and 6.1). -/
theorem classicalSpectral :
    HermitianSpectralTheorem ℝ ∧ HermitianSpectralTheorem ℂ ∧ HermitianSpectralTheorem ℍ[ℝ] := by
  exact ⟨fun _ ↦ HermMat.rclike_spectral, fun _ ↦ HermMat.rclike_spectral,
    fun _ ↦ HermMat.quaternion_spectral⟩

/-- Rank-one matrix projection as a vector times its conjugate transpose (t2-effective 5.3). -/
def RankOne {K : Type} [Ring K] [StarRing K] {n : ℕ} (p : HermMat K n) : Prop :=
  ∃ v : Fin n → K, (∑ i, star (v i) * v i) = 1 ∧ ∀ i j, p.val i j = v i * star (v j)

/-- Two rank-one projections are conjugate by a single Hermitian symmetry (t2-effective 6.1).
Multiplication in the conclusion is the canonical Jordan multiplication. -/
def ReflectionTest (K : Type) [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
    [∀ n, HermMat.StandardCase K n] : Prop :=
  ∀ (n : ℕ) (p q : HermMat K n), RankOne p → RankOne q →
    ∃ z : HermMat K n, z * z = 1 ∧ ‖z‖ = 1 ∧ (2 : ℝ) • (z * (z * p)) - p = q

/-- The column reflection has unit norm and acts by the Jordan quadratic representation. -/
private theorem reflection_of_scalar_norm {K : Type} [NormedDivisionRing K] [NormedAlgebra ℝ K]
    [StarRing K] [StarModule ℝ K] [∀ n, HermMat.StandardCase K n]
    (hn : ∀ c : K, star c * c = algebraMap ℝ K (‖c‖ ^ 2)) : ReflectionTest K := by
  intro n p q hp hq
  obtain ⟨v, hv, hp⟩ := hp
  obtain ⟨w, hw, hq⟩ := hq
  obtain ⟨z, hz, hm⟩ := HermMat.exists_column_reflection hn v w hv hw
  have hp' : p.val = Matrix.vecMulVec v (star v) := Matrix.ext hp
  have hq' : q.val = Matrix.vecMulVec w (star w) := Matrix.ext hq
  have hnonempty : Nonempty (Fin n) := by
    cases n with
    | zero => simp at hv
    | succ k => exact ⟨0⟩
  obtain ⟨i⟩ := hnonempty
  have hne : (1 : HermMat K n) ≠ 0 := by
    intro h
    simpa using congrArg (fun x : HermMat K n ↦ x.val i i) h
  let : Nontrivial (HermMat K n) := ⟨⟨1, 0, hne⟩⟩
  have h := (HermMat.unitalJBLaws (𝕜 := K) (n := n)).norm_sq z
  rw [hz, RealJordanAlgebra.norm_jb_one] at h
  have hzNorm : ‖z‖ = 1 := (sq_eq_one_iff.mp h.symm).resolve_right (by linarith [norm_nonneg z])
  refine ⟨z, hz, hzNorm, HermMat.val_injective ?_⟩
  have hs := symmProduct_quadratic z.val p.val
  change ((2 : ℝ) • (z * (z * p)) - (z * z) * p).val = _ at hs
  rw [hz, one_mul] at hs
  apply hs.trans
  simpa only [hp', hq'] using hm

/-- Householder reflection of real, complex or quaternion lines (t2-effective 6.1). -/
theorem classicalReflections : ReflectionTest ℝ ∧ ReflectionTest ℂ ∧ ReflectionTest ℍ[ℝ] := by
  refine ⟨reflection_of_scalar_norm (fun x ↦ by simp [← sq, sq_abs]), ?_, ?_⟩
  · apply reflection_of_scalar_norm
    intro x
    exact (Complex.normSq_eq_conj_mul_self (z := x)).symm.trans
      (congrArg (fun t : ℝ ↦ (t : ℂ)) (Complex.normSq_eq_norm_sq x))
  · refine reflection_of_scalar_norm (K := ℍ[ℝ]) ?_
    intro x
    simpa only [Quaternion.algebraMap_def, ← Quaternion.normSq_eq_norm_mul_self, sq]
      using Quaternion.star_mul_self x

/-- Exact Peirce-one operator of a classical idempotent and its rank-one test
(HOS 2.6.2–5; t2-effective 5.3). -/
def CompressionTest (K : Type) [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
    [∀ n, HermMat.StandardCase K n] : Prop :=
  ∀ (n : ℕ) (c : HermMat K n), c * c = c →
    (∀ x, ((2 : ℝ) • (c * (c * x)) - c * x).val = c.val * x.val * c.val) ∧
    (c ≠ 0 → (∀ x : HermMat K n, c * x = x → ∃ t : ℝ, x = t • c) → RankOne c)

/-- The projections onto the columns of a unitary matrix have the stated vector factorization. -/
private theorem rankOne_column {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
    {n : ℕ} (U : Matrix (Fin n) (Fin n) K) (hU : U.conjTranspose * U = 1) (i : Fin n) :
    RankOne (HermMat.conjugateDiagonal U (Pi.single i 1)) := by
  refine ⟨fun j ↦ U j i, ?_, fun a b ↦ ?_⟩
  · simpa [Matrix.mul_apply, Matrix.conjTranspose_apply] using congrFun (congrFun hU i) i
  · simp only [HermMat.conjugateDiagonal, Matrix.mul_apply, Matrix.conjTranspose_apply,
      Matrix.diagonal_apply, Pi.single_apply]
    simp [apply_ite, ite_mul]

/-- Diagonalize the idempotent and use any nonzero diagonal entry to cut out one column. -/
private theorem compression_of_spectral {K : Type} [Ring K] [StarRing K] [Algebra ℝ K]
    [StarModule ℝ K] [Nontrivial K] [∀ n, HermMat.StandardCase K n]
    (hs : HermitianSpectralTheorem K) : CompressionTest K := by
  intro n c hc
  constructor
  · intro x
    have h := symmProduct_quadratic c.val x.val
    change ((2 : ℝ) • (c * (c * x)) - (c * c) * x).val = _ at h
    simpa only [hc] using h
  · intro hne hcorner
    obtain ⟨U, l, hu, hv, hl, _⟩ := hs n c
    have he : c = HermMat.conjugateDiagonal U l := HermMat.val_injective (by
      simpa only [HermMat.conjugateDiagonal, Algebra.algebraMap_eq_smul_one] using hl)
    have hsq : l * l = l := HermMat.conjugateDiagonal_injective hv (by
      rw [← HermMat.conjugateDiagonal_mul hu hv, ← he, hc])
    have hn : ∃ i, l i ≠ 0 := by
      by_contra! h
      apply hne
      apply HermMat.val_injective
      simp [hl, h]
    obtain ⟨i, hi⟩ := hn
    have hli : l i = 1 := by
      have h := congrFun hsq i
      change l i * l i = l i at h
      exact mul_left_cancel₀ hi (h.trans (mul_one _).symm)
    let d : Fin n → ℝ := Pi.single i 1
    let p := HermMat.conjugateDiagonal U d
    have hcp : c * p = p := by
      rw [he, HermMat.conjugateDiagonal_mul hu hv]
      congr 1
      funext j
      by_cases hj : j = i <;> simp [d, hj, hli]
    obtain ⟨t, ht⟩ := hcorner p hcp
    have t_one : t = 1 := by
      have hdiag := congrArg (fun x : HermMat K n ↦
        (U.conjTranspose * x.val * U) i i) ht
      have hentry (b : Fin n → ℝ) :
          (U.conjTranspose * (HermMat.conjugateDiagonal U b).val * U) i i =
            algebraMap ℝ K (b i) := by
        change (U.conjTranspose * (U * Matrix.diagonal (fun j ↦ algebraMap ℝ K (b j)) *
          U.conjTranspose) * U) i i = _
        rw [← mul_assoc, ← mul_assoc, hv, one_mul, mul_assoc, hv, mul_one, Matrix.diagonal_apply_eq]
      change (U.conjTranspose * (HermMat.conjugateDiagonal U d).val * U) i i =
        (U.conjTranspose * (t • c.val) * U) i i at hdiag
      rw [hentry, mul_smul_comm, smul_mul_assoc, he, Matrix.smul_apply, hentry, hli] at hdiag
      apply (algebraMap ℝ K).injective
      simpa [d, Algebra.algebraMap_eq_smul_one] using hdiag.symm
    rw [t_one, one_smul] at ht
    exact ht ▸ rankOne_column U hv i

/-- Matrix compression for all three classical fields (HOS 2.6.2, Loring Cor. 2.6;
t2-effective 5.3). -/
theorem classicalCompression :
    CompressionTest ℝ ∧ CompressionTest ℂ ∧ CompressionTest ℍ[ℝ] := by
  exact ⟨compression_of_spectral classicalSpectral.1,
    compression_of_spectral classicalSpectral.2.1, compression_of_spectral classicalSpectral.2.2⟩

/-- Exact change of model presentation, including its unit and norm (dictionary §2;
t2-effective 4.3, 5). -/
def SameModel (J K : Type*) [NormedAddCommGroup J] [NormedSpace ℝ J] [One J] [Mul J]
    [NormedAddCommGroup K] [NormedSpace ℝ K] [One K] [Mul K] : Prop :=
  ∃ f : J ≃ₗᵢ[ℝ] K, f 1 = 1 ∧ ∀ x y, f (x * y) = f x * f y

/-- Coordinate identifications for initial scalar and spin factors (HOS §2.9;
t2-effective 5.1). -/
theorem smallModelCoords (k : ℕ) :
    SameModel ℝ (JBModel scalarSpec) ∧ SameModel (SpinFactor (1 + k)) (JBModel (spinSpec k)) :=
  ModelCoordinates.scalar_spin k

/-- Classical and exceptional single-block presentations (dictionary §2; t2-effective 5–6). -/
theorem matrixModelCoords (n : ℕ) :
    SameModel (HermMat ℝ n) (JBModel (matrixSpec 1 n)) ∧
    SameModel (HermMat ℂ n) (JBModel (matrixSpec 2 n)) ∧
    SameModel (HermMat ℍ[ℝ] n) (JBModel (matrixSpec 4 n)) ∧
    SameModel Albert (JBModel (matrixSpec 8 3)) :=
  ModelCoordinates.single_blocks n

/-- Regroup the two collections of summands with their supremum norm
(dictionary §2; t2-assembly 2). -/
theorem joinModelCoords (a b : ModelSpec) :
    SameModel (JBModel a × JBModel b) (JBModel (joinSpec a b)) :=
  ModelCoordinates.join a b

end AlmostIdempotent.N2
