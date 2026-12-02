/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.Geometry
public import AlmostIdempotent.SideResult.SpinConstruction.Compression
public import AlmostIdempotent.Jordan.Models.SpinFactor

/-!
# Pauli compression and the spin channel

## Implementation notes
The scalar component of the decoder is fixed to the normalized trace.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

open scoped ComplexOrder

/-- Normalized real trace on hermitians, `s-spin` ⟨1⟩1. -/
noncomputable def tr {n : ℕ} (x : Herm n) := (LinearMap.trace ℂ (Hilb n)
    (x.val.toLinearMap)).re / n

/-- Dimension of the hyperplane in the k-qubit space. -/
abbrev spinDim (k : ℕ) := 2 ^ k - 1

/-- The compressed representation has dimension at least fifteen for four or more qubits. -/
theorem spinDim_lower_bound {k : ℕ} (hk : 4 ≤ k) : 15 ≤ spinDim k := by
  have hh : 2 ^ 4 ≤ 2 ^ k := Nat.pow_le_pow_right (by decide) hk
  unfold spinDim
  omega

/-- Compressed Pauli columns with the exact real Gram matrix, `s-spin` ⟨1⟩1. -/
theorem compressedPauli (k : ℕ) (hk : 4 ≤ k) :
    ∃ B : EuclideanSpace ℝ (Fin (2 * k)) →ₗ[ℝ] Herm (spinDim k),
      (∀ v, ‖B v‖ ≤ ‖v‖) ∧ (∀ v, tr (B v) = 0) ∧
      ∀ v w, tr (jordanMul (B v) (B w)) =
        (1 - 1 / (spinDim k : ℝ)) * inner ℝ v w := by
  have hh : spinDim k + 1 = 2 ^ k := by
    have h : 0 < 2 ^ k := by positivity
    unfold spinDim
    omega
  have hn : 0 < spinDim k := lt_of_lt_of_le (by decide : 0 < 15) (spinDim_lower_bound hk)
  let p := (pauliMatrices k).relabel (Equiv.refl _) (finCongr hh.symm)
  exact p.compressedFamily hn

/-- Positive unital spin legs, exact composition and trace coordinate, `s-spin` ⟨1⟩2. -/
structure SpinLegs (k : ℕ) where
  /-- Compressed spin pencil. -/
  D : SpinFactor (2 * k) →ₗ[ℝ] Herm (spinDim k)
  /-- Normalized trace-coordinate map. -/
  U : Herm (spinDim k) →ₗ[ℝ] SpinFactor (2 * k)
  /-- The pencil sends scalar one to the identity. -/
  D_unit : D 1 = 1
  /-- All vector coordinates vanish at the identity. -/
  U_unit : U 1 = 1
  /-- Spin-cone positivity of the pencil. -/
  D_pos : ∀ x, ‖x.vec‖ ≤ x.scalar → 0 ≤ D x
  /-- Positive operators have coordinates in the spin cone. -/
  U_pos : ∀ x, 0 ≤ x → ‖(U x).vec‖ ≤ (U x).scalar
  /-- The scalar component equals normalized ambient trace. -/
  trace_eq : ∀ x, (U x).scalar = tr x
  /-- The round trip fixes scalars and scales vectors by the Gram coefficient. -/
  gram : ∀ x, U (D x) = ⟨x.scalar, (1 - 1 / (spinDim k : ℝ)) • x.vec⟩

/-- The normalized real trace, extended to all complex operators by real linearity. -/
private noncomputable def realTrace (n : ℕ) : Mat n →ₗ[ℝ] ℝ where
  toFun x := (LinearMap.trace ℂ _ x.toLinearMap).re / n
  map_add' x y := by simp [add_div]
  map_smul' c x := by simp [LinearMap.map_smul_of_tower, mul_div_assoc]

/-- Cyclicity survives taking the normalized real part of the trace. -/
private theorem realTrace_cycle {n : ℕ} (x y : Mat n) :
    realTrace n (x * y) = realTrace n (y * x) := by
  simp only [realTrace, LinearMap.coe_mk, AddHom.coe_mk, ContinuousLinearMap.toLinearMap_mul,
    LinearMap.trace_mul_comm ℂ x.toLinearMap y.toLinearMap]

/-- Cyclicity makes the real trace pairing agree with the Jordan Gram form. -/
private theorem realTrace_jordan {n : ℕ} (x y : Herm n) :
    tr (jordanMul x y) = realTrace n ((x : Mat n) * y) := by
  change realTrace n ((jordanMul x y : Herm n) : Mat n) = _
  rw [coe_jordanMul, map_smul, map_add, realTrace_cycle y.val x.val]
  change (2⁻¹ : ℝ) * (_ + _) = _
  ring

/-- The real trace of a product of positive operators is nonnegative. -/
private theorem realTrace_mul_nonneg {n : ℕ} {x y : Mat n} (hx : 0 ≤ x) (hy : 0 ≤ y) :
    0 ≤ realTrace n (x * y) := by
  rw [← CFC.sqrt_mul_sqrt_self x hx, mul_assoc, realTrace_cycle]
  have h := ContinuousLinearMap.nonneg_iff_isPositive.mp
    (conjugate_nonneg_of_nonneg hy (CFC.sqrt_nonneg x))
  exact div_nonneg ((Complex.nonneg_iff.mp h.toLinearMap.trace_nonneg).1) (Nat.cast_nonneg _)

/-- The normalized real trace of the identity is one in nonzero dimension. -/
private theorem realTrace_unit {n : ℕ} (hn : 0 < n) : realTrace n 1 = 1 := by
  change (LinearMap.trace ℂ _ 1).re / n = 1
  simp [LinearMap.trace_one, Nat.ne_of_gt hn]

/-- Trace-pair the Pauli columns to obtain the decoder, ⟨1⟩2. -/
theorem spinLegs (k : ℕ) (hk : 4 ≤ k) : Nonempty (SpinLegs k) := by
  obtain ⟨B, hB, hzero, hgram⟩ := compressedPauli k hk
  let n := spinDim k
  have hn : 0 < n := lt_of_lt_of_le (by decide : 0 < 15) (spinDim_lower_bound hk)
  let V := EuclideanSpace ℝ (Fin (2 * k))
  let D : SpinFactor (2 * k) →ₗ[ℝ] Herm n := {
    toFun x := x.scalar • 1 + B x.vec
    map_add' x y := by
      simp only [SpinFactor.add_scalar, SpinFactor.add_vec, add_smul, map_add]
      abel
    map_smul' c x := by simp [smul_add, smul_smul] }
  have hD (x : SpinFactor (2 * k)) (hx : ‖x.vec‖ ≤ x.scalar) : 0 ≤ D x := by
    have h₁ := (B x.vec).2.neg_algebraMap_norm_le_self
    have h₂ : algebraMap ℝ (Mat n) ‖(B x.vec).val‖ ≤ algebraMap ℝ (Mat n) x.scalar :=
      (algebraMap_mono (Mat n)) ((hB _).trans hx)
    exact neg_le_iff_add_nonneg'.mp ((neg_le_neg h₂).trans h₁)
  let F (x : Herm n) : V →ₗ[ℝ] ℝ := {
    toFun v := realTrace n ((x : Mat n) * B v)
    map_add' v w := by simp [mul_add]
    map_smul' c v := by simp }
  let u (x : Herm n) := (InnerProductSpace.toDual ℝ V).symm (F x).toContinuousLinearMap
  have he (x : Herm n) (v : V) : inner ℝ (u x) v = realTrace n ((x : Mat n) * B v) :=
    InnerProductSpace.toDual_symm_apply
  let U : Herm n →ₗ[ℝ] SpinFactor (2 * k) := {
    toFun x := ⟨realTrace n x, u x⟩
    map_add' x y := by
      apply SpinFactor.ext
      · exact map_add (realTrace n) _ _
      · apply ext_inner_right ℝ
        intro v
        change inner ℝ (u (x + y)) v = inner ℝ (u x + u y) v
        simp [inner_add_left, he, add_mul]
    map_smul' c x := by
      apply SpinFactor.ext
      · exact map_smul (realTrace n) _ _
      · apply ext_inner_right ℝ
        intro v
        change inner ℝ (u (c • x)) v = inner ℝ (c • u x) v
        simp [real_inner_smul_left, he] }
  have hgram' (x : SpinFactor (2 * k)) :
      U (D x) = ⟨x.scalar, (1 - 1 / (spinDim k : ℝ)) • x.vec⟩ := by
    have hz (v : V) : realTrace n (B v) = 0 := hzero v
    apply SpinFactor.ext
    · change realTrace n (x.scalar • 1 + (B x.vec).val) = _
      simp [realTrace_unit hn, hz]
    · apply ext_inner_right ℝ
      intro v
      change inner ℝ (u (D x)) v = inner ℝ (_ • _) v
      rw [he, real_inner_smul_left]
      change realTrace n ((x.scalar • 1 + (B x.vec).val) * (B v).val) = _
      simp only [add_mul, smul_mul_assoc, one_mul, map_add, map_smul, hz, smul_zero, zero_add]
      exact (realTrace_jordan _ _).symm.trans (hgram _ _)
  have hu : D 1 = 1 := by simp [D]
  refine ⟨⟨D, U, hu, ?_, hD, ?_, fun _ ↦ rfl, hgram'⟩⟩
  · have h := hgram' 1
    change U 1 = ⟨1, 0⟩
    simpa [hu] using h
  · intro x hx
    let v := u x
    have hpos : 0 ≤ ‖v‖ • (1 : Mat n) - (B v).val := by
      have hh := (B v).2.le_algebraMap_norm_self
      apply sub_nonneg.mpr
      exact hh.trans ((algebraMap_mono (Mat n)) (hB v))
    have h := realTrace_mul_nonneg (show 0 ≤ x.val from hx) hpos
    rw [mul_sub, mul_smul_comm, mul_one, map_sub, map_smul, ← he,
      real_inner_self_eq_norm_sq] at h
    change ‖v‖ ≤ realTrace n x.val
    by_cases hz : ‖v‖ = 0
    · rw [hz]
      simpa using realTrace_mul_nonneg (show 0 ≤ x.val from hx) (zero_le_one : (0 : Mat n) ≤ 1)
    · change 0 ≤ ‖v‖ * realTrace n x.val - ‖v‖ ^ 2 at h
      exact (mul_le_mul_iff_right₀ (lt_of_le_of_ne (norm_nonneg v) (Ne.symm hz))).mp (by linarith)

/-- The order bounds of a spin element give the operator norm bound on the pencil. -/
theorem SpinLegs.norm_D_le {k : ℕ} (p : SpinLegs k) (x : SpinFactor (2 * k)) :
    ‖p.D x‖ ≤ ‖x‖ := by
  have hp := p.D_pos (‖x‖ • 1 + x) (by
    simp [SpinFactor.norm_def, SpinFactor.smul_scalar]
    linarith [neg_abs_le x.scalar])
  have hm := p.D_pos (‖x‖ • 1 - x) (by
    change ‖‖x‖ • (0 : EuclideanSpace ℝ _) - x.vec‖ ≤ ‖x‖ * 1 - x.scalar
    simp only [smul_zero, zero_sub, norm_neg, mul_one, SpinFactor.norm_def]
    linarith [le_abs_self x.scalar])
  rw [map_add, map_smul, p.D_unit] at hp
  rw [map_sub, map_smul, p.D_unit] at hm
  have hlo : -(‖x‖ • (1 : Mat (spinDim k))) ≤ (p.D x).val := neg_le_iff_add_nonneg'.mpr hp
  have hhi : (p.D x).val ≤ ‖x‖ • (1 : Mat (spinDim k)) := sub_nonneg.mp hm
  have h := IsSelfAdjoint.norm_le_max_of_le_of_le hlo hhi (p.D x).2
  simp only [norm_neg, max_self, norm_smul] at h
  have h₁ : ‖(1 : Mat (spinDim k))‖ ≤ 1 := ContinuousLinearMap.norm_id_le
  calc
    ‖p.D x‖ ≤ ‖(‖x‖ : ℝ)‖ * ‖(1 : Mat (spinDim k))‖ := h
    _ ≤ ‖(‖x‖ : ℝ)‖ * 1 := mul_le_mul_of_nonneg_left h₁ (norm_nonneg _)
    _ = ‖x‖ := (mul_one _).trans (Real.norm_of_nonneg (norm_nonneg x))

/-- The two centered operator bounds become the two spin-cone bounds for the decoder. -/
theorem SpinLegs.norm_U_le {k : ℕ} (p : SpinLegs k) (x : Herm (spinDim k)) :
    ‖p.U x‖ ≤ ‖x‖ := by
  have hlo := x.2.neg_algebraMap_norm_le_self
  have hhi := x.2.le_algebraMap_norm_self
  rw [Algebra.algebraMap_eq_smul_one] at hlo hhi
  have hp := p.U_pos (‖x‖ • 1 + x) (neg_le_iff_add_nonneg'.mp hlo)
  have hm := p.U_pos (‖x‖ • 1 - x) (sub_nonneg.mpr hhi)
  rw [map_add, map_smul, p.U_unit] at hp
  rw [map_sub, map_smul, p.U_unit] at hm
  change ‖‖x‖ • (0 : EuclideanSpace ℝ _) - (p.U x).vec‖ ≤ ‖x‖ * 1 - (p.U x).scalar at hm
  simp only [smul_zero, zero_sub, norm_neg, mul_one] at hm
  simp only [SpinFactor.add_vec, SpinFactor.smul_vec, SpinFactor.one_vec, smul_zero, zero_add,
    SpinFactor.add_scalar, SpinFactor.smul_scalar, SpinFactor.one_scalar, mul_one] at hp
  rw [SpinFactor.norm_def, ← le_sub_iff_add_le, abs_le]
  constructor <;> linarith

/-- On the spin space the round-trip error only sees the vector component. -/
theorem SpinLegs.roundTrip_error {k : ℕ} (p : SpinLegs k) (x : SpinFactor (2 * k)) :
    ‖p.U (p.D x) - x‖ ≤ (1 / (spinDim k : ℝ)) * ‖x‖ := by
  rw [p.gram]
  change |x.scalar - x.scalar| + ‖(1 - 1 / (spinDim k : ℝ)) • x.vec - x.vec‖ ≤ _
  rw [sub_smul, one_smul, sub_sub_cancel_left, norm_neg, norm_smul,
    Real.norm_of_nonneg (by positivity)]
  simp only [sub_self, abs_zero, zero_add]
  exact mul_le_mul_of_nonneg_left (le_add_of_nonneg_left (abs_nonneg _)) (by positivity)

/-- A bound on Hermitian inputs gives twice that bound on a complex input. -/
private theorem complex_norm_bound {n : ℕ} (L : Mat n →ₗ[ℂ] Mat n) {c : ℝ} (hc : 0 ≤ c)
    (hL : ∀ a : Herm n, ‖L a‖ ≤ c * ‖a‖) (x : Mat n) : ‖L x‖ ≤ (c + c) * ‖x‖ := by
  calc
    ‖L x‖ = ‖L (realPart x) + Complex.I • L (imaginaryPart x)‖ := by
      rw [← map_smul, ← map_add, realPart_add_I_smul_imaginaryPart]
    _ ≤ ‖L (realPart x)‖ + ‖L (imaginaryPart x)‖ := by
      simpa only [norm_smul, Complex.norm_I, one_mul] using
        norm_add_le (L (realPart x)) (Complex.I • L (imaginaryPart x))
    _ ≤ c * ‖x‖ + c * ‖x‖ := add_le_add
      ((hL (realPart x)).trans (mul_le_mul_of_nonneg_left (realPart.norm_le x) hc))
      ((hL (imaginaryPart x)).trans (mul_le_mul_of_nonneg_left (imaginaryPart.norm_le x) hc))
    _ = _ := (add_mul _ _ _).symm

/-- Complexify DU and estimate its defect using UD, `s-spin` ⟨1⟩3. -/
theorem spinChannel {k : ℕ} (hk : 4 ≤ k) (p : SpinLegs k) :
    ∃ Φ : Mat (spinDim k) →ₗ[ℂ] Mat (spinDim k), IsPositiveMap Φ ∧ Φ 1 = 1 ∧
      (∀ X : Herm (spinDim k), Φ X = p.D (p.U X)) ∧
      ∀ X, ‖Φ (Φ X) - Φ X‖ ≤ 2 / (spinDim k : ℝ) * ‖X‖ := by
  have hn : (15 : ℝ) ≤ spinDim k := by exact_mod_cast spinDim_lower_bound hk
  let L := p.D.comp p.U
  let Φ : Mat (spinDim k) →ₗ[ℂ] Mat (spinDim k) := {
    toFun := fun x ↦ (L (realPart x)).val + Complex.I • (L (imaginaryPart x)).val
    map_add' := fun x y ↦ by
      simp only [map_add, AddSubgroup.coe_add, smul_add]
      abel
    map_smul' := fun c x ↦ by
      apply ComplexStarModule.ext <;>
        simp [realPart_smul, imaginaryPart_smul] <;> abel }
  have hΦ (x : Herm (spinDim k)) : Φ x = (p.D (p.U x)).val := by simp [Φ, L]
  refine ⟨Φ, ?_, ?_, hΦ, ?_⟩
  · intro x hx
    let a : Herm (spinDim k) := ⟨x, IsSelfAdjoint.of_nonneg hx⟩
    exact (hΦ a).symm ▸ p.D_pos _ (p.U_pos a hx)
  · simpa [p.U_unit, p.D_unit] using hΦ 1
  · let Δ := Φ.comp Φ - Φ
    have hΔ (x : Herm (spinDim k)) : ‖Δ x‖ ≤ 1 / (spinDim k : ℝ) * ‖x‖ := by
      change ‖Φ (Φ x) - Φ x‖ ≤ _
      rw [hΦ, hΦ]
      change ‖p.D (p.U (p.D (p.U x))) - p.D (p.U x)‖ ≤ _
      rw [← map_sub]
      exact (p.norm_D_le _).trans ((p.roundTrip_error _).trans
        (mul_le_mul_of_nonneg_left (p.norm_U_le x) (by positivity)))
    intro x
    exact (complex_norm_bound Δ (div_nonneg zero_le_one (by linarith only [hn])) hΔ x).trans_eq
      (by rw [← add_div]; norm_num)

end AlmostIdempotent.SideResult
