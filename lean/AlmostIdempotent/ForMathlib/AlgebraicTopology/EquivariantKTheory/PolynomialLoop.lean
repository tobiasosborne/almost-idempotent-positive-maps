/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.AlgebraicTopology.EquivariantKTheory.SignSymbol
public import AlmostIdempotent.ForMathlib.Analysis.Complex.Polynomial.UnitDiskFactor
public import Mathlib.Algebra.Polynomial.Expand
public import Mathlib.Algebra.Polynomial.Inductions
import AlmostIdempotent.Topology.EquivariantApproximation

/-!
# Polynomial loops with monomial boundary values

## Implementation notes

Multiplication by an even power clears negative Laurent coefficients without changing
either grading. A common degree bound is needed for continuity of the finite-dimensional
quotients. No hypothesis about the leading coefficient is needed.
-/

@[expose] public section

namespace EquivariantKTheory

open Polynomial

/-- Polynomial-loop data on a closed polydisk with prescribed source and target signs. -/
@[ext] structure PolynomialLoop (d k : ℕ) (s t : Fin k → Bool) where
  /-- Matrix polynomial in the last complex coordinate. -/
  entry : (Fin d → ℂ) → Matrix (Fin k) (Fin k) ℂ[X]
  /-- Uniform degree bound on the disk. -/
  bound : ℕ
  /-- Half the power used to clear negative frequencies. -/
  shift : ℕ
  /-- Every entry has bounded degree. -/
  degree_le : ∀ x, ‖x‖ ≤ 1 → ∀ i j, (entry x i j).natDegree ≤ bound
  /-- Continuous coefficient functions. -/
  continuous_coeff : ∀ i j a, ContinuousOn (fun x => (entry x i j).coeff a)
    (Metric.closedBall 0 1)
  /-- The joint action negates both the parameter and the polynomial variable. -/
  equivariant : ∀ x, ‖x‖ ≤ 1 → ∀ i j z, (entry (-x) i j).eval (-z) =
    if t i = s j then (entry x i j).eval z else -(entry x i j).eval z
  /-- No determinant zero on the integration circle. -/
  det_ne_zero : ∀ x, ‖x‖ ≤ 1 → ∀ z : ℂ, ‖z‖ = 1 → ((entry x).det).eval z ≠ 0
  /-- Boundary loops are monomials times constant invertible matrices. -/
  boundary : ∀ x, ‖x‖ = 1 → ∃ A : Matrix (Fin k) (Fin k) ℂ, A.det ≠ 0 ∧
    ∀ i j, entry x i j = C (A i j) * X ^ (2 * shift)

/-- Compress an entry on invariant polynomial vectors, using the variable `u = z²`.
The column basis contributes `z ^ a` and the row basis contributes `z ^ b`. -/
noncomputable def invariantEntry (p : ℂ[X]) (a b : Bool) : ℂ[X] :=
  let q := p * X ^ a.toNat
  contract 2 (if b then q.divX else q)

/-- The central matrix of the polynomial morphism on invariant polynomial vectors. -/
noncomputable def PolynomialLoop.invariantMatrix {d k : ℕ} {s t : Fin k → Bool}
    (P : PolynomialLoop d k s t) : Matrix (Fin k) (Fin k) ℂ[X] :=
  fun i j => invariantEntry (P.entry 0 i j) (s j) (t i)

/-- Number of determinant zeros of the invariant-sector matrix in the open unit disk,
counted with algebraic multiplicity. -/
noncomputable def PolynomialLoop.invariantZeros {d k : ℕ} {s t : Fin k → Bool}
    (P : PolynomialLoop d k s t) : ℕ :=
  P.invariantMatrix.det.unitDiskRoots.card

open LoopCollar in
/-- Flatten the last circle at the boundary, approximate uniformly by finite Fourier
series and clear negative powers. -/
theorem SignSymbol.exists_polynomialLoop {d k : ℕ} (S : SignSymbol (d + 1) k) :
    Nonempty (PolynomialLoop d k S.source S.target) := by
  classical
  obtain ⟨ε, hε, hdet⟩ := exists_det_tolerance S
  let f (i j : Fin k) : C(Disk (d + 1), ℂ) :=
    ⟨fun y => S.matrix y i j,
      (continuousOn_iff_continuous_domRestrict.mp S.continuousOn).matrix_elem i j⟩
  choose g m p hclose hp using fun i j => exists_polynomial_approx (f i j) hε
  let H := Finset.univ.sup fun i => Finset.univ.sup fun j => m i j
  have hm (i j : Fin k) : m i j ≤ 2 * H := by
    have h : m i j ≤ H := (Finset.le_sup (f := m i) (Finset.mem_univ j)).trans
      (Finset.le_sup (f := fun i => Finset.univ.sup (m i)) (Finset.mem_univ i))
    omega
  let q (i j : Fin k) : (Coeff d)[X] := X ^ (2 * H - m i j) * p i j
  have hq (i j : Fin k) (x z) (y : Disk (d + 1)) (hy : y.val = point x z)
      (hz : ‖z‖ = 1 ∨ ‖x‖ = 1) :
      (q i j).eval₂ (atBase x) z = z ^ (2 * H) * g i j y := by
    simp only [q, eval₂_mul, eval₂_pow, eval₂_X, hp i j x z y hy hz, ← mul_assoc, ← pow_add,
      Nat.sub_add_cancel (hm i j)]
  let e (i j : Fin k) : ℂ := if S.target i = S.source j then 1 else -1
  have he (i j) : e i j = 1 ∨ e i j = -1 := by unfold e; split <;> simp
  let negY (y : Disk (d + 1)) : Disk (d + 1) := ⟨-y.val, by simpa using y.property⟩
  let G (y : Disk (d + 1)) : Matrix (Fin k) (Fin k) ℂ :=
    fun i j => average (e i j) (g i j y) (g i j (negY y))
  have hG (y : Disk (d + 1)) (hy : ‖y.val‖ = 1) : (G y).det ≠ 0 := by
    apply hdet _ hy
    intro i j
    apply norm_average_sub_lt (he i j) (hclose i j y)
    have h := hclose i j (negY y)
    change ‖g i j (negY y) - S.matrix (-y.val) i j‖ < ε at h
    rw [S.equivariant _ hy.le] at h
    split_ifs at h <;> simpa [e, *] using h
  let P (x : Fin d → ℂ) : Matrix (Fin k) (Fin k) ℂ[X] := fun i j => averagePoly (q i j) (e i j) x
  have hP (x z) (y : Disk (d + 1)) (hy : y.val = point x z) (hz : ‖z‖ = 1 ∨ ‖x‖ = 1)
      (i j : Fin k) : (P x i j).eval z = z ^ (2 * H) * G y i j := by
    have hn : (negY y).val = point (-x) (-z) := by simp [negY, hy, point_neg]
    change (averagePoly _ _ _).eval _ = _
    rw [eval_averagePoly, hq i j x z y hy hz, hq i j (-x) (-z) (negY y) hn (by simpa using hz)]
    simp [G, average, pow_mul]
    ring
  refine ⟨{ entry := P, shift := H
            bound := Finset.univ.sup fun i => Finset.univ.sup fun j => (q i j).natDegree
            degree_le := fun x _ i j => (natDegree_averagePoly_le ..).trans
              ((Finset.le_sup (f := fun j => (q i j).natDegree) (Finset.mem_univ j)).trans
                (Finset.le_sup (Finset.mem_univ i)))
            continuous_coeff := fun i j a =>
              (continuous_coeff_averagePoly (q i j) (e i j) a).continuousOn
            equivariant := ?_, det_ne_zero := ?_, boundary := ?_ }⟩
  · intro x _ i j z
    have h := averagePoly_neg (q i j) (he i j) x z
    split_ifs <;> simpa [P, e, *] using h
  · intro x hx z hz
    let y := diskPoint x hx z hz
    have h : (evalRingHom z).mapMatrix (P x) = z ^ (2 * H) • G y :=
      Matrix.ext (fun i j => hP x z y rfl (.inl hz) i j)
    change evalRingHom z (P x).det ≠ 0
    rw [RingHom.map_det, h, Matrix.det_smul]
    exact mul_ne_zero (pow_ne_zero _ (pow_ne_zero _ (by rintro rfl; simp at hz)))
      (hG y (norm_point hx hz))
  · intro x hx
    let y := diskPoint x hx.le 1 (by simp)
    refine ⟨G y, hG y (norm_point hx.le (by simp)), fun i j => Polynomial.funext fun z => ?_⟩
    simpa [mul_comm] using hP x z y (point_boundary x hx z).symm (.inr hx) i j

end EquivariantKTheory
