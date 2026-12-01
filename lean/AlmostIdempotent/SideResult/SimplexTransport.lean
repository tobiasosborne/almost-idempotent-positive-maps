/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.SimplexConstruction
public import AlmostIdempotent.SideResult.SimplexTransport.Product

/-!
# Near-inverse diagonal legs and their product error

## Implementation notes
The corner product is inherited from operators. The target of the decoder is the real diagonal
algebra.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

open scoped ComplexOrder

/-- A positive unital approximately inverse pair on a concrete Jordan subspace,
`s-simplex` ⟨1⟩4 ⟨2⟩1. -/
structure DiagonalPair {d : ℕ} (C : Submodule ℝ (Herm d)) (n : ℕ) (r : ℝ) where
  /-- Forward map from the diagonal algebra. -/
  v : (Fin n → ℝ) →ₗ[ℝ] C
  /-- Readout on the represented corner. -/
  f : C →ₗ[ℝ] (Fin n → ℝ)
  /-- The concrete Jordan algebra contains its identity. -/
  unit : 1 ∈ C
  /-- The forward map preserves the unit. -/
  v_unit : (v 1 : Herm d) = 1
  /-- The readout preserves the unit. -/
  f_unit : f ⟨1, unit⟩ = 1
  /-- Order preservation on nonnegative diagonal inputs. -/
  v_pos : ∀ a, 0 ≤ a → 0 ≤ (v a : Herm d)
  /-- Each coordinate functional is positive. -/
  f_pos : ∀ x : C, 0 ≤ (x : Herm d) → 0 ≤ f x
  /-- Corner inverse error. -/
  vf : ∀ x, ‖v (f x) - x‖ ≤ r * ‖x‖
  /-- Diagonal inverse error. -/
  fv : ∀ a, ‖f (v a) - a‖ ≤ r * ‖a‖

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
  have hh : y.val ≤ algebraMap ℝ (Mat d) t :=
    y.2.le_algebraMap_norm_self.trans (by
      simp only [Algebra.algebraMap_eq_smul_one]
      exact smul_le_smul_of_nonneg_right h zero_le_one)
  change t • (1 : Mat d) - x.val ≤ t • 1 at hh
  exact (sub_le_self_iff _).mp hh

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
  let R : Herm (n - 1) →ₗ[ℝ] fixed P :=
    { toFun := fun x ↦ ⟨⟨P x, h.positive.isSelfAdjoint_map x.2⟩, h.idem x⟩
      map_add' := fun x y ↦ Subtype.ext (Subtype.ext (map_add P _ _))
      map_smul' := fun a x ↦ Subtype.ext (Subtype.ext (P.map_smul_of_tower a _)) }
  have hR (x : Herm (n - 1)) : ‖R x‖ ≤ ‖x‖ :=
    h.positive.norm_map_le_of_isSelfAdjoint h.unital x.2
  have invnorm (x : C.image) : ‖C.equiv.symm x‖ = ‖x‖ := by
    rw [← C.isometry, C.equiv.apply_symm_apply]
  have prepu : p.prepare 1 = 1 := Subtype.ext p.A_unit
  have readu : p.readout 1 = 1 := by
    funext i
    change (p.B 1 i).re = 1
    rw [p.B_unit]
    rfl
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
    apply h.positive
    apply map_nonneg p.A
    exact fun i ↦ by simpa using ha i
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
      rw [map_sub, hRy, map_sub, C.equiv.apply_symm_apply]
      rfl
    rw [hv, C.isometry]
    exact ((hR _).trans he).trans (by rw [show ‖y‖ = ‖x‖ from invnorm x]; gcongr; positivity)
  · intro a
    let y := p.prepare a
    let D := p.readout.comp p.prepare
    have E : ‖(R y).val - p.prepare (p.readout y)‖ ≤ t * ‖a‖ := by
      change ‖P y - (p.prepare (p.readout y) : Mat _)‖ ≤ _
      rw [p.prepare_readout, norm_sub_rev]
      have ht₀ : 0 ≤ t := by
        haveI : NeZero (n - 1) := ⟨by omega⟩
        simpa using (norm_nonneg _).trans (hc (1 : Herm (n - 1)))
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
    linarith

namespace DiagonalPair

variable {n d : ℕ} {C : Submodule ℝ (Herm d)} {r : ℝ} (p : DiagonalPair C n r)

/-- The readout is monotone for the order inherited from the operators. -/
theorem mono_f {x y : C} (h : x.val ≤ y.val) : p.f x ≤ p.f y := by
  have hp := p.f_pos (y - x) (sub_nonneg.mpr h)
  rwa [map_sub, sub_nonneg] at hp

/-- Order bounds by scalar multiples of the identity give contractivity of the readout. -/
theorem norm_f (x : C) : ‖p.f x‖ ≤ ‖x‖ := by
  let e : C := ⟨1, p.unit⟩
  have hi : x.val ≤ (‖x‖ • e).val := x.val.2.le_algebraMap_norm_self
  have lo : x.val ≥ (-(‖x‖ • e)).val := x.val.2.neg_algebraMap_norm_le_self
  have h₁ := p.mono_f hi
  have h₂ := p.mono_f lo
  rw [map_smul, show p.f e = 1 from p.f_unit] at h₁
  rw [map_neg, map_smul, show p.f e = 1 from p.f_unit] at h₂
  apply (pi_norm_le_iff_of_nonneg (norm_nonneg _)).mpr
  intro i
  simpa [Real.norm_eq_abs, abs_le] using And.intro (h₂ i) (h₁ i)

/-- The preparation map sends the diagonal order interval to the operator order interval. -/
theorem norm_v (a : Fin n → ℝ) : ‖p.v a‖ ≤ ‖a‖ := by
  have mono {b c : Fin n → ℝ} (h : b ≤ c) : (p.v b).val ≤ (p.v c).val := by
    have := p.v_pos (c - b) (sub_nonneg.mpr h)
    rwa [map_sub, Submodule.coe_sub, sub_nonneg] at this
  have hb (i : Fin n) : -‖a‖ ≤ a i ∧ a i ≤ ‖a‖ :=
    abs_le.mp (norm_le_pi_norm a i)
  have hlo := mono (b := -(‖a‖ • 1)) (c := a) (fun i ↦ by simpa using (hb i).1)
  have hhi := mono (b := a) (c := ‖a‖ • 1) (fun i ↦ by simpa using (hb i).2)
  simp only [map_neg, map_smul, Submodule.coe_neg, Submodule.coe_smul, p.v_unit] at hlo hhi
  have h := IsSelfAdjoint.norm_le_max_of_le_of_le (show _ ≤ ((p.v a).val : Mat d) from hlo)
    (show ((p.v a).val : Mat d) ≤ _ from hhi) (p.v a).val.2
  change ‖((p.v a).val : Mat d)‖ ≤ _
  change ‖((p.v a).val : Mat d)‖ ≤ max ‖-(‖a‖ • (1 : Mat d))‖ ‖‖a‖ • (1 : Mat d)‖ at h
  simp only [norm_neg, max_self, norm_smul, norm_norm] at h
  exact h.trans (by simpa using mul_le_mul_of_nonneg_left
    (ContinuousLinearMap.norm_id_le (𝕜 := ℂ) (E := Hilb d)) (norm_nonneg a))

variable (hm : ∀ x ∈ C, ∀ y ∈ C, jordanMul x y ∈ C)

/-- Positivity of the square centered at the value of the coordinate state gives Jensen's
inequality for that state. -/
theorem f_square (x : C) (i : Fin n) : p.f x i * p.f x i ≤ p.f (prod hm x x) i := by
  let t := p.f x i
  let e : C := ⟨1, p.unit⟩
  have hex : prod hm (x - t • e) (x - t • e) =
      prod hm x x - (2*t) • x + (t*t) • e := by
    apply Subtype.ext
    apply Subtype.ext
    rw [coe_prod_self]
    change (x.val.val - t • 1) * (x.val.val - t • 1) =
      ((prod hm x x).val : Mat d) - (2*t) • x.val.val + (t*t) • 1
    rw [coe_prod_self]
    simp only [sub_mul, mul_sub, Algebra.mul_smul_comm, Algebra.smul_mul_assoc,
      one_mul, mul_one, smul_smul]
    module
  have hp : (0 : Mat d) ≤ ((prod hm (x - t • e) (x - t • e)).val : Mat d) := by
    rw [coe_prod_self]
    exact (x - t • e).val.2.mul_self_nonneg
  have hh := p.f_pos _ hp i
  rw [hex, map_add, map_sub, map_smul, map_smul, show p.f e = 1 from p.f_unit] at hh
  change 0 ≤ p.f (prod hm x x) i - (2*t) * t + (t*t)*1 at hh
  change t*t ≤ _
  linarith

/-- Apply the operator variance inequality to the images of the coordinate effects. -/
theorem v_square (a : Fin n → ℝ) : (prod hm (p.v a) (p.v a)).val ≤ (p.v (a*a)).val := by
  let e (i : Fin n) : Fin n → ℝ := Pi.single i 1
  have expand (b : Fin n → ℝ) : ∑ i, b i • e i = b := by
    ext j
    simp [e, Finset.sum_apply, Pi.single_apply, apply_ite]
  let q (i : Fin n) : Mat d := (p.v (e i)).val
  have moment (b : Fin n → ℝ) : ∑ i, b i • q i = ((p.v b).val : Mat d) := by
    have H := congrArg (fun x : C ↦ (x.val : Mat d)) (congrArg p.v (expand b))
    simpa [q, map_sum] using H
  have hpos (i) : 0 ≤ q i := p.v_pos _ (fun j ↦ by simp [e, Pi.single_apply, apply_ite])
  have hmass : ∑ i, q i = 1 := by
    simpa [p.v_unit] using moment 1
  change (↑(prod hm (p.v a) (p.v a)).val : Mat d) ≤ _
  rw [coe_prod_self]
  exact ((p.v a).val.2.mul_self_le_sum_sq_smul a q hpos hmass (moment a)).trans_eq
    (by simpa [sq] using moment (a*a))

end DiagonalPair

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
      haveI : Nonempty (Fin n) := ⟨i⟩
      simpa using (norm_nonneg _).trans (p.fv (1 : Fin n → ℝ))
    have hxy : ‖x - y‖ ≤ r := by
      rw [norm_sub_rev]
      exact (p.vf x).trans ((mul_le_mul_of_nonneg_left hx hr).trans_eq (mul_one r))
    have hsq : ‖DiagonalPair.prod hm x x - DiagonalPair.prod hm y y‖ ≤ 2*r := by
      change ‖((DiagonalPair.prod hm x x).val : Mat d) - ((DiagonalPair.prod hm y y).val : Mat d)‖ ≤ _
      rw [DiagonalPair.coe_prod_self, DiagonalPair.coe_prod_self]
      let X := x.val.val
      let Y := y.val.val
      change ‖X * X - Y * Y‖ ≤ _
      rw [show X * X - Y * Y = X * (X-Y) + (X-Y) * Y by noncomm_ring]
      apply (norm_add_le _ _).trans
      apply (add_le_add (norm_mul_le _ _) (norm_mul_le _ _)).trans
      have h := mul_le_mul (show ‖X‖ ≤ 1 from hx) (show ‖X-Y‖ ≤ r from hxy) (norm_nonneg _) zero_le_one
      have h' := mul_le_mul (show ‖X-Y‖ ≤ r from hxy) (show ‖Y‖ ≤ 1 from hy) (norm_nonneg _) hr
      linarith
    have he := (norm_le_pi_norm _ i).trans ((p.norm_f _).trans hsq)
    rw [map_sub, Real.norm_eq_abs] at he
    have hv := p.mono_f (p.v_square hm a) i
    have h₁ : ‖a * a‖ ≤ 1 := (norm_mul_le _ _).trans (by nlinarith [norm_nonneg a])
    have hf := (norm_le_pi_norm _ i).trans ((p.fv (a*a)).trans
      ((mul_le_mul_of_nonneg_left h₁ hr).trans_eq (mul_one r)))
    have he' := (abs_le.mp he).2
    have hf' := (abs_le.mp hf).2
    change p.f (DiagonalPair.prod hm x x) i - p.f (DiagonalPair.prod hm y y) i ≤ _ at he'
    change p.f (DiagonalPair.prod hm y y) i ≤ p.f (p.v (a*a)) i at hv
    change p.f (p.v (a*a)) i - a i * a i ≤ r at hf'
    change p.f (DiagonalPair.prod hm x x) i - a i * a i ≤ _
    linarith

/-- Polarize the square error at x±y, ⟨1⟩4 ⟨2⟩3. -/
theorem diagonalProduct {n d : ℕ} {C : Submodule ℝ (Herm d)} {r : ℝ}
    (p : DiagonalPair C n r) (hr : 0 ≤ r) (hm : ∀ x ∈ C, ∀ y ∈ C, jordanMul x y ∈ C)
    (x y : C) (hx : ‖x‖ ≤ 1) (hy : ‖y‖ ≤ 1) :
    ‖p.f ⟨jordanMul x.val y.val, hm _ x.property _ y.property⟩ - p.f x * p.f y‖ ≤ 6 * r := by
  let m := DiagonalPair.prod hm
  have polar (a b : C) : m (a + b) (a + b) = m a a + (2 : ℝ) • m a b + m b b := by
    apply Subtype.ext
    apply Subtype.ext
    change ((m (a+b) (a+b)).val : Mat d) = ((m a a).val : Mat d) +
      (2 : ℝ) • ((m a b).val : Mat d) + ((m b b).val : Mat d)
    simp only [m, DiagonalPair.prod, coe_jordanMul, Submodule.coe_add, AddSubgroup.coe_add,
      add_mul, mul_add, smul_add, smul_smul]
    module
  apply (pi_norm_le_iff_of_nonneg (by positivity)).mpr
  intro i
  have upper (a b : C) (ha : ‖a‖ ≤ 1) (hb : ‖b‖ ≤ 1) :
      -(3*r) ≤ p.f (m a b) i - p.f a i * p.f b i := by
    have H := p.f_square hm (a+b) i
    change p.f (a+b) i * p.f (a+b) i ≤ p.f (m (a+b) (a+b)) i at H
    rw [polar] at H
    simp only [map_add, map_smul, Pi.add_apply, Pi.smul_apply, smul_eq_mul] at H
    have h₁ := (diagonalSquare p hm a ha).2 i
    have h₂ := (diagonalSquare p hm b hb).2 i
    change p.f (m a a) i - p.f a i * p.f a i ≤ _ at h₁
    change p.f (m b b) i - p.f b i * p.f b i ≤ _ at h₂
    nlinarith
  have hneg : m x (-y) = -m x y := by
    apply Subtype.ext
    apply Subtype.ext
    change (2⁻¹ : ℝ) • (x.val.val * -y.val.val + -y.val.val * x.val.val) =
      -((2⁻¹ : ℝ) • (x.val.val * y.val.val + y.val.val * x.val.val))
    simp [← neg_add]
  have H := upper x (-y) hx (by simpa using hy)
  rw [hneg, map_neg, map_neg, Pi.neg_apply, Pi.neg_apply] at H
  change |p.f (m x y) i - p.f x i * p.f y i| ≤ _
  exact abs_le.mpr ⟨by linarith [upper x y hx hy], by linarith⟩

end AlmostIdempotent.SideResult
