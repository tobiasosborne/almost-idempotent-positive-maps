/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Peirce
public import AlmostIdempotent.Structure.Threshold
public import AlmostIdempotent.Resets.Coordinate

/-!
# Dictionary §4 corners of a reset diagonal

One functional is fixed for each proper support. Empty and full supports use the zero functional.
The full range is represented uniformly as the range of the identity.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Working algebra and a diagonal after C-reset (t2-uniformity 5). -/
structure Diagonal (m : Product A) (e : A) (h : ℝ) (r : ℕ) where
  /-- Inclusion of the finite coordinate algebra. -/
  map : Diag r →ₗ[ℝ] A
  /-- Output dictionary estimates after reset. -/
  incl : IsApproxIncl (resetBound * h) (· * ·) 1 (fun x y ↦ m x y) e map
  /-- Working defect. -/
  algebra : IsNormApproxJB h m e
  /-- Unit action after normalization. -/
  exactUnit : UnitAction m e
  /-- Unit norm after normalization. -/
  normUnit : ‖e‖ = 1
  /-- Nonnegative working defect. -/
  nonneg : 0 ≤ h
  /-- Effective interval (t2-effective 8). -/
  small : h ≤ workingDefect n2Threshold

namespace Diagonal

variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

/-- Partial sum of the diagonal (dictionary §4). -/
noncomputable def p (S : Finset (Fin r)) : A := d.map (fun i ↦ if i ∈ S then 1 else 0)

/-- Hahn–Banach separation on the quotient by the unit line (t2-uniformity 2). -/
theorem existsFunctional (S : Finset (Fin r)) (hs : S.Nonempty ∧ S ≠ Finset.univ) :
    ∃ l : A →ₗ[ℝ] ℝ, l e = 0 ∧ l (d.p S) = 1 ∧
      ∀ x, |l x| ≤ 2 / (1 - resetBound * h) * ‖x‖ := by
  sorry

/-- Fixed choice of separating functional (dictionary §4). -/
noncomputable def functional (S : Finset (Fin r)) : A →ₗ[ℝ] ℝ :=
  if hs : S.Nonempty ∧ S ≠ Finset.univ then (d.existsFunctional S hs).choose else 0

/-- Perturbation making the partial sum idempotent (dictionary §4). -/
noncomputable def modified (S : Finset (Fin r)) : Product A :=
  let l := d.functional S
  m - l.smulRight (l.smulRight (m (d.p S) (d.p S) - d.p S))

/-- Modified multiplier at the partial sum (dictionary §4). -/
noncomputable def multiplier (S : Finset (Fin r)) : Module.End ℝ A := d.modified S (d.p S)

variable [FiniteDimensional ℝ A]

/-- One-cluster projection of the modified multiplier (dictionary §4). -/
noncomputable def Q (S : Finset (Fin r)) : Module.End ℝ A :=
  if S = ∅ then 0 else if S = Finset.univ then 1 else oneCluster (d.multiplier S)

/-- Corner with inherited norm (dictionary §4). -/
noncomputable abbrev B (S : Finset (Fin r)) := (d.Q S).range

/-- Corner unit; the projection fixes the partial sum (t2-uniformity 3). -/
noncomputable def unit (S : Finset (Fin r)) : d.B S := (d.Q S).rangeRestrict (d.p S)

/-- Exact-unit dictionary product on the range (t2-uniformity 3). -/
noncomputable def diamond (S : Finset (Fin r)) : Product (d.B S) :=
  unitalize (compress (d.Q S) (d.modified S)) (d.unit S)

/-- Rounded mixed operator in its specified order, using ambient multiplication (dictionary §4). -/
noncomputable def H (S T : Finset (Fin r)) : Module.End ℝ A :=
  roundOp (4 • (m (d.p S) * m (d.p T)))

/-- Range of the ordered mixed projection (dictionary §4). -/
noncomputable abbrev E (S T : Finset (Fin r)) := (d.H S T).range

/-- Integer mixed dimension (t2-links (a)). -/
noncomputable def mixedDim (S T : Finset (Fin r)) := Module.finrank ℝ (d.E S T)

/-- Link relation (dictionary §4). -/
def Linked (i j : Fin r) : Prop := i = j ∨ d.E {i} {j} ≠ ⊥

/-- Maximal eligible size refers to the pre-reset tolerance (t2-uniformity 5). -/
def Maximal (_d : Diagonal m e h r) : Prop :=
  ∀ (k : ℕ) (v : Diag k →ₗ[ℝ] A), IsApproxIncl tau (· * ·) 1 (fun x y ↦ m x y) e v → k ≤ r

end Diagonal

end AlmostIdempotent.N2
