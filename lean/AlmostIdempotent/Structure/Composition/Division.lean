/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Products
public import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Data.Nat.Factorization.Basic

/-!
# Tangent fields from a division tensor

The algebraic construction of the frame and the Radon–Hurwitz arithmetic are independent
of the vector-fields theorem.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open scoped RealInnerProductSpace

/-- Adams's vector-fields bound (Theorem 1.1), specialized to a full tangent frame on
the unit sphere. Restricting the displayed continuous functions to the sphere gives its
tangent fields, since their values there are perpendicular to the radius. -/
theorem sphereFrameBound_of_adams {n a c d : ℕ} (hc : c < 4)
    (hdim : n + 1 = 2 ^ (c + 4 * d) * (2 * a + 1))
    (F : Fin n → EuclideanSpace ℝ (Fin (n + 1)) → EuclideanSpace ℝ (Fin (n + 1)))
    (hcont : ∀ i, Continuous (F i))
    (htan : ∀ x, ‖x‖ = 1 → ∀ i, ⟪x, F i x⟫ = 0)
    (hind : ∀ x, ‖x‖ = 1 → LinearIndependent ℝ (fun i ↦ F i x)) :
    n < 2 ^ c + 8 * d := by
  sorry

/-- In a positive fourth-power block the exponential part exceeds the Radon–Hurwitz bound. -/
private theorem hurwitz_lt_pow (c d : ℕ) :
    2 ^ c + 8 * (d + 1) < 2 ^ (c + 4 * (d + 1)) := by
  induction d with
  | zero =>
    simp only [Nat.zero_add, mul_one, pow_add]
    have : 0 < 2 ^ c := by positivity
    omega
  | succ k ih =>
    rw [Nat.mul_succ 4, ← Nat.add_assoc, pow_add]
    have : 0 < 2 ^ (c + 4 * (k + 1)) := by positivity
    omega

/-- The arithmetic consequence of the full tangent frame bound. -/
theorem dimensions_of_frame {n : ℕ}
    (h : ∀ a c d : ℕ, c < 4 → n + 1 = 2 ^ (c + 4 * d) * (2 * a + 1) →
      n < 2 ^ c + 8 * d) : n + 1 ∈ [1, 2, 4, 8] := by
  obtain ⟨k, _, ⟨a, rfl⟩, hk⟩ := Nat.exists_eq_two_pow_mul_odd (Nat.succ_ne_zero n)
  let c := k % 4
  let d := k / 4
  have hc : c < 4 := Nat.mod_lt _ (by decide)
  have he : n + 1 = 2 ^ (c + 4 * d) * (2 * a + 1) := by
    simpa [c, d, Nat.mod_add_div] using hk
  have hb := h a c d hc he
  have hle : 2 ^ (c + 4 * d) ≤ n + 1 := by rw [he]; exact Nat.le_mul_of_pos_right _ (by omega)
  have hd₀ : d = 0 := by
    cases hd : d with
    | zero => rfl
    | succ j =>
      rw [hd] at hb hle
      have := hurwitz_lt_pow c j
      omega
  simp only [hd₀, mul_zero, add_zero] at he hb
  have hp : 0 < 2 ^ c := by positivity
  obtain rfl : a = 0 := by nlinarith
  simp only [mul_zero, zero_add, mul_one] at he
  rw [he]
  interval_cases c <;> decide

/-- Multiplication by a nonzero argument is injective on the other argument. -/
private theorem left_injective {V : Type*} [AddCommGroup V] [Module ℝ V]
    (B : Product V) (hn : ∀ x y, x ≠ 0 → y ≠ 0 → B x y ≠ 0)
    {v : V} (hv : v ≠ 0) : Function.Injective (B v) :=
  LinearMap.ker_eq_bot.mp <| LinearMap.ker_eq_bot'.mpr fun y hy ↦
    by_contra fun h ↦ hn v y hv h hy

/-- A nonsingular tensor on a space of dimension one more than `n` gives a full
continuous tangent frame on the Euclidean unit sphere. -/
theorem exists_division_frame {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V]
    [FiniteDimensional ℝ V] {n : ℕ} (he : Module.finrank ℝ V = n + 1) (B : Product V)
    (hn : ∀ x y, x ≠ 0 → y ≠ 0 → B x y ≠ 0) :
    ∃ F : Fin n → EuclideanSpace ℝ (Fin (n + 1)) → EuclideanSpace ℝ (Fin (n + 1)),
      (∀ i, Continuous (F i)) ∧ (∀ x, ‖x‖ = 1 → ∀ i, ⟪x, F i x⟫ = 0) ∧
      ∀ x, ‖x‖ = 1 → LinearIndependent ℝ (fun i ↦ F i x) := by
  classical
  let E := EuclideanSpace ℝ (Fin (n + 1))
  let b := Module.finBasisOfFinrankEq ℝ V he
  let C : V ≃ₗ[ℝ] E := LinearEquiv.ofFinrankEq V E (he.trans finrank_euclideanSpace_fin.symm)
  let L := LinearEquiv.ofInjectiveEndo (B (b 0)) (left_injective B hn (b.ne_zero 0))
  let T (i : Fin (n + 1)) : E →ₗ[ℝ] E :=
    C.toLinearMap.comp (L.symm.toLinearMap.comp ((B (b i)).comp C.symm.toLinearMap))
  have hT (x : E) : T 0 x = x := by
    change C (L.symm (L (C.symm x))) = x
    simp
  let F (i : Fin n) (x : E) := T i.succ x - ⟪x, T i.succ x⟫ • x
  refine ⟨F, ?_, ?_, ?_⟩
  · intro i
    have hc := (T i.succ).continuous_of_finiteDimensional
    exact hc.sub ((continuous_id.inner (𝕜 := ℝ) hc).smul continuous_id)
  · intro x hx i
    simp [F, inner_sub_right, real_inner_smul_right, hx]
  · intro x hx
    have hne : C.symm x ≠ 0 := by
      intro hzero
      have : x = 0 := by simpa using congrArg C hzero
      simp_all
    have hi := left_injective B.flip (fun u v hu hv ↦ hn v u hv hu) hne
    let f := C.toLinearMap.comp (L.symm.toLinearMap.comp (B.flip (C.symm x)))
    have hf : Function.Injective f := C.injective.comp (L.symm.injective.comp hi)
    have hb : LinearIndependent ℝ (fun i ↦ T i x) :=
      b.linearIndependent.map' f (LinearMap.ker_eq_bot.mpr hf)
    let coeff : Fin (n + 1) → ℝ := Fin.cons 0 (fun i ↦ -⟪x, T i.succ x⟫)
    have hj := (linearIndependent_add_smul_iff (v := fun i ↦ T i x)
      (c := coeff) (i := 0) (by simp [coeff])).mpr hb
    simpa [F, coeff, hT, Function.comp_def, sub_eq_add_neg] using
      hj.comp Fin.succ (Fin.succ_injective _)

end AlmostIdempotent.N2
