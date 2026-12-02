/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Resets.CoordinateAverage.SignMoment
public import AlmostIdempotent.Resets.CoordinateAverage.OrbitLinearization

/-!
# First-order expansion on a single sign orbit

## Implementation notes

Averaging two linear terms kills all pairs of distinct cells. The retained
diagonal terms agree with the commutator correction up to the product and
commutator errors of the polynomial map.
-/

@[expose] public section

namespace AlmostIdempotent.N2

open Fintype (realMean realMean_const realMean_sub norm_realMean_le)

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] {r : ℕ}
variable {m : Product A} {e : A} {η : ℝ}

/-- The uncentered product defect averaged over the signs of one orbit. -/
noncomputable def orbitError (m : Product A) (f : Diag r →ₗ[ℝ] A)
    (s : (Bool × Bool → Bool) → Diag r) (z : Diag r) : A :=
  realMean fun k ↦ m (f (s k)) (f (s k * z)) - f z

/-- After averaging, the linear terms in the defect of an orbit map reduce
to the four same-cell products. -/
theorem orbitError_expand (H : PowerInput m e η) (f h : Diag r →ₗ[ℝ] A)
    (s : (Bool × Bool → Bool) → Diag r) (u : Bool × Bool → Diag r)
    (hs : ∀ k, s k = ∑ i, flipWeight (k i) • u i) (hsn : ∀ k, ‖s k‖ ≤ 1)
    (z : Diag r) (hz : ‖z‖ ≤ 1) (c : Bool × Bool → ℝ)
    (huz : ∀ i, u i * z = c i • u i) (hinv : ∀ k, s k * (s k * z) = z)
    {l R : ℝ} (hl : 0 ≤ l) (hR : 0 ≤ R)
    (hT : ∀ x, ‖(f - h) x‖ ≤ l * ‖x‖)
    (hp : ∀ x y, ‖m (h x) (h y) - h (x * y)‖ ≤ R * ‖x‖ * ‖y‖) :
    let T := f - h
    ‖orbitError m f s z - ((2 : ℝ) • ∑ i, c i • m (h (u i)) (T (u i)) - T z)‖ ≤
      R + 2 * l ^ 2 := by
  let T := f - h
  have bounded (k) : ‖s k * z‖ ≤ 1 := (norm_mul_le ..).trans
    ((mul_le_mul (hsn k) hz (norm_nonneg _) zero_le_one).trans_eq (one_mul 1))
  have hlin (L : Diag r →ₗ[ℝ] A) (k) : L (s k) = ∑ i, flipWeight (k i) • L (u i) := by
    rw [hs]; simp only [map_sum, map_smul]
  have hlin' (L : Diag r →ₗ[ℝ] A) (k) :
      L (s k * z) = ∑ i, flipWeight (k i) • (c i • L (u i)) := by
    rw [hs, Finset.sum_mul]
    simp only [smul_mul_assoc, huz, map_sum, map_smul]
  let F (k : Bool × Bool → Bool) := m (f (s k)) (f (s k * z)) - f z
  let U (k : Bool × Bool → Bool) := m (h (s k)) (T (s k * z)) + m (T (s k)) (h (s k * z)) - T z
  have he (k) : F k - U k = (m (h (s k)) (h (s k * z)) - h z) + m (T (s k)) (T (s k * z)) := by
    dsimp only [F, U, T, LinearMap.sub_apply]
    simp only [map_sub, LinearMap.sub_apply]
    abel
  have hnear (k) : ‖F k - U k‖ ≤ R + 2 * l ^ 2 := by
    rw [he]
    apply (norm_add_le ..).trans
    have hc := hp (s k) (s k * z)
    rw [hinv] at hc
    have h₁ := mul_le_mul (mul_le_mul_of_nonneg_left (hsn k) hR) (bounded k) (norm_nonneg _)
      (by positivity)
    have h₂ := (hT (s k)).trans ((mul_le_mul_of_nonneg_left (hsn k) hl).trans_eq (mul_one l))
    have h₃ := (hT (s k * z)).trans
      ((mul_le_mul_of_nonneg_left (bounded k) hl).trans_eq (mul_one l))
    have h₄ := (H.bounded (T (s k)) (T (s k * z))).trans (mul_le_mul
      (mul_le_mul_of_nonneg_left h₂ (by norm_num)) h₃ (norm_nonneg _) (by positivity))
    linarith
  have hadd (a b : (Bool × Bool → Bool) → A) :
      realMean (fun k ↦ a k + b k) = realMean a + realMean b := by
    simp [realMean, Finset.sum_add_distrib, smul_add]
  have hu : realMean U = (2 : ℝ) • ∑ i, c i • m (h (u i)) (T (u i)) - T z := by
    simp only [U, realMean_sub, hadd, realMean_const]
    simp_rw [hlin', hlin, flipWeight_bilinear, map_smul]
    simp_rw [H.comm (T (u _)) (h (u _)), two_smul ℝ]
  have hh := norm_realMean_le _ hnear
  rw [realMean_sub, hu] at hh
  exact hh

/-- The centered sign correction agrees to first order with the inner derivation
built out of the four same-cell products. -/
theorem orbitError_center (H : PowerInput m e η) (f h : Diag r →ₗ[ℝ] A)
    (u : Bool × Bool → Diag r) (hun : ∀ i, ‖u i‖ ≤ 1) (z : Diag r) (hz : ‖z‖ ≤ 1)
    (c : Bool × Bool → ℝ) (huz : ∀ i, u i * z = c i • u i) (C C₁ : A)
    {d : ℝ} (hd : 0 ≤ d) (hl : cellMove * d ≤ 1)
    (hf : ‖f z‖ ≤ 5) (hh : ∀ i, ‖h (u i)‖ ≤ 6)
    (hT : ∀ x, ‖(f - h) x‖ ≤ cellMove * d * ‖x‖)
    (hp : ∀ i, ‖m (h (u i)) (h z) - h (u i * z)‖ ≤ cellDefect * (d ^ 2 + η))
    (hcomm : ∀ i v, ‖m (h (u i)) (m (h z) v) - m (h z) (m (h (u i)) v)‖ ≤
      cellDefect * η * ‖v‖)
    (hC : ‖C - ((2 : ℝ) • ∑ i, c i • m (h (u i)) ((f - h) (u i)) - (f - h) z)‖ ≤
      cellDefect * (d ^ 2 + η) + 2 * (cellMove * d) ^ 2)
    (hC₁ : ‖C₁ - (2 : ℝ) • ∑ i, m (h (u i)) ((f - h) (u i))‖ ≤
      cellDefect * (d ^ 2 + η) + 2 * (cellMove * d) ^ 2) :
    let D := orbitDerivation m (fun i ↦ (f - h) (u i)) (fun i ↦ h (u i))
    ‖(f z + C - m C₁ (f z)) - h z - D (h z)‖ ≤ 10 ^ 244 * (d ^ 2 + η) := by
  let T := f - h
  let l := cellMove * d
  let R := cellDefect * (d ^ 2 + η)
  let a := fun i ↦ T (u i)
  let b := fun i ↦ h (u i)
  let p := fun i ↦ m (b i) (a i)
  let B := (2 : ℝ) • ∑ i, p i
  let Z := (2 : ℝ) • ∑ i, c i • p i
  let S := Z - m B (h z)
  have hη := H.nonneg
  have hl₀ : 0 ≤ l := by dsimp [l, cellMove]; positivity
  have hR : 0 ≤ R := by dsimp [R, cellDefect]; positivity
  have hz' : ‖T z‖ ≤ l := (hT z).trans ((mul_le_mul_of_nonneg_left hz hl₀).trans_eq (mul_one l))
  have ha (i) : ‖a i‖ ≤ l :=
    (hT _).trans ((mul_le_mul_of_nonneg_left (hun i) hl₀).trans_eq (mul_one l))
  have hB : ‖B‖ ≤ 96 * l := by
    have hh := norm_sum_le_of_le Finset.univ fun i _ ↦ (H.bounded (b i) (a i)).trans
      (mul_le_mul (mul_le_mul_of_nonneg_left (hh i) (by norm_num)) (ha i) (norm_nonneg _)
        (by norm_num))
    change ‖(2 : ℝ) • ∑ i, m (b i) (a i)‖ ≤ _
    rw [norm_smul]
    norm_num [nsmul_eq_mul] at hh ⊢
    linarith
  have h₁ : ‖f z + C - m C₁ (f z) - h z - S‖ ≤ 11 * R + 214 * l ^ 2 := by
    have he : f z + C - m C₁ (f z) - h z - S =
        (C - (Z - T z)) - m (C₁ - B) (f z) - m B (T z) := by
      dsimp only [S, T, LinearMap.sub_apply]
      simp only [map_sub, LinearMap.sub_apply]
      abel
    rw [he]
    change ‖C - (Z - T z)‖ ≤ R + 2 * l ^ 2 at hC
    change ‖C₁ - B‖ ≤ R + 2 * l ^ 2 at hC₁
    have hh₁ := (H.bounded (C₁ - B) (f z)).trans (mul_le_mul
      (mul_le_mul_of_nonneg_left hC₁ (by norm_num)) hf (norm_nonneg _) (by positivity))
    have hh₂ := (H.bounded B (T z)).trans (mul_le_mul
      (mul_le_mul_of_nonneg_left hB (by norm_num)) hz' (norm_nonneg _) (by positivity))
    linarith [norm_sub_le (C - (Z - T z)) (m (C₁ - B) (f z)),
      norm_sub_le (C - (Z - T z) - m (C₁ - B) (f z)) (m B (T z))]
  let D := orbitDerivation m a b
  have hs : ‖S - D (h z)‖ ≤ 24 * R := by
    have hterm (i) :
        ‖(c i • p i - m (p i) (h z)) -
          (m (a i) (m (b i) (h z)) - m (b i) (m (a i) (h z)))‖ ≤ 3 * R := by
      have he : m (a i) (c i • b i) = c i • p i := by
        rw [map_smul, H.comm (a i) (b i)]
      have hfirst : ‖c i • p i - m (a i) (m (b i) (h z))‖ ≤ 2 * R := by
        rw [← he, ← map_sub]
        have htest := hp i
        rw [huz, map_smul, norm_sub_rev] at htest
        exact (H.bounded ..).trans ((mul_le_mul (mul_le_mul_of_nonneg_left ((ha i).trans hl)
          (by norm_num)) htest (norm_nonneg _) (by norm_num)).trans_eq (by ring))
      have hlast : ‖m (b i) (m (a i) (h z)) - m (p i) (h z)‖ ≤ R := by
        rw [H.comm (a i) (h z), H.comm (p i) (h z)]
        apply (hcomm i (a i)).trans
        calc
          _ ≤ cellDefect * η * 1 := mul_le_mul_of_nonneg_left ((ha i).trans hl) (by
            unfold cellDefect; positivity)
          _ ≤ _ := by dsimp [R, cellDefect]; linarith [sq_nonneg d]
      have he' : (c i • p i - m (p i) (h z)) -
          (m (a i) (m (b i) (h z)) - m (b i) (m (a i) (h z))) =
          (c i • p i - m (a i) (m (b i) (h z))) +
          (m (b i) (m (a i) (h z)) - m (p i) (h z)) := by abel
      rw [he']
      apply (norm_add_le ..).trans
      linarith
    have hsum := norm_sum_le_of_le Finset.univ fun i _ ↦ hterm i
    dsimp only [S, Z, B, D, orbitDerivation]
    simp only [LinearMap.map_smul₂, LinearMap.map_sum₂, LinearMap.smul_apply, LinearMap.sum_apply,
      ← smul_sub, ← Finset.sum_sub_distrib, norm_smul]
    exact (mul_le_mul_of_nonneg_left hsum (norm_nonneg (2 : ℝ))).trans
      (by norm_num [nsmul_eq_mul]; linarith)
  dsimp only
  apply (norm_sub_le_norm_sub_add_norm_sub _ S _).trans
  change ‖f z + C - m C₁ (f z) - h z - S‖ + ‖S - D (h z)‖ ≤ _
  dsimp [R, l, cellMove, cellDefect] at h₁ hs
  linarith [sq_nonneg d]

/-- Test the orbit correction using a single local polynomial map for all
sixteen sign flips. -/
theorem orbitProductTest [NeZero r] (H : PowerInput m e η) (f h w : Diag r →ₗ[ℝ] A)
    (hu : f 1 = h 1) (hf : ∀ z, ‖f z‖ ≤ 5 * ‖z‖) {d : ℝ} (hd : 0 ≤ d)
    (hl : cellMove * d ≤ 1) (s : (Bool × Bool → Bool) → Diag r)
    (u : Bool × Bool → Diag r) (hun : ∀ i, ‖u i‖ ≤ 1) (hsn : ∀ k, ‖s k‖ ≤ 1)
    (hs : ∀ k, s k = ∑ i, flipWeight (k i) • u i)
    (hinv : ∀ k z, s k * (s k * z) = z)
    (hT : ∀ z, ‖(f - h) z‖ ≤ cellMove * d * ‖z‖)
    (hp : ∀ z v, ‖m (h z) (h v) - h (z * v)‖ ≤ cellDefect * (d ^ 2 + η) * ‖z‖ * ‖v‖)
    (hc : ∀ z y v, ‖m (h z) (m (h y) v) - m (h y) (m (h z) v)‖ ≤
      cellDefect * η * ‖z‖ * ‖y‖ * ‖v‖)
    (hw : ∀ z, w z = f z + orbitError m f s z - m (orbitError m f s 1) (f z))
    (hmove : ∀ z, ‖w z - f z‖ ≤ averageMove * d * ‖z‖)
    (x y : Diag r) (hx : ‖x‖ ≤ 1) (hy : ‖y‖ ≤ 1)
    (hcell : ∀ z ∈ ({x, y, x * y} : Set (Diag r)),
      ∃ c : Bool × Bool → ℝ, ∀ i, u i * z = c i • u i) :
    ‖m (w x) (w y) - w (x * y)‖ ≤ 10 ^ 247 * (d ^ 2 + η) := by
  let T := f - h
  let l := cellMove * d
  let R := cellDefect * (d ^ 2 + η)
  let a := fun i ↦ T (u i)
  let b := fun i ↦ h (u i)
  let D := orbitDerivation m a b
  have hη := H.nonneg
  have hl₀ : 0 ≤ l := by dsimp [l, cellMove]; positivity
  have hR : 0 ≤ R := by dsimp [R, cellDefect]; positivity
  have Tn (z) (hz : ‖z‖ ≤ 1) : ‖T z‖ ≤ l :=
    (hT _).trans ((mul_le_mul_of_nonneg_left hz hl₀).trans_eq (mul_one l))
  have fn (z) (hz : ‖z‖ ≤ 1) : ‖f z‖ ≤ 5 :=
    (hf _).trans ((mul_le_mul_of_nonneg_left hz (by norm_num)).trans_eq (mul_one _))
  have hn (z) (hz : ‖z‖ ≤ 1) : ‖h z‖ ≤ 6 := by
    have hh := Tn z hz
    change ‖f z - h z‖ ≤ l at hh
    linarith [norm_le_norm_add_norm_sub (f z) (h z), fn z hz]
  have wn (z) (hz : ‖z‖ ≤ 1) : ‖w z - h z‖ ≤ 2 * cellMove * d := by
    have hh := Tn z hz
    change ‖f z - h z‖ ≤ cellMove * d at hh
    have hw' := (hmove z).trans ((mul_le_mul_of_nonneg_left hz (by
      unfold averageMove; positivity)).trans_eq (mul_one _))
    apply (norm_sub_le_norm_sub_add_norm_sub _ (f z) _).trans
    unfold averageMove at hw'
    unfold cellMove at hh ⊢
    linarith
  have pn (z v) (hz : ‖z‖ ≤ 1) (hv : ‖v‖ ≤ 1) :
      ‖m (h z) (h v) - h (z * v)‖ ≤ R := (hp ..).trans <|
    (mul_le_mul (mul_le_mul_of_nonneg_left hz hR) hv (norm_nonneg _) (by positivity)).trans_eq
      (by ring)
  obtain ⟨hDn, hder⟩ := orbitDerivation_bounds H a b hl (fun i ↦ Tn _ (hun i))
    (fun i ↦ hn _ (hun i))
  refine orbit_linearized_bound H w h D x y hd (fun v ↦ (hDn v).trans ?_)
    (hder _ _ (hn _ hx) (hn _ hy)) (hn _ hx) (hn _ hy) (wn _ hx) (wn _ hy) (pn _ _ hx hy) ?_
  · calc
      _ ≤ 400 * 1 * ‖v‖ := by gcongr
      _ = _ := by ring
  intro z hz
  obtain ⟨c, hcz⟩ := hcell z hz
  have hzn : ‖z‖ ≤ 1 := by
    rcases hz with hh | hh | hh
    · simpa only [hh] using hx
    · simpa only [hh] using hy
    · change z = x * y at hh
      rw [hh]
      exact (norm_mul_le ..).trans
        ((mul_le_mul hx hy (norm_nonneg _) zero_le_one).trans_eq (one_mul 1))
  have hC₁ := orbitError_expand H f h s u hs hsn (1 : Diag r) (by simp) (fun _ ↦ 1)
    (by simp) (fun k ↦ hinv k 1) hl₀ hR hT hp
  simp only [one_smul, LinearMap.sub_apply, hu, sub_self, sub_zero] at hC₁
  rw [hw]
  apply orbitError_center H f h u hun z hzn c hcz _ _ hd hl (fn _ hzn) (fun i ↦ hn _ (hun i))
    hT (fun i ↦ pn _ _ (hun i) hzn) _ (orbitError_expand H f h s u hs hsn z hzn c hcz
      (fun k ↦ hinv k z) hl₀ hR hT hp) hC₁
  intro i v
  apply (hc ..).trans
  calc
    _ ≤ cellDefect * η * 1 * 1 * ‖v‖ := by
      unfold cellDefect
      gcongr; exact hun _
    _ = _ := by ring

end AlmostIdempotent.N2
