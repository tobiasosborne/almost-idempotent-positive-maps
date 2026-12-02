/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.ColumnCompression
public import AlmostIdempotent.Structure.Column.Dimensions
public import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
public import Mathlib.LinearAlgebra.Complex.FiniteDimensional

/-!
# Whole-column extension (t2-effective 5.3, 6–7)

The new corner and the old support both use the original ambient space.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

open scoped Quaternion

variable {K : Type} [Ring K] [StarRing K] [Algebra ℝ K] [StarModule ℝ K]
variable [∀ n, HermMat.StandardCase K n] [Nontrivial K]

-- Use the inherited norm, as in the signatures of the linear isometries and inclusion bounds.
attribute [local instance 2000] NormedAddCommGroup.toNorm

/-- Compose a dictionary isomorphism with an exact change of source coordinates. -/
private theorem precomposeIncl {J M V : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J]
    [NormedAddCommGroup M] [NormedSpace ℝ M] [NormedAddCommGroup V] [NormedSpace ℝ V]
    [One J] [Mul J] [One M] [Mul M] {δ : ℝ} {μ : Product V} {u : V}
    (f : J ≃ₗᵢ[ℝ] M) (hu : f 1 = 1) (hm : ∀ x y, f (x * y) = f x * f y)
    (w : M ≃ₗ[ℝ] V) (hw : IsApproxIncl δ (· * ·) 1 (fun x y ↦ μ x y) u w.toLinearMap) :
    IsApproxIncl δ (· * ·) 1 (fun x y ↦ μ x y) u (f.toLinearEquiv.trans w).toLinearMap where
  map_unit := by simpa [hu] using hw.map_unit
  norm_ge x := by simpa using hw.norm_ge (f x)
  norm_le x := by simpa using hw.norm_le (f x)
  map_mul x y := by simpa [hm] using hw.map_mul (f x) (f y)

omit [Algebra ℝ K] [StarModule ℝ K] [∀ n, HermMat.StandardCase K n] [Nontrivial K] in
/-- Each standard diagonal matrix unit is the projection onto its coordinate line. -/
private theorem rankOne_diagonalEntry {n : ℕ} (a : Fin n) : RankOne (diagonalEntry (K := K) a) := by
  refine ⟨fun i ↦ if i = a then 1 else 0, ?_, ?_⟩
  · simp [apply_ite]
  · intro i j
    by_cases hi : i = a <;> by_cases hj : j = a <;> by_cases hij : i = j <;>
      simp_all [diagonalEntry]

/-- Rotate the first source coordinate onto the cut using a Hermitian symmetry (effective 6.1).
Conjugation by the symmetry preserves the unit, product and Jordan norm. -/
private theorem adaptAnchor {n : ℕ} (hn : 3 ≤ n) (S : Finset (Fin r))
    (α : HermMat K n ≃ₗ[ℝ] d.B S)
    (ha : IsApproxIncl (t h) (· * ·) 1 (fun x y ↦ d.diamond S x y) (d.unit S) α.toLinearMap)
    (c : HermMat K n) (hc : RankOne c) (spec : HermitianSpectralTheorem K)
    (refl : ReflectionTest K) :
    ∃ (a b : Fin n) (f : HermMat K n ≃ₗ[ℝ] d.B S), a ≠ b ∧
      IsApproxIncl (t h) (· * ·) 1 (fun x y ↦ d.diamond S x y) (d.unit S) f.toLinearMap ∧
      f (diagonalEntry a) = α c := by
  let a : Fin n := ⟨0, by omega⟩
  let b : Fin n := ⟨1, by omega⟩
  obtain ⟨z, hz, _, hmove⟩ := refl n _ c (rankOne_diagonalEntry a) hc
  obtain ⟨g, hg, hg', hgmove⟩ := reflectionChange spec z hz
  exact ⟨a, b, g.toLinearEquiv.trans α, by simp [a, b], precomposeIncl g hg hg' α ha,
    congrArg α ((hgmove _).trans hmove)⟩

omit [FiniteDimensional ℝ A] in
include d in
/-- Simultaneous smallness for the square and reflection tests. -/
private theorem columnScales : 0 ≤ cornerD * h ∧ cornerD * h ≤ t h ∧
    0 ≤ columnFactor * grid h ∧ columnFactor * grid h + t h ≤ 1 / 1000 := by
  have hs := d.small
  have hh := d.nonneg
  have hreset := resetParameters.1
  -- The headline bound has the fixed exponent 1105.
  set_option exponentiation.threshold 1106 in
    refine ⟨?_, ?_, ?_, ?_⟩
    all_goals norm_num [columnFactor, certM, tableCost, grid, gridFactor, t, cornerD,
      cornerFactor, modFactor, hreset, coordinateBound, workingDefect, workFactor, n2Threshold] at *
    all_goals linarith

omit [FiniteDimensional ℝ A] in
include d in
/-- The whole-column tolerance stays strictly below one on the effective interval. -/
private theorem column_small : columnTest * (columnFactor * grid h + t h) < 1 := by
  unfold columnTest
  linarith [(columnScales d).2.2.2]

omit [Nontrivial K] in
/-- The projected image of the distinguished old atom still has norm at least nine tenths. -/
private theorem oldAtomLower (D : AdaptedColumn d K) (re : K →ₗ[ℝ] ℝ) :
    9 / 10 ≤ ‖D.map re (diagonalEntry D.a.castSucc)‖ := by
  let S := insert D.j D.S
  let p := d.p {D.i}
  let x : A := D.α (diagonalEntry D.a)
  have H := anchorBounds d
  have hs₀ := H.nonneg
  have hi : D.i ∈ S := Finset.mem_insert_of_mem D.oldVertex
  have h1 := projection_sub d S p
  have h2 := partialSum_mul_atom d S D.i hi
  change ‖m (d.p S) p - p‖ ≤ _ at h2
  grw [partialSum_norm d {D.i}, h2] at h1
  have h3 := (cornerProjection d S).2.2.1 (x - p)
  rw [map_sub] at h3
  have hx : ‖x - p‖ ≤ 170 * grid h := D.anchor
  rw [projectionBound] at h3
  grw [hx] at h3
  have h4 := norm_sub_le_norm_sub_add_norm_sub (d.Q S x) (d.Q S p) p
  have h5 := norm_le_norm_sub_add p (d.Q S x)
  rw [norm_sub_rev] at h5
  change 9 / 10 ≤ ‖(D.map re (diagonalEntry D.a.castSucc) : A)‖
  rw [projectedColumn_diagonal]
  change 9 / 10 ≤ ‖d.Q S x‖
  linarith [atom_norm_ge d D.i, H.small, H.diagonal]

/-- Apply the maximizing rank-one and sign tests to the projected map. Reflections transport
the lower bound on the old distinguished line to the maximizing line (effective 6.1). -/
private theorem normTestColumn (D : AdaptedColumn d K) (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1)
    (spec : HermitianSpectralTheorem K) (refl : ReflectionTest K)
    {s : ModelSpec} (coords : SameModel (HermMat K (D.n + 1)) (JBModel s))
    (hprod : ∀ X Y, D.Bound re columnFactor X Y) :
    IsApproxIncl (columnTest * (columnFactor * grid h + t h)) (· * ·) 1
      (fun x y ↦ d.diamond (insert D.j D.S) x y) (d.unit (insert D.j D.S)) (D.map re) := by
  let w := D.map re
  let C := d.diamond (insert D.j D.S)
  let β := columnFactor * grid h
  let v := cornerD * h
  let δ := columnTest * (β + t h)
  obtain ⟨hv, hvt, hβ, hbt⟩ := columnScales d
  change 0 ≤ v at hv
  change v ≤ t h at hvt
  change 0 ≤ β at hβ
  change β + t h ≤ _ at hbt
  have hδ : δ = 16 * (β + t h) := rfl
  have hc := (cornerAlgebra d (insert D.j D.S) (Finset.insert_nonempty ..)).1
  change IsNormApproxJB v C _ at hc
  have hu := projectedColumn_unit d _ _ D.newVertex re hr D.a D.b D.α D.incl.map_unit D.link
  change w 1 = _ at hu
  have hp (x y) : ‖C (w x) (w y) - w (x * y)‖ ≤ β * ‖x‖ * ‖y‖ := hprod x y
  obtain ⟨hmul, hsign⟩ := classicalModelTests coords
  have hl (x : HermMat K (D.n + 1)) (hx : ‖x‖ = 1) :
      ∃ f, ‖f‖ = 1 ∧ (x * f = f ∨ x * f = -f) ∧ 1 / 12 ≤ ‖w f‖ := by
    obtain ⟨f, hrf, hf, he⟩ := maximizingRankOne spec x hx
    refine ⟨f, hf, he, ?_⟩
    let f₀ := diagonalEntry (K := K) D.a.castSucc
    obtain ⟨z, hz, hzn, hmove⟩ := refl _ f f₀ hrf (rankOne_diagonalEntry _)
    change ‖z‖ = 1 at hzn
    change ‖f‖ = 1 at hf
    have hzz := hp z z
    rw [hz, hu, hzn] at hzz
    have hzl := hc.norm_sq_ge (w z)
    have hzu := norm_le_norm_sub_add (C (w z) (w z)) (d.unit (insert D.j D.S))
    have heu := (abs_le.mp hc.norm_unit).2
    have hwz : ‖w z‖ ≤ 2 := by
      by_contra! hlarge
      nlinarith [sq_nonneg (‖w z‖ - 2), mul_nonneg (show 0 ≤ 1 / 1000 - v by linarith)
        (sq_nonneg ‖w z‖)]
    have hzf := hmul z f
    rw [hzn, hf, mul_one] at hzf
    have image_bound (a b : HermMat K (D.n + 1)) :
        ‖w (a * b)‖ ≤ β * ‖a‖ * ‖b‖ + (1 + v) * ‖w a‖ * ‖w b‖ := by
      have hh := hp a b
      rw [norm_sub_rev] at hh
      exact (norm_le_norm_sub_add _ _).trans (add_le_add hh (hc.norm_mul_le _ _))
    have h₀ : 9 / 10 ≤ ‖w f₀‖ := oldAtomLower d D re
    rw [← hmove, map_sub, map_smul] at h₀
    by_contra! hsmall
    have hv' : 1 + v ≤ 1001 / 1000 := by linarith
    have hb' : β ≤ 1 / 1000 := by linarith
    grw [norm_sub_le, norm_smul, image_bound, image_bound z f, hwz, hzn, hf, hzf, hv',
      hsmall.le, hb'] at h₀
    norm_num at h₀
    have hzA : ‖(w z : A)‖ ≤ 2 := hwz
    grw [hzA, hv'] at h₀
    norm_num at h₀
  have test := projectionNormTest hc (by linarith) hβ (by norm_num : (0 : ℝ) < 1 / 12)
    w hu hp hsign hl
  refine ⟨hu, ?_, ?_, ?_⟩
  · intro x
    refine le_trans (mul_le_mul_of_nonneg_right ?_ (norm_nonneg x)) (test x).1
    change 1 - δ ≤ _
    rw [le_div_iff₀ (by linarith : 0 < 1 + v), hδ]
    nlinarith [mul_nonneg hv (show 0 ≤ β + t h by linarith)]
  · intro x
    refine (test x).2.trans (mul_le_mul_of_nonneg_right ?_ (norm_nonneg x))
    change _ ≤ 1 + δ
    have hd : 0 ≤ δ := by rw [hδ]; linarith
    rw [Real.sqrt_le_left (by linarith), div_le_iff₀ (by linarith)]
    have h1 : 1 + δ ≤ (1 + δ) ^ 2 := by nlinarith [sq_nonneg δ]
    have h2 : (1 + δ) * (1 - v) ≤ (1 + δ) ^ 2 * (1 - v) :=
      mul_le_mul_of_nonneg_right h1 (by linarith)
    nlinarith [mul_nonneg hd (show 0 ≤ 1 / 1000 - v by linarith)]
  · intro x y
    refine (hp x y).trans (mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_right ?_ (norm_nonneg x)) (norm_nonneg y))
    change β ≤ δ
    rw [hδ]
    linarith

/-- Choose a norm-one vector in a nonzero link. -/
private theorem exists_link (i j : Fin r) (hij : i ≠ j) (hl : d.Linked i j) :
    ∃ v : d.E {i} {j}, ‖v‖ = 1 := by
  obtain ⟨x, hx, hn⟩ := Submodule.exists_mem_ne_zero_of_ne_bot (hl.resolve_left hij)
  let v : d.E {i} {j} := ⟨x, hx⟩
  have hv : v ≠ 0 := fun h ↦ hn (congrArg Subtype.val h)
  exact ⟨‖v‖⁻¹ • v, by simp [norm_smul, hv]⟩

/-- A classical coefficient algebra gives exactly the required number of new real coordinates. -/
private theorem classicalExtension [FiniteDimensional ℝ K] (hm : d.Maximal)
    (S : Finset (Fin r)) {j : Fin r} (hj : j ∉ S) (hc : Clique d (insert j S)) (hs : 3 ≤ S.card)
    {i o : Fin r} (hi : i ∈ S) (ho : o ∈ S) (hio : i ≠ o)
    (old : Recognized d S (matrixSpec (d.mixedDim {i} {o}) S.card) (t h))
    (re : K →ₗ[ℝ] ℝ) (hr : re 1 = 1) (hstar : ∀ z : K, star z = z → re z • (1 : K) = z)
    (hdim : Module.finrank ℝ K = d.mixedDim {i} {o})
    (coords : ∀ n, SameModel (HermMat K n) (JBModel (matrixSpec (d.mixedDim {i} {o}) n)))
    (cut : AnchorTest d K) (spec : HermitianSpectralTheorem K) (refl : ReflectionTest K)
    (hprod : ColumnEstimate d K re false columnFactor) :
    Recognized d (insert j S) (matrixSpec (d.mixedDim {i} {o}) (S.card + 1))
      (columnTest * (columnFactor * grid h + t h)) := by
  obtain ⟨α₀, hα₀⟩ := old
  obtain ⟨f, hf, hf'⟩ := coords S.card
  let α := f.toLinearEquiv.trans α₀
  have hα := precomposeIncl f hf hf' α₀ hα₀
  obtain ⟨c, hrc, _, hci⟩ := cut S i hi hs α hα
  obtain ⟨a, b, u, hab, hu, he⟩ := adaptAnchor d hs S α hα c hrc spec refl
  have hij : i ≠ j := fun hh ↦ hj (hh ▸ hi)
  obtain ⟨v, hv⟩ := exists_link d i j hij (hc i (Finset.mem_insert_of_mem hi) j (by simp))
  let D : AdaptedColumn d K := ⟨S, i, j, hi, hj, hc, S.card, rfl, hs, a, b, hab, u, hu,
    by rw [he]; exact hci, v, hv⟩
  have hw := normTestColumn d D re hr spec refl (coords (S.card + 1))
    (fun X Y ↦ bound_of_columnEstimate hprod D X Y (by simp))
  let : FiniteDimensional ℝ (HermMat K S.card) := α.symm.finiteDimensional
  let : FiniteDimensional ℝ (HermMat K (S.card + 1)) :=
    (borderEquiv re hr hstar).symm.finiteDimensional
  have hd : Module.finrank ℝ (HermMat K (S.card + 1)) = Module.finrank ℝ (d.B (insert j S)) := by
    rw [source_finrank_succ re hr hstar, corner_finrank_insert d hm S hj hc hi ho hio,
      α.finrank_eq, hdim]
  have hinj : Function.Injective (D.map re) := by
    apply LinearMap.ker_eq_bot.mp
    apply LinearMap.ker_eq_bot'.mpr
    intro x hx
    have hh := hw.norm_ge x
    rw [hx, norm_zero] at hh
    exact norm_eq_zero.mp (le_antisymm
      (nonpos_of_mul_nonpos_right hh (sub_pos.mpr (column_small d))) (norm_nonneg _))
  have hsurj := (LinearMap.injective_iff_surjective_of_finrank_eq_finrank hd).mp hinj
  let w := LinearEquiv.ofBijective (D.map re) ⟨hinj, hsurj⟩
  obtain ⟨g, hg, hg'⟩ := coords (S.card + 1)
  exact ⟨g.symm.toLinearEquiv.trans w, precomposeIncl g.symm
    (g.injective (by simpa using hg.symm))
    (fun x y ↦ g.injective (by simp [hg'])) w hw⟩

/-- Add one index using the same coefficient field and the dictionary one-projection
(t2-effective 6–7). -/
theorem extendBlock (hm : d.Maximal) (S : Finset (Fin r)) {j : Fin r} (hj : j ∉ S)
    (hc : Clique d (insert j S)) (hs : 3 ≤ S.card) {a b : Fin r} (ha : a ∈ S)
    (hb : b ∈ S) (hab : a ≠ b)
    (old : Recognized d S (matrixSpec (d.mixedDim {a} {b}) S.card) (t h)) :
    Recognized d (insert j S) (matrixSpec (d.mixedDim {a} {b}) (S.card + 1))
      (columnTest * (columnFactor * grid h + t h)) := by
  have hsize : 4 ≤ (insert j S).card := by rw [Finset.card_insert_of_notMem hj]; omega
  have ha' := Finset.mem_insert_of_mem (b := j) ha
  have hb' := Finset.mem_insert_of_mem (b := j) hb
  have hk := triangleDimensions d hm _ hc (by omega) ha' hb' hab
  have hn := quartetExcludesEight d hm _ hc hsize ha' hb' hab
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hk
  obtain ⟨cutR, cutC, cutH⟩ := rankOneAnchor d hm
  obtain ⟨prodR, prodC, prodH⟩ := columnProduct d hm
  rcases hk with hk | hk | hk | hk
  · apply classicalExtension d hm S hj hc hs ha hb hab old LinearMap.id rfl
        (fun z _ ↦ by simp) (by simp [hk]) (fun n ↦ by rw [hk]; exact (matrixModelCoords n).1)
        cutR classicalSpectral.1 classicalReflections.1 prodR
  · apply classicalExtension d hm S hj hc hs ha hb hab old Complex.reCLM.toLinearMap rfl
        (fun z hz ↦ by simpa [Algebra.smul_def] using Complex.conj_eq_iff_re.mp hz)
        (by simp [hk, Complex.finrank_real_complex])
        (fun n ↦ by rw [hk]; exact (matrixModelCoords n).2.1) cutC
        classicalSpectral.2.1 classicalReflections.2.1 prodC
  · apply classicalExtension d hm S hj hc hs ha hb hab old (QuaternionAlgebra.reₗ (-1) 0 (-1)) rfl
        (fun z hz ↦ by simpa [Algebra.smul_def] using (Quaternion.star_eq_self.mp hz).symm)
        (by simp [hk, Quaternion.finrank_eq_four])
        (fun n ↦ by rw [hk]; exact (matrixModelCoords n).2.2.1)
        cutH classicalSpectral.2.2 classicalReflections.2.2 prodH
  · exact (hn hk).elim

end AlmostIdempotent.N2
