/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Ambient.Defs
public import AlmostIdempotent.Jordan.Models.Model
import AlmostIdempotent.Inputs.AlbertWitness
import AlmostIdempotent.Jordan.Models.RankTwo
import AlmostIdempotent.Jordan.Special
import Mathlib.Analysis.CStarAlgebra.Projection

/-!
# Exceptional and rank-two Jordan algebras

## Implementation notes
The closed subspace inherits a formally real Jordan product. A spectral frame has two
points under the rank and dimension hypotheses, and Peirce decomposition at that pair
identifies the spin factor. Simplicity follows from the dimension of its vector part.
-/

@[expose] public section

namespace AlmostIdempotent.Inputs

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
/-- HOS Corollary 2.8.5, `refs/hos/hos-book.pdf`, exceptional Albert algebra:
even a nonunital embedding into an associative symmetrization is impossible. -/
theorem albertExceptional {A : Type*} [Ring A] [Algebra ℝ A] (u : Albert →ₗ[ℝ] A)
    (hu : ∀ x y, u (x * y) = (2⁻¹ : ℝ) • (u x * u y + u y * u x)) :
    ¬ Function.Injective u := by
  intro hi
  obtain ⟨x, y, z, h⟩ := AlbertWitness.exists_ne_zero
  apply h
  apply hi
  rw [map_zero]
  exact (map_glennie _ _ u.toAddMonoidHom hu x y z).trans (glennie_special ..)

/-- Three nonzero orthogonal projections in a concrete Jordan subspace, `s-spin` ⟨1⟩5. -/
def HasThree (C : Submodule ℝ (selfAdjoint (E →L[ℂ] E))) :=
  ∃ q : Fin 3 → selfAdjoint (E →L[ℂ] E), (∀ i, q i ∈ C ∧ q i ≠ 0 ∧ jordanMul (q i) (q i) = q i) ∧
    ∀ i j, i ≠ j → (q i : E →L[ℂ] E) * q j = 0

/-- A minimal nonzero projection of C, HOS §2.9. -/
def MinimalIn (C : Submodule ℝ (selfAdjoint (E →L[ℂ] E))) (p : selfAdjoint (E →L[ℂ] E)) :=
  p ∈ C ∧ p ≠ 0 ∧ jordanMul p p = p ∧
  ∀ q ∈ C, jordanMul q q = q → q ≤ p → q = 0 ∨ q = p

/-- Simplicity expressed in terms of Jordan ideals of a concrete subspace. -/
def SimpleIn (C : Submodule ℝ (selfAdjoint (E →L[ℂ] E))) :=
  ∀ I : Submodule ℝ (selfAdjoint (E →L[ℂ] E)), I ≤ C →
    (∀ x ∈ C, ∀ y ∈ I, jordanMul x y ∈ I) → I = ⊥ ∨ I = C

open RealJordanAlgebra

/-- Self-adjoint operators on the concrete Hilbert space. -/
private abbrev Herm (E : Type*) [NormedAddCommGroup E] [InnerProductSpace ℂ E]
    [FiniteDimensional ℂ E] := selfAdjoint (E →L[ℂ] E)

/-- Multiplication and unit closure for the local instances on the subspace. -/
private class ClosedUnderJordan (C : Submodule ℝ (Herm E)) : Prop where
  /-- The ambient identity belongs to the subspace. -/
  unit_mem : 1 ∈ C
  /-- The subspace contains every product of two of its elements. -/
  mul_mem : ∀ a ∈ C, ∀ b ∈ C, jordanMul a b ∈ C

noncomputable section Concrete

variable {C : Submodule ℝ (Herm E)} [hc : ClosedUnderJordan C]

/-- The ambient identity regarded as an element of the closed subspace. -/
private local instance : One C := ⟨⟨1, hc.unit_mem⟩⟩

/-- Restriction of ambient Jordan multiplication. -/
private local instance : Mul C :=
  ⟨fun a b ↦ ⟨jordanMul a b, hc.mul_mem _ a.property _ b.property⟩⟩

/-- Underlying complex operator. -/
private abbrev op (a : C) : E →L[ℂ] E := a.val.val

omit hc in
/-- The underlying operator determines the element of the subspace. -/
private theorem op_inj : Function.Injective (op (C := C)) :=
  Subtype.val_injective.comp Subtype.val_injective

/-- The underlying operator of a product is the associative symmetrization. -/
private theorem op_prod (a b : C) : op (a * b) = symmProduct (op a) (op b) := rfl

/-- Jordan squares are ordinary operator squares. -/
private theorem op_sq (a : C) : op (a * a) = op a * op a := by
  change (2⁻¹ : ℝ) • (op a * op a + op a * op a) = _
  rw [← two_smul ℝ, inv_smul_smul₀ (by norm_num : (2 : ℝ) ≠ 0)]

/-- The Jordan identity is inherited from associative symmetrization. -/
private local instance : RealJordanAlgebra C where
  mul := (· * ·)
  mul_comm a b := op_inj (by simp only [op_prod, symmProduct, add_comm])
  left_distrib a b c := op_inj (by
    change symmProduct (op a) (op b + op c) = symmProduct _ _ + symmProduct _ _
    simp [symmProduct, mul_add, add_mul, smul_add, add_add_add_comm])
  right_distrib a b c := op_inj (by
    change symmProduct (op a + op b) (op c) = symmProduct _ _ + symmProduct _ _
    simp [symmProduct, mul_add, add_mul, smul_add, add_add_add_comm])
  zero_mul a := op_inj (by change symmProduct 0 (op a) = 0; simp [symmProduct])
  mul_zero a := op_inj (by change symmProduct (op a) 0 = 0; simp [symmProduct])
  smul_assoc t a b := op_inj (by
    change symmProduct (t • op a) (op b) = t • symmProduct (op a) (op b)
    simp [symmProduct, smul_add, smul_comm t (2⁻¹ : ℝ)])
  smul_comm t a b := op_inj (by
    change t • symmProduct (op a) (op b) = symmProduct (op a) (t • op b)
    simp [symmProduct, smul_add, smul_comm t (2⁻¹ : ℝ)])
  lmul_comm_rmul_rmul a b := op_inj (symmProduct_jordan (op a) (op b))

/-- The ambient identity is a unit for the restricted Jordan product. -/
private local instance : Std.LawfulIdentity (α := C) (· * ·) 1 where
  left_id a := op_inj (by
    change (2⁻¹ : ℝ) • (1 * op a + op a * 1) = _
    rw [one_mul, mul_one, ← two_smul ℝ, inv_smul_smul₀ (by norm_num : (2 : ℝ) ≠ 0)])
  right_id a := op_inj (by
    change (2⁻¹ : ℝ) • (op a * 1 + 1 * op a) = _
    rw [one_mul, mul_one, ← two_smul ℝ, inv_smul_smul₀ (by norm_num : (2 : ℝ) ≠ 0)])

/-- Nonzero squares are strictly positive in the ambient operator order. -/
private local instance : IsFormallyReal C where
  not_isSumNonzeroSq_zero := by
    have pos (a : C) (ha : a ≠ 0) : 0 < op (a * a) := by
      have hs : star (op a) = op a := a.val.2.star_eq
      rw [op_sq]
      nth_rw 1 [← hs]
      exact lt_of_le_of_ne (star_mul_self_nonneg _) (fun h ↦ ha (op_inj
        (star_mul_self_eq_zero.mp h.symm)))
    have hpos {a : C} (h : IsSumNonzeroSq a) : 0 < op a := by
      induction h with
      | sq h => exact pos _ h
      | sq_add h _ ih => exact add_pos (pos _ h) ih
    exact fun h ↦ (lt_irrefl (0 : E →L[ℂ] E)) (hpos h)

/-- The concrete Jordan subspace is finite-dimensional over the reals. -/
private local instance : FiniteDimensional ℝ C := by
  letI : FiniteDimensional ℝ (Herm E) :=
    FiniteDimensional.of_injective (selfAdjoint.submodule ℝ (E →L[ℂ] E)).subtype
      Subtype.val_injective
  infer_instance

/-- An idempotent in the subspace gives an orthogonal projection. -/
private theorem isProj {p : C} (h : IsIdempotentElem p) : IsStarProjection (op p) :=
  ⟨(op_sq p).symm.trans (congrArg op h.eq), p.val.property⟩

/-- The Peirce subprojection relation agrees with the ambient order. -/
private theorem below {p q : C} (hp : IsIdempotentElem p) (hq : IsIdempotentElem q) :
    q.val ≤ p.val ↔ p * q = q := by
  change op q ≤ op p ↔ _
  rw [(isProj hq).le_iff_idempotent_sub (isProj hp)]
  have he : IsIdempotentElem (op p - op q) ↔ (p-q)*(p-q) = p-q :=
    ⟨fun h ↦ op_inj ((op_sq _).trans h.eq), fun h ↦ (op_sq _).symm.trans (congrArg op h)⟩
  rw [he, sub_mul, mul_sub, mul_sub, hp.eq, hq.eq, mul_comm q p]
  constructor
  · intro h
    linear_combination (norm := module) (-1/2 : ℝ) • h
  · intro h
    rw [h]; abel

/-- Algebraic and order-theoretic minimality coincide for concrete projections. -/
private theorem minimal_equiv (p : C) : MinimalIn C p.val ↔ IsMinimalIdempotent p := by
  constructor
  · rintro ⟨_, hn, hi, h⟩
    have hp : IsIdempotentElem p := Subtype.ext hi
    refine ⟨hp, fun he ↦ hn (congrArg Subtype.val he), fun q hq he ↦ ?_⟩
    exact (h q q.property (congrArg Subtype.val hq.eq) ((below hp hq).mpr he)).imp
      Subtype.ext Subtype.ext
  · intro h
    refine ⟨p.property, fun he ↦ h.2.1 (Subtype.ext he), congrArg Subtype.val h.1.eq, ?_⟩
    intro q hq hi he
    let r : C := ⟨q,hq⟩
    have hr : IsIdempotentElem r := Subtype.ext hi
    exact (h.2.2 r hr ((below h.1 hr).mp he)).imp (congrArg Subtype.val) (congrArg Subtype.val)

/-- Orthogonal Jordan idempotents annihilate one another as ordinary operators. -/
private theorem op_orth {a b : C} (ha : IsIdempotentElem a) (hb : IsIdempotentElem b)
    (h : a * b = 0) : op a * op b = 0 := by
  have eq := symmProduct_quadratic (op b) (op a)
  change (2 : ℝ) • op (b * (b * a)) - op ((b*b)*a) = _ at eq
  have he : b * a = 0 := by rw [mul_comm, h]
  rw [hb.eq, he, mul_zero] at eq
  have hz : op b * op a * op b = 0 := by simpa [op] using eq.symm
  apply star_mul_self_eq_zero.mp
  calc
    _ = op b * ((op a * op a) * op b) := by
      simp only [star_mul, show star (op a) = op a from a.val.2.star_eq,
        show star (op b) = op b from b.val.2.star_eq, mul_assoc]
    _ = 0 := by rw [(isProj ha).isIdempotentElem.eq, ← mul_assoc, hz]

/-- A primitive frame has exactly two points when triples and scalar algebras are excluded. -/
private theorem pair_of_no_three (h₂ : ¬ HasThree C) (hd : 2 < Module.finrank ℝ C) :
    ∃ p q : C, IsMinimalIdempotent p ∧ IsMinimalIdempotent q ∧ p + q = 1 := by
  obtain ⟨n,F,_,_⟩ := exists_spectral_frame (0 : C)
  have hn : n ≤ 2 := by
    by_contra! h
    let i (k : Fin 3) : Fin n := k.castLE (by omega)
    apply h₂
    refine ⟨fun k ↦ (F.point (i k)).val, fun k ↦ ?_, fun k l hkl ↦ ?_⟩
    · exact ⟨(F.point _).property, fun he ↦ (F.minimal _).2.1 (Subtype.ext he),
        congrArg Subtype.val (F.idem _).eq⟩
    · exact op_orth (F.idem _) (F.idem _) (F.orthogonal fun he ↦ hkl (Fin.ext (congrArg Fin.val he)))
  interval_cases n
  · have hu : (0 : C) = 1 := by simpa using F.sum_eq_one
    have hdim := finrank_le_one (R := ℝ) (0 : C) fun x ↦ ⟨0, by
      have hh := Std.LawfulLeftIdentity.left_id (op := (· * ·)) (o := (1 : C)) x
      simpa [← hu] using hh⟩
    omega
  · have hu : F.point 0 = 1 := by simpa using F.sum_eq_one
    have h := (minimal_iff_scalar_corner (F.idem 0)).mp (F.minimal 0)
    have hdim := finrank_le_one (R := ℝ) (F.point 0) fun x ↦ by
      obtain ⟨t, ht⟩ := h.2 x (mem_peirceOneSpace.mpr (by rw [hu]; exact Std.LawfulLeftIdentity.left_id x))
      exact ⟨t, ht.symm⟩
    omega
  · exact ⟨F.point 0, F.point 1, F.minimal _, F.minimal _, by simpa [Fin.sum_univ_two] using
      F.sum_eq_one⟩


/-- HOS Theorem 2.9.6, `refs/hos/hos-book.pdf`, rank-at-most-two consequence of the
simple decomposition and frames. Rank-one simple factors are scalar. -/
theorem twoMinimalOfNoThree (C : Submodule ℝ (selfAdjoint (E →L[ℂ] E))) (h₁ : 1 ∈ C)
    (hm : ∀ x ∈ C, ∀ y ∈ C, jordanMul x y ∈ C) (h₂ : ¬ HasThree C)
    (hd : 2 < Module.finrank ℝ C) :
    SimpleIn C ∧ ∃ p q, MinimalIn C p ∧ MinimalIn C q ∧ p + q = 1 := by
  letI : ClosedUnderJordan C := ⟨h₁, hm⟩
  obtain ⟨p,q,hp,hq,hs⟩ := pair_of_no_three h₂ hd
  refine ⟨?_, p.val, q.val, (minimal_equiv _).mpr hp, (minimal_equiv _).mpr hq,
    congrArg Subtype.val hs⟩
  let m := Module.finrank ℝ C - 1
  obtain ⟨j, _, hj⟩ := spinOfPrimitivePair hp hq hs (m := m) (by dsimp [m]; omega)
  intro I hIC hI
  let K := I.comap (C.subtype.comp j.toLinearMap)
  have hk (a b : SpinFactor m) (hb : b ∈ K) : a * b ∈ K := by
    change (j (a*b)).val ∈ I
    rw [hj]
    exact hI _ (j a).property _ hb
  rcases SpinFactor.ideal_eq_bot_or_top (by dsimp [m]; omega) K hk with h | h
  · left
    apply bot_unique
    intro x hx
    obtain ⟨v, hv⟩ := j.surjective (⟨x, hIC hx⟩ : C)
    have hmem : v ∈ K := by change (j v).val ∈ I; simpa [hv] using hx
    rw [h, Submodule.mem_bot] at hmem
    simpa [hmem] using (congrArg (fun y : C ↦ y.val) hv).symm
  · right
    apply le_antisymm hIC
    intro x hx
    obtain ⟨v, hv⟩ := j.surjective (⟨x, hx⟩ : C)
    have hmem : v ∈ K := by rw [h]; trivial
    change (j v).val ∈ I at hmem
    simpa [hv] using hmem

/-- HOS Theorem 2.9.8, `refs/hos/hos-book.pdf`, specialized to a concrete simple algebra
with two minimal projections summing to its unit. -/
theorem spinOfTwoMinimal (C : Submodule ℝ (selfAdjoint (E →L[ℂ] E))) (h₁ : 1 ∈ C)
    (hm : ∀ x ∈ C, ∀ y ∈ C, jordanMul x y ∈ C) (hs : SimpleIn C)
    (hp : ∃ p q, MinimalIn C p ∧ MinimalIn C q ∧ p + q = 1)
    {m : ℕ} (hd : Module.finrank ℝ C = m + 1) :
    ∃ j : SpinFactor m ≃ₗ[ℝ] C, ((j 1 : C) : selfAdjoint (E →L[ℂ] E)) = 1 ∧
      ∀ a b, ((j (a * b) : C) : selfAdjoint (E →L[ℂ] E)) = jordanMul (j a) (j b) := by
  letI : ClosedUnderJordan C := ⟨h₁, hm⟩
  obtain ⟨p, q, hp, hq, he⟩ := hp
  let p' : C := ⟨p, hp.1⟩
  let q' : C := ⟨q, hq.1⟩
  obtain ⟨j, hj, hjm⟩ := spinOfPrimitivePair ((minimal_equiv p').mp hp)
    ((minimal_equiv q').mp hq) (Subtype.ext he) hd
  exact ⟨j, congrArg Subtype.val hj, fun a b ↦ congrArg Subtype.val (hjm a b)⟩

/-- HOS Thms 2.9.6 and 2.9.8, `refs/hos/hos-book.pdf`, combined concrete consequence:
a unital formally real algebra of dimension m+1 > 2 and rank at most two is spin. -/
theorem concreteRankTwo (C : Submodule ℝ (selfAdjoint (E →L[ℂ] E))) (h₁ : 1 ∈ C)
    (hm : ∀ x ∈ C, ∀ y ∈ C, jordanMul x y ∈ C) (h₂ : ¬ HasThree C)
    {m : ℕ} (h : 2 ≤ m) (hd : Module.finrank ℝ C = m + 1) :
    ∃ j : SpinFactor m ≃ₗ[ℝ] C, ((j 1 : C) : selfAdjoint (E →L[ℂ] E)) = 1 ∧
      ∀ a b, ((j (a * b) : C) : selfAdjoint (E →L[ℂ] E)) = jordanMul (j a) (j b) := by
  obtain ⟨hs, hp⟩ := twoMinimalOfNoThree C h₁ hm h₂ (by omega)
  exact spinOfTwoMinimal C h₁ hm hs hp hd

end Concrete

end AlmostIdempotent.Inputs
