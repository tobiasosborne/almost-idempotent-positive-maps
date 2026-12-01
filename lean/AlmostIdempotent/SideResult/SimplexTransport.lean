/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.SimplexConstruction
public import AlmostIdempotent.SideResult.SimplexTransport.DiagonalPair

/-!
# Near-inverse diagonal legs and their product error

## Implementation notes
The corner product is inherited from operators. The target of the decoder is the real diagonal
algebra.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

open scoped ComplexOrder

/-- A positive hermitian operator lies in the ball of radius its norm centered at that
multiple of the identity. -/
private theorem centered_norm {d : ℕ} (x : Herm d) (hx : 0 ≤ x) :
    ‖‖x‖ • (1 : Herm d) - x‖ ≤ ‖x‖ := by
  let c := algebraMap ℝ (Mat d) ‖x‖
  change ‖c - x.val‖ ≤ ‖x‖
  exact (CStarAlgebra.norm_le_iff_le_algebraMap _ (norm_nonneg _)
    (sub_nonneg.mpr x.2.le_algebraMap_norm_self)).mpr (sub_le_self c hx)

/-- Membership in a ball centered at a scalar identity implies positivity. -/
private theorem nonneg_of_centered {d : ℕ} (x : Herm d) {t : ℝ}
    (h : ‖t • (1 : Herm d) - x‖ ≤ t) : 0 ≤ x := by
  let y := t • (1 : Herm d) - x
  change (0 : Mat d) ≤ x.val
  apply (sub_le_self_iff (algebraMap ℝ (Mat d) t)).mp
  exact y.2.le_algebraMap_norm_self.trans
    (algebraMap_mono (Mat d) (show ‖y.val‖ ≤ t from h))

/-- A unit-preserving isometry of concrete hermitian subspaces preserves positivity. -/
private theorem unit_isometry_pos {c d : ℕ} {S : Submodule ℝ (Herm c)}
    {C : Submodule ℝ (Herm d)} (e : S →ₗ[ℝ] C) (h₁ : 1 ∈ S)
    (hunit : (e ⟨1, h₁⟩).val = 1) (he : ∀ x, ‖e x‖ = ‖x‖) (x : S) (hx : 0 ≤ x.val) :
    0 ≤ (e x).val := by
  apply nonneg_of_centered (e x).val (t := ‖x‖)
  have heq : ‖‖x‖ • (1 : Herm d) - (e x).val‖ =
      ‖e (‖x‖ • (⟨1, h₁⟩ : S) - x)‖ := by
    rw [map_sub, map_smul]
    change _ = ‖‖x‖ • (e ⟨1, h₁⟩).val - (e x).val‖
    rw [hunit]
  rw [heq, he]
  exact centered_norm x.val hx

/-- EA and B after transport through a faithful corner, ⟨1⟩4 ⟨2⟩1. -/
theorem simplexPair {n d : ℕ} (p : SimplexLegs n) (hn : 256 ≤ n)
    {P : Mat (n - 1) →ₗ[ℂ] Mat (n - 1)} (h : Inputs.Projection P) (C : Corner P d)
    {t : ℝ} (hc : Near t (fun X ↦ p.A (p.B X)) P) :
    Nonempty (DiagonalPair C.image n (t + 4 / n)) := by
  let R := fixedProjection h
  have hR (x : Herm (n - 1)) : ‖R x‖ ≤ ‖x‖ :=
    h.positive.norm_map_le_of_isSelfAdjoint h.unital x.2
  have invnorm (x : C.image) : ‖C.equiv.symm x‖ = ‖x‖ := by
    rw [← C.isometry, C.equiv.apply_symm_apply]
  have prepu : p.prepare 1 = 1 := Subtype.ext p.A_unit
  have readu : p.readout 1 = 1 :=
    funext fun i ↦ congrArg (fun a : Fin n → ℂ ↦ (a i).re) p.B_unit
  have Ru : R 1 = ⟨1, C.unit_mem⟩ := Subtype.ext (Subtype.ext h.unital)
  have invunit : C.equiv.symm ⟨1, C.one_mem⟩ = ⟨1, C.unit_mem⟩ :=
    C.equiv.symm_apply_eq.mpr (Subtype.ext C.unit.symm)
  let v := C.equiv.toLinearMap.comp (R.comp p.prepare)
  let f := p.readout.comp ((fixed P).subtype.comp C.equiv.symm.toLinearMap)
  refine ⟨⟨v, f, C.one_mem, ?_, ?_, ?_, ?_, ?_, ?_⟩⟩
  · change (C.equiv (R (p.prepare 1))).val = 1
    rw [prepu, Ru, C.unit]
  · change p.readout (C.equiv.symm _).val = 1
    rw [invunit, readu]
  · intro a ha
    apply unit_isometry_pos C.equiv.toLinearMap C.unit_mem C.unit C.isometry
    change (0 : Mat _) ≤ P (p.A fun i ↦ (a i : ℂ))
    exact h.positive _ (map_nonneg p.A (fun i ↦ Complex.zero_le_real.mpr (ha i)))
  · intro x hx i
    have hh := unit_isometry_pos C.equiv.symm.toLinearMap C.one_mem
      (congrArg Subtype.val invunit) invnorm x hx
    have hh' := map_nonneg p.B (show (0 : Mat _) ≤ _ from hh)
    exact (hh' i).1
  · intro x
    let y := C.equiv.symm x
    have hRy : R y.val = y := Subtype.ext (Subtype.ext y.2)
    have he : ‖p.prepare (p.readout y.val) - y.val‖ ≤ t * ‖y‖ := by
      change ‖(p.prepare _ : Mat _) - y.val.val‖ ≤ _
      have hh := hc y.val
      rw [show P y.val = y.val.val from y.2] at hh
      rwa [p.prepare_readout]
    have hv : v (f x) - x = C.equiv (R (p.prepare (p.readout y.val) - y.val)) := by
      change C.equiv (R (p.prepare (p.readout y.val))) - x = _
      have hsub (u w : fixed P) : C.equiv (u - w) = C.equiv u - C.equiv w :=
        C.equiv.toLinearMap.map_sub u w
      rw [R.map_sub, hsub, hRy, show C.equiv y = x from C.equiv.apply_symm_apply x]
    rw [hv, C.isometry]
    apply ((hR _).trans he).trans
    rw [show ‖y‖ = ‖x‖ from invnorm x]
    exact mul_le_mul_of_nonneg_right (le_add_of_nonneg_right (by positivity)) (norm_nonneg _)
  · intro a
    let y := p.prepare a
    let D := p.readout.comp p.prepare
    have E : ‖(R y).val - p.prepare (p.readout y)‖ ≤ t * ‖a‖ := by
      change ‖P y - (p.prepare (p.readout y) : Mat _)‖ ≤ _
      rw [p.prepare_readout, norm_sub_rev]
      have ht₀ : 0 ≤ t := by
        have : NeZero (n - 1) := ⟨by omega⟩
        have hu : ‖(1 : Herm (n - 1))‖ = 1 := norm_one (α := Mat (n - 1))
        simpa only [hu, mul_one] using (norm_nonneg _).trans (hc (1 : Herm (n - 1)))
      exact (hc y).trans (mul_le_mul_of_nonneg_left (p.norm_prepare a) ht₀)
    have hD : ‖D a‖ ≤ ‖a‖ := (p.norm_readout _).trans (p.norm_prepare _)
    have hG := p.gram_error hn a
    have hG' := (p.gram_error hn (D a)).trans (mul_le_mul_of_nonneg_left hD (by positivity))
    have hb : ‖p.readout (R y).val - D (D a)‖ ≤ t * ‖a‖ := by
      change ‖p.readout _ - p.readout _‖ ≤ _
      rw [← map_sub]
      exact (p.norm_readout _).trans E
    change ‖p.readout (C.equiv.symm (C.equiv (R y))).val - a‖ ≤ _
    rw [C.equiv.symm_apply_apply]
    have htri := norm_sub_le_norm_sub_add_norm_sub (p.readout (R y).val) (D (D a)) a
    have htri' := norm_sub_le_norm_sub_add_norm_sub (D (D a)) (D a) a
    change ‖D a - a‖ ≤ _ at hG
    change ‖D (D a) - D a‖ ≤ _ at hG'
    exact htri.trans ((add_le_add hb (htri'.trans (add_le_add hG' hG))).trans_eq (by ring))

/-- Two applications of Kadison and the round-trip bounds, ⟨1⟩4 ⟨2⟩2. -/
theorem diagonalSquare {n d : ℕ} {C : Submodule ℝ (Herm d)} {r : ℝ}
    (p : DiagonalPair C n r) (hm : ∀ x ∈ C, ∀ y ∈ C, jordanMul x y ∈ C)
    (x : C) (hx : ‖x‖ ≤ 1) :
    let q := p.f ⟨jordanMul x.val x.val, hm _ x.property _ x.property⟩ - p.f x * p.f x
    0 ≤ q ∧ ∀ i, q i ≤ 3 * r := by
  dsimp only
  constructor
  · intro i
    exact sub_nonneg.mpr (p.f_square hm x i)
  · intro i
    let a := p.f x
    let y := p.v a
    have ha : ‖a‖ ≤ 1 := (p.norm_f x).trans hx
    have hy : ‖y‖ ≤ 1 := (p.norm_v a).trans ha
    have hr : 0 ≤ r := by
      have : Nonempty (Fin n) := ⟨i⟩
      simpa using (norm_nonneg _).trans (p.fv (1 : Fin n → ℝ))
    have hxy : ‖x - y‖ ≤ r := by
      rw [norm_sub_rev]
      exact (p.vf x).trans ((mul_le_mul_of_nonneg_left hx hr).trans_eq (mul_one r))
    have hsq : ‖DiagonalPair.prod hm x x - DiagonalPair.prod hm y y‖ ≤ 2 * r := by
      change ‖((DiagonalPair.prod hm x x).val : Mat d) -
        ((DiagonalPair.prod hm y y).val : Mat d)‖ ≤ _
      rw [DiagonalPair.coe_prod_self, DiagonalPair.coe_prod_self]
      let X := x.val.val
      let Y := y.val.val
      change ‖X * X - Y * Y‖ ≤ _
      rw [show X * X - Y * Y = X * (X - Y) + (X - Y) * Y by noncomm_ring]
      apply (norm_add_le _ _).trans
      apply (add_le_add (norm_mul_le _ _) (norm_mul_le _ _)).trans
      have h := mul_le_mul (show ‖X‖ ≤ 1 from hx) (show ‖X - Y‖ ≤ r from hxy)
        (norm_nonneg _) zero_le_one
      have h' := mul_le_mul (show ‖X - Y‖ ≤ r from hxy) (show ‖Y‖ ≤ 1 from hy) (norm_nonneg _) hr
      linarith
    have he := (norm_le_pi_norm _ i).trans ((p.norm_f _).trans hsq)
    rw [map_sub, Real.norm_eq_abs] at he
    have hv := p.mono_f (p.v_square hm a) i
    have h₁ : ‖a * a‖ ≤ 1 :=
      (norm_mul_le _ _).trans ((mul_le_mul ha ha (norm_nonneg a) zero_le_one).trans_eq (mul_one 1))
    have hf := (norm_le_pi_norm _ i).trans ((p.fv (a * a)).trans
      ((mul_le_mul_of_nonneg_left h₁ hr).trans_eq (mul_one r)))
    have he' := (abs_le.mp he).2
    have hf' := (abs_le.mp hf).2
    change p.f (DiagonalPair.prod hm x x) i - p.f (DiagonalPair.prod hm y y) i ≤ _ at he'
    change p.f (DiagonalPair.prod hm y y) i ≤ p.f (p.v (a * a)) i at hv
    change p.f (p.v (a * a)) i - a i * a i ≤ r at hf'
    change p.f (DiagonalPair.prod hm x x) i - a i * a i ≤ _
    linarith

/-- Polarize the square error at x±y, ⟨1⟩4 ⟨2⟩3. -/
theorem diagonalProduct {n d : ℕ} {C : Submodule ℝ (Herm d)} {r : ℝ}
    (p : DiagonalPair C n r) (hr : 0 ≤ r) (hm : ∀ x ∈ C, ∀ y ∈ C, jordanMul x y ∈ C)
    (x y : C) (hx : ‖x‖ ≤ 1) (hy : ‖y‖ ≤ 1) :
    ‖p.f ⟨jordanMul x.val y.val, hm _ x.property _ y.property⟩ - p.f x * p.f y‖ ≤ 6 * r := by
  let m : C → C → C := DiagonalPair.prod hm
  have polar (a b : C) : m (a + b) (a + b) = m a a + (2 : ℝ) • m a b + m b b := by
    apply Subtype.ext
    apply Subtype.ext
    change ((m (a + b) (a + b)).val : Mat d) = ((m a a).val : Mat d) +
      (2 : ℝ) • ((m a b).val : Mat d) + ((m b b).val : Mat d)
    simp only [m, DiagonalPair.prod, coe_jordanMul, Submodule.coe_add, AddSubgroup.coe_add,
      add_mul, mul_add, smul_add, smul_smul]
    module
  have polar_sub (a b : C) : m (a - b) (a - b) = m a a - (2 : ℝ) • m a b + m b b := by
    apply Subtype.ext
    apply Subtype.ext
    change ((m (a - b) (a - b)).val : Mat d) = ((m a a).val : Mat d) -
      (2 : ℝ) • ((m a b).val : Mat d) + ((m b b).val : Mat d)
    simp only [m, DiagonalPair.prod, coe_jordanMul, Submodule.coe_sub, AddSubgroup.coe_sub,
      sub_mul, mul_sub, smul_sub, smul_add, smul_smul]
    module
  apply (pi_norm_le_iff_of_nonneg (by positivity)).mpr
  intro i
  have plus := p.f_square hm (x + y) i
  have minus := p.f_square hm (x - y) i
  change p.f (x + y) i * p.f (x + y) i ≤ p.f (m (x + y) (x + y)) i at plus
  change p.f (x - y) i * p.f (x - y) i ≤ p.f (m (x - y) (x - y)) i at minus
  rw [polar] at plus
  rw [polar_sub] at minus
  simp only [map_add, map_sub, map_smul, Pi.add_apply, Pi.sub_apply, Pi.smul_apply,
    smul_eq_mul] at plus minus
  have h₁ := (diagonalSquare p hm x hx).2 i
  have h₂ := (diagonalSquare p hm y hy).2 i
  change p.f (m x x) i - p.f x i * p.f x i ≤ _ at h₁
  change p.f (m y y) i - p.f y i * p.f y i ≤ _ at h₂
  change |p.f (m x y) i - p.f x i * p.f y i| ≤ _
  exact abs_le.mpr ⟨by nlinarith only [plus, h₁, h₂, hr], by nlinarith only [minus, h₁, h₂, hr]⟩

end AlmostIdempotent.SideResult
