/-
Copyright (c) 2026 Tobias Osborne. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Tobias Osborne
-/
module

public import AlmostIdempotent.Structure.BlockTypes
public import AlmostIdempotent.Structure.InitialBlocks.Atom
public import AlmostIdempotent.Structure.InitialBlocks.ModelDimension
public import AlmostIdempotent.Structure.InitialBlocks.PairProjection
public import AlmostIdempotent.Structure.InitialBlocks.TriangleTable
public import AlmostIdempotent.Approx.RankTwo

/-!
# Recognition of one-, two- and three-vertex corners (t2-effective 5)

Triple recognition accepts any clique; the clique can be part of a larger component.
-/

@[expose] public section

namespace AlmostIdempotent.N2

variable {A : Type*} [NormedAddCommGroup A] [NormedSpace ℝ A]

variable [FiniteDimensional ℝ A] {m : Product A} {e : A} {h : ℝ} {r : ℕ}
variable (d : Diagonal m e h r)

omit [FiniteDimensional ℝ A] in
/-- Transport a recognition estimate through an exact isometric algebra identification. -/
theorem SameModel.models {J K : Type*} [NormedAddCommGroup J] [NormedSpace ℝ J] [One J] [Mul J]
    [NormedAddCommGroup K] [NormedSpace ℝ K] [One K] [Mul K] {δ : ℝ} {μ : Product A} {u : A}
    (hc : SameModel J K) (hr : Models J δ μ u) : Models K δ μ u := by
  obtain ⟨c, cu, cm⟩ := hc
  obtain ⟨f, hf⟩ := hr
  refine ⟨c.symm.toLinearEquiv.trans f, ?_⟩
  constructor
  · change f (c.symm 1) = u
    rw [← cu, c.symm_apply_apply]
    exact hf.map_unit
  · intro x
    change (1 - δ) * ‖x‖ ≤ ‖f (c.symm x)‖
    simpa only [LinearEquiv.coe_coe, c.symm.norm_map] using hf.norm_ge (c.symm x)
  · intro x
    change ‖f (c.symm x)‖ ≤ (1 + δ) * ‖x‖
    simpa only [LinearEquiv.coe_coe, c.symm.norm_map] using hf.norm_le (c.symm x)
  · intro x y
    have hcxy : c.symm (x * y) = c.symm x * c.symm y := by
      apply c.injective
      simp [cm]
    change ‖μ (f (c.symm x)) (f (c.symm y)) - f (c.symm (x * y))‖ ≤ _
    rw [hcxy]
    simpa only [LinearEquiv.coe_coe, c.symm.norm_map] using hf.map_mul (c.symm x) (c.symm y)

omit [FiniteDimensional ℝ A] in
/-- The corner defect stays inside the spectral threshold throughout the working interval. -/
private theorem cornerDefect_le_radius (d : Diagonal m e h r) : cornerD * h ≤ peirceRadius := by
  obtain ⟨ht, _, _, hv, hg⟩ := atomScales d
  change 31 * (10 ^ 50 * t h) ≤ peirceRadius at hg
  linarith

/-- Scalar corner recognition (t2-effective 5.1). -/
theorem singletonModel (hm : d.Maximal) (i : Fin r) :
    Recognized d {i} scalarSpec (cornerD * h) := by
  let u := d.unit {i}
  obtain ⟨ha, he, _⟩ := cornerAlgebra d {i} (Finset.singleton_nonempty i)
  have hn := abs_le.mp ha.norm_unit
  have hu : u ≠ 0 := by
    intro hz
    change d.unit {i} = 0 at hz
    simp [hz] at hn
    have bound := cornerDefect_le_radius d
    norm_num [peirceRadius] at bound
    linarith
  let f := LinearMap.toSpanSingleton ℝ (d.B {i}) u
  have onto : Function.Surjective f := by
    intro x
    obtain ⟨a, ha⟩ := Submodule.mem_span_singleton.mp ((scalarSingleton d hm i).le x.property)
    refine ⟨a, Subtype.ext ?_⟩
    change a • d.Q {i} (d.p {i}) = (x : A)
    rwa [(cornerProjection d {i}).2.1]
  let v := LinearEquiv.ofBijective f ⟨LinearMap.ker_eq_bot.mp
    (LinearMap.ker_toSpanSingleton ℝ hu), onto⟩
  apply (smallModelCoords 0).1.models
  refine ⟨v, ?_⟩
  constructor
  · exact one_smul ℝ u
  · intro x
    change (1 - cornerD * h) * ‖x‖ ≤ ‖x • u‖
    rw [norm_smul, mul_comm]
    apply mul_le_mul_of_nonneg_left _ (norm_nonneg x)
    change 1 - cornerD * h ≤ ‖d.unit {i}‖
    linarith [hn.1]
  · intro x
    change ‖x • u‖ ≤ (1 + cornerD * h) * ‖x‖
    rw [norm_smul, mul_comm ‖x‖]
    apply mul_le_mul_of_nonneg_right _ (norm_nonneg x)
    change ‖d.unit {i}‖ ≤ 1 + cornerD * h
    linarith [hn.2]
  · intro x y
    change ‖d.diamond {i} (x • u) (y • u) - (x * y) • u‖ ≤ _
    have huu : d.diamond {i} u u = u := he u
    simp only [map_smul, LinearMap.smul_apply, huu, smul_smul, mul_comm y x, sub_self, norm_zero]
    exact mul_nonneg (mul_nonneg ((abs_nonneg _).trans ha.norm_unit) (norm_nonneg x))
      (norm_nonneg y)

/-- The rank of a scalar singleton, including its nonvanishing. -/
theorem singletonFinrank (hm : d.Maximal) (i : Fin r) : Module.finrank ℝ (d.B {i}) = 1 := by
  obtain ⟨v, _⟩ := singletonModel d hm i
  obtain ⟨c, _⟩ := (smallModelCoords 0).1
  simpa using (c.toLinearEquiv.trans v).finrank_eq.symm

/-- Count the two singleton coordinates and the mixed range. -/
theorem pairFinrank (hm : d.Maximal) {i j : Fin r} (hne : i ≠ j) :
    Module.finrank ℝ (d.B {i, j}) = 2 + d.mixedDim {i} {j} := by
  have H := (gridDimensions d {i} {j} ∅ (by simpa using hne) (by simp) (by simp)).1
  rw [Finset.singleton_union, singletonFinrank d hm, singletonFinrank d hm] at H
  exact H

-- The spectral range lies in a corner subtype with an inherited module structure.
set_option maxRecDepth 4096 in
/-- The projected first atom is an approximate idempotent on the pair corner, and its
two endpoint projections have rank one (t2-effective 5.1). -/
private theorem pairEndpointRanks (hm : d.Maximal) {i j : Fin r} (hne : i ≠ j) :
    let S : Finset (Fin r) := {i, j}
    let p := (d.Q S).rangeRestrict (d.p {i})
    PeirceInput (d.diamond S) (d.unit S) p (cornerD * h) (30 * grid h) ∧
      Module.finrank ℝ (zeroCluster (d.diamond S p)).range = 1 ∧
      Module.finrank ℝ (oneCluster (d.diamond S p)).range = 1 := by
  intro S p
  let q := (d.Q S).rangeRestrict (d.p {j})
  have hi : i ∈ S := by simp [S]
  have hj : j ∈ S := by simp [S]
  have hu : d.p {i} + d.p {j} = d.p S := by
    unfold Diagonal.p
    rw [← map_add]
    congr 1
    ext l
    by_cases h : l = i <;> by_cases h' : l = j <;> simp_all [S]
  have hpq : p + q = d.unit S := by
    change (d.Q S).rangeRestrict _ + (d.Q S).rangeRestrict _ = (d.Q S).rangeRestrict (d.p S)
    rw [← map_add, hu]
  have hc : 1 - d.diamond S p = d.diamond S q := by
    apply LinearMap.ext
    intro x
    have H := (cornerAlgebra d S ⟨i, hi⟩).2.1 x
    rw [← hpq, map_add, LinearMap.add_apply] at H
    change x - d.diamond S p x = d.diamond S q x
    exact sub_eq_iff_eq_add.mpr (by rw [add_comm]; exact H.symm)
  refine ⟨projectedAtomPeirce d S hi, ?_, ?_⟩
  · change Module.finrank ℝ (oneCluster (1 - d.diamond S p)).range = 1
    rw [hc]
    exact le_antisymm (atomOneCluster_rank_le d S hj (singletonFinrank d hm j))
      (atomOneCluster_rank_pos d S hj)
  · exact le_antisymm (atomOneCluster_rank_le d S hi (singletonFinrank d hm i))
      (atomOneCluster_rank_pos d S hi)

omit [FiniteDimensional ℝ A] in
/-- The grid tolerance dominates the defect in the corner product. -/
private theorem cornerDefect_le_grid (d : Diagonal m e h r) : cornerD * h ≤ grid h := by
  obtain ⟨ht, _, _, hv, _⟩ := atomScales d
  change cornerD * h ≤ 10 ^ 50 * t h
  linarith

-- Rank-two recognition compares the nested range types of the three spectral projections.
set_option maxRecDepth 4096 in
/-- The two perturbed endpoint projections have rank one; apply spin recognition
(t2-effective 5.1). -/
theorem pairModel (hm : d.Maximal) {i j : Fin r} (hne : i ≠ j) (hl : d.Linked i j) :
    Recognized d {i, j} (spinSpec (d.mixedDim {i} {j})) (spinTest * grid h) := by
  rcases hl with heq | _
  · exact (hne heq).elim
  obtain ⟨H, hz, ho⟩ := pairEndpointRanks d hm hne
  obtain ⟨c, _⟩ := rankTwoCoordinates H hz ho
  have hdim := c.finrank_eq
  simp only [Module.finrank_prod, Module.finrank_self, pairFinrank d hm hne] at hdim
  have halfDim : Module.finrank ℝ
      (halfCluster (d.diamond {i, j} ((d.Q {i, j}).rangeRestrict (d.p {i})))).range =
        d.mixedDim {i} {j} := by omega
  have spin := rankTwo H hz ho
  rw [halfDim] at spin
  obtain ⟨v, hv⟩ := spin
  apply (smallModelCoords _).2.models
  have hG := cornerDefect_le_grid d
  have h₀ := (abs_nonneg _).trans H.algebra.norm_unit
  have htol : spinFactorBound * (cornerD * h + 30 * grid h) ≤ spinTest * grid h := by
    unfold spinFactorBound spinTest
    linarith
  refine ⟨v, hv.map_unit, ?_, ?_, ?_⟩
  · intro x
    exact (mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg x)).trans (hv.norm_ge x)
  · intro x
    exact (hv.norm_le x).trans (mul_le_mul_of_nonneg_right (by linarith) (norm_nonneg x))
  · intro x y
    exact (hv.map_mul x y).trans (by gcongr)

/-- The grid decomposition of a triangle has three scalar and three equal-dimensional
edge summands. -/
theorem tripleFinrank (hm : d.Maximal) (S : Finset (Fin r)) (hc : Clique d S)
    (hs : S.card = 3) {i j : Fin r} (hi : i ∈ S) (hj : j ∈ S) (hne : i ≠ j) :
    Module.finrank ℝ (d.B S) = 3 + 3 * d.mixedDim {i} {j} := by
  classical
  have hj' : j ∈ S.erase i := Finset.mem_erase.mpr ⟨hne.symm, hj⟩
  have hcard : ((S.erase i).erase j).card = 1 := by
    rw [Finset.card_erase_of_mem hj', Finset.card_erase_of_mem hi, hs]
  obtain ⟨l, hl'⟩ := Finset.card_pos.mp (show 0 < ((S.erase i).erase j).card by omega)
  obtain ⟨hlj, hli, hl⟩ := (show l ≠ j ∧ l ≠ i ∧ l ∈ S by simpa using hl')
  have eq : {i, j} ∪ {l} = S := Finset.eq_of_subset_of_card_le
    (by
      intro a ha
      simp only [Finset.mem_union, Finset.mem_insert, Finset.mem_singleton] at ha
      rcases ha with (rfl | rfl) | rfl <;> assumption)
    (by simp [hs, hne, hli.symm, hlj.symm])
  have hd := (gridDimensions d {i, j} {l} ∅ (by simp [hli, hlj]) (by simp) (by simp)).1
  have hmixed := (gridDimensions d {i} {j} {l} (by simpa using hne)
    (by simpa using hli.symm) (by simpa using hlj.symm)).2.1
  have closure := triangleClosure d hm i j l hne hlj.symm hli.symm (hc _ hi _ hj) (hc _ hj _ hl)
  rw [eq, pairFinrank d hm hne, singletonFinrank d hm l] at hd
  simp only [Finset.singleton_union] at hmixed
  omega

/-- All model products contract the norm, including the empty model. -/
private theorem modelMulNorm (s : ModelSpec) (x y : JBModel s) : ‖x * y‖ ≤ ‖x‖ * ‖y‖ := by
  cases subsingleton_or_nontrivial (JBModel s) with
  | inl h => simp [Subsingleton.elim (x * y) 0, mul_nonneg (norm_nonneg x) (norm_nonneg y)]
  | inr h =>
    obtain ⟨μ, hμ, hA⟩ := modelProduct s
    simpa [hμ] using hA.norm_mul_le x y

/-- Transfer the six-coordinate estimate from the ambient product to the corner product. -/
private theorem tripleCoordinateTable (hm : d.Maximal) (S : Finset (Fin r)) (hc : Clique d S)
    (hs : S.card = 3) {i j : Fin r} (hi : i ∈ S) (hj : j ∈ S) (hne : i ≠ j) :
    let J := JBModel (matrixSpec (d.mixedDim {i} {j}) 3)
    ∃ w : J ≃ₗ[ℝ] d.B S, w 1 = d.unit S ∧
      (∀ x y, ‖d.diamond S (w x) (w y) - w (x * y)‖ ≤ 10 ^ 4 * triangle h * ‖x‖ * ‖y‖) ∧
      ∀ x, ‖x‖ = 1 → 1 / 5000 ≤ ‖w x‖ := by
  have hdim := matrixThreeDimension (triangleDimensions d hm S hc hs.ge hi hj hne)
  obtain ⟨G, hu, hG, hmove, hprod, hl⟩ := tripleAmbientCoordinates d hm S hc hs hi hj hne
  let w := (d.Q S).rangeRestrict.comp G
  have hinj : Function.Injective w := by
    apply (injective_iff_map_eq_zero _).mpr
    intro x hx
    by_contra hn
    have low := hl ((‖x‖⁻¹ : ℝ) • x) (norm_smul_inv_norm hn)
    change 1 / 5000 ≤ ‖w ((‖x‖⁻¹ : ℝ) • x)‖ at low
    rw [map_smul, hx, smul_zero, norm_zero] at low
    norm_num at low
  let := FiniteDimensional.of_injective w hinj
  have onto := (LinearMap.injective_iff_surjective_of_finrank_eq_finrank
    (hdim.trans (tripleFinrank d hm S hc hs hi hj hne).symm)).mp hinj
  refine ⟨LinearEquiv.ofBijective w ⟨hinj, onto⟩, hu, fun x y ↦ ?_, hl⟩
  let X := ‖x‖
  let Y := ‖y‖
  have v₀ := (abs_nonneg _).trans (cornerAlgebra d S ⟨i, hi⟩).1.norm_unit
  have hv := cornerDefect_le_grid d
  have hg := v₀.trans hv
  obtain ⟨ht, hh', _, _, hsmall⟩ := atomScales d
  norm_num [peirceRadius] at hsmall
  have eqG : grid h = 10 ^ 50 * t h := rfl
  have hh : h ≤ 1 := by linarith
  have hw (z) : ‖w z‖ ≤ 49 * ‖z‖ := by
    have H := norm_sub_norm_le ((w z : d.B S) : A) (G z)
    have h₁ : 48 * grid h ≤ 1 := by linarith
    have h₂ := (hmove z).trans (mul_le_mul_of_nonneg_right h₁ (norm_nonneg z))
    change ‖w z‖ - ‖G z‖ ≤ _ at H
    linarith [hG z]
  have changeMul : ‖(d.diamond S (w x) (w y) : A) - m (w x) (w y)‖ ≤
      grid h * (49 * X) * (49 * Y) :=
    ((cornerAlgebra d S ⟨i, hi⟩).2.2 ..).trans (by gcongr <;> apply hw)
  have changeL : ‖m (w x) (w y) - m (G x) (w y)‖ ≤
      2 * (48 * grid h * X) * (49 * Y) := by
    rw [← LinearMap.sub_apply, ← map_sub]
    apply (d.algebra.norm_mul_le ..).trans
    gcongr <;> first | exact hmove _ | exact hw _ | linarith
  have changeR : ‖m (G x) (w y) - m (G x) (G y)‖ ≤
      2 * (48 * X) * (48 * grid h * Y) := by
    rw [← map_sub]
    apply (d.algebra.norm_mul_le ..).trans
    gcongr <;> first | exact hmove _ | exact hG _ | linarith
  have output := (hmove (x * y)).trans (mul_le_mul_of_nonneg_left (modelMulNorm _ x y)
    (show 0 ≤ 48 * grid h by positivity))
  rw [norm_sub_rev] at output
  have bound : 11761 * grid h + 5760 * triangle h ≤ 10 ^ 4 * triangle h := by
    unfold triangle polarFactor tensorError tensorFactor edgeError edgeFactor
    linarith
  change ‖(d.diamond S (w x) (w y) : A) - (w (x * y) : A)‖ ≤ _
  dsimp [X, Y] at changeMul changeL changeR
  linarith only [mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right bound (norm_nonneg x))
    (norm_nonneg y), changeMul, changeL, changeR, hprod x y, output,
    norm_sub_le_norm_sub_add_norm_sub (d.diamond S (w x) (w y) : A) (m (w x) (w y)) (w (x * y)),
    norm_sub_le_norm_sub_add_norm_sub (m (w x) (w y)) (m (G x) (w y)) (w (x * y)),
    norm_sub_le_norm_sub_add_norm_sub (m (G x) (w y)) (m (G x) (G y)) (w (x * y)),
    norm_sub_le_norm_sub_add_norm_sub (m (G x) (G y)) (G (x * y)) (w (x * y))]

/-- Six coordinate summands and the Jordan multiplication table (t2-effective 5.2). -/
theorem tripleModel (hm : d.Maximal) (S : Finset (Fin r)) (hc : Clique d S) (hs : S.card = 3)
    {i j : Fin r} (hi : i ∈ S) (hj : j ∈ S) (hne : i ≠ j) :
    Recognized d S (matrixSpec (d.mixedDim {i} {j}) 3) (triangleTest * triangle h) := by
  obtain ⟨w, hu, hp, hl⟩ := tripleCoordinateTable d hm S hc hs hi hj hne
  have ha := (cornerAlgebra d S ⟨i, hi⟩).1
  have hv := (abs_nonneg _).trans ha.norm_unit
  have hv' : cornerD * h ≤ 1 / 4 := (cornerDefect_le_radius d).trans (by norm_num [peirceRadius])
  have hg := cornerDefect_le_grid d
  have hg₀ := hv.trans hg
  have ht : grid h ≤ triangle h := by
    unfold triangle tensorError edgeError polarFactor tensorFactor edgeFactor
    linarith
  have ht₀ := hg₀.trans ht
  have normBounds := projectionNormTest ha hv' (β := 10 ^ 4 * triangle h) (by positivity)
    (c := 1 / 5000) (by norm_num) w.toLinearMap hu hp (spectralSigns _) (fun x hx ↦ by
      obtain ⟨f, hf, _, hxf⟩ := spectralAtom _ x hx
      exact ⟨f, hf, hxf, hl f hf⟩)
  have lower : 1 - triangleTest * triangle h ≤
      (1 - 10 ^ 4 * triangle h / (1 / 5000)) / (1 + cornerD * h) := by
    apply (le_div_iff₀ (by linarith)).mpr
    unfold triangleTest
    nlinarith only [ht, hg, ht₀, mul_nonneg ht₀ hv]
  have upper : Real.sqrt ((1 + cornerD * h + 10 ^ 4 * triangle h) / (1 - cornerD * h)) ≤
      1 + triangleTest * triangle h := by
    unfold triangleTest
    apply Real.sqrt_le_iff.mpr
    refine ⟨by positivity, (div_le_iff₀ (by linarith)).mpr ?_⟩
    have H : 1 + 10 ^ 8 * triangle h ≤ (1 + 10 ^ 8 * triangle h) ^ 2 := by
      nlinarith only [ht₀, sq_nonneg (triangle h)]
    apply le_trans _ (mul_le_mul_of_nonneg_right H (by linarith))
    nlinarith only [ht, hg, ht₀, mul_nonneg (sub_nonneg.mpr hv') ht₀]
  refine ⟨w, hu, fun x ↦ (mul_le_mul_of_nonneg_right lower (norm_nonneg x)).trans
    (normBounds x).1, fun x ↦ (normBounds x).2.trans
    (mul_le_mul_of_nonneg_right upper (norm_nonneg x)), fun x y ↦ (hp x y).trans ?_⟩
  unfold triangleTest
  gcongr <;> norm_num

end AlmostIdempotent.N2
