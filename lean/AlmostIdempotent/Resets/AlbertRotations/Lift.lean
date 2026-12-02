/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.ForMathlib.Analysis.InnerProductSpace.ReflectionPair
public import AlmostIdempotent.Resets.AlbertRotations.Coordinates
public import AlmostIdempotent.Resets.AlbertRotations.Plane
import Mathlib.Tactic.Module

/-!
# Lifting a plane rotation on an octonion edge

## Implementation notes

The commutator of two orthonormal edge multipliers acts on that edge by the skew
operator determined by their Euclidean plane. Its action vanishes on the diagonal.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open NormedSpace
open scoped InnerProductSpace

/-- The first edge as a linear map from Euclidean eight-space. -/
noncomputable def firstEdge : EuclideanSpace ℝ (Fin 8) →ₗ[ℝ] Albert :=
  (albertEdgeMap 0 1).comp octEuclidean.symm.toLinearMap

/-- Euclidean coordinates followed by the edge inclusion return the octonion edge. -/
@[simp] theorem firstEdge_apply (c : Octonion) : firstEdge (octEuclidean c) = albertEdge 0 1 c := by
  change albertEdge 0 1 (octEuclidean.symm (octEuclidean c)) = _
  rw [octEuclidean.symm_apply_apply]

/-- A Euclidean unit normal gives a norm-one Albert multiplier. -/
theorem firstEdge_norm {u : EuclideanSpace ℝ (Fin 8)} (hu : ‖u‖ = 1) : ‖firstEdge u‖ = 1 := by
  change ‖albertEdge 0 1 (octEuclidean.symm u)‖ = 1
  refine (albertPair_norm 0 1 (by decide) _ ?_).2
  rw [← octEuclidean_norm, octEuclidean.apply_symm_apply, hu, one_pow]

/-- Every plane rotation on the first edge is induced by a single inner exponential
fixing the entire diagonal. -/
theorem firstEdge_lift (A : EuclideanSpace ℝ (Fin 8) ≃ₗᵢ[ℝ] EuclideanSpace ℝ (Fin 8))
    {u v : EuclideanSpace ℝ (Fin 8)} {t : ℝ} (hu : ‖u‖ = 1) (hv : ‖v‖ = 1)
    (huv : ⟪u, v⟫_ℝ = 0) (Au : A u = Real.cos t • u - Real.sin t • v)
    (Av : A v = Real.sin t • u + Real.cos t • v)
    (Az : ∀ z, ⟪u, z⟫_ℝ = 0 → ⟪v, z⟫_ℝ = 0 → A z = z) :
    let a := firstEdge u
    let b := firstEdge v
    let E := albertProduct a * albertProduct b - albertProduct b * albertProduct a
    (∀ d, exp (t • E) (albertDiag d) = albertDiag d) ∧
      ∀ x, exp (t • E) (firstEdge x) = firstEdge (A x) := by
  intro a b E
  let s := albertAtom 0 + albertAtom 1
  let f := exp (t • E)
  have ds (d : Diag 3) (z : EuclideanSpace ℝ (Fin 8)) :
      firstEdge z * albertDiag d = ((d 0 + d 1) / 2) • firstEdge z :=
    (mul_comm _ _).trans (albertDiag_mul_edge _ _ _ _)
  have ps (z : EuclideanSpace ℝ (Fin 8)) : firstEdge z * s = firstEdge z := by
    simp only [s, mul_add, albertAtom, ds]
    norm_num
    <;> module
  have prod (x y : EuclideanSpace ℝ (Fin 8)) : firstEdge x * firstEdge y = ⟪x, y⟫_ℝ • s := by
    change albertEdge 0 1 _ * albertEdge 0 1 _ = _
    rw [albertEdge_mul_same _ _ (by decide), ← octEuclidean_inner, octEuclidean.apply_symm_apply,
      octEuclidean.apply_symm_apply]
  have ez (x : EuclideanSpace ℝ (Fin 8)) :
      E (firstEdge x) = ⟪v, x⟫_ℝ • a - ⟪u, x⟫_ℝ • b := by
    change firstEdge u * (firstEdge v * firstEdge x) -
      firstEdge v * (firstEdge u * firstEdge x) = _
    rw [prod, prod, mul_smul_comm, mul_smul_comm, ps, ps]
  have uu : ⟪u, u⟫_ℝ = 1 := by rw [real_inner_self_eq_norm_sq, hu, one_pow]
  have vv : ⟪v, v⟫_ℝ = 1 := by rw [real_inner_self_eq_norm_sq, hv, one_pow]
  have vu : ⟪v, u⟫_ℝ = 0 := (real_inner_comm _ _).trans huv
  have ea : E a = -b := by simpa [uu, vu] using ez u
  have eb : E b = a := by simpa [vv, huv] using ez v
  have fa : f a = firstEdge (A u) := by
    rw [Au, map_sub, map_smul, map_smul]
    simpa [f, sub_eq_add_neg] using albertFlow_plane E a (-b) ea (by rw [map_neg, eb]) t
  have fb : f b = firstEdge (A v) := by
    rw [Av, map_add, map_smul, map_smul]
    simpa [f, add_comm] using albertFlow_plane E b a eb ea t
  constructor
  · intro d
    apply albertFlow_fixed
    change firstEdge u * (firstEdge v * albertDiag d) -
      firstEdge v * (firstEdge u * albertDiag d) = 0
    rw [ds, ds, mul_smul_comm, mul_smul_comm, mul_comm (firstEdge v), sub_self]
  · intro x
    let l := ⟪u, x⟫_ℝ
    let k := ⟪v, x⟫_ℝ
    let z := x - l • u - k • v
    have uz : ⟪u, z⟫_ℝ = 0 := by simp [z, l, inner_sub_right, real_inner_smul_right, uu, huv]
    have vz : ⟪v, z⟫_ℝ = 0 := by simp [z, k, inner_sub_right, real_inner_smul_right, vv, vu]
    have hz : E (firstEdge z) = 0 := by simp [ez, uz, vz]
    have fz : f (firstEdge z) = firstEdge (A z) :=
      (albertFlow_fixed E hz t).trans (congrArg firstEdge (Az z uz vz).symm)
    have decomp : x = z + l • u + k • v := by dsimp [z]; abel
    change f (firstEdge x) = firstEdge (A x)
    rw [decomp]
    simp only [map_add, map_smul, fz, show f (firstEdge u) = _ from fa,
      show f (firstEdge v) = _ from fb]

/-- Lifting all positive-determinant transformations and excluding octonion conjugation
forces every frame stabilizer to act on the first edge with determinant one. -/
theorem firstEdge_orientation (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ a b, g (a * b) = g a * g b)
    (hfix : ∀ v, g (albertDiag v) = albertDiag v)
    (hlift : ∀ A : EuclideanSpace ℝ (Fin 8) ≃ₗᵢ[ℝ] EuclideanSpace ℝ (Fin 8),
      LinearMap.det A.toLinearMap = 1 → ∃ f : Albert ≃ₗ[ℝ] Albert,
        (∀ x y, f (x * y) = f x * f y) ∧ (∀ d, f (albertDiag d) = albertDiag d) ∧
        ∀ x, f (firstEdge x) = firstEdge (A x)) :
    LinearMap.det (edgeIsometry g hg hfix).toLinearMap = 1 := by
  let A := edgeIsometry g hg hfix
  change LinearMap.det A.toLinearMap = 1
  by_contra neg
  obtain ⟨l, _, _, _, hd⟩ := Submodule.exists_nonzero_reflection_word A
  have neg' : LinearMap.det A.toLinearMap = -1 := by
    rw [hd, neg_one_pow_eq_ite] at neg ⊢
    split_ifs at neg ⊢ <;> simp_all
  let K := A.symm.trans octConjugation
  have hs : LinearMap.det A.symm.toLinearMap = -1 := by
    have h := LinearEquiv.det_symm_mul_det A.toLinearEquiv
    change LinearMap.det A.symm.toLinearMap * LinearMap.det A.toLinearMap = 1 at h
    rw [neg'] at h
    linarith
  have hk : LinearMap.det K.toLinearMap = 1 := by
    change LinearMap.det (octConjugation.toLinearMap * A.symm.toLinearMap) = 1
    rw [map_mul, octConjugation_det, hs]; norm_num
  obtain ⟨f, hf, hdiag, hA⟩ := hlift K hk
  let k := g.trans f
  apply albertFrame_not_conj k (fun x y ↦ (congrArg f (hg x y)).trans (hf _ _))
    (fun d ↦ (congrArg f (hfix d)).trans (hdiag d))
  intro c
  have e : g (albertEdge 0 1 c) = firstEdge (A (octEuclidean c)) := by
    rw [edgeIsometry_apply g hg hfix, firstEdge_apply]
    exact albertAut_edge g hg hfix 0 1 (by decide) c
  have eq : f (g (albertEdge 0 1 c)) = albertEdge 0 1 (star c) := by
    rw [e, hA, show K (A (octEuclidean c)) = octConjugation (octEuclidean c) by simp [K],
      octConjugation_apply, firstEdge_apply]
  change (f (g (albertEdge 0 1 c))).val 0 1 = _
  rw [eq, albertEdge_entry 0 1 (by decide)]

end AlmostIdempotent.N2
