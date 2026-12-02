/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.SideResult.SpinConstruction
public import AlmostIdempotent.Inputs.HancheOlsenStormer
public import AlmostIdempotent.ForMathlib.LinearAlgebra.Anticommuting
public import AlmostIdempotent.SideResult.SpinObstruction.Generators

/-!
# Dimension obstruction for the compressed spin channel

## Implementation notes
The projection competitor is arbitrary and only its hermitian distance enters.
For the dimension comparison we use the maps `U` on the fixed space and `P ∘ D` in the
other direction. The round-trip estimate proves both injections directly. For the frame
bound, the sum of three orthogonal projections has norm at most one, so the scalar part
of its decoded preimage is at most one as well.
-/

@[expose] public section

namespace AlmostIdempotent.SideResult

/-- The spin structure and the product have the same underlying real vector space. -/
private def spinCoordinates (m : ℕ) :
    SpinFactor m ≃ₗ[ℝ] ℝ × EuclideanSpace ℝ (Fin m) where
  __ := SpinFactor.equivProd m
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

/-- The decoder bound obtained from a relative error estimate and a contraction. -/
private theorem decoder_bound {a b c t : ℝ} (h : a - b ≤ t * a) (hc : b ≤ c) :
    (1 - t) * a ≤ c := by linarith

/-- Two round-trip estimates exclude a nonzero vector in the projected pencil's kernel. -/
private theorem kernel_bound {a b : ℝ} (ha : 0 ≤ a)
    (h₁ : a - b ≤ 1 / 15 * a) (h₂ : b - 1 / 3 * b ≤ 1 / 15 * a) : a = 0 := by
  linarith

/-- A fixed hermitian is close to its encoded and decoded image. -/
private theorem norm_fixed_le {k : ℕ} (p : SpinLegs k)
    {P Φ : Mat (spinDim k) →ₗ[ℂ] Mat (spinDim k)}
    (hf : ∀ X : Herm _, Φ X = p.D (p.U X)) {t : ℝ} (hn : Near t Φ P) (x : fixed P) :
    (1 - t) * ‖x‖ ≤ ‖p.U x.val‖ := by
  have hx := hn x.val
  rw [hf, show P x.val = (x.val : Mat _) from x.property, norm_sub_rev] at hx
  have hD := p.norm_D_le (p.U x.val)
  have htriangle := norm_sub_norm_le (x.val : Mat (spinDim k)) (p.D (p.U x.val)).val
  exact decoder_bound (htriangle.trans hx) hD

/-- The two-sided injection argument and the lower bound on U, `s-spin` ⟨1⟩4. -/
theorem spinRank {k : ℕ} (hk : 4 ≤ k) (p : SpinLegs k) {P Φ : Mat (spinDim k) →ₗ[ℂ] Mat (spinDim k)}
    (h : Inputs.Projection P) (hf : ∀ X : Herm _, Φ X = p.D (p.U X))
    {t : ℝ} (ht : t < spinGap) (hn : Near t Φ P) :
    Module.finrank ℝ (fixed P) = 2 * k + 1 ∧ ∀ x : fixed P, (1 - t) * ‖x‖ ≤ ‖p.U x.val‖ := by
  have hl := norm_fixed_le p hf hn
  let e := spinCoordinates (2 * k)
  let : FiniteDimensional ℝ (SpinFactor (2 * k)) :=
    FiniteDimensional.of_injective e.toLinearMap e.injective
  have he : Module.finrank ℝ (SpinFactor (2 * k)) = 2 * k + 1 := by
    simpa [e, Module.finrank_prod, Nat.add_comm] using e.finrank_eq
  have ht' : t < 1 / 3 := ht
  have hu : Function.Injective (p.U.comp (fixed P).subtype) := by
    apply (injective_iff_map_eq_zero _).2
    intro x hx
    change p.U x.val = 0 at hx
    have H := hl x
    have h₀ : ‖(0 : SpinFactor (2 * k))‖ = 0 := by simp [SpinFactor.norm_def]
    rw [hx, h₀] at H
    exact norm_eq_zero.mp (le_antisymm (nonpos_of_mul_nonpos_right H (by linarith)) (norm_nonneg _))
  have hd : (15 : ℝ) ≤ spinDim k := by exact_mod_cast spinDim_lower_bound hk
  have hc : 1 / (spinDim k : ℝ) ≤ 1 / 15 := by gcongr
  let J : SpinFactor (2 * k) →ₗ[ℝ] fixed P := {
    toFun := fun x ↦ ⟨⟨P (p.D x), h.positive.isSelfAdjoint_map (p.D x).2⟩, h.idem _⟩
    map_add' := fun x y ↦ by apply Subtype.ext; apply Subtype.ext; simp
    map_smul' := fun c x ↦ by
      apply Subtype.ext; apply Subtype.ext
      simp [P.map_smul_of_tower] }
  have hj : Function.Injective J := by
    apply (injective_iff_map_eq_zero _).2
    intro x hx
    have hz : P (p.D x) = 0 := congrArg (fun y : fixed P ↦ y.val.val) hx
    have hnear := hn (p.D x)
    rw [hf, hz, sub_zero] at hnear
    have h₀ := p.roundTrip_error x
    have h₁ := p.norm_D_le (p.U (p.D x) - x)
    rw [map_sub] at h₁
    have h₂ := norm_sub_norm_le x (p.U (p.D x))
    rw [norm_sub_rev] at h₂
    have h₃ := norm_sub_norm_le (p.D x) (p.D (p.U (p.D x)))
    rw [norm_sub_rev] at h₃
    have h₄ := p.norm_U_le (p.D x)
    change ‖p.D (p.U (p.D x))‖ ≤ t * ‖p.D x‖ at hnear
    have h₅ := mul_le_mul_of_nonneg_right hc (norm_nonneg x)
    have h₆ := mul_le_mul_of_nonneg_right ht'.le (norm_nonneg (p.D x))
    apply norm_eq_zero.mp
    apply kernel_bound (norm_nonneg x)
    · exact (sub_le_sub_left h₄ _).trans (h₂.trans (h₀.trans h₅))
    · exact (sub_le_sub_left (hnear.trans h₆) _).trans (h₃.trans (h₁.trans (h₀.trans h₅)))
  let : FiniteDimensional ℝ (fixed P) :=
    FiniteDimensional.of_injective (p.U.comp (fixed P).subtype) hu
  exact ⟨(le_antisymm (LinearMap.finrank_le_finrank_of_injective hu)
    (LinearMap.finrank_le_finrank_of_injective hj)).trans he, hl⟩

/-- Squaring a hermitian in the Jordan algebra is the ordinary operator square. -/
private theorem jordan_square {n : ℕ} (x : Herm n) :
    (jordanMul x x : Mat n) = (x : Mat n) * x := by
  rw [coe_jordanMul, ← two_smul ℝ, smul_smul]
  norm_num

/-- The pullback of a corner idempotent is the positive image of a square. -/
private theorem corner_idempotent_nonneg {n d : ℕ} {P : Mat n →ₗ[ℂ] Mat n}
    (h : Inputs.Projection P) (C : Corner P d) (x : fixed P)
    (hx : jordanMul (C.equiv x) (C.equiv x) = (C.equiv x : Herm d)) : 0 ≤ x.val := by
  obtain ⟨z, hz, he⟩ := C.product x x
  have hzx : z = x := C.equiv.injective (Subtype.ext (he.trans hx))
  subst z
  change 0 ≤ (x.val : Mat n)
  rw [hz, jordan_square]
  exact h.positive _ (x.val.2.mul_self_nonneg)

/-- Each nonzero corner projection uses at least (1−t)/2 of the normalized trace
in the original space, so three orthogonal ones cannot fit. `s-spin` ⟨1⟩5. -/
theorem spinNoThree {k d : ℕ} (p : SpinLegs k) {P : Mat (spinDim k) →ₗ[ℂ] Mat (spinDim k)}
    (h : Inputs.Projection P) (C : Corner P d) {t : ℝ} (ht : t < spinGap)
    (hl : ∀ x : fixed P, (1 - t) * ‖x‖ ≤ ‖p.U x.val‖) : ¬ Inputs.HasThree C.image := by
  intro hthree
  obtain ⟨q, hq, ho⟩ := hthree
  let x (i : Fin 3) := C.equiv.symm ⟨q i, (hq i).1⟩
  have hx (i) : (C.equiv (x i) : Herm d) = q i := congrArg Subtype.val (C.equiv.apply_symm_apply _)
  have hsq (i) : (q i : Mat d) * q i = q i := by
    rw [← jordan_square, (hq i).2.2]
  have hi (i) : 1 - t ≤ 2 * (p.U (x i).val).scalar := by
    have hp := p.U_pos _ (corner_idempotent_nonneg h C (x i) (by simp [hx, (hq i).2.2]))
    have hn : ‖(q i : Mat d)‖ = 1 := by
      have hh := (q i).2.norm_mul_self
      rw [hsq] at hh
      have hpos : 0 < ‖q i‖ := norm_pos_iff.mpr (hq i).2.1
      change 0 < ‖(q i : Mat d)‖ at hpos
      nlinarith
    have hnx : ‖x i‖ = 1 := by
      rw [← C.isometry]
      change ‖(C.equiv (x i) : Herm d)‖ = 1
      rw [hx]
      exact hn
    have hh := hl (x i)
    rw [hnx, mul_one, SpinFactor.norm_def, abs_of_nonneg ((norm_nonneg _).trans hp)] at hh
    linarith
  let s := x 0 + x 1 + x 2
  have hs : (C.equiv s : Herm d) = q 0 + q 1 + q 2 := by simp [s, hx]
  have he : IsStarProjection ((q 0 + q 1 + q 2 : Herm d) : Mat d) := by
    refine ⟨?_, (q 0 + q 1 + q 2).2⟩
    change (_ + _ + _) * (_ + _ + _) = _
    simp [add_mul, mul_add, hsq, ho _ _ (by decide : (0 : Fin 3) ≠ 1),
      ho _ _ (by decide : (0 : Fin 3) ≠ 2), ho _ _ (by decide : (1 : Fin 3) ≠ 0),
      ho _ _ (by decide : (1 : Fin 3) ≠ 2), ho _ _ (by decide : (2 : Fin 3) ≠ 0),
      ho _ _ (by decide : (2 : Fin 3) ≠ 1)]
  have hs' : ‖s‖ ≤ 1 := by
    rw [← C.isometry]
    change ‖(C.equiv s : Herm d)‖ ≤ 1
    rw [hs]
    exact he.norm_le
  have hh := (p.norm_U_le s.val).trans hs'
  rw [SpinFactor.norm_def] at hh
  have ha := (le_abs_self (p.U s.val).scalar).trans
    ((le_add_of_nonneg_right (norm_nonneg (p.U s.val).vec)).trans hh)
  change (p.U ((x 0).val + (x 1).val + (x 2).val)).scalar ≤ 1 at ha
  simp only [map_add, SpinFactor.add_scalar] at ha
  have ht' : t < 1 / 3 := ht
  linarith [hi 0, hi 1, hi 2]

/-- Paired symmetries permute the 2ᵏ joint eigenspaces, `s-spin` ⟨1⟩6. -/
theorem cliffordDimension {k d : ℕ} (hd : 0 < d) (j : SpinFactor (2 * k) →ₗ[ℝ] Herm d)
    (hu : j 1 = 1) (hm : ∀ x y, j (x * y) = jordanMul (j x) (j y)) : 2 ^ k ≤ d := by
  obtain ⟨C, hs, ha⟩ := spinGenerators j hu hm
  simpa using Module.End.two_pow_le_finrank_of_anticommuting k C hs ha (by simpa using hd)

/-- Combine corner rank, HOS and the Clifford dimension contradiction, `s-spin` QED. -/
theorem spinSeparated {k : ℕ} (hk : 4 ≤ k) (p : SpinLegs k)
    {P Φ : Mat (spinDim k) →ₗ[ℂ] Mat (spinDim k)} (h : Inputs.Projection P)
    (hf : ∀ X : Herm _, Φ X = p.D (p.U X)) : Separated spinGap Φ P := by
  by_contra hn
  have he : 0 < 2 ^ k := by positivity
  have hn₀ : 0 < spinDim k := by
    unfold spinDim
    have hh : 2 ^ 4 ≤ 2 ^ k := Nat.pow_le_pow_right (by decide) hk
    omega
  obtain ⟨t, _, ht, hnear⟩ := near_of_not_separated hn₀ Φ P hn
  obtain ⟨d, hd, hdim, ⟨C⟩⟩ := cornerExists hn₀ h
  obtain ⟨hr, hl⟩ := spinRank hk p h hf ht hnear
  have hdC := C.equiv.finrank_eq.symm.trans hr
  obtain ⟨j, h₁, hm⟩ := Inputs.concreteRankTwo C.image C.one_mem C.mul_mem
    (spinNoThree p h C ht hl) (by omega) hdC
  have hbig := cliffordDimension hd (C.image.subtype.comp j.toLinearMap) h₁ hm
  unfold spinDim at hdim
  omega

end AlmostIdempotent.SideResult
