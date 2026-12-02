/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.Coordinates
public import AlmostIdempotent.Factorization.TracePairing
public import AlmostIdempotent.Factorization.QuadraticTransfer
public import AlmostIdempotent.Factorization.TraceRepair.MatrixDual
public import AlmostIdempotent.Factorization.TraceRepair.Readout
public import AlmostIdempotent.Factorization.TraceRepair.Shift
public import AlmostIdempotent.Factorization.TraceRepair.SpinDual

/-!
# Trace-shift positivity and the trace-pairing decoder

## Implementation notes
Estimates are for one coordinate and hold on all inputs to the signed maps.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

open scoped Quaternion

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
variable {s : ModelSpec} {Φ : Op E →ₗ[ℂ] Op E} {η δ : ℝ}
variable {v : JBModel s ≃ₗ[ℝ] rangeAlgebra Φ}

/-- Trace decoder bound for rank at most two, ⟨1⟩5. -/
def traceDecodeConst : ℝ := 2000

/-- Rank-zero matrix coordinates have the zero decoder. -/
private theorem zeroDecoder {B : Type*} [NormedAddCommGroup B] [NormedSpace ℝ B] [Mul B]
    [Subsingleton B] (h : Small v η δ) (p : Signed v) (get : JBModel s → B) :
    LocalDecoder h.data p get (traceDecodeConst * budget η δ) := by
  refine ⟨0, fun _ _ ↦ ⟨0, Subsingleton.elim _ _⟩, fun X ↦ ?_⟩
  change ‖(0 : B) - get (p.T X)‖ ≤ _
  rw [Subsingleton.elim (get (p.T X)) 0, sub_zero, norm_zero]
  exact mul_nonneg (mul_nonneg (by norm_num [traceDecodeConst])
    (h.delta_nonneg.trans h.delta_le_budget)) (norm_nonneg X)

/-- Empty matrix coordinates contain only the zero matrix. -/
private theorem subsingletonMatrixOfRankZero {K : Type*} [Star K] {n : ℕ} (h : n = 0) :
    Subsingleton (HermMat K n) := by
  subst n
  exact ⟨fun a b ↦ HermMat.ext (Subsingleton.elim a.val b.val)⟩

/-- Trace-shift positivity and the trace-pairing decoder, t3-repair-sums ⟨1⟩3,5, spin block. -/
theorem spinTraceEncoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.spin.length) :
    LocalEncoder p (spinInsert i) (1 * budget η δ) := by
  let L : SpinFactor (s.spin.get i) →ₗ[ℝ] JBModel s :=
    (LinearMap.single ℝ (fun j ↦ SpinFactor (s.spin.get j)) i).prod 0
  let τ : SpinFactor (s.spin.get i) →ₗ[ℝ] ℝ :=
    { toFun := SpinFactor.scalar, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  exact shiftedEncoder h p L τ
    (fun x ↦ le_add_of_nonneg_right (norm_nonneg x.vec)) (spinCenteredSquare i)

/-- Trace-shift positivity and the trace-pairing decoder, t3-repair-sums ⟨1⟩3,5, spin block. -/
theorem spinTraceDecoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.spin.length) :
    LocalDecoder h.data p (spinGet i) (traceDecodeConst * budget η δ) := by
  obtain ⟨dual⟩ := spinBlockDual i
  exact dual.localDecoder h p (spinTraceEncoder h p i)

/-- Trace-shift positivity and the trace-pairing decoder, t3-repair-sums ⟨1⟩3,5, complex block. -/
theorem complexTraceEncoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.complex.length) (hr : s.complex.get i ≤ 2) :
    LocalEncoder p (complexInsert i) (1 * budget η δ) := by
  let L : HermMat ℂ (s.complex.get i) →ₗ[ℝ] JBModel s :=
    LinearMap.prod 0 (LinearMap.prod 0
      ((LinearMap.single ℝ (fun j ↦ HermMat ℂ (s.complex.get j)) i).prod 0))
  let re : ℂ →ₗ[ℝ] ℝ := Complex.reLm
  have hp : ∀ a : ℂ, 0 ≤ re (a * star a) := fun a ↦ by
    change 0 ≤ (a * star a).re
    rw [Complex.star_def, Complex.mul_conj]
    exact Complex.normSq_nonneg a
  refine shiftedEncoder h p L (SmallMatrix.halfTrace re)
    (SmallMatrix.contractive re (rfl) hp hr) (fun x ↦ ?_)
  let t := SmallMatrix.halfTrace re (x * x)
  have hc := SmallMatrix.center re (fun ha ↦ Complex.conj_eq_iff_re.mp ha)
    (fun a ↦ mul_comm _ _) hp hr x
  have ht : 0 ≤ t := (norm_nonneg _).trans hc
  change ‖complexInsert i (x * x) - t • 1‖ ≤ t
  simp only [complexInsert, Prod.norm_def, max_le_iff, Prod.fst_sub, Prod.snd_sub, Prod.smul_fst,
    Prod.smul_snd, Prod.fst_one, Prod.snd_one]
  refine ⟨?_, ?_, centeredMatrixCoordinate (r := s.complex.get) i (x * x) hc, ?_, ?_⟩ <;>
    exact (pi_norm_le_iff_of_nonneg ht).mpr fun _ ↦ norm_neg_smul_unit ht

/-- Trace-shift positivity and the trace-pairing decoder, t3-repair-sums ⟨1⟩3,5, complex block. -/
theorem complexTraceDecoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.complex.length) (hr : s.complex.get i ≤ 2) :
    LocalDecoder h.data p (complexGet i) (traceDecodeConst * budget η δ) := by
  by_cases hz : s.complex.get i = 0
  · let : Subsingleton (HermMat ℂ (s.complex.get i)) := subsingletonMatrixOfRankZero hz
    exact zeroDecoder h p _
  let G : JBModel s →ₗ[ℝ] HermMat ℂ (s.complex.get i) :=
    { toFun := complexGet i, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  obtain ⟨dual⟩ := SmallMatrix.blockDual (complexInsert i) G
    (by intro b; exact Function.update_self ..)
    (fun b ↦ by
      suffices h : ‖Function.update (0 : (j : Fin s.complex.length) →
          HermMat ℂ (s.complex.get j)) i b‖ ≤ ‖b‖ by
        simpa [complexInsert, Prod.norm_def, norm_nonneg] using h
      exact (Pi.norm_single (i := i) (G := fun j ↦ HermMat ℂ (s.complex.get j)) b).le)
    rfl (fun _ _ ↦ rfl) Complex.reLm rfl (fun a b ↦ by rw [mul_comm])
    (fun ha ↦ Complex.conj_eq_iff_re.mp ha) (fun a ↦ mul_comm _ _)
    (fun a ↦ by
      change 0 ≤ (a * star a).re
      rw [Complex.star_def, Complex.mul_conj]
      exact Complex.normSq_nonneg a)
    (fun x ↦ by
      obtain ⟨Q, l, _, hQ, he, _⟩ := N2.classicalSpectral.2.1 _ x
      exact ⟨Q, l, hQ, by simpa only [Algebra.algebraMap_eq_smul_one] using he⟩)
    (Nat.pos_of_ne_zero hz) hr
  exact dual.localDecoder h p (complexTraceEncoder h p i hr)

/-- Trace-shift positivity and the trace-pairing decoder, t3-repair-sums ⟨1⟩3,5, quaternion
block. -/
theorem quaternionTraceEncoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.quaternion.length) (hr : s.quaternion.get i ≤ 2) :
    LocalEncoder p (quaternionInsert i) (1 * budget η δ) := by
  let L : HermMat ℍ[ℝ] (s.quaternion.get i) →ₗ[ℝ] JBModel s :=
    LinearMap.prod 0 (LinearMap.prod 0 (LinearMap.prod 0
      ((LinearMap.single ℝ (fun j ↦ HermMat ℍ[ℝ] (s.quaternion.get j)) i).prod 0)))
  let re : ℍ[ℝ] →ₗ[ℝ] ℝ := (QuaternionAlgebra.reₗ _ _ _)
  have hp : ∀ a : ℍ[ℝ], 0 ≤ re (a * star a) := fun a ↦ by
    rw [Quaternion.self_mul_star]
    exact Quaternion.normSq_nonneg
  refine shiftedEncoder h p L (SmallMatrix.halfTrace re)
    (SmallMatrix.contractive re (rfl) hp hr) (fun x ↦ ?_)
  let t := SmallMatrix.halfTrace re (x * x)
  have hc := SmallMatrix.center re (fun ha ↦ (Quaternion.star_eq_self.mp ha).symm)
    (fun a ↦ (Quaternion.star_mul_self a).trans (Quaternion.self_mul_star a).symm) hp hr x
  have ht : 0 ≤ t := (norm_nonneg _).trans hc
  change ‖quaternionInsert i (x * x) - t • 1‖ ≤ t
  simp only [quaternionInsert, Prod.norm_def, max_le_iff, Prod.fst_sub, Prod.snd_sub, Prod.smul_fst,
    Prod.smul_snd, Prod.fst_one, Prod.snd_one]
  refine ⟨?_, ?_, ?_, centeredMatrixCoordinate (r := s.quaternion.get) i (x * x) hc, ?_⟩ <;>
    exact (pi_norm_le_iff_of_nonneg ht).mpr fun _ ↦ norm_neg_smul_unit ht

/-- Trace-shift positivity and the trace-pairing decoder, t3-repair-sums ⟨1⟩3,5, quaternion
block. -/
theorem quaternionTraceDecoder (h : Small v η δ) (p : Signed v)
    (i : Fin s.quaternion.length) (hr : s.quaternion.get i ≤ 2) :
    LocalDecoder h.data p (quaternionGet i) (traceDecodeConst * budget η δ) := by
  by_cases hz : s.quaternion.get i = 0
  · let : Subsingleton (HermMat ℍ[ℝ] (s.quaternion.get i)) := subsingletonMatrixOfRankZero hz
    exact zeroDecoder h p _
  let G : JBModel s →ₗ[ℝ] HermMat ℍ[ℝ] (s.quaternion.get i) :=
    { toFun := quaternionGet i, map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  obtain ⟨dual⟩ := SmallMatrix.blockDual (quaternionInsert i) G
    (by intro b; exact Function.update_self ..)
    (fun b ↦ by
      suffices h : ‖Function.update (0 : (j : Fin s.quaternion.length) →
          HermMat ℍ[ℝ] (s.quaternion.get j)) i b‖ ≤ ‖b‖ by
        simpa [quaternionInsert, Prod.norm_def, norm_nonneg] using h
      exact (Pi.norm_single (i := i) (G := fun j ↦ HermMat ℍ[ℝ] (s.quaternion.get j)) b).le)
    rfl (fun _ _ ↦ rfl) (QuaternionAlgebra.reₗ _ _ _) rfl
    (fun a b ↦ by change (a * b).re = (b * a).re; simp only [Quaternion.re_mul]; ring)
    (fun ha ↦ (Quaternion.star_eq_self.mp ha).symm)
    (fun a ↦ (Quaternion.star_mul_self a).trans (Quaternion.self_mul_star a).symm)
    (fun a ↦ by rw [Quaternion.self_mul_star]; exact Quaternion.normSq_nonneg)
    (fun x ↦ by
      obtain ⟨Q, l, _, hQ, he, _⟩ := N2.classicalSpectral.2.2 _ x
      exact ⟨Q, l, hQ, by simpa only [Algebra.algebraMap_eq_smul_one] using he⟩)
    (Nat.pos_of_ne_zero hz) hr
  exact dual.localDecoder h p (quaternionTraceEncoder h p i hr)

end AlmostIdempotent.Factorization
