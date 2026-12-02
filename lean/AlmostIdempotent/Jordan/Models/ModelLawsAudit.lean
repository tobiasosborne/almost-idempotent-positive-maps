/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

import AlmostIdempotent.Jordan.Models.ModelLaws

/-! # Axiom audit for the model laws -/

#print sig AlmostIdempotent.JBModel.unitalJBLaws
#print axioms AlmostIdempotent.JBModel.unitalJBLaws
#print axioms AlmostIdempotent.SpinFactor.unitalJBLaws
#print axioms AlmostIdempotent.HermMat.unitalJBLaws
#print axioms AlmostIdempotent.HermMat.addGroupNorm
#synth NormedSpace ℝ (AlmostIdempotent.HermMat ℝ 1)
