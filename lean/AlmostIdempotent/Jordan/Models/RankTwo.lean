/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Jordan.SquareCone
public import AlmostIdempotent.Jordan.Models.SpinFactor
import AlmostIdempotent.ForMathlib.Analysis.InnerProductSpace.Bilinear

/-!
# Recognition from two primitive idempotents

## Implementation notes

Peirce decomposition supplies the coordinates of the unit, its complementary symmetry,
and the half-space. The square of each vector in the last two coordinates is scalar.
Polarizing this square identifies the Euclidean form.
-/

@[expose] public section

namespace AlmostIdempotent.RealJordanAlgebra

variable {A : Type*} [RealJordanAlgebra A] [One A]
  [unit : Std.LawfulIdentity (α := A) (· * ·) 1] [FiniteDimensional ℝ A] [IsFormallyReal A]

/-- Synthesis of scalar, symmetry, and half-space coordinates. -/
private theorem twoPointCoordinates {p q : A} (hp : IsMinimalIdempotent p)
    (hq : IsMinimalIdempotent q) (hs : p + q = 1) :
    ∃ f : (ℝ × ℝ × peirceSpace p (1/2)) ≃ₗ[ℝ] A, ∀ a b w,
      f (a, b, w) = a • (1 : A) + b • (p - q) + w.val := by
  let W := peirceSpace p (1/2)
  have he (x : A) : p * x + q * x = x := by rw [← add_mul, hs, unit.left_id]
  have ho : p * q = 0 := by simpa [hq.1.eq] using he q
  have hp₁ := mem_peirceOneSpace.mpr hp.1.eq
  have hq₀ := mem_peirceZeroSpace.mpr ho
  let d := peirceDecomposition p hp.1
  let f : (ℝ × ℝ × W) →ₗ[ℝ] A :=
    { toFun := fun v ↦ v.1 • (1 : A) + v.2.1 • (p-q) + v.2.2.val
      map_add' := by intros; simp [add_smul]; abel
      map_smul' := by intros; simp [smul_add, smul_smul] }
  have repr (a b : ℝ) (w : W) :
      f (a, b, w) = d.symm (⟨(a-b) • q, (peirceSpace p 0).smul_mem _ hq₀⟩, w,
        ⟨(a+b) • p, (peirceSpace p 1).smul_mem _ hp₁⟩) := by
    change a • (1 : A) + b • (p-q) + w.val = (a-b) • q + w.val + (a+b) • p
    rw [← hs]
    module
  refine ⟨LinearEquiv.ofBijective f ⟨?_, ?_⟩, fun _ _ _ ↦ rfl⟩
  · intro ⟨a,b,w⟩ ⟨a',b',w'⟩ h
    rw [repr, repr] at h
    have hh := d.symm.injective h
    have hz := congrArg (fun v : peirceSpace p 0 × W × peirceSpace p 1 ↦ v.1.val) hh
    have hu := congrArg (fun v : peirceSpace p 0 × W × peirceSpace p 1 ↦ v.2.2.val) hh
    have eq₀ := smul_left_injective ℝ hq.2.1 hz
    have eq₁ := smul_left_injective ℝ hp.2.1 hu
    exact Prod.ext (by linarith)
      (Prod.ext (by linarith) (congrArg (fun v ↦ v.2.1) hh))
  · intro x
    obtain ⟨⟨z,w,u⟩, rfl⟩ := d.symm.surjective x
    have hqz : q * z.val = z.val := by simpa [mem_peirceZeroSpace.mp z.property] using he z.val
    obtain ⟨b,hb⟩ := ((minimal_iff_scalar_corner hq.1).mp hq).2 _ (mem_peirceOneSpace.mpr hqz)
    obtain ⟨a,ha⟩ := ((minimal_iff_scalar_corner hp.1).mp hp).2 _ u.property
    refine ⟨((a+b)/2, (a-b)/2, w), ?_⟩
    rw [repr]
    congr 1
    refine Prod.ext (Subtype.ext ?_) (Prod.ext rfl (Subtype.ext ?_))
    · dsimp only
      rw [hb]
      congr 1
      ring
    · dsimp only
      rw [ha]
      congr 1
      ring

omit [IsFormallyReal A] [FiniteDimensional ℝ A] in
/-- Polarize scalar vector squares and identify their form with Euclidean inner product. -/
private theorem spinOfCoordinates {V : Type*} [AddCommGroup V] [Module ℝ V] [FiniteDimensional ℝ V]
    (f : (ℝ × V) ≃ₗ[ℝ] A) (hu : f (1, 0) = 1)
    (sqr : ∀ v : V, ∃ t : ℝ, f (0, v) * f (0, v) = t • (1 : A) ∧ (v ≠ 0 → 0 < t))
    {m : ℕ} (hd : Module.finrank ℝ A = m + 1) :
    ∃ j : SpinFactor m ≃ₗ[ℝ] A, j 1 = 1 ∧ ∀ x y, j (x * y) = j x * j y := by
  let T := f.toLinearMap.comp (LinearMap.inr ℝ ℝ V)
  let l := (LinearMap.fst ℝ ℝ V).comp f.symm.toLinearMap
  have hl : l 1 = 1 := by change (f.symm 1).1 = 1; rw [← hu, f.symm_apply_apply]
  let g := ((LinearMap.mul ℝ A).compl₁₂ T T).compr₂ l
  have gval (x y : V) : g x y = l (T x * T y) := rfl
  have gSq (v : V) : T v * T v = g v v • (1 : A) ∧ (v ≠ 0 → 0 < g v v) := by
    obtain ⟨t, ht, hpos⟩ := sqr v
    change T v * T v = _ at ht
    have eq : g v v = t := by rw [gval, ht, map_smul, hl, smul_eq_mul, mul_one]
    rw [eq]
    exact ⟨ht, hpos⟩
  have gs (x y : V) : g x y = g y x := congrArg l (mul_comm (T x) (T y))
  have prod (x y : V) : T x * T y = g x y • (1 : A) := by
    have h := (gSq (x+y)).1
    simp only [map_add, LinearMap.add_apply, add_mul, mul_add, (gSq x).1, (gSq y).1,
      gs y x, mul_comm (T y) (T x), add_smul] at h
    linear_combination (norm := module) (1/2 : ℝ) • h
  have hdim := f.finrank_eq
  change Module.finrank ℝ (ℝ × V) = Module.finrank ℝ A at hdim
  rw [Module.finrank_prod, Module.finrank_self, hd] at hdim
  obtain rfl : m = Module.finrank ℝ V := by omega
  obtain ⟨U, hU⟩ := g.exists_euclideanEquiv_of_posDef gs fun v ↦ (gSq v).2
  let P : SpinFactor (Module.finrank ℝ V) ≃ₗ[ℝ] (ℝ × EuclideanSpace ℝ (Fin (Module.finrank ℝ V))) :=
    { SpinFactor.equivProd _ with
      map_add' := fun _ _ ↦ rfl
      map_smul' := fun _ _ ↦ rfl }
  let j := (P.trans ((LinearEquiv.refl ℝ ℝ).prodCongr U)).trans f
  have hj (x) : j x = x.scalar • (1 : A) + T (U x.vec) := by
    change f (x.scalar, U x.vec) = _ + f (0, U x.vec)
    rw [← hu, ← map_smul, ← map_add]
    simp
  refine ⟨j, by simp [hj], fun x y ↦ ?_⟩
  simp only [hj, SpinFactor.mul_scalar, SpinFactor.mul_vec, map_add, map_smul, add_mul, mul_add,
    smul_mul_assoc, mul_smul_comm, unit.left_id, unit.right_id, prod, hU, add_smul]
  module

/-- A unital finite-dimensional formally real Jordan algebra with two primitive complementary
idempotents is a spin factor. This includes the split two-dimensional algebra. -/
theorem spinOfPrimitivePair {p q : A} (hp : IsMinimalIdempotent p)
    (hq : IsMinimalIdempotent q) (hs : p + q = 1) {m : ℕ} (hd : Module.finrank ℝ A = m + 1) :
    ∃ j : SpinFactor m ≃ₗ[ℝ] A, j 1 = 1 ∧ ∀ x y, j (x * y) = j x * j y := by
  let W := peirceSpace p (1/2)
  let V := ℝ × W
  obtain ⟨f, hf⟩ := twoPointCoordinates hp hq hs
  have he (x : A) : p * x + q * x = x := by rw [← add_mul, hs, unit.left_id]
  have ho : p * q = 0 := by simpa [hq.1.eq] using he q
  have hsym : (p-q) * (p-q) = 1 := by
    simp [sub_mul, mul_sub, hp.1.eq, hq.1.eq, ho, mul_comm q p, hs]
  let T := f.toLinearMap.comp (LinearMap.inr ℝ ℝ V)
  have hu : f (1, (0 : V)) = 1 := by
    change f (1, 0, (0 : W)) = 1
    simpa using hf 1 0 0
  have sqr (v : V) : ∃ t : ℝ, T v * T v = t • (1 : A) ∧ (v ≠ 0 → 0 < t) := by
    obtain ⟨b,w⟩ := v
    have hpw := mem_peirceSpace_iff.mp w.property
    have hqw : q * w.val = (1/2 : ℝ) • w.val := by
      linear_combination (norm := module) he w.val - hpw
    have hsw : (p-q) * w.val = 0 := by rw [sub_mul, hpw, hqw, sub_self]
    obtain ⟨t, ht, hww, ht'⟩ := edge_sq hp hq ho ⟨w.property, mem_peirceSpace_iff.mpr hqw⟩
    have hT : T (b, w) = b • (p-q) + w.val := by simpa [T] using hf 0 b w
    refine ⟨b*b + t, ?_, ?_⟩
    · simp only [hT, add_mul, mul_add, smul_mul_assoc, mul_smul_comm, hsym, smul_smul,
        hsw, (mul_comm w.val (p-q)).trans hsw, smul_zero, add_zero, zero_add, hww, hs, add_smul]
    · intro hv
      by_cases hw : w.val = 0
      · have hb : b ≠ 0 := fun h ↦ hv (Prod.ext h (Subtype.ext hw))
        exact add_pos_of_pos_of_nonneg (mul_self_pos.mpr hb) ht
      · exact add_pos_of_nonneg_of_pos (mul_self_nonneg _) (ht' hw)
  exact spinOfCoordinates f hu sqr hd

end AlmostIdempotent.RealJordanAlgebra

namespace AlmostIdempotent.SpinFactor

/-- A spin factor on at least two vector coordinates has no proper nonzero ideal. -/
theorem ideal_eq_bot_or_top {m : ℕ} (hm : 2 ≤ m) (I : Submodule ℝ (SpinFactor m))
    (hI : ∀ a b, b ∈ I → a * b ∈ I) : I = ⊥ ∨ I = ⊤ := by
  by_cases h : I = ⊥
  · exact Or.inl h
  obtain ⟨⟨a,v⟩, hx, hn⟩ := I.ne_bot_iff.mp h
  have pure (w : EuclideanSpace ℝ (Fin m)) (hw : w ≠ 0) (hi : (⟨0,w⟩ : SpinFactor m) ∈ I) :
      (1 : SpinFactor m) ∈ I := by
    have hsq := hI (⟨0,w⟩ : SpinFactor m) _ hi
    have hpos := real_inner_self_pos.mpr hw
    have he : (⟨0,w⟩ : SpinFactor m) * ⟨0,w⟩ = inner ℝ w w • (1 : SpinFactor m) := by
      ext <;> simp
    rw [he] at hsq
    simpa only [smul_smul, inv_mul_cancel₀ hpos.ne', one_smul] using I.smul_mem (inner ℝ w w)⁻¹ hsq
  have hu : (1 : SpinFactor m) ∈ I := by
    by_cases ha : a = 0
    · subst a
      exact pure v (fun hv ↦ hn (SpinFactor.ext rfl hv)) hx
    · let f := innerₛₗ ℝ v
      have hk : f.ker ≠ ⊥ := LinearMap.ker_ne_bot_of_finrank_lt (by
        rw [Module.finrank_self, finrank_euclideanSpace_fin]; omega)
      obtain ⟨w, hw, hw'⟩ := f.ker.ne_bot_iff.mp hk
      have horth : inner ℝ v w = 0 := hw
      apply pure (a • w) (smul_ne_zero ha hw')
      have he : (⟨0, w⟩ : SpinFactor m) * ⟨a,v⟩ = ⟨0, a • w⟩ := by
        apply SpinFactor.ext
        · change 0 * a + inner ℝ w v = 0
          rw [real_inner_comm, horth, zero_mul, add_zero]
        · simp
      exact he ▸ hI _ _ hx
  right
  apply top_unique
  intro z _
  have he : z * 1 = z := by ext <;> simp
  exact he ▸ hI z _ hu

end AlmostIdempotent.SpinFactor
