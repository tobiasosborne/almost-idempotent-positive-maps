/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.JordanRequirements
public import AlmostIdempotent.Resets.Albert.DiagonalNorm
public import AlmostIdempotent.Resets.AlbertRotations.Flow
import AlmostIdempotent.Resets.AlbertRotations.Lift
import AlmostIdempotent.Resets.AlbertRotations.Sign

/-!
# Bounded generation of the Albert automorphism group (t2-albert-reset-structural 1–4)

The factors are ordered exponentials of individual inner derivations.

## Implementation notes

Transport the frame first, then lift pairs of hyperplane reflections on the first
edge and correct the common sign on the remaining edges. Diagonalization uses the
first variation of a weighted trace at its maximum on the compact orbit.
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

/-- The rotation exponential can be computed with the canonical continuous product. -/
theorem Rotation.equiv_apply (m : Product Albert) (hm : ∀ a b, m a b = a * b) (r : Rotation)
    (x : Albert) : r.equiv m x = NormedSpace.exp (r.angle • (albertProduct r.a * albertProduct r.b -
      albertProduct r.b * albertProduct r.a)) x := by
  let := albertFinite
  have e : LinearMap.toContinuousLinearMap (m r.a * m r.b - m r.b * m r.a) =
      albertProduct r.a * albertProduct r.b - albertProduct r.b * albertProduct r.a := by
    ext z : 1
    change m r.a (m r.b z) - m r.b (m r.a z) =
      albertProduct r.a (albertProduct r.b z) - albertProduct r.b (albertProduct r.a z)
    simp only [hm, albertProduct_apply]
  change NormedSpace.exp (r.angle • LinearMap.toContinuousLinearMap
    (m r.a * m r.b - m r.b * m r.a)) x = _
  rw [e]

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

/-- One elementary rotation realizes its own linear equivalence at its declared cost. -/
private theorem HasRotationWord.single (m : Product Albert) (r : Rotation) {c : ℝ}
    (hc : |r.angle| * ‖r.a‖ * ‖r.b‖ ≤ c) : HasRotationWord m (r.equiv m) c := by
  refine ⟨[r], by simpa using hc, fun x ↦ ?_⟩
  change (r.op m * 1) x = r.equiv m x
  simpa only [mul_one] using (show r.op m x = r.equiv m x from rfl)

/-- Concatenation of words composes their actions and adds their costs. -/
private theorem HasRotationWord.trans {m : Product Albert} {f g : Albert ≃ₗ[ℝ] Albert} {c d : ℝ}
    (hf : HasRotationWord m f c) (hg : HasRotationWord m g d) :
    HasRotationWord m (f.trans g) (d + c) := by
  obtain ⟨L, hL, hl⟩ := hf
  obtain ⟨R, hR, hr⟩ := hg
  refine ⟨R ++ L, by simpa using add_le_add hR hL, fun x ↦ ?_⟩
  simp only [List.map_append, List.prod_append]
  exact (congrArg (R.map (Rotation.op m)).prod (hl x)).trans (hr (f x))

/-- Enlarging the cost bound keeps a realization by a word. -/
private theorem HasRotationWord.mono {m : Product Albert} {g : Albert ≃ₗ[ℝ] Albert} {c d : ℝ}
    (h : HasRotationWord m g c) (hcd : c ≤ d) : HasRotationWord m g d := by
  obtain ⟨L, hL, hl⟩ := h
  exact ⟨L, hL.trans hcd, hl⟩

/-- The empty word realizes the identity at cost zero. -/
private theorem HasRotationWord.refl (m : Product Albert) :
    HasRotationWord m (LinearEquiv.refl ℝ Albert) 0 :=
  ⟨[], by simp, fun x ↦ by simp⟩

/-- A rotation acts by the exponential of any operator given by its commutator formula. -/
private theorem Rotation.mk_equiv_apply (m : Product Albert) (hm : ∀ x y, m x y = x * y)
    (a b : Albert) (t : ℝ) (E : Albert →L[ℝ] Albert)
    (hE : ∀ y, E y = a * (b * y) - b * (a * y)) (x : Albert) :
    (Rotation.mk a b t).equiv m x = NormedSpace.exp (t • E) x := by
  have e : albertProduct a * albertProduct b - albertProduct b * albertProduct a = E := by
    ext y : 1
    rw [hE]
    simp
  rw [Rotation.equiv_apply m hm, ← e]

/-- The rotation of the principal pair `i, j` along the edge direction `c`
(t2-albert-reset-structural 2). -/
private noncomputable def pairRotation (i j : Fin 3) (c : Octonion) (t : ℝ) : Rotation :=
  ⟨albertAtom i - albertAtom j, albertEdge i j c, t⟩

/-- The generator of a principal-pair rotation, by the commutator formula. -/
private theorem pairGen_apply (i j : Fin 3) (c : Octonion) (y : Albert) :
    (albertProduct (albertAtom i - albertAtom j) * albertProduct (albertEdge i j c) -
      albertProduct (albertEdge i j c) * albertProduct (albertAtom i - albertAtom j)) y =
    (albertAtom i - albertAtom j) * (albertEdge i j c * y) -
      albertEdge i j c * ((albertAtom i - albertAtom j) * y) := by
  simp [sub_mul, mul_sub]

/-- A principal-pair rotation acts by the exponential of its generator. -/
private theorem pairRotation_apply (m : Product Albert) (hm : ∀ x y, m x y = x * y)
    (i j : Fin 3) (c : Octonion) (t : ℝ) (x : Albert) :
    (pairRotation i j c t).equiv m x = NormedSpace.exp (t •
      (albertProduct (albertAtom i - albertAtom j) * albertProduct (albertEdge i j c) -
        albertProduct (albertEdge i j c) * albertProduct (albertAtom i - albertAtom j))) x :=
  Rotation.mk_equiv_apply m hm _ _ t _ (pairGen_apply i j c) x

/-- Principal-pair rotations at opposite angles cancel. -/
private theorem pairRotation_cancel (m : Product Albert) (hm : ∀ x y, m x y = x * y)
    (i j : Fin 3) (c : Octonion) (t : ℝ) (x : Albert) :
    (pairRotation i j c t).equiv m ((pairRotation i j c (-t)).equiv m x) = x := by
  rw [pairRotation_apply m hm, pairRotation_apply m hm]
  exact albertFlow_cancel _ t x

/-- A principal-pair rotation with a unit edge costs the absolute value of its angle. -/
private theorem pairRotation_word (m : Product Albert) {i j : Fin 3} (hij : i ≠ j)
    {c : Octonion} (hc : c.normSq = 1) {t C : ℝ} (ht : |t| ≤ C) :
    HasRotationWord m ((pairRotation i j c t).equiv m) C := by
  obtain ⟨h₁, h₂⟩ := albertPair_norm i j hij c hc
  refine HasRotationWord.single m _ ?_
  simp only [pairRotation, h₁, h₂, mul_one]
  exact ht

/-- A principal-pair rotation fixes the frame member outside its block. -/
private theorem pairRotation_fixed (m : Product Albert) (hm : ∀ x y, m x y = x * y)
    (i j k : Fin 3) (hik : i ≠ k) (hjk : j ≠ k) (c : Octonion) (t : ℝ) :
    (pairRotation i j c t).equiv m (albertAtom k) = albertAtom k := by
  rw [pairRotation_apply m hm]
  exact albertPair_fixed i j k hik hjk c t

/-- The diagonal real trace is invariant under every automorphism, in diagonal coordinates. -/
private theorem albertEntries_trace (g : Albert ≃ₗ[ℝ] Albert)
    (hg : ∀ x y, g (x * y) = g x * g y) (x : Albert) :
    ∑ l, albertEntries (g x) l = ∑ l, albertEntries x l :=
  albertTrace g hg x

/-- A frame member has diagonal real trace one. -/
private theorem albertAtom_trace (i : Fin 3) : ∑ l, albertEntries (albertAtom i) l = 1 := by
  have h (l : Fin 3) : albertEntries (albertAtom i) l = if l = i then 1 else 0 := by
    change ((albertAtom i).val l l).fst.re = _
    rw [albertAtom_val]
    by_cases hl : l = i
    · subst l; simp
    · simp [Ne.symm hl, hl]
  simp only [h]
  simp

/-- The image of a frame member under an automorphism is a trace-one idempotent. -/
private theorem albertAut_atom (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ x y, g (x * y) = g x * g y)
    (i : Fin 3) : g (albertAtom i) * g (albertAtom i) = g (albertAtom i) ∧
      ∑ l, albertEntries (g (albertAtom i)) l = 1 := by
  refine ⟨?_, (albertEntries_trace g hg _).trans (albertAtom_trace i)⟩
  rw [← hg, albertAtom_mul]
  simp

/-- Transport the first frame member to a trace-one idempotent by clearing its last two
rows with principal-pair rotations (t2-albert-reset-structural 2.1). -/
private theorem transportFirst (m : Product Albert) (hm : ∀ x y, m x y = x * y)
    (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ x y, g (x * y) = g x * g y) :
    ∃ f : Albert ≃ₗ[ℝ] Albert, (∀ x y, f (x * y) = f x * f y) ∧
      f (albertAtom 0) = g (albertAtom 0) ∧ HasRotationWord m f (2 * Real.pi) := by
  obtain ⟨hp, hpt⟩ := albertAut_atom g hg 0
  -- ⟨2⟩1 with the pair (0, 2): a rotation clears row and column 2.
  obtain ⟨c₁, t₁, hc₁, ht₁, h₁⟩ :=
    albertCompress_transport hp hpt 0 2 1 (by decide) (by decide) (by decide)
  rw [← pairRotation_apply m hm 0 2 c₁ t₁] at h₁
  have hs := Rotation.equiv_mul m hm (pairRotation 0 2 c₁ (-t₁))
  obtain ⟨p₁, hp₁_def⟩ :
      ∃ p₁, (pairRotation 0 2 c₁ (-t₁)).equiv m (g (albertAtom 0)) = p₁ := ⟨_, rfl⟩
  have hp₁ : p₁ * p₁ = p₁ := by rw [← hp₁_def, ← hs, hp]
  have hp₁t : ∑ l, albertEntries p₁ l = 1 := by rw [← hp₁_def, albertEntries_trace _ hs, hpt]
  have comp : albertCompress 1 p₁ =
      (albertEntries (g (albertAtom 0)) 0 + albertEntries (g (albertAtom 0)) 2) •
        albertAtom 0 := by
    rw [← hp₁_def, ← albertCompress_map _ hs (pairRotation_fixed m hm 0 2 1 (by decide)
      (by decide) c₁ (-t₁)), ← h₁, map_smul]
    congr 1
    simpa only [neg_neg] using pairRotation_cancel m hm 0 2 c₁ (-t₁) (albertAtom 0)
  have z₂ : albertEntries p₁ 2 = 0 := by
    have e := congrArg (fun x : Albert ↦ (x.val 2 2).fst.re) comp
    change (p₁.val 2 2).fst.re = 0
    simpa [albertCompress_val, albertAtom_val, Matrix.single_apply] using e
  -- ⟨2⟩1 with the pair (0, 1): the cleared idempotent is a rotated first atom.
  obtain ⟨c₂, t₂, hc₂, ht₂, h₂⟩ :=
    albertCompress_transport hp₁ hp₁t 0 1 2 (by decide) (by decide) (by decide)
  have one : albertEntries p₁ 0 + albertEntries p₁ 1 = 1 := by
    rw [Fin.sum_univ_three, z₂, add_zero] at hp₁t
    exact hp₁t
  rw [one, one_smul, albertCompress_eq_self hp₁ z₂, ← pairRotation_apply m hm 0 1 c₂ t₂] at h₂
  refine ⟨((pairRotation 0 1 c₂ t₂).equiv m).trans ((pairRotation 0 2 c₁ t₁).equiv m),
    fun x y ↦ ?_, ?_, ?_⟩
  · simp only [LinearEquiv.trans_apply, Rotation.equiv_mul m hm]
  · rw [LinearEquiv.trans_apply, h₂, ← hp₁_def, pairRotation_cancel m hm]
  · simpa only [two_mul] using
      (pairRotation_word m (by decide) hc₂ ht₂).trans (pairRotation_word m (by decide) hc₁ ht₁)

/-- After fixing the first atom, transport the second within the complementary principal
block by one rotation (t2-albert-reset-structural 2.2). -/
private theorem transportSecond (m : Product Albert) (hm : ∀ x y, m x y = x * y)
    (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ x y, g (x * y) = g x * g y)
    (h₀ : g (albertAtom 0) = albertAtom 0) :
    ∃ f : Albert ≃ₗ[ℝ] Albert, (∀ x y, f (x * y) = f x * f y) ∧
      f (albertAtom 0) = albertAtom 0 ∧ f (albertAtom 1) = g (albertAtom 1) ∧
      HasRotationWord m f Real.pi := by
  obtain ⟨hp, hpt⟩ := albertAut_atom g hg 1
  -- ⟨2⟩2: the image of the second atom is orthogonal to the first, so its row 0 vanishes.
  have z₀ : albertEntries (g (albertAtom 1)) 0 = 0 := by
    have h := hg (albertAtom 0) (albertAtom 1)
    rw [albertAtom_mul, show (if (0 : Fin 3) = 1 then albertAtom 0 else 0) = 0 by simp,
      map_zero, h₀] at h
    have e : (albertAtom 0 * g (albertAtom 1)).val 0 0 =
        (((Pi.single 0 1 : Diag 3) 0 + (Pi.single 0 1 : Diag 3) 0) / 2) •
          (g (albertAtom 1)).val 0 0 :=
      albertDiag_mul_val _ _ 0 0
    rw [← h] at e
    have e' : (g (albertAtom 1)).val 0 0 = 0 := by simpa using e.symm
    change ((g (albertAtom 1)).val 0 0).fst.re = 0
    rw [e']
    rfl
  obtain ⟨c, t, hc, ht, h⟩ :=
    albertCompress_transport hp hpt 1 2 0 (by decide) (by decide) (by decide)
  have one : albertEntries (g (albertAtom 1)) 1 + albertEntries (g (albertAtom 1)) 2 = 1 := by
    rw [Fin.sum_univ_three, z₀, zero_add] at hpt
    exact hpt
  rw [one, one_smul, albertCompress_eq_self hp z₀, ← pairRotation_apply m hm 1 2 c t] at h
  exact ⟨(pairRotation 1 2 c t).equiv m, Rotation.equiv_mul m hm _,
    pairRotation_fixed m hm 1 2 0 (by decide) (by decide) c t, h,
    pairRotation_word m (by decide) hc ht⟩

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

/-- A word of reflection pairs on the first edge is lifted, one plane rotation per
pair, to a frame-fixing automorphism of cost at most pi per pair
(t2-albert-reset-structural 3.1). -/
private theorem firstEdge_pairWord (m : Product Albert) (hm : ∀ x y, m x y = x * y)
    (L : List (EuclideanSpace ℝ (Fin 8) × EuclideanSpace ℝ (Fin 8)))
    (hL : ∀ p ∈ L, p.1 ≠ 0 ∧ p.2 ≠ 0) :
    ∃ f : Albert ≃ₗ[ℝ] Albert, (∀ x y, f (x * y) = f x * f y) ∧
      (∀ d, f (albertDiag d) = albertDiag d) ∧
      (∀ x, f (firstEdge x) = firstEdge ((L.map fun p ↦
        (ℝ ∙ p.1)ᗮ.reflection * (ℝ ∙ p.2)ᗮ.reflection).prod x)) ∧
      HasRotationWord m f (Real.pi * L.length) := by
  induction L with
  | nil =>
    exact ⟨LinearEquiv.refl ℝ Albert, fun _ _ ↦ rfl, fun _ ↦ rfl, fun _ ↦ rfl,
      (HasRotationWord.refl m).mono (by simp)⟩
  | cons q L ih =>
    obtain ⟨f, hf, hd, he, hw⟩ := ih fun p hp ↦ hL p (List.mem_cons_of_mem _ hp)
    obtain ⟨ha, hb⟩ := hL q List.mem_cons_self
    have len : Real.pi + Real.pi * (L.length : ℝ) = Real.pi * ((q :: L).length : ℕ) := by
      simp only [List.length_cons, Nat.cast_add, Nat.cast_one]
      ring
    rcases Submodule.reflection_pair_principal ha hb with
      hA | ⟨u, v, t, hu, hv, huv, ht, Au, Av, Az⟩
    · refine ⟨f, hf, hd, fun x ↦ ?_, hw.mono (by linarith [Real.pi_pos])⟩
      simp only [List.map_cons, List.prod_cons, hA, one_mul, he]
    · have hE (y : Albert) : (albertProduct (firstEdge u) * albertProduct (firstEdge v) -
          albertProduct (firstEdge v) * albertProduct (firstEdge u)) y =
          firstEdge u * (firstEdge v * y) - firstEdge v * (firstEdge u * y) := by
        simp
      obtain ⟨rd, re⟩ := firstEdge_lift _ hu hv huv Au Av Az _ hE
      have hr : HasRotationWord m ((Rotation.mk (firstEdge u) (firstEdge v) t).equiv m)
          Real.pi := by
        refine HasRotationWord.single m _ ?_
        simp only [firstEdge_norm hu, firstEdge_norm hv, mul_one]
        exact ht
      have app (x : Albert) := Rotation.mk_equiv_apply m hm _ _ t _ hE x
      refine ⟨f.trans ((Rotation.mk (firstEdge u) (firstEdge v) t).equiv m), fun x y ↦ ?_,
        fun d ↦ ?_, fun x ↦ ?_, (hw.trans hr).mono len.le⟩
      · simp only [LinearEquiv.trans_apply, hf, Rotation.equiv_mul m hm]
      · rw [LinearEquiv.trans_apply, hd, app]
        exact rd d
      · rw [LinearEquiv.trans_apply, he, app, re]
        simp only [List.map_cons, List.prod_cons, LinearIsometryEquiv.coe_mul,
          Function.comp_apply]

/-- Every orientation-preserving isometry of the first edge is induced by a frame-fixing
automorphism of cost at most four pi (t2-albert-reset-structural 3.1). -/
private theorem firstEdge_liftWord (m : Product Albert) (hm : ∀ x y, m x y = x * y)
    (A : EuclideanSpace ℝ (Fin 8) ≃ₗᵢ[ℝ] EuclideanSpace ℝ (Fin 8))
    (hA : LinearMap.det A.toLinearMap = 1) :
    ∃ f : Albert ≃ₗ[ℝ] Albert, (∀ x y, f (x * y) = f x * f y) ∧
      (∀ d, f (albertDiag d) = albertDiag d) ∧ (∀ x, f (firstEdge x) = firstEdge (A x)) ∧
      HasRotationWord m f (4 * Real.pi) := by
  obtain ⟨L, hlen, hL, rfl⟩ := Submodule.exists_paired_reflection_word A hA
  obtain ⟨f, hf, hd, he, hw⟩ := firstEdge_pairWord m hm L hL
  rw [finrank_euclideanSpace_fin] at hlen
  have h4 : (L.length : ℝ) ≤ 4 := by exact_mod_cast (by omega : L.length ≤ 4)
  exact ⟨f, hf, hd, he, hw.mono (by nlinarith [Real.pi_pos])⟩

/-- A frame-fixing automorphism that is the identity on the first edge is the identity or
the full turn of the first pair, hence costs at most two pi
(t2-albert-reset-structural 3.4). -/
private theorem frameSign (m : Product Albert) (hm : ∀ x y, m x y = x * y)
    (k : Albert ≃ₗ[ℝ] Albert) (hk : ∀ x y, k (x * y) = k x * k y)
    (hkd : ∀ v, k (albertDiag v) = albertDiag v) (h₁ : ∀ c, edgeAction k 0 1 c = c) :
    HasRotationWord m k (2 * Real.pi) := by
  obtain ⟨r, hr, h₁₂, h₀₂⟩ := albertFrame_kernel k hk hkd h₁
  have edge (i j : Fin 3) (hij : i ≠ j) (c : Octonion) :
      k (albertEdge i j c) = albertEdge i j (edgeAction k i j c) :=
    albertAut_edge k hk hkd i j hij c
  have sgn (i j : Fin 3) (hij : i ≠ j) (c : Octonion) (h : edgeAction k i j c = r • c) :
      k (albertEdge i j c) = r • albertEdge i j c := by
    rw [edge i j hij, h]
    exact (albertEdgeMap i j).map_smul r c
  rcases hr with rfl | rfl
  · have eq : k = LinearEquiv.refl ℝ Albert := by
      refine albertEdge_ext _ _ hkd (fun c ↦ ?_) (fun c ↦ ?_) (fun c ↦ ?_)
      · rw [edge 0 1 (by decide), h₁]
        rfl
      · rw [sgn 1 2 (by decide) c (h₁₂ c), one_smul]
        rfl
      · rw [sgn 0 2 (by decide) c (h₀₂ c), one_smul]
        rfl
    rw [eq]
    exact (HasRotationWord.refl m).mono (by positivity)
  · have hc : (1 : Octonion).normSq = 1 := by simp [Octonion.normSq]
    obtain ⟨fa, fe₁, fe₁₂, fe₀₂⟩ := albertFullTurn _ (pairGen_apply 0 1 1)
    have ht := pairRotation_apply m hm 0 1 1 (2 * Real.pi)
    have eq : k = (pairRotation 0 1 1 (2 * Real.pi)).equiv m := by
      refine albertEdge_ext _ _ (fun v ↦ ?_) (fun c ↦ ?_) (fun c ↦ ?_) (fun c ↦ ?_)
      · rw [hkd]
        refine (albertAut_frame_ext _ (LinearEquiv.refl ℝ Albert)
          (albertAut_one _ (Rotation.equiv_mul m hm _)) ?_ ?_ v).symm
        · rw [ht]; exact fa 0
        · rw [ht]; exact fa 1
      · rw [edge 0 1 (by decide), h₁, ht, fe₁]
      · rw [sgn 1 2 (by decide) c (h₁₂ c), ht, fe₁₂, neg_one_smul]
      · rw [sgn 0 2 (by decide) c (h₀₂ c), ht, fe₀₂, neg_one_smul]
    rw [eq]
    exact pairRotation_word m (by decide) hc (by rw [abs_of_pos (by positivity)])

/-- Lift the orthogonal action on the first edge at cost four pi, then remove the
common sign on the other two edges by a full turn (t2-albert-reset-structural 3). -/
private theorem frameStabilizer (m : Product Albert) (hm : ∀ x y, m x y = x * y)
    (g : Albert ≃ₗ[ℝ] Albert) (hg : ∀ x y, g (x * y) = g x * g y)
    (hfix : ∀ v, g (albertDiag v) = albertDiag v) : HasRotationWord m g (6 * Real.pi) := by
  -- ⟨2⟩3: the first-edge action has determinant one.
  have hdet : LinearMap.det (edgeIsometry g hg hfix).toLinearMap = 1 :=
    firstEdge_orientation g hg hfix fun B hB ↦
      let ⟨f, hf, hd, he, _⟩ := firstEdge_liftWord m hm B hB
      ⟨f, hf, hd, he⟩
  -- ⟨2⟩1: implement it at cost four pi.
  obtain ⟨f, hf, hd, he, hw⟩ := firstEdge_liftWord m hm _ hdet
  have hk (x y : Albert) : (g.trans f.symm) (x * y) = (g.trans f.symm) x * (g.trans f.symm) y := by
    apply f.injective
    simp [hf, hg]
  have hkd (v : Diag 3) : (g.trans f.symm) (albertDiag v) = albertDiag v := by
    rw [LinearEquiv.trans_apply, hfix, f.symm_apply_eq, hd]
  have hk₁ (c : Octonion) : edgeAction (g.trans f.symm) 0 1 c = c := by
    have e : g (albertEdge 0 1 c) = firstEdge (edgeIsometry g hg hfix (octEuclidean c)) := by
      rw [edgeIsometry_apply g hg hfix, firstEdge_apply]
      exact albertAut_edge g hg hfix 0 1 (by decide) c
    change (f.symm (g (albertEdge 0 1 c))).val 0 1 = c
    rw [e, ← he, f.symm_apply_apply, firstEdge_apply, albertEdge_entry 0 1 (by decide)]
  -- ⟨2⟩4: the remaining common sign costs two pi.
  have h := (frameSign m hm _ hk hkd hk₁).trans hw
  have eq : (g.trans f.symm).trans f = g := by ext x : 1; simp
  rwa [eq, show 4 * Real.pi + 2 * Real.pi = 6 * Real.pi by ring] at h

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
