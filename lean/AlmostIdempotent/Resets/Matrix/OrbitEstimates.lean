/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Analysis.Matrix.InnerExponential
public import AlmostIdempotent.Resets.Matrix.ActionGroups
public import AlmostIdempotent.Resets.Matrix.ComplexLogarithms
public import AlmostIdempotent.Resets.Matrix.Generator
public import AlmostIdempotent.Resets.Matrix.Logarithms
public import AlmostIdempotent.Resets.Matrix.OrbitDerivative
public import AlmostIdempotent.Resets.Matrix.OrbitMean
public import AlmostIdempotent.Resets.Matrix.RealLogarithms
public import AlmostIdempotent.Resets.Matrix.UnitaryDiagonal

/-!
# Orbit estimates for the classical groups

## Implementation notes

Separate bounded generation of each group from integration of the orbit. Ranks zero
and one are handled directly in the public matrix estimates.
-/

@[expose] public section

open scoped Quaternion Matrix

namespace AlmostIdempotent.N2

/-- The exponential in the endomorphism algebra acts by the corresponding matrix
conjugation. Intertwine the exponential of the inner derivation
with left and right multiplication on the underlying real matrix space. -/
private theorem generatorFlow_eq_conjugation {K : Type} [NormedRing K] [StarRing K]
    [NormedAlgebra ℝ K]
    [StarModule ℝ K] [ContinuousStar K] [CompleteSpace K] [FiniteDimensional ℝ K]
    {n : ℕ} [HermMat.StandardCase K n] [FiniteDimensional ℝ (HermMat K n)]
    (S : List (HermMat K n × HermMat K n)) (E : Module.End ℝ (HermMat K n))
    (hE : ∀ x, (E x).val = commutatorLog S * x.val - x.val * commutatorLog S) (t : ℝ)
    (x : HermMat K n) : (generatorFlow E t x).val = NormedSpace.exp (t • commutatorLog S) *
      x.val * (NormedSpace.exp (t • commutatorLog S))ᴴ := by
  let val : HermMat K n →ₗ[ℝ] (Fin n → Fin n → K) :=
    { toFun := HermMat.val, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  have h := Matrix.exp_inner_apply (LinearMap.toContinuousLinearMap val)
    (t • LinearMap.toContinuousLinearMap E) (t • commutatorLog S) (fun y ↦ by
      change t • (E y).val = (t • commutatorLog S) * y.val - y.val * (t • commutatorLog S)
      rw [hE, smul_sub, smul_mul_assoc, mul_smul_comm]) x
  have hs : -(t • commutatorLog S) = (t • commutatorLog S)ᴴ := by
    simp [Matrix.conjTranspose_smul, commutatorLog_conjTranspose]
  rw [hs, Matrix.exp_conjTranspose] at h
  exact h

/-- Bounded logarithms supply the cost of the infinitesimal correction for integration. -/
theorem averageOfBoundedMatrixLogs {K : Type} [NormedRing K] [StarRing K] [NormedAlgebra ℝ K]
    [StarModule ℝ K] [ContinuousStar K] [CompleteSpace K] [FiniteDimensional ℝ K] [Nontrivial K]
    {n : ℕ} (hn : 2 ≤ n)
    [HermMat.StandardCase K n] (G : Subgroup (HermMat K n ≃ₗ[ℝ] HermMat K n))
    (hG : (G : Set _) ⊆ (matrixActionGroup K n).carrier)
    (hlog : BoundedMatrixLogs (K := K) (n := n) (G : Set (HermMat K n ≃ₗ[ℝ] HermMat K n))) :
    AverageEstimate (J := HermMat K n) (G : Set (HermMat K n ≃ₗ[ℝ] HermMat K n))
      classicalRotationCost := by
  let val : HermMat K n →ₗ[ℝ] Matrix (Fin n) (Fin n) K :=
    { toFun := HermMat.val, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  have : FiniteDimensional ℝ (HermMat K n) :=
    FiniteDimensional.of_injective val HermMat.val_injective
  let i : Fin n := ⟨0, by omega⟩
  have hne : (1 : HermMat K n) ≠ 0 := by
    intro he
    simpa using congrArg (fun x : HermMat K n ↦ x.val i i) he
  apply averageOfOrbitCorrections G (fun g hg ↦ by
    obtain ⟨h1, hm, hn, _⟩ := action_properties (0 : K →ₗ[ℝ] ℝ) (by simp) (hG hg)
    exact ⟨h1, hm, hn⟩)
  intro B b D hb hD hs he hB hF g hg
  obtain ⟨S, hS, hact⟩ := hlog g hg
  obtain ⟨V, h1, hnV, hr⟩ := logarithmLift hne S hS B b D hb hD hs he hB hF
  let E := (4 : ℝ) • jordanGenerator S
  let A (t : ℝ) := hermitianAction (Unitary.conjStarAlgAut ℝ _
    (⟨NormedSpace.exp (t • commutatorLog S), commutatorLog_exp_mem S t⟩ : unitary _))
  have hE (t : ℝ) (x : HermMat K n) : generatorFlow E t x = A t x :=
    HermMat.ext (generatorFlow_eq_conjugation S E (jordanGenerator_val S) t x)
  obtain ⟨p⟩ := cochainPathOfFlow B E V g h1 hnV (fun x y ↦ by
    simpa only [E, cochainDerivative, LinearMap.smul_apply, map_smul, smul_sub] using hr x y)
    (fun t ↦ (hE t 1).trans (hermitianAction_one _))
    (fun t x y ↦ by simp only [hE]; exact hermitianAction_mul _ _ _)
    (fun t x ↦ (congrArg (‖·‖) (hE t x)).trans (hermitianAction_norm _ _))
    (fun x ↦ HermMat.ext (by
      rw [hE, hact]
      change NormedSpace.exp ((1 : ℝ) • commutatorLog S) * x.val *
        (NormedSpace.exp ((1 : ℝ) • commutatorLog S))ᴴ = _
      simp))
  exact p.correction

end AlmostIdempotent.N2
