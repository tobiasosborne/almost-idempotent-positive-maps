/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.InnerProductSpace.StarOrder
public import Mathlib.Analysis.CStarAlgebra.ContinuousLinearMap
public import Mathlib.LinearAlgebra.Complex.FiniteDimensional
public import Mathlib.Analysis.Normed.Module.FiniteDimension
public import Mathlib.Analysis.InnerProductSpace.Adjoint

/-!
# The ambient objects: `B(H)`, its hermitian part, positive maps, the Jordan product

Throughout the project a finite-dimensional complex Hilbert space `H` is a type `E` with
`[NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]`, and `B(H)` is
`E →L[ℂ] E` with Mathlib's operator norm, its C⋆-algebra structure and its Loewner order
(`ContinuousLinearMap.instLoewnerPartialOrder`, a `StarOrderedRing`). The hermitian part
`B(H)_sa` is `selfAdjoint (E →L[ℂ] E)` with the subtype norm, order and real module structure.
No matrix norm or matrix order is used for the ambient algebra.

## Main definitions

* `AlmostIdempotent.IsPositiveMap`: a linear map sending `0 ≤ x` to `0 ≤ f x`.
* `AlmostIdempotent.jordanMul`: the Jordan product `a ∘ b = (ab + ba)/2` on the self-adjoint part
  of a star algebra.

## Implementation notes

Bounds on norms of maps are always stated pointwise, `∀ x, ‖f x‖ ≤ c * ‖x‖`. In finite dimension
this is equivalent to `‖f‖ ≤ c` for the induced operator norm (and avoids converting linear maps
to continuous linear maps in statements).
-/

@[expose] public section

namespace AlmostIdempotent

section Positive

variable {R M N : Type*} [Semiring R] [AddCommMonoid M] [AddCommMonoid N] [Module R M]
  [Module R N] [PartialOrder M] [PartialOrder N]

/-- A linear map is *positive* if it maps nonnegative elements to nonnegative elements. -/
def IsPositiveMap (f : M →ₗ[R] N) : Prop :=
  ∀ x, 0 ≤ x → 0 ≤ f x

end Positive

section JordanProduct

variable {A : Type*} [Ring A] [StarRing A] [Module ℝ A] [StarModule ℝ A]

/-- The Jordan product `a ∘ b = (a b + b a) / 2` of two self-adjoint elements of a star ring
with a compatible real module structure. -/
noncomputable def jordanMul (a b : selfAdjoint A) : selfAdjoint A :=
  ⟨(2⁻¹ : ℝ) • ((a : A) * b + (b : A) * a), by
    refine IsSelfAdjoint.smul (by simp [IsSelfAdjoint]) ?_
    simp only [IsSelfAdjoint, star_add, star_mul, a.2.star_eq, b.2.star_eq]
    exact add_comm _ _⟩

@[simp]
theorem coe_jordanMul (a b : selfAdjoint A) :
    (jordanMul a b : A) = (2⁻¹ : ℝ) • ((a : A) * b + (b : A) * a) :=
  rfl

end JordanProduct

section Shortcuts

/-! Shortcut instances for `B(H)_sa`: the generic search through `selfAdjoint`, `Subtype` and
restriction of scalars is slow enough to time out inside larger searches. Each is the instance
Mathlib finds, so no diamond is created (checked by `rfl` below). -/

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]

noncomputable instance instNormedSpaceRealSelfAdjoint : NormedSpace ℝ (selfAdjoint (E →L[ℂ] E)) :=
  inferInstance

example : (instNormedSpaceRealSelfAdjoint : NormedSpace ℝ (selfAdjoint (E →L[ℂ] E))) =
    instNormedSpaceSubtypeMemAddSubgroupSelfAdjointOfTrivialStarOfStarModule := rfl

end Shortcuts

end AlmostIdempotent
