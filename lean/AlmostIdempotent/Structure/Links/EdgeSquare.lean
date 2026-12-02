/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.Links.Localization
import Mathlib.Analysis.Normed.Module.HahnBanach
import Mathlib.Analysis.Normed.Module.Normalize
import Mathlib.Tactic.Module

/-!
# Scalar squares on the mixed range

## Implementation notes

On the unit sphere, approximate a square by a multiple of the sum of its endpoints.
The square-sum inequality determines the sign of that multiple. A norming functional at
the endpoint sum then extracts a symmetric bilinear form without making any choices
depending on its two arguments.
-/

@[expose] public section

namespace AlmostIdempotent.N2.Links

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A] [FiniteDimensional ℝ A]
variable {m : Product A} {e : A} {h : ℝ} {r : ℕ} (d : Diagonal m e h r)

/-- Unit-edge scalar localization (effective 2, before (4)). The even polarization gives
the two singleton components, then testing the Jordan commutator at the first atom
bounds the difference of their scalar coefficients. -/
theorem unitScalarSquare (hm : d.Maximal) {i j : Fin r} (hij : i ≠ j)
    (x : d.E {i} {j}) (hx : ‖x‖ = 1) :
    ∃ a : ℝ, ‖m x x - a • d.p {i, j}‖ ≤ 10 ^ 5 * grid h := by
  let p := d.p {i}
  let q := d.p {j}
  let X : A := x
  let C := commutator m
  have hx' : ‖X‖ = 1 := hx
  obtain ⟨hp, hq, _⟩ := mixedAction d {i} {j} ∅ (by simpa using hij) (by simp) (by simp) x
  rw [hx, mul_one] at hp hq
  let ep := m p X - (1 / 2 : ℝ) • X
  let eq := m q X - (1 / 2 : ℝ) • X
  have hp' : ‖p‖ ≤ 1.25 := by linarith [d.p_norm_le {i}, d.distortion_le]
  have hq' : ‖q‖ ≤ 1.25 := by linarith [d.p_norm_le {j}, d.distortion_le]
  have hs := d.nonneg.trans (gridBounds d).1
  obtain ⟨a, b, ha, hb, H⟩ := squareDecomposition d hm hij X hx' hp hq
  let v := a • p + b • q
  have herr : ‖C X (m X X - v) p‖ ≤ 800 * grid h := by
    refine ((C X (m X X - v)).le_opNorm p).trans ?_
    have hC := commBound d X (m X X - v)
    rw [hx'] at hC
    have H' : ‖C X (m X X - v)‖ ≤ 615 * grid h := by linarith
    linarith [mul_le_mul H' hp' (norm_nonneg p) (mul_nonneg (by norm_num) hs)]
  have hj : ‖C X (m X X) p‖ ≤ 2 * grid h := by
    refine ((C X (m X X)).le_opNorm p).trans ?_
    have hC := jordanBound d X
    rw [hx', one_pow, mul_one] at hC
    linarith [mul_le_mul hC hp' (norm_nonneg p) d.nonneg, (gridBounds d).1]
  have hv : ‖C X v p‖ ≤ 802 * grid h := by
    have hid : C X v p = C X (m X X) p - C X (m X X - v) p := by simp
    rw [hid]
    linarith [norm_sub_le (C X (m X X) p) (C X (m X X - v) p)]
  have htest (z : A) (hz : ‖z‖ ≤ 1.25) : ‖m z ep‖ ≤ 2 * grid h := by
    refine (mulBound d ..).trans ?_
    calc
      _ ≤ 1.1 * 1.25 * grid h := by gcongr
      _ ≤ _ := by linarith
  have htest' (z : A) (hz : ‖z‖ ≤ grid h) : ‖m X z‖ ≤ 1.1 * grid h := by
    refine (mulBound d ..).trans ?_
    rw [hx', mul_one]
    gcongr
  have hhalf (z : A) (hz : ‖z‖ ≤ grid h) : ‖(1 / 2 : ℝ) • z‖ ≤ grid h := by
    rw [norm_smul, Real.norm_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 2)]
    linarith
  have h₁ : ‖C X p p - (1 / 4 : ℝ) • X‖ ≤ 5 * grid h := by
    have hid : C X p p - (1 / 4 : ℝ) • X =
        m X (m p p - p) + (1 / 2 : ℝ) • ep - m p ep := by
      change m X (m p p) - m p (m X p) - _ = _
      simp only [ep, map_sub, map_smul, d.algebra.comm X p]
      module
    rw [hid]
    refine (norm_sub_le ..).trans ?_
    linarith [norm_add_le (m X (m p p - p)) ((1 / 2 : ℝ) • ep),
      htest' _ ((d.residual_le {i}).trans (gridBounds d).2.1), hhalf _ hp, htest p hp']
  have h₂ : ‖C X q p + (1 / 4 : ℝ) • X‖ ≤ 5 * grid h := by
    have hid : C X q p + (1 / 4 : ℝ) • X =
        m X (m p q) - m q ep - (1 / 2 : ℝ) • eq := by
      change m X (m q p) - m q (m X p) + _ = _
      simp only [ep, eq, map_sub, map_smul, d.algebra.comm X p, d.algebra.comm q p]
      module
    rw [hid]
    refine (norm_sub_le ..).trans ?_
    linarith [norm_sub_le (m X (m p q)) (m q ep), htest q hq', hhalf _ hq,
      htest' _ ((disjointAtoms d {i} {j} (by simpa using hij)).trans (gridBounds d).2.1)]
  have hbnd : |a - b| ≤ 4000 * grid h := by
    let u := C X p p - (1 / 4 : ℝ) • X
    let w := C X q p + (1 / 4 : ℝ) • X
    have hid : ((a - b) * (1 / 4)) • X = C X v p - a • u - b • w := by
      simp only [v, u, w, map_add, map_smul, add_apply, smul_apply]
      module
    have H' := norm_sub_le (C X v p - a • u) (b • w)
    have H'' := norm_sub_le (C X v p) (a • u)
    rw [← hid, norm_smul, Real.norm_eq_abs, abs_mul, hx', mul_one, norm_smul,
      Real.norm_eq_abs] at H'
    rw [norm_smul, Real.norm_eq_abs] at H''
    norm_num at H'
    linarith [mul_le_mul ha h₁ (norm_nonneg u) (by norm_num : (0 : ℝ) ≤ 4),
      mul_le_mul hb h₂ (norm_nonneg w) (by norm_num : (0 : ℝ) ≤ 4)]
  refine ⟨a, ?_⟩
  have hid : m X X - a • d.p {i, j} = (m X X - v) - (a - b) • q := by
    simp only [pairSum d hij, smul_add, v, p, q, sub_smul]
    abel
  change ‖m X X - _‖ ≤ _
  rw [hid]
  refine (norm_sub_le ..).trans ?_
  rw [norm_smul, Real.norm_eq_abs]
  linarith [mul_le_mul hbnd hq' (norm_nonneg q) (mul_nonneg (by norm_num) hs)]

omit [FiniteDimensional ℝ A] in
/-- A unit square close to a multiple of a partial sum has positive coefficient. -/
private theorem scalarPositive (S : Finset (Fin r)) (hs : S.Nonempty) (x : A) (hx : ‖x‖ = 1)
    (a : ℝ) (ha : ‖m x x - a • d.p S‖ ≤ 10 ^ 5 * grid h) : 0 < a := by
  obtain ⟨hh, hd, hg⟩ := gridBounds d
  let p := d.p S
  have hp : 3 / 4 ≤ ‖p‖ := by linarith [partialNormLower d S hs, d.distortion_le]
  have hp' : ‖p‖ ≤ 5 / 4 := by linarith [d.p_norm_le S, d.distortion_le]
  have hx₀ : 1 - h ≤ ‖m x x‖ := by simpa [hx] using d.algebra.norm_sq_ge x
  have hx₁ : ‖m x x‖ ≤ 1 + h := by simpa [hx] using d.algebra.norm_mul_le x x
  have hnorm := norm_sub_norm_le (a • p) (m x x)
  rw [norm_sub_rev, norm_smul, Real.norm_eq_abs] at hnorm
  have hmag : |a| ≤ 2 := by
    linarith [mul_le_mul_of_nonneg_left hp (abs_nonneg a)]
  by_contra! hneg
  let y := Real.sqrt (-a) • p
  have hroot := Real.sq_sqrt (neg_nonneg.mpr hneg)
  have hy : m y y = (-a) • m p p := by
    simp only [y, map_smul, LinearMap.smul_apply, smul_smul, ← sq, hroot]
  have hy' : ‖y‖ ^ 2 ≤ 4 := by
    rw [abs_of_nonpos hneg] at hmag
    simp only [y, norm_smul, Real.norm_eq_abs, abs_of_nonneg (Real.sqrt_nonneg _), mul_pow, hroot]
    calc
      -a * ‖p‖ ^ 2 ≤ 2 * (5 / 4 : ℝ) ^ 2 := by gcongr
      _ ≤ _ := by norm_num
  have hres : ‖(-a) • (m p p - p)‖ ≤ 2 * (resetBound * h) := by
    rw [norm_smul, Real.norm_eq_abs, abs_neg]
    gcongr
    exact d.residual_le S
  have hsum : m x x + m y y = (m x x - a • p) + (-a) • (m p p - p) := by
    rw [hy, smul_sub, neg_smul, neg_smul]
    abel
  have htest := d.algebra.norm_sq_le_norm_add x y
  rw [hsum, hx, one_pow] at htest
  linarith [norm_add_le (m x x - a • p) ((-a) • (m p p - p)),
    mul_le_mul_of_nonneg_left hy' d.nonneg]

/-- The norming functional and the ambient square satisfy (4) on the sphere. -/
private theorem unitFormEstimates (hm : d.Maximal) {i j : Fin r} (hij : i ≠ j)
    (f : A →L[ℝ] ℝ) (hf : ‖f‖ ≤ 1) (hfp : f (d.p {i, j}) = ‖d.p {i, j}‖)
    (x : d.E {i} {j}) (hx : ‖x‖ = 1) :
    |f (m x x) - 1| ≤ edgeError h ∧ ‖m x x - d.p {i, j}‖ ≤ edgeError h := by
  let p := d.p {i, j}
  let y := m (x : A) x
  obtain ⟨a, ha⟩ := unitScalarSquare d hm hij x hx
  have hp := scalarPositive d {i, j} (by simp) x hx a ha
  have hnorm : |‖y‖ - a * ‖p‖| ≤ 10 ^ 5 * grid h := by
    simpa [norm_smul, Real.norm_eq_abs, abs_of_pos hp] using
      (abs_norm_sub_norm_le y (a • p)).trans ha
  have hfun : |f y - a * ‖p‖| ≤ 10 ^ 5 * grid h := by
    have H := (f.le_opNorm (y - a • p)).trans
      ((mul_le_mul_of_nonneg_right hf (norm_nonneg _)).trans (by simpa using ha))
    simpa [p, map_sub, map_smul, hfp, Real.norm_eq_abs] using H
  have hx' : ‖(x : A)‖ = 1 := hx
  have hx₀ : 1 - h ≤ ‖y‖ := by simpa [y, hx'] using d.algebra.norm_sq_ge (x : A)
  have hx₁ : ‖y‖ ≤ 1 + h := by simpa [y, hx'] using d.algebra.norm_mul_le (x : A) x
  obtain ⟨hh, hd, _⟩ := gridBounds d
  obtain ⟨hl, hu⟩ := abs_le.mp hnorm
  obtain ⟨hl', hu'⟩ := abs_le.mp hfun
  constructor
  · apply abs_le.mpr
    constructor <;> unfold edgeError edgeFactor <;> linarith
  · have hb : |(a - 1) * ‖p‖| ≤ (10 ^ 5 + 2) * grid h := by
      rw [sub_mul, one_mul]
      apply abs_le.mpr
      constructor <;> linarith [partialNormLower d {i, j} (by simp), d.p_norm_le {i, j}]
    rw [abs_mul, abs_of_nonneg (norm_nonneg p)] at hb
    have H := norm_add_le (y - a • p) ((a - 1) • p)
    rw [norm_smul, Real.norm_eq_abs] at H
    have hid : y - a • p + (a - 1) • p = y - p := by rw [sub_smul, one_smul]; abel
    rw [hid] at H
    change ‖y - p‖ ≤ _
    unfold edgeError edgeFactor
    linarith [d.nonneg]

/-- A single norming functional at the two-atom sum gives the required bilinear form. -/
theorem hasEdgeForm (hm : d.Maximal) {i j : Fin r} (hij : i ≠ j) :
    ApproxHurwitz.HasEdgeForm d (i, j) := by
  obtain ⟨f, hf, hfp⟩ := exists_dual_vector'' ℝ (d.p {i, j})
  let E := d.E {i} {j}
  let g := (m.compl₁₂ E.subtype E.subtype).compr₂ f.toLinearMap
  refine ⟨g, fun x y ↦ congrArg f (d.algebra.comm (x : A) y), ?_⟩
  intro x
  by_cases hz : x = 0
  · subst x
    simp [g]
  let w := NormedSpace.normalize x
  have hw : ‖w‖ = 1 := NormedSpace.norm_normalize hz
  obtain ⟨hg, hs⟩ := unitFormEstimates d hm hij f hf hfp w hw
  change |g w w - 1| ≤ _ at hg
  have hsmall : edgeError h < 1 := by
    unfold edgeError edgeFactor
    linarith [(gridBounds d).2.2]
  have hpos : 0 < g w w := by linarith [(abs_le.mp hg).1]
  have heq : ‖x‖ • w = x := NormedSpace.norm_smul_normalize x
  have hq : g x x = ‖x‖ ^ 2 * g w w := by
    calc
      _ = g (‖x‖ • w) (‖x‖ • w) := congrArg₂ (fun u v ↦ g u v) heq.symm heq.symm
      _ = _ := by simp [sq, mul_assoc]
  have hx : (x : A) = ‖x‖ • (w : A) := congrArg Subtype.val heq.symm
  have hsq : m x x - ‖x‖ ^ 2 • (d.p {i} + d.p {j}) =
      ‖x‖ ^ 2 • (m w w - d.p {i, j}) := by
    rw [← pairSum d hij, hx]
    simp only [map_smul, LinearMap.smul_apply, smul_smul, ← sq, smul_sub]
  rw [hq]
  refine ⟨fun _ ↦ mul_pos (sq_pos_of_pos (norm_pos_iff.mpr hz)) hpos, ?_, ?_⟩
  · rw [← mul_sub_one, abs_mul, abs_of_nonneg (sq_nonneg _), mul_comm (edgeError h)]
    gcongr
  · rw [hsq, norm_smul, Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _), mul_comm (edgeError h)]
    gcongr

end AlmostIdempotent.N2.Links
