/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.Frame
public import AlmostIdempotent.Jordan.OneGenerated
public import Mathlib.LinearAlgebra.FiniteDimensional.Basic

/-!
# Finite spectral frames

## Implementation notes

The algebraic splitting precedes refinement in the ambient Peirce corners (HOS 2.9.3–4).
-/

@[expose] public section

namespace AlmostIdempotent.RealJordanAlgebra

/-- A finite formally real field over the reals consists of scalars, HOS 2.9.4(ii). -/
theorem algebraMap_surjective_of_formallyReal (K : Type*) [Field K] [Algebra ℝ K]
    [FiniteDimensional ℝ K] [IsFormallyReal K] : Function.Surjective (algebraMap ℝ K) := by
  sorry

/-- A reduced finite real algebra with formally real field factors splits over ℝ,
HOS 2.9.3–4. This includes the zero ring. -/
theorem exists_equiv_real_pi (R : Type*) [CommRing R] [Algebra ℝ R] [FiniteDimensional ℝ R]
    [IsFormallyReal R] : ∃ n : ℕ, Nonempty (R ≃ₐ[ℝ] (Fin n → ℝ)) := by
  sorry

variable {A : Type*} [RealJordanAlgebra A] [One A] {n : ℕ}

/-- A diagonal expansion relative to a prescribed orthogonal system, HOS 2.9.4(iii). -/
def diagonal (P : OrthogonalSystem A n) (c : Fin n → ℝ) : A := ∑ i, c i • P.point i

/-- Refinement records exactly which minimal pieces sum to each old idempotent.
Empty fibers account for zero entries (HOS 2.9.4(iii)). -/
def Refines {m : ℕ} (Q : OrthogonalSystem A m) (P : OrthogonalSystem A n) : Prop :=
  ∃ f : Fin m → Fin n, ∀ i, ∑ j ∈ Finset.univ.filter (fun j => f j = i), Q.point j = P.point i

variable [hu : Std.LawfulIdentity (α := A) (· * ·) 1] [hd : FiniteDimensional ℝ A]
  [hr : IsFormallyReal A]
include hu hd hr

/-- Scalar-corner criterion for minimality, HOS 2.9.4(ii). -/
theorem minimal_iff_scalar_corner {p : A} (hp : IsIdempotentElem p) :
    IsMinimalIdempotent p ↔ p ≠ 0 ∧ ∀ x ∈ peirceSpace p 1, ∃ t : ℝ, x = t • p := by
  sorry

/-- Initial spectral expansion using identities of the factors of the generated algebra,
HOS 2.9.3 and 2.9.4(iii). -/
theorem exists_diagonal (x : A) :
    ∃ (m : ℕ) (P : OrthogonalSystem A m) (c : Fin m → ℝ), diagonal P c = x := by
  sorry

/-- Every orthogonal system refines to a frame, HOS 2.9.4(iii). -/
theorem exists_refining_frame (P : OrthogonalSystem A n) :
    ∃ (m : ℕ) (F : Frame A m), Refines F.toOrthogonalSystem P := by
  sorry

/-- Finite spectral theorem with primitive summands, HOS 2.9.4(iii). -/
theorem exists_spectral_frame (x : A) :
    ∃ (m : ℕ) (F : Frame A m) (c : Fin m → ℝ), diagonal F.toOrthogonalSystem c = x := by
  sorry

end AlmostIdempotent.RealJordanAlgebra
