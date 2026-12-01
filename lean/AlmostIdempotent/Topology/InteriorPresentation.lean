/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Topology.ParityPolynomialMatrix
public import AlmostIdempotent.Topology.ModMonicMatrix
public import AlmostIdempotent.Topology.CokernelFrame
import AlmostIdempotent.ForMathlib.Analysis.Complex.Polynomial.UnitDiskContinuity
import Mathlib.Analysis.Normed.Module.Convex

/-!
# The finite presentation of the interior polynomial cokernel

## Implementation notes

We take the interior factor after restriction to the squared variable. This makes
the involution constant on coefficient lists, and the central positive sector is
presented by exactly the invariant matrix, including at the branch point.
-/

@[expose] public section

namespace EquivariantKTheory.PolynomialLoop

open Polynomial Matrix Module
open scoped Matrix

variable {d k : ℕ} {s t : Fin k → Bool} (P : PolynomialLoop (d + 1) k s t)

/-- Monic modulus retaining all interior primary summands. -/
noncomputable def interiorModulus (x : Fin (d + 1) → ℂ) : ℂ[X] :=
  (parityMatrix s t (P.entry x)).det.unitDiskFactor

/-- Degree of the modulus, computed on a boundary fiber. -/
def interiorLength : ℕ := 2 * k * P.shift

/-- The order-`n` monomial retains all its roots upon interior factorization. -/
private theorem unitDiskFactor_monomial (n : ℕ) {c : ℂ} (hc : c ≠ 0) :
    (C c * X ^ n).unitDiskFactor = X ^ n := by
  classical
  have he : (C c * X ^ n).unitDiskRoots = Multiset.replicate n 0 := by
    rw [unitDiskRoots_mul (C_ne_zero.mpr hc) (pow_ne_zero _ X_ne_zero)]
    simp only [unitDiskRoots, roots_C, Multiset.filter_zero, zero_add, roots_X_pow,
      Multiset.nsmul_singleton]
    apply Multiset.filter_eq_self.mpr
    intro z hz
    obtain rfl := (Multiset.mem_replicate.mp hz).2
    simp
  simp [unitDiskFactor, he]

/-- The interior modulus is a fixed monomial over the boundary. -/
theorem interiorModulus_boundary (x : Fin (d + 1) → ℂ) (hx : ‖x‖ = 1) :
    P.interiorModulus x = X ^ P.interiorLength := by
  obtain ⟨A, hu, he⟩ := P.parityMatrix_boundary x hx
  rw [interiorModulus, he, det_smul, ← C.map_det, ← pow_mul, mul_comm, unitDiskFactor_monomial _ hu]
  congr 1
  simp [interiorLength]
  ring

/-- Both the degree and coefficients of the monic interior modulus are continuous. -/
private theorem continuousOn_interiorModulus :
    ContinuousOn (fun x => (P.interiorModulus x).natDegree) (Metric.closedBall 0 1) ∧
    ∀ n, ContinuousOn (fun x => (P.interiorModulus x).coeff n) (Metric.closedBall 0 1) := by
  let e := Fintype.equivFin (Fin k ⊕ Fin k)
  let M := fun x => reindex e e (parityMatrix s t (P.entry x))
  have h := continuousOn_unitDiskFactor_det M (b := P.bound + 1) (s := Metric.closedBall 0 1)
    (fun x hx i j => P.natDegree_parityMatrix_le x (by simpa using hx) (e.symm i) (e.symm j))
    (fun i j n => P.continuous_coeff_parityMatrix (e.symm i) (e.symm j) n)
    (fun x hx z hz => by
      rw [show (M x).det = _ from det_reindex_self ..]
      exact eval_det_parityMatrix_ne_zero _ (P.det_ne_zero x (by simpa using hx)) z hz)
  simpa only [interiorModulus, M, det_reindex_self, natDegree_unitDiskFactor] using h

/-- Connectedness propagates the degree from one boundary point throughout the disk. -/
theorem natDegree_interiorModulus (x : Fin (d + 1) → ℂ) (hx : ‖x‖ ≤ 1) :
    (P.interiorModulus x).natDegree = P.interiorLength := by
  have he := (convex_closedBall (0 : Fin (d + 1) → ℂ) 1).isPreconnected.constant
    P.continuousOn_interiorModulus.1 (show x ∈ _ by simpa using hx)
    (show (1 : Fin (d + 1) → ℂ) ∈ _ by simp)
  simpa [P.interiorModulus_boundary 1 (by simp)] using he

/-- Coefficient matrix, with positive rows and columns first. -/
noncomputable def interiorPresentation (x : Fin (d + 1) → ℂ) :=
  let e := Equiv.sumProdDistrib (Fin k) (Fin k) (Fin P.interiorLength)
  reindex e e ((parityMatrix s t (P.entry x)).modMonicMatrix (P.interiorModulus x)
    P.interiorLength)

/-- The finite-dimensional coefficient presentation varies continuously on the disk. -/
theorem continuousOn_interiorPresentation :
    ContinuousOn P.interiorPresentation (Metric.closedBall 0 1) := by
  rw [continuousOn_iff_continuous_domRestrict]
  let D := Metric.closedBall (0 : Fin (d + 1) → ℂ) 1
  have hn (x : D) : ‖(x : Fin (d + 1) → ℂ)‖ ≤ 1 := by simpa [D] using x.property
  exact (continuous_modMonicMatrix (fun x : D => parityMatrix s t (P.entry x))
    (fun x : D => P.interiorModulus x) (fun x => P.natDegree_parityMatrix_le x (hn x))
    (fun i j n => (P.continuous_coeff_parityMatrix i j n).continuous_domRestrict)
    (fun _ => monic_unitDiskFactor _) (fun x => P.natDegree_interiorModulus x (hn x))
    (fun n => (P.continuousOn_interiorModulus.2 n).continuous_domRestrict)).matrix_reindex _ _

/-- Negation of the parameter conjugates the presentation by its grading. -/
theorem interiorPresentation_neg (x : Fin (d + 1) → ℂ) (hx : ‖x‖ ≤ 1) :
    P.interiorPresentation (-x) =
      gradeTwist sectorGrade sectorGrade (P.interiorPresentation x) := by
  have hq : P.interiorModulus (-x) = P.interiorModulus x := by
    rw [interiorModulus, P.det_parityMatrix_neg x hx]; rfl
  apply Matrix.ext
  intro i j
  rw [gradeTwist_apply]
  cases i with | _ i =>
    cases j with | _ j =>
      simp [interiorPresentation, modMonicMatrix, reindex_apply, P.parityMatrix_neg x hx,
        hq, sectorGrade, neg_modByMonic]

/-- Renumbering the coordinates preserves the dimension of the left nullspace. -/
private theorem finrank_leftNull_reindex {ι κ : Type*} [Fintype ι] [Fintype κ]
    (e : ι ≃ κ) (M : Matrix ι ι ℂ) :
    finrank ℂ (reindex e e M).leftNull = finrank ℂ M.leftNull := by
  have h (A : Matrix ι ι ℂ) := Aᴴ.mulVecLin.finrank_range_add_finrank_ker
  have h' := (reindex e e M)ᴴ.mulVecLin.finrank_range_add_finrank_ker
  specialize h M
  change Mᴴ.rank + finrank ℂ M.leftNull = _ at h
  change (reindex e e M)ᴴ.rank + finrank ℂ (reindex e e M).leftNull = _ at h'
  simp only [rank_conjTranspose, rank_reindex, Module.finrank_pi, ← Fintype.card_congr e] at h h'
  omega

/-- The determinant polynomial is nonzero since its value at one is nonzero. -/
private theorem det_parityMatrix_ne_zero (x : Fin (d + 1) → ℂ) (hx : ‖x‖ ≤ 1) :
    (parityMatrix s t (P.entry x)).det ≠ 0 := by
  intro h
  have he := eval_det_parityMatrix_ne_zero (s := s) (t := t) (P.entry x)
    (P.det_ne_zero x hx) 1 (by simp)
  simp [h] at he

/-- The left nullspace has constant dimension equal to the interior determinant multiplicity. -/
theorem finrank_interiorPresentation_leftNull (x : Fin (d + 1) → ℂ) (hx : ‖x‖ ≤ 1) :
    finrank ℂ (P.interiorPresentation x).leftNull = P.interiorLength := by
  rw [interiorPresentation, finrank_leftNull_reindex, finrank_leftNull,
    finrank_quotient_modMonicMatrix _ (monic_unitDiskFactor _) (P.natDegree_interiorModulus x hx),
    finrank_quotient_polyRelations _ (P.det_parityMatrix_ne_zero x hx) dvd_rfl]
  simpa [interiorModulus] using P.natDegree_interiorModulus x hx

/-- Restricting a block-diagonal matrix modulo a scalar acts block by block. -/
private theorem modMonicMatrix_fromBlocks {ι : Type*} [Fintype ι] (A B : Matrix ι ι ℂ[X])
    (q : ℂ[X]) (D : ℕ) :
    let e := Equiv.sumProdDistrib ι ι (Fin D)
    reindex e e ((fromBlocks A 0 0 B).modMonicMatrix q D) =
      fromBlocks (A.modMonicMatrix q D) 0 0 (B.modMonicMatrix q D) := by
  apply Matrix.ext
  intro i j
  cases i <;> cases j <;> simp [modMonicMatrix, reindex_apply, Equiv.sumProdDistrib, fromBlocks]

/-- At the center the positive block has the interior dimension of the invariant determinant. -/
theorem exists_center_blocks :
    ∃ A B, P.interiorPresentation 0 = fromBlocks A 0 0 B ∧
      finrank ℂ A.leftNull = P.invariantZeros := by
  let N := parityMatrix s t (P.entry 0)
  let A := P.invariantMatrix
  let B := N.submatrix Sum.inr Sum.inr
  have hN : N = fromBlocks A 0 0 B := P.parityMatrix_center
  refine ⟨_, _, ?_, ?_⟩
  · rw [interiorPresentation, show parityMatrix s t (P.entry 0) = _ from hN,
      modMonicMatrix_fromBlocks]
  · have hd : A.det ∣ N.det := by rw [hN, det_fromBlocks_zero₂₁]; exact dvd_mul_right _ _
    rw [finrank_leftNull, finrank_quotient_modMonicMatrix _ (monic_unitDiskFactor _)
      (P.natDegree_interiorModulus 0 (by simp)),
      finrank_quotient_polyRelations _ (P.det_parityMatrix_ne_zero 0 (by simp)) hd]
    rfl

/-- On the boundary the image is that of a scalar monomial on both character blocks. -/
theorem exists_boundary_block :
    ∃ B, (∀ x, ‖x‖ = 1 → (P.interiorPresentation x).leftNull =
        (fromBlocks B 0 0 B).leftNull) ∧ finrank ℂ B.leftNull = k * P.shift := by
  let L := P.interiorLength
  let q := (X : ℂ[X]) ^ L
  let A := (X ^ P.shift : ℂ[X]) • (1 : Matrix (Fin k) (Fin k) ℂ[X])
  have hq : q.Monic := monic_X_pow _
  have hd : q.natDegree = L := natDegree_X_pow
  let B := A.modMonicMatrix q L
  refine ⟨B, ?_, ?_⟩
  · intro x hx
    obtain ⟨Z, hZ, he⟩ := P.parityMatrix_boundary x hx
    let e := Equiv.sumProdDistrib (Fin k) (Fin k) (Fin L)
    let φ : Matrix (Fin k ⊕ Fin k) (Fin k ⊕ Fin k) ℂ[X] →*
        Matrix ((Fin k ⊕ Fin k) × Fin L) ((Fin k ⊕ Fin k) × Fin L) ℂ :=
      { toFun := fun M => M.modMonicMatrix q L
        map_one' := modMonicMatrix_one hq hd
        map_mul' := fun M N => modMonicMatrix_mul M N hq hd }
    let ψ := (reindexRingEquiv ℂ e).toMonoidHom.comp φ
    have hu : IsUnit (ψ (C.mapMatrix Z)) :=
      (((isUnit_iff_isUnit_det Z).mpr (isUnit_iff_ne_zero.mpr hZ)).map C.mapMatrix).map ψ
    have hsplit : (X ^ P.shift : ℂ[X]) • (1 : Matrix (Fin k ⊕ Fin k) _ ℂ[X]) =
        fromBlocks A 0 0 A := by
      ext (i | i) (j | j) <;> simp [A, Matrix.one_apply, fromBlocks]
    have hψ : P.interiorPresentation x = fromBlocks B 0 0 B * ψ (C.mapMatrix Z) := by
      change reindex e e (_ _) = _
      rw [show P.interiorModulus x = q from P.interiorModulus_boundary x hx, he]
      change ψ (_ • C.mapMatrix Z) = _
      rw [← Matrix.one_mul (C.mapMatrix Z), ← Matrix.smul_mul, map_mul, hsplit]
      exact congrArg (· * ψ (C.mapMatrix Z)) (modMonicMatrix_fromBlocks A A q L)
    rw [hψ]
    ext v
    change (_ * _)ᴴ *ᵥ v = 0 ↔ _
    rw [conjTranspose_mul, ← mulVec_mulVec]
    exact (Matrix.mulVec_injective_iff_isUnit.mpr (Matrix.isUnit_conjTranspose.mpr hu)).eq_iff'
      (Matrix.mulVec_zero _)
  · have hA : A.det = X ^ (k * P.shift) := by
      simp [A, det_smul, ← pow_mul, Nat.mul_comm]
    have hdiv : A.det ∣ q := by
      rw [hA]
      exact pow_dvd_pow _ (by dsimp [L, interiorLength]; omega)
    have hfac (n : ℕ) : ((X : ℂ[X]) ^ n).unitDiskFactor = X ^ n := by
      simpa using unitDiskFactor_monomial n (one_ne_zero : (1 : ℂ) ≠ 0)
    rw [finrank_leftNull, finrank_quotient_modMonicMatrix A hq hd,
      show q = q.unitDiskFactor from (hfac L).symm,
      finrank_quotient_polyRelations _ (pow_ne_zero _ X_ne_zero) hdiv,
      hA, ← natDegree_unitDiskFactor, hfac, natDegree_X_pow]

end EquivariantKTheory.PolynomialLoop
