/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Approx.Peirce
public import AlmostIdempotent.Approx.Compression.Iteration
public import AlmostIdempotent.Approx.Compression.Perturbation

/-!
# Compressed product and exact corner unit (t2-peirce 3–5)

## Implementation notes

On each lower spectral range the localization bound controls the vector by its residual
at one. This gives a direct estimate for the discarded part of a product. In the
one-space the corrected multiplier is bounded below, hence invertible by finite
dimensionality.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e p : A} {ε δ : ℝ}

/-- The spectral residual specialized to a fixed point of the one-cluster projection. -/
private theorem oneResidual (H : PeirceInput m e p ε δ) (x : (oneCluster (m p)).range) :
    ‖m p x - x‖ ≤ 10 ^ 5 * (ε + δ) * ‖x‖ := by
  let Q := oneCluster (m p)
  obtain ⟨_, hmul, hl⟩ := (peirceResolution H).2 (2 : Fin 3)
  have hi : Q * Q = Q := by simpa [Q] using hmul (2 : Fin 3)
  have hx : Q x = x := by
    obtain ⟨v, hv⟩ := x.property
    rw [← hv]
    exact congrArg (fun U : Module.End ℝ A ↦ U v) hi
  have hh := (hl x).2
  change ‖m p (Q x) - ((2 : ℝ) / 2) • Q x‖ ≤ _ at hh
  simpa only [hx, div_self (by norm_num : (2 : ℝ) ≠ 0), one_smul, clusterResidual,
    Submodule.norm_coe] using hh

/-- On the complementary range, the residual at one controls the whole vector. -/
private theorem offOne_le (H : PeirceInput m e p ε δ) (x : A) :
    ‖oneCluster (m p) x - x‖ ≤ 1400 * ‖m p x - x‖ := by
  let T := m p
  let P : Fin 3 → Module.End ℝ A := ![zeroCluster T, halfCluster T, oneCluster T]
  obtain ⟨hsum, hl⟩ := peirceResolution H
  have h (i : Fin 3) (ha : (i.val : ℝ) / 2 ≤ 1 / 2) :
      ‖P i x‖ ≤ 700 * ‖T x - x‖ := by
    obtain ⟨hc, hm, hn⟩ := hl i
    have hi : P i * P i = P i := by
      have hi : P i * P i = if i = i then P i else 0 := hm i
      simpa using hi
    have hix : P i (P i x) = P i x := congrArg (fun U : Module.End ℝ A ↦ U x) hi
    have hres := (hn (P i x)).2
    change ‖T (P i (P i x)) - _ • P i (P i x)‖ ≤ _ at hres
    rw [hix] at hres
    have hcom : P i (T x - x) = T (P i x) - P i x := by
      rw [map_sub]
      exact congrArg (fun U : Module.End ℝ A ↦ U x - P i x) hc.eq
    have hctrl := (hn (T x - x)).1
    change ‖P i (T x - x)‖ ≤ _ at hctrl
    rw [hcom, norm_sub_rev] at hctrl
    let a := (i.val : ℝ) / 2
    have ht := norm_add_le (P i x - T (P i x)) (T (P i x) - a • P i x)
    have hscale : P i x - a • P i x = (1 - a) • P i x := by rw [sub_smul, one_smul]
    rw [sub_add_sub_cancel, hscale, norm_smul,
      Real.norm_of_nonneg (by dsimp only [a]; linarith : 0 ≤ 1 - a)] at ht
    have hs := H.small
    norm_num [peirceRadius] at hs
    change ‖T (P i x) - a • P i x‖ ≤ 10 ^ 5 * (ε + δ) * ‖P i x‖ at hres
    change ‖P i x - T (P i x)‖ ≤ 320 * ‖T x - x‖ at hctrl
    change a ≤ 1 / 2 at ha
    nlinarith [mul_nonneg (sub_nonneg.mpr ha) (norm_nonneg (P i x)),
      mul_le_mul_of_nonneg_right hs (norm_nonneg (P i x)), norm_nonneg (T x - x)]
  change (∑ i, P i) = 1 at hsum
  rw [Fin.sum_univ_three] at hsum
  have he : P 0 x + P 1 x + P 2 x = x := congrArg (fun U : Module.End ℝ A ↦ U x) hsum
  have hd : P 2 x - x = -(P 0 x + P 1 x) := by
    calc
      _ = P 2 x - (P 0 x + P 1 x + P 2 x) := congrArg (P 2 x - ·) he.symm
      _ = _ := by abel
  change ‖P 2 x - x‖ ≤ _
  rw [hd, norm_neg]
  exact (norm_add_le _ _).trans (by linarith [h 0 (by norm_num), h 1 (by norm_num)])

/-- Projection loses only a controlled part of a product of one-space vectors (t2-peirce 3). -/
theorem compressionError (H : PeirceInput m e p ε δ) :
    let Q := oneCluster (m p)
    ∀ x y : Q.range, ‖(compress Q m x y : A) - m x y‖ ≤ compressionLoss * (ε + δ) * ‖x‖ * ‖y‖ := by
  intro Q x y
  let X : A := x
  let Y : A := y
  let T := m p
  let Z := T X - X
  have hx : ‖Z‖ ≤ 10 ^ 5 * (ε + δ) * ‖X‖ := oneResidual H x
  have hy : ‖T Y - Y‖ ≤ 10 ^ 5 * (ε + δ) * ‖Y‖ := oneResidual H y
  have hD := peirceLinearTerm_le H X Y
  have hcomm : peirceLinearTerm m p X Y =
      T (m X Y) - m X (T Y) + (2 : ℝ) • (T (m Z Y) - m Z (T Y)) := by
    simp only [peirceLinearTerm, multComm, T, Z, map_sub, LinearMap.sub_apply, smul_sub]
    module
  have he : T (m X Y) - m X Y = peirceLinearTerm m p X Y -
      (2 : ℝ) • (T (m Z Y) - m Z (T Y)) + m X (T Y - Y) := by
    rw [hcomm, (m X).map_sub]
    abel
  have ht (z : A) : ‖T z‖ ≤ 2 * ‖z‖ :=
    ((m p).toContinuousLinearMap.le_opNorm z).trans (mul_le_mul_of_nonneg_right
      (H.multiplier_norm.trans (by norm_num)) (norm_nonneg _))
  have hz : ‖T (m Z Y) - m Z (T Y)‖ ≤ 8 * ‖Z‖ * ‖Y‖ := by
    calc
      _ ≤ 2 * (2 * ‖Z‖ * ‖Y‖) + 2 * ‖Z‖ * (2 * ‖Y‖) := by
        grw [norm_sub_le, ht, H.mul_bound Z Y, H.mul_bound Z (T Y), ht]
      _ = _ := by ring
  obtain ⟨hε₀, hδ₀⟩ := H.defects_nonneg
  have hres : ‖T (m X Y) - m X Y‖ ≤ 2000000 * (ε + δ) * ‖X‖ * ‖Y‖ := by
    rw [he]
    calc
      _ ≤ ((28 * ε + 8 * δ) * ‖X‖ * ‖Y‖ + 2 * (8 * (10 ^ 5 * (ε + δ) * ‖X‖) * ‖Y‖)) +
          2 * ‖X‖ * (10 ^ 5 * (ε + δ) * ‖Y‖) := by
        grw [norm_add_le, norm_sub_le, hD, norm_smul, Real.norm_ofNat, hz, hx, H.mul_bound, hy]
      _ ≤ _ := by
        nlinarith [mul_nonneg (mul_nonneg hε₀ (norm_nonneg X)) (norm_nonneg Y),
          mul_nonneg (mul_nonneg hδ₀ (norm_nonneg X)) (norm_nonneg Y)]
  change ‖oneCluster (m p) (m X Y) - m X Y‖ ≤ compressionLoss * (ε + δ) * ‖X‖ * ‖Y‖
  calc
    _ ≤ 1400 * ‖T (m X Y) - m X Y‖ := offOne_le H _
    _ ≤ _ := by
      grw [hres]
      unfold compressionLoss
      nlinarith [mul_nonneg (mul_nonneg (add_nonneg hε₀ hδ₀) (norm_nonneg X)) (norm_nonneg Y)]

/-- The projected element and the compressed multiplication satisfy the estimates for
the invariant ball and the subsequent inversion of a multiplier. -/
private theorem compressionBounds (H : PeirceInput m e p ε δ) :
    let Q := oneCluster (m p)
    let b := Q.rangeRestrict p
    let n := compress Q m
    ‖b‖ ≤ 1 + 1404 * (ε + δ) ∧ (∀ x y, n x y = n y x) ∧
      (∀ x y, ‖n x y‖ ≤ 2 * ‖x‖ * ‖y‖) ∧
      ∀ x, ‖n b x - x‖ ≤ 1000000 * (ε + δ) * ‖x‖ := by
  intro Q b n
  obtain ⟨hε₀, hδ₀⟩ := H.defects_nonneg
  have hs := H.small
  norm_num [peirceRadius] at hs
  have hbp : ‖Q p - p‖ ≤ 1400 * δ :=
    (offOne_le H p).trans (mul_le_mul_of_nonneg_left H.residual (by norm_num))
  obtain ⟨hc, hm, hest⟩ := (peirceResolution H).2 (2 : Fin 3)
  have hi : Q * Q = Q := by simpa [Q] using hm (2 : Fin 3)
  have hfix (x : Q.range) : Q x = x := by
    obtain ⟨v, hv⟩ := x.property
    rw [← hv]
    exact congrArg (fun U : Module.End ℝ A ↦ U v) hi
  refine ⟨?_, ?_, ?_, ?_⟩
  · change ‖Q p‖ ≤ _
    linarith [norm_le_insert' (Q p) p, H.element_norm]
  · intro x y
    apply Subtype.ext
    change Q (m x y) = Q (m y x)
    rw [H.algebra.comm]
  · intro x y
    have ha := norm_le_insert' (n x y : A) (m x y)
    have h := compressionError H x y
    norm_num [compressionLoss] at h
    change ‖(n x y : A) - m x y‖ ≤ 6000000000 * (ε + δ) * ‖x‖ * ‖y‖ at h
    change ‖(n x y : A)‖ ≤ _
    have ht : 1 + ε + 6000000000 * (ε + δ) ≤ 2 := by linarith
    have hj := H.algebra.norm_mul_le (x : A) (y : A)
    change ‖m x y‖ ≤ (1 + ε) * ‖x‖ * ‖y‖ at hj
    nlinarith [mul_le_mul_of_nonneg_right ht (mul_nonneg (norm_nonneg x) (norm_nonneg y))]
  · intro x
    have hpx : Q (m p x) = m p x :=
      (congrArg (fun U : Module.End ℝ A ↦ U x) hc.eq).trans (congrArg (m p) (hfix x))
    have he : (n b x : A) - x = Q (m (Q p - p) x) + (m p x - x) := by
      simp only [map_sub, LinearMap.sub_apply, hpx]
      change Q (m (Q p) x) - x = (Q (m (Q p) x) - m p x) + (m p x - x)
      abel
    change ‖(n b x : A) - x‖ ≤ _
    rw [he]
    have hn (z : A) : ‖Q z‖ ≤ 320 * ‖z‖ := (hest z).1
    calc
      _ ≤ 320 * (2 * (1400 * δ) * ‖x‖) + 10 ^ 5 * (ε + δ) * ‖x‖ := by
        grw [norm_add_le, hn, H.mul_bound, hbp, oneResidual H x]
        rfl
      _ ≤ _ := by nlinarith [mul_nonneg hε₀ (norm_nonneg x), mul_nonneg hδ₀ (norm_nonneg x)]

/-- Contract the quadratic iteration about the projected idempotent (t2-peirce 4.1).
The exact idempotent case can take the projected element itself. -/
theorem compressionUnit (H : PeirceInput m e p ε δ)
    (hn : (oneCluster (m p)).range ≠ ⊥) :
    let Q := oneCluster (m p)
    let b := Q.rangeRestrict p
    ∃ u : Q.range, compress Q m u u = u ∧ ‖u - b‖ ≤ compressionMove * (ε + δ) ∧
      (m p p = p → u = b) := by
  intro Q b
  let n := compress Q m
  have : Nontrivial Q.range := Submodule.nontrivial_iff_ne_bot.mpr hn
  obtain ⟨hε₀, hδ₀⟩ := H.defects_nonneg
  have hs := H.small
  norm_num [peirceRadius] at hs
  obtain ⟨hb, hc, hm, hact⟩ := compressionBounds H
  by_cases hp : m p p = p
  · have hpb := offOne_le H p
    rw [hp, sub_self, norm_zero, mul_zero] at hpb
    have hf : Q p = p := sub_eq_zero.mp (norm_le_zero_iff.mp hpb)
    refine ⟨b, Subtype.ext ?_, ?_, fun _ ↦ rfl⟩
    · change Q (m (Q p) (Q p)) = Q p
      simp only [hf, hp]
    · simp only [sub_self, norm_zero]
      unfold compressionMove
      positivity
  · have ha : 0 ≤ 1000000 * (ε + δ) := by linarith
    have hb' : ‖b‖ ≤ 2 := by linarith
    obtain ⟨u, hu, hdist⟩ := exists_idempotent_in_ball n b (1000000 * (ε + δ))
      (compressionMove * (ε + δ)) (by unfold compressionMove; positivity)
      (by unfold compressionMove; linarith)
      (by unfold compressionMove; nlinarith [mul_le_mul_of_nonneg_left hb' ha]) hc hact hm
    exact ⟨u, hu, hdist, fun h ↦ (hp h).elim⟩

/-- The corrected one-space product has the stated defect and an exact unit
(t2-peirce 4.2–5). -/
theorem compressionAlgebra (H : PeirceInput m e p ε δ)
    (hn : (oneCluster (m p)).range ≠ ⊥) :
    let Q := oneCluster (m p)
    ∀ u : Q.range, compress Q m u u = u → ‖u - Q.rangeRestrict p‖ ≤ compressionMove * (ε + δ) →
      let μ := unitalize (compress Q m) u
      UnitAction μ u ∧ IsNormApproxJB (cornerFactor * (ε + δ)) μ u ∧
        ∀ x y, ‖(μ x y : A) - m x y‖ ≤ compressionComparison * (ε + δ) * ‖x‖ * ‖y‖ := by
  intro Q u _ hu μ
  let b := Q.rangeRestrict p
  let n := compress Q m
  let L := n u
  let s := ε + δ
  obtain ⟨hb, hc, hm, hact⟩ := compressionBounds H
  obtain ⟨hε₀, hδ₀⟩ := H.defects_nonneg
  have hs₀ : 0 ≤ s := add_nonneg hε₀ hδ₀
  have hs : s ≤ 1 / 10 ^ 14 := by simpa [s, peirceRadius] using H.small
  have hu' : ‖u - b‖ ≤ 6000000 * s := by
    norm_num [compressionMove] at hu
    exact hu
  have hL (x : Q.range) : ‖L x - x‖ ≤ 13000000 * s * ‖x‖ := by
    have he : L x - x = n (u - b) x + (n b x - x) := by
      simp only [L, map_sub, LinearMap.sub_apply]
      abel
    rw [he]
    calc
      _ ≤ 2 * (6000000 * s) * ‖x‖ + 1000000 * s * ‖x‖ := by
        grw [norm_add_le, hm, hu', hact]
      _ = _ := by ring
  have hhalf : 13000000 * s ≤ 1 / 2 := by linarith
  have hlow (x : Q.range) : ‖x‖ ≤ 2 * ‖L x‖ := by
    have h' := norm_le_insert' x (L x)
    rw [norm_sub_rev] at h'
    linarith [hL x, mul_le_mul_of_nonneg_right hhalf (norm_nonneg x)]
  have hinj : Function.Injective L := by
    intro x y he
    have hh := hlow (x - y)
    rw [map_sub, he, sub_self, norm_zero, mul_zero] at hh
    exact sub_eq_zero.mp (norm_le_zero_iff.mp hh)
  have hunit := (Module.End.isUnit_iff L).mpr ⟨hinj, L.surjective_of_injective hinj⟩
  have hleft (x : Q.range) : Ring.inverse L (L x) = x :=
    congrArg (fun U : Module.End ℝ Q.range ↦ U x) (Ring.inverse_mul_cancel _ hunit)
  have hright (x : Q.range) : L (Ring.inverse L x) = x :=
    congrArg (fun U : Module.End ℝ Q.range ↦ U x) (Ring.mul_inverse_cancel _ hunit)
  have hμ : UnitAction μ u := hleft
  have hclose (x y : Q.range) :
      ‖(μ x y : A) - m x y‖ ≤ compressionComparison * s * ‖x‖ * ‖y‖ := by
    have hh := hL (μ x y)
    have hh' := hlow (μ x y)
    have he : L (μ x y) = n x y := hright _
    rw [he, norm_sub_rev] at hh
    rw [he] at hh'
    have htri := dist_triangle (μ x y : A) (n x y : A) (m x y)
    simp only [dist_eq_norm] at htri
    change ‖(μ x y : A) - m x y‖ ≤ ‖μ x y - n x y‖ + ‖(n x y : A) - m x y‖ at htri
    apply htri.trans
    have hh'' := hh.trans (mul_le_mul_of_nonneg_left hh' (by positivity))
    calc
      _ ≤ 13000000 * s * (2 * (2 * ‖x‖ * ‖y‖)) + compressionLoss * s * ‖x‖ * ‖y‖ := by
        grw [hh'', hm, compressionError H x y]
      _ ≤ _ := by
        unfold compressionComparison compressionLoss
        nlinarith [mul_nonneg (mul_nonneg hs₀ (norm_nonneg x)) (norm_nonneg y)]
  refine ⟨hμ, ?_, hclose⟩
  let k := compressionComparison * s
  have hk : 0 ≤ k := by dsimp [k, compressionComparison]; positivity
  have hε : ε ≤ s := by dsimp [s]; linarith
  have hcoeff : 1 + ε + k ≤ 2 := by dsimp [k, compressionComparison]; linarith
  have hbig : ε + 24 * k ≤ cornerFactor * s := by
    dsimp [k, compressionComparison, cornerFactor]; linarith
  have hprod (x y : Q.range) : ‖μ x y‖ ≤ (1 + ε + k) * ‖x‖ * ‖y‖ := by
    have ht := norm_le_insert' (μ x y : A) (m x y)
    have ha := H.algebra.norm_mul_le (x : A) (y : A)
    change ‖m x y‖ ≤ (1 + ε) * ‖x‖ * ‖y‖ at ha
    change ‖(μ x y : A)‖ ≤ _
    have hd : ‖(μ x y : A) - m x y‖ ≤ k * ‖x‖ * ‖y‖ := hclose x y
    linarith only [ht, ha, hd]
  refine ⟨inferInstance, fun x y ↦ congrArg (fun z : Q.range ↦ (Ring.inverse L) z) (hc x y),
    ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro x y
    apply (hprod x y).trans
    exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right
      (by change 1 + ε + k ≤ 1 + cornerFactor * s; linarith) (norm_nonneg x)) (norm_nonneg y)
  · intro x
    have h := norm_le_insert (μ x x : A) (m x x)
    have hsq := H.algebra.norm_sq_ge (x : A)
    have hd : ‖(μ x x : A) - m x x‖ ≤ k * ‖x‖ * ‖x‖ := hclose x x
    change (1 - ε) * ‖x‖ ^ 2 ≤ _ at hsq
    change _ ≤ ‖(μ x x : A)‖
    nlinarith [mul_le_mul_of_nonneg_right (show ε + k ≤ cornerFactor * s by linarith)
      (sq_nonneg ‖x‖)]
  · intro x y
    have ht := norm_le_insert' (μ x x : A) (m x x)
    have hj := H.algebra.norm_sq_le_norm_add (x : A) y
    change ‖m x x‖ ≤ _ + ε * (‖x‖ ^ 2 + ‖y‖ ^ 2) at hj
    have hd (z : Q.range) : ‖(μ z z : A) - m z z‖ ≤ k * ‖z‖ * ‖z‖ := hclose z z
    have hsum := norm_le_insert ((μ x x : A) + μ y y) (m x x + m y y)
    have he : ((μ x x : A) + μ y y) - (m x x + m y y) =
        ((μ x x : A) - m x x) + ((μ y y : A) - m y y) := by abel
    rw [he] at hsum
    have hsum' := norm_add_le ((μ x x : A) - m x x) ((μ y y : A) - m y y)
    change ‖(μ x x : A)‖ ≤ ‖(μ x x : A) + μ y y‖ + _
    nlinarith [hd x, hd y, mul_le_mul_of_nonneg_right
      (show ε + 2 * k ≤ cornerFactor * s by linarith) (by positivity : 0 ≤ ‖x‖ ^ 2 + ‖y‖ ^ 2),
      mul_nonneg hk (sq_nonneg ‖y‖)]
  · intro x y
    apply (subspaceJordanBound H.algebra hk H.mul_bound (fun a b ↦ (hprod a b).trans
      (by gcongr)) hclose x y).trans
    gcongr
  · intro x
    rw [hμ x, sub_self, norm_zero]
    change 0 ≤ cornerFactor * s * ‖x‖
    unfold cornerFactor
    positivity
  · have : Nontrivial Q.range := Submodule.nontrivial_iff_ne_bot.mpr hn
    obtain ⟨x, hx⟩ := exists_ne (0 : Q.range)
    have hx' := hprod u x
    rw [hμ x] at hx'
    have hmin : 1 ≤ (1 + ε + k) * ‖u‖ :=
      le_of_mul_le_mul_right (by simpa only [one_mul] using hx') (norm_pos_iff.mpr hx)
    have hup : ‖u‖ ≤ 1 + 6001404 * s := by linarith [norm_le_insert' u b]
    have hu₂ : ‖u‖ ≤ 2 := by linarith
    have h₀ : 0 ≤ ε + k := add_nonneg hε₀ hk
    rw [abs_le]
    constructor
    · nlinarith [mul_le_mul_of_nonneg_left hu₂ h₀, show 2 * (ε + k) ≤ cornerFactor * s by
        dsimp [k, compressionComparison, cornerFactor]; linarith]
    · change ‖u‖ - 1 ≤ cornerFactor * s
      unfold cornerFactor
      linarith only [hup, hs₀]

end AlmostIdempotent.N2
