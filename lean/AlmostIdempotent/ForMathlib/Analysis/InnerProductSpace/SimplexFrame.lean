/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import Mathlib.Analysis.InnerProductSpace.PiL2
public import Mathlib.Tactic.FieldSimp
public import Mathlib.Tactic.Linarith

/-!
# Regular simplex tight frames in complex Euclidean space

## Implementation notes

Subtract the mean of the standard basis vectors and identify the resulting
hyperplane with Euclidean space using an orthonormal basis.
-/

@[expose] public section

namespace EuclideanSpace

/-- The normalized centered basis gives a tight frame of `n` vectors in dimension `n - 1`. -/
theorem exists_regular_simplex_frame (n : ℕ) (hn : 1 < n) :
    ∃ u : Fin n → EuclideanSpace ℂ (Fin (n - 1)),
      (∀ i j, inner ℂ (u i) (u j) = if i = j then 1 else -1 / ((n : ℂ) - 1)) ∧
      ∀ x, ((n - 1 : ℕ) : ℂ) • (∑ i, inner ℂ (u i) x • u i) = (n : ℂ) • x := by
  classical
  have hn' : 1 < (n : ℝ) := by exact_mod_cast hn
  have hn₀ : (n : ℂ) ≠ 0 := by exact_mod_cast (show n ≠ 0 by omega)
  let w : EuclideanSpace ℂ (Fin n) := WithLp.toLp 2 (fun _ ↦ 1)
  have hw : w ≠ 0 := by
    intro h
    have := congrArg (fun x : EuclideanSpace ℂ (Fin n) ↦ x ⟨0, by omega⟩) h
    change (1 : ℂ) = 0 at this
    exact one_ne_zero this
  let K := (Submodule.span ℂ {w})ᗮ
  have hsum (x : EuclideanSpace ℂ (Fin n)) : inner ℂ w x = ∑ i, x i := by
    simp [PiLp.inner_apply, w, RCLike.inner_apply]
  have hw' : inner ℂ w w = n := by rw [hsum]; simp [w]
  let b := EuclideanSpace.basisFun (Fin n) ℂ
  have hb (i : Fin n) : b i = EuclideanSpace.single i 1 :=
    EuclideanSpace.basisFun_apply _ _ _
  let v (i : Fin n) : K := ⟨b i - (n : ℂ)⁻¹ • w, by
    apply Submodule.mem_orthogonal_singleton_iff_inner_right.mpr
    rw [inner_sub_right, inner_smul_right, hw', hb, EuclideanSpace.inner_single_right]
    simp [w, hn₀]⟩
  have hv (i : Fin n) (x : K) : inner ℂ (v i) x = x.val i := by
    change inner ℂ (b i - (n : ℂ)⁻¹ • w) x.val = _
    have hx := Submodule.mem_orthogonal_singleton_iff_inner_right.mp x.property
    simp [inner_sub_left, inner_smul_left, hx, hb, EuclideanSpace.inner_single_left]
  have hframe (x : K) : ∑ i, inner ℂ (v i) x • v i = x := by
    apply Subtype.ext
    have hx := Submodule.mem_orthogonal_singleton_iff_inner_right.mp x.property
    rw [hsum] at hx
    change (K.subtype (∑ i, inner ℂ (v i) x • v i)) = x.val
    simp only [map_sum, map_smul, hv, Submodule.subtype_apply, v, smul_sub, Finset.sum_sub_distrib,
      ← Finset.sum_smul, hx, zero_smul, sub_zero]
    simpa [b, EuclideanSpace.basisFun_repr] using b.sum_repr x.val
  let r := Real.sqrt ((n : ℝ) / (n - 1))
  have hr : (r : ℂ) * r = (n : ℂ) / (n - 1) := by
    rw [← Complex.ofReal_mul, show r * r = (n : ℝ) / (n - 1) from
      Real.mul_self_sqrt (div_nonneg (by positivity) (by linarith))]
    simp
  let : Fact (Module.finrank ℂ (EuclideanSpace ℂ (Fin n)) = n - 1 + 1) :=
    ⟨by rw [finrank_euclideanSpace_fin]; omega⟩
  let e := (OrthonormalBasis.fromOrthogonalSpanSingleton (𝕜 := ℂ) (n - 1) hw).repr
  refine ⟨fun i ↦ e ((r : ℂ) • v i), ?_, ?_⟩
  · intro i j
    rw [e.inner_map_map, inner_smul_left, inner_smul_right, hv]
    change _ * (_ * ((b j) i - (n : ℂ)⁻¹ * 1)) = _
    rw [hb]
    simp only [Complex.conj_ofReal, ← mul_assoc, hr, mul_one, PiLp.single_apply]
    have hn₁ : (n : ℂ) - 1 ≠ 0 := by exact_mod_cast (by linarith : (n : ℝ) - 1 ≠ 0)
    split_ifs <;> field_simp
    simp
  · intro y
    obtain ⟨x, rfl⟩ := e.surjective y
    simp_rw [e.inner_map_map, ← e.map_smul, ← map_sum, inner_smul_left, Complex.conj_ofReal]
    rw [← e.map_smul]
    apply congrArg e
    have hs (i : Fin n) : ((r : ℂ) * inner ℂ (v i) x) • ((r : ℂ) • v i) =
        ((n : ℂ) / (n - 1)) • (inner ℂ (v i) x • v i) := by
      simp only [smul_smul, ← hr]
      congr 1
      ring
    simp_rw [hs]
    rw [← Finset.smul_sum, hframe, smul_smul, Nat.cast_sub (by omega : 1 ≤ n), Nat.cast_one]
    congr 1
    have hn₁ : (n : ℂ) - 1 ≠ 0 := by exact_mod_cast (by linarith : (n : ℝ) - 1 ≠ 0)
    field_simp

end EuclideanSpace
