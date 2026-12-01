/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.EstimateConstants

/-!
# Constants of t2-effective and its inputs

Scales below take the working defect as argument.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- Coefficient or threshold of t2-class-unit 2. -/
noncomputable def unitRadius : ℝ := 1 / 8

/-- Coefficient or threshold of t2-class-unit 5. -/
noncomputable def workFactor : ℝ := 20

/-- Coefficient or threshold of t2-idempotent 2. -/
noncomputable def splitRadius : ℝ := 1 / 4

/-- Coefficient or threshold of t2-peirce 2. -/
noncomputable def peirceRadius : ℝ := (10 : ℝ) ^ (-14 : ℤ)

/-- Coefficient or threshold of t2-peirce 1. -/
noncomputable def peirceCubic : ℝ := 56

/-- Coefficient or threshold of t2-peirce 2. -/
noncomputable def projectionBound : ℝ := 320

/-- Coefficient or threshold of t2-peirce 2. -/
noncomputable def clusterResidual : ℝ := 10 ^ 5

/-- Coefficient or threshold of t2-peirce 5. -/
noncomputable def cornerFactor : ℝ := 2 * 10 ^ 11

/-- Coefficient or threshold of t2-rank2 5. -/
noncomputable def spinFactorBound : ℝ := 130000

/-- Coefficient or threshold of t2-reset-linf 3. -/
noncomputable def coordinateRadius : ℝ := (10 : ℝ) ^ (-320 : ℤ)

/-- Coefficient or threshold of t2-reset-linf 3. -/
noncomputable def coordinateStep : ℝ := 10 ^ 310

/-- Coefficient or threshold of t2-reset-linf QED. -/
noncomputable def coordinateBound : ℝ := 10 ^ 311

/-- Coefficient or threshold of t2-reset-linf 3. -/
noncomputable def coordinateMove : ℝ := 200

/-- Coefficient or threshold of t2-reset-bijective 5. -/
noncomputable def matrixK : ℝ := 10 ^ 4

/-- Coefficient or threshold of t2-reset-bijective 6. -/
noncomputable def spinK : ℝ := 5

/-- Coefficient or threshold of t2-albert-reset-structural 5. -/
noncomputable def albertK : ℝ := 10 ^ 3

/-- Coefficient or threshold of t2-reset-bijective 8. -/
noncomputable def sumK : ℝ := 10 ^ 7

/-- Coefficient or threshold of t2-reset-bijective 10. -/
noncomputable def bijectiveRadius : ℝ := (10 : ℝ) ^ (-4 : ℤ) / sumK ^ 2

/-- Coefficient or threshold of t2-reset-bijective 10. -/
noncomputable def bijectiveMove : ℝ := 34 * sumK

/-- Coefficient or threshold of t2-effective preamble. -/
noncomputable def resetBound : ℝ := max 1 (max coordinateBound resetConstB)

/-- Coefficient or threshold of t2-effective preamble. -/
noncomputable def tau : ℝ := min splitRadius (min (coordinateRadius / 2) (bijectiveRadius / 2))

/-- Coefficient or threshold of t2-uniformity 2. -/
noncomputable def modFactor : ℝ := 1 + 192 * resetBound

/-- Coefficient or threshold of t2-uniformity 3. -/
noncomputable def cornerD : ℝ := cornerFactor * modFactor

/-- Coefficient or threshold of t2-effective 1. -/
noncomputable def gridFactor : ℝ := 10 ^ 50

/-- Coefficient or threshold of t2-effective 2. -/
noncomputable def edgeFactor : ℝ := 10 ^ 6

/-- Coefficient or threshold of t2-effective 3. -/
noncomputable def tensorFactor : ℝ := 10 ^ 5

/-- Coefficient or threshold of t2-effective 3. -/
noncomputable def polarFactor : ℝ := 10 ^ 18

/-- Coefficient or threshold of t2-effective 7.4. -/
noncomputable def tableCost : ℝ := 44499666465214834958528692850966528

/-- Coefficient or threshold of t2-effective 7.4. -/
noncomputable def certM : ℝ := 1000 * tableCost

/-- Coefficient or threshold of t2-effective 7.5. -/
noncomputable def columnFactor : ℝ := 10 ^ 23 * (certM + 1)

/-- Coefficient or threshold of t2-effective 5.1. -/
noncomputable def spinTest : ℝ := 5 * 10 ^ 6

/-- Coefficient or threshold of t2-effective 5.2. -/
noncomputable def triangleTest : ℝ := 10 ^ 8

/-- Coefficient or threshold of t2-effective 4.3. -/
noncomputable def mergeTest : ℝ := 10 ^ 6

/-- Coefficient or threshold of t2-effective 4.2. -/
noncomputable def refineTest : ℝ := 10 ^ 4

/-- Coefficient or threshold of t2-effective 6.1. -/
noncomputable def columnTest : ℝ := 16

/-- The normalized ambient defect h (t2-class-unit 5 and t2-effective preamble). -/
noncomputable def workingDefect (ε : ℝ) := workFactor * ε

/-- Common error for reset corners (t2-effective 1). -/
noncomputable def t (h : ℝ) := resetBound * cornerD * h

/-- Three-block comparison error (t2-effective 1). -/
noncomputable def grid (h : ℝ) := gridFactor * t h

/-- Square and Euclidean-form scale l (t2-effective 2). -/
noncomputable def edgeError (h : ℝ) := edgeFactor * grid h

/-- Norm-composition residual u (t2-effective 3). -/
noncomputable def tensorError (h : ℝ) := tensorFactor * edgeError h

/-- Tensor correction tolerance (t2-effective 3). -/
noncomputable def triangle (h : ℝ) := polarFactor * tensorError h

/-- Local projected column estimate on the whole unit ball (t2-effective 7.5). -/
noncomputable def localCost := 231 ^ 2 * certM + 10 ^ 21

end AlmostIdempotent.N2
