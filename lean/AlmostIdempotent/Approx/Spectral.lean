/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
public import Mathlib.Topology.Algebra.InfiniteSum.Module

/-!
# Real spectral projections for t2-peirce 2 and dictionary §4

Rounding a Lagrange polynomial separates the three clusters without complexifying the carrier.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- The binomial projection at one (dictionary §4, t2-effective 1.1). -/
noncomputable def roundOp [FiniteDimensional ℝ A] (F : Module.End ℝ A) : Module.End ℝ A :=
  let T := LinearMap.toContinuousLinearMap F
  ((2⁻¹ : ℝ) • (1 + (2 • T - 1) * ∑' k : ℕ,
    (Nat.choose (2 * k) k : ℝ) • (T - T ^ 2) ^ k)).toLinearMap

/-- The real Riesz projection at one via its Lagrange polynomial (t2-peirce 2). -/
noncomputable def oneCluster [FiniteDimensional ℝ A] (T : Module.End ℝ A) :=
  roundOp (2 • T ^ 2 - T)

/-- The zero cluster by reflection (t2-peirce 2). -/
noncomputable def zeroCluster [FiniteDimensional ℝ A] (T : Module.End ℝ A) :=
  oneCluster (1 - T)

/-- The middle cluster is the remaining summand (t2-peirce 2). -/
noncomputable def halfCluster [FiniteDimensional ℝ A] (T : Module.End ℝ A) :=
  1 - zeroCluster T - oneCluster T

/-- Compression and restriction to the range of an operator (dictionary §4). -/
noncomputable def compress (Q : Module.End ℝ A) (m : Product A) : Product (LinearMap.range Q) :=
  (m.compl₁₂ Q.range.subtype Q.range.subtype).compr₂ Q.rangeRestrict

end AlmostIdempotent.N2
