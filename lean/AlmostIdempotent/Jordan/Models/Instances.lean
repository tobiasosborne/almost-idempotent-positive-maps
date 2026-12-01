/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.JBAlgebra
public import AlmostIdempotent.Jordan.Models.HermMat
public import AlmostIdempotent.Jordan.Models.SpinFactor

/-!
# Unital JB structures of the concrete models

## Implementation notes

The inductive case distinction identifies the scalar operations as well as the scalar type.
The current `HermMat.IsJBCase` marker supplies the existing normed space but has no
elimination principle identifying its cases. See the gate repair in the layer design.
-/

@[expose] public section

open scoped Quaternion

namespace AlmostIdempotent

/-- The spin-factor product and spin norm satisfy the unital JB laws. -/
theorem SpinFactor.unitalJBLaws (m : ℕ) : UnitalJBAlgebra.Laws (SpinFactor m) := by
  sorry

noncomputable instance (m : ℕ) : UnitalJBAlgebra (SpinFactor m) :=
  .ofLaws (SpinFactor.unitalJBLaws m)

namespace HermMat

/-- Evidence for one of the four standard hermitian models, including its real scalar action. -/
class inductive StandardCase : (𝕜 : Type) → [NonUnitalNonAssocRing 𝕜] → [One 𝕜] →
    [StarRing 𝕜] → [Module ℝ 𝕜] → [StarModule ℝ 𝕜] → ℕ → Prop where
  /-- Real symmetric matrices of every size. -/
  | real (n : ℕ) : StandardCase ℝ n
  /-- Complex hermitian matrices of every size. -/
  | complex (n : ℕ) : StandardCase ℂ n
  /-- Quaternionic hermitian matrices of every size. -/
  | quaternion (n : ℕ) : StandardCase ℍ[ℝ] n
  /-- The Albert algebra. -/
  | albert : StandardCase Octonion 3

attribute [instance] StandardCase.real StandardCase.complex StandardCase.quaternion
  StandardCase.albert

variable {𝕜 : Type} {n : ℕ} [NonUnitalNonAssocRing 𝕜] [One 𝕜] [StarRing 𝕜]
  [Module ℝ 𝕜] [StarModule ℝ 𝕜] [IsJBCase 𝕜 n]

/-- For each standard matrix model the order-unit norm and the fixed matrix product satisfy
the unital JB laws. -/
theorem unitalJBLaws [h : StandardCase 𝕜 n] : UnitalJBAlgebra.Laws (HermMat 𝕜 n) := by
  cases h <;> sorry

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
