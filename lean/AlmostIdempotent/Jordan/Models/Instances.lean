/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.JBAlgebra
public import AlmostIdempotent.Jordan.Models.HermMat
public import AlmostIdempotent.Jordan.Models.SpinFactor
public import AlmostIdempotent.Jordan.Models.SpinJB
import AlmostIdempotent.Jordan.Models.Albert
import AlmostIdempotent.Jordan.FiniteOrderNorm
import Mathlib.LinearAlgebra.Complex.FiniteDimensional

/-!
# Unital JB structures of the concrete models

## Implementation notes

The closed inductive `HermMat.StandardCase` identifies the scalar operations as well as the
scalar type, and gates both the norm instances and the JB laws.
-/

@[expose] public section

open scoped Quaternion

namespace AlmostIdempotent

/-- The spin-factor product and spin norm satisfy the unital JB laws. -/
theorem SpinFactor.unitalJBLaws (m : ℕ) : UnitalJBAlgebra.Laws (SpinFactor m) :=
  SpinFactor.unitalJBLaws_proof m

noncomputable instance (m : ℕ) : UnitalJBAlgebra (SpinFactor m) :=
  .ofLaws (SpinFactor.unitalJBLaws m)

namespace HermMat

variable {𝕜 : Type} {n : ℕ} [NonAssocRing 𝕜] [StarRing 𝕜] [Module ℝ 𝕜] [StarModule ℝ 𝕜]

/-- For each standard matrix model the order-unit norm and the fixed matrix product satisfy
the unital JB laws. -/
theorem unitalJBLaws [h : StandardCase 𝕜 n] : UnitalJBAlgebra.Laws (HermMat 𝕜 n) := by
  cases h <;> exact
    { toCompleteSpace := FiniteDimensional.completeSpace ℝ _
      norm_mul_le := RealJordanAlgebra.jordanNorm_mul_le
      norm_sq := RealJordanAlgebra.jordanNorm_sq
      norm_sq_le := RealJordanAlgebra.jordanNorm_sq_le
      mul_comm := mul_comm
      mul_add := mul_add
      mul_smul := mul_smul_comm
      one_mul := one_mul
      jordan_identity := SatisfiesJordanIdentity.jordan }

noncomputable instance [StandardCase 𝕜 n] : UnitalJBAlgebra (HermMat 𝕜 n) :=
  .ofLaws unitalJBLaws

end HermMat

example (n : ℕ) : (inferInstance : UnitalJBAlgebra (HermMat ℝ n)).one.val = 1 := rfl
example (n : ℕ) (x : HermMat ℍ[ℝ] n) :
    (inferInstance : UnitalJBAlgebra (HermMat ℍ[ℝ] n)).norm x = jordanNorm x := rfl

example (m : ℕ) (x y : SpinFactor m) :
    ((inferInstance : UnitalJBAlgebra (SpinFactor m)).mul x y).vec =
      x.scalar • y.vec + y.scalar • x.vec := rfl
example (n : ℕ) (x : HermMat ℂ n) :
    (inferInstance : UnitalJBAlgebra (HermMat ℂ n)).norm x = jordanNorm x := rfl
example : (inferInstance : UnitalJBAlgebra Albert).one.val = 1 := rfl

end AlmostIdempotent
