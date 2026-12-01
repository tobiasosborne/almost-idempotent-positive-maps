/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.CoordinateAverage.CellMap
public import AlmostIdempotent.Resets.CoordinateAverage.OrbitExpansion
public import Mathlib.Analysis.Convex.Combination

/-!
# Polynomial correction and sign averaging (t2-reset-linf 1–2)

The local lemma needs only the algebra on the cells. Pulling back the domain by a partition
recovers the restriction map used in the orbit average.

## Implementation notes

The correction uses cubic Hermite interpolation in each Lagrange cardinal polynomial.
Each pair of test signs and each averaging sign induce a map to a fixed eight-cell algebra.
Averaging over the four independent joint-cell flips gives the orbit mean even when some
joint cells are empty.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open Fintype (realMean realMean_const realMean_sub realMean_comm norm_realMean_le map_realMean)

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

/-- Analytic hypotheses for local corrections; the map can lack a lower norm bound
(t2-reset-linf 1). -/
structure CoordinateInput {r : ℕ} (m : Product A) (e : A) (f : Diag r →ₗ[ℝ] A)
    (d η : ℝ) : Prop extends PowerInput m e η where
  /-- Unitality of the possibly unfaithful local map. -/
  unital : f 1 = e
  /-- Size of the local map. -/
  mapBound : ∀ x, ‖f x‖ ≤ 5 * ‖x‖
  /-- Input product defect. -/
  defect : ∀ x y, ‖m (f x) (f y) - f (x * y)‖ ≤ d * ‖x‖ * ‖y‖
  /-- Smallness required for the local estimates. -/
  small : 0 ≤ min d η ∧ max d η ≤ cellRadius

variable {r : ℕ} {m : Product A} {e : A} {f : Diag r →ₗ[ℝ] A} {d η : ℝ}

/-- Hermite interpolation in at most eight cells (t2-reset-linf 1.2–5). -/
theorem correctCells (H : CoordinateInput m e f d η) (hr : r ≤ 8) :
    ∃ g : Diag r →ₗ[ℝ] A, g 1 = e ∧ (∀ x, ‖g x - f x‖ ≤ cellMove * d * ‖x‖) ∧
      (∀ x y, ‖m (g x) (g y) - g (x * y)‖ ≤ cellDefect * (d ^ 2 + η) * ‖x‖ * ‖y‖) ∧
      ∀ x y z, ‖m (g x) (m (g y) z) - m (g y) (m (g x) z)‖ ≤
        cellDefect * η * ‖x‖ * ‖y‖ * ‖z‖ := by
  exact unitalPolynomialMap H.toPowerInput (H.small.1.trans (min_le_left _ _)) H.unital H.mapBound
    H.defect hr

/-- The diagonal element specified by one independent sign per coordinate. -/
private def signVector (s : Fin r → Bool) : Diag r := fun i ↦ if s i then 1 else -1

/-- Sign multiplication is an involution, including on the empty diagonal. -/
private theorem signVector_mul_twice (s : Fin r → Bool) (x : Diag r) :
    signVector s * (signVector s * x) = x := by
  ext i
  simp only [Pi.mul_apply, signVector]
  split <;> simp

/-- Product defect against a sign and its translate, as a linear map. -/
private noncomputable def signCorrection (m : Product A) (f : Diag r →ₗ[ℝ] A)
    (s : Fin r → Bool) : Diag r →ₗ[ℝ] A :=
  (m (f (signVector s))).comp (f.comp (LinearMap.mulLeft ℝ (signVector s))) - f

/-- All input signs are contractions. -/
private theorem signVector_norm (s : Fin r → Bool) : ‖signVector s‖ ≤ 1 := by
  refine (pi_norm_le_iff_of_nonneg zero_le_one).2 fun i ↦ ?_
  dsimp [signVector]
  split <;> simp

/-- A single product-defect bound controls every sign correction. -/
private theorem signCorrection_bound (H : CoordinateInput m e f d η) (s : Fin r → Bool)
    (x : Diag r) : ‖signCorrection m f s x‖ ≤ d * ‖x‖ := by
  have hd := H.small.1.trans (min_le_left d η)
  have h := H.defect (signVector s) (signVector s * x)
  rw [signVector_mul_twice] at h
  apply h.trans
  have hmul := (norm_mul_le (signVector s) x).trans
    (mul_le_mul_of_nonneg_right (signVector_norm s) (norm_nonneg x))
  calc
    _ ≤ d * 1 * (1 * ‖x‖) := by gcongr; exact signVector_norm _
    _ = _ := by ring

/-- A single sign correction centered at the unit. -/
private noncomputable def signMap (m : Product A) (f : Diag r →ₗ[ℝ] A)
    (s : Fin r → Bool) : Diag r →ₗ[ℝ] A :=
  f + signCorrection m f s - (m (signCorrection m f s 1)).comp f

/-- Centering preserves the unit for each sign. -/
private theorem signMap_unit (H : CoordinateInput m e f d η) (s : Fin r → Bool) :
    signMap m f s 1 = e := by
  change f 1 + signCorrection m f s 1 - m (signCorrection m f s 1) (f 1) = e
  rw [H.unital, H.comm, H.unit, add_sub_cancel_right]

/-- Every sign summand stays within the stated movement bound. -/
private theorem signMap_move (H : CoordinateInput m e f d η) (s : Fin r → Bool) (x : Diag r) :
    ‖signMap m f s x - f x‖ ≤ averageMove * d * ‖x‖ := by
  have hd := H.small.1.trans (min_le_left d η)
  have hu : ‖(1 : Diag r)‖ ≤ 1 :=
    (pi_norm_le_iff_of_nonneg zero_le_one).2 fun i ↦ by simp
  have h₁ := (signCorrection_bound H s 1).trans
    ((mul_le_mul_of_nonneg_left hu hd).trans_eq (mul_one d))
  change ‖f x + signCorrection m f s x - m (signCorrection m f s 1) (f x) - f x‖ ≤ _
  rw [show f x + signCorrection m f s x - m (signCorrection m f s 1) (f x) - f x =
    signCorrection m f s x - m (signCorrection m f s 1) (f x) by abel]
  apply (norm_sub_le ..).trans
  have hm := (H.bounded (signCorrection m f s 1) (f x)).trans
    (mul_le_mul (mul_le_mul_of_nonneg_left h₁ (by norm_num)) (H.mapBound x)
      (norm_nonneg _) (by positivity))
  unfold averageMove
  linarith [signCorrection_bound H s x]

/-- The arithmetic mean of the individually centered corrections. -/
private noncomputable def signAverage (m : Product A) (f : Diag r →ₗ[ℝ] A) : Diag r →ₗ[ℝ] A :=
  realMean (signMap m f)

/-- Evaluating a finite mean of linear maps is pointwise evaluation. -/
private theorem mean_apply {ι : Type*} [Fintype ι] (g : ι → Diag r →ₗ[ℝ] A) (x : Diag r) :
    realMean g x = realMean (fun i ↦ g i x) := by
  simp [realMean, LinearMap.sum_apply]

/-- A mean has the same uniform displacement bound as its summands. -/
private theorem mean_move {ι : Type*} [Fintype ι] [Nonempty ι] (g : ι → A) (a : A) {C : ℝ}
    (h : ∀ i, ‖g i - a‖ ≤ C) : ‖realMean g - a‖ ≤ C := by
  have hh := norm_realMean_le _ h
  rwa [realMean_sub, realMean_const] at hh

/-- A linear norm estimate on signs extends to the closed unit ball. -/
private theorem signTest (L : Diag r →ₗ[ℝ] A) {C : ℝ}
    (h : ∀ s, ‖L (signVector s)‖ ≤ C) (x : Diag r) (hx : ‖x‖ ≤ 1) : ‖L x‖ ≤ C := by
  let V := Set.pi (Set.univ : Set (Fin r)) fun _ ↦ ({-1, 1} : Set ℝ)
  have hc : x ∈ convexHull ℝ V := by
    refine mem_convexHull_pi fun i _ ↦ ?_
    rw [convexHull_pair, segment_eq_Icc (by norm_num)]
    exact abs_le.mp ((norm_le_pi_norm x i).trans hx)
  have hv : V ⊆ L ⁻¹' Metric.closedBall 0 C := by
    intro y hy
    let s (i : Fin r) : Bool := decide (y i = 1)
    have he : signVector s = y := by
      ext i
      have hi := hy i (Set.mem_univ _)
      rcases hi with hi | hi
      · norm_num [signVector, s, hi]
      · simp only [Set.mem_singleton_iff] at hi
        simp [signVector, s, hi]
    simpa [he, Metric.mem_closedBall, dist_zero_right] using h s
  simpa [Metric.mem_closedBall, dist_zero_right] using
    convexHull_min hv ((convex_closedBall (0 : A) C).linear_preimage L) hc

/-- Flip all coordinates belonging to a selected joint cell of the two test signs. -/
private def orbitPerm (x y : Fin r → Bool) (k : Bool × Bool → Bool) :
    Equiv.Perm (Fin r → Bool) where
  toFun s i := if k (x i, y i) then !(s i) else s i
  invFun s i := if k (x i, y i) then !(s i) else s i
  left_inv s := by ext i; cases h : k (x i, y i) <;> simp [h]
  right_inv s := by ext i; cases h : k (x i, y i) <;> simp [h]

/-- Mean over the sixteen independent choices of flips on the four joint cells. -/
private noncomputable def orbitMap (m : Product A) (f : Diag r →ₗ[ℝ] A) (x y s : Fin r → Bool) :
    Diag r →ₗ[ℝ] A := realMean fun k ↦ signMap m f (orbitPerm x y k s)

/-- Averaging the orbit means counts every sign uniformly. -/
private theorem orbit_mean (x y : Fin r → Bool) (z : Diag r) :
    realMean (fun s ↦ orbitMap m f x y s z) = signAverage m f z := by
  simp_rw [orbitMap, mean_apply, realMean_comm (fun s k ↦ signMap m f (orbitPerm x y k s) z)]
  have he (k : Bool × Bool → Bool) :
      realMean (fun s ↦ signMap m f (orbitPerm x y k s) z) = signAverage m f z := by
    rw [signAverage, mean_apply, realMean, realMean,
      Equiv.sum_comp (orbitPerm x y k) (fun s ↦ signMap m f s z)]
  simp_rw [he, realMean_const]

/-- The two test signs and the averaging sign provide three bits per coordinate. -/
private noncomputable def bitTriple : Fin 8 ≃ (Bool × Bool) × Bool :=
  Fintype.equivOfCardEq (by decide)

set_option exponentiation.threshold 300 in
/-- The single universal eight-cell orbit estimate. The two test signs read
the first two bits, and the averaging sign reads the last bit. -/
private theorem eightCellOrbit_defect {F : Diag 8 →ₗ[ℝ] A} (H : CoordinateInput m e F d η) :
    let x := fun i ↦ (bitTriple i).1.1
    let y := fun i ↦ (bitTriple i).1.2
    let s := fun i ↦ (bitTriple i).2
    let w := orbitMap m F x y s
    ‖m (w (signVector x)) (w (signVector y)) - w (signVector x * signVector y)‖ ≤
      10 ^ 247 * (d ^ 2 + η) := by
  let X := fun i ↦ (bitTriple i).1.1
  let Y := fun i ↦ (bitTriple i).1.2
  let S := fun i ↦ (bitTriple i).2
  let x := signVector X
  let y := signVector Y
  let w := orbitMap m F X Y S
  let sig := fun k ↦ signVector (orbitPerm X Y k S)
  let u := fun (a : Bool × Bool) (i : Fin 8) ↦ if (bitTriple i).1 = a then signVector S i else 0
  have hd := H.small.1.trans (min_le_left d η)
  have hr := (le_max_left d η).trans H.small.2
  have hl : cellMove * d ≤ 1 := calc
    _ ≤ cellMove * cellRadius := mul_le_mul_of_nonneg_left hr (by norm_num [cellMove])
    _ ≤ _ := by norm_num [cellMove, cellRadius]
  obtain ⟨h, hunit, hmove, hprod, hcomm⟩ := correctCells H le_rfl
  change ‖m (w x) (w y) - w (x * y)‖ ≤ _
  refine orbitProductTest H.toPowerInput F h w (H.unital.trans hunit.symm) H.mapBound hd hl sig u
    ?_ (fun k ↦ signVector_norm _) ?_ (fun k ↦ signVector_mul_twice _) ?_ hprod hcomm ?_ ?_ x y
    (signVector_norm X) (signVector_norm Y) ?_
  · intro a
    refine (pi_norm_le_iff_of_nonneg zero_le_one).2 fun i ↦ ?_
    dsimp [u]
    split <;> first | exact (norm_le_pi_norm _ i).trans (signVector_norm S) | simp
  · intro k
    ext i
    simp only [Finset.sum_apply, Pi.smul_apply, smul_eq_mul, u, mul_ite, mul_zero,
      Finset.sum_ite_eq, Finset.mem_univ, ite_true]
    cases hk : k (X i, Y i) <;> cases hs : S i <;>
      simp_all [sig, signVector, orbitPerm, X, Y, S, flipWeight]
  · intro z
    change ‖F z - h z‖ ≤ _
    rw [norm_sub_rev]
    exact hmove z
  · intro z
    change orbitMap m F X Y S z = _
    rw [orbitMap, mean_apply]
    have hraw (k) (v : Diag 8) : signCorrection m F (orbitPerm X Y k S) v =
        m (F (sig k)) (F (sig k * v)) - F v := rfl
    simp only [signMap, LinearMap.sub_apply, LinearMap.add_apply, LinearMap.comp_apply, hraw,
      realMean_sub]
    have hadd (a : (Bool × Bool → Bool) → A) :
        realMean (fun k ↦ F z + a k) = F z + realMean a := by
      simp only [realMean, Finset.sum_add_distrib, smul_add]
      rw [← realMean, realMean_const]
    rw [hadd]
    unfold orbitError
    congr 1
    exact (map_realMean (m.flip (F z)) _).symm
  · intro z
    change ‖orbitMap m F X Y S z - _‖ ≤ _
    rw [orbitMap, mean_apply]
    exact mean_move _ _ (fun k ↦ signMap_move H _ z)
  · intro z hz
    have test (c : Bool × Bool → ℝ) (hc : ∀ i, z i = c (bitTriple i).1) :
        ∀ a, u a * z = c a • u a := by
      intro a
      ext i
      simp only [Pi.mul_apply, Pi.smul_apply, smul_eq_mul, u, hc]
      split <;> simp_all [mul_comm]
    rcases hz with hz | hz | hz
    · exact ⟨fun a ↦ if a.1 then 1 else -1, test _ (by rw [show z = x from hz]; intro; rfl)⟩
    · exact ⟨fun a ↦ if a.2 then 1 else -1, test _ (by rw [show z = y from hz]; intro; rfl)⟩
    · exact ⟨fun a ↦ (if a.1 then 1 else -1) * (if a.2 then 1 else -1),
        test _ (by rw [show z = x * y from hz]; intro; rfl)⟩

/-- Pull the map back from the coordinates of the three signs to the universal
eight-cell algebra. Empty cells simply have zero image. -/
private theorem localOrbit_defect (H : CoordinateInput m e f d η) (x y s : Fin r → Bool) :
    let w := orbitMap m f x y s
    ‖m (w (signVector x)) (w (signVector y)) - w (signVector x * signVector y)‖ ≤
      10 ^ 247 * (d ^ 2 + η) := by
  let I := fun i ↦ bitTriple.symm ((x i, y i), s i)
  let L : Diag 8 →ₗ[ℝ] Diag r := LinearMap.pi fun i ↦ LinearMap.proj (I i)
  have hL (z : Diag 8) : ‖L z‖ ≤ ‖z‖ := (pi_norm_le_iff_of_nonneg (norm_nonneg _)).2
    fun i ↦ norm_le_pi_norm z (I i)
  have hd := H.small.1.trans (min_le_left d η)
  have H' : CoordinateInput m e (f.comp L) d η := {
    toPowerInput := H.toPowerInput
    unital := H.unital
    mapBound z := (H.mapBound _).trans (mul_le_mul_of_nonneg_left (hL z) (by norm_num))
    defect z v := (H.defect (L z) (L v)).trans (by gcongr <;> apply hL)
    small := H.small }
  let X := fun i ↦ (bitTriple i).1.1
  let Y := fun i ↦ (bitTriple i).1.2
  let S := fun i ↦ (bitTriple i).2
  have hx : L (signVector X) = signVector x := by
    ext i
    change (if (bitTriple (I i)).1.1 then (1 : ℝ) else -1) = _
    simp [I, signVector]
  have hy : L (signVector Y) = signVector y := by
    ext i
    change (if (bitTriple (I i)).1.2 then (1 : ℝ) else -1) = _
    simp [I, signVector]
  have ho (k : Bool × Bool → Bool) :
      signVector (orbitPerm X Y k S) ∘ I = signVector (orbitPerm x y k s) := by
    ext i
    simp [signVector, orbitPerm, X, Y, S, I]
  have he (z : Diag 8) : orbitMap m (f.comp L) X Y S z = orbitMap m f x y s (L z) := by
    unfold orbitMap
    rw [mean_apply, mean_apply]
    unfold realMean
    congr 1
    apply Finset.sum_congr rfl
    intro k _
    let a := signVector (orbitPerm X Y k S)
    let b := signVector (orbitPerm x y k s)
    have h₁ : L a = b := ho k
    have hm (v w : Diag 8) : L (v * w) = L v * L w := rfl
    simp only [signMap, signCorrection, LinearMap.sub_apply, LinearMap.add_apply,
      LinearMap.comp_apply, LinearMap.mulLeft_apply]
    change f (L z) + (m (f (L a)) (f (L (a * z))) - f (L z)) -
      m (m (f (L a)) (f (L (a * 1))) - f (L 1)) (f (L z)) = _
    simp [hm, h₁, a, b, show L 1 = 1 from rfl]
  have hb := eightCellOrbit_defect H'
  change ‖m (orbitMap m (f.comp L) X Y S (signVector X))
    (orbitMap m (f.comp L) X Y S (signVector Y)) -
    orbitMap m (f.comp L) X Y S (signVector X * signVector Y)‖ ≤ _ at hb
  have hxy : L (signVector X * signVector Y) = signVector x * signVector y := by
    change L (signVector X) * L (signVector Y) = _
    rw [hx, hy]
  rwa [he, he, he, hx, hy, hxy] at hb

set_option exponentiation.threshold 320 in
/-- The covariance of the orbit means is quadratic in their displacement. -/
private theorem signOrbit_defect (H : CoordinateInput m e f d η) (s t : Fin r → Bool) :
    let w := signAverage m f
    ‖m (w (signVector s)) (w (signVector t)) - w (signVector s * signVector t)‖ ≤
      averageDefect * (d ^ 2 + η) := by
  let W := orbitMap m f s t
  have hd := H.small.1.trans (min_le_left d η)
  have hη := H.nonneg
  have hmove (u : Fin r → Bool) (x : Diag r) (hx : ‖x‖ ≤ 1) :
      ‖W u x - f x‖ ≤ 11 * d := by
    dsimp only [W, orbitMap]
    rw [mean_apply]
    apply mean_move
    intro k
    exact (signMap_move H _ x).trans ((mul_le_mul_of_nonneg_left hx (by
      unfold averageMove; positivity)).trans_eq (mul_one _))
  have hcen (u x : Fin r → Bool) :
      ‖W u (signVector x) - realMean (fun k ↦ W k (signVector x))‖ ≤ 22 * d := by
    apply (norm_sub_le_norm_sub_add_norm_sub _ (f (signVector x)) _).trans
    rw [norm_sub_rev (f (signVector x))]
    linarith [hmove u _ (signVector_norm x), mean_move _ _ (fun k ↦ hmove k _ (signVector_norm x))]
  have hh := mean_product_bound m H.bounded (fun k ↦ W k (signVector s))
    (fun k ↦ W k (signVector t))
    (fun k ↦ W k (signVector s * signVector t)) (by positivity : 0 ≤ 22 * d)
    (fun k ↦ hcen k s) (fun k ↦ hcen k t) (localOrbit_defect H s t)
  dsimp only [W] at hh
  simp only [orbit_mean] at hh
  apply hh.trans
  unfold averageDefect
  nlinarith [sq_nonneg d]

/-- Extend a bilinear defect bound on signs by convexity and homogeneity. -/
private theorem signAverage_defect (H : CoordinateInput m e f d η) (x y : Diag r) :
    ‖m (signAverage m f x) (signAverage m f y) - signAverage m f (x * y)‖ ≤
      averageDefect * (d ^ 2 + η) * ‖x‖ * ‖y‖ := by
  let w := signAverage m f
  let B := m.compl₁₂ w w - (LinearMap.mul ℝ (Diag r)).compr₂ w
  change ‖B x y‖ ≤ _
  by_cases hx : x = 0
  · simp [hx]
  by_cases hy : y = 0
  · simp [hy]
  have hxy : ‖B (‖x‖⁻¹ • x) (‖y‖⁻¹ • y)‖ ≤ averageDefect * (d ^ 2 + η) := by
    apply signTest (B.flip (‖y‖⁻¹ • y)) _ _ (norm_smul_inv_norm (𝕜 := ℝ) hx).le
    intro s
    exact signTest (B (signVector s)) (signOrbit_defect H s) _ (norm_smul_inv_norm (𝕜 := ℝ) hy).le
  simp only [map_smul, LinearMap.smul_apply, norm_smul, Real.norm_of_nonneg
    (inv_nonneg.mpr (norm_nonneg _))] at hxy
  field_simp [norm_ne_zero_iff.mpr hx, norm_ne_zero_iff.mpr hy] at hxy
  linarith

/-- Sign-orbit average over the unrestricted coordinate algebra (t2-reset-linf 2). -/
theorem averageCells (H : CoordinateInput m e f d η) :
    ∃ g : Diag r →ₗ[ℝ] A, g 1 = e ∧ (∀ x, ‖g x - f x‖ ≤ averageMove * d * ‖x‖) ∧
      ∀ x y, ‖m (g x) (g y) - g (x * y)‖ ≤ averageDefect * (d ^ 2 + η) * ‖x‖ * ‖y‖ := by
  refine ⟨signAverage m f, ?_, ?_, signAverage_defect H⟩
  · rw [signAverage, mean_apply]
    simp_rw [signMap_unit H, realMean_const]
  · intro x
    rw [signAverage, mean_apply]
    exact mean_move _ _ (fun s ↦ signMap_move H s x)

end AlmostIdempotent.N2
