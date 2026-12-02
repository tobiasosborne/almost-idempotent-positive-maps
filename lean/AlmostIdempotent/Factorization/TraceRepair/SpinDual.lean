/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Factorization.TraceRepair.BlockDuality

/-!
# Trace duality for a spin coordinate

## Implementation notes

The pairing is the Euclidean scalar product on the scalar and vector components.
The two square roots of the spectral endpoints give an explicit spin square root.
-/

@[expose] public section

namespace AlmostIdempotent.Factorization

variable {m : ℕ} {s : ModelSpec}

/-- The standard scalar product of the scalar and vector components. -/
private noncomputable def spinPair : SpinFactor m →ₗ[ℝ] Module.Dual ℝ (SpinFactor m) where
  toFun a := {
    toFun := fun b ↦ a.scalar * b.scalar + inner ℝ a.vec b.vec
    map_add' x y := by simp [mul_add, inner_add_right]; ring
    map_smul' t x := by simp [real_inner_smul_right, smul_eq_mul]; ring }
  map_add' x y := by ext b; simp [add_mul, inner_add_left]; ring
  map_smul' t x := by ext b; simp [real_inner_smul_left, smul_eq_mul]; ring

/-- The Euclidean pairing on a spin block is perfect. -/
private theorem spinPair_bijective : Function.Bijective (spinPair (m := m)) := by
  let e : SpinFactor m ≃ₗ[ℝ] ℝ × EuclideanSpace ℝ (Fin m) :=
    { SpinFactor.equivProd m with map_add' := fun _ _ ↦ rfl, map_smul' := fun _ _ ↦ rfl }
  let : FiniteDimensional ℝ (SpinFactor m) := e.symm.finiteDimensional
  have hi : Function.Injective (spinPair (m := m)) := by
    apply LinearMap.ker_eq_bot.mp
    rw [LinearMap.ker_eq_bot']
    intro x hx
    have hh := DFunLike.congr_fun hx x
    change x.scalar * x.scalar + inner ℝ x.vec x.vec = 0 at hh
    rw [real_inner_self_eq_norm_sq] at hh
    exact SpinFactor.ext (by change x.scalar = 0; nlinarith [sq_nonneg ‖x.vec‖])
      (norm_eq_zero.mp (by nlinarith [sq_nonneg x.scalar]))
  exact ⟨hi, (LinearMap.injective_iff_surjective_of_finrank_eq_finrank
    Subspace.dual_finrank_eq.symm).mp hi⟩

/-- A spin vector in the Lorentz cone is a square, also when the vector dimension is zero. -/
private theorem spin_square_of_norm_le (z : SpinFactor m) (hz : ‖z.vec‖ ≤ z.scalar) : Square z := by
  by_cases hv : z.vec = 0
  · have ht : 0 ≤ z.scalar := by simpa [hv] using hz
    refine ⟨⟨Real.sqrt z.scalar, 0⟩, SpinFactor.ext ?_ ?_⟩
    · simpa [SpinFactor.mul_scalar] using (Real.mul_self_sqrt ht).symm
    · change z.vec = _ • (0 : EuclideanSpace ℝ (Fin m)) + _ • 0
      simpa using hv
  let a := Real.sqrt (z.scalar + ‖z.vec‖)
  let b := Real.sqrt (z.scalar - ‖z.vec‖)
  let u := ‖z.vec‖⁻¹ • z.vec
  have hn : ‖u‖ = 1 := by simp [u, norm_smul, hv]
  have ha : a ^ 2 = z.scalar + ‖z.vec‖ := Real.sq_sqrt (by linarith [norm_nonneg z.vec])
  have hb : b ^ 2 = z.scalar - ‖z.vec‖ := Real.sq_sqrt (sub_nonneg.mpr hz)
  let v : SpinFactor m := ⟨(a + b) / 2, ((a - b) / 2) • u⟩
  refine ⟨v, SpinFactor.ext ?_ ?_⟩
  · change z.scalar = _ * _ + inner ℝ (((a - b) / 2) • u) (((a - b) / 2) • u)
    rw [real_inner_smul_left, real_inner_smul_right, real_inner_self_eq_norm_sq, hn]
    dsimp [v]
    nlinarith only [ha, hb]
  · change z.vec = ((a + b) / 2) • (((a - b) / 2) • u) + ((a + b) / 2) • (((a - b) / 2) • u)
    rw [smul_smul, ← add_smul, show (a + b) / 2 * ((a - b) / 2) +
      (a + b) / 2 * ((a - b) / 2) = ‖z.vec‖ by nlinarith only [ha, hb]]
    simp [u, smul_smul, hv]

/-- Testing spin squares detects the Lorentz cone. -/
private theorem spin_square_of_pair (z : SpinFactor m)
    (h : ∀ b, 0 ≤ spinPair z (b * b)) : Square z := by
  apply spin_square_of_norm_le
  have hs := h 1
  change 0 ≤ z.scalar * (1 * 1 + inner ℝ (0 : EuclideanSpace ℝ (Fin m)) 0) +
    inner ℝ z.vec ((1 : ℝ) • 0 + (1 : ℝ) • 0) at hs
  simp only [one_smul, inner_zero_right, add_zero, mul_one] at hs
  by_cases hv : z.vec = 0
  · simpa [hv] using hs
  let b : SpinFactor m := ⟨‖z.vec‖, -z.vec⟩
  have he := h b
  change 0 ≤ z.scalar * (‖z.vec‖ * ‖z.vec‖ + inner ℝ (-z.vec) (-z.vec)) +
    inner ℝ z.vec (‖z.vec‖ • (-z.vec) + ‖z.vec‖ • (-z.vec)) at he
  simp only [inner_neg_left, inner_neg_right, neg_neg, inner_add_right, real_inner_smul_right,
    real_inner_self_eq_norm_sq] at he
  by_contra! hh
  nlinarith [mul_pos (sq_pos_of_pos (norm_pos_iff.mpr hv)) (sub_pos.mpr hh)]

/-- The normalized spin trace and its Euclidean duality data. -/
private noncomputable def spinBlockDualImpl (i : Fin s.spin.length) :
    BlockTraceDual (spinInsert i) (spinGet i) where
  trace := {
    toFun := fun x ↦ (x.1 i).scalar
    map_add' := fun _ _ ↦ rfl
    map_smul' := fun _ _ ↦ rfl }
  isState := {
    positive := fun x ↦ by
      change 0 ≤ (x.1 i).scalar * (x.1 i).scalar + inner ℝ (x.1 i).vec (x.1 i).vec
      rw [real_inner_self_eq_norm_sq]
      exact add_nonneg (mul_self_nonneg _) (sq_nonneg _)
    unit := rfl
    trace := fun a b c ↦ by
      change ((a.1 i * b.1 i) * c.1 i).scalar = (a.1 i * (b.1 i * c.1 i)).scalar
      simp only [SpinFactor.mul_scalar, SpinFactor.mul_vec, inner_add_left, inner_add_right,
        real_inner_smul_left, real_inner_smul_right]
      ring }
  pair := LinearEquiv.ofBijective spinPair spinPair_bijective
  eval y b := by
    change spinPair (y.1 i) b = ((Function.update (0 : (j : Fin s.spin.length) →
      SpinFactor (s.spin.get j)) i b) i * y.1 i).scalar
    rw [Function.update_self, SpinFactor.mul_scalar, mul_comm b.scalar,
      real_inner_comm (y.1 i).vec b.vec]
    rfl
  norm_insert b := by
    suffices h : ‖Function.update (0 : (j : Fin s.spin.length) → SpinFactor (s.spin.get j))
        i b‖ ≤ ‖b‖ by simpa [spinInsert, Prod.norm_def, norm_nonneg] using h
    exact (Pi.norm_single (i := i) (G := fun j ↦ SpinFactor (s.spin.get j)) b).le
  square_of_pair := spin_square_of_pair
  norm_of_pair z c hc h := by
    have hb := (le_abs_self _).trans (h z)
    change z.scalar * z.scalar + inner ℝ z.vec z.vec ≤ c * ‖z‖ at hb
    rw [real_inner_self_eq_norm_sq, SpinFactor.norm_def] at hb
    change |z.scalar| + ‖z.vec‖ ≤ 2 * c
    by_contra! hn
    nlinarith [sq_nonneg (|z.scalar| - ‖z.vec‖), sq_abs z.scalar,
      mul_pos (sub_pos.mpr hn) (by linarith : 0 < |z.scalar| + ‖z.vec‖)]

/-- Existence of normalized trace duality data for each spin coordinate. -/
theorem spinBlockDual (i : Fin s.spin.length) :
    Nonempty (BlockTraceDual (spinInsert i) (spinGet i)) :=
  ⟨spinBlockDualImpl i⟩

end AlmostIdempotent.Factorization
