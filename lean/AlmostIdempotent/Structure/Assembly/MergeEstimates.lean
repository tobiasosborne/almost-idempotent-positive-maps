/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Assembly.ProjectedSum

/-!
# Norm and product estimates for the projected sum

The summands and the merged corner are all subspaces of the original working algebra.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- The model product is contractive, including the empty model. -/
theorem modelMulLe (s : ModelSpec) (x y : JBModel s) : ‖x * y‖ ≤ ‖x‖ * ‖y‖ := by
  rcases subsingleton_or_nontrivial (JBModel s) with H | H
  · rw [Subsingleton.elim (x * y) 0, norm_zero]
    positivity
  · obtain ⟨μ, hμ, hJB⟩ := modelProduct s
    simpa [hμ] using hJB.norm_mul_le x y

include d in
/-- Scalar budgets for the union-corner norm test. -/
private theorem mergeScales : 0 ≤ cornerD * h ∧ cornerD * h ≤ t h ∧ t h ≤ grid h ∧
    0 ≤ grid h ∧ 1000000 * grid h ≤ 1 / 4 ∧ h ≤ 1 := by
  have H := (cornerInputBounds d).2.2.2.1
  unfold mergeTest at H
  have hτ : tau ≤ 1 / 4 := min_le_left _ _
  have hr : 1 ≤ resetBound := le_max_left _ _
  have hc : 1 ≤ cornerD := by unfold cornerD cornerFactor modFactor; linarith
  obtain ⟨ht, hg, _⟩ := cornerScalesNonneg d
  have hc₀ := mul_nonneg (by linarith : 0 ≤ cornerD) d.nonneg
  have hc' : cornerD * h ≤ t h := by
    rw [t, mul_assoc]
    exact le_mul_of_one_le_left hc₀ hr
  have ht' : t h ≤ grid h := le_mul_of_one_le_left ht (by norm_num [gridFactor])
  have hh := le_mul_of_one_le_left d.nonneg hc
  exact ⟨hc₀, hc', ht', hg, by linarith, by linarith⟩

variable [FiniteDimensional ℝ A]
variable {S T : Finset (Fin r)} {a b : ModelSpec}
variable (u : JBModel a →ₗ[ℝ] d.B S) (v : JBModel b →ₗ[ℝ] d.B T)

/-- Ambient sum before projection. -/
private abbrev rawSum (x : JBModel a × JBModel b) : A := (u x.1 : A) + v x.2

/-- The raw sum has norm at most four, and projecting it costs four grid errors. -/
private theorem sumMove (hd : Disjoint S T)
    (hu : ∀ x, ‖u x‖ ≤ (1 + t h) * ‖x‖) (hv : ∀ y, ‖v y‖ ≤ (1 + t h) * ‖y‖)
    (x : JBModel a × JBModel b) :
    ‖rawSum d u v x‖ ≤ 4 * ‖x‖ ∧
    ‖(projectedSum d u v x : A) - rawSum d u v x‖ ≤ 4 * grid h * ‖x‖ ∧
    ‖projectedSum d u v x‖ ≤ 5 * ‖x‖ := by
  obtain ⟨_, _, ht, hg, hs, _⟩ := mergeScales d
  have ht₀ := (cornerScalesNonneg d).1
  have hx : ‖u x.1‖ ≤ 2 * ‖x‖ := (hu _).trans (mul_le_mul (by linarith) (norm_fst_le x)
    (norm_nonneg _) (by norm_num))
  have hy : ‖v x.2‖ ≤ 2 * ‖x‖ := (hv _).trans (mul_le_mul (by linarith) (norm_snd_le x)
    (norm_nonneg _) (by norm_num))
  have hG : ‖rawSum d u v x‖ ≤ 4 * ‖x‖ := (norm_add_le _ _).trans (by
    change ‖u x.1‖ + ‖v x.2‖ ≤ _
    linarith)
  have heq : (projectedSum d u v x : A) - rawSum d u v x =
      (d.Q (S ∪ T) (u x.1) - (u x.1 : A)) + (d.Q (S ∪ T) (v x.2) - (v x.2 : A)) := by
    change d.Q _ ((u x.1 : A) + v x.2) - ((u x.1 : A) + v x.2) = _
    rw [map_add]
    abel
  have H := (mergeProjectionBounds d S T hd (u x.1)).1
  have H' := (mergeProjectionBounds d T S hd.symm (v x.2)).1
  rw [Finset.union_comm T S] at H'
  have hm : ‖(projectedSum d u v x : A) - rawSum d u v x‖ ≤ 4 * grid h * ‖x‖ := by
    rw [heq]
    apply (norm_add_le _ _).trans
    linarith [mul_le_mul_of_nonneg_left hx hg, mul_le_mul_of_nonneg_left hy hg]
  refine ⟨hG, hm, ?_⟩
  change ‖(projectedSum d u v x : A)‖ ≤ _
  linarith [norm_sub_norm_le (projectedSum d u v x : A) (rawSum d u v x),
    mul_le_mul_of_nonneg_right (by linarith : 4 * grid h ≤ 1) (norm_nonneg x)]

/-- Bound the error of one old model in ambient multiplication. -/
private theorem unmixedError {U : Finset (Fin r)} (hU : U.Nonempty) {c : ModelSpec}
    (f : JBModel c →ₗ[ℝ] d.B U) (hf : IsApproxIncl (t h) (· * ·) 1
      (fun x y ↦ d.diamond U x y) (d.unit U) f) (x y : JBModel c) :
    ‖m (f x) (f y) - (f (x * y) : A)‖ ≤ 5 * t h * ‖x‖ * ‖y‖ := by
  obtain ⟨hc₀, hc, ht, hg, hs, _⟩ := mergeScales d
  have ht₀ := hc₀.trans hc
  have H (z : JBModel c) : ‖f z‖ ≤ 2 * ‖z‖ := (hf.norm_le z).trans
    (mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg _))
  have hC := (cornerAlgebra d U hU).2.2 (f x) (f y)
  have he := hf.map_mul x y
  let z : A := d.diamond U (f x) (f y)
  have hsub : ‖m (f x) (f y) - z‖ ≤ t h * (2 * ‖x‖) * (2 * ‖y‖) := by
    rw [norm_sub_rev]
    exact hC.trans (by gcongr <;> apply H)
  have H' := dist_triangle (m (f x) (f y)) z (f (x * y) : A)
  simp only [dist_eq_norm] at H'
  change ‖z - (f (x * y) : A)‖ ≤ _ at he
  linarith

/-- The two mixed and two unmixed terms control multiplication before projection. -/
private theorem rawError (hs : S.Nonempty) (ht : T.Nonempty) (hd : Disjoint S T)
    (hu : IsApproxIncl (t h) (· * ·) 1 (fun x y ↦ d.diamond S x y) (d.unit S) u)
    (hv : IsApproxIncl (t h) (· * ·) 1 (fun x y ↦ d.diamond T x y) (d.unit T) v)
    (x y : JBModel a × JBModel b) :
    ‖m (rawSum d u v x) (rawSum d u v y) - rawSum d u v (x * y)‖ ≤
      890 * grid h * ‖x‖ * ‖y‖ := by
  obtain ⟨_, _, htg, hg, hsmall, _⟩ := mergeScales d
  have ht₀ := (cornerScalesNonneg d).1
  have H₁ (z : JBModel a × JBModel b) : ‖u z.1‖ ≤ 2 * ‖z‖ := (hu.norm_le _).trans
    (mul_le_mul (by linarith) (norm_fst_le _) (norm_nonneg _) (by norm_num))
  have H₂ (z : JBModel a × JBModel b) : ‖v z.2‖ ≤ 2 * ‖z‖ := (hv.norm_le _).trans
    (mul_le_mul (by linarith) (norm_snd_le _) (norm_nonneg _) (by norm_num))
  let p := m (u x.1) (u y.1) - (u (x.1 * y.1) : A)
  let q := m (v x.2) (v y.2) - (v (x.2 * y.2) : A)
  let r := m (u x.1) (v y.2)
  let s := m (v x.2) (u y.1)
  have hA : ‖p‖ ≤ 5 * grid h * ‖x‖ * ‖y‖ := (unmixedError d hs u hu _ _).trans
    (by gcongr <;> apply norm_fst_le)
  have hB : ‖q‖ ≤ 5 * grid h * ‖x‖ * ‖y‖ := (unmixedError d ht v hv _ _).trans
    (by gcongr <;> apply norm_snd_le)
  have hC : ‖r‖ ≤ 110 * grid h * (2 * ‖x‖) * (2 * ‖y‖) :=
    (crossProduct d _ _ hd (u x.1) (v y.2)).trans (by
      unfold crossBound
      gcongr <;> first | apply H₁ | apply H₂)
  have hD : ‖s‖ ≤ 110 * grid h * (2 * ‖x‖) * (2 * ‖y‖) :=
    (crossProduct d _ _ hd.symm (v x.2) (u y.1)).trans (by
      unfold crossBound
      gcongr <;> first | apply H₁ | apply H₂)
  have heq : m (rawSum d u v x) (rawSum d u v y) - rawSum d u v (x * y) = p + q + r + s := by
    simp [rawSum, p, q, r, s]
    abel
  rw [heq]
  linarith [norm_add_le p q, norm_add_le (p + q) r, norm_add_le (p + q + r) s]

/-- Transfer the product test from the raw sum to the projected map. -/
theorem mergeProduct (hs : S.Nonempty) (ht : T.Nonempty) (hd : Disjoint S T)
    (hu : IsApproxIncl (t h) (· * ·) 1 (fun x y ↦ d.diamond S x y) (d.unit S) u)
    (hv : IsApproxIncl (t h) (· * ·) 1 (fun x y ↦ d.diamond T x y) (d.unit T) v)
    (x y : JBModel a × JBModel b) :
    let w := projectedSum d u v
    ‖d.diamond (S ∪ T) (w x) (w y) - w (x * y)‖ ≤ 1000 * grid h * ‖x‖ * ‖y‖ := by
  let w := projectedSum d u v
  let G := rawSum d u v
  obtain ⟨hc₀, hc, htg, hg, _, hh⟩ := mergeScales d
  have H := sumMove d u v hd hu.norm_le hv.norm_le
  have hn : ‖x * y‖ ≤ ‖x‖ * ‖y‖ := by
    change max ‖x.1 * y.1‖ ‖x.2 * y.2‖ ≤ _
    exact max_le ((modelMulLe a _ _).trans (mul_le_mul (norm_fst_le x) (norm_fst_le y)
      (norm_nonneg _) (norm_nonneg _))) ((modelMulLe b _ _).trans (mul_le_mul (norm_snd_le x)
        (norm_snd_le y) (norm_nonneg _) (norm_nonneg _)))
  let p : A := d.diamond (S ∪ T) (w x) (w y)
  let q := m (w x) (w y)
  let z := m (G x) (G y)
  have hP : ‖p - q‖ ≤ grid h * (5 * ‖x‖) * (5 * ‖y‖) :=
    ((cornerAlgebra d _ (hs.mono Finset.subset_union_left)).2.2 _ _).trans (by
      have := hc.trans htg
      gcongr <;> exact (H _).2.2)
  have eqQ : q - z = m ((w x : A) - G x) (w y) + m (G x) ((w y : A) - G y) := by
    simp [q, z]
  have hL : ‖m ((w x : A) - G x) (w y)‖ ≤ 2 * (4 * grid h * ‖x‖) * (5 * ‖y‖) :=
    (d.algebra.norm_mul_le _ _).trans (by
      gcongr <;> first | exact (H _).2.1 | exact (H _).2.2 | linarith)
  have hR : ‖m (G x) ((w y : A) - G y)‖ ≤ 2 * (4 * ‖x‖) * (4 * grid h * ‖y‖) :=
    (d.algebra.norm_mul_le _ _).trans (by
      gcongr <;> first | exact (H _).1 | exact (H _).2.1 | linarith)
  have hQ : ‖q - z‖ ≤ 2 * (4 * grid h * ‖x‖) * (5 * ‖y‖) +
      2 * (4 * ‖x‖) * (4 * grid h * ‖y‖) := by
    rw [eqQ]
    exact (norm_add_le _ _).trans (add_le_add hL hR)
  have hZ := rawError d u v hs ht hd hu hv x y
  change ‖z - G (x * y)‖ ≤ _ at hZ
  have hm : ‖G (x * y) - (w (x * y) : A)‖ ≤ 4 * grid h * (‖x‖ * ‖y‖) :=
    (norm_sub_rev ..).trans_le ((H _).2.1.trans (mul_le_mul_of_nonneg_left hn (by positivity)))
  have tr (a b c : A) : ‖a - c‖ ≤ ‖a - b‖ + ‖b - c‖ := by
    simpa only [dist_eq_norm] using dist_triangle a b c
  change ‖p - (w (x * y) : A)‖ ≤ _
  linarith [tr p q z, tr p z (G (x * y)), tr p (G (x * y)) (w (x * y)),
    mul_nonneg (mul_nonneg hg (norm_nonneg x)) (norm_nonneg y)]

/-- Recover one component of a projected sum of a unit vector. -/
private theorem recoverNorm {S T : Finset (Fin r)} (hd : Disjoint S T) (x : d.B S) (y : d.B T)
    (w : A) (hx : 1 - t h ≤ ‖x‖) (hy : ‖y‖ ≤ 2)
    (hm : ‖w - ((x : A) + y)‖ ≤ 4 * grid h) : 1 / 640 ≤ ‖w‖ := by
  obtain ⟨_, _, ht, hg, hs, _⟩ := mergeScales d
  have hQ := (cornerProjection d S).2.2.1
  unfold projectionBound at hQ
  have hY := (mergeProjectionBounds d T S hd.symm y).2
  have H := (hQ (w - ((x : A) + y))).trans (mul_le_mul_of_nonneg_left hm (by norm_num))
  have he : d.Q S w - (x : A) = d.Q S (w - ((x : A) + y)) + d.Q S y := by
    simp only [map_sub, map_add, cornerFixed d S x]
    abel
  have hsub : ‖d.Q S w - (x : A)‖ ≤ 1282 * grid h := by
    rw [he]
    apply (norm_add_le _ _).trans
    linarith [mul_le_mul_of_nonneg_left hy hg]
  rw [norm_sub_rev] at hsub
  change 1 - t h ≤ ‖(x : A)‖ at hx
  linarith [norm_sub_norm_le (x : A) (d.Q S w), hQ w]

/-- Every unit source vector has a component whose recovery gives the rough lower bound. -/
theorem mergeNormLower (hd : Disjoint S T)
    (hu : IsApproxIncl (t h) (· * ·) 1 (fun x y ↦ d.diamond S x y) (d.unit S) u)
    (hv : IsApproxIncl (t h) (· * ·) 1 (fun x y ↦ d.diamond T x y) (d.unit T) v)
    (x : JBModel a × JBModel b) (hx : ‖x‖ = 1) : 1 / 640 ≤ ‖projectedSum d u v x‖ := by
  have hmove := (sumMove d u v hd hu.norm_le hv.norm_le x).2.1
  rw [hx, mul_one] at hmove
  obtain ⟨_, _, ht, hg, hs, _⟩ := mergeScales d
  have ht₀ := (cornerScalesNonneg d).1
  have hmax : max ‖x.1‖ ‖x.2‖ = 1 := hx
  have H₁ : ‖u x.1‖ ≤ 2 := (hu.norm_le _).trans <| calc
    _ ≤ (1 + t h) * 1 := mul_le_mul_of_nonneg_left ((norm_fst_le x).trans hx.le) (by linarith)
    _ ≤ 2 := by linarith
  have H₂ : ‖v x.2‖ ≤ 2 := (hv.norm_le _).trans <| calc
    _ ≤ (1 + t h) * 1 := mul_le_mul_of_nonneg_left ((norm_snd_le x).trans hx.le) (by linarith)
    _ ≤ 2 := by linarith
  rcases le_total ‖x.2‖ ‖x.1‖ with hle | hle
  · rw [max_eq_left hle] at hmax
    refine recoverNorm d hd (u x.1) (v x.2) _ ?_ H₂ hmove
    simpa only [hmax, mul_one] using hu.norm_ge x.1
  · rw [max_eq_right hle] at hmax
    refine recoverNorm d hd.symm (v x.2) (u x.1) (projectedSum d u v x : A) ?_ H₁ ?_
    · simpa only [hmax, mul_one] using hv.norm_ge x.2
    · simpa only [rawSum, add_comm (u x.1 : A)] using hmove

end AlmostIdempotent.N2
