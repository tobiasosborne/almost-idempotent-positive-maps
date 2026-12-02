/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Algebra.Ring.IsFormallyReal
public import Mathlib.Analysis.Complex.Polynomial.Basic
public import Mathlib.RingTheory.Artinian.Module

/-!
# Formally real algebras

## Implementation notes

Injective nonunital maps preserve nonzero square summands, including in nonassociative rings.
The Artinian splitting then identifies finite-dimensional formally real commutative real algebras.
-/

@[expose] public section

/-- Formal reality pulls back along an injective nonunital ring homomorphism. -/
theorem Function.Injective.isFormallyReal {R S : Type*} [NonUnitalNonAssocRing R]
    [NonUnitalNonAssocRing S] [IsFormallyReal S] (f : R →ₙ+* S) (hf : Function.Injective f) :
    IsFormallyReal R := by
  have lift {x : R} (h : IsSumNonzeroSq x) : IsSumNonzeroSq (f x) := by
    induction h with
    | sq ha => rw [map_mul]; exact .sq (fun hz ↦ ha (hf (hz.trans (map_zero f).symm)))
    | sq_add ha _ ih =>
      rw [map_add, map_mul]
      exact .sq_add (fun hz ↦ ha (hf (hz.trans (map_zero f).symm))) ih
  exact ⟨fun h ↦ IsFormallyReal.not_isSumNonzeroSq_zero (map_zero f ▸ lift h)⟩

namespace IsFormallyReal

/-- A finite formally real field over the reals consists of scalars, HOS 2.9.4(ii). -/
theorem algebraMap_real_surjective (K : Type*) [Field K] [Algebra ℝ K]
    [FiniteDimensional ℝ K] [IsFormallyReal K] : Function.Surjective (algebraMap ℝ K) := by
  rcases Real.nonempty_algEquiv_or K with h | h
  · obtain ⟨e⟩ := h
    intro x
    exact ⟨e x, e.injective (by simp)⟩
  · obtain ⟨e⟩ := h
    exfalso
    have h : e.symm Complex.I * e.symm Complex.I + (1 : K) * 1 = 0 := by
      apply e.injective
      simp
    exact one_ne_zero (show (1 : K) = 0 by
      simpa using IsFormallyReal.eq_zero_of_add_left
        (.mul_self (e.symm Complex.I)) (.mul_self (1 : K)) h)

/-- A reduced finite real algebra with formally real field factors splits over ℝ,
HOS 2.9.3–4. This includes the zero ring. -/
theorem exists_algEquiv_pi_real (R : Type*) [CommRing R] [Algebra ℝ R] [FiniteDimensional ℝ R]
    [IsFormallyReal R] : ∃ n : ℕ, Nonempty (R ≃ₐ[ℝ] (Fin n → ℝ)) := by
  classical
  let : IsArtinianRing R := .of_finite ℝ R
  let ι := MaximalSpectrum R
  let K (i : ι) := R ⧸ i.asIdeal
  let (i : ι) : Field (K i) := Ideal.Quotient.field i.asIdeal
  let e := (IsArtinianRing.equivPi R).restrictScalars ℝ
  let : IsFormallyReal (∀ i, K i) :=
    Function.Injective.isFormallyReal e.symm.toRingEquiv.toRingHom.toNonUnitalRingHom
      e.symm.injective
  let (i : ι) : IsFormallyReal (K i) := by
    let f : K i →ₙ+* (∀ j, K j) :=
      { toFun := Pi.single i
        map_zero' := by simp
        map_add' := Pi.single_add i
        map_mul' := Pi.single_mul i }
    apply Function.Injective.isFormallyReal f
    intro x y h
    change Pi.single i x = Pi.single i y at h
    simpa using congrFun h i
  let := Fintype.ofFinite ι
  let g (i : ι) : ℝ ≃ₐ[ℝ] K i := AlgEquiv.ofBijective (Algebra.ofId ℝ (K i))
    ⟨(algebraMap ℝ (K i)).injective, algebraMap_real_surjective (K i)⟩
  exact ⟨_, ⟨(e.trans (AlgEquiv.piCongrRight fun i ↦ (g i).symm)).trans
    (AlgEquiv.piCongrLeft' ℝ (fun _ : ι ↦ ℝ) (Fintype.equivFin ι))⟩⟩

end IsFormallyReal
