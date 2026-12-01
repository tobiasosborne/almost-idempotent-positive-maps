/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
public import Mathlib.Analysis.Convex.Hull
public import AlmostIdempotent.Structure.ModelSpecs

/-!
# Exact source results used by the effective chain

Statements use only canonical model operations. Zero model specifications are allowed.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- The nonzero model satisfies the exact JB axioms (HOS 2.9, 3.1.4).
Bilinearity is exposed as data for transfer across a bijection. -/
theorem modelProduct (s : ModelSpec) [Nontrivial (JBModel s)] :
    ∃ m : Product (JBModel s), (∀ x y, m x y = x * y) ∧ IsNormApproxJB 0 m 1 := by
  sorry

/-- Finite-dimensional spectral sign test (HOS 3.2.4; t2-effective 4.1). -/
theorem spectralSigns (s : ModelSpec) (x : JBModel s) (hx : ‖x‖ ≤ 1) :
    x ∈ convexHull ℝ {z : JBModel s | z * z = 1 ∧ ‖z‖ ≤ 1} := by
  sorry

/-- Maximizing eigenprojection for the lower norm test (HOS 3.2.4; t2-effective 4.1). -/
theorem spectralAtom (s : ModelSpec) (x : JBModel s) (hx : ‖x‖ = 1) :
    ∃ f : JBModel s, ‖f‖ = 1 ∧ f * f = f ∧ (x * f = f ∨ x * f = -f) := by
  sorry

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
  sorry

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
  sorry

/-- Rank-one matrix projection as a vector times its conjugate transpose (t2-effective 5.3). -/
def RankOne {K : Type} [Ring K] [StarRing K] {n : ℕ} (p : HermMat K n) : Prop :=
  ∃ v : Fin n → K, (∑ i, star (v i) * v i) = 1 ∧ ∀ i j, p.val i j = v i * star (v j)

/-- Two rank-one projections are conjugate by a single Hermitian symmetry (t2-effective 6.1).
Multiplication in the conclusion is the canonical Jordan multiplication. -/
def ReflectionTest (K : Type) [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
    [∀ n, HermMat.StandardCase K n] : Prop :=
  ∀ (n : ℕ) (p q : HermMat K n), RankOne p → RankOne q →
    ∃ z : HermMat K n, z * z = 1 ∧ ‖z‖ = 1 ∧ (2 : ℝ) • (z * (z * p)) - p = q

/-- Householder reflection of real, complex or quaternion lines (t2-effective 6.1). -/
theorem classicalReflections : ReflectionTest ℝ ∧ ReflectionTest ℂ ∧ ReflectionTest ℍ[ℝ] := by
  sorry

/-- Exact Peirce-one operator of a classical idempotent and its rank-one test
(HOS 2.6.2–5; t2-effective 5.3). -/
def CompressionTest (K : Type) [Ring K] [StarRing K] [Module ℝ K] [StarModule ℝ K]
    [∀ n, HermMat.StandardCase K n] : Prop :=
  ∀ (n : ℕ) (c : HermMat K n), c * c = c →
    (∀ x, ((2 : ℝ) • (c * (c * x)) - c * x).val = c.val * x.val * c.val) ∧
    (c ≠ 0 → (∀ x : HermMat K n, c * x = x → ∃ t : ℝ, x = t • c) → RankOne c)

/-- Matrix compression for all three classical fields (HOS 2.6.2, Loring Cor. 2.6;
t2-effective 5.3). -/
theorem classicalCompression :
    CompressionTest ℝ ∧ CompressionTest ℂ ∧ CompressionTest ℍ[ℝ] := by
  sorry

/-- Exact change of model presentation, including its unit and norm (dictionary §2;
t2-effective 4.3, 5). -/
def SameModel (J K : Type*) [NormedAddCommGroup J] [NormedSpace ℝ J] [One J] [Mul J]
    [NormedAddCommGroup K] [NormedSpace ℝ K] [One K] [Mul K] : Prop :=
  ∃ f : J ≃ₗᵢ[ℝ] K, f 1 = 1 ∧ ∀ x y, f (x * y) = f x * f y

/-- Coordinate identifications for initial scalar and spin factors (HOS §2.9;
t2-effective 5.1). -/
theorem smallModelCoords (k : ℕ) :
    SameModel ℝ (JBModel scalarSpec) ∧ SameModel (SpinFactor (1 + k)) (JBModel (spinSpec k)) := by
  sorry

/-- Classical and exceptional single-block presentations (dictionary §2; t2-effective 5–6). -/
theorem matrixModelCoords (n : ℕ) :
    SameModel (HermMat ℝ n) (JBModel (matrixSpec 1 n)) ∧
    SameModel (HermMat ℂ n) (JBModel (matrixSpec 2 n)) ∧
    SameModel (HermMat ℍ[ℝ] n) (JBModel (matrixSpec 4 n)) ∧
    SameModel Albert (JBModel (matrixSpec 8 3)) := by
  sorry

/-- Regroup the two collections of summands with their supremum norm
(dictionary §2; t2-assembly 2). -/
theorem joinModelCoords (a b : ModelSpec) :
    SameModel (JBModel a × JBModel b) (JBModel (joinSpec a b)) := by
  sorry

end AlmostIdempotent.N2
