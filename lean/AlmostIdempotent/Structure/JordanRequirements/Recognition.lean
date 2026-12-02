/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.JordanRequirements.Coordinates
import AlmostIdempotent.Structure.ApproxHurwitz
import AlmostIdempotent.Jordan.Models.Albert

/-!
# Recognition of the final doubling stage

## Implementation notes

Transporting the product to an orthonormal basis allows the dimension bound to be applied
at zero defect. The eight-dimensional copy then exhausts the ambient algebra.
-/

@[expose] public section

namespace AlmostIdempotent.N2.Hurwitz

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

/-- The zero-defect case of approximate Hurwitz bounds the dimension by eight. -/
theorem Composition.finrank_le_eight [FiniteDimensional ℝ V] (C : Composition V) :
    Module.finrank ℝ V ≤ 8 := by
  let : Nontrivial V := nontrivial_of_ne C.e 0 (by
    intro h
    simpa [h] using C.norm_unit)
  let n := Module.finrank ℝ V
  let f := (stdOrthonormalBasis ℝ V).repr
  let B : Product (ApproxHurwitz.V n) :=
    (C.mul.compl₁₂ f.symm.toLinearEquiv.toLinearMap f.symm.toLinearEquiv.toLinearMap).compr₂
      f.toLinearEquiv.toLinearMap
  have H := ApproxHurwitz.dimensions (n := n) Module.finrank_pos (u := 0) le_rfl
    (by unfold ApproxHurwitz.radius; positivity) B (by
      intro x y hx hy
      change |‖f (C.mul (f.symm x) (f.symm y))‖ ^ 2 - 1| ≤ 0
      simp [C.norm_mul, hx, hy])
  simp only [List.mem_cons, List.not_mem_nil, or_false] at H
  change n ≤ 8
  omega

variable {C : Composition V} {K : Type*} [AddCommGroup K] [Module ℝ K] [Mul K] [One K]
  [InvolutiveStar K] {q : K → ℝ}

/-- Positive definite squared length makes a composition copy injective. -/
theorem Copy.injective (S : Copy C q) (hq : ∀ a, q a = 0 → a = 0) : Function.Injective S.f :=
  (injective_iff_map_eq_zero _).2 fun a ha ↦ hq a (by simpa [ha] using (S.length a).symm)

/-- Inverting a surjective copy gives norm and multiplication in model coordinates. -/
theorem Copy.coordinates (S : Copy C q) (hq : ∀ a, q a = 0 → a = 0)
    (hs : Function.Surjective S.f) :
    ∃ f : V ≃ₗ[ℝ] K, (∀ x, q (f x) = ‖x‖ ^ 2) ∧ ∀ x y, f (C.mul x y) = f x * f y := by
  let g := LinearEquiv.ofBijective S.f ⟨S.injective hq, hs⟩
  refine ⟨g.symm, fun x ↦ ?_, fun x y ↦ g.injective ?_⟩
  · have H := S.length (g.symm x)
    change ‖g (g.symm x)‖ ^ 2 = _ at H
    simpa using H.symm
  · rw [g.apply_symm_apply]
    change _ = S.f (g.symm x * g.symm y)
    rw [S.prod]
    change _ = C.mul (g (g.symm x)) (g (g.symm y))
    simp

/-- An octonion copy fills the ambient composition algebra. -/
theorem Copy.octonion_surjective [FiniteDimensional ℝ V] (S : Copy C Octonion.normSq) :
    Function.Surjective S.f := by
  let : FiniteDimensional ℝ Octonion := Albert.quaternionPair.symm.finiteDimensional
  have hd : Module.finrank ℝ Octonion = 8 := by
    rw [Albert.quaternionPair.finrank_eq, Module.finrank_prod, Quaternion.finrank_eq_four]
  have hi := S.injective (fun _ ↦ Octonion.normSq_eq_zero.mp)
  exact (LinearMap.injective_iff_surjective_of_finrank_eq_finrank
    ((LinearMap.finrank_le_finrank_of_injective hi).antisymm (hd ▸ C.finrank_le_eight))).mp hi

end AlmostIdempotent.N2.Hurwitz
