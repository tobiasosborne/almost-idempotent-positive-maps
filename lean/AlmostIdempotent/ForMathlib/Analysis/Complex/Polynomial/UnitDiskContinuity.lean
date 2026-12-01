/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Analysis.Complex.Polynomial.UnitDiskFactor
public import AlmostIdempotent.ForMathlib.RingTheory.Polynomial.CoprimeFactors
public import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import AlmostIdempotent.Topology.InteriorRootContinuity
import Mathlib.Topology.Instances.Matrix

/-!
# Continuity of the interior part of a polynomial determinant

## Implementation notes

Matrix entries have a uniform degree bound. Their leading coefficients can vanish
at individual parameters. The degree of the interior factor takes values in the
discrete natural numbers.
-/

@[expose] public section

namespace Polynomial

/-- In a bounded-degree continuous family of polynomial matrices invertible on the
unit circle, the interior determinant factor has locally constant degree and
continuous coefficients. -/
theorem continuousOn_unitDiskFactor_det {Y : Type*} [TopologicalSpace Y] {s : Set Y}
    {k b : ℕ} (M : Y → Matrix (Fin k) (Fin k) ℂ[X])
    (hdeg : ∀ x ∈ s, ∀ i j, (M x i j).natDegree ≤ b)
    (hc : ∀ i j a, ContinuousOn (fun x => (M x i j).coeff a) s)
    (hu : ∀ x ∈ s, ∀ z : ℂ, ‖z‖ = 1 → (M x).det.eval z ≠ 0) :
    ContinuousOn (fun x => (M x).det.unitDiskRoots.card) s ∧
    ∀ a, ContinuousOn (fun x => (M x).det.unitDiskFactor.coeff a) s := by
  classical
  have hd (x : s) : (M x).det.natDegree ≤ k * b := by
    rw [Matrix.det_apply]
    apply natDegree_sum_le_of_forall_le
    intro σ _
    have h := (natDegree_prod_le Finset.univ (fun i => M x (σ i) i)).trans
      (Finset.sum_le_sum fun i _ => hdeg x x.property (σ i) i)
    rcases Int.units_eq_one_or (Equiv.Perm.sign σ) with hs | hs <;>
      simpa [hs, Units.neg_smul] using h
  have he (z : ℂ) : Continuous fun x : s => (M x).det.eval z := by
    change Continuous fun x : s => evalRingHom z (M x).det
    simp only [RingHom.map_det]
    apply Continuous.matrix_det
    apply continuous_matrix
    intro i j
    change Continuous fun x : s => (M x i j).eval z
    have hsum (x : s) := eval_eq_sum_range' (Nat.lt_succ_of_le (hdeg x x.property i j)) z
    simp_rw [hsum]
    apply continuous_finsetSum
    intro l _
    exact (continuousOn_iff_continuous_domRestrict.mp (hc i j l)).mul continuous_const
  obtain ⟨h, hf⟩ := DiskRootCoordinates.continuous_interior (fun x : s => (M x).det) hd he
    (fun x => hu x x.property)
  exact ⟨continuousOn_iff_continuous_domRestrict.mpr h,
    fun j => continuousOn_iff_continuous_domRestrict.mpr (hf j)⟩

end Polynomial
