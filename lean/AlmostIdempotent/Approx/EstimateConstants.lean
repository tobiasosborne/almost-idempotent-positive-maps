/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Constants

/-!
# Local constants used by the effective estimates

Each bound is exported in the theorem for its cited step.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- Bound from t2-peirce 3. -/
noncomputable def compressionLoss : ℝ := 6 * 10 ^ 9

/-- Bound from t2-peirce 4. -/
noncomputable def compressionMove : ℝ := 6 * 10 ^ 6

/-- Bound from t2-peirce 4. -/
noncomputable def compressionComparison : ℝ := 7 * 10 ^ 9

/-- Bound from t2-rank2 4. -/
noncomputable def spinFormBound : ℝ := 10000

/-- Bound from t2-rank2 4. -/
noncomputable def spinSquareBound : ℝ := 6200

/-- Bound from t2-reset-linf 1. -/
noncomputable def cellRadius : ℝ := (10 : ℝ) ^ (-300 : ℤ)

/-- Bound from t2-reset-linf 1. -/
noncomputable def cellMove : ℝ := 10 ^ 48

/-- Bound from t2-reset-linf 1. -/
noncomputable def cellDefect : ℝ := 10 ^ 240

/-- Bound from t2-reset-linf 2. -/
noncomputable def averageMove : ℝ := 11

/-- Bound from t2-reset-linf 2. -/
noncomputable def averageDefect : ℝ := 10 ^ 300

/-- Bound from t2-reset-bijective 2. -/
noncomputable def derivationFactor : ℝ := 27

/-- Bound from t2-reset-bijective 3. -/
noncomputable def classicalRotationCost : ℝ := 200

/-- Bound from t2-albert-reset-structural 5. -/
noncomputable def albertAverageCost : ℝ := 30

/-- Bound from t2-reset-bijective 9. -/
noncomputable def newtonLinear : ℝ := 464

/-- Bound from t2-reset-bijective 9. -/
noncomputable def newtonQuadratic : ℝ := 112

/-- Bound from t2-effective 1. -/
noncomputable def projectionComparison : ℝ := 4 * 10 ^ 6

/-- Bound from t2-effective 1.1. -/
noncomputable def mixNorm : ℝ := 17

/-- Bound from t2-effective 1.1. -/
noncomputable def mixMove : ℝ := 10 ^ 25

/-- Bound from t2-effective 2.1. -/
noncomputable def mixedProductBound : ℝ := 1200

/-- Bound from t2-effective 2.1. -/
noncomputable def inverseEdgeBound : ℝ := 200

/-- Bound from t2-effective 4.3. -/
noncomputable def crossBound : ℝ := 110

/-- Bound from t2-effective 5.3. -/
noncomputable def cutMove : ℝ := 80

/-- Bound from t2-effective 5.3. -/
noncomputable def anchorMove : ℝ := 170

/-- Bound from t2-effective 7.2. -/
noncomputable def basisNorm : ℝ := 128

/-- Bound from t2-effective 7.2. -/
noncomputable def seedBound : ℝ := 10 ^ 14

/-- Bound from t2-effective 7.1. -/
noncomputable def relatorBound : ℝ := 10 ^ 7

/-- Bound from t2-effective 3.1. -/
noncomputable def polarSmall : ℝ := 14 * 100 ^ 7

/-- Bound from t2-effective 3.2. -/
noncomputable def assocTest : ℝ := 432

/-- Bound from t2-effective 5.1. -/
noncomputable def twoVertexDefect : ℝ := 31

/-- Bound from t2-effective 5.3. -/
noncomputable def compressionRankError : ℝ := 2000

/-- Bound from t2-effective 1.1. -/
noncomputable def roundResidual : ℝ := 10 ^ 22

/-- Bound from t2-effective 8. -/
noncomputable def budgetScale : ℝ := (10 : ℝ) ^ (-110 : ℤ)

/-- Bound from t2-effective 6.1. -/
noncomputable def columnRadius : ℝ := (10 : ℝ) ^ (-3 : ℤ)

/-- Exponential majorant for the power commutators (t2-reset-linf 1.2). -/
noncomputable def powerGrowth : ℝ := 100

/-- Coefficient bound for products of power polynomials (t2-reset-linf 1.3). -/
noncomputable def powerProductBound : ℝ := 10 ^ 67

end AlmostIdempotent.N2
