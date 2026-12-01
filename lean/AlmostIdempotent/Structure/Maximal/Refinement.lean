/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Maximal.Budgets
public import AlmostIdempotent.Structure.Grid
public import AlmostIdempotent.Approx.FirstIdempotent
public import AlmostIdempotent.Structure.NormTest
import Mathlib.Analysis.Convex.Combination

/-!
# Refining a split singleton corner (t2-effective 4.2)

The additional coordinate is placed at zero, with the old coordinates at successor indices.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

/-- All contractions of a diagonal belong to the convex hull of its sign vectors. -/
private theorem diagSigns {n : ℕ} (x : Diag n) (hx : ‖x‖ ≤ 1) :
    x ∈ convexHull ℝ {z : Diag n | z * z = 1 ∧ ‖z‖ ≤ 1} := by
  let ends : Set ℝ := {-1, 1}
  have H (i : Fin n) : x i ∈ convexHull ℝ ends := by
    rw [show convexHull ℝ ends = Set.Icc (-1) 1 from
      (convexHull_pair (𝕜 := ℝ) (-1 : ℝ) 1).trans (segment_eq_Icc (by norm_num))]
    exact abs_le.mp ((norm_le_pi_norm x i).trans hx)
  apply convexHull_mono (s := Set.univ.pi (fun _ : Fin n ↦ ends)) ?_
    (mem_convexHull_pi (fun i _ ↦ H i))
  intro z hz
  have he (i : Fin n) : z i = -1 ∨ z i = 1 := hz i (Set.mem_univ _)
  constructor
  · ext i
    rcases he i with hh | hh <;> simp [hh]
  · apply (pi_norm_le_iff_of_nonneg zero_le_one).2
    intro i
    rcases he i with hh | hh <;> simp [hh]

/-- A maximizing coordinate atom witnesses the lower norm test on a nonempty diagonal. -/
private theorem diagAtom {n : ℕ} [Nonempty (Fin n)] (x : Diag n) (hx : ‖x‖ = 1) :
    ∃ i : Fin n, x * Pi.single i 1 = Pi.single i 1 ∨ x * Pi.single i 1 = -Pi.single i 1 := by
  obtain ⟨i, _, hi⟩ := Finset.sup_mem_of_nonempty (f := fun i ↦ ‖x i‖₊)
    (Finset.univ_nonempty : (Finset.univ : Finset (Fin n)).Nonempty)
  have he : |x i| = 1 := (congrArg NNReal.toReal hi).trans hx
  have hp : x * Pi.single i 1 = Pi.single i (x i) := by
    ext j
    by_cases hj : j = i <;> simp [hj, Pi.single_eq_of_ne]
  refine ⟨i, ?_⟩
  rcases (abs_eq (by norm_num : (0 : ℝ) ≤ 1)).mp he with hp' | hn'
  · exact Or.inl (hp.trans (congrArg (Pi.single i) hp'))
  · exact Or.inr (hp.trans (by rw [hn', Pi.single_neg]))

include d in
/-- Normalized smallness tests specialized to the refinement step. -/
private theorem refinementBounds : h ≤ grid h ∧ 0 ≤ grid h ∧
    mergeTest * grid h ≤ tau ∧ resetBound * h ≤ splitRadius := by
  have hr : 1 ≤ resetBound := le_max_left _ _
  have hc : 1 ≤ cornerD := by unfold cornerD cornerFactor modFactor; linarith
  have ht : h ≤ t h := by
    unfold t
    exact le_mul_of_one_le_left d.nonneg (one_le_mul_of_one_le_of_one_le hr hc)
  have hg : h ≤ grid h := ht.trans
    (le_mul_of_one_le_left (d.nonneg.trans ht) (by norm_num [gridFactor]))
  exact ⟨hg, d.nonneg.trans hg, (cornerInputBounds d).2.2.2.1, (cornerThresholds d).1⟩

include d in
/-- Apply the sign and atom tests to the refined coordinate map. -/
private theorem refinedIncl (f : Diag (r + 1) →ₗ[ℝ] A) (hf : f 1 = e)
    (hprod : ∀ x y, ‖m (f x) (f y) - f (x * y)‖ ≤ 10000 * grid h * ‖x‖ * ‖y‖)
    (hatom : ∀ i, 1 / 2 ≤ ‖f (Pi.single i 1)‖) :
    IsApproxIncl tau (· * ·) 1 (fun x y ↦ m x y) e f := by
  obtain ⟨hh, hg, hτ, _⟩ := refinementBounds d
  unfold mergeTest at hτ
  have ht : tau ≤ 1 / 4 := min_le_left _ _
  have hs : h ≤ 1 / 4 := by linarith
  have H := projectionNormTest d.algebra hs (show 0 ≤ 10000 * grid h by positivity)
    (show (0 : ℝ) < 1 / 2 by norm_num) f hf hprod diagSigns (fun x hx ↦ by
      obtain ⟨i, hi⟩ := diagAtom x hx
      exact ⟨Pi.single i 1, by simp [Pi.norm_single], hi, hatom i⟩)
  have hlow : 1 - tau ≤ (1 - 10000 * grid h / (1 / 2)) / (1 + h) := by
    apply (le_div_iff₀ (by linarith [d.nonneg])).2
    nlinarith [mul_nonneg diagonalTolerance.1 d.nonneg]
  have hhigh : Real.sqrt ((1 + h + 10000 * grid h) / (1 - h)) ≤ 1 + tau := by
    apply Real.sqrt_le_iff.mpr
    refine ⟨by linarith [diagonalTolerance.1], (div_le_iff₀ (by linarith)).2 ?_⟩
    have H₁ : 0 ≤ tau ^ 2 * (1 - h) := mul_nonneg (sq_nonneg _) (by linarith)
    nlinarith [mul_nonneg diagonalTolerance.1 (by linarith : 0 ≤ 1 / 2 - h)]
  exact ⟨hf, fun x ↦ (mul_le_mul_of_nonneg_right hlow (norm_nonneg x)).trans (H x).1,
    fun x ↦ (H x).2.trans (mul_le_mul_of_nonneg_right hhigh (norm_nonneg x)),
    fun x y ↦ (hprod x y).trans (mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg x)) (norm_nonneg y))⟩

/-- The diagonal map with one coordinate split, using coordinate zero as the new entry. -/
private noncomputable def refineMap (i : Fin r) (u : A) : Diag (r + 1) →ₗ[ℝ] A :=
  d.map.comp (LinearMap.pi fun j ↦ LinearMap.proj j.succ) +
    ((LinearMap.proj 0 : Diag (r + 1) →ₗ[ℝ] ℝ) - LinearMap.proj i.succ).smulRight u

/-- Coordinate formula for the enlarged diagonal. -/
private theorem refineMap_apply (i : Fin r) (u : A) (x : Diag (r + 1)) :
    refineMap d i u x = d.map (fun j ↦ x j.succ) + (x 0 - x i.succ) • u := rfl

/-- A partial sum is the image of its indicator under the old inclusion. -/
private theorem atomImage (i : Fin r) : d.map (Pi.single i 1) = d.p {i} := by
  unfold Diagonal.p
  congr 1
  ext j
  by_cases hj : j = i <;> simp [hj, Pi.single_eq_of_ne]

include d in
/-- At the effective threshold the old inclusion and corner errors lie below the reset scale. -/
private theorem refinementScales :
    resetBound * h ≤ t h ∧ cornerD * h ≤ t h ∧ t h ≤ grid h ∧ grid h ≤ 1 / 4 := by
  have hr : 1 ≤ resetBound := le_max_left _ _
  have hc : 1 ≤ cornerD := by unfold cornerD cornerFactor modFactor; linarith
  have ht := (cornerScalesNonneg d).1
  have H := (refinementBounds d).2.2.1
  have hg := (refinementBounds d).2.1
  have hτ : tau ≤ 1 / 4 := min_le_left _ _
  unfold mergeTest at H
  refine ⟨?_, ?_, le_mul_of_one_le_left ht (by norm_num [gridFactor]), by linarith⟩
  · exact mul_le_mul_of_nonneg_right (le_mul_of_one_le_right (by linarith) hc) d.nonneg
  · rw [t, mul_assoc]
    exact le_mul_of_one_le_left (mul_nonneg (by linarith) d.nonneg) hr

variable [FiniteDimensional ℝ A]

/-- An old coordinate vector supported on a set is almost fixed by the corner projection. -/
private theorem projectDiagonal (C : Finset (Fin r)) (b : Diag r) (hb : ∀ i ∉ C, b i = 0) :
    ‖d.Q C (d.map b) - d.map b‖ ≤ grid h * ‖b‖ := by
  let c : Diag r := fun j ↦ if j ∈ C then 1 else 0
  let z := d.map b
  let L := m (d.p C)
  have hc : ‖c‖ ≤ 1 := (pi_norm_le_iff_of_nonneg zero_le_one).2 fun i ↦ by
    by_cases hi : i ∈ C <;> simp [c, hi]
  have hcb : c * b = b := by
    ext j
    by_cases hj : j ∈ C <;> simp [c, hj, hb]
  obtain ⟨hδ, _, ht, hg⟩ := refinementScales d
  have hh := (refinementBounds d).1
  have hδ₀ : 0 ≤ resetBound * h := mul_nonneg
    ((by norm_num : (0 : ℝ) ≤ 1).trans (le_max_left _ _)) d.nonneg
  have hz : ‖z‖ ≤ 2 * ‖b‖ := (d.incl.norm_le b).trans
    (mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg _))
  have hp : ‖d.p C‖ ≤ 2 := (d.incl.norm_le c).trans (by
    calc
      _ ≤ (1 + resetBound * h) * 1 := mul_le_mul_of_nonneg_left hc (by linarith)
      _ ≤ 2 := by linarith)
  have hL (y : A) : ‖L y‖ ≤ 4 * ‖y‖ := (d.algebra.norm_mul_le _ _).trans
    (mul_le_mul_of_nonneg_right ((mul_le_mul (by linarith : 1 + h ≤ 2) hp
      (norm_nonneg _) (by norm_num)).trans (by norm_num)) (norm_nonneg _))
  have hres : ‖L z - z‖ ≤ resetBound * h * ‖b‖ := by
    have H := d.incl.map_mul c b
    rw [hcb] at H
    exact H.trans (mul_le_mul_of_nonneg_right (by nlinarith [mul_le_mul_of_nonneg_left hc hδ₀])
      (norm_nonneg _))
  let P := (2 : ℕ) • L ^ 2 - L
  have hpoly : P z - z = (2 : ℝ) • L (L z - z) + (L z - z) := by
    simp [P, pow_two, two_smul, map_sub]
    abel
  have hP : ‖P z - z‖ ≤ 9 * (resetBound * h * ‖b‖) := by
    rw [hpoly]
    refine (norm_add_le _ _).trans ?_
    rw [norm_smul]
    rw [Real.norm_of_nonneg (by norm_num)]
    linarith [hL (L z - z)]
  have H := (cornerProjection d C).2.2.2 z
  change ‖d.Q C z - P z‖ ≤ _ at H
  calc
    ‖d.Q C z - z‖ ≤ ‖d.Q C z - P z‖ + ‖P z - z‖ := by
      simpa only [dist_eq_norm] using dist_triangle (d.Q C z) (P z) z
    _ ≤ projectionComparison * t h * (2 * ‖b‖) + 9 * (resetBound * h * ‖b‖) :=
      add_le_add (H.trans (mul_le_mul_of_nonneg_left hz
        (mul_nonneg (by norm_num [projectionComparison]) (hδ₀.trans hδ)))) hP
    _ ≤ _ := by
      have H' : projectionComparison * t h * 2 + 9 * (resetBound * h) ≤ grid h := by
        unfold grid gridFactor projectionComparison
        linarith
      nlinarith [mul_le_mul_of_nonneg_right H' (norm_nonneg b)]

/-- A split idempotent sees the old diagonal through its own scalar coordinate. -/
private theorem diagonalAction (i : Fin r) (u : d.B {i}) (hu : ‖u‖ ≤ 2) (a : Diag r) :
    ‖m (d.map a) u - a i • (u : A)‖ ≤ 1400 * grid h * ‖a‖ := by
  let C := ({i} : Finset (Fin r))ᶜ
  let b := a - a i • (1 : Diag r)
  have hb : ∀ j ∉ C, b j = 0 := by
    intro j hj
    have : j = i := by simpa [C] using hj
    simp [b, this]
  have hsub : m (d.map a) u - a i • (u : A) = m (d.map b) u := by
    simp [b, d.incl.map_unit, d.exactUnit (u : A)]
  rw [hsub]
  let q := (d.Q C).rangeRestrict (d.map b)
  have hq := projectDiagonal d C b hb
  change ‖(q : A) - d.map b‖ ≤ _ at hq
  have hq' : ‖d.map b - (q : A)‖ ≤ grid h * ‖b‖ := (norm_sub_rev ..).trans_le hq
  have hbnd : ‖b‖ ≤ 2 * ‖a‖ := by
    refine (norm_sub_le _ _).trans ?_
    have h1 : ‖(1 : Diag r)‖ ≤ 1 := pi_norm_const_le (ι := Fin r) (1 : ℝ) |>.trans (by simp)
    rw [norm_smul]
    nlinarith [mul_le_mul (norm_le_pi_norm a i) h1 (norm_nonneg _) (norm_nonneg _)]
  obtain ⟨hδ, _, ht, hg⟩ := refinementScales d
  obtain ⟨hh, hg₀, _⟩ := refinementBounds d
  have hqb : ‖q‖ ≤ 3 * ‖b‖ := by
    change ‖(q : A)‖ ≤ _
    have H := norm_sub_norm_le (q : A) (d.map b)
    have H' := d.incl.norm_le b
    nlinarith [mul_le_mul_of_nonneg_right (show grid h + (1 + resetBound * h) ≤ 3 by linarith)
      (norm_nonneg b)]
  have hd : Disjoint C {i} := disjoint_compl_left
  have H := crossProduct d C {i} hd q u
  have Herr := d.algebra.norm_mul_le (d.map b - (q : A)) u
  have hdecomp : m (d.map b) u = m (d.map b - (q : A)) u + m q u := by simp
  rw [hdecomp]
  refine (norm_add_le _ _).trans ((add_le_add Herr H).trans ?_)
  have Hb : 0 ≤ 1 + h := by linarith [d.nonneg]
  have H₁ : (1 + h) * ‖d.map b - (q : A)‖ * ‖(u : A)‖ ≤
      2 * (grid h * ‖b‖) * 2 := by gcongr <;> first | exact hu | linarith
  have H₂ : crossBound * grid h * ‖q‖ * ‖u‖ ≤ 110 * grid h * (3 * ‖b‖) * 2 := by
    unfold crossBound
    gcongr
  nlinarith [mul_le_mul_of_nonneg_left hbnd hg₀,
    mul_nonneg hg₀ (norm_nonneg a)]

/-- The product estimate for the split-coordinate formula in the ambient product. -/
private theorem refinedProduct (i : Fin r) (u : d.B {i}) (hsq : d.diamond {i} u u = u)
    (hn : ‖u‖ ≤ 2) (x y : Diag (r + 1)) :
    ‖m (refineMap d i u x) (refineMap d i u y) - refineMap d i u (x * y)‖ ≤
      10000 * grid h * ‖x‖ * ‖y‖ := by
  let a : Diag r := fun j ↦ x j.succ
  let b : Diag r := fun j ↦ y j.succ
  let α := x 0 - a i
  let β := y 0 - b i
  have ha : ‖a‖ ≤ ‖x‖ := (pi_norm_le_iff_of_nonneg (norm_nonneg _)).2
    fun j ↦ norm_le_pi_norm x j.succ
  have hb : ‖b‖ ≤ ‖y‖ := (pi_norm_le_iff_of_nonneg (norm_nonneg _)).2
    fun j ↦ norm_le_pi_norm y j.succ
  have hα : ‖α‖ ≤ 2 * ‖x‖ := (norm_sub_le _ _).trans (by
    linarith [norm_le_pi_norm x 0, norm_le_pi_norm x i.succ])
  have hβ : ‖β‖ ≤ 2 * ‖y‖ := (norm_sub_le _ _).trans (by
    linarith [norm_le_pi_norm y 0, norm_le_pi_norm y i.succ])
  let D := m (d.map a) (d.map b) - d.map (a * b)
  let E := m (d.map a) u - a i • (u : A)
  let F := m (d.map b) u - b i • (u : A)
  let G := m u u - (u : A)
  have heq : m (refineMap d i u x) (refineMap d i u y) - refineMap d i u (x * y) =
      D + β • E + α • F + (α * β) • G := by
    simp only [refineMap_apply, map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply,
      Pi.mul_apply, D, E, F, G, α, β, a, b, smul_sub, smul_add, smul_smul]
    rw [d.algebra.comm (u : A) (d.map _)]
    module
  have hcomp := (cornerAlgebra d {i} (Finset.singleton_nonempty i)).2.2 u u
  rw [hsq, norm_sub_rev] at hcomp
  obtain ⟨hd, hc, ht, _⟩ := refinementScales d
  have hg := (refinementBounds d).2.1
  have hδ₀ : 0 ≤ resetBound * h := mul_nonneg
    ((by norm_num : (0 : ℝ) ≤ 1).trans (le_max_left _ _)) d.nonneg
  have hc₀ : 0 ≤ cornerD * h := by
    have H := d.nonneg
    have H' : 0 ≤ resetBound := (by norm_num : (0 : ℝ) ≤ 1).trans (le_max_left _ _)
    unfold cornerD cornerFactor modFactor
    positivity
  have HD : ‖D‖ ≤ grid h * ‖x‖ * ‖y‖ := (d.incl.map_mul a b).trans (by gcongr; exact hd.trans ht)
  have HE : ‖β • E‖ ≤ (2 * ‖y‖) * (1400 * grid h * ‖x‖) := by
    rw [norm_smul]
    exact mul_le_mul hβ ((diagonalAction d i u hn a).trans (by gcongr))
      (norm_nonneg _) (by positivity)
  have HF : ‖α • F‖ ≤ (2 * ‖x‖) * (1400 * grid h * ‖y‖) := by
    rw [norm_smul]
    exact mul_le_mul hα ((diagonalAction d i u hn b).trans (by gcongr))
      (norm_nonneg _) (by positivity)
  have HG : ‖(α * β) • G‖ ≤ (2 * ‖x‖ * (2 * ‖y‖)) * (grid h * 2 * 2) := by
    rw [norm_smul, norm_mul]
    exact mul_le_mul (mul_le_mul hα hβ (norm_nonneg _) (by positivity))
      (hcomp.trans (by gcongr; exact hc.trans ht)) (norm_nonneg _) (by positivity)
  rw [heq]
  linarith [norm_add_le D (β • E), norm_add_le (D + β • E) (α • F),
    norm_add_le (D + β • E + α • F) ((α * β) • G), mul_nonneg (mul_nonneg hg (norm_nonneg x))
      (norm_nonneg y)]

/-- Splitting a singleton unit yields a larger diagonal via the map which assigns the
new coordinate to the first piece and leaves the second piece on the old coordinate. -/
theorem splitEligible (i : Fin r) (u v : d.B {i})
    (hs : u + v = d.unit {i}) (hsq : d.diamond {i} u u = u)
    (hn : ∀ z ∈ [u, v], (1 + cornerD * h)⁻¹ ≤ ‖z‖ ∧ ‖z‖ ≤ 1 + 4 / 3 * (cornerD * h)) :
    ∃ f : Diag (r + 1) →ₗ[ℝ] A, IsApproxIncl tau (· * ·) 1 (fun x y ↦ m x y) e f := by
  have hD : cornerD * h ≤ 1 / 4 := by
    exact (cornerThresholds d).2.1.trans (by norm_num [peirceRadius])
  have hR : 0 ≤ resetBound := (by norm_num : (0 : ℝ) ≤ 1).trans (le_max_left _ _)
  have hc : 0 ≤ cornerD * h := by
    have := d.nonneg
    unfold cornerD cornerFactor modFactor
    positivity
  have hlo : 1 / 2 ≤ (1 + cornerD * h)⁻¹ := by
    rw [← one_div, le_div_iff₀ (by linarith)]
    linarith
  have hu' := hn u (by simp)
  have hv' := hn v (by simp)
  refine ⟨refineMap d i u, refinedIncl d _ ?_ (refinedProduct d i u hsq (by linarith [hu'.2])) ?_⟩
  · simpa [refineMap_apply, Pi.one_def] using d.incl.map_unit
  · intro j
    cases j using Fin.cases with
    | zero =>
      have he : (fun k : Fin r ↦ (Pi.single 0 (1 : ℝ) : Diag (r + 1)) k.succ) = 0 := by
        ext k
        simp
      rw [refineMap_apply, he, map_zero]
      simpa using hlo.trans hu'.1
    | succ j =>
      have he : (fun k : Fin r ↦ (Pi.single j.succ (1 : ℝ) : Diag (r + 1)) k.succ) =
          Pi.single j 1 := by
        ext k
        by_cases hk : k = j <;> simp [hk, Fin.succ_inj]
      by_cases hj : j = i
      · subst j
        have hsum : d.p {i} + -(u : A) = (v : A) := by
          have H := congrArg Subtype.val hs
          change (u : A) + v = d.Q {i} (d.p {i}) at H
          rw [(cornerProjection d {i}).2.1] at H
          rw [← H]
          abel
        simpa [refineMap_apply, he, Pi.single_eq_of_ne (Fin.succ_ne_zero i).symm,
          atomImage, hsum] using hlo.trans hv'.1
      · have H := d.incl.norm_ge (Pi.single j 1)
        rw [Pi.norm_single, norm_one, mul_one] at H
        have hR' := (refinementBounds d).2.2.2
        unfold splitRadius at hR'
        have H' : 1 / 2 ≤ ‖d.map (Pi.single j 1)‖ := by linarith
        simpa [refineMap_apply, he, Pi.single_eq_of_ne (Fin.succ_ne_zero j).symm,
          Pi.single_eq_of_ne (show i.succ ≠ j.succ by simpa using Ne.symm hj)] using H'

end AlmostIdempotent.N2
