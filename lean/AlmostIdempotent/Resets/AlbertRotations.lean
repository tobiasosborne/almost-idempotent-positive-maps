/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.JordanRequirements
public import AlmostIdempotent.Resets.Albert.DiagonalNorm
public import AlmostIdempotent.Resets.AlbertRotations.Flow

/-!
# Bounded generation of the Albert automorphism group (t2-albert-reset-structural 1–4)

The factors are ordered exponentials of individual inner derivations.
-/

@[expose] public section

namespace AlmostIdempotent.N2

/-- An elementary rotation and its signed angle (t2-albert-reset-structural 2). -/
structure Rotation where
  /-- First multiplier input. -/
  a : Albert
  /-- Second multiplier input. -/
  b : Albert
  /-- Time of the exponential. -/
  angle : ℝ

/-- Endomorphism obtained by exponentiating a single commutator (t2-albert-reset-structural 2). -/
noncomputable def Rotation.op (m : Product Albert) (r : Rotation) : Albert →L[ℝ] Albert :=
  letI := albertFinite
  NormedSpace.exp (r.angle • LinearMap.toContinuousLinearMap (m r.a * m r.b - m r.b * m r.a))

/-- The automorphism induced by a single rotation, with the opposite-time inverse. -/
noncomputable def Rotation.equiv (m : Product Albert) (r : Rotation) : Albert ≃ₗ[ℝ] Albert :=
  let := albertFinite
  albertFlowEquiv (LinearMap.toContinuousLinearMap (m r.a * m r.b - m r.b * m r.a)) r.angle

/-- Each commutator exponential preserves the Jordan product. -/
theorem Rotation.equiv_mul (m : Product Albert) (hm : ∀ x y, m x y = x * y) (r : Rotation)
    (x y : Albert) : r.equiv m (x * y) = r.equiv m x * r.equiv m y := by
  let := albertFinite
  let E := LinearMap.toContinuousLinearMap (m r.a * m r.b - m r.b * m r.a)
  apply albertFlow_mul E _ r.angle
  intro u v
  change m r.a (m r.b (u * v)) - m r.b (m r.a (u * v)) =
    (m r.a (m r.b u) - m r.b (m r.a u)) * v + u * (m r.a (m r.b v) - m r.b (m r.a v))
  simpa only [hm] using albertCommutator_leibniz r.a r.b u v

/-- Realization by a word with the specified total cost. Composition is read from the right. -/
private def HasRotationWord (m : Product Albert) (g : Albert ≃ₗ[ℝ] Albert) (c : ℝ) :=
  ∃ L : List Rotation, (L.map (fun r ↦ |r.angle| * ‖r.a‖ * ‖r.b‖)).sum ≤ c ∧
    ∀ x, (L.map (Rotation.op m)).prod x = g x

/-- Concatenation of words composes their actions and adds their costs. -/
private theorem HasRotationWord.trans {m : Product Albert} {f g : Albert ≃ₗ[ℝ] Albert} {c d : ℝ}
    (hf : HasRotationWord m f c) (hg : HasRotationWord m g d) :
    HasRotationWord m (f.trans g) (d + c) := by
  obtain ⟨L, hL, hl⟩ := hf
  obtain ⟨R, hR, hr⟩ := hg
  refine ⟨R ++ L, by simpa using add_le_add hR hL, fun x ↦ ?_⟩
  simp only [List.map_append, List.prod_append]
  exact (congrArg (R.map (Rotation.op m)).prod (hl x)).trans (hr (f x))

/-- Transport the first frame member to a trace-one idempotent by clearing its last two
rows with principal-pair rotations (t2-albert-reset-structural 2.1). -/
private theorem transportFirst (m : Product Albert) (hm : ∀ x y, m x y = x * y)
    (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ x y, g (x * y) = g x * g y) :
    ∃ f : Albert ≃ₗ[ℝ] Albert, (∀ x y, f (x * y) = f x * f y) ∧
      f (albertAtom 0) = g (albertAtom 0) ∧ HasRotationWord m f (2 * Real.pi) := by
  sorry

/-- After fixing the first atom, transport the second within the complementary principal
block by one rotation (t2-albert-reset-structural 2.2). -/
private theorem transportSecond (m : Product Albert) (hm : ∀ x y, m x y = x * y)
    (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ x y, g (x * y) = g x * g y)
    (h₀ : g (albertAtom 0) = albertAtom 0) :
    ∃ f : Albert ≃ₗ[ℝ] Albert, (∀ x y, f (x * y) = f x * f y) ∧
      f (albertAtom 0) = albertAtom 0 ∧ f (albertAtom 1) = g (albertAtom 1) ∧
      HasRotationWord m f Real.pi := by
  sorry

/-- Transport the diagonal frame to its specified image using three principal-pair
rotations (t2-albert-reset-structural 2.1–2.2). -/
private theorem frameTransport (m : Product Albert) (hm : ∀ x y, m x y = x * y)
    (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ x y, g (x * y) = g x * g y) :
    ∃ f : Albert ≃ₗ[ℝ] Albert, (∀ x y, f (x * y) = f x * f y) ∧
      (∀ v, f (albertDiag v) = g (albertDiag v)) ∧ HasRotationWord m f (3 * Real.pi) := by
  obtain ⟨f, hf, h₀, hw⟩ := transportFirst m hm g hg
  let k := g.trans f.symm
  have hk (x y : Albert) : k (x * y) = k x * k y := by
    apply f.injective
    simp [k, hf, hg]
  have k₀ : k (albertAtom 0) = albertAtom 0 := by
    change f.symm (g (albertAtom 0)) = _
    rw [← h₀, f.symm_apply_apply]
  obtain ⟨h, hh, hh₀, hh₁, hw'⟩ := transportSecond m hm k hk k₀
  let q := h.trans f
  have hq (x y : Albert) : q (x * y) = q x * q y :=
    (congrArg f (hh x y)).trans (hf _ _)
  refine ⟨q, hq, albertAut_frame_ext q g ((albertAut_one q hq).trans (albertAut_one g hg).symm)
    ((congrArg f hh₀).trans h₀) ?_, ?_⟩
  · exact (congrArg f hh₁).trans (f.apply_symm_apply _)
  · simpa only [show 2 * Real.pi + Real.pi = 3 * Real.pi by ring] using hw'.trans hw

/-- Lift the orthogonal action on the first edge at cost four pi, then remove the
common sign on the other two edges by a full turn (t2-albert-reset-structural 3). -/
private theorem frameStabilizer (m : Product Albert) (hm : ∀ x y, m x y = x * y)
    (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ x y, g (x * y) = g x * g y)
    (hfix : ∀ v, g (albertDiag v) = albertDiag v) : HasRotationWord m g (6 * Real.pi) := by
  sorry

/-- Frame reduction followed by the stabilizer rotations (t2-albert-reset-structural 2–3). -/
theorem albertRotations (m : Product Albert) (hm : ∀ x y, m x y = x * y)
    (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ x y, g (x * y) = g x * g y) :
    ∃ L : List Rotation, (L.map (fun r ↦ |r.angle| * ‖r.a‖ * ‖r.b‖)).sum ≤ 9 * Real.pi ∧
      ∀ x, (L.map (Rotation.op m)).prod x = g x := by
  obtain ⟨f, hf, he, hword⟩ := frameTransport m hm g hg
  let k := g.trans f.symm
  have hk (x y : Albert) : k (x * y) = k x * k y := by
    apply f.injective
    simp [k, hf, hg]
  have hfix (v : Diag 3) : k (albertDiag v) = albertDiag v := by
    change f.symm (g (albertDiag v)) = _
    rw [← he, f.symm_apply_apply]
  have h := (frameStabilizer m hm k hk hfix).trans hword
  have eq : k.trans f = g := by ext x : 1; simp [k]
  rwa [eq, show 3 * Real.pi + 6 * Real.pi = 9 * Real.pi by ring] at h

/-- Diagonalization by the Albert automorphism group (t2-albert-reset-structural 4). -/
theorem diagonalizeAlbert (x : Albert) : ∃ g : Albert ≃ₗ[ℝ] Albert,
    (∀ y z, g (y * z) = g y * g z) ∧ ∀ i j, i ≠ j → (g x).val i j = 0 := by
  let f : Albert →ₗ[ℝ] ℝ :=
    ((LinearMap.proj 1 : Diag 3 →ₗ[ℝ] ℝ) + (2 : ℝ) • LinearMap.proj 2).comp albertEntries
  obtain ⟨g, hg, hs⟩ := albertAut_stationary f x
  exact ⟨g, hg, albert_stationary_diagonal (g x) hs⟩

end AlmostIdempotent.N2
