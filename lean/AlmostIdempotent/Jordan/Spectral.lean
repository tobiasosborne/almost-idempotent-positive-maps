/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Algebra.Ring.IsFormallyReal
public import AlmostIdempotent.Jordan.Spectral.Refinement
public import AlmostIdempotent.Jordan.OneGenerated
public import Mathlib.LinearAlgebra.FiniteDimensional.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma

/-!
# Finite spectral frames

## Implementation notes

The algebraic splitting precedes refinement in the ambient Peirce corners (HOS 2.9.3–4).
-/

@[expose] public section

namespace AlmostIdempotent.RealJordanAlgebra

/-- A finite formally real field over the reals consists of scalars, HOS 2.9.4(ii). -/
theorem algebraMap_surjective_of_formallyReal (K : Type*) [Field K] [Algebra ℝ K]
    [FiniteDimensional ℝ K] [IsFormallyReal K] : Function.Surjective (algebraMap ℝ K) :=
  IsFormallyReal.algebraMap_real_surjective K

/-- A reduced finite real algebra with formally real field factors splits over ℝ,
HOS 2.9.3–4. This includes the zero ring. -/
theorem exists_equiv_real_pi (R : Type*) [CommRing R] [Algebra ℝ R] [FiniteDimensional ℝ R]
    [IsFormallyReal R] : ∃ n : ℕ, Nonempty (R ≃ₐ[ℝ] (Fin n → ℝ)) :=
  IsFormallyReal.exists_algEquiv_pi_real R

variable {A : Type*} [RealJordanAlgebra A] [One A] {n : ℕ}

/-- A diagonal expansion relative to a prescribed orthogonal system, HOS 2.9.4(iii). -/
def diagonal (P : OrthogonalSystem A n) (c : Fin n → ℝ) : A := ∑ i, c i • P.point i

/-- The diagonal of a constant function is a scalar multiple of the unit. -/
theorem diagonal_const (P : OrthogonalSystem A n) (r : ℝ) :
    diagonal P (fun _ ↦ r) = r • 1 := by rw [diagonal, ← Finset.smul_sum, P.sum_eq_one]

/-- Diagonal expansions preserve subtraction. -/
theorem diagonal_sub (P : OrthogonalSystem A n) (c d : Fin n → ℝ) :
    diagonal P (fun i ↦ c i - d i) = diagonal P c - diagonal P d := by
  simp [diagonal, sub_smul, Finset.sum_sub_distrib]

/-- Multiplication by a frame point extracts its diagonal term. -/
theorem point_mul_diagonal (P : OrthogonalSystem A n) (c : Fin n → ℝ) (i : Fin n) :
    P.point i * diagonal P c = c i • P.point i := by
  unfold diagonal
  rw [Finset.mul_sum, Finset.sum_eq_single i]
  · rw [mul_smul_comm, (P.idem i).eq]
  · intro j _ hj
    rw [mul_smul_comm, P.orthogonal hj.symm, smul_zero]
  · simp

/-- Diagonal expansions multiply coordinatewise. -/
theorem diagonal_mul (P : OrthogonalSystem A n) (c d : Fin n → ℝ) :
    diagonal P c * diagonal P d = diagonal P (fun i ↦ c i * d i) := by
  change (∑ i, c i • P.point i) * diagonal P d = ∑ i, (c i * d i) • P.point i
  simp only [Finset.sum_mul, smul_mul_assoc, point_mul_diagonal, smul_smul]

/-- A primitive compression of a diagonal retains exactly its coordinate. -/
theorem quadraticRep_point_diagonal (P : OrthogonalSystem A n) (c : Fin n → ℝ) (i : Fin n) :
    quadraticRep (P.point i) (diagonal P c) = c i • P.point i := by
  change (2 : ℕ) • (P.point i * (P.point i * diagonal P c)) -
    (P.point i * P.point i) * diagonal P c = _
  rw [(P.idem i).eq, point_mul_diagonal, mul_smul_comm, (P.idem i).eq, two_smul,
    add_sub_cancel_right]

/-- Refinement records exactly which minimal pieces sum to each old idempotent.
Empty fibers account for zero entries (HOS 2.9.4(iii)). -/
def Refines {m : ℕ} (Q : OrthogonalSystem A m) (P : OrthogonalSystem A n) : Prop :=
  ∃ f : Fin m → Fin n, ∀ i, ∑ j ∈ Finset.univ.filter (fun j => f j = i), Q.point j = P.point i

variable [hu : Std.LawfulIdentity (α := A) (· * ·) 1] [hd : FiniteDimensional ℝ A]
  [hr : IsFormallyReal A]
include hu hd hr

/-- Initial spectral expansion using identities of the factors of the generated algebra,
HOS 2.9.3 and 2.9.4(iii). -/
theorem exists_diagonal (x : A) :
    ∃ (m : ℕ) (P : OrthogonalSystem A m) (c : Fin m → ℝ), diagonal P c = x := by
  classical
  let := generated_formallyReal x
  let : FiniteDimensional ℝ (generated x) :=
    FiniteDimensional.of_injective (generated x).toSubmodule.subtype Subtype.val_injective
  obtain ⟨m, ⟨e⟩⟩ := exists_equiv_real_pi (generated x)
  let v : (Fin m → ℝ) →ₗ[ℝ] A := (generated x).toSubmodule.subtype.comp e.symm.toLinearMap
  have vmul (a b : Fin m → ℝ) : v (a * b) = v a * v b :=
    congrArg Subtype.val (e.symm.map_mul a b)
  let d (i : Fin m) : Fin m → ℝ := Pi.single i 1
  let P : OrthogonalSystem A m :=
    { point := fun i ↦ v (d i)
      idem := fun i ↦ by
        change v (d i) * v (d i) = v (d i)
        rw [← vmul]; congr 1; funext j; by_cases h : j = i <;> simp [d, h]
      orthogonal := fun i j h ↦ by
        change v (d i) * v (d j) = 0
        rw [← vmul, ← map_zero v]; congr 1; funext k
        by_cases hi : k = i <;> by_cases hj : k = j <;> simp_all [d]
      sum_eq_one := by
        rw [← map_sum]
        have h : ∑ i, d i = 1 := by ext j; simp [d, Finset.sum_apply, Pi.single_apply]
        rw [h]; exact congrArg Subtype.val e.symm.map_one }
  let c := e (generator x)
  refine ⟨m, P, c, ?_⟩
  change ∑ i, c i • v (d i) = x
  simp_rw [← map_smul v, ← map_sum]
  have h : ∑ i, c i • d i = c := by ext j; simp [d, Finset.sum_apply, Pi.single_apply, mul_ite]
  rw [h]
  exact congrArg Subtype.val (e.symm_apply_apply (generator x))

-- The fixed unital interface also applies when the proof only uses the corner unit.
set_option linter.unusedSectionVars false in
/-- Scalar-corner criterion for minimality, HOS 2.9.4(ii). -/
theorem minimal_iff_scalar_corner {p : A} (hp : IsIdempotentElem p) :
    IsMinimalIdempotent p ↔ p ≠ 0 ∧ ∀ x ∈ peirceSpace p 1, ∃ t : ℝ, x = t • p := by
  classical
  constructor
  · intro hm
    refine ⟨hm.2.1, fun x hx ↦ ?_⟩
    let S := (peirceSpace p 1).toNonUnitalSubalgebra fun _ _ ↦
      mul_mem_peirceSpace hp (Or.inr rfl)
    let : RealJordanAlgebra S :=
      { S.toNonUnitalNonAssocRing, (inferInstance : Module ℝ S),
        (inferInstance : IsScalarTower ℝ S S), (inferInstance : SMulCommClass ℝ S S) with
        mul_comm := fun a b ↦ Subtype.ext (mul_comm (a : A) b)
        lmul_comm_rmul_rmul := fun a b ↦ Subtype.ext (IsCommJordan.lmul_comm_rmul_rmul (a : A) b) }
    let : One S := ⟨⟨p, mem_peirceOneSpace.mpr hp.eq⟩⟩
    let : Std.LawfulIdentity (α := S) (· * ·) 1 :=
      { left_id := fun a ↦ Subtype.ext (mem_peirceOneSpace.mp a.property)
        right_id := fun a ↦ Subtype.ext ((mul_comm (a : A) p).trans
          (mem_peirceOneSpace.mp a.property)) }
    let : IsFormallyReal S := Function.Injective.isFormallyReal
      (NonUnitalSubalgebraClass.subtype S : S →ₙ+* A) Subtype.val_injective
    let : FiniteDimensional ℝ S := FiniteDimensional.of_injective S.toSubmodule.subtype
      Subtype.val_injective
    obtain ⟨m, P, c, he⟩ := exists_diagonal (⟨x, hx⟩ : S)
    have hpoint (i : Fin m) : (P.point i : A) = 0 ∨ (P.point i : A) = p :=
      hm.2.2 _ (congrArg Subtype.val (P.idem i).eq) (mem_peirceOneSpace.mp (P.point i).property)
    refine ⟨∑ i, if (P.point i : A) = p then c i else 0, ?_⟩
    have h := congrArg S.toSubmodule.subtype he
    change S.toSubmodule.subtype (∑ i, c i • P.point i) = x at h
    rw [← h, map_sum, Finset.sum_smul]
    apply Finset.sum_congr rfl
    intro i _
    change c i • (P.point i : A) = _ • p
    rcases hpoint i with h | h <;> simp [h, Ne.symm hm.2.1]
  · rintro ⟨hne, h⟩
    refine ⟨hp, hne, fun q hq hpq ↦ ?_⟩
    obtain ⟨t, ht⟩ := h q (mem_peirceOneSpace.mpr hpq)
    have ht' : t * t = t := smul_left_injective ℝ hne (by
      simpa only [ht, smul_mul_assoc, mul_smul_comm, hp.eq, smul_smul] using hq.eq)
    rcases (mul_eq_zero.mp (show t * (t - 1) = 0 by linarith)) with h | h
    · simp [ht, h]
    · simp [ht, sub_eq_zero.mp h]

-- Refinement by splitting only uses finite dimension among the fixed spectral hypotheses.
set_option linter.unusedSectionVars false in
/-- Every orthogonal system refines to a frame, HOS 2.9.4(iii). -/
theorem exists_refining_frame (P : OrthogonalSystem A n) :
    ∃ (m : ℕ) (F : Frame A m), Refines F.toOrthogonalSystem P := by
  classical
  choose s hsum hmem horth using fun i ↦ exists_minimal_pieces (P.point i) (P.idem i)
  let ι := (i : Fin n) × ↥(s i)
  let e := (Fintype.equivFin ι).symm
  let v (k : ι) : A := k.2.val
  have hmin (k : ι) : IsMinimalIdempotent (v k) := (hmem _ _ k.2.property).1
  have ho : Pairwise fun k l : ι ↦ v k * v l = 0 := by
    rintro ⟨i, x, hx⟩ ⟨j, y, hy⟩ h
    by_cases hij : i = j
    · subst j
      change x * y = 0
      exact horth i hx hy (fun he ↦ h (by subst y; rfl))
    · exact mul_eq_zero_of_orthogonal_support (P.idem i) (P.idem j) (P.orthogonal hij)
        (hmem _ _ hx).2 (hmem _ _ hy).2
  have fiber (i : Fin n) : ∑ j : ↥(s i), (j : A) = P.point i := by
    exact (Finset.sum_coe_sort (s i) (fun x : A ↦ x)).trans (hsum i)
  let F : Frame A (Fintype.card ι) :=
    { point := fun i ↦ v (e i)
      idem := fun i ↦ (hmin (e i)).1
      minimal := fun i ↦ hmin (e i)
      orthogonal := fun _ _ h ↦ ho (e.injective.ne h)
      sum_eq_one := by
        rw [e.sum_comp v, Fintype.sum_sigma]
        simpa only [v, fiber] using P.sum_eq_one }
  refine ⟨_, F, fun j ↦ (e j).1, fun i ↦ ?_⟩
  rw [Finset.sum_filter]
  change ∑ j, (if (e j).1 = i then v (e j) else 0) = _
  rw [e.sum_comp (fun j ↦ if j.1 = i then v j else 0), Fintype.sum_sigma]
  simpa [v, Finset.sum_ite_irrel] using fiber i

/-- Finite spectral theorem with primitive summands, HOS 2.9.4(iii). -/
theorem exists_spectral_frame (x : A) :
    ∃ (m : ℕ) (F : Frame A m) (c : Fin m → ℝ), diagonal F.toOrthogonalSystem c = x := by
  obtain ⟨n, P, c, rfl⟩ := exists_diagonal x
  obtain ⟨m, F, f, hf⟩ := exists_refining_frame P
  refine ⟨m, F, c ∘ f, ?_⟩
  unfold diagonal
  rw [← Finset.sum_fiberwise Finset.univ f]
  apply Finset.sum_congr rfl
  intro i _
  rw [← hf i, Finset.smul_sum]
  exact Finset.sum_congr rfl fun j hj ↦ by simp [(Finset.mem_filter.mp hj).2]

end AlmostIdempotent.RealJordanAlgebra
