/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Models.Instances
public import AlmostIdempotent.Jordan.Models.Model
public import AlmostIdempotent.Jordan.Products

/-!
# Unital JB laws of the model direct sum

## Implementation notes

The existing binary and finite dependent product constructions preserve the supplied data
definitionally. We use them to assemble proofs of the laws on the model's componentwise
operations and supremum norm, including for empty families.
-/

@[expose] public section

namespace AlmostIdempotent

namespace UnitalJBAlgebra

/-- A bundled unital JB algebra satisfies the laws on its underlying data. -/
private theorem toLaws (A : Type*) [UnitalJBAlgebra A] : Laws A where
  toIsJBNorm := inferInstance
  toCompleteSpace := inferInstance
  mul_comm := mul_comm
  mul_add := mul_add
  mul_smul := mul_smul_comm
  one_mul := one_mul
  jordan_identity := IsCommJordan.lmul_comm_rmul_rmul

/-- The unital JB laws pass to the binary supremum product. -/
private theorem Laws.prod {A B : Type*} [NormedAddCommGroup A] [NormedAddCommGroup B]
    [NormedSpace ℝ A] [NormedSpace ℝ B] [Mul A] [Mul B] [One A] [One B]
    (hA : Laws A) (hB : Laws B) : Laws (A × B) := by
  letI : UnitalJBAlgebra A := ofLaws hA
  letI : UnitalJBAlgebra B := ofLaws hB
  exact @toLaws (A × B) (UnitalJBAlgebra.prod A B)

/-- The unital JB laws pass to a finite dependent supremum product. -/
private theorem Laws.pi {ι : Type*} [Fintype ι] {A : ι → Type*}
    [∀ i, NormedAddCommGroup (A i)] [∀ i, NormedSpace ℝ (A i)]
    [∀ i, Mul (A i)] [∀ i, One (A i)] (h : ∀ i, Laws (A i)) : Laws (∀ i, A i) := by
  letI : ∀ i, UnitalJBAlgebra (A i) := fun i ↦ ofLaws (h i)
  exact @toLaws (∀ i, A i) (UnitalJBAlgebra.pi A)

end UnitalJBAlgebra

open UnitalJBAlgebra in
/-- The canonical operations and supremum norm of the model satisfy the unital JB laws. -/
theorem JBModel.unitalJBLaws (s : ModelSpec) : UnitalJBAlgebra.Laws (JBModel s) :=
  Laws.prod (Laws.pi fun i ↦ SpinFactor.unitalJBLaws (s.spin.get i))
    (Laws.prod (Laws.pi fun _ ↦ HermMat.unitalJBLaws)
      (Laws.prod (Laws.pi fun _ ↦ HermMat.unitalJBLaws)
        (Laws.prod (Laws.pi fun _ ↦ HermMat.unitalJBLaws)
          (Laws.pi fun _ ↦ HermMat.unitalJBLaws))))

section Coherence

variable (s : ModelSpec) (x y : JBModel s)

example : (UnitalJBAlgebra.ofLaws (JBModel.unitalJBLaws s)).norm x = max ‖x.1‖ ‖x.2‖ := rfl

example : (UnitalJBAlgebra.ofLaws (JBModel.unitalJBLaws s)).mul x y =
    (x.1 * y.1, x.2 * y.2) := rfl

example : (UnitalJBAlgebra.ofLaws (JBModel.unitalJBLaws s)).norm x =
    max (↑(Finset.univ.sup fun i ↦ ‖x.1 i‖₊) : ℝ) ‖x.2‖ := rfl

example (i : Fin s.spin.length) : ((UnitalJBAlgebra.ofLaws (JBModel.unitalJBLaws s)).mul x y).1 i =
    x.1 i * y.1 i := rfl

end Coherence

end AlmostIdempotent
